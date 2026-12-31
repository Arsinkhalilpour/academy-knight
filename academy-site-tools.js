(function(){
  if(window.__knightSiteToolsLoaded)return;
  window.__knightSiteToolsLoaded=true;
  const pages=[
    ["صفحه اصلی","index.html","ورود و معرفی آکادمی"],
    ["مرکز فرماندهی","academy-hub.html","اعلان‌ها، برنامه، کتابخانه و امکانات"],
    ["پنل دانش‌آموز","student.html","درس‌ها و فعالیت‌های دانش‌آموز"],
    ["پنل معلم","teacher.html","مدیریت آموزش و کلاس"],
    ["پنل مدیر","admin.html","مدیریت آکادمی"],
    ["پنل سازنده","creator.html","تنظیمات و مدیریت سازنده"],
    ["آزمون‌ها","exams.html","آزمون و نتیجه‌ها"],
    ["پیام‌رسان","chat.html","گفت‌وگوی اعضای آکادمی"],
    ["اعضای آکادمی","members.html","فهرست اعضا"],
    ["کلاس آنلاین","classroom.html","ورود به کلاس مجازی"],
    ["تکمیل پروفایل","complete-profile.html","تکمیل مشخصات حساب"]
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
})();