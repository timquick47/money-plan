// Keeps a copy of the app so it opens without internet. It never touches anyone's numbers.
const C='money-plan-79a774aabf',FILES=["./", "index.html", "manifest.webmanifest", "icon-180.png", "icon-512.png", "overpass-400.woff2", "overpass-600.woff2", "overpass-800.woff2"];
self.addEventListener('install',e=>e.waitUntil(caches.open(C).then(c=>c.addAll(FILES)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x.startsWith('money-plan-')&&x!==C).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{const u=new URL(e.request.url);if(e.request.method!=='GET'||u.origin!==location.origin)return;
 e.respondWith(e.request.mode==='navigate'
  ?Promise.race([fetch(e.request).then(r=>r.ok?r:Promise.reject()),new Promise((_,n)=>setTimeout(n,3000))]).catch(()=>caches.match('index.html'))
  :caches.match(e.request).then(r=>r||fetch(e.request).then(r=>{if(r.ok&&u.pathname.includes('/reader/')){const c=r.clone();e.waitUntil(caches.open('reader-1').then(x=>x.put(e.request,c)).catch(()=>{}))}return r})))});
