(function(){
  if(window.__knightSiteToolsLoaded)return;
  window.__knightSiteToolsLoaded=true;
  const pages=[
    ["صفحه اصلی","index.html","ورود و معرفی آکادمی"],
    ["مرکز فرماندهی","academy-hub.html","اعلان‌ها، برنامه، کتابخانه و امکانات"],
    ["KNIGHT OS","knight-os.html","میزکار یکپارچه، یادداشت‌ها و فهرست کارها"],
    ["پنل دانش‌آموز","student.html","درس‌ها و فعالیت‌های دانش‌آموز"],
    ["پنل معلم","teacher.html","مدیریت آموزش و کلاس"],
    ["پنل مدیر","admin.html","مدیریت آکادمی"],
    ["پنل سازنده","creator.html","تنظیمات و مدیریت سازنده"],
    ["آزمون‌ها","exams.html","آزمون و نتیجه‌ها"],
    ["پیام‌رسان","chat.html","گفت‌وگوی اعضای آکادمی"],
    ["اعضای آکادمی","members.html","فهرست اعضا"],
    ["کلاس آنلاین","classroom.html","ورود به کلاس مجازی"],
    ["تکمیل پروفایل","complete-profile.html","تکمیل مشخصات حساب"],
    ["وضعیت سامانه","status.html","بررسی سلامت سرویس‌ها"]
  ];
  const faqs=[
    ["چطور وارد پنل خودم شوم؟","از صفحه اصلی وارد حساب شوید؛ آکادمی بر اساس نقش تأییدشده، پنل مناسب را باز می‌کند."],
    ["اگر رمز عبورم را فراموش کردم چه کنم؟","در صفحه ورود، گزینه «رمز عبورم را فراموش کرده‌ام» را بزنید و ایمیل حساب را وارد کنید."],
    ["چرا بعضی بخش‌ها برای من باز نمی‌شود؟","دسترسی‌ها بر اساس نقش و تأیید حساب کنترل می‌شوند. برای پیگیری از بخش درخواست پشتیبانی در مرکز فرماندهی استفاده کنید."],
    ["چطور اعلان‌ها و برنامه کلاس را ببینم؟","از مرکز فرماندهی وارد بخش اعلان‌ها یا برنامه شوید."],
    ["چطور ظاهر سایت را تغییر بدهم؟","از همین ابزار، حالت شب، اندازه متن و کنتراست را تغییر دهید. تنظیمات روی همین دستگاه ذخیره می‌شوند."]
  ];
  const el=(tag,cls,text)=>{const n=document.createElement(tag);if(cls)n.className=cls;if(text!==undefined)n.textContent=text;return n;};
  const launcher=el("button","","⚙ ابزارهای سایت");launcher.id="ka-tools-launcher";launcher.type="button";launcher.setAttribute("aria-expanded","false");launcher.setAttribute("aria-controls","ka-tools-panel");
  const panel=el("section");panel.id="ka-tools-panel";panel.setAttribute("aria-label","ابزارهای سایت");
  const head=el("div","ka-tools-head");head.append(el("strong","","ابزارهای آکادمی"));const close=el("button","ka-tools-close","بستن");close.type="button";head.append(close);panel.append(head);
  const searchLabel=el("label","ka-tools-label","جست‌وجوی سریع بخش‌ها  ·  میانبر Ctrl/⌘ + K");panel.append(searchLabel);
  const search=el("input","ka-tools-search");search.type="search";search.placeholder="مثلاً آزمون، کلاس، دانش‌آموز...";search.setAttribute("aria-label","جست‌وجوی بخش‌های آکادمی");panel.append(search);
  const results=el("div","ka-tools-results");results.setAttribute("aria-live","polite");panel.append(results);
  const settingsLabel=el("span","ka-tools-label","تنظیمات نمایش");panel.append(settingsLabel);
  const actions=el("div","ka-tools-actions");panel.append(actions);
  const faqTitle=el("span","ka-tools-label","راهنما و پرسش‌های پرتکرار");panel.append(faqTitle);
  const faq=el("div","ka-tools-faq");faqs.forEach(([q,a])=>{const d=el("details");const s=el("summary","",q);d.append(s,el("p","",a));faq.append(d);});panel.append(faq);
  const help=el("a","ka-tools-result","✉ رفتن به مرکز فرماندهی و پشتیبانی");help.href="./academy-hub.html";panel.append(help);
  const top=el("button","","↑");top.id="ka-tools-top";top.type="button";top.title="رفتن به بالای صفحه";top.setAttribute("aria-label","رفتن به بالای صفحه");
  document.body.append(launcher,panel,top);
  function setPref(key,on){try{localStorage.setItem("ka_site_"+key,on?"1":"0");}catch(e){}}
  function getPref(key){try{return localStorage.getItem("ka_site_"+key)==="1";}catch(e){return false;}}
  function applyPrefs(){document.documentElement.classList.toggle("ka-dark-mode",getPref("dark"));document.body.classList.toggle("ka-large-text",getPref("large"));document.body.classList.toggle("ka-high-contrast",getPref("contrast"));}
  function addToggle(label,key){const b=el("button","ka-tools-action",label);b.type="button";b.addEventListener("click",()=>{setPref(key,!getPref(key));applyPrefs();b.setAttribute("aria-pressed",String(getPref(key)));});b.setAttribute("aria-pressed",String(getPref(key)));actions.append(b);return b;}
  addToggle("🌙 حالت شب","dark");addToggle("🔎 متن بزرگ‌تر","large");addToggle("◐ کنتراست بیشتر","contrast");
  const reset=el("button","ka-tools-action","↺ بازنشانی نمایش");reset.type="button";reset.addEventListener("click",()=>{["dark","large","contrast"].forEach(k=>setPref(k,false));applyPrefs();actions.querySelectorAll("button").forEach(b=>b.setAttribute("aria-pressed","false"));});actions.append(reset);
  function renderResults(term){results.replaceChildren();const q=term.trim().toLocaleLowerCase("fa");const matches=pages.filter(p=>!q||(p.join(" ").toLocaleLowerCase("fa").includes(q)));if(!matches.length){results.append(el("div","ka-tools-result","نتیجه‌ای پیدا نشد."));return;}matches.slice(0,8).forEach(([name,url,desc])=>{const a=el("a","ka-tools-result");a.href="./"+url;a.append(el("strong","",name),el("span","", " — "+desc));results.append(a);});}
  renderResults("");search.addEventListener("input",()=>renderResults(search.value));
  function open(){panel.classList.add("open");launcher.setAttribute("aria-expanded","true");setTimeout(()=>search.focus(),30);}
  function shut(){panel.classList.remove("open");launcher.setAttribute("aria-expanded","false");}
  launcher.addEventListener("click",()=>panel.classList.contains("open")?shut():open());close.addEventListener("click",shut);
  document.addEventListener("keydown",e=>{if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==="k"){e.preventDefault();open();}if(e.key==="Escape")shut();});
  window.addEventListener("scroll",()=>top.classList.toggle("visible",window.scrollY>450),{passive:true});
  top.addEventListener("click",()=>window.scrollTo({top:0,behavior:"smooth"}));
  applyPrefs();

  // Personal tools: favorites, recent pages, reminders, browser notifications and install prompt.
  const store=(k,v)=>{try{localStorage.setItem("ka_"+k,JSON.stringify(v));}catch(e){}};
  const read=(k,d=[])=>{try{return JSON.parse(localStorage.getItem("ka_"+k)||"null")??d;}catch(e){return d;}};
  const current={name:document.title.replace(/\\s*[|·].*$/,"").trim()||"صفحه آکادمی",url:location.pathname.split("/").pop()||"index.html"};
  let recent=read("recent",[]).filter(x=>x.url!==current.url);recent.unshift({...current,at:Date.now()});store("recent",recent.slice(0,12));
  const toolsExtra=el("div","ka-tools-extra");
  const favBtn=el("button","ka-tools-action","☆ افزودن این صفحه به علاقه‌مندی‌ها");favBtn.type="button";
  const favorites=read("favorites",[]);
  const isFav=favorites.some(x=>x.url===current.url);favBtn.textContent=isFav?"★ حذف از علاقه‌مندی‌ها":"☆ افزودن این صفحه به علاقه‌مندی‌ها";
  favBtn.addEventListener("click",()=>{let a=read("favorites",[]);const i=a.findIndex(x=>x.url===current.url);if(i>=0)a.splice(i,1);else a.unshift(current);store("favorites",a);favBtn.textContent=i>=0?"☆ افزودن این صفحه به علاقه‌مندی‌ها":"★ حذف از علاقه‌مندی‌ها";renderPersonal();});
  toolsExtra.append(favBtn);
  const personalTitle=el("span","ka-tools-label","دسترسی‌های شخصی");toolsExtra.append(personalTitle);
  const personalList=el("div","ka-tools-results");toolsExtra.append(personalList);
  function renderPersonal(){personalList.replaceChildren();const groups=[["★ علاقه‌مندی‌ها",read("favorites",[])],["◷ بازدیدهای اخیر",read("recent",[]).filter(x=>x.url!==current.url)]];groups.forEach(([label,items])=>{personalList.append(el("div","ka-tools-label",label));if(!items.length)personalList.append(el("div","ka-tools-result","هنوز موردی ثبت نشده است."));items.slice(0,6).forEach(x=>{const a=el("a","ka-tools-result",x.name);a.href="./"+x.url;personalList.append(a);});});}
  renderPersonal();panel.append(toolsExtra);
  const reminderTitle=el("span","ka-tools-label","⏰ یادآور شخصی");panel.append(reminderTitle);
  const reminderForm=el("div","ka-tools-reminder");
  const reminderText=el("input","ka-tools-search");reminderText.placeholder="عنوان یادآور";reminderText.maxLength=100;
  const reminderDate=el("input","ka-tools-search");reminderDate.type="datetime-local";
  const reminderAdd=el("button","ka-tools-action","＋ ثبت یادآور");reminderAdd.type="button";
  const reminderList=el("div","ka-tools-results");
  reminderForm.append(reminderText,reminderDate,reminderAdd,reminderList);panel.append(reminderForm);
  function renderReminders(){reminderList.replaceChildren();const arr=read("reminders",[]).sort((a,b)=>a.when-b.when);if(!arr.length)reminderList.append(el("div","ka-tools-result","یادآوری ثبت نشده است."));arr.forEach((r,i)=>{const row=el("div","ka-tools-result");row.textContent=r.title+" — "+new Date(r.when).toLocaleString("fa-IR");const del=el("button","ka-tools-close","حذف");del.type="button";del.addEventListener("click",()=>{const a=read("reminders",[]);a.splice(i,1);store("reminders",a);renderReminders();});row.append(del);reminderList.append(row);});}
  reminderAdd.addEventListener("click",async()=>{const title=reminderText.value.trim(),when=new Date(reminderDate.value).getTime();if(!title||!Number.isFinite(when)||when<Date.now()){reminderList.textContent="عنوان و زمان آینده را درست وارد کن.";return;}const a=read("reminders",[]);a.push({title,when,notified:false});store("reminders",a);reminderText.value="";reminderDate.value="";renderReminders();if("Notification"in window&&Notification.permission==="default"){try{await Notification.requestPermission();}catch(e){}}});
  renderReminders();
  function checkReminders(){const a=read("reminders",[]);let changed=false;a.forEach(r=>{if(!r.notified&&r.when<=Date.now()){r.notified=true;changed=true;if("Notification"in window&&Notification.permission==="granted"){try{new Notification("یادآور آکادمی نایت",{body:r.title});}catch(e){}}}});if(changed)store("reminders",a);}
  checkReminders();setInterval(checkReminders,30000);
  const notifyBtn=el("button","ka-tools-action","🔔 فعال‌سازی اعلان‌های مرورگر");notifyBtn.type="button";notifyBtn.addEventListener("click",async()=>{if(!("Notification"in window)){alert("این مرورگر اعلان را پشتیبانی نمی‌کند.");return;}const p=await Notification.requestPermission();notifyBtn.textContent=p==="granted"?"✓ اعلان‌ها فعال‌اند":"اعلان‌ها فعال نشدند";if(p==="granted")new Notification("آکادمی نایت",{body:"اعلان‌های مرورگر فعال شدند."});});actions.append(notifyBtn);
  const pollTitle=el("span","ka-tools-label","📊 نظرسنجی سریع (ذخیره روی همین دستگاه)");panel.append(pollTitle);
  const pollQ=el("div","ka-tools-result","کدام قابلیت را بیشتر استفاده می‌کنی؟");panel.append(pollQ);
  const pollChoices=["درس‌ها و کتابخانه","آزمون‌ها","کلاس آنلاین","پیام‌رسان"];
  const pollBox=el("div","ka-tools-actions");panel.append(pollBox);
  const pollState=read("quick_poll",null);pollChoices.forEach(choice=>{const b=el("button","ka-tools-action",choice);b.type="button";b.disabled=!!pollState;b.addEventListener("click",()=>{store("quick_poll",choice);pollBox.querySelectorAll("button").forEach(x=>x.disabled=true);b.textContent="✓ "+choice;pollQ.textContent="رأی شما ثبت شد. این نظرسنجی فقط روی همین دستگاه ذخیره می‌شود.";});if(pollState===choice)b.textContent="✓ "+choice;pollBox.append(b);});
  // PWA install prompt is offered only when the browser supports it.
  let installEvent=null;window.addEventListener("beforeinstallprompt",e=>{e.preventDefault();installEvent=e;const b=el("button","ka-tools-action","📲 نصب آکادمی مثل اپلیکیشن");b.type="button";b.addEventListener("click",async()=>{if(!installEvent)return;installEvent.prompt();await installEvent.userChoice;installEvent=null;b.remove();});actions.append(b);});
  if("serviceWorker"in navigator&&location.protocol==="https:"){window.addEventListener("load",()=>navigator.serviceWorker.register("./service-worker.js").catch(()=>{}));}

})();