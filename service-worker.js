const CACHE="knight-public-v2";
const ASSETS=["./academy-site-tools.css","./academy-site-tools.js","./knight-icon.svg","./offline.html"];
self.addEventListener("install",event=>{event.waitUntil(caches.open(CACHE).then(c=>c.addAll(ASSETS)).then(()=>self.skipWaiting()));});
self.addEventListener("activate",event=>{event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));});
self.addEventListener("fetch",event=>{const req=event.request;if(req.method!=="GET")return;const url=new URL(req.url);if(url.origin!==self.location.origin)return;const path=url.pathname.split("/").pop();if(["index.html","academy-hub.html","student.html","teacher.html","admin.html","creator.html","exams.html","chat.html","members.html","classroom.html","complete-profile.html","knight-os.html"].includes(path))return;event.respondWith(fetch(req).catch(()=>caches.match(req).then(hit=>hit||caches.match("./offline.html"))));});
