import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";
import { SignJWT } from "npm:jose@5.9.6";

const cors = {
  "Access-Control-Allow-Origin": "https://arsinkhalilpour.github.io",
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

function reply(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: cors });
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ error: "Method not allowed" }, 405);

  try {
    const auth = req.headers.get("Authorization") || "";
    const accessToken = auth.startsWith("Bearer ") ? auth.slice(7) : "";
    if (!accessToken) return reply({ error: "ابتدا وارد حساب آکادمی شو." }, 401);

    const supabaseUrl = Deno.env.get("SUPABASE_URL")!;
    const publishableKeys = JSON.parse(Deno.env.get("SUPABASE_PUBLISHABLE_KEYS") || "{}");
    const publicKey = publishableKeys.default || Deno.env.get("SUPABASE_ANON_KEY");
    if (!publicKey) return reply({ error: "Supabase publishable key is not configured." }, 500);

    const userClient = createClient(supabaseUrl, publicKey, {
      global: { headers: { Authorization: `Bearer ${accessToken}` } },
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser(accessToken);
    if (userError || !userData.user) return reply({ error: "نشست ورود معتبر نیست؛ دوباره وارد شو." }, 401);

    const { data: profile, error: profileError } = await userClient
      .from("ka_profiles").select("role, approved").eq("id", userData.user.id).maybeSingle();
    if (profileError || !profile || profile.approved !== true ||
        !["student", "teacher", "admin", "creator"].includes(profile.role)) {
      return reply({ error: "فقط اعضای تأییدشدهٔ آکادمی می‌توانند وارد کلاس شوند." }, 403);
    }

    const body = await req.json().catch(() => ({}));
    const requestedRoom = typeof body.room_name === "string" ? body.room_name : "KNIGHT-CLASS";
    const isMainRoom = requestedRoom === "KNIGHT-CLASS";
    const isBreakoutRoom = /^KNIGHT-BREAKOUT-[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(requestedRoom);
    if (!isMainRoom && !isBreakoutRoom) return reply({ error: "اتاق درخواستی مجاز نیست." }, 403);
    if (isBreakoutRoom) {
      const { data: breakout, error: breakoutError } = await userClient
        .from("ka_class_breakout_rooms").select("id, active").eq("room_name", requestedRoom).maybeSingle();
      if (breakoutError || !breakout || breakout.active !== true) {
        return reply({ error: "اتاق گروهی فعال پیدا نشد." }, 404);
      }
      if (profile.role === "student") {
        const { data: membership, error: memberError } = await userClient
          .from("ka_class_breakout_members").select("room_id")
          .eq("room_id", breakout.id).eq("user_id", userData.user.id).maybeSingle();
        if (memberError || !membership) return reply({ error: "شما به این اتاق گروهی اختصاص داده نشده‌ای." }, 403);
      }
    }

    // Enforce publishing permissions in the signed token, not only in the browser UI.
    // Staff may publish all classroom media; students may publish camera and receive
    // microphone permission only when a teacher has granted it for this exact room.
    const canPublishSources = ["camera"];
    if (profile.role === "student") {
      const { data: micPermission, error: micPermissionError } = await userClient
        .from("ka_class_mic_permissions")
        .select("allowed")
        .eq("user_id", userData.user.id)
        .eq("room_code", requestedRoom)
        .maybeSingle();
      if (!micPermissionError && micPermission?.allowed === true) {
        canPublishSources.push("microphone");
      }
    } else {
      canPublishSources.push("microphone", "screen_share", "screen_share_audio");
    }

    let displayName = userData.user.email?.split("@")[0] || "عضو آکادمی";
    const { data: chatProfile } = await userClient.from("ka_chat_profiles")
      .select("display_name").eq("user_id", userData.user.id).maybeSingle();
    if (chatProfile?.display_name) displayName = chatProfile.display_name;

    const apiKey = Deno.env.get("LIVEKIT_API_KEY");
    const apiSecret = Deno.env.get("LIVEKIT_API_SECRET");
    const serverUrl = Deno.env.get("LIVEKIT_URL") || "wss://nightonline-o864kcbn.livekit.cloud";
    if (!apiKey || !apiSecret) {
      return reply({ error: "اتصال LiveKit ساخته شده اما کلیدهای محرمانهٔ سرور هنوز در Supabase تنظیم نشده‌اند." }, 503);
    }

    const now = Math.floor(Date.now() / 1000);
    const token = await new SignJWT({
      name: displayName,
      video: {
        roomJoin: true,
        room: requestedRoom,
        canPublish: true,
        canPublishSources,
        canSubscribe: true,
        canPublishData: true,
      },
    })
      .setProtectedHeader({ alg: "HS256" })
      .setIssuer(apiKey)
      .setSubject(userData.user.id)
      .setIssuedAt(now)
      .setNotBefore(now)
      .setExpirationTime(now + 600)
      .sign(new TextEncoder().encode(apiSecret));

    return reply({ server_url: serverUrl, participant_token: token, participant_name: displayName }, 201);
  } catch (error) {
    console.error("LiveKit token endpoint error:", error);
    return reply({ error: "ساخت مجوز ورود به کلاس ناموفق بود." }, 500);
  }
});