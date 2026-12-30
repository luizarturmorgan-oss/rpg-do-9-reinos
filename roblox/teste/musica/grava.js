// toca as músicas do próprio jogo sem alto-falante e grava em arquivo (node grava.js manha,vila…)
const fs=require('fs'),{chromium}=require('playwright'),{execFileSync}=require('child_process');
const L=fs.readFileSync('/home/user/rpg-do-9-reinos/index.html','utf8').split('\n');
const ini=L.findIndex(l=>l.startsWith('const SOM={')),fim=L.findIndex(l=>l.startsWith("['pointerdown','pointerup'")),b0=L.findIndex(l=>l.includes('MÚSICA DE LUTA: guitarra')),b1=L.findIndex((l,i)=>i>b0&&l.startsWith('// ---------- entra na hora'));
const s0=L.findIndex(l=>l.startsWith('INS.sanfona=')),san=L.slice(s0,L.findIndex(l=>l.startsWith('const noForja')));
const pos="self.TEMAS_={aco:TEMAS.aco.bpm,furia:TEMAS.furia.bpm,chefe:TEMAS.chefe.bpm};";
const src=(L.slice(ini,fim).join('\n')+'\n'+L.find(l=>l.startsWith('function novaPista'))).replace('function marcaBatalha','var marcaBatalha=function').replace(/(return 32\*q;)\}\n\/\/ ---- mesa de som/,'$1};\n// ---- mesa de som').replace('async function fazInstr','var fazInstr=async function')+'\n'+san.join('\n')+'\n'+';'+L.slice(b0,b1).join('\n').replace("if(!vez||!tema){","if(self.TM)tema=TEMAS[self.TM];else if(!vez||!tema){")+"\n"+pos+"\n})();\n";
fs.writeFileSync('musica.js',src);
(async()=>{const b=await chromium.launch(),p=await b.newPage();p.on('pageerror',e=>{console.log('ERRO',e.message);process.exit(1);});
 await p.setContent('<script>var dg={};var h1_;</script>');await p.addScriptTag({content:src});
 for(const n of process.argv[2].split(',')){
  const r=await p.evaluate(async n=>{const luta=['aco','furia','chefe'].includes(n),SR=44100;
   let dur;if(luta)dur=32*60/TEMAS_[n]*5;else dur=CALMAS[n].n*60/CALMAS[n].bpm*2;
   const c=new OfflineAudioContext(2,Math.ceil((dur+7)*SR),SR);SOM.b={};SOM.fila=[];SOM.pista=null;SOM.mus=0.8;montaMesa(c);SOM.gMus.gain.value=volMus();SOM.pista=novaPista();SOM.seco=SOM.pista.g;SOM.rev=SOM.pista.r;
   await fazInstr(['piano','manto','caixinha','cordas','koto','flauta',...(INS.sanfona?['sanfona']:[])]);await fazInstr(['tambor','bumbo','caixa','choca','prato','arco','trompa','coro']);
   self.TM=luta?n:null;let t=0.05,k0=0;for(let i=luta?3:0;i<(luta?8:2);i++){if(luta&&i===4)k0=t;t+=luta?marcaBatalha(t,i,n==='chefe'):marcaCalma(n,t,i);}
   SOM.fila.sort((a,b)=>a[0]-b[0]);for(const q of SOM.fila)toca(q[1],q[2],Math.max(0.005,q[0]),q[3],q[4],q[5]);const notas=SOM.fila.length;
   const o=await c.startRendering(),a=Math.round((luta?k0:0)*SR),f=Math.round((luta?t:t+6)*SR),x=o.getChannelData(0),y=o.getChannelData(1);let pico=0,som=0;const s=new Int16Array((f-a)*2);for(let i=a;i<f;i++){pico=Math.max(pico,Math.abs(x[i]),Math.abs(y[i]));som+=x[i]*x[i];}const g=0.89/pico;for(let i=a;i<f;i++){s[(i-a)*2]=x[i]*g*32767;s[(i-a)*2+1]=y[i]*g*32767;}
   const u=new Uint8Array(s.buffer);let z='';for(let i=0;i<u.length;i+=32768)z+=String.fromCharCode.apply(null,u.subarray(i,i+32768));return{notas,pico,rms:Math.sqrt(som/(f-a))*g,seg:(f-a)/SR,z:btoa(z)};},n);
  fs.writeFileSync(n+'.raw',Buffer.from(r.z,'base64'));execFileSync('ffmpeg',['-y','-loglevel','error','-f','s16le','-ar','44100','-ac','2','-i',n+'.raw','-c:a','libvorbis','-q:a','2.5','out/'+n+'.ogg']);fs.unlinkSync(n+'.raw');console.log(n,r.notas,'notas',r.seg.toFixed(1)+'s','pico',r.pico.toFixed(2),'volume',r.rms.toFixed(3),(fs.statSync('out/'+n+'.ogg').size/1024|0)+' KB');}
 await b.close();})();
