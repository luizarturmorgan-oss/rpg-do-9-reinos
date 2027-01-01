// fotos aproximadas da casa e dos bonecos (não é o Roblox, é só para conferir forma e cor)
const {chromium}=require('playwright');const http=require('http'),fs=require('fs');
const V=__dirname+'/../../roblox/teste/ver.html',W=process.cwd();
(async()=>{const s=http.createServer((q,r)=>{let f=decodeURI(q.url.split('?')[0]);f=f=='/ver.html'?V:W+f;if(!fs.existsSync(f)){r.writeHead(404);return r.end()}r.writeHead(200,{'content-type':f.endsWith('.js')?'text/javascript':f.endsWith('.html')?'text/html':'application/json'});r.end(fs.readFileSync(f))}).listen(0);
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const J=JSON.parse(fs.readFileSync(W+'/casa.json'));
const C={corredor:[[-3,7,31],[-3,5,-20]],cozinha:[[15,8,-3],[32,3,-26]],sala:[[-15,8,30],[-34,3,10]],jantar:[[14,8,31],[34,2,10]],brinq:[[-14,8,-3],[-36,2,-28]],banho:[[20,24,-3],[36,16,-28]],bebe:[[-19,24,-3],[-38,16,-26]],cima:[[-3,23,30],[2,17,-10]],frente:[[30,18,110],[0,12,20]],casal:[[-14,23,8],[-38,17,28]]};
const quais=(process.argv[2]||Object.keys(C).join()).split(',');
await Promise.all([0,1,2].map(async k=>{for(let i=k;i<quais.length;i+=3){const n=quais[i];const p=await b.newPage({viewport:{width:900,height:560}});p.on('pageerror',e=>console.log('ERR',e.message));await p.goto(`http://localhost:${s.address().port}/ver.html`);await p.waitForFunction('window.pronto');
 if(n=='bonecos')await p.evaluate(([L])=>window.grade(L,5,360,{fundo:0x39405c,an:.4}),[J.b]);
 else await p.evaluate(([P,c,fora])=>window.cena2(P,900,560,c[0],c[1],{nev:0x1a2240,ceu:0x101830,cs:0x8fa8ff,sol:[.3,.8,.5],nuv:0x303858,noite:1,fora:0x8f9ccc,am:0x40384a,hf:1.1,br:.8,fov:70,dentro:!fora,lp:90,f0:80,f1:500}),[J.casa.filter(q=>q.n!='Folha'),C[n],n=='frente']);
 await p.screenshot({path:`f_${n}.png`,fullPage:n=='bonecos'});await p.close()}}));await b.close();s.close()})();
