// fundo da tela inicial (personagem de frente) e do jogo (câmera atrás)
const fs=require('fs'),h=JSON.parse(fs.readFileSync('hero.json')),[x,y,z]=h.q,[a,b]=h.d;
const cor=Object.fromEntries([...fs.readFileSync('/home/user/rpg-do-9-reinos/roblox/src/Relevo1.lua','utf8').match(/cor = (.*)/)[1].matchAll(/(\w) = (0x\w+)/g)].map(m=>[{g:'Grass',l:'LeafyGrass',G:'Ground',M:'Mud',s:'Sand',S:'Sandstone',r:'Rock',L:'Slate',b:'Basalt',c:'Cobblestone',p:'Pavement',v:'CrackedLava'}[m[1]],+m[2]]));
const o={ceu:0x5a9ad8,nev:0xbcd8ee,cs:0xffeccc,sol:[a*.6-.2,.7,b*.6],nuv:0xffffff,fora:0xcfe0f4,am:0x6a6654,br:2.4,ex:1,f0:300,f1:1500,bl:.1,lp:60,cor,rel:1,sm:200};
const J=[];for(const[n,W,H]of[['pc',1280,720],['cel',844,408]])for(const t of[0,1]){const de=t?[x-a*15-b*1.2,y+6.2,z-b*15+a*1.2]:[x+a*9.5,y+1.6,z+b*9.5],pa=t?[x-b*1.2,y+2.1,z+a*1.2]:[x,y+.7,z];
J.push({o:`bg_${n}_${t}.png`,v:{width:W,height:H},f:p=>p.evaluate(async A=>{const j=await(await fetch('/v_1.json')).json(),h=await(await fetch('/hero.json')).json();if(A[5])h.p=h.p;j.p=j.p.concat(h.p);cena3(j,A[0],A[1],A[2],A[3],A[4])},[W,H,de,pa,{...o,fov:t?70:52},t])})}
const g=process.argv[2];require('./foto')(g?J.filter(q=>q.o.includes(g)):J).then(()=>process.exit());
