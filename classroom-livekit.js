import { Room, RoomEvent, Track } from "https://esm.sh/livekit-client@2.15.6";

const SUPABASE_URL = "https://rdsermutogewhcdsyoon.supabase.co";
const SUPABASE_KEY = "sb_publishable_kybJ2B3BKoT2fScPaz6xRQ_eBOSwiqi";
const TOKEN_URL = SUPABASE_URL + "/functions/v1/livekit-token";
const ROOM_NAME = "KNIGHT-CLASS";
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
const boardCanvas = $("boardCanvas");
const boardCtx = boardCanvas?.getContext("2d");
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
  boardCanvas.width = Math.round(rect.width * ratio);
  boardCanvas.height = Math.round(rect.height * ratio);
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
  boardCtx.clearRect(0, 0, boardCanvas.clientWidth, boardCanvas.clientHeight);
  for (const stroke of boardStrokes) drawBoardStroke(stroke);
}
function showBoard() {
  $("boardCanvas").hidden = false;
  $("presentationVideo").hidden = true;
  $("stagePlaceholder").hidden = true;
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
  $("boardModeBtn")?.classList.remove("active");
  setStageStatus("اشتراک صفحه: " + (participant?.name || "معلم"));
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
function addSharedFile(file) {
  const box = $("sharedFiles");
  if (!box || !file?.url) return;
  const card = document.createElement("div");
  card.className = "shared-file";
  const link = document.createElement("a");
  link.href = file.url;
  link.target = "_blank";
  link.rel = "noopener noreferrer";
  link.textContent = "📎 " + (file.name || "دریافت فایل");
  const note = document.createElement("div");
  note.textContent = "فایل ارسالی معلم";
  note.style.cssText = "color:#667085;font-size:10px;margin-top:4px";
  card.append(link, note);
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
  try {
    const { data } = await supabase.from("ka_profiles").select("role,approved").eq("user_id", participant.identity).maybeSingle();
    return data?.approved === true && ["teacher","admin","creator"].includes(data.role);
  } catch (_) { return false; }
}
async function handleClassEvent(message, participant) {
  if (!message || typeof message !== "object") return;
  const staffOnly = ["board_clear","board_permission","board_state","poll_start","poll_end","file_share","chat_visibility","chat_clear"].includes(message.type);
  if (staffOnly && !(await isStaffIdentity(participant))) return;
  if (message.type === "chat_visibility") {
    chatEnabled = message.enabled === true;
    updateChatState();
  } else if (message.type === "chat_clear") {
    clearChatLog();
  } else if (message.type === "board_stroke" && message.stroke) {
    const senderIsStaff = await isStaffIdentity(participant);
    if (!senderIsStaff && !boardAllowed) return;
    boardStrokes.push(message.stroke);
    if (boardStrokes.length > 500) boardStrokes.shift();
    drawBoardStroke(message.stroke);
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
  boardCanvas.addEventListener("pointermove", event => {
    if (!drawing || !previous) return;
    const now = performance.now();
    if (now - lastBoardSend < 24) return;
    lastBoardSend = now;
    const rect = boardCanvas.getBoundingClientRect();
    const next = { x: (event.clientX - rect.left) / rect.width, y: (event.clientY - rect.top) / rect.height };
    const stroke = { px: previous.x, py: previous.y, x: next.x, y: next.y, color: boardEraser && isStaff() ? "#ffffff" : (isStaff() ? boardColor : "#202124"), width: isStaff() ? (boardEraser ? Math.max(18, boardWidth * 3) : boardWidth) : 3 };
    previous = next;
    boardStrokes.push(stroke);
    if (boardStrokes.length > 500) boardStrokes.shift();
    drawBoardStroke(stroke);
    sendClassEvent({ type: "board_stroke", stroke });
  });
  const stop = () => { drawing = false; previous = null; };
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
    const { data, error } = await supabase.storage.from("academy-files").createSignedUrl(path, 86400, { download: safeName });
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

function attachTrack(track, participant, isLocal = false) {
  if (track.source === Track.Source.ScreenShare) {
    showPresentationTrack(track, participant);
    return;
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
  const { data: profile, error: profileError } = await supabase.from("ka_profiles")
    .select("role,approved").eq("id", session.user.id).single();
  if (profileError || !profile || profile.approved !== true) throw new Error("حساب شما هنوز تأیید نشده است.");
  const { data: chatProfile } = await supabase.from("ka_chat_profiles")
    .select("display_name").eq("user_id", session.user.id).maybeSingle();
  userId = session.user.id;
  userName = chatProfile?.display_name || session.user.email?.split("@")[0] || "عضو آکادمی";
  streamRole = profile.role === "creator" && requestedRole === "student" ? "student" : profile.role;
  const { data: grant } = await supabase.from("ka_class_mic_permissions")
    .select("allowed").eq("user_id", userId).eq("room_code", ROOM_NAME).maybeSingle();
  micAllowed = streamRole !== "student" || grant?.allowed === true;
  return session;
}

async function joinLiveKit(requestedRole = null) {
  if (joinBtn) joinBtn.disabled = true;
  setStatus("در حال دریافت مجوز امن ورود به کلاس...");
  try {
    const session = await getIdentity(requestedRole);
    const response = await fetch(TOKEN_URL, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer " + session.access_token,
        "apikey": SUPABASE_KEY
      },
      body: JSON.stringify({ room_name: ROOM_NAME })
    });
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
      if (isStaff()) setTimeout(() => sendClassEvent({ type: "board_state", strokes: boardStrokes.slice(-500), permission: boardAllowed, poll: activePoll, chatEnabled }), 700);
    });
    room.on(RoomEvent.ParticipantDisconnected, (participant) => {
      $("lk-" + participant.identity)?.remove();
      tiles.delete(participant.identity);
      refreshPeople();
    });
    room.on(RoomEvent.Disconnected, () => {
      setConnection("● ارتباط قطع شد");
      setStatus("ارتباط با کلاس قطع شد.");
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
    await room.connect(credentials.server_url, credentials.participant_token);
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
window.startLiveKitClass = async ({ role, name } = {}) => {
  if (role === "guest") return startGuestPreview(name);
  return joinLiveKit(role);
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
