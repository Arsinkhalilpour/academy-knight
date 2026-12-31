/* Knight Academy global controls: module gates + approved-user announcements. */
(async function(){
 const gate=document.createElement("div");
 gate.id="kaEmergencyGateLoading";
 gate.dir="rtl";
 gate.style.cssText="position:fixed;inset:0;z-index:2147483000;display:grid;place-items:center;padding:24px;background:#09111e;color:#f4f6fa;font-family:Vazirmatn,Tahoma,sans-serif;text-align:center";
 gate.innerHTML='<div style="width:min(520px,100%);padding:30px 22px;border:1px solid #8d713b;border-radius:18px;background:#142238"><h1 style="margin:0 0 12px;color:#e7bd5b;font-size:23px">آکادمی نایت</h1><p id="kaGateStatus" style="margin:0;line-height:2;color:#e0e7f1">در حال بررسی وضعیت آکادمی...</p></div>';
 document.body.appendChild(gate);
 const revealPage=()=>gate.remove();
 const showGateError=(error)=>{const status=document.getElementById("kaGateStatus");if(status)status.innerHTML="ارتباط با سرور برقرار نشد یا پاسخ آن کامل نبود.<br><span style='font-size:12px;color:#c5cede'>برای حفظ حالت اضطراری، دسترسی تا بررسی دوباره بسته می‌ماند.</span><br><button id='kaGateRetry' style='margin-top:18px;padding:10px 20px;border:0;border-radius:9px;background:#e7bd5b;color:#172033;font:700 13px Vazirmatn,Tahoma,sans-serif'>تلاش دوباره</button>";document.getElementById("kaGateRetry")?.addEventListener("click",()=>location.reload());console.warn("Knight Academy status check:",error);};
 const URL="https://rdsermutogewhcdsyoon.supabase.co";
 const KEY="sb_publishable_kybJ2B3BKoT2fScPaz6xRQ_eBOSwiqi";
 function loadSdk(){
  if(window.supabase?.createClient)return Promise.resolve();
  return new Promise((resolve,reject)=>{const s=document.createElement("script");s.src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2";s.onload=resolve;s.onerror=reject;document.head.appendChild(s);});
 }
 try{
  await loadSdk();
  const client=window.supabase.createClient(URL,KEY,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true,storage:window.localStorage}});
  const [settingsResult,sessionResult]=await Promise.all([
   client.from("ka_creator_system_settings").select("emergency_mode,emergency_message,announcements_global_visible,announcements_show_admin,announcements_show_teacher,announcements_show_student").eq("id",true).maybeSingle(),
   client.auth.getSession()
  ]);
  if(settingsResult.error)throw settingsResult.error;
  if(!settingsResult.data)throw new Error("وضعیت اضطراری از پایگاه داده دریافت نشد.");
  if(sessionResult.error)throw sessionResult.error;
  const {data:{session}}=sessionResult;
  const systemSettings=settingsResult.data;
  const current=(location.pathname.split("/").pop()||"index.html").toLowerCase();
  /* Fetch the profile and public announcements together to avoid an extra round trip. */
  const [profileResult,announcementResult]=await Promise.all([
   session
    ? client.from("ka_profiles").select("role,approved").eq("id",session.user.id).maybeSingle()
    : Promise.resolve({data:null,error:null}),
   client.from("ka_creator_announcements").select("id,title,body,created_at").eq("active",true).order("created_at",{ascending:false}).limit(3)
  ]);
  if(profileResult.error)throw profileResult.error;
  const profile=profileResult.data;
  const announcements=announcementResult.data;
  if(announcementResult.error)console.warn("Knight Academy announcements:",announcementResult.error);
  function buildAnnouncementBox(){
   if(!announcements?.length)return null;
   const box=document.createElement("aside");box.id="kaGlobalAnnouncements";box.dir="rtl";
   box.style.cssText="position:relative;z-index:9997;width:min(1100px,94%);margin:12px auto;padding:14px 18px;border:1px solid #d8b96f;border-radius:14px;background:#fff8e8;color:#26334a;font:13px/2 Vazirmatn,Tahoma,sans-serif;box-shadow:0 8px 25px #17243b18";
   const heading=document.createElement("strong");heading.textContent="📢 اطلاعیه‌های آکادمی";box.append(heading);
   announcements.forEach(a=>{const item=document.createElement("article");item.style.cssText="padding-top:8px;margin-top:8px;border-top:1px solid #ead8ad";const title=document.createElement("b");title.textContent=a.title;const body=document.createElement("p");body.style.cssText="margin:2px 0 0;white-space:pre-wrap";body.textContent=a.body;item.append(title,body);box.append(item);});
   return box;
  }
  function renderAnnouncements(target=document.body){
   const box=buildAnnouncementBox();
   if(box)target.prepend(box);
  }
  /* creator.html has its own Creator-only auth gate; the global visitor screen must not overwrite its login form. */
  if(current!=="creator.html"&&systemSettings?.emergency_mode&&(profile?.role!=="creator"||profile?.approved!==true)){
   document.body.innerHTML="";
   document.body.style.cssText="margin:0;min-height:100vh;display:grid;place-items:center;background:#09111e;color:#f4f6fa;font-family:Vazirmatn,Tahoma,sans-serif;padding:22px;box-sizing:border-box";
   const panel=document.createElement("main");panel.dir="rtl";panel.style.cssText="width:min(620px,100%);text-align:center;padding:34px 24px;border:1px solid #8d713b;border-radius:20px;background:#142238;box-shadow:0 18px 50px #0006";
   const title=document.createElement("h1");title.textContent="حالت اضطراری";title.style.cssText="font-size:28px;margin:0 0 14px;color:#e7bd5b";
   const message=document.createElement("p");message.textContent=systemSettings.emergency_message||"آکادمی موقتاً در حال به‌روزرسانی است. لطفاً بعداً دوباره مراجعه کنید.";message.style.cssText="line-height:2;color:#e0e7f1;margin:0;white-space:pre-wrap";
   const creatorButton=document.createElement("button");creatorButton.type="button";creatorButton.textContent="ورود سازنده";creatorButton.style.cssText="display:block;margin:22px auto 0;padding:11px 22px;border:1px solid #e7bd5b;border-radius:10px;background:#e7bd5b;color:#172033;font:inherit;font-weight:700;cursor:pointer";creatorButton.addEventListener("click",()=>{window.location.assign("./creator.html#emergency");});panel.append(title,message,creatorButton);document.body.append(panel);revealPage();return;
  }
  revealPage();
  const announcementRoleAllowed=!!(session&&profile?.approved===true&&(
   profile.role==="creator"||
   (profile.role==="admin"&&systemSettings?.announcements_show_admin===true)||
   (profile.role==="teacher"&&systemSettings?.announcements_show_teacher===true)||
   (profile.role==="student"&&systemSettings?.announcements_show_student===true)
  ));
  if(systemSettings?.announcements_global_visible===true||announcementRoleAllowed)renderAnnouncements();
  if(!session||!profile?.approved)return;
  /* Transparent support-session notice: the creator never receives the user's password or auth session. */
  async function refreshSupportNotice(){
   try{
    const {data,error}=await client.from("ka_support_sessions")
     .select("id,creator_name,status,started_at,ended_at")
     .eq("target_user_id",session.user.id)
     .order("started_at",{ascending:false}).limit(1);
    if(error){console.warn("Knight Academy support notice:",error);return;}
    const item=data?.[0];if(!item)return;
    const existing=document.getElementById("kaSupportSessionNotice");
    if(item.status==="ended"&&Date.now()-new Date(item.ended_at||item.started_at).getTime()>15*60*1000){existing?.remove();return;}
    if(item.status!=="active"&&item.status!=="ended")return;
    const notice=existing||document.createElement("aside");
    notice.id="kaSupportSessionNotice";notice.dir="rtl";
    notice.style.cssText="position:relative;z-index:9998;width:min(1100px,94%);margin:12px auto;padding:13px 16px;border:1px solid #c79b43;border-radius:13px;background:#fff6df;color:#28344a;font:13px/2 Vazirmatn,Tahoma,sans-serif;box-shadow:0 8px 25px #17243b18";
    notice.textContent=item.status==="active"
     ? "🛠️ اطلاعیه ورود اضطراری: "+(item.creator_name||"سازنده آکادمی")+" جلسه پشتیبانی حساب شما را آغاز کرده است. این رویداد ثبت شده و رمز عبور یا نشست ورود شما در اختیار سازنده قرار نمی‌گیرد."
     : "✅ جلسه پشتیبانی سازنده آکادمی پایان یافته است.";
    if(!existing)document.body.prepend(notice);
   }catch(e){console.warn("Knight Academy support notice:",e);}
  }
  await refreshSupportNotice();
  window.setInterval(refreshSupportNotice,30000);
  const {data:flags,error:flagError}=await client.from("ka_creator_feature_flags").select("feature_key,enabled");
  if(flagError)return;
  const enabled=Object.fromEntries((flags||[]).map(x=>[x.feature_key,x.enabled]));
  const heartbeat=()=>client.from("ka_creator_presence").upsert({user_id:session.user.id,last_seen:new Date().toISOString(),current_page:current},{onConflict:"user_id"}).then(()=>{}).catch(()=>{});
  heartbeat();
  window.setInterval(heartbeat,60000);
  document.addEventListener("visibilitychange",()=>{if(!document.hidden)heartbeat();});
  if(profile.role==="admin"){
   const {data:permissions}=await client.rpc("ka_admin_get_my_permissions");
   const allowed=permissions||{};
   if(allowed.dashboard!==true){const section=document.querySelector(".grid");if(section)section.hidden=true;}
   if(allowed.content!==true){const section=document.getElementById("adminContentManagement");if(section)section.hidden=true;}
   if(allowed.staff_management!==true){const section=document.getElementById("staffManagement");if(section)section.hidden=true;}
   if(allowed.rewards!==true){const section=document.getElementById("adminRewards");if(section)section.hidden=true;}
   document.querySelectorAll(".tile").forEach(tile=>{
    const label=tile.textContent||"";
    if(/ثبت.?نام|مدیریت دانش.?آموز/.test(label)&&allowed.staff_management!==true)tile.hidden=true;
    if(/مدیریت محتوا/.test(label)&&allowed.content!==true)tile.hidden=true;
    if(/کارت.?های تلاش|لوح.?های تقدیر/.test(label)&&allowed.rewards!==true)tile.hidden=true;
   });
   const adminStatus=document.getElementById("adminStatus");
   if(adminStatus)adminStatus.textContent="سطح دسترسی این حساب از سوی Creator تنظیم شده است.";
  }

  const rolePage={student:"student.html",teacher:"teacher.html",admin:"admin.html",creator:"creator.html"};
  const pageFeature={"classroom.html":"online_classroom","chat.html":"messaging","exams.html":"exams"};
  const blocked=pageFeature[current];
  if(blocked&&enabled[blocked]===false){location.replace("./"+(rolePage[profile.role]||"index.html"));return;}
  const linkFeatures=[["classroom.html","online_classroom"],["chat.html","messaging"],["exams.html","exams"]];
  document.querySelectorAll("a[href]").forEach(a=>{
   const href=(a.getAttribute("href")||"").split("?")[0].replace("./","").toLowerCase();
   const pair=linkFeatures.find(x=>href===x[0]);
   if(pair&&enabled[pair[1]]===false){a.hidden=true;a.setAttribute("aria-hidden","true");}
  });
  if(enabled.student_groups===false&&current==="chat.html"){
   document.querySelectorAll("button,a,[role=tab]").forEach(el=>{
    const t=(el.textContent||"").trim();
    if(/گروه/.test(t)){el.hidden=true;el.setAttribute("aria-hidden","true");}
   });
  }

 }catch(error){showGateError(error);}
})();