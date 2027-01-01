// Legends of Eternia: guarda o jogo no aparelho para abrir sem internet
const V='eternia-105',BASE=['./','three.min.js','peerjs.min.js','manifest.webmanifest','icone-192.png','icone-512.png'];
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(V).then(c=>c.addAll(BASE.map(u=>new Request(u,{cache:'no-cache'})))));});
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(l=>Promise.all(l.filter(k=>k.startsWith('eternia-')&&k!==V).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
// a página: tenta a versão nova da internet; se demorar ou não tiver sinal, abre a guardada
async function pagina(ev){
  const c=await caches.open(V),g=await c.match('./');
  const rede=fetch(new Request('./',{cache:'no-cache'})).then(async r=>{if(r.ok)ev.waitUntil(c.put('./',r.clone()).catch(()=>{}));return r;});
  if(!g)return rede;
  ev.waitUntil(rede.catch(()=>{}));
  return Promise.race([rede.then(r=>r.ok?r:g,()=>g),new Promise(s=>setTimeout(()=>s(g),4500))]);
}
self.addEventListener('fetch',ev=>{
  const r=ev.request,u=new URL(r.url),raiz=new URL('./',self.registration.scope);
  if(r.method!=='GET'||u.origin!==location.origin||u.pathname.endsWith('versao.json')||u.pathname.startsWith('/api/'))return;
  if(r.mode==='navigate'){if(u.pathname===raiz.pathname||u.pathname===raiz.pathname+'index.html')ev.respondWith(pagina(ev));return;}
  ev.respondWith(caches.open(V).then(async c=>{const g=await c.match(r,{ignoreSearch:true});if(g)return g;const n=await fetch(r);if(n.ok&&n.status===200)ev.waitUntil(c.put(r,n.clone()).catch(()=>{}));return n;}));
});
