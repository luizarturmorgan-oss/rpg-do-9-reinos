const {chromium}=require('playwright');const http=require('http'),fs=require('fs');
module.exports=async(tarefas)=>{const s=http.createServer((q,r)=>{const f=__dirname+decodeURI(q.url.split('?')[0]);if(!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':f.endsWith('.js')?'text/javascript':f.endsWith('.html')?'text/html':'application/json'});r.end(fs.readFileSync(f))}).listen(0);
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
for(const t of tarefas){const p=await b.newPage({viewport:t.v||{width:1500,height:900},deviceScaleFactor:t.k||1});p.on('pageerror',e=>console.log('ERR',e.message));p.on('console',m=>m.type()=='error'&&console.log(m.text().slice(0,200)));await p.goto(`http://localhost:${s.address().port}/ver.html?k=${t.k||1}`);await p.waitForFunction('window.pronto');await t.f(p);await p.screenshot({path:t.o,fullPage:!t.v});await p.close()}
await b.close();s.close()};
