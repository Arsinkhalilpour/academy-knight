(()=>{if(window.__kaPanelToolkit)return;window.__kaPanelToolkit=true;
const file=(location.pathname.split("/").pop()||"").toLowerCase();
const role=file==="admin.html"?"admin":file==="teacher.html"?"teacher":file==="student.html"||file==="student-tools.html"?"student":file==="creator.html"?"creator":"member";
const cfg={admin:["مرکز فرماندهی مدیر","کارهای مدیریتی"],teacher:["میز کار معلم","کارهای آموزشی"],student:["میز مطالعه من","کارهای درسی"],creator:["میز کار سازنده","کارهای پیگیری"],member:["ابزارهای سریع آکادمی","کارهای من"]}[role];
const key="ka_workspace_v1_"+role;const read=()=>{try{return JSON.parse(localStorage.getItem(key)||"{}")}catch{return {}}};const put=x=>localStorage.setItem(key,JSON.stringify(x));
const main=document.querySelector("main")||document.body;const box=document.createElement("section");box.id="kaPersonalWorkspace";box.className="ka-workspace";
const style=document.createElement("style");style.textContent=".ka-workspace{margin:18px 0;padding:18px;border:1px solid var(--line,#34445b);border-radius:16px;background:var(--panel,#121d2d);color:var(--text,#f4f6fb);font-family:inherit}.ka-workspace h2{font-size:16px;margin:0 0 5px}.ka-workspace p,.ka-w-status{font-size:11px;line-height:2;color:var(--muted,#9eacc0)}.ka-w-grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:12px}.ka-w-card{padding:13px;border-radius:12px;background:var(--panel2,#19283d);min-width:0}.ka-w-card h3{font-size:12px;margin:0 0 8px}.ka-workspace input,.ka-workspace textarea,.ka-workspace select{width:100%;padding:10px;margin:4px 0;border:1px solid var(--line,#34445b);border-radius:9px;background:transparent;color:inherit;font:inherit;font-size:12px}.ka-workspace textarea{min-height:75px}.ka-workspace button{padding:8px 11px;margin:4px 2px;border:0;border-radius:8px;background:var(--gold,#e8bd5b);color:#172033;font:700 11px inherit;cursor:pointer}.ka-w-task{display:flex;align-items:center;gap:7px;padding:6px 0;border-bottom:1px solid var(--line,#34445b);font-size:11px}.ka-w-task input{width:auto}.ka-w-task span{flex:1}.ka-w-task.done span{text-decoration:line-through;opacity:.55}.ka-w-links{display:flex;gap:7px;flex-wrap:wrap}.ka-w-links a{font-size:11px;color:inherit;text-decoration:none;border:1px solid var(--line,#34445b);border-radius:8px;padding:8px}.ka-workspace.large{font-size:1.12em}.ka-workspace.high{filter:contrast(1.2)}@media(max-width:650px){.ka-w-grid{grid-template-columns:1fr}.ka-workspace{padding:13px}}";document.head.append(style);
box.innerHTML='<h2>🧭 '+cfg[0]+'</h2><p>ابزارهای شخصی برای برنامه‌ریزی، جست‌وجو و دسترسی سریع</p><input id="kaWSearch" type="search" placeholder="جست‌وجو در بخش‌های این صفحه…"><div class="ka-w-grid"><div class="ka-w-card"><h3>☑️ '+cfg[1]+'</h3><form id="kaWForm"><input id="kaWTask" maxlength="120" placeholder="کار جدید…"><button>افزودن</button></form><div id="kaWTasks"></div></div><div class="ka-w-card"><h3>🗓️ برنامه هفتگی شخصی</h3><select id="kaWDay"><option>شنبه</option><option>یکشنبه</option><option>دوشنبه</option><option>سه‌شنبه</option><option>چهارشنبه</option><option>پنجشنبه</option><option>جمعه</option></select><input id="kaWPlan" maxlength="160" placeholder="برنامه این روز…"><button id="kaWSavePlan" type="button">ذخیره برنامه</button><div id="kaWPlans" class="ka-w-status"></div></div><div class="ka-w-card" id="kaSharedSchedule"><h3>📅 تقویم برنامه‌های آکادمی</h3><div id="kaSharedScheduleList" class="ka-w-status">در حال دریافت برنامه‌ها…</div><div id="kaSharedScheduleForm" hidden><input id="kaSharedScheduleTitle" maxlength="120" placeholder="عنوان برنامه"><input id="kaSharedScheduleDate" type="datetime-local"><input id="kaSharedScheduleDesc" maxlength="300" placeholder="توضیحات کوتاه"><button id="kaSharedScheduleAdd" type="button">ثبت برنامه آکادمی</button></div><div id="kaSharedScheduleStatus" class="ka-w-status"></div></div><div class="ka-w-card"><h3>📝 دفترچه یادداشت</h3><textarea id="kaWNotes" maxlength="4000" placeholder="یادداشت شخصی…"></textarea><button id="kaWSaveNotes" type="button">ذخیره یادداشت</button><span id="kaWNoteStatus" class="ka-w-status"></span></div><div class="ka-w-card"><h3>⚙️ دسترس‌پذیری و میان‌برها</h3><button id="kaWSize" type="button">اندازه نوشته: عادی</button><button id="kaWContrast" type="button">کنتراست بیشتر</button><div id="kaWLinks" class="ka-w-links"></div><div class="ka-w-status">این اطلاعات فقط در همین مرورگر ذخیره می‌شود.</div></div></div>';
const footer=main.querySelector("footer");if(footer)main.insertBefore(box,footer);else main.append(box);
const $=id=>box.querySelector("#"+id);let data=read(),tasks=Array.isArray(data.tasks)?data.tasks:[],plan=data.plan||{};
function render(){const el=$("kaWTasks");el.innerHTML="";if(!tasks.length){el.textContent="هنوز کاری ثبت نشده.";return}tasks.forEach((t,i)=>{const row=document.createElement("label");row.className="ka-w-task"+(t.done?" done":"");const c=document.createElement("input");c.type="checkbox";c.checked=!!t.done;c.onchange=()=>{t.done=c.checked;put({...read(),tasks});render()};const s=document.createElement("span");s.textContent=t.text;const d=document.createElement("button");d.type="button";d.textContent="حذف";d.onclick=()=>{tasks.splice(i,1);put({...read(),tasks});render()};row.append(c,s,d);el.append(row)})}
$("kaWForm").onsubmit=e=>{e.preventDefault();const v=$("kaWTask").value.trim();if(!v)return;tasks.unshift({text:v,done:false});put({...read(),tasks});$("kaWTask").value="";render()};render();
function renderPlan(){$("kaWPlans").textContent=Object.entries(plan).filter(x=>x[1]).map(x=>x[0]+" : "+x[1]).join(" • ")||"برنامه‌ای ثبت نشده."}
$("kaWSavePlan").onclick=()=>{const v=$("kaWPlan").value.trim();if(!v)return;plan[$("kaWDay").value]=v;put({...read(),plan});$("kaWPlan").value="";renderPlan()};renderPlan();
$("kaWNotes").value=data.notes||"";$("kaWSaveNotes").onclick=()=>{put({...read(),notes:$("kaWNotes").value});$("kaWNoteStatus").textContent="ذخیره شد ✓"};
let large=!!data.large,high=!!data.high;function prefs(){box.classList.toggle("large",large);box.classList.toggle("high",high);$("kaWSize").textContent="اندازه نوشته: "+(large?"درشت":"عادی");$("kaWContrast").textContent=high?"کنتراست عادی":"کنتراست بیشتر";put({...read(),large,high})}prefs();$("kaWSize").onclick=()=>{large=!large;prefs()};$("kaWContrast").onclick=()=>{high=!high;prefs()};
const links={admin:[["اعضای آکادمی","members.html"],["پیام‌رسان","chat.html"],["آزمون‌ها","exams.html"]],teacher:[["آزمون‌ها","exams.html"],["اعضا","members.html"],["پیام‌رسان","chat.html"],["کلاس آنلاین","classroom.html"]],student:[["آزمون‌ها","exams.html"],["ابزارهای دانش‌آموز","student-tools.html"],["پیام‌رسان","chat.html"],["اعضا","members.html"]],creator:[["اعضا","members.html"],["پیام‌رسان","chat.html"],["آزمون‌ها","exams.html"],["پنل مدیر","admin.html"]],member:[["اعضا","members.html"],["پیام‌رسان","chat.html"]]}[role];links.forEach(([t,h])=>{const a=document.createElement("a");a.href="./"+h;a.textContent=t;$("kaWLinks").append(a)});
$("kaWSearch").oninput=e=>{const q=e.target.value.trim().toLocaleLowerCase("fa");main.querySelectorAll("section,article").forEach(el=>{if(el===box||box.contains(el))return;el.hidden=!!q&&!el.textContent.toLocaleLowerCase("fa").includes(q)})};
async function loadSharedSchedule(){
 const list=$("kaSharedScheduleList"),form=$("kaSharedScheduleForm"),status=$("kaSharedScheduleStatus");
 if(!window.supabase?.createClient){list.textContent="اتصال برنامه آکادمی در دسترس نیست.";return;}
 try{
  const client=window.supabase.createClient("https://rdsermutogewhcdsyoon.supabase.co","sb_publishable_kyb2J2B3KoT2fScPaz6xRQ_eBOSwiqi");
  const {data:{session}}=await client.auth.getSession();
  if(!session){list.textContent="برای دیدن برنامه‌ها وارد حساب شو.";return;}
  const {data:profile,error:pe}=await client.from("ka_profiles").select("role,approved").eq("id",session.user.id).single();
  if(pe||!profile?.approved){list.textContent="دسترسی به برنامه‌ها تأیید نشد.";return;}
  if(["admin","teacher","creator"].includes(profile.role))form.hidden=false;
  async function refresh(){
   const {data,error}=await client.from("ka_class_schedules").select("id,title,description,scheduled_at").order("scheduled_at",{ascending:true}).limit(30);
   if(error)throw error;list.innerHTML="";
   if(!data?.length){list.textContent="هنوز برنامه‌ای ثبت نشده است.";return;}
   data.forEach(item=>{const row=document.createElement("div");row.style.cssText="padding:7px 0;border-bottom:1px solid var(--line,#34445b)";const title=document.createElement("b");title.textContent=item.title+" — ";const date=document.createElement("span");date.textContent=new Date(item.scheduled_at).toLocaleString("fa-IR",{dateStyle:"medium",timeStyle:"short"});const desc=document.createElement("div");desc.textContent=item.description||"";row.append(title,date,desc);list.append(row)});
  }
  await refresh();
  $("kaSharedScheduleAdd").onclick=async()=>{const title=$("kaSharedScheduleTitle").value.trim(),raw=$("kaSharedScheduleDate").value,description=$("kaSharedScheduleDesc").value.trim();if(!title||!raw){status.textContent="عنوان و تاریخ را وارد کن.";return;}const btn=$("kaSharedScheduleAdd");btn.disabled=true;const {error}=await client.from("ka_class_schedules").insert({title,description,scheduled_at:new Date(raw).toISOString(),created_by:session.user.id});btn.disabled=false;if(error){status.textContent="ثبت ناموفق بود: "+error.message;return;}status.textContent="برنامه ثبت شد ✓";$("kaSharedScheduleTitle").value="";$("kaSharedScheduleDate").value="";$("kaSharedScheduleDesc").value="";await refresh();};
 }catch(error){list.textContent="دریافت برنامه‌ها ناموفق بود: "+(error.message||"خطای نامشخص");}
}
loadSharedSchedule();
async function checkSupportNotice(){
 if(role==="creator"||!window.supabase?.createClient)return;
 try{
  const client=window.__kaSupportNoticeClient||(window.__kaSupportNoticeClient=window.supabase.createClient("https://rdsermutogewhcdsyoon.supabase.co","sb_publishable_kybJ2B3KoT2fScPaz6xRQ_eBOSwiqi"));
  const {data:{session}}=await client.auth.getSession();
  if(!session)return;
  const {data,error}=await client.from("ka_support_sessions").select("id,creator_name,started_at").eq("target_user_id",session.user.id).eq("status","active").order("started_at",{ascending:false}).limit(1).maybeSingle();
  let notice=document.getElementById("kaSupportNotice");
  if(error||!data){notice?.remove();return;}
  if(!notice){
   notice=document.createElement("section");notice.id="kaSupportNotice";
   notice.style.cssText="margin:14px 0;padding:13px 15px;border:1px solid #b58b3c;border-radius:12px;background:#fff4d8;color:#543d12;font:12px/2 inherit";
   notice.setAttribute("role","status");notice.setAttribute("aria-live","polite");
   const anchor=document.querySelector("main")||document.body;anchor.insertBefore(notice,anchor.firstChild);
  }
  notice.textContent="🛠️ اطلاع‌رسانی پشتیبانی: "+(data.creator_name||"سازنده آکادمی")+" اکنون یک جلسه پشتیبانی فقط‌خواندنی برای حساب شما دارد. رمز عبور، پیام‌های خصوصی، یادداشت‌ها و فایل‌های خصوصی شما در این نمای پشتیبانی نمایش داده نمی‌شوند.";
 }catch(e){}
}
checkSupportNotice();
setInterval(checkSupportNotice,15000);
})();