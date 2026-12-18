import { Room, RoomEvent, Track } from "https://esm.sh/livekit-client@2.15.6";

const SUPABASE_URL = "https://rdsermutogewhcdsyoon.supabase.co";
const SUPABASE_KEY = "sb_publishable_kybJ2B3BKoT2fScPaz6xRQ_eBOSwiqi";
const TOKEN_URL = SUPABASE_URL + "/functions/v1/livekit-token";
const ROOM_NAME = "KNIGHT-CLASS";
let activeRoomName = ROOM_NAME;
let currentRoleMode = null;
const supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const $ = (id) => document.getElementById(id);
function getControl(id) {
  return $(id);
}
const joinBtn = null;
const micBtn = getControl("micBtn");
const camBtn = getControl("camBtn");
const shareBtn = getControl("shareBtn");
const leaveBtn = getControl("leaveBtn");
const handBtn = getControl("handBtn");
const muteAllBtn = getControl("muteAllBtn");
const chatForm = getControl("chatForm");

let room = null;
let guestStream = null;
let liveKitConnectedOnce = false;
let intentionalRoomDisconnect = false;
if (shareBtn) shareBtn.disabled = true;
let streamRole = "student";
let userId = null;
let userName = "عضو آکادمی";
let micAllowed = false;
let micEnabled = false;
const pendingMicRequests = new Set();
const selectedMicUsers = new Set();
let cameraEnabled = false;
let screenEnabled = false;
let handRaised = false;
const tiles = new Map();
const isStaff = () => ["teacher","admin","creator"].includes(streamRole);
const encoder = new TextEncoder();
const decoder = new TextDecoder();
let boardAllowed = false;
let boardStrokes = [];
let boardUndo = [];
let boardRedo = [];
let boardColor = "#202124";
let boardWidth = 4;
let boardEraser = false;
let chatEnabled = true;
let activePoll = null;
let pollVotes = new Map();
let lastBoardSend = 0;
let pendingBoardStrokes = [];
const staffIdentityCache = new Map();
const boardCanvas = $("boardCanvas");
const boardCtx = boardCanvas?.getContext("2d", { alpha: false });
const stageStatus = $("stageStatus");

function setStageStatus(text) { if (stageStatus) stageStatus.textContent = text; }
function sendClassEvent(data) {
  if (!room) return Promise.resolve(false);
  return room.localParticipant.publishData(encoder.encode(JSON.stringify(data)), { reliable: true })
    .then(() => true).catch(error => { console.warn("Class event failed", error); setStageStatus("ارسال اطلاعات ناموفق بود."); return false; });
}
function resizeBoard() {
  if (!boardCanvas || !boardCtx) return;
  const rect = boardCanvas.getBoundingClientRect();
  if (!rect.width || !rect.height) return;
  const ratio = Math.min(window.devicePixelRatio || 1, 2);
  const pixelWidth = Math.max(1, Math.round(rect.width * ratio));
  const pixelHeight = Math.max(1, Math.round(rect.height * ratio));
  if (boardCanvas.width !== pixelWidth) boardCanvas.width = pixelWidth;
  if (boardCanvas.height !== pixelHeight) boardCanvas.height = pixelHeight;
  // Paint the entire backing bitmap in device pixels before applying the
  // CSS-pixel drawing transform. This prevents an opaque canvas resetting
  // to its default black after a resize or first display.
  boardCtx.setTransform(1, 0, 0, 1, 0, 0);
  boardCtx.fillStyle = "#ffffff";
  boardCtx.fillRect(0, 0, pixelWidth, pixelHeight);
  boardCtx.setTransform(ratio, 0, 0, ratio, 0, 0);
  redrawBoard();
}
function drawBoardStroke(stroke) {
  if (!boardCtx || !boardCanvas) return;
  const w = boardCanvas.clientWidth, h = boardCanvas.clientHeight;
  boardCtx.strokeStyle = stroke.color || "#202124";
  boardCtx.lineWidth = stroke.width || 3;
  boardCtx.lineCap = "round";
  boardCtx.lineJoin = "round";
  boardCtx.beginPath();
  boardCtx.moveTo(stroke.px * w, stroke.py * h);
  boardCtx.lineTo(stroke.x * w, stroke.y * h);
  boardCtx.stroke();
}
function redrawBoard() {
  if (!boardCtx || !boardCanvas) return;
  const rect = boardCanvas.getBoundingClientRect();
  if (!rect.width || !rect.height) return;
  const ratio = Math.min(window.devicePixelRatio || 1, 2);
  // Clear the complete backing bitmap in physical pixels. Clearing only
  // clientWidth/clientHeight while a DPR transform is active leaves the
  // remaining pixels untouched, which can look like a black canvas.
  boardCtx.setTransform(1, 0, 0, 1, 0, 0);
  boardCtx.fillStyle = "#ffffff";
  boardCtx.fillRect(0, 0, boardCanvas.width, boardCanvas.height);
  boardCtx.setTransform(ratio, 0, 0, ratio, 0, 0);
  for (const stroke of boardStrokes) drawBoardStroke(stroke);
}
function showBoard() {
  const canvas = $("boardCanvas");
  if (!canvas) return;
  canvas.hidden = false;
  canvas.style.display = "block";
  canvas.style.visibility = "visible";
  // Wait for the stage to finish layout, then size and paint the full canvas.
  requestAnimationFrame(() => {
    const rect = canvas.getBoundingClientRect();
    if (rect.width && rect.height) {
      const ratio = Math.min(window.devicePixelRatio || 1, 2);
      const width = Math.max(1, Math.round(rect.width * ratio));
      const height = Math.max(1, Math.round(rect.height * ratio));
      if (canvas.width !== width) canvas.width = width;
      if (canvas.height !== height) canvas.height = height;
      boardCtx.setTransform(1, 0, 0, 1, 0, 0);
      boardCtx.fillStyle = "#ffffff";
      boardCtx.fillRect(0, 0, canvas.width, canvas.height);
      boardCtx.setTransform(ratio, 0, 0, ratio, 0, 0);
      redrawBoard();
    }
  });
  $("presentationVideo").hidden = true;
  $("stagePlaceholder").hidden = true;
  if ($("sharedPresentation")) $("sharedPresentation").hidden = true;
  $("boardModeBtn")?.classList.add("active");
  setStageStatus("تختهٔ سفید کلاس");
  requestAnimationFrame(resizeBoard);
}
function showPresentationTrack(track, participant) {
  const old = $("presentationVideo");
  const attached = track.attach();
  attached.id = "presentationVideo";
  attached.className = "presentation-video";
  attached.autoplay = true;
  attached.playsInline = true;
  attached.muted = true;
  attached.hidden = false;
  if (old && old !== attached) old.replaceWith(attached);
  $("boardCanvas").hidden = true;
  $("stagePlaceholder").hidden = true;
  if ($("sharedPresentation")) $("sharedPresentation").hidden = true;
  $("boardModeBtn")?.classList.remove("active");
  setStageStatus("اشتراک صفحهٔ " + (participant?.name || "معلم") + " در حال نمایش است.");
  setStatus("معلم صفحه‌اش را برای کلاس به اشتراک گذاشت.");
  attached.play().catch(() => {});
}
function hidePresentation() {
  const video = $("presentationVideo");
  if (video) { video.pause(); video.srcObject = null; video.hidden = true; }
  showBoard();
}
function updateChatState() {
  const form = $("chatForm"), notice = $("chatClosedNotice"), input = $("chatInput");
  if (form) form.classList.toggle("hidden", !chatEnabled);
  if (notice) notice.classList.toggle("hidden", chatEnabled);
  if (input) input.disabled = !chatEnabled;
  const toggle = $("toggleChatBtn");
  if (toggle) toggle.textContent = chatEnabled ? "🔒 بستن گفت‌وگو برای همه" : "🔓 باز کردن گفت‌وگو برای همه";
}
function clearChatLog() {
  const log = $("chatlog");
  if (!log) return;
  log.replaceChildren();
  const empty = document.createElement("div");
  empty.className = "chat-empty";
  empty.textContent = "پیام‌های گفت‌وگو توسط معلم پاک شدند.";
  log.append(empty);
}
function updateBoardPermission() {
  const canDraw = isStaff() || boardAllowed;
  if (boardCanvas) boardCanvas.style.cursor = canDraw ? "crosshair" : "default";
  const label = $("boardPermissionText");
  if (label) label.textContent = isStaff() ? (boardAllowed ? "مشارکت دانش‌آموزان فعال است" : "تختهٔ معلم") : (boardAllowed ? "می‌توانی روی تخته بنویسی" : "منتظر اجازهٔ معلم برای نوشتن باش");
  $("studentDrawBtn")?.classList.toggle("active", boardAllowed);
}
function showSharedMedia(file, broadcast = false) {
  const box = $("sharedPresentation"); if (!box || !file?.url) return;
  box.replaceChildren(); box.hidden = false;
  $("boardCanvas").hidden = true; $("presentationVideo").hidden = true; $("stagePlaceholder").hidden = true;
  $("boardModeBtn")?.classList.remove("active");
  const close = document.createElement("button"); close.className = "close-media"; close.textContent = "بستن نمایش";
  close.onclick = () => { box.hidden = true; box.replaceChildren(); showBoard(); };
  box.append(close);
  const name = String(file.name || "").toLowerCase();
  let media;
  if (/\.(mp4|webm|mov|m4v|ogg)$/i.test(name)) {
    media = document.createElement("video"); media.controls = true; media.autoplay = false; media.playsInline = true; media.src = file.url;
  } else if (/\.(png|jpe?g|gif|webp|svg)$/i.test(name)) {
    media = document.createElement("img"); media.alt = file.name || "تصویر ارائه"; media.src = file.url;
  } else if (/\.pdf$/i.test(name)) {
    media = document.createElement("iframe"); media.title = file.name || "سند ارائه"; media.src = file.url;
  } else {
    setStageStatus("این نوع فایل پیش‌نمایش مستقیم ندارد؛ از پیوند فایل استفاده کن."); box.hidden = true; return;
  }
  box.append(media);
  setStageStatus("محتوای ارائه‌شده: " + (file.name || "فایل"));
  if (broadcast && room && isStaff()) sendClassEvent({type:"file_present",file});
  if (!isStaff()) setStatus("معلم فایل «" + (file.name || "جدید") + "» را برای نمایش کلاس فرستاد.");
}
function addSharedFile(file) {
  const box = $("sharedFiles");
  if (!box || !file?.url) return;
  const card = document.createElement("div");
  card.className = "shared-file";
  const link = document.createElement("a");
  link.href = file.url; link.target = "_blank"; link.rel = "noopener noreferrer";
  link.textContent = "📎 " + (file.name || "دریافت فایل");
  const note = document.createElement("div"); note.textContent = "فایل ارسالی معلم";
  note.style.cssText = "color:#667085;font-size:10px;margin-top:4px";
  card.append(link, note);
  if (isStaff() && /\.(mp4|webm|mov|m4v|ogg|pdf|png|jpe?g|gif|webp)$/i.test(file.name || "")) {
    const present = document.createElement("button"); present.type = "button"; present.textContent = "نمایش برای کلاس";
    present.style.cssText = "margin-top:6px;border:0;border-radius:7px;padding:6px 8px;background:#e8f0fe;color:#174ea6;font:10px Tahoma;cursor:pointer";
    present.onclick = () => showSharedMedia(file, true);
    card.append(present);
  }
  box.prepend(card);
}
function renderPoll() {
  const card = $("pollCard");
  if (!activePoll) { card?.classList.add("hidden"); return; }
  card?.classList.remove("hidden");
  $("pollQuestionView").textContent = activePoll.question;
  const options = $("pollOptionsView");
  options.replaceChildren();
  const myVote = pollVotes.get(userId);
  activePoll.options.forEach((choice, index) => {
    const row = document.createElement("div");
    row.className = "poll-choice";
    if (isStaff()) {
      const count = [...pollVotes.values()].filter(v => v === index).length;
      const label = document.createElement("div");
      label.style.width = "100%";
      label.textContent = choice + " · " + count + " رأی";
      const bar = document.createElement("div");
      bar.className = "poll-bar";
      const fill = document.createElement("span");
      fill.style.width = (pollVotes.size ? count / pollVotes.size * 100 : 0) + "%";
      bar.append(fill);
      label.append(bar);
      row.append(label);
    } else {
      const button = document.createElement("button");
      button.type = "button";
      button.textContent = (myVote === index ? "✓ " : "") + choice;
      button.disabled = !activePoll.active || myVote !== undefined;
      button.addEventListener("click", async () => {
        if (!activePoll?.active || pollVotes.has(userId)) return;
        pollVotes.set(userId, index);
        renderPoll();
        await sendClassEvent({ type: "poll_vote", pollId: activePoll.id, choice: index, name: userName });
        $("pollResults").textContent = "پاسخت ثبت شد؛ منتظر نتیجهٔ معلم باش.";
      });
      row.append(button);
    }
    options.append(row);
  });
  $("pollResults").textContent = isStaff() ? ("تعداد پاسخ‌ها: " + pollVotes.size) : (myVote !== undefined ? "پاسخت ثبت شده است." : (activePoll.active ? "یک گزینه را انتخاب کن." : "نظرسنجی پایان یافته است."));
  $("endPollBtn")?.classList.toggle("hidden", !isStaff() || !activePoll.active);
}
async function isStaffIdentity(participant) {
  if (!participant?.identity) return false;
  if (participant.identity === userId) return isStaff();
  if (staffIdentityCache.has(participant.identity)) return staffIdentityCache.get(participant.identity);
  try {
    const { data, error } = await supabase.rpc("ka_is_approved_staff", { p_user_id: participant.identity });
    const allowed = !error && data === true;
    staffIdentityCache.set(participant.identity, allowed);
    return allowed;
  } catch (_) { staffIdentityCache.set(participant.identity, false); return false; }
}
async function handleClassEvent(message, participant) {
  if (!message || typeof message !== "object") return;
  const staffOnly = ["board_clear","board_permission","board_state","poll_start","poll_end","file_share","chat_visibility","chat_clear","file_present"].includes(message.type) || (message.type === "meeting_refresh" && ["agenda","tasks","schedule","quiz","breakouts"].includes(message.scope));
  if (staffOnly && !(await isStaffIdentity(participant))) return;
  if (message.type === "chat_visibility") {
    chatEnabled = message.enabled === true;
    updateChatState();
  } else if (message.type === "chat_clear") {
    clearChatLog();
  } else if ((message.type === "board_stroke" && message.stroke) || (message.type === "board_strokes" && Array.isArray(message.strokes))) {
    const senderIsStaff = await isStaffIdentity(participant);
    if (!senderIsStaff && !boardAllowed) return;
    const incoming = message.type === "board_stroke" ? [message.stroke] : message.strokes;
    for (const stroke of incoming) {
      if (!stroke) continue;
      boardStrokes.push(stroke);
      drawBoardStroke(stroke);
    }
    if (boardStrokes.length > 500) boardStrokes.splice(0, boardStrokes.length - 500);
  } else if (message.type === "board_clear") {
    boardStrokes = [];
    boardUndo = []; boardRedo = [];
    redrawBoard();
  } else if (message.type === "board_permission") {
    boardAllowed = message.enabled === true;
    updateBoardPermission();
  } else if (message.type === "board_state") {
    boardStrokes = Array.isArray(message.strokes) ? message.strokes.slice(-500) : [];
    boardAllowed = message.permission === true;
    if (typeof message.chatEnabled === "boolean") { chatEnabled = message.chatEnabled; updateChatState(); }
    redrawBoard();
    updateBoardPermission();
    if (message.poll) {
      activePoll = message.poll;
      pollVotes = new Map();
      renderPoll();
    }
  } else if (message.type === "poll_start" && message.poll) {
    activePoll = message.poll;
    pollVotes = new Map();
    renderPoll();
  } else if (message.type === "poll_vote" && isStaff() && activePoll?.id === message.pollId && Number.isInteger(message.choice)) {
    pollVotes.set(participant?.identity || message.name || crypto.randomUUID(), message.choice);
    renderPoll();
  } else if (message.type === "poll_end" && activePoll?.id === message.pollId) {
    activePoll.active = false;
    renderPoll();
  } else if (message.type === "file_share" && message.file) {
    addSharedFile(message.file);
    if (!isStaff()) {
      setStatus("📎 معلم فایل «" + (message.file.name || "جدید") + "» را برای کلاس فرستاد؛ آن را در بخش فایل‌های کلاس باز کن.");
      setStageStatus("فایل جدید از طرف معلم: " + (message.file.name || "فایل"));
    }
  } else if (message.type === "file_present" && message.file) {
    showSharedMedia(message.file, false);
  } else if (message.type === "meeting_refresh") {
    if (message.scope === "agenda") loadAgenda();
    else if (message.scope === "tasks") loadTasks();
    else if (message.scope === "questions") loadQuestions();
    else if (message.scope === "schedule") loadSchedules();
    else if (message.scope === "quiz") loadQuizzes();
    else if (message.scope === "breakouts") loadBreakoutRooms();
    else if (message.scope === "feedback") loadFeedback();
    else if (message.scope === "attendance") loadAttendance();
  }
}
function setupBoardTools() {
  if (!boardCanvas || !boardCtx) return;
  const resizeObserver = new ResizeObserver(resizeBoard);
  resizeObserver.observe(boardCanvas);
  window.addEventListener("resize", resizeBoard);
  let drawing = false, previous = null;
  boardCanvas.addEventListener("pointerdown", event => {
    if (!room || (!isStaff() && !boardAllowed) || $("boardCanvas").hidden) return;
    drawing = true;
    if (isStaff()) { boardUndo.push(boardStrokes.slice()); if (boardUndo.length > 100) boardUndo.shift(); boardRedo = []; }
    boardCanvas.setPointerCapture(event.pointerId);
    const rect = boardCanvas.getBoundingClientRect();
    previous = { x: (event.clientX - rect.left) / rect.width, y: (event.clientY - rect.top) / rect.height };
  });
  const flushBoardStrokes = () => {
    if (!pendingBoardStrokes.length) return;
    const batch = pendingBoardStrokes;
    pendingBoardStrokes = [];
    lastBoardSend = performance.now();
    sendClassEvent({ type: "board_strokes", strokes: batch });
  };
  boardCanvas.addEventListener("pointermove", event => {
    if (!drawing || !previous) return;
    const rect = boardCanvas.getBoundingClientRect();
    const next = { x: (event.clientX - rect.left) / rect.width, y: (event.clientY - rect.top) / rect.height };
    const stroke = { px: previous.x, py: previous.y, x: next.x, y: next.y, color: boardEraser && isStaff() ? "#ffffff" : (isStaff() ? boardColor : "#202124"), width: isStaff() ? (boardEraser ? Math.max(18, boardWidth * 3) : boardWidth) : 3 };
    previous = next;
    boardStrokes.push(stroke);
    if (boardStrokes.length > 500) boardStrokes.shift();
    drawBoardStroke(stroke);
    pendingBoardStrokes.push(stroke);
    if (performance.now() - lastBoardSend >= 50) flushBoardStrokes();
  });
  const stop = () => { flushBoardStrokes(); drawing = false; previous = null; };
  boardCanvas.addEventListener("pointerup", stop);
  boardCanvas.addEventListener("pointercancel", stop);
  $("boardModeBtn")?.addEventListener("click", showBoard);
  $("clearBoardBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !room) return;
    boardUndo.push(boardStrokes.slice()); boardRedo = [];
    boardStrokes = [];
    redrawBoard();
    await sendClassEvent({ type: "board_clear" });
  });
  $("boardColor")?.addEventListener("input", event => { boardColor = event.target.value; boardEraser = false; $("eraserBtn")?.classList.remove("active"); });
  $("boardWidth")?.addEventListener("change", event => { boardWidth = Number(event.target.value) || 4; });
  $("eraserBtn")?.addEventListener("click", () => { boardEraser = !boardEraser; $("eraserBtn").classList.toggle("active", boardEraser); });
  $("undoBoardBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !room || !boardUndo.length) return;
    boardRedo.push(boardStrokes.slice()); boardStrokes = boardUndo.pop(); redrawBoard();
    await sendClassEvent({ type: "board_state", strokes: boardStrokes.slice(-500), permission: boardAllowed, poll: activePoll });
  });
  $("redoBoardBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !room || !boardRedo.length) return;
    boardUndo.push(boardStrokes.slice()); boardStrokes = boardRedo.pop(); redrawBoard();
    await sendClassEvent({ type: "board_state", strokes: boardStrokes.slice(-500), permission: boardAllowed, poll: activePoll });
  });
  $("saveBoardBtn")?.addEventListener("click", () => {
    if (!isStaff() || !boardCanvas) return;
    const link = document.createElement("a"); link.download = "knight-class-board.png"; link.href = boardCanvas.toDataURL("image/png"); link.click();
  });
  $("studentDrawBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !room) return;
    boardAllowed = !boardAllowed;
    updateBoardPermission();
    await sendClassEvent({ type: "board_permission", enabled: boardAllowed });
  });
  $("uploadFileBtn")?.addEventListener("click", () => $("classFileInput")?.click());
  $("classFileInput")?.addEventListener("change", async event => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (!file || !isStaff() || !room || !userId) return;
    if (file.size > 50 * 1024 * 1024) { setStageStatus("حجم فایل باید کمتر از ۵۰ مگابایت باشد."); return; }
    setStageStatus("در حال بارگذاری فایل...");
    const safeName = file.name.replace(/[^\p{L}\p{N}._-]/gu, "_").slice(0, 100) || "class-file";
    const path = userId + "/classroom/" + Date.now() + "-" + safeName;
    const { error: uploadError } = await supabase.storage.from("academy-files").upload(path, file, { cacheControl: "3600", upsert: false, contentType: file.type || "application/octet-stream" });
    if (uploadError) { setStageStatus("بارگذاری ناموفق بود: " + uploadError.message); return; }
    const { data, error } = await supabase.storage.from("academy-files").createSignedUrl(path, 86400);
    if (error || !data?.signedUrl) { setStageStatus("ساخت لینک فایل ناموفق بود."); return; }
    const shared = { name: safeName, url: data.signedUrl };
    addSharedFile(shared);
    await sendClassEvent({ type: "file_share", file: shared });
    setStageStatus("فایل برای شرکت‌کنندگان کلاس ارسال شد.");
  });
  $("pollBtn")?.addEventListener("click", () => $("pollComposer")?.classList.remove("hidden"));
  $("cancelPollBtn")?.addEventListener("click", () => $("pollComposer")?.classList.add("hidden"));
  $("startPollBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !room) return;
    const question = $("pollQuestionInput").value.trim();
    const options = $("pollChoicesInput").value.split("\n").map(v => v.trim()).filter(Boolean).slice(0, 6);
    if (question.length < 3 || options.length < 2) { setStageStatus("سؤال و دست‌کم دو گزینه وارد کن."); return; }
    activePoll = { id: crypto.randomUUID(), question, options, active: true };
    pollVotes = new Map();
    $("pollComposer").classList.add("hidden");
    renderPoll();
    await sendClassEvent({ type: "poll_start", poll: activePoll });
  });
  $("endPollBtn")?.addEventListener("click", async () => {
    if (!isStaff() || !activePoll || !room) return;
    activePoll.active = false;
    renderPoll();
    await sendClassEvent({ type: "poll_end", pollId: activePoll.id });
  });
  updateBoardPermission();
  requestAnimationFrame(resizeBoard);
}
setupBoardTools();


function setStatus(text) { $("clock").textContent = text; }
function setConnection(text) { $("connectionStatus").textContent = text; }

function makeTile(identity, name, local = false) {
  let tile = $("lk-" + identity);
  if (tile) return tile;
  if (local) {
    tile = document.querySelector(".camera-strip .tile.local");
    if (tile) {
      tile.id = "lk-" + identity;
      const label = tile.querySelector(".name");
      if (label) label.textContent = name || "شما";
      const micState = $("localMicState");
      if (micState) micState.id = "lk-local-mic";
      tiles.set(identity, tile);
      return tile;
    }
  }
  tile = document.createElement("div");
  tile.className = "tile" + (local ? " local" : "");
  tile.id = "lk-" + identity;
  const video = document.createElement("video");
  video.autoplay = true;
  video.playsInline = true;
  video.muted = local;
  video.style.transform = local ? "scaleX(-1)" : "none";
  const avatar = document.createElement("div");
  avatar.className = "avatar";
  avatar.textContent = "👤";
  const label = document.createElement("div");
  label.className = "name";
  label.textContent = name || "شرکت‌کننده";
  tile.append(video, avatar, label);
  if (local) {
    const localLabel = document.createElement("div");
    localLabel.className = "local-label";
    localLabel.textContent = "نمای شما";
    const micState = document.createElement("div");
    micState.className = "mic-state";
    micState.id = "lk-local-mic";
    micState.textContent = "🔇";
    tile.append(localLabel, micState);
  }
  $("classLayout").querySelector(".camera-strip").append(tile);
  tiles.set(identity, tile);
  return tile;
}

function showCameraOnBoard(track, participant) {
  const canvas = $("boardCanvas");
  const stage = $("presentationVideo");
  if (!canvas || !stage) return;
  const attached = track.attach();
  attached.id = "presentationVideo";
  attached.className = "presentation-video";
  attached.autoplay = true;
  attached.playsInline = true;
  attached.muted = true;
  attached.hidden = false;
  attached.style.cssText = "position:absolute;inset:0;width:100%;height:100%;object-fit:contain;background:#111;z-index:4;";
  if (stage !== attached) stage.replaceWith(attached);
  canvas.hidden = true;
  $("stagePlaceholder").hidden = true;
  if ($("sharedPresentation")) $("sharedPresentation").hidden = true;
  $("boardModeBtn")?.classList.remove("active");
  setStageStatus("دوربین معلم در فضای اصلی کلاس نمایش داده می‌شود.");
  setStatus("تصویر دوربین معلم روی تختهٔ کلاس نمایش داده شد.");
  attached.play().catch(() => {});
}
function attachTrack(track, participant, isLocal = false) {
  if (track.source === Track.Source.ScreenShare) {
    showPresentationTrack(track, participant);
    return;
  }
  if (track.source === Track.Source.Camera) {
    let participantRole = "";
    try { participantRole = JSON.parse(participant.metadata || "{}").role || ""; } catch (_) {}
    if ((isLocal && isStaff()) || ["teacher","admin","creator"].includes(participantRole)) {
      showCameraOnBoard(track, participant);
    }
  }
  const tile = makeTile(participant.identity, participant.name, isLocal);
  const el = track.attach();
  if (track.kind === Track.Kind.Video) {
    el.autoplay = true;
    el.playsInline = true;
    el.muted = true;
    el.style.cssText = "position:absolute;inset:0;width:100%;height:100%;object-fit:contain;background:#111;transform:" + (isLocal ? "scaleX(-1)" : "none");
    const previous = tile.querySelector("video");
    if (previous && previous !== el) previous.remove();
    tile.insertBefore(el, tile.firstChild);
    tile.querySelector(".avatar").hidden = true;
    el.play().catch(() => {});
  } else {
    el.autoplay = true;
    el.style.display = "none";
    tile.append(el);
  }
}

function updateMicUi() {
  micBtn.disabled = !room && !guestStream;
  micBtn.classList.toggle("off", !micEnabled);
  micBtn.querySelector(".ico").textContent = micAllowed ? (micEnabled ? "🎙️" : "🔇") : "🔒";
  micBtn.querySelector("span:last-child").textContent = !micAllowed ? "درخواست اجازهٔ میکروفون" : (micEnabled ? "میکروفون روشن" : "میکروفون خاموش");
  const state = $("lk-local-mic");
  if (state) state.textContent = micEnabled ? "🎙️" : "🔇";
}
function updateCameraUi() {
  camBtn.disabled = !room && !guestStream;
  camBtn.classList.toggle("off", !cameraEnabled);
  camBtn.querySelector(".ico").textContent = cameraEnabled ? "📷" : "🚫";
  camBtn.querySelector("span:last-child").textContent = cameraEnabled ? "دوربین روشن" : "دوربین خاموش";
}

async function getIdentity(requestedRole = null) {
  const { data: { session }, error } = await supabase.auth.getSession();
  if (error || !session) throw new Error("برای ورود به کلاس ابتدا از حساب آکادمی وارد شو.");
  const cached = window.knightClassIdentity;
  userId = session.user.id;
  if (cached?.id === userId) {
    userName = cached.name || "عضو آکادمی";
    streamRole = cached.role || "student";
    micAllowed = streamRole !== "student" || (activeRoomName === ROOM_NAME && cached.micAllowed === true);
    if (streamRole === "student" && activeRoomName !== ROOM_NAME) {
      const { data: grant } = await supabase.from("ka_class_mic_permissions")
        .select("allowed").eq("user_id", userId).eq("room_code", activeRoomName).maybeSingle();
      micAllowed = grant?.allowed === true;
    }
    return session;
  }
  const { data: profile, error: profileError } = await supabase.from("ka_profiles")
    .select("role,approved").eq("id", userId).single();
  if (profileError || !profile || profile.approved !== true) throw new Error("حساب شما هنوز تأیید نشده است.");
  const [chatResult, grantResult] = await Promise.all([
    supabase.from("ka_chat_profiles").select("display_name").eq("user_id", userId).maybeSingle(),
    supabase.from("ka_class_mic_permissions").select("allowed").eq("user_id", userId).eq("room_code", activeRoomName).maybeSingle()
  ]);
  userName = chatResult.data?.display_name || session.user.email?.split("@")[0] || "عضو آکادمی";
  streamRole = profile.role === "creator" && requestedRole === "student" ? "student" : profile.role;
  micAllowed = streamRole !== "student" || grantResult.data?.allowed === true;
  return session;
}

async function joinLiveKit(requestedRole = null, requestedRoom = ROOM_NAME) {
  if (room) {
    intentionalRoomDisconnect = true;
    await room.disconnect().catch(() => {});
    room = null;
  }
  intentionalRoomDisconnect = false;
  liveKitConnectedOnce = false;
  if (requestedRole !== null) currentRoleMode = requestedRole;
  activeRoomName = requestedRoom;
  if (joinBtn) joinBtn.disabled = true;
  setStatus("در حال بررسی حساب و مجوز ورود...");
  try {
    const session = await getIdentity(requestedRole);
    setStatus("در حال دریافت مجوز امن ورود...");
    const tokenController = new AbortController();
    const tokenTimeout = setTimeout(() => tokenController.abort(), 30000);
    let response;
    try { response = await fetch(TOKEN_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer " + session.access_token,
        "apikey": SUPABASE_KEY
      },
      body: JSON.stringify({ room_name: requestedRoom }),
      signal: tokenController.signal
    }); } catch (fetchError) {
      if (fetchError.name === "AbortError") throw new Error("سرور مجوز ورود در ۳۰ ثانیه پاسخ نداد؛ دوباره تلاش کن.");
      throw fetchError;
    } finally { clearTimeout(tokenTimeout); }
    const credentials = await response.json();
    if (!response.ok) throw new Error(credentials.error || "ساخت مجوز ورود ناموفق بود.");
    room = new Room({
      adaptiveStream: true,
      dynacast: true,
      videoCaptureDefaults: {
        resolution: { width: 640, height: 360, frameRate: 20 }
      },
      publishDefaults: {
        videoEncoding: { maxBitrate: 500_000, maxFramerate: 20 },
        videoSimulcastLayers: [
          { width: 640, height: 360, encoding: { maxBitrate: 500_000, maxFramerate: 20 } },
          { width: 320, height: 180, encoding: { maxBitrate: 150_000, maxFramerate: 15 } }
        ]
      }
    });
    room.on(RoomEvent.TrackSubscribed, (track, publication, participant) => attachTrack(track, participant));
    room.on(RoomEvent.TrackUnsubscribed, (track) => {
      track.detach().forEach(el => el.remove());
      if (track.source === Track.Source.ScreenShare) hidePresentation();
    });
    room.on(RoomEvent.LocalTrackPublished, (publication, participant) => {
      if (publication.source === Track.Source.ScreenShare && publication.track) showPresentationTrack(publication.track, participant);
    });
    room.on(RoomEvent.LocalTrackUnpublished, (publication) => {
      if (publication.source === Track.Source.ScreenShare) {
        screenEnabled = false;
        shareBtn.classList.remove("active");
        shareBtn.textContent = "🖥️ اشتراک صفحه";
        hidePresentation();
      }
    });
    room.on(RoomEvent.ParticipantConnected, (participant) => {
      makeTile(participant.identity, participant.name);
      refreshPeople();
      refreshPrivateRecipients();
      loadAttendance();
      if (isStaff()) setTimeout(() => sendClassEvent({ type: "board_state", strokes: boardStrokes.slice(-500), permission: boardAllowed, poll: activePoll, chatEnabled }), 700);
    });
    room.on(RoomEvent.ParticipantDisconnected, (participant) => {
      $("lk-" + participant.identity)?.remove();
      tiles.delete(participant.identity);
      refreshPeople();
      refreshPrivateRecipients();
      loadAttendance();
    });
    room.on(RoomEvent.Reconnecting, () => {
      setConnection("● در حال اتصال مجدد...");
      setStatus("ارتباط ناپایدار شده؛ در حال تلاش برای اتصال دوباره به کلاس...");
    });
    room.on(RoomEvent.Reconnected, () => {
      liveKitConnectedOnce = true;
      setConnection("● متصل به LiveKit");
      setStatus("ارتباط با LiveKit دوباره برقرار شد.");
    });
    room.on(RoomEvent.Disconnected, () => {
      if (intentionalRoomDisconnect) return;
      if (!liveKitConnectedOnce) {
        setConnection("● در حال برقراری ارتباط...");
        setStatus("در حال تکمیل اتصال امن به کلاس...");
        return;
      }
      setConnection("● ارتباط قطع شد");
      setStatus("ارتباط با کلاس قطع شد؛ دوباره وارد کلاس شو.");
    });
    room.on(RoomEvent.DataReceived, async (payload, participant) => {
      try {
        const message = JSON.parse(decoder.decode(payload));
        if (message.type === "mic_request" && isStaff()) { pendingMicRequests.add(participant?.identity); refreshPeople(); setStatus("یک دانش‌آموز درخواست اجازهٔ میکروفون داده است."); }
        if (message.type === "chat" && chatEnabled) appendMessage(participant?.name || "عضو کلاس", message.text);
        if (message.type === "hand") refreshPeople();
        await handleClassEvent(message, participant);
      } catch (_) {}
    });
    setStatus("در حال اتصال به اتاق کلاس...");
    setConnection("● در حال اتصال...");
    await room.connect(credentials.server_url, credentials.participant_token);
    liveKitConnectedOnce = true;
    setStatus("اتصال برقرار شد؛ در حال فعال‌سازی دوربین و میکروفون...");
    room.on(RoomEvent.DataReceived, (payload, participant) => {
      try {
        const message = JSON.parse(decoder.decode(payload));
        if (message.type === "private_chat" && message.to === userId) {
          appendPrivateMessage(participant?.name || "عضو کلاس", message.text, false);
        }
      } catch (_) {}
    });
    makeTile(room.localParticipant.identity, userName, true);
    if (room.localParticipant.getTrackPublication(Track.Source.Camera)?.track) {
      attachTrack(room.localParticipant.getTrackPublication(Track.Source.Camera).track, room.localParticipant, true);
    }
    await room.localParticipant.setCameraEnabled(true);
    cameraEnabled = true;
    const localCamera = room.localParticipant.getTrackPublication(Track.Source.Camera)?.track;
    if (localCamera) attachTrack(localCamera, room.localParticipant, true);
    if (micAllowed) {
      await room.localParticipant.setMicrophoneEnabled(true);
      micEnabled = true;
    }
    updateMicUi();
    updateCameraUi();
    shareBtn.disabled = !isStaff();
    document.querySelectorAll(".teacher-only").forEach(el => el.classList.toggle("hidden", !isStaff()));
    updateChatState();
    leaveBtn.disabled = false;
    updateBoardPermission();
    requestAnimationFrame(resizeBoard);
    if (joinBtn) joinBtn.disabled = true;
    setConnection("● متصل به LiveKit");
    setStatus("به کلاس زنده متصل شدی. منتظر بقیه شرکت‌کنندگان باش.");
    refreshPeople();
    subscribeMicPermission();
    initializeMeetingTools().catch(meetingError => {
      console.warn("Meeting tools setup:", meetingError);
      setStageStatus("کلاس آماده است؛ بارگذاری ابزارهای جانبی با مشکل روبه‌رو شد.");
    });
  } catch (error) {
    console.error(error);
    setStatus(error.message || "اتصال به کلاس ناموفق بود.");
    setConnection("● اتصال برقرار نشد");
    if (joinBtn) joinBtn.disabled = false;
    if (room) { await room.disconnect().catch(() => {}); room = null; }
  }
}

function refreshPeople() {
  const box = $("peopleList");
  if (!box || !room) return;
  box.replaceChildren();
  const participants = [room.localParticipant, ...room.remoteParticipants.values()];
  const count = $("participantCount");
  if (count) count.textContent = String(participants.length);
  const tab = $("peopleTab");
  if (tab) tab.textContent = "شرکت‌کنندگان (" + participants.length + ")";
  refreshPrivateRecipients();
  if (!participants.length) {
    const empty = document.createElement("div");
    empty.className = "notice";
    empty.textContent = "هنوز کسی وارد کلاس نشده است.";
    box.append(empty);
    return;
  }
  for (const p of participants) {
    const row = document.createElement("div");
    row.className = "people";
    const avatar = document.createElement("div");
    avatar.className = "person-avatar";
    avatar.textContent = p.identity === userId ? "شما" : "👤";
    const meta = document.createElement("div");
    meta.className = "person-meta";
    const name = document.createElement("strong");
    name.textContent = p.name || (p.identity === userId ? userName : "شرکت‌کننده");
    const small = document.createElement("small");
    const micStatus = p.isMicrophoneEnabled ? "🎙️ میکروفون روشن" : "🔇 میکروفون خاموش";
    const camStatus = p.isCameraEnabled ? " · 📷 دوربین روشن" : " · دوربین خاموش";
    small.textContent = (p.identity === userId ? "شما · " : "آنلاین · ") + micStatus + camStatus;
    meta.append(name, small);
    const dot = document.createElement("span");
    dot.className = "dot";
    row.append(avatar, meta, dot);
    if (isStaff() && p.identity !== userId) {
      const pick = document.createElement("input"); pick.type = "checkbox"; pick.checked = selectedMicUsers.has(p.identity); pick.title = "انتخاب برای اجازه میکروفون";
      pick.addEventListener("change", () => { if (pick.checked) selectedMicUsers.add(p.identity); else selectedMicUsers.delete(p.identity); });
      row.append(pick);
      if (pendingMicRequests.has(p.identity)) { const requestTag = document.createElement("small"); requestTag.textContent = "درخواست میکروفون"; requestTag.style.color = "#b06000"; row.append(requestTag); }
    }
    if (isStaff() && p.identity !== userId) {
      const mute = document.createElement("button");
      mute.textContent = "بستن میکروفون";
      mute.style.cssText = "border:0;border-radius:8px;padding:8px;background:#fce8e6;color:#b3261e;font:11px Tahoma;white-space:nowrap";
      mute.onclick = async () => {
        const { error } = await supabase.from("ka_class_mic_permissions").upsert({
          user_id: p.identity, room_code: ROOM_NAME, allowed: false, updated_by: userId
        }, { onConflict: "user_id" });
        setStatus(error ? "ثبت فرمان ناموفق بود: " + error.message : "درخواست بستن میکروفون ارسال شد.");
      };
      row.append(mute);
    }
    box.append(row);
  }
}

$("allowSelectedMicsBtn")?.addEventListener("click", async () => {
  if (!isStaff() || !userId || !selectedMicUsers.size) { setStatus("ابتدا یک یا چند شرکت‌کننده را انتخاب کن."); return; }
  const rows = [...selectedMicUsers].map(user_id => ({ user_id, room_code: ROOM_NAME, allowed: true, updated_by: userId }));
  const { error } = await supabase.from("ka_class_mic_permissions").upsert(rows, { onConflict: "user_id" });
  if (error) { setStatus("ثبت اجازه میکروفون ناموفق بود: " + error.message); return; }
  rows.forEach(row => pendingMicRequests.delete(row.user_id)); selectedMicUsers.clear(); refreshPeople();
  setStatus("اجازه میکروفون برای " + rows.length + " نفر ثبت شد.");
});
function subscribeMicPermission() {
  if (streamRole !== "student" || !userId) return;
  supabase.channel("lk-mic-permission-" + userId)
    .on("postgres_changes", { event: "*", schema: "public", table: "ka_class_mic_permissions", filter: "user_id=eq." + userId }, async ({ new: row }) => {
      if (!row || row.room_code !== ROOM_NAME) return;
      micAllowed = row.allowed === true;
      if (room) {
        if (!micAllowed && micEnabled) {
          await room.localParticipant.setMicrophoneEnabled(false);
          micEnabled = false;
        }
        updateMicUi();
      }
      setStatus(micAllowed ? "معلم اجازهٔ استفاده از میکروفون را داده است." : "میکروفون شما توسط معلم بسته شده است.");
    }).subscribe();
}

function appendMessage(name, text) {
  if (!text) return;
  const log = $("chatlog");
  log.querySelector(".chat-empty")?.remove();
  const line = document.createElement("div");
  line.style.cssText = "margin:8px 0;padding:9px 11px;background:#e8f0fe;color:#202124;border-radius:12px";
  line.textContent = name + ": " + text;
  log.append(line);
  log.scrollTop = log.scrollHeight;
}

async function startGuestPreview(name) {
  try {
    guestStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
    userName = name || "مهمان";
    const tile = document.querySelector(".camera-strip .tile.local");
    const video = tile?.querySelector("video");
    if (video) { video.srcObject = guestStream; video.hidden = false; }
    const avatar = tile?.querySelector(".avatar");
    if (avatar) avatar.hidden = true;
    const label = tile?.querySelector(".name");
    if (label) label.textContent = userName + " (مهمان)";
    micAllowed = true;
    micEnabled = true;
    cameraEnabled = true;
    updateMicUi();
    updateCameraUi();
    shareBtn.disabled = true;
    leaveBtn.disabled = false;
    setConnection("● پیش‌نمایش مهمان");
    setStatus("دوربین و میکروفون مهمان فعال شد؛ مهمان فعلاً تصویر و صدای زنده را برای دیگران ارسال نمی‌کند.");
  } catch (error) {
    setStatus("دسترسی دوربین یا میکروفون ممکن نشد. مجوز مرورگر و HTTPS را بررسی کن.");
    setConnection("● دسترسی برقرار نشد");
  }
}
window.startLiveKitClass = async ({ role, name, roomName } = {}) => {
  if (role === "guest") return startGuestPreview(name);
  return joinLiveKit(role, roomName || ROOM_NAME);
};
micBtn?.addEventListener("click", async () => {
  if (!micAllowed) {
    if (room && streamRole === "student") { await sendClassEvent({ type: "mic_request", name: userName }); setStatus("درخواست اجازهٔ میکروفون برای معلم فرستاده شد."); }
    else setStatus("برای استفاده از میکروفون ابتدا وارد کلاس شو.");
    return;
  }
  micEnabled = !micEnabled;
  if (room) await room.localParticipant.setMicrophoneEnabled(micEnabled);
  else if (guestStream) guestStream.getAudioTracks().forEach(track => track.enabled = micEnabled);
  updateMicUi();
});
camBtn?.addEventListener("click", async () => {
  if (!room && !guestStream) return;
  cameraEnabled = !cameraEnabled;
  if (room) await room.localParticipant.setCameraEnabled(cameraEnabled);
  else guestStream.getVideoTracks().forEach(track => track.enabled = cameraEnabled);
  updateCameraUi();
  const tile = room ? $("lk-" + room.localParticipant.identity) : document.querySelector(".camera-strip .tile.local");
  if (tile) tile.querySelector(".avatar").hidden = cameraEnabled;
  if (!cameraEnabled && !room) tile.querySelector("video").hidden = true;
  if (cameraEnabled && !room) tile.querySelector("video").hidden = false;
});
shareBtn?.addEventListener("click", async () => {
  if (!room || !isStaff()) return;
  try {
    screenEnabled = !screenEnabled;
    await room.localParticipant.setScreenShareEnabled(screenEnabled);
    if (screenEnabled) {
      const publication = room.localParticipant.getTrackPublication(Track.Source.ScreenShare);
      if (publication?.track && $("presentationVideo").hidden) showPresentationTrack(publication.track, room.localParticipant);
    } else hidePresentation();
    shareBtn.classList.toggle("active", screenEnabled);
    shareBtn.textContent = screenEnabled ? "⏹ توقف اشتراک" : "🖥️ اشتراک صفحه";
  } catch (error) {
    screenEnabled = false;
    setStatus("اشتراک صفحه آغاز نشد: " + error.message);
  }
});
handBtn?.addEventListener("click", async () => {
  if (!room) { setStatus("ابتدا وارد کلاس شو."); return; }
  handRaised = !handRaised;
  await room.localParticipant.publishData(new TextEncoder().encode(JSON.stringify({ type: "hand", raised: handRaised })), { reliable: true });
  handBtn.classList.toggle("active", handRaised);
  handBtn.querySelector("span:last-child").textContent = handRaised ? "دست پایین" : "بالا بردن دست";
});
leaveBtn?.addEventListener("click", async () => {
  if (localRecorder?.state === "recording") localRecorder.stop();
  if (currentMeetingSessionId && userId) {
    await supabase.from("ka_class_attendance").update({left_at:new Date().toISOString()})
      .eq("session_id",currentMeetingSessionId).eq("user_id",userId);
    if (isStaff()) await supabase.from("ka_class_sessions").update({status:"ended",ended_at:new Date().toISOString()}).eq("id",currentMeetingSessionId);
  }
  if (room) await room.disconnect();
  if (guestStream) { guestStream.getTracks().forEach(track => track.stop()); guestStream = null; }
  room = null;
  hidePresentation();
  for (const tile of tiles.values()) tile.remove();
  tiles.clear();
  micEnabled = cameraEnabled = screenEnabled = false;
  if (joinBtn) joinBtn.disabled = false;
  leaveBtn.disabled = true;
  micBtn.disabled = camBtn.disabled = shareBtn.disabled = true;
  setConnection("● آماده اتصال");
  setStatus("از کلاس خارج شدی.");
});
muteAllBtn?.addEventListener("click", async () => {
  if (streamRole !== "teacher" || !userId || !room) return;
  const ids = [...room.remoteParticipants.values()].map(p => p.identity);
  if (!ids.length) { setStatus("دانش‌آموز دیگری در کلاس نیست."); return; }
  const rows = ids.map(user_id => ({ user_id, room_code: ROOM_NAME, allowed: false, updated_by: userId }));
  const { error } = await supabase.from("ka_class_mic_permissions").upsert(rows, { onConflict: "user_id" });
  setStatus(error ? "بستن میکروفون‌ها ناموفق بود: " + error.message : "اجازهٔ میکروفون همهٔ شرکت‌کنندگان لغو شد.");
});
chatForm?.addEventListener("submit", async (event) => {
  event.preventDefault();
  const input = $("chatInput");
  const value = input.value.trim();
  if (!value) return;
  if (!chatEnabled) { setStatus("گفت‌وگو توسط معلم بسته شده است."); return; }
  if (!room) { setStatus("برای ارسال پیام ابتدا وارد کلاس شو."); return; }
  await room.localParticipant.publishData(new TextEncoder().encode(JSON.stringify({ type: "chat", text: value })), { reliable: true });
  appendMessage(userName, value);
  input.value = "";
});
$("toggleChatBtn")?.addEventListener("click", async () => {
  if (!isStaff() || !room) return;
  chatEnabled = !chatEnabled; updateChatState();
  await sendClassEvent({ type: "chat_visibility", enabled: chatEnabled });
});
$("clearChatBtn")?.addEventListener("click", async () => {
  if (!isStaff() || !room) return;
  clearChatLog(); await sendClassEvent({ type: "chat_clear" });
});


let currentMeetingSessionId = null;
let localRecorder = null;
let recordingChunks = [];
let lastAttendanceRows = [];
function meetingStatus(id, text) { const el = $(id); if (el) el.textContent = text; }
function meetingDownload(name, blob) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a"); a.href = url; a.download = name; a.click();
  setTimeout(() => URL.revokeObjectURL(url), 1500);
}
function appendPrivateMessage(name, text, outgoing) {
  const box = $("privateChatLog"); if (!box || !text) return;
  const row = document.createElement("div"); row.className = "meeting-row";
  row.textContent = (outgoing ? "ارسال‌شده به " : "پیام خصوصی از ") + name + ": " + text;
  box.prepend(row);
}
function refreshPrivateRecipients() {
  const select = $("privateChatRecipient"); if (!select) return;
  const chosen = select.value;
  select.replaceChildren(new Option("انتخاب شرکت‌کننده آنلاین", ""));
  if (!room) return;
  for (const p of room.remoteParticipants.values()) {
    const option = new Option(p.name || p.identity, p.identity);
    select.add(option);
  }
  if ([...select.options].some(o => o.value === chosen)) select.value = chosen;
  const members = $("breakoutMembers");
  if (members && room) {
    const selected = new Set([...members.selectedOptions].map(o => o.value));
    members.replaceChildren();
    for (const p of room.remoteParticipants.values()) {
      const option = new Option(p.name || p.identity, p.identity);
      option.selected = selected.has(p.identity);
      members.add(option);
    }
  }
}
async function initializeMeetingTools() {
  if (!userId || !room) return;
  for (const id of ["addAgendaItem","addClassTask","createClassSchedule","createClassQuiz","createBreakoutRoom","breakoutTitle","breakoutMembers"]) if ($(id)) $(id).hidden = !isStaff();
  if (isStaff()) {
    const { data, error } = await supabase.from("ka_class_sessions").upsert({
      room_code: ROOM_NAME, title: "کلاس آنلاین آکادمی نایت", status: "live",
      started_at: new Date().toISOString(), ended_at: null, created_by: userId
    }, { onConflict: "room_code" }).select("id").single();
    if (error) throw error;
    currentMeetingSessionId = data.id;
  } else {
    const { data, error } = await supabase.from("ka_class_sessions").select("id")
      .eq("room_code", ROOM_NAME).eq("status", "live").maybeSingle();
    if (error) throw error;
    currentMeetingSessionId = data?.id || null;
  }
  if (!currentMeetingSessionId) {
    meetingStatus("attendanceSummary", "جلسهٔ فعال هنوز توسط معلم ثبت نشده است.");
    return;
  }
  const { error: attendanceError } = await supabase.from("ka_class_attendance").upsert({
    session_id: currentMeetingSessionId, user_id: userId, display_name: userName,
    joined_at: new Date().toISOString(), left_at: null
  }, { onConflict: "session_id,user_id" });
  if (attendanceError) console.warn("Attendance:", attendanceError.message);
  for (const id of ["addAgendaItem","addClassTask","createClassSchedule","createClassQuiz"]) if ($(id)) $(id).hidden = !isStaff();
  await Promise.all([loadAgenda(), loadTasks(), loadQuestions(), loadSchedules(), loadAttendance(), loadQuizzes(), loadBreakoutRooms(), loadFeedback()]);
}
async function loadAgenda() {
  if (!currentMeetingSessionId) return;
  const { data, error } = await supabase.from("ka_class_agenda").select("id,title,completed,sort_order")
    .eq("session_id", currentMeetingSessionId).order("sort_order").order("created_at");
  if (error) { meetingStatus("agendaList", "بارگذاری دستور جلسه ناموفق بود."); return; }
  const box = $("agendaList"); box.replaceChildren();
  (data || []).forEach(item => {
    const row = document.createElement("div"); row.className = "meeting-row";
    const label = document.createElement("span"); label.textContent = (item.completed ? "✓ " : "• ") + item.title;
    row.append(label);
    if (isStaff()) {
      const btn = document.createElement("button"); btn.textContent = item.completed ? "بازگشایی" : "انجام شد";
      btn.onclick = async () => { const { error } = await supabase.from("ka_class_agenda").update({completed:!item.completed}).eq("id",item.id); if(error){meetingStatus("agendaList",error.message);return;} loadAgenda();sendClassEvent({type:"meeting_refresh",scope:"agenda"}); };
      row.append(btn);
    }
    box.append(row);
  });
  if (!data?.length) box.textContent = "هنوز موضوعی ثبت نشده است.";
}
async function loadTasks() {
  if (!currentMeetingSessionId) return;
  const { data, error } = await supabase.from("ka_class_tasks").select("id,title,due_at,completed")
    .eq("session_id", currentMeetingSessionId).order("created_at",{ascending:false});
  if (error) { meetingStatus("taskList","بارگذاری وظایف ناموفق بود."); return; }
  const box = $("taskList"); box.replaceChildren();
  (data || []).forEach(item => {
    const row = document.createElement("div"); row.className = "meeting-row";
    const label = document.createElement("span");
    label.textContent = (item.completed ? "✓ " : "") + item.title + (item.due_at ? " · " + new Date(item.due_at).toLocaleString("fa-IR") : "");
    row.append(label);
    if (isStaff()) {
      const btn = document.createElement("button"); btn.textContent = item.completed ? "بازگشایی" : "تکمیل";
      btn.onclick = async () => { const {error}=await supabase.from("ka_class_tasks").update({completed:!item.completed}).eq("id",item.id); if(error){meetingStatus("taskList",error.message);return;} loadTasks();sendClassEvent({type:"meeting_refresh",scope:"tasks"}); };
      row.append(btn);
    }
    box.append(row);
  });
  if (!data?.length) box.textContent = "وظیفه‌ای ثبت نشده است.";
}
async function loadQuestions() {
  if (!currentMeetingSessionId) return;
  const { data, error } = await supabase.from("ka_class_questions").select("id,user_id,display_name,question,answer,created_at")
    .eq("session_id",currentMeetingSessionId).order("created_at",{ascending:false}).limit(40);
  if (error) { meetingStatus("questionList","بارگذاری پرسش‌ها ناموفق بود."); return; }
  const box=$("questionList"); box.replaceChildren();
  (data||[]).forEach(item=>{
    const row=document.createElement("div");row.className="meeting-row";row.style.display="block";
    const q=document.createElement("div");q.textContent=item.display_name+": "+item.question;row.append(q);
    const a=document.createElement("small");a.textContent=item.answer?"پاسخ معلم: "+item.answer:"در انتظار پاسخ معلم";row.append(a);
    if(isStaff()&&!item.answer){const btn=document.createElement("button");btn.textContent="پاسخ";btn.onclick=async()=>{const answer=prompt("پاسخ معلم را بنویس:");if(!answer?.trim())return;const {error}=await supabase.from("ka_class_questions").update({answer:answer.trim(),answered_by:userId}).eq("id",item.id);if(error){meetingStatus("questionList",error.message);return;}loadQuestions();sendClassEvent({type:"meeting_refresh",scope:"questions"});};row.append(btn);}
    box.append(row);
  });
  if(!data?.length)box.textContent="هنوز پرسشی ثبت نشده است.";
}
async function loadSchedules() {
  const {data,error}=await supabase.from("ka_class_schedules").select("id,title,description,scheduled_at").gte("scheduled_at",new Date().toISOString()).order("scheduled_at").limit(15);
  if(error){meetingStatus("scheduleList","بارگذاری زمان‌بندی ناموفق بود.");return;}
  const box=$("scheduleList");box.replaceChildren();
  (data||[]).forEach(item=>{const row=document.createElement("div");row.className="meeting-row";row.style.display="block";const title=document.createElement("strong");title.textContent=item.title;const time=document.createElement("small");time.textContent=new Date(item.scheduled_at).toLocaleString("fa-IR");row.append(title,time);const invite=document.createElement("button");invite.textContent="کپی لینک دعوت";invite.onclick=()=>navigator.clipboard.writeText(location.href).then(()=>meetingStatus("scheduleList","لینک کلاس کپی شد.")).catch(()=>meetingStatus("scheduleList","کپی خودکار ممکن نشد؛ لینک صفحه را کپی کن."));row.append(invite);box.append(row);});
  if(!data?.length)box.textContent="جلسهٔ آینده‌ای برنامه‌ریزی نشده است.";
}
async function loadAttendance() {
  if(!currentMeetingSessionId)return;
  const {data,error}=await supabase.from("ka_class_attendance").select("display_name,joined_at,left_at").eq("session_id",currentMeetingSessionId).order("joined_at");
  if(error){meetingStatus("attendanceSummary","گزارش حضور قابل دریافت نیست.");return;}
  lastAttendanceRows=data||[];
  meetingStatus("attendanceSummary","تعداد ثبت‌شده: "+lastAttendanceRows.length+" نفر");
  const box=$("attendanceList");box.replaceChildren();
  lastAttendanceRows.forEach(row=>{const item=document.createElement("div");item.className="meeting-row";item.textContent=row.display_name+" · "+new Date(row.joined_at).toLocaleTimeString("fa-IR",{hour:"2-digit",minute:"2-digit"})+(row.left_at?" · خارج شده":" · حاضر");box.append(item);});
}
$("startLocalRecording")?.addEventListener("click",()=>{
  if(!room){meetingStatus("recordingStatus","ابتدا وارد کلاس شو.");return;}
  if(!window.MediaRecorder){meetingStatus("recordingStatus","ضبط در این مرورگر پشتیبانی نمی‌شود.");return;}
  const tracks=[];
  const camera=room.localParticipant.getTrackPublication(Track.Source.Camera)?.track?.mediaStreamTrack;
  const microphone=room.localParticipant.getTrackPublication(Track.Source.Microphone)?.track?.mediaStreamTrack;
  if(camera?.readyState==="live")tracks.push(camera);
  if(microphone?.readyState==="live")tracks.push(microphone);
  if(!tracks.length){meetingStatus("recordingStatus","ابتدا دوربین یا میکروفون را فعال کن.");return;}
  try{
    const media=new MediaStream(tracks);
    const mime=["video/webm;codecs=vp9,opus","video/webm;codecs=vp8,opus","video/webm","video/mp4"].find(type=>MediaRecorder.isTypeSupported(type));
    localRecorder=new MediaRecorder(media,mime?{mimeType:mime}:undefined);recordingChunks=[];
    localRecorder.ondataavailable=e=>{if(e.data?.size)recordingChunks.push(e.data);};
    localRecorder.onstop=()=>{const blob=new Blob(recordingChunks,{type:localRecorder.mimeType||"video/webm"});meetingDownload("knight-local-recording-"+Date.now()+(blob.type.includes("mp4")?".mp4":".webm"),blob);meetingStatus("recordingStatus","ضبط ذخیره شد؛ فقط رسانهٔ همین دستگاه در فایل است.");$("startLocalRecording").disabled=false;$("stopLocalRecording").disabled=true;};
    localRecorder.start(1000);$("startLocalRecording").disabled=true;$("stopLocalRecording").disabled=false;meetingStatus("recordingStatus","● در حال ضبط رسانهٔ همین دستگاه");
  }catch(error){meetingStatus("recordingStatus","شروع ضبط ناموفق بود: "+error.message);}
});
$("stopLocalRecording")?.addEventListener("click",()=>{if(localRecorder?.state==="recording")localRecorder.stop();});
$("sendPrivateChat")?.addEventListener("click",async()=>{
  const to=$("privateChatRecipient").value,text=$("privateChatText").value.trim();
  if(!room||!to||!text){meetingStatus("privateChatLog","شرکت‌کننده و متن پیام را انتخاب کن.");return;}
  try{await room.localParticipant.publishData(encoder.encode(JSON.stringify({type:"private_chat",to,text})),{reliable:true,destinationIdentities:[to]});appendPrivateMessage(room.remoteParticipants.get(to)?.name||to,text,true);$("privateChatText").value="";}
  catch(error){meetingStatus("privateChatLog","ارسال پیام خصوصی ناموفق بود: "+error.message);}
});
$("addAgendaItem")?.addEventListener("click",async()=>{
  const title=$("agendaInput").value.trim();if(!isStaff()||!currentMeetingSessionId||title.length<2){meetingStatus("agendaList","معلم باید وارد جلسه شده باشد و عنوان را وارد کند.");return;}
  const {error}=await supabase.from("ka_class_agenda").insert({session_id:currentMeetingSessionId,title,created_by:userId,sort_order:Date.now()});
  if(error){meetingStatus("agendaList","ثبت دستور جلسه ناموفق بود: "+error.message);return;}$("agendaInput").value="";loadAgenda();sendClassEvent({type:"meeting_refresh",scope:"agenda"});
});
$("addClassTask")?.addEventListener("click",async()=>{
  const title=$("taskInput").value.trim();if(!isStaff()||!currentMeetingSessionId||title.length<2){meetingStatus("taskList","معلم باید وارد جلسه شده باشد و عنوان وظیفه را وارد کند.");return;}
  const due=$("taskDue").value?new Date($("taskDue").value).toISOString():null;
  const {error}=await supabase.from("ka_class_tasks").insert({session_id:currentMeetingSessionId,title,due_at:due,created_by:userId});
  if(error){meetingStatus("taskList","ثبت وظیفه ناموفق بود: "+error.message);return;}$("taskInput").value="";loadTasks();sendClassEvent({type:"meeting_refresh",scope:"tasks"});
});
$("sendClassQuestion")?.addEventListener("click",async()=>{
  const question=$("questionInput").value.trim();if(!currentMeetingSessionId||question.length<2){meetingStatus("questionList","جلسه فعال نیست یا سؤال خیلی کوتاه است.");return;}
  const {error}=await supabase.from("ka_class_questions").insert({session_id:currentMeetingSessionId,user_id:userId,display_name:userName,question});
  if(error){meetingStatus("questionList","ارسال سؤال ناموفق بود: "+error.message);return;}$("questionInput").value="";loadQuestions();sendClassEvent({type:"meeting_refresh",scope:"questions"});
});
$("sendClassFeedback")?.addEventListener("click",async()=>{
  if(!currentMeetingSessionId){meetingStatus("feedbackStatus","جلسه فعال نیست.");return;}
  const {error}=await supabase.from("ka_class_feedback").insert({session_id:currentMeetingSessionId,user_id:userId,rating:Number($("feedbackRating").value),comment:$("feedbackComment").value.trim()});
  if(error){meetingStatus("feedbackStatus","ثبت بازخورد ناموفق بود (شاید قبلاً ثبت کرده‌ای): "+error.message);return;}
  meetingStatus("feedbackStatus","بازخوردت ثبت شد؛ ممنون!");sendClassEvent({type:"meeting_refresh",scope:"feedback"});
});
$("createClassSchedule")?.addEventListener("click",async()=>{
  const title=$("scheduleTitle").value.trim(),at=$("scheduleAt").value;
  if(!isStaff()||title.length<2||!at){meetingStatus("scheduleList","عنوان و زمان آینده را وارد کن.");return;}
  const scheduledAt=new Date(at);if(scheduledAt<=new Date()){meetingStatus("scheduleList","زمان جلسه باید در آینده باشد.");return;}
  const {error}=await supabase.from("ka_class_schedules").insert({title,description:$("scheduleDescription").value.trim(),scheduled_at:scheduledAt.toISOString(),created_by:userId});
  if(error){meetingStatus("scheduleList","ثبت زمان‌بندی ناموفق بود: "+error.message);return;}
  $("scheduleTitle").value="";$("scheduleDescription").value="";loadSchedules();sendClassEvent({type:"meeting_refresh",scope:"schedule"});
});
$("exportAttendance")?.addEventListener("click",()=>{
  if(!isStaff()||!lastAttendanceRows.length){meetingStatus("attendanceSummary","گزارش حضور برای خروجی موجود نیست یا دسترسی کافی نداری.");return;}
  const csv=["نام,زمان ورود,زمان خروج",...lastAttendanceRows.map(r=>[r.display_name,new Date(r.joined_at).toLocaleString("fa-IR"),r.left_at?new Date(r.left_at).toLocaleString("fa-IR"):"هنوز حاضر"].map(v=>'"'+String(v).replaceAll('"','""')+'"').join(","))].join("\n");
  meetingDownload("knight-attendance.csv",new Blob(["\ufeff"+csv],{type:"text/csv;charset=utf-8"}));
});
$("exportMeetingData")?.addEventListener("click",async()=>{
  if(!currentMeetingSessionId)return;
  const [agenda,tasks,questions]=await Promise.all([
    supabase.from("ka_class_agenda").select("*").eq("session_id",currentMeetingSessionId),
    supabase.from("ka_class_tasks").select("*").eq("session_id",currentMeetingSessionId),
    supabase.from("ka_class_questions").select("*").eq("session_id",currentMeetingSessionId)
  ]);
  meetingDownload("knight-meeting-data.json",new Blob([JSON.stringify({agenda:agenda.data||[],tasks:tasks.data||[],questions:questions.data||[]},null,2)],{type:"application/json"}));
});
$("exportChatLog")?.addEventListener("click",()=>{
  const text=[...$("chatlog").children].map(el=>el.innerText).join("\n");
  meetingDownload("knight-class-chat.txt",new Blob([text],{type:"text/plain;charset=utf-8"}));
});
window.addEventListener("beforeunload",()=>{
  if(localRecorder?.state==="recording")localRecorder.stop();
});


async function loadQuizzes() {
  if(!currentMeetingSessionId)return;
  const {data,error}=await supabase.from("ka_class_quizzes").select("id,question,options,active,created_at").eq("session_id",currentMeetingSessionId).order("created_at",{ascending:false}).limit(12);
  const box=$("quizList");box.replaceChildren();
  if(error){box.textContent="بارگذاری آزمون‌ها ناموفق بود.";return;}
  if(!data?.length){box.textContent="هنوز آزمونی ساخته نشده است.";return;}
  for(const quiz of data){
    const wrap=document.createElement("div");wrap.className="meeting-row";wrap.style.display="block";
    const title=document.createElement("strong");title.textContent=quiz.question;wrap.append(title);
    const {data:mine}=await supabase.from("ka_class_quiz_responses").select("choice").eq("quiz_id",quiz.id).eq("user_id",userId).maybeSingle();
    let correctIndex=null;
    if(isStaff()){const key=await supabase.from("ka_class_quiz_keys").select("correct_index").eq("quiz_id",quiz.id).maybeSingle();correctIndex=key.data?.correct_index??null;}
    const responses=await supabase.from("ka_class_quiz_responses").select("choice,user_id").eq("quiz_id",quiz.id);
    const counts=new Map();(responses.data||[]).forEach(r=>counts.set(r.choice,(counts.get(r.choice)||0)+1));
    const options=Array.isArray(quiz.options)?quiz.options:[];
    options.forEach((option,index)=>{
      const line=document.createElement("div");line.style.cssText="display:flex;align-items:center;justify-content:space-between;gap:6px;margin-top:6px";
      const label=document.createElement("span");label.textContent=(mine?.choice===index?"✓ ":"")+option+(isStaff()?" · "+(counts.get(index)||0)+" رأی":"");
      if(isStaff()&&correctIndex===index)label.textContent+=" · پاسخ درست";
      line.append(label);
      if(!isStaff()&&!mine&&quiz.active){const btn=document.createElement("button");btn.textContent="انتخاب";btn.onclick=async()=>{const {error}=await supabase.from("ka_class_quiz_responses").insert({quiz_id:quiz.id,user_id:userId,choice:index});if(error){meetingStatus("quizList","ثبت پاسخ انجام نشد: "+error.message);return;}loadQuizzes();sendClassEvent({type:"meeting_refresh",scope:"quiz"});};line.append(btn);}
      wrap.append(line);
    });
    if(isStaff()){
      const status=document.createElement("small");status.textContent="تعداد پاسخ‌ها: "+(responses.data||[]).length;wrap.append(status);
      const toggle=document.createElement("button");toggle.textContent=quiz.active?"بستن آزمون":"فعال کردن دوباره";
      toggle.onclick=async()=>{const {error}=await supabase.from("ka_class_quizzes").update({active:!quiz.active}).eq("id",quiz.id);if(error){meetingStatus("quizList",error.message);return;}loadQuizzes();sendClassEvent({type:"meeting_refresh",scope:"quiz"});};wrap.append(toggle);
    }else if(mine){const status=document.createElement("small");status.textContent="پاسخ شما ثبت شده است.";wrap.append(status);}
    box.append(wrap);
  }
}
$("createClassQuiz")?.addEventListener("click",async()=>{
  if(!isStaff()||!currentMeetingSessionId)return;
  const question=$("quizQuestionInput").value.trim();
  const options=$("quizOptionsInput").value.split("\n").map(v=>v.trim()).filter(Boolean).slice(0,8);
  const correct=Number($("quizCorrectIndex").value);
  if(question.length<2||options.length<2||correct>=options.length){meetingStatus("quizList","سؤال، حداقل دو گزینه و پاسخ درست معتبر وارد کن.");return;}
  const {data,error}=await supabase.from("ka_class_quizzes").insert({session_id:currentMeetingSessionId,question,options,created_by:userId}).select("id").single();
  if(error){meetingStatus("quizList","ساخت آزمون ناموفق بود: "+error.message);return;}
  const key=await supabase.from("ka_class_quiz_keys").insert({quiz_id:data.id,correct_index:correct,created_by:userId});
  if(key.error){await supabase.from("ka_class_quizzes").delete().eq("id",data.id);meetingStatus("quizList","ثبت پاسخ درست ناموفق بود.");return;}
  $("quizQuestionInput").value="";$("quizOptionsInput").value="";loadQuizzes();sendClassEvent({type:"meeting_refresh",scope:"quiz"});
});


async function loadBreakoutRooms() {
  if(!currentMeetingSessionId)return;
  const {data,error}=await supabase.from("ka_class_breakout_rooms").select("id,room_name,title,active")
    .eq("session_id",currentMeetingSessionId).eq("active",true).order("created_at",{ascending:false});
  const box=$("breakoutList");box.replaceChildren();
  if(error){box.textContent="اتاق‌های گروهی بارگذاری نشدند: "+error.message;return;}
  (data||[]).forEach(item=>{
    const row=document.createElement("div");row.className="meeting-row";
    const title=document.createElement("span");title.textContent=item.title;row.append(title);
    const join=document.createElement("button");join.textContent="ورود به گروه";
    join.onclick=async()=>{
      if(!room)return;
      if(currentMeetingSessionId&&userId)await supabase.from("ka_class_attendance").update({left_at:new Date().toISOString()}).eq("session_id",currentMeetingSessionId).eq("user_id",userId);
      await room.disconnect();room=null;
      setStatus("در حال ورود به "+item.title+"...");
      await joinLiveKit(currentRoleMode,item.room_name);
    };
    row.append(join);box.append(row);
  });
  if(!data?.length)box.textContent="هنوز اتاق گروهی فعالی ساخته نشده است.";
}
$("createBreakoutRoom")?.addEventListener("click",async()=>{
  if(!isStaff()||!currentMeetingSessionId){meetingStatus("breakoutList","فقط معلم، مدیر یا سازنده می‌تواند اتاق گروهی بسازد.");return;}
  const title=$("breakoutTitle").value.trim();
  const members=[...$("breakoutMembers").selectedOptions].map(o=>o.value).filter(Boolean);
  if(title.length<2||!members.length){meetingStatus("breakoutList","نام گروه و دست‌کم یک دانش‌آموز آنلاین را انتخاب کن.");return;}
  const roomName="KNIGHT-BREAKOUT-"+crypto.randomUUID();
  const {data,error}=await supabase.from("ka_class_breakout_rooms").insert({
    session_id:currentMeetingSessionId,room_name:roomName,title,created_by:userId
  }).select("id").single();
  if(error){meetingStatus("breakoutList","ساخت اتاق ناموفق بود: "+error.message);return;}
  const assignments=[...new Set([...members,userId])].map(memberId=>({room_id:data.id,user_id:memberId,assigned_by:userId}));
  const assigned=await supabase.from("ka_class_breakout_members").insert(assignments);
  if(assigned.error){await supabase.from("ka_class_breakout_rooms").delete().eq("id",data.id);meetingStatus("breakoutList","تخصیص اعضا ناموفق بود: "+assigned.error.message);return;}
  $("breakoutTitle").value="";loadBreakoutRooms();sendClassEvent({type:"meeting_refresh",scope:"breakouts"});
  meetingStatus("breakoutList","اتاق ساخته شد و "+members.length+" شرکت‌کننده به آن اختصاص یافتند.");
});
$("returnMainRoom")?.addEventListener("click",async()=>{
  if(activeRoomName===ROOM_NAME||!room)return;
  if(currentMeetingSessionId&&userId)await supabase.from("ka_class_attendance").update({left_at:new Date().toISOString()}).eq("session_id",currentMeetingSessionId).eq("user_id",userId);
  await room.disconnect();room=null;
  await joinLiveKit(currentRoleMode,ROOM_NAME);
});


async function loadFeedback() {
  if(!currentMeetingSessionId)return;
  const box=$("feedbackList");if(!box)return;
  if(!isStaff()){box.textContent="بازخورد ثبت‌شدهٔ شما برای معلم ارسال می‌شود.";return;}
  const {data,error}=await supabase.from("ka_class_feedback").select("user_id,rating,comment,created_at")
    .eq("session_id",currentMeetingSessionId).order("created_at",{ascending:false});
  if(error){box.textContent="دریافت بازخوردها ناموفق بود.";return;}
  box.replaceChildren();
  const ids=[...new Set((data||[]).map(r=>r.user_id))];
  let profiles=[];
  if(ids.length){const p=await supabase.from("ka_profiles").select("id,full_name").in("id",ids);profiles=p.data||[];}
  const names=new Map(profiles.map(p=>[p.id,p.full_name]));
  (data||[]).forEach(item=>{const row=document.createElement("div");row.className="meeting-row";row.style.display="block";const title=document.createElement("strong");title.textContent=(names.get(item.user_id)||"دانش‌آموز")+" · "+item.rating+"/5";const note=document.createElement("small");note.textContent=item.comment||"بدون توضیح";row.append(title,note);box.append(row);});
  if(!data?.length)box.textContent="هنوز بازخوردی ثبت نشده است.";
}
