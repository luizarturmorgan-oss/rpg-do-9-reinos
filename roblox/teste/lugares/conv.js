// transforma as peças do site em peças do Roblox (caixa, cunha, cilindro, bola)
const fs=require('fs'),ES=2.5;
const MAT={reboco:'Plaster',plank:'WoodPlanks',pedra:'Cobblestone',rocha:'Slate',palha:'Fabric',telha:'RoofShingles',luz:'Neon'};
const V=(a,b,k=1)=>[a[0]+b[0]*k,a[1]+b[1]*k,a[2]+b[2]*k],sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],cr=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],len=a=>Math.hypot(...a),un=a=>{const l=len(a)||1;return[a[0]/l,a[1]/l,a[2]/l];};
module.exports=function(i,o={}){const J=JSON.parse(fs.readFileSync(__dirname+'/f_'+i+'.json')),k=J.k,out=[];const N=J.N,H=J.H,alt=(x,z)=>{const u=Math.max(0,Math.min(N-1.001,x/2.4+N/2)),v=Math.max(0,Math.min(N-1.001,z/2.4+N/2)),a=u|0,b=v|0,f=u-a,g=v-b,h=(p,q)=>H[q*(N+1)+p];return(h(a,b)*(1-f)+h(a+1,b)*f)*(1-g)+(h(a,b+1)*(1-f)+h(a+1,b+1)*f)*g;};
 const hsl=c=>{const r=(c>>16)/255,g=(c>>8&255)/255,b=(c&255)/255,M=Math.max(r,g,b),m=Math.min(r,g,b);return{r,g,b,s:M?(M-m)/M:0,v:M};};
 let peso=0,nome='';const gr={};J.out.forEach(q=>{if(q[5]===2&&q[1][0]==='M'){const n=q[1][2];gr[n]=(gr[n]||0)+1;}});const gc={};
 // t: f(orma), s(tamanho), c(centro), eixos X Y Z, cor, material, transparência
 const poe=(f,s,c,X,Y,Z,cor,mat,tr=0)=>{if(s.some(v=>!(v>0)))return;out.push({f,s:s.map(v=>Math.max(0.06,v)*ES),c:c.map(v=>v*ES),r:[X[0],Y[0],Z[0],X[1],Y[1],Z[1],X[2],Y[2],Z[2]],k:cor,m:mat,t:tr,w:peso,n:nome});};
 const barra=(a,b,r0,cor,mat,q)=>{const d=sub(b,a),L=len(d);if(L<0.02)return;const X=un(d),h=Math.abs(X[1])>0.9?[1,0,0]:[0,1,0],Z=un(cr(X,h)),Y=cr(Z,X);poe(q?'B':'C',[L+r0*0.5,r0*2,r0*2],V(a,d,0.5),X,Y,Z,cor,mat);};
 const tri=(a,b,c,esp,cor,mat)=>{let ab=sub(b,a),ac=sub(c,a),bc=sub(c,b),A=dot(ab,ab),B=dot(ac,ac),C=dot(bc,bc);if(A>B&&A>C){[c,a]=[a,c];}else if(B>C&&B>A){[a,b]=[b,a];}ab=sub(b,a);ac=sub(c,a);bc=sub(c,b);const X=un(cr(ac,ab)),Y=un(cr(bc,X)),Z=un(bc),h=Math.abs(dot(ab,Y));poe('w',[esp,h,Math.abs(dot(ab,Z))],V(a,ab,0.5),X,Y,Z,cor,mat);const m=s=>s.map(v=>-v);poe('w',[esp,h,Math.abs(dot(ac,Z))],V(a,ac,0.5),m(X),Y,m(Z),cor,mat);};
 const TX=J.tx;
 J.out.forEach(q=>{const[kd,f,bb,c0,m,src]=q;if(/T/.test(kd)&&!/shader/.test(kd)&&!o.vidro)return;if(f[0]==='F'&&/M$/.test(kd))return;if(c0<0&&!/shader/.test(kd))return;
  let c=c0<0?(o.sh||0xb07aff):c0;if(kd==='lisoM'&&f[0]==='D'&&c===0xffffff)c=i===0?0x5a4a86:i===10?0xa4dcf4:0x57525e;const base=kd.replace(/[TM]/g,'');if(TX[base]){const t=TX[base];c=((c>>16)*t[0]/255&255)<<16|((c>>8&255)*t[1]/255&255)<<8|((c&255)*t[2]/255&255);}
  if(src===2&&f[0]==='M'&&gr[f[2]]>170){const n=f[2];gc[n]=(gc[n]||0)+1;if(gc[n]%Math.ceil(gr[n]/170))return;}
  const ax=[[m[0],m[1],m[2]],[m[4],m[5],m[6]],[m[8],m[9],m[10]]],sc=ax.map(len);let[X,Y,Z]=ax.map(un);if(dot(cr(X,Y),Z)<0)Z=Z.map(v=>-v);
  const T=(x,y,z)=>[m[0]*x+m[4]*y+m[8]*z+m[12],m[1]*x+m[5]*y+m[9]*z+m[13],m[2]*x+m[6]*y+m[10]*z+m[14]];
  const d=[0,1,2].map(a=>(bb[a+3]-bb[a])*sc[a]),ct=T((bb[0]+bb[3])/2,(bb[1]+bb[4])/2,(bb[2]+bb[5])/2),D=[...d].sort((a,b)=>b-a);
  if(f[0]==='F'&&/shader/.test(kd)&&(i!==0||D[0]<9))return;if(D[0]<(kd==='luz'?0.45:0.7)||D[1]<0.16||D[0]>150)return;
  const top=ct[1]+(Math.abs(X[1])*d[0]+Math.abs(Y[1])*d[1]+Math.abs(Z[1])*d[2])/2;if(top<alt(ct[0],ct[2])-0.1)return;
  if(o.fora&&o.fora(ct,D))return;
  peso=D[0]*D[1]*(1+Math.min(1,D[2]))*(kd==='luz'?26:/^plank|^liso|^rocha/.test(kd)&&f[0]==='B'&&D[1]>0.45&&D[1]<1.6&&D[2]<0.75&&D[0]<4?6:1)*(D[0]>1.5&&D[1]<0.55?3.5:1)*(i===0&&Math.hypot(ct[0],ct[2])<15?9:1);nome=kd+f[0];
  const h=hsl(c);let mat=/shader/.test(kd)?'Neon':MAT[base];
  if(!mat){const e=f[0]==='E'||f[0]==='M';if(h.s>0.3&&h.g>=h.r&&h.g>h.b*1.1&&e)mat='LeafyGrass';else if(h.s<0.16&&h.v<0.85&&D[1]>0.8)mat='Slate';else if(h.r>h.g&&h.g>h.b&&h.s>0.3&&h.v<0.62)mat='Wood';else if(h.r>h.g*1.05&&h.g>h.b*1.6&&h.v>0.7)mat='Metal';else if(D[2]<0.09&&D[1]>0.6&&h.s>0.4)mat='Fabric';else mat='SmoothPlastic';}
  const cx=(bb[0]+bb[3])/2,cz=(bb[2]+bb[5])/2;
  if(f[0]==='B'||f[0]==='F')return poe('B',f[0]==='F'?[d[0],d[1],Math.max(d[2],0.08)]:d,ct,X,Y,Z,c,mat,/shader/.test(kd)?0.35:0);
  if(f[0]==='D')return poe('C',[Math.max(d[2],0.1),d[0],d[1]],ct,Z,X,Y,c,mat,/shader/.test(kd)?0.3:0);
  if(f[0]==='E'){const u=D[0]/D[2]<1.3;if(u){const s=(d[0]+d[1]+d[2])/3;return poe('E',[s,s,s],ct,X,Y,Z,c,mat);}return poe(D[2]<0.3&&D[0]<2?'B':'S',d,ct,X,Y,Z,c,mat);}
  if(f[0]==='C'){const[,r1,r2,h_,n,arc]=f;if(arc<5)return arc>2?poe('B',d,ct,X,Y,Z,c,mat):0;const a=Math.min(r1,r2),b=Math.max(r1,r2),s=(sc[0]+sc[2])/2,L=h_*sc[1];
   if(a>b*0.62){const r=(r1+r2);if(n===4)return poe('B',[r*sc[0]*0.75,L,r*sc[2]*0.75],ct,X,Y,Z,c,mat);return Math.abs(sc[0]-sc[2])>0.25*s?poe('S',[r*sc[0],L*1.15,r*sc[2]],ct,X,Y,Z,c,mat):poe('C',[L,r*s,r*s],ct,Y,Z,X,c,mat);}
   const R=b*s;if(R>2.2&&a<b*0.2&&!o.simples){const F=n===4?4:R>5?8:6,y0=r2>r1?-h_/2:h_/2,p=T(0,-y0,0),of=n===4?Math.PI/4:0;for(let e=0;e<F;e++){const g=e*2*Math.PI/F+of,g2=g+2*Math.PI/F,Rb=b*1.04;tri(p,T(Math.sin(g)*Rb,y0,Math.cos(g)*Rb),T(Math.sin(g2)*Rb,y0,Math.cos(g2)*Rb),0.3,c,mat);}return;}
   const n_=R>1.1?4:R>0.5?3:2;for(let e=0;e<n_;e++){const t=(e+0.5)/n_,r=r2+(r1-r2)*t,y=-h_/2+h_*t;poe('C',[L/n_*1.02,Math.max(0.05,r*2*s),Math.max(0.05,r*2*s)],T(0,y,0),Y,Z,X,c,mat);}return;}
  if(f[0]==='P'){const[,w,h_,p]=f;[1,-1].forEach(s=>{const zz=X.map(v=>-v*s),xx=cr(Y,zz);poe('w',[p*sc[2],h_*sc[1],w/2*sc[0]],T(s*w/4,h_/2,0),xx,Y,zz,c,mat);});return;}
  if(f[0]==='T'){const p=f[3].map(v=>T(...v)),s=(sc[0]+sc[1]+sc[2])/3,r0=f[1]*s,r1=f[2]*s;let L=0,dir=len(sub(p[p.length-1],p[0]));for(let e=1;e<p.length;e++)L+=len(sub(p[e],p[e-1]));if(Math.max(r0,r1)<0.05)return;peso=L*(r0+r1)*2.4;const n_=L<1.2||dir/L>0.97?1:dir/L>0.85?2:4;for(let e=0;e<n_;e++){const a=p[Math.round(e*8/n_)],b=p[Math.round((e+1)*8/n_)],r=r0+(r1-r0)*(e+0.5)/n_;barra(a,b,Math.max(0.05,r),c,mat);}return;}
  if(f[0]==='O'){const[,R,r,arc]=f,s=(sc[0]+sc[1])/2,rt=r*sc[2]||r;if(R*s<0.9)return;const n_=Math.max(5,Math.round((R*s>4?16:10)*arc/6.283));peso*=0.8;for(let e=0;e<n_;e++){const a=arc*e/n_,b=arc*(e+1)/n_,A=T(Math.cos(a)*R,Math.sin(a)*R,0),B_=T(Math.cos(b)*R,Math.sin(b)*R,0),x=un(sub(B_,A)),y=cr(Z,x);poe('B',[len(sub(B_,A))*1.12,r*s*1.8,r*sc[2]*1.8],V(A,sub(B_,A),0.5),x,y,Z,c,mat);}return;}
  if(f[0]==='M'){const[,ra,nt,S]=f;if(ra<0.06&&(nt===216||nt===240)&&d[1]>1.5){const a=T(cx,bb[1],cz),b=T(cx,bb[1]+(bb[4]-bb[1])*0.62,cz),h=d[1];peso=60;barra(a,b,h*0.05,c,'Wood');for(let q=0;q<4;q++){const g=ct[0]+q*1.6,t=h*(0.36+q*0.09),p=[a[0],a[1]+t,a[2]];barra(p,[p[0]+Math.sin(g)*h*0.28,p[1]+h*0.26,p[2]+Math.cos(g)*h*0.28],h*0.024,c,'Wood');}return;}if(/shader/.test(kd)&&/T/.test(kd))return;if(nt>30&&d[1]<d[0]*0.07&&d[0]/d[2]>0.8&&d[0]/d[2]<1.25)return poe('C',[Math.max(d[1],0.15),d[0],d[2]],ct,Y,Z,X,c,mat);if(D[2]<D[0]*0.07||ra>0.78)return poe('B',d,ct,X,Y,Z,c,mat);
   const w=S.map(q=>q?[(q[2]-q[0]),(q[3]-q[1])]:[0,0]),W=Math.max(...w.map(q=>q[0]))||1e-6,Q=Math.max(...w.map(q=>q[1]))||1e-6;const nn=w.map(q=>(q[0]/W+q[1]/Q)/2);
   if(ra>0.38&&ra<0.68&&nn[0]<0.86&&nn[5]<0.86&&nn[2]>0.88){return D[0]/D[2]<1.3?poe('E',Array(3).fill((d[0]+d[1]+d[2])/3),ct,X,Y,Z,c,mat):poe('S',d,ct,X,Y,Z,c,mat);}
   if(ra<(o.oco||0.1)&&D[2]>1&&nt>40){(module.exports.oco=module.exports.oco||[]).push([i,kd,ra,nt,D.map(v=>+v.toFixed(1)),ct.map(v=>+v.toFixed(0)),nn.map(v=>+v.toFixed(2)).join()]);}
   let e=0;const tol=peso>6?0.12:0.3;while(e<6){let g=e;while(g+1<6&&S[g+1]&&S[e]&&Math.abs(nn[g+1]-nn[e])<tol)g++;const L=S.slice(e,g+1).filter(Boolean);if(L.length){const x0=L.reduce((a,b)=>a+b[0],0)/L.length,z0=L.reduce((a,b)=>a+b[1],0)/L.length,x1=L.reduce((a,b)=>a+b[2],0)/L.length,z1=L.reduce((a,b)=>a+b[3],0)/L.length,yh=(bb[4]-bb[1])/6;const wx=(x1-x0)*sc[0],wz=(z1-z0)*sc[2],q=T((x0+x1)/2,bb[1]+yh*(e+g+1)/2,(z0+z1)/2);if(nt>90&&ra<0.6&&wx/wz>0.72&&wx/wz<1.38)poe('C',[yh*(g-e+1)*sc[1],(wx+wz)/2,(wx+wz)/2],q,Y,Z,X,c,mat);else poe('B',[wx,yh*(g-e+1)*sc[1],wz],q,X,Y,Z,c,mat);}e=g+1;}}
 });
 // plantas e pedras do reino, em versão leve
 const I=[[1,0,0],[0,1,0],[0,0,1]],gi=a=>[[Math.cos(a),0,-Math.sin(a)],[0,1,0],[Math.sin(a),0,Math.cos(a)]],esc=(c,f)=>{const q=v=>Math.max(0,Math.min(255,v*f|0));return q(c>>16)<<16|q(c>>8&255)<<8|q(c&255);};let fl=0;
 J.zt.forEach((q,e)=>{const[n,x,z,h,c,d,y]=q;if(Math.hypot(x,z)>R_)return;const a=e*2.4,s=(v,c_)=>poe('E',[v,v,v],c_,...I,0,'x');peso=n==='pedra'?h*h*3:n==='flor'?0.1:h*h*0.6+12;nome=n;
  if(n==='arvore'){barra([x,y-0.3,z],[x,y+h*0.62,z],h*0.045,d>1?d:0x6b4729,'Wood');[[0,0.71,0,0.31,1.02],[0.17,0.59,0.07,0.23,0.9],[-0.15,0.58,0.1,0.22,0.84],[0.02,0.57,-0.18,0.2,0.94]].forEach(b=>poe('E',Array(3).fill(b[3]*2*h),[x+(b[0]*Math.cos(a)+b[2]*Math.sin(a))*h,y+b[1]*h,z+(b[2]*Math.cos(a)-b[0]*Math.sin(a))*h],...I,esc(c,b[4]),'LeafyGrass'));}
  else if(n==='pinheiro'){barra([x,y-0.3,z],[x,y+h*0.3,z],h*0.04,0x4a3426,'Wood');for(let b=0;b<4;b++){const r=h*(0.21-b*0.048),yy=y+h*(0.27+b*0.175);poe('C',[h*0.17,r*2,r*2],[x,yy,z],[0,1,0],[0,0,1],[1,0,0],esc(c,0.8+b*0.12),'LeafyGrass');if(d)poe('C',[h*0.05,r*1.7,r*1.7],[x,yy+h*0.09,z],[0,1,0],[0,0,1],[1,0,0],0xf4f8ff,'Snow');}}
  else if(n==='morta'){barra([x,y-0.3,z],[x+Math.sin(a)*0.5,y+h*0.62,z+Math.cos(a)*0.5],h*0.05,c,'Wood');for(let b=0;b<4;b++){const g=a+b*1.6,t=h*(0.4+b*0.09);barra([x,y+t,z],[x+Math.sin(g)*h*0.24,y+t+h*0.24,z+Math.cos(g)*h*0.24],h*0.022,c,'Wood');}}
  else if(n==='pedra'){const G=gi(a);poe('S',[h*2,h*1.7,h*1.9],[x,y+h*0.3,z],...G,c,'Slate');}
  else if(n==='flor'&&fl++<50)poe('E',[0.24,0.24,0.24],[x,y+0.3,z],...I,c,'SmoothPlastic');});
 {const M=o.max||1700;out.sort((a,b)=>b.w-a.w);if(out.length>M)out.length=M;}return{J,out,alt};};
const R_=124;
if(require.main===module&&process.argv[2]){const r=module.exports(+process.argv[2],{max:1900}),c={};r.out.forEach(q=>{const e=c[q.n]=c[q.n]||[0,1e9];e[0]++;e[1]=Math.min(e[1],q.w)});console.log(process.argv[2],Object.entries(c).sort((a,b)=>b[1][0]-a[1][0]).map(e=>e[0]+':'+e[1][0]+'/'+e[1][1].toFixed(1)).join(' '));}else if(require.main===module){let t=0;for(let i=0;i<11;i++){const r=module.exports(i);t+=r.out.length;const s=[...r.out].sort((a,b)=>b.w-a.w);console.log(i,r.out.length,'peso@1500',(s[1500]||{}).w,'@2000',(s[2000]||{}).w);}console.log(t);(module.exports.oco||[]).forEach(q=>console.log(q.join(' ')));}
