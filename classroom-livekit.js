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
let cameraEnabled = false;
let screenEnabled = false;
let handRaised = false;
const tiles = new Map();

function setStatus(text) { $("clock").textContent = text; }
function setConnection(text) { $("connectionStatus").textContent = text; }

function makeTile(identity, name, local = false) {
  let tile = $("lk-" + identity);
  if (tile) return tile;
  if (local) {
    tile = document.querySelector(".video-grid .tile.local");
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
  $("classLayout").querySelector(".video-grid").append(tile);
  tiles.set(identity, tile);
  return tile;
}

function attachTrack(track, participant, isLocal = false) {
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
  micBtn.disabled = (!room && !guestStream) || !micAllowed;
  micBtn.classList.toggle("off", !micEnabled);
  micBtn.querySelector(".ico").textContent = micAllowed ? (micEnabled ? "🎙️" : "🔇") : "🔒";
  micBtn.querySelector("span:last-child").textContent = !micAllowed ? "منتظر اجازهٔ معلم" : (micEnabled ? "میکروفون روشن" : "میکروفون خاموش");
  const state = $("lk-local-mic");
  if (state) state.textContent = micEnabled ? "🎙️" : "🔇";
}
function updateCameraUi() {
  camBtn.disabled = !room && !guestStream;
  camBtn.classList.toggle("off", !cameraEnabled);
  camBtn.querySelector(".ico").textContent = cameraEnabled ? "📷" : "🚫";
  camBtn.querySelector("span:last-child").textContent = cameraEnabled ? "دوربین روشن" : "دوربین خاموش";
}

async function getIdentity() {
  const { data: { session }, error } = await supabase.auth.getSession();
  if (error || !session) throw new Error("برای ورود به کلاس ابتدا از حساب آکادمی وارد شو.");
  const { data: profile, error: profileError } = await supabase.from("ka_profiles")
    .select("role,approved").eq("id", session.user.id).single();
  if (profileError || !profile || profile.approved !== true) throw new Error("حساب شما هنوز تأیید نشده است.");
  const { data: chatProfile } = await supabase.from("ka_chat_profiles")
    .select("display_name").eq("user_id", session.user.id).maybeSingle();
  userId = session.user.id;
  userName = chatProfile?.display_name || session.user.email?.split("@")[0] || "عضو آکادمی";
  streamRole = profile.role;
  const { data: grant } = await supabase.from("ka_class_mic_permissions")
    .select("allowed").eq("user_id", userId).eq("room_code", ROOM_NAME).maybeSingle();
  micAllowed = streamRole !== "student" || grant?.allowed === true;
  return session;
}

async function joinLiveKit() {
  if (joinBtn) joinBtn.disabled = true;
  setStatus("در حال دریافت مجوز امن ورود به کلاس...");
  try {
    const session = await getIdentity();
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
    room.on(RoomEvent.TrackUnsubscribed, (track) => track.detach().forEach(el => el.remove()));
    room.on(RoomEvent.ParticipantConnected, (participant) => {
      makeTile(participant.identity, participant.name);
      refreshPeople();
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
    room.on(RoomEvent.DataReceived, (payload, participant) => {
      try {
        const message = JSON.parse(new TextDecoder().decode(payload));
        if (message.type === "chat") appendMessage(participant?.name || "عضو کلاس", message.text);
        if (message.type === "hand") refreshPeople();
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
    shareBtn.disabled = false;
    leaveBtn.disabled = false;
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
    if (streamRole === "teacher" && p.identity !== userId) {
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
    const tile = document.querySelector(".video-grid .tile.local");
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
  return joinLiveKit();
};
micBtn?.addEventListener("click", async () => {
  if (!micAllowed) return;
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
  const tile = room ? $("lk-" + room.localParticipant.identity) : document.querySelector(".video-grid .tile.local");
  if (tile) tile.querySelector(".avatar").hidden = cameraEnabled;
  if (!cameraEnabled && !room) tile.querySelector("video").hidden = true;
  if (cameraEnabled && !room) tile.querySelector("video").hidden = false;
});
shareBtn?.addEventListener("click", async () => {
  if (!room) return;
  try {
    screenEnabled = !screenEnabled;
    await room.localParticipant.setScreenShareEnabled(screenEnabled);
    shareBtn.classList.toggle("active", screenEnabled);
    shareBtn.querySelector("span:last-child").textContent = screenEnabled ? "توقف اشتراک" : "اشتراک صفحه";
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
  if (!room) { setStatus("برای ارسال پیام ابتدا وارد کلاس شو."); return; }
  await room.localParticipant.publishData(new TextEncoder().encode(JSON.stringify({ type: "chat", text: value })), { reliable: true });
  appendMessage(userName, value);
  input.value = "";
});
