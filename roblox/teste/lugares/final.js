// junta tudo: peças leves, relevo e pontos de cada reino. Saída: Relevo<i>.lua, Lugares.lua e pecas.json
const fs=require('fs'),conv=require('./conv'),ES=2.5,D=process.argv[2]||'out';fs.mkdirSync(D,{recursive:true});
const SRC='/home/user/rpg-do-9-reinos/roblox/src/',CT=fs.readFileSync(SRC+'Continente.lua','utf8');
const nums=t=>(t.match(/-?[\d.]+/g)||[]).map(Number),LUG=nums(CT.match(/C\.LUGAR = (.*)/)[1]),LG=[];for(let i=0;i<LUG.length;i+=2)LG.push([LUG[i],LUG[i+1]]);
const MCOR={// cor do chão no site -> material do terreno
2:{'839c48':'g','98a450':'g','728c42':'g','b0a858':'G','8a7a5c':'r','8a7a58':'s','7d7466':'r','8a8272':'r','c8b280':'s'},
3:{'347238':'l','3f8440':'l','5a5a44':'r','5a9a46':'g','5a6a3a':'l','5f6a5a':'r','4a6a58':'r','78bc58':'g','8ace62':'g','a8a878':'s'},
4:{'4e4944':'C','746c63':'p','625c55':'C','8a8178':'p','c6d2e0':'n','b4c2d4':'n','3a2018':'v','7a7a80':'r'},
6:{'84684e':'S','6c5444':'L','5c4a42':'L','9a7a58':'S','6a5850':'L','e8e4e4':'n','2a1a16':'b','7a685c':'r'},
7:{'584444':'L','483a3e':'b','2a2022':'b','5a2210':'b','6e5450':'L','40221a':'b','3a2420':'b'},
8:{'5e7268':'l','7a8a80':'l','645e70':'a','3c3a48':'a','5a5a6c':'a','24222c':'b'},
9:{'c8c8a0':'s','a8b498':'s','9ac0a8':'k','a89a80':'r','5f7a80':'r','ecdcae':'s','d8c898':'s'},
10:{'f2f7fc':'n','e2ecf6':'n','ffffff':'n','b6cfe2':'i','bfe0f0':'I','9cc4dc':'i','8fb8d4':'i','7fa8c6':'i'},
11:{'7a785c':'r','6a6e4c':'g','74736a':'r','e2e7e8':'n','616163':'C','55565a':'C','4c4e53':'C','eef1f2':'n','6f6e68':'r','4a5458':'r'}};
const TERRA={2:'s',3:'s',6:'s',7:'S',8:'C',10:'c',11:'c'},LAJE={7:'p',8:'p'};
const AGUA={2:-0.32,3:-0.35,8:-0.55,11:-0.75},LAVA={6:-0.45,7:-0.55},OFF={5:-24,9:14};
const FIXA={0:{C:0x4a4556,l:0x3c5044,c:0x857490,M:0x6e5f58},1:{g:0x7c9a42,b:0x382c2a,L:0x54463f,c:0xb8a88e,M:0x9a7048},3:{l:0x5c8440,g:0x7c9c46},4:{C:0x6a6058,p:0x857a6c,n:0xd2dcea,c:0x9a8e7c},7:{L:0x66504e,b:0x46302e,p:0x7a6866,S:0x625050},10:{n:0xf6fbff,i:0xbcdcf2,I:0xc4ecfa,c:0xc2ccda},5:{g:0x7cab42,t:0xf4f8ff,c:0xe8dfca}};const ALT=q=>26*Math.pow(1-(q-6.5)/23.5,1.55)-0.5;
const NOMES=['Central','Valdoria','Garra','Sylvaris','Brumaforte','Aurelion','Drakmor','Nethrak','Nocthar','Thalassia','Nivalgard','Jotunheim'];
const A64='0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_~';
const d2=(x,z,a,b)=>Math.hypot(x-a,z-b),seg=(x,z,a,b)=>{const dx=b[0]-a[0],dz=b[1]-a[1],t=Math.max(0,Math.min(1,((x-a[0])*dx+(z-a[1])*dz)/(dx*dx+dz*dz||1)));return d2(x,z,a[0]+dx*t,a[1]+dz*t);},linha=(x,z,p)=>{let m=1e9;for(let i=1;i<p.length;i++)m=Math.min(m,seg(x,z,p[i-1],p[i]));return m;};
const rnd=(s=>()=>((s=(s*16807)%2147483647)/2147483647))(77);
const PECAS={},LL=[];let tot=0,ruins=0;
const estr=CT.match(/C\.ESTRADA = \{([\s\S]*?)\n?\}/)[1].match(/"[^"]+"/g).map(t=>{const v=nums(t),o=[];for(let i=0;i<v.length;i+=2)o.push([v[i]/ES,v[i+1]/ES]);return o;});
const GATE={1:[0,104],2:[-66.8,79.7],3:[-102.4,18.1],4:[-90.1,-52],5:[-35.6,-97.7],6:[35.6,-97.7],7:[90.1,-52],8:[102.4,18.1],9:[66.8,79.7],10:[0,-88],11:[-84,-12]};
for(let i=0;i<12;i++){const k=i-1,off=OFF[i]||0;const J=JSON.parse(fs.readFileSync(__dirname+'/f_'+i+'.json')),N=J.N;
 const op={max:1900,fora:(c,Dm)=>{if(i===1&&Dm[0]>30&&d2(c[0],c[2],-60,-99)<34)return true;if(i===4&&Dm[0]>60)return true;if(i===4&&c[2]<-108&&Math.abs(c[0])>20)return true;return false;},sh:{1:0xff6a1a,6:0xff6a1a,7:0xb060ff}[i]};
 const{out,alt}=conv(i,op),H=J.H.slice(),M=[],SC={};const noRio=(x,z)=>J.faixa.some(f=>f.p[0].length===3&&f.p.every(q=>q[2]<2)&&linha(x,z,f.p)<(typeof f.w==='number'?f.w:3)+0.6);
 // chão
 const ruas=J.ruas.map(r=>({c:r.c,w:r.w,m:r.tex==='terra'?TERRA[i]||'s':LAJE[i]||'c'}));
 if(i===0){for(const g in GATE){const q=GATE[g],n=Math.hypot(...q);ruas.push({c:[[q[0]/n*17,q[1]/n*17],[q[0]*0.97,q[1]*0.97]],w:2.5,m:'c'});}estr.forEach(e=>{if(e.some(q=>Math.hypot(...q)<130))ruas.push({c:e,w:2.6,m:'M'});});}
 const VUL=[-60,-99],LAG=[3,-36];// vulcão e lago de Valdoria, já no centro do reino
 if(i===1)ruas.push({c:[[8,33],[20,16],[28,-14],[24,-60],[8,-104],[0,-140]],w:3,m:'M'},{c:[[22,2],[0,-14],[-26,-54],[-42,-76]],w:2.4,m:'M'});
 for(let b=0;b<=N;b++)for(let a=0;a<=N;a++){const x=(a-N/2)*2.4,z=(b-N/2)*2.4,j=b*(N+1)+a,h=(J.C[j]).toString(16).padStart(6,'0');let m;
  if(i===0)m=Math.sin(x*0.11+1)*Math.cos(z*0.09)+0.5*Math.sin(x*0.23-z*0.19)>0.75?'l':'C';
  else if(i===1){const q=d2(x,z,...VUL);m=q<31?'b':q<37+3*Math.sin(x*0.7+z)?'L':'g';if(q<34){const g=Math.atan2(x-VUL[0],z-VUL[1]);if([-1.7,-0.35,2.2,3.05].some(v=>Math.abs(Math.atan2(Math.sin(g-v+0.06*Math.sin(q*0.5)),Math.cos(g-v+0.06*Math.sin(q*0.5))))*q<1.7))m='v';if(q<5.5)m='v';}if(q<30)H[j]=Math.max(H[j],q<5.5?22.8:ALT(q));}
  else if(i===5)m=H[j]>10?'g':'t';
  else m=(MCOR[i]||{})[h]||(i===10?'I':'r');
  if(i===10&&m==='n'&&a>1&&b>1&&a<N-1&&b<N-1&&Math.hypot(H[j+1]-H[j-1],H[j+N+1]-H[j-N-1])/4.8>0.72)m='i';
  if(J.C[j]){const e=SC[m]=SC[m]||[0,0,0,0];e[0]++;[16,8,0].forEach((b_,q)=>e[q+1]+=J.C[j]>>b_&255);}
  if(LAVA[i]!==undefined&&H[j]<LAVA[i]+0.2&&noRio(x,z)){m='v';H[j]=LAVA[i];}
  if(H[j]>-0.9||i===9)ruas.forEach(r=>{if(linha(x,z,r.c)<r.w+0.35)m=r.m;});
  // montanha muito alta fica mais baixa
  if(H[j]>44&&i!==5)H[j]=44+(H[j]-44)*0.35;M.push(m);}
 const alt2=(x,z)=>{const u=Math.max(0,Math.min(N-1.001,x/2.4+N/2)),v=Math.max(0,Math.min(N-1.001,z/2.4+N/2)),a=u|0,b=v|0,f=u-a,g=v-b,h=(p,q)=>H[q*(N+1)+p];return(h(a,b)*(1-f)+h(a+1,b)*f)*(1-g)+(h(a,b+1)*(1-f)+h(a+1,b+1)*f)*g;},mat=(x,z)=>M[Math.round(z/2.4+N/2)*(N+1)+Math.round(x/2.4+N/2)];
 const obs=J.ob.filter(q=>q[3]===undefined||q[3]===null||q[3]<alt2(q[0],q[1])+3);
 const usados=[];
 const livre=(x,z,r,o={})=>{if(Math.hypot(x,z)>(o.max||98))return false;if(obs.some(q=>d2(x,z,q[0],q[1])<r+q[2]))return false;let a=1e9,b=-1e9;for(let e=0;e<=8;e++){const g=e*0.785,q=e===8?0:r,X=x+Math.sin(g)*q,Z=z+Math.cos(g)*q,h=alt2(X,Z);a=Math.min(a,h);b=Math.max(b,h);if('v'.includes(mat(X,Z)))return false;}if(b-a>(o.des||r*0.32+0.4))return false;if(i===5&&a<10)return false;if(o.baixo&&b>alt2(0,-60)+7)return false;if(AGUA[i]!==undefined&&a<AGUA[i]+0.2)return false;if(i===1&&(d2(x,z,...LAG)<8+r||a<-0.3))return false;return usados.every(u=>d2(x,z,u[0],u[1])>u[2]+(o.sep===undefined?r:o.sep));};
 const acha=(x0,z0,r,o={})=>{for(let f=0;f<3;f++){const O={...o,des:(o.des||r*0.32+0.4)*(1+f)};for(let q=0;q<110;q+=1.2)for(let e=0,n=Math.max(1,q*2|0);e<n;e++){const g=e/n*6.283,x=x0+Math.sin(g)*q,z=z0+Math.cos(g)*q;if(livre(x,z,r,O))return[x,z];}}throw Error('sem lugar '+i+' '+x0+','+z0+' r'+r);};
 const P3=(x,z,y)=>[+(x*ES).toFixed(1),+(((y===undefined?alt2(x,z):y)+off)*ES).toFixed(1),+(z*ES).toFixed(1)],usa=(x,z,r)=>{usados.push([x,z,r]);};
 const npc=n=>J.npcs.find(q=>q[1]===n||q[1].startsWith(n)),L={npc:{}};const limpa=[];
 J.npcs.forEach(n=>usa(n[2],n[3],1.6));
 const ny=q=>P3(q[2],q[3],Math.max(q[4],alt2(q[2],q[3])));
 if(i===0){L.portais={};for(const g in GATE){const q=GATE[g],n=Math.hypot(...q);L.portais[g]=P3(...q);usa(...q,10);usa(q[0]*0.8,q[1]*0.8,4);}
  L.dez=P3(58,6);usa(58,6,9);let q=acha(-48,52,17,{des:9,max:74});L.pvp=P3(...q);usa(...q,17);limpa.push([...q,18]);q=acha(11,91,5,{des:9});L.estabulo=P3(...q);usa(...q,6);limpa.push([...q,5]);L.npc.cavalos=P3(...acha(q[0]-6,q[1],1));q=acha(q[0],q[1],1);const b=npc('Bruxa');q=acha(0,18,1.2);L.npc.bruxa=P3(...q);usa(...q,1);q=[L.pvp[0]/ES+20,L.pvp[2]/ES-8];q=acha(...q,1);L.npc.arena=P3(...q);usa(...q,1);}
 else{
  // portal de volta, perto da entrada
  let q=i===5?acha(0,-30,3.4,{des:3}):acha(9,-92,4,{des:4,max:112});L.portal=P3(...q);usa(...q,8);limpa.push([...q,3.4]);
  if(k>0&&J.ar){L.arena=P3(J.ar[0],J.ar[1],J.ar[2]);usa(J.ar[0],J.ar[1],17);}else{q=acha(...(i===1?[60,48]:[60,40]),13,{des:6});L.arena=P3(...q);L.anel=1;usa(...q,17);limpa.push([...q,14]);}
  if(i<10){const p=npc('Porteiro da Torre');if(p){const a=[J.ar[0]-J.larp.x,J.ar[1]-J.larp.z],n=Math.hypot(...a);const u=a.map(v=>v/n);L.torre=[...P3(p[2]-u[0]*5.2,p[3]-u[1]*5.2,p[4]),+u[0].toFixed(3),+u[1].toFixed(3)];}else{q=[-83,35];L.torre=[...P3(...q),Math.sin(2.6),Math.cos(2.6)].map(v=>+v.toFixed(3));L.torreG=1;usa(...q,16);limpa.push([...q,17]);L.npc.prumo=P3(q[0]-5.4*Math.cos(2.6)*-1+12.6*Math.sin(2.6),q[1]-5.4*Math.sin(2.6)+12.6*Math.cos(2.6));}}
  const pl=i===1?[-30,33]:[0,-20];
  const poeN=(id,n,x,z)=>{const r=n&&npc(n);if(r){L.npc[id]=ny(r);return;}const q=acha(x,z,2.4);L.npc[id]=P3(...q);usa(...q,2.6);if(/ferr|cost/.test(id))(L.banca=L.banca||{})[id]=1;};
  poeN('ferreiro',i===4?'Ferreiro Balgrim':i===7?'Ferreira de Brasa':i===11?'Ferreiro Dorn':'Ferreiro',pl[0]-12,pl[1]-8);poeN('costureira',i===1?'Costureira':0,pl[0]+12,pl[1]-8);
  const g=J.npcs.filter(n=>/^Guard|^Sentinela/.test(n[1]));if(g[0])L.npc.guarda=ny(g[0]);else poeN('guarda',0,6,-50);if(g[1])L.npc.guarda2=ny(g[1]);
  if(i===1){L.npc.chefe=ny(npc('Chefe da Aldeia'));L.npc.aldeao1=ny(J.npcs.filter(n=>n[1]==='Aldeão')[5]);L.npc.aldeao2=ny(npc('Aldeã'));L.npc.aldeao3=ny(npc('Padeira'));const c=npc('Tratador');L.npc.cavalos=ny(c);
   L.poco=P3(-28,33);L.castelo=P3(-46.4,33);L.portao=P3(5,33);q=acha(24,10,2);L.inicio=P3(...q);usa(...q,3);}
  else{const m=J.npcs.filter(n=>/^Morador/.test(n[1]));if(m[0])L.npc.aldeao=ny(m[0]);else poeN('aldeao',0,-6,-36);
   const PD={2:['Colhedora Iúna','Batedor Tork'],3:['Perfumista Naële','Luthier Orin'],4:['Garimpeiro Dunk','Maquinista Hilda'],5:['Costureira Célia','Sineiro Amadeu'],6:['Vidreira Kaya','Historiador Brann'],7:['Foguista Mora','Carcereiro Vask'],8:['Florista Morgana','Relojoeiro Edgar'],9:['Jardineira Marila','Vigia Nuno']}[i];if(PD){L.npc.compra=ny(npc(PD[0]));L.npc.pedido=ny(npc(PD[1]));}}
  if(i===1){const c=npc('Tratador');L.estabulo=P3(c[2]+3,c[3]);limpa.push([c[2]+1,c[3],0]);}
  // acampamentos de monstros espalhados
  L.campos=[];[[-50,-62],[52,-58],[-58,52],[64,4],[-68,-6],[30,74]].forEach(c=>{const q=acha(...c,5,{sep:9,des:2.4,baixo:i!==5});L.campos.push(P3(...q));usa(...q,9);});
  L.solto=[];for(let e=0;e<9;e++){const g=e*0.7+0.3;q=acha(Math.sin(g)*(48+e%3*14),Math.cos(g)*(48+e%3*14),1,{sep:2.5,baixo:i!==5});L.solto.push(P3(q[0],q[1],alt2(...q)+0.9));usa(...q,2);}
 }
 {const MA={1:[['gob',24,67],['cri',38,-73]],2:[['gar',48.4,-65.8]],3:[['syl',56,-50.4]],4:[['bru',64.2,-70.8]],5:[['aur',32.3,5.8]],6:[['dra',58.1,-78.1]],7:[['net',-37.8,-60.6]],8:[['noc',57.1,-80.1]],9:[['tha',33.3,-50.6]],0:[['cen',58,-34]]}[i]||[];L.masm={};MA.forEach(m=>{const q=acha(m[1],m[2],4,{des:3,baixo:i!==5});L.masm[m[0]]=P3(...q);usa(...q,6);limpa.push([...q,2.6]);});if(i===4){const q=acha(2,-16,2);L.npc.escudo=P3(...q);usa(...q,2);}if(i===0)L.viaj=[P3(...acha(-28,20,2.5)),P3(...acha(30,28,2.5))];}
 // peças: tira o que ocupa lugar do jogo e põe na altura certa
 const ruasC=i===0?estr.filter(e=>e.some(q=>Math.hypot(...q)<130)):[];
 let P=out.filter(p=>{const x=p.c[0]/ES,z=p.c[2]/ES,y=p.c[1]/ES,t=Math.max(...p.s)/ES;if(Math.hypot(x,z)>(i===5?132:124)&&t<60)return false;if(limpa.some(l=>d2(x,z,l[0],l[1])<l[2]+Math.min(3,t/2)))return false;if(i===0&&/pedra|E|arvore|C/.test(p.n)&&Math.hypot(x,z)>86&&ruasC.some(e=>linha(x,z,e)<5)&&!Object.values(GATE).some(g=>d2(x,z,...g)<9))return false;if(i===5&&y+off<-3)return false;if(i===1&&p.n==='shaderM')return false;if(i===1&&p.k===0xd9c58a&&d2(x,z,...LAG)<2)return false;return true;});
 if(i===1)P.push({f:'C',s:[0.3,14.4*ES,14.4*ES],c:[3*ES,-0.12*ES,-36*ES],r:[0,0,1,1,0,0,0,1,0],k:0x58c8e8,m:'Neon',t:0.4,n:'poco',w:1e6});
 if(i===7)P.forEach(p=>{if(p.k===0xb060ff&&p.c[1]>100)p.k=0xff6a1a;});
 if(i===9)[[0,-24,30,-17.2],[-46,18,19,-16.2],[48,14,19,-16]].forEach(q=>P.push({f:'S',s:[q[2]*ES,q[2]*1.09*ES,q[2]*ES],c:[q[0]*ES,(q[3]-0.4)*ES,q[1]*ES],r:[1,0,0,0,1,0,0,0,1],k:0x9af0ff,m:'SmoothPlastic',t:0.83,n:'bolha',w:1e6}));
 if(i===3)P.forEach(p=>{if(p.m!=='LeafyGrass')return;const v=[p.k>>16,p.k>>8&255,p.k&255],l=v[0]*.3+v[1]*.6+v[2]*.1,q=[1.02,1.18,0.55].map((f,e)=>Math.max(0,Math.min(255,v[e]*0.5+l*f*0.5|0)));p.k=q[0]<<16|q[1]<<8|q[2];});
 // tiras de lava e cachoeiras
 J.faixa.forEach(f=>{if(f.p[0].length<3)return;const ys=f.p.map(q=>q[2]);if(Math.max(...ys)-Math.min(...ys)<2)return;const lv=f.lava>770,n=lv?6:4,W=typeof f.w==='number'?f.w:2;for(let e=0;e<n;e++){const a=f.p[Math.round(e*(f.p.length-1)/n)],b=f.p[Math.round((e+1)*(f.p.length-1)/n)],d=[b[0]-a[0],b[2]-a[2],b[1]-a[1]],L_=Math.hypot(...d);if(L_<0.3)continue;const Z=d.map(v=>v/L_),X0=[Z[2],0,-Z[0]],lx=Math.hypot(...X0)||1,X=X0.map(v=>v/lx),Y=[Z[1]*X[2]-Z[2]*X[1],Z[2]*X[0]-Z[0]*X[2],Z[0]*X[1]-Z[1]*X[0]];P.push({f:'B',s:[W*2*ES,0.6*ES,L_*1.06*ES],c:[(a[0]+b[0])/2*ES,(a[2]+b[2])/2*ES,(a[1]+b[1])/2*ES],r:[X[0],Y[0],Z[0],X[1],Y[1],Z[1],X[2],Y[2],Z[2]],k:lv?0xff6a1a:0xbfe8f4,m:lv?'Neon':'Glass',t:lv?0:0.35,n:'tira',w:1e6});}});
 // rampas e pisos invisíveis: dá para subir onde o site deixa subir
 J.plat.forEach(p=>{if(p.t===1){let a=[p.x0,p.y0,p.z0],b=[p.x1,p.y1,p.z1];if(i===5&&p.z0<-134&&p.z1>-60){const t=(-134-p.z0)/(p.z1-p.z0);a=[0,p.y0+(p.y1-p.y0)*t,-134];}const d=b.map((v,e)=>v-a[e]),L_=Math.hypot(...d);if(L_<0.05)return;const Z=d.map(v=>v/L_),lx=Math.hypot(Z[2],Z[0])||1,X=[Z[2]/lx,0,-Z[0]/lx],Y=[Z[1]*X[2]-Z[2]*X[1],Z[2]*X[0]-Z[0]*X[2],Z[0]*X[1]-Z[1]*X[0]];if(Y[1]<0.5)return;const c=[0,1,2].map(e=>(a[e]+b[e])/2-Y[e]*0.12);P.push({f:'B',s:[p.w*2*ES,0.24*ES,L_*1.03*ES],c:c.map(v=>v*ES),r:[X[0],Y[0],Z[0],X[1],Y[1],Z[1],X[2],Y[2],Z[2]],k:0xffffff,m:'SmoothPlastic',t:1,n:'piso',w:1e6});}else if(p.t===0&&p.r)P.push({f:'C',s:[0.6,p.r*2*ES,p.r*2*ES],c:[p.x*ES,(p.y-0.12)*ES,p.z*ES],r:[0,0,1,1,0,0,0,1,0],k:0xffffff,m:'SmoothPlastic',t:1,n:'piso',w:1e6});});
 P.forEach(p=>{p.c[1]+=off*ES;});tot+=P.length;
 // colisão: só o que é grande e perto do chão; folhas e enfeites deixam passar
 const q3=v=>+v.toFixed(3);PECAS[i]=P.map(p=>{const R=p.r,dt=R[0]*(R[4]*R[8]-R[5]*R[7])-R[1]*(R[3]*R[8]-R[5]*R[6])+R[2]*(R[3]*R[7]-R[4]*R[6]);if(Math.abs(dt-1)>0.02){ruins++;}const folha=p.m==='LeafyGrass'||p.m==='Fabric'||p.m==='Neon'||p.m==='Snow'||p.m==='Glass'||p.n==='bolha',peq=Math.max(...p.s)<1.6;return[p.f,...p.s.map(q3),...p.c.map(q3),...p.r.map(v=>+v.toFixed(5)),p.k,p.m,p.t,folha||peq?1:0];});
 const esc=H.map(h=>{const v=Math.max(0,Math.min(4095,Math.round((h+off)*ES*4)+800));return A64[v>>6]+A64[v&63];}).join('');
 const PAL={};for(const m in SC)PAL[m]=[1,2,3].reduce((a,q)=>a*256+Math.round(SC[m][q]/SC[m][0]*(i===11||i===6?1:0.94)),0);J.ruas.forEach(r=>{const m=r.tex==='terra'?TERRA[i]||'s':LAJE[i]||'c';if(!SC[m]&&!PAL[m])PAL[m]=[16,8,0].reduce((a,b_)=>a*256+Math.round((r.cor>>b_&255)*0.88),0);});Object.assign(PAL,FIXA[i]||{});delete PAL.v;
 fs.writeFileSync(D+'/Relevo'+i+'.lua','-- Relevo de '+NOMES[i]+', copiado do site por teste/lugares/final.js. Não mexer à mão.\nreturn {\n\tn = '+(N+1)+',\n\tagua = '+(AGUA[i]!==undefined?((AGUA[i]+off)*ES).toFixed(2):i===1?'-0.4':'nil')+',\n\ttipo = "'+(i===5?'ilha':i===4?'caverna':i===9?'fundo':'')+'",\n\tcor = { '+Object.entries(PAL).map(([a,b])=>a+' = 0x'+b.toString(16).padStart(6,'0')).join(', ')+' },\n\th = "'+esc+'",\n\tm = "'+M.join('')+'",\n}\n');
 L.piso=i===5?1:undefined;LL[i]=L;if(process.env.V)console.log(NOMES[i],P.length,JSON.stringify(L).slice(0,1500));}
const lua=v=>v===undefined?'nil':Array.isArray(v)?(v.every(q=>typeof q==='number')&&v.length>=3?v.length===3?'V('+v.join(', ')+')':'{ '+v.join(', ')+' }':'{ '+v.map(lua).join(', ')+' }'):typeof v==='object'?'{ '+Object.entries(v).filter(e=>e[1]!==undefined).map(([a,b])=>(/^\d/.test(a)?'['+a+']':a)+' = '+lua(b)).join(', ')+' }':typeof v==='number'?String(v):JSON.stringify(v);
fs.writeFileSync(D+'/Lugares.lua','-- Onde fica cada coisa nos reinos (posições do site). Feito por teste/lugares/final.js. Não mexer à mão.\nlocal V = Vector3.new\nlocal L: any = {}\n'+LL.map((l,i)=>'L['+i+'] = '+lua(l)).join('\n')+'\nreturn L\n');
fs.writeFileSync(D+'/pecas.json',JSON.stringify(PECAS));console.log('tortas',ruins,'pecas',tot,fs.statSync(D+'/pecas.json').size,'relevo',fs.statSync(D+'/Relevo1.lua').size);
