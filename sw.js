var C='diary-v25';
var FILES=['./','index.html','manifest.webmanifest','icon-180.png','icon-192.png','icon-512.png','lib/html2canvas.min.js','lib/jspdf.umd.min.js'];
self.addEventListener('install',function(e){e.waitUntil(caches.open(C).then(function(c){return c.addAll(FILES)}).then(function(){return self.skipWaiting()}))});
self.addEventListener('activate',function(e){e.waitUntil(caches.keys().then(function(k){return Promise.all(k.filter(function(x){return x!==C}).map(function(x){return caches.delete(x)}))}).then(function(){return self.clients.claim()}))});
self.addEventListener('fetch',function(e){
  if(e.request.method!=='GET')return;
  if(new URL(e.request.url).origin!==location.origin)return; /* 외부(GitHub 등) 요청은 건드리지 않는다 */
  if(e.request.url.indexOf('/download/')>=0)return; /* 설치 파일은 저장해 두지 않는다 */
  var u=new URL(e.request.url),page=e.request.mode==='navigate'||/(\/|index\.html|sw\.js|manifest\.webmanifest)$/.test(u.pathname);
  if(page&&u.origin===location.origin){ /* 화면 파일은 인터넷이 되면 항상 새 것을 먼저 받는다 */
    e.respondWith(fetch(e.request).then(function(res){if(res&&res.ok){var cp=res.clone();caches.open(C).then(function(c){c.put(e.request,cp)})}return res}).catch(function(){return caches.match(e.request,{ignoreSearch:true}).then(function(r){return r||caches.match('index.html')})}));
    return;
  }
  e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(function(r){
    return r||fetch(e.request).then(function(res){if(res&&res.ok&&u.origin===location.origin){var cp=res.clone();caches.open(C).then(function(c){c.put(e.request,cp)})}return res});
  }));
});
