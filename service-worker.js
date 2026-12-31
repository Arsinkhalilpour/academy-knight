const CACHE="knight-public-v3";
const ASSETS=["./academy-site-tools.css","./academy-site-tools.js","./knight-icon.svg","./offline.html"];
self.addEventListener("install",event=>{
 event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll(ASSETS)).then(()=>self.skipWaiting()));
});
self.addEventListener("activate",event=>{
 event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(key=>key!==CACHE).map(key=>caches.delete(key)))).then(()=>self.clients.claim()));
});
self.addEventListener("fetch",event=>{
 const request=event.request;
 if(request.method!=="GET")return;
 const url=new URL(request.url);
 if(url.origin!==self.location.origin)return;
 const cachePromise=caches.open(CACHE);
 const networkPromise=cachePromise.then(cache=>fetch(request).then(response=>{
  if(response.ok&&response.type==="basic")cache.put(request,response.clone());
  return response;
 }));
 event.waitUntil(networkPromise.catch(()=>{}));
 event.respondWith(cachePromise.then(cache=>cache.match(request)).then(cached=>cached||networkPromise).catch(()=>caches.match("./offline.html")));
});