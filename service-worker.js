const CACHE="knight-static-v3";
const ASSETS=[
  "./academy-controls.js",
  "./academy-site-tools.css",
  "./academy-site-tools.js",
  "./theme-v2.css",
  "./knight-icon.svg",
  "./apple-touch-icon.png",
  "./manifest.webmanifest",
  "./offline.html"
];

self.addEventListener("install",event=>{
  event.waitUntil(
    caches.open(CACHE)
      .then(cache=>cache.addAll(ASSETS))
      .then(()=>self.skipWaiting())
  );
});

self.addEventListener("activate",event=>{
  event.waitUntil(
    caches.keys()
      .then(keys=>Promise.all(keys.filter(key=>key!==CACHE).map(key=>caches.delete(key))))
      .then(()=>self.clients.claim())
  );
});

self.addEventListener("fetch",event=>{
  const request=event.request;
  if(request.method!=="GET")return;

  const url=new URL(request.url);
  if(url.origin!==self.location.origin)return;

  const path=url.pathname.split("/").pop();
  const pageNames=[
    "index.html","academy-hub.html","student.html","teacher.html",
    "admin.html","creator.html","exams.html","chat.html","members.html",
    "classroom.html","complete-profile.html","knight-os.html"
  ];
  if(pageNames.includes(path)||request.mode==="navigate")return;

  const isStaticAsset=["script","style","image","font"].includes(request.destination)
    ||/\\.(?:css|js|png|jpe?g|webp|svg|ico|woff2?|ttf|webmanifest)$/i.test(url.pathname);
  if(!isStaticAsset)return;

  const refresh=caches.open(CACHE).then(cache=>
    fetch(request).then(response=>{
      if(response&&response.ok&&response.type==="basic"){
        cache.put(request,response.clone()).catch(()=>{});
      }
      return response;
    })
  ).catch(()=>null);
  event.waitUntil(refresh.then(()=>undefined));
  event.respondWith((async()=>{
    const cache=await caches.open(CACHE);
    const cached=await cache.match(request);
    if(cached)return cached;
    const response=await refresh;
    return response||Response.error();
  })());
});
