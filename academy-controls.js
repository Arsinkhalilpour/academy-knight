/* Knight Academy global controls: module gates + approved-user announcements. */
(async function(){
 const URL="https://rdsermutogewhcdsyoon.supabase.co";
 const KEY="sb_publishable_kybJ2B3BKoT2fScPaz6xRQ_eBOSwiqi";
 function loadSdk(){
  if(window.supabase?.createClient)return Promise.resolve();
  return new Promise((resolve,reject)=>{const s=document.createElement("script");s.src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2";s.onload=resolve;s.onerror=reject;document.head.appendChild(s);});
 }
 try{
  await loadSdk();
  const client=window.supabase.createClient(URL,KEY,{auth:{persistSession:true,autoRefreshToken:true,detectSessionInUrl:true,storage:window.localStorage}});
  const {data:{session}}=await client.auth.getSession();
  if(!session)return;
  const [{data:flags,error:flagError},{data:profile}]=await Promise.all([
   client.from("ka_creator_feature_flags").select("feature_key,enabled"),
   client.from("ka_profiles").select("role,approved").eq("id",session.user.id).maybeSingle()
  ]);
  if(flagError||!profile?.approved)return;
  const enabled=Object.fromEntries((flags||[]).map(x=>[x.feature_key,x.enabled]));
  const current=(location.pathname.split("/").pop()||"index.html").toLowerCase();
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
  const {data:announcements}=await client.from("ka_creator_announcements").select("id,title,body,created_at").eq("active",true).order("created_at",{ascending:false}).limit(3);
  if(announcements?.length&&!document.getElementById("kaGlobalAnnouncements")){
   const box=document.createElement("aside");box.id="kaGlobalAnnouncements";box.dir="rtl";
   box.style.cssText="position:relative;z-index:9997;width:min(1100px,94%);margin:12px auto;padding:14px 18px;border:1px solid #d8b96f;border-radius:14px;background:#fff8e8;color:#26334a;font:13px/2 Vazirmatn,Tahoma,sans-serif;box-shadow:0 8px 25px #17243b18";
   const heading=document.createElement("strong");heading.textContent="📢 اطلاعیه‌های آکادمی";box.append(heading);
   announcements.forEach(a=>{const item=document.createElement("article");item.style.cssText="padding-top:8px;margin-top:8px;border-top:1px solid #ead8ad";const title=document.createElement("b");title.textContent=a.title;const body=document.createElement("p");body.style.margin="2px 0 0";body.textContent=a.body;item.append(title,body);box.append(item);});
   document.body.prepend(box);
  }
 }catch(error){console.debug("Knight Academy global controls unavailable:",error);}
})();