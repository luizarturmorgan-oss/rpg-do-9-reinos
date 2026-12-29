const N=11,A=1150,lug=(i,x,y,z)=>{const g=Math.PI/2+(i-1)*2*Math.PI/N,px=Math.cos(g)*A,pz=Math.sin(g)*A,l=[-px/A,-pz/A],rx=[-l[1],l[0]];return [px+rx[0]*x-l[0]*z,y,pz+rx[1]*x-l[1]*z]};
const I=JSON.parse(require('fs').readFileSync('q_i.json')),v={width:1280,height:720};const [tx,tz,fx,fz,rx,rz]=I.tw;const T=(f,r,y)=>[tx+fx*f+rx*r,y,tz+fz*f+rz*r];
const c=(f,...a)=>p=>p.evaluate(async([f,a])=>{const j=await(await fetch(f)).json();cena2(j,1280,720,...a)},[f,a]);
const cx=I.cx;
require('./foto')([
{o:'s_vila.png',k:2,v,f:c('/q_vila.json',lug(1,2,6.5,-119),lug(1,0,9,-60),{ceu:0x3f7fd0,nev:0xc4dcf4,cs:0xffe8c4,sol:[-.55,.62,.75],nuv:0xffffff,fora:0xcfe0f4,am:0x6a6654,br:3.2,ex:1,f0:80,f1:1100})},
{o:'s_torre.png',k:2,v,f:c('/q_torre.json',T(70,15,7),T(30,2,17),{ceu:0x5a5ca0,nev:0xf0a878,cs:0xff9e58,sol:[fx*-.7+rx*.5,.24,fz*-.7+rz*.5],nuv:0xffc09a,fora:0xe0b0a8,am:0x5a4438,br:3,ex:1.05,f0:70,f1:900})},
{o:'s_noite.png',k:2,v,f:c('/q_noite.json',[I0(0),9,I0(1)],[63,8.5,55],{ceu:0x0e1636,nev:0x3a4c86,cs:0x9ab4ff,sol:[.4,.55,-.7],nuv:0x3a4570,noite:1,fora:0x7088c8,am:0x2c3050,br:1.3,ex:1.15,f0:50,f1:700,lp:90,bl:.4})},
{o:'s_sala.png',k:2,v,f:c('/q_sala.json',[cx[0]+14,cx[1]+11,cx[2]+36],[cx[0]-3,cx[1]+4,cx[2]-4],{dentro:1,ceu:0,nev:0x1c1816,cs:0,sol:[0,1,0],nuv:0,fora:0x8a7e88,am:0x3a3434,ex:1.2,f0:30,f1:200,lp:260,bl:.35,hf:1.2})}]).then(()=>process.exit());
function I0(k){return [71,96][k]}
