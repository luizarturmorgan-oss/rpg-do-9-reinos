// ================= FIDELIDADE VISUAL: luz que combina com o céu, água com reflexo, ar, vida e cor =================
{
// cada etapa pode ser desligada sozinha (0) para comparar
const V=window.VIS=Object.assign({luz:1,agua:1,folha:1,ar:1,monte:1,vida:1,cor:1},window.VIS||{});
const CF={solMin:0.36,distSol:52,nevoa:0.30,nevoaIni:14,quente:0xffa552,reflexoDist:42,reflexoTam:0.4,particulas:CPF?90:45};
const cel=!CPF,on=()=>NG>=2&&!dg.on&&CEUG.m.visible,cl01=(a,b,x)=>{x=Math.max(0,Math.min(1,(x-a)/(b-a)));return x*x*(3-2*x);};
// ---- 1. LUZ: a sombra sai do lado do sol (ou da lua) que aparece no céu ----
const dL=new THREE.Vector3(25,45,15).normalize(),dA=new THREE.Vector3(),fria=new THREE.Color(),q0=new THREE.Color(),QU=new THREE.Color(CF.quente),HB=hemiL.color.clone(),LUAC=new THREE.Color(0x9db8ff);
let ouro=0,noite=0;
const zonaSol=()=>!rAt||[1,2,3,4,5].includes(rAt.k);
{const a=climaUpdate;climaUpdate=dt=>{a(dt);if(NG<2||dg.on||!CEUG.m.visible||!V.luz){ouro=noite=0;if(!hemiL.color.equals(HB))hemiL.color.copy(HB);return;}
 const so=SOLSP.material.opacity,lu=LUASP.material.opacity,dia=so>=lu,ab=zonaSol();ouro=ab&&dia?1-cl01(0.12,0.62,CEUG.u.d.value.y):0;noite=ab?cl01(0.3,1,lu)*(dia?0:1):0;
 // cor: sol quente e baixo no fim da tarde, sombra azulada puxada do céu
 sol.color.lerp(QU,ouro*0.75);sol.intensity*=1+0.16*(1-noite)+ouro*0.25+noite*1.15;if(noite)sol.color.lerp(LUAC,noite*0.6);
 fria.copy(PAT.c[1]);const l=Math.max(0.05,(fria.r+fria.g+fria.b)/3);fria.multiplyScalar(1/l);hemiL.color.setRGB(1,1,1).lerp(fria,ab?0.34:0.12);hemiL.intensity*=ab?1.14+noite*0.6-ouro*0.1:1;
 // na troca do sol pela lua as duas estão no horizonte: a luz baixa um instante e a troca não aparece
 if(ab)sol.intensity*=0.45+0.55*cl01(0,0.35,Math.abs(so-lu));};}
function poeSol(){if(!V.luz||!on())return;const u=CEUG.u;if(u.so.value>0.03&&(zonaSol()||rAt&&rAt.k===7)){dA.copy(u.d.value);dA.y=Math.max(CF.solMin,dA.y);dA.normalize();dL.copy(dA);}else dL.set(25,45,15).normalize();
 // a sombra anda em passos do tamanho de um ponto do mapa: as bordas não tremem quando o herói corre
 const t=sol.target.position;sol.position.copy(t).addScaledVector(dL,CF.distSol);sol.updateMatrixWorld();sol.target.updateMatrixWorld();}
// ---- 2. ÁGUA: cor pela fundura, ondas miúdas, céu refletido, sol faiscando e espuma na beira ----
const RF={t:{value:null},m:{value:new THREE.Matrix4()},on:{value:0},ca:{value:new THREE.Color()},cc:{value:new THREE.Color()},so:{value:0},n:{value:RUIG}};
const AGF=`varying vec2 v;varying vec3 wP;uniform vec3 sD,sC,sK,rA,rC;uniform float t,o,e,rO,rS;uniform vec3 a,b;uniform vec3 fogColor;uniform float fogNear,fogFar;varying float fogDepth;uniform sampler2D rT,rN;uniform mat4 rM;
float al(vec2 p){return texture2D(rN,p).r;}float on_(vec2 p){return al(p*.071+vec2(t*.010,t*.006))*.55+al(p*.163-vec2(t*.014,-t*.011))*.3+al(p*.41+vec2(-t*.02,t*.024))*.15;}
void main(){vec3 V=cameraPosition-wP;float D=length(V);V/=D;vec2 p=v;float E=.22,h=on_(p),hx=on_(p+vec2(E,0.))-h,hz=on_(p+vec2(0.,E))-h,lg=1./(1.+D*.035);vec3 N=normalize(vec3(-hx*2.6*lg,1.,-hz*2.6*lg));
float fu=1.,es=0.;
#ifdef LAGO
float r=length(wP.xz-vec2(LGX,LGZ))/LGR;fu=1.-smoothstep(.45,1.,r);float bo=(1.-r)*LGR+(h-.5)*1.1;es=smoothstep(.62,.05,bo)*smoothstep(.34,.62,al(p*.55+vec2(t*.02,0.))*.6+sin(bo*13.+t*1.4)*.2+.2);
#endif
float F=.03+.97*pow(1.-clamp(dot(V,N),0.,1.),4.);vec3 R_=reflect(-V,N);R_.y=abs(R_.y);
vec3 ceu=mix(rC,sK,smoothstep(0.,.3,R_.y));ceu=mix(ceu,rA,smoothstep(.25,.9,R_.y));
#ifdef LAGO
if(rO>0.){vec4 q=rM*vec4(wP,1.);vec2 k=q.xy/q.w+N.xz*.16;vec4 g=texture2D(rT,clamp(k,.002,.998));ceu=mix(ceu,g.rgb,rO);}
#endif
vec3 fundo=mix(b*vec3(.62,.86,.80),a*vec3(.42,.62,.66),fu)*(.42+.75*dot(sK,vec3(.33)))*(.86+.28*h);
vec3 q=mix(fundo,ceu,F);float bs=max(0.,dot(R_,sD));q+=sC*(pow(bs,420.)*9.+pow(bs,60.)*.35)*smoothstep(-.02,.1,sD.y);q=mix(q,vec3(.96,.98,1.)*(.25+.8*dot(sK,vec3(.33))),es*.8);
float g=smoothstep(fogNear,fogFar,fogDepth);gl_FragColor=vec4(mix(q,fogColor,g),mix(clamp(mix(.5,o+.08,fu)+F*.5+es*.5,0.,1.),1.,g*.6));}`;
const AGL=[];const poeAgua=m=>{const u=m.uniforms;if(m.userData.v0||u.e.value<0.12)return;m.userData.v0=m.fragmentShader;Object.assign(u,{rT:RF.t,rM:RF.m,rO:RF.on,rA:RF.ca,rC:RF.cc,rS:RF.so,rN:RF.n});if(m===aguaM.material)m.defines=Object.assign({},m.defines||{},{LAGO:1,LGX:LX.toFixed(2),LGZ:LZ.toFixed(2),LGR:LR.toFixed(2)});AGL.push(m);m.fragmentShader=V.agua?AGF:m.userData.v0;m.needsUpdate=true;};
const varre=()=>S.traverse(o=>{const m=o.material;if(m&&m.isShaderMaterial&&m.uniforms.sK&&m.uniforms.sD&&m.uniforms.e)poeAgua(m);});varre();
{const a=trocaReino;let k=-1;trocaReino=(...x)=>{const r=a(...x),n=rAt?rAt.k:0;if(n!==k){k=n;varre();}return r;};}
let rt=null,rq=0;const rc=new THREE.PerspectiveCamera(),vP=new THREE.Vector3(),vD=new THREE.Vector3(),vT=new THREE.Vector3(),pl=new THREE.Plane(),cp=new THREE.Vector4(),cq=new THREE.Vector4();
function espelho(r0,c){RF.on.value=0;if(!V.agua||NG<3||cel||rAt||!on()||Math.hypot(c.position.x-LX,c.position.z-LZ)>CF.reflexoDist||c.position.y<AG+0.2)return;
 const w=Math.max(64,Math.round(POSG.w*CF.reflexoTam)||400),h=Math.max(64,Math.round(POSG.h*CF.reflexoTam)||225);if(!rt||rt.width!==w||rt.height!==h){if(rt)rt.dispose();rt=new THREE.WebGLRenderTarget(w,h,{type:POSG.hdr?THREE.HalfFloatType:THREE.UnsignedByteType});rq=0;}
 RF.on.value=1;RF.t.value=rt.texture;if(rq++%2&&!V.sempre)return;
 c.getWorldDirection(vD);vP.copy(c.position);vP.y=2*AG-vP.y;vD.y*=-1;rc.position.copy(vP);rc.up.set(0,1,0);rc.lookAt(vT.copy(vP).add(vD));rc.near=c.near;rc.far=160;rc.fov=c.fov;rc.aspect=c.aspect;rc.updateProjectionMatrix();rc.updateMatrixWorld();rc.matrixWorldInverse.copy(rc.matrixWorld).invert();
 RF.m.value.set(.5,0,0,.5,0,.5,0,.5,0,0,.5,.5,0,0,0,1).multiply(rc.projectionMatrix).multiply(rc.matrixWorldInverse);
 // corta tudo o que está abaixo da água
 pl.setComponents(0,1,0,-(AG+0.02)).applyMatrix4(rc.matrixWorldInverse);cp.set(pl.normal.x,pl.normal.y,pl.normal.z,pl.constant);const e=rc.projectionMatrix.elements;cq.set((Math.sign(cp.x)+e[8])/e[0],(Math.sign(cp.y)+e[9])/e[5],-1,(1+e[10])/e[14]);cp.multiplyScalar(2/cp.dot(cq));e[2]=cp.x;e[6]=cp.y;e[10]=cp.z+1-0.003;e[14]=cp.w;
 const ap=[aguaM,capV,fundo,PO].concat(GRAMAS).filter(o=>o.visible);ap.forEach(o=>o.visible=false);const as=R.shadowMap.autoUpdate;R.shadowMap.autoUpdate=false;const pa=ASTRO.position.clone();ASTRO.position.copy(rc.position);ASTRO.updateMatrixWorld(true);R.setRenderTarget(rt);R.clear();r0(S,rc);R.setRenderTarget(null);ASTRO.position.copy(pa);ASTRO.updateMatrixWorld(true);R.shadowMap.autoUpdate=as;ap.forEach(o=>o.visible=true);}
// ---- 3. FOLHA E CAPIM: contra o sol ficam acesos por dentro ----
const FL={value:0};const acende=(M,nome,fr)=>{const a=M.onBeforeCompile;M.onBeforeCompile=s=>{a&&a(s);if(NG<2)return;s.uniforms.fLz=FL;s.fragmentShader='uniform float fLz;\n'+s.fragmentShader.replace('#include <tonemapping_fragment>',`#if NUM_DIR_LIGHTS > 0
{float ct=max(0.,dot(normalize(-vViewPosition),directionalLights[0].direction));gl_FragColor.rgb+=directionalLights[0].color*diffuseColor.rgb*vec3(1.15,1.1,.45)*(pow(ct,3.)*.85+.06)*fLz*${fr};}
#endif
#include <tonemapping_fragment>`);};M.customProgramCacheKey=()=>'acende'+nome+(NG>=2?'L':'');M.needsUpdate=true;};
acende(FMAT,'folha','1.');acende(capV.material,'capim','smoothstep(.0,.06,dot(reflectedLight.directDiffuse,vec3(.33)))');
// ---- 4. AR E MONTANHAS: a distância clareia, e perto do sol o ar fica dourado ----
const F=POSG.fim,U=F.uniforms;Object.assign(U,{vD:{value:null},vI:{value:new THREE.Matrix4()},vC:{value:new THREE.Vector3()},vS:{value:new THREE.Vector3(0,1,0)},vN:{value:new THREE.Color()},vL:{value:new THREE.Color()},vK:{value:0},vB:{value:0},vG:{value:new THREE.Vector3()}});
F.fragmentShader='uniform sampler2D vD;uniform mat4 vI;uniform vec3 vC,vS,vN,vL,vG;uniform float vK,vB;\n'.replace(/^/,'')+F.fragmentShader.replace('c+=(texture2D(b,u).rgb*.55',`if(vK>0.){float dp=texture2D(vD,u).r;if(dp<.999999){vec4 w=vI*vec4(u*2.-1.,dp*2.-1.,1.);vec3 q=w.xyz/w.w-vC;float d=length(q);vec3 r=q/d;float k=vK*(1.-exp(-max(0.,d-${CF.nevoaIni.toFixed(1)})*.013))*exp(-max(0.,vC.y+q.y-vB-3.)*.028);float s=pow(max(0.,dot(r,vS)),5.);c=mix(c,vN+vL*s*.55,clamp(k*(1.+s*(.25+.65*vG.y)),0.,.8));}}
 c+=(texture2D(b,u).rgb*.55`)
// ---- 6. COR: sombras com cor (nunca pretas), claros quentes e contraste de cinema ----
 .replace('c=mix(c,c*c*(3.-2.*c),.2);',`c=mix(c,c*c*(3.-2.*c),mix(.2,.14,vG.x));{float y=dot(c,vec3(.3,.59,.11));vec3 so=mix(vec3(.86,.97,1.20),vec3(.90,.97,1.12),vG.z),lu=mix(vec3(1.02,1.,.985),vec3(1.09,1.,.88),vG.y);vec3 g=c*mix(mix(vec3(1.),so,.62),lu,smoothstep(.04,.5,y));g+=vec3(.010,.014,.026)*(1.-smoothstep(0.,.25,y));g=mix(vec3(dot(g,vec3(.3,.59,.11))),g,1.05-.24*vG.z);c=mix(c,g,vG.x);}`);
F.needsUpdate=true;
{const u=CEUG.u;u.mt={value:0};const m=CEUG.m.material;m.fragmentShader='uniform float mt;\n'+m.fragmentShader.replace('gl_FragColor=vec4(k,1.);',`if(mt>0.&&h<.2){float az=atan(r.x,r.z);for(int i=0;i<3;i++){float j=float(i),w=az*.159155*(1.+0.*j);float e=(texture2D(n,vec2(w*2.+j*.37,.13+j*.31)).r*.62+texture2D(n,vec2(w*7.+j*.21,.57+j*.17)).r*.28+texture2D(n,vec2(w*23.,.31+j*.2)).r*.10);float H=(.155-.042*j)*smoothstep(.22,.78,e)*(.75+.5*e)-.012;float M=smoothstep(H+.0018,H-.0018,h)*mt;float lz=texture2D(n,vec2(w*19.+h*2.3,h*5.+j*.3)).r-.5;vec3 co=mix(c,mix(b*vec3(.50,.60,.70),a*.6,.35),.30+.17*j);co+=s*so*(pow(q,4.)*.22+lz*.10);co=mix(co,c,smoothstep(H,-.01,h)*.55);k=mix(k,co,M);}}
 gl_FragColor=vec4(k,1.);`);m.needsUpdate=true;}
// ---- 5. VIDA: pólen dourado de dia, vaga-lumes à noite ----
const PO=(()=>{const n=CF.particulas,g=new THREE.BufferGeometry(),p=new Float32Array(n*3),r=nz(41);for(let i=0;i<n*3;i++)p[i]=r();g.setAttribute('position',new THREE.BufferAttribute(p,3));const m=new THREE.Points(g,new THREE.ShaderMaterial({transparent:true,depthWrite:false,blending:THREE.AdditiveBlending,uniforms:{t:{value:0},p:{value:new THREE.Vector3()},c:{value:new THREE.Color()},k:{value:1},n:{value:0}},vertexShader:'uniform float t,k,n;uniform vec3 p;varying float a;void main(){vec3 L=vec3(26.,5.,26.),q=position*L+vec3(sin(t*.31+position.y*40.)*.9+t*.22,sin(t*.5+position.x*50.)*.45,cos(t*.27+position.z*30.)*.9);q=mod(q-p+L*.5,L)-L*.5;float d=length(q.xz);q+=p;q.y=p.y+.25+mod(position.y*5.+sin(t*.4+position.x*60.)*.4,5.)*mix(.32,.45,n);vec4 m=modelViewMatrix*vec4(q,1.);gl_Position=projectionMatrix*m;gl_PointSize=min(14.,k*mix(16.,34.,n)/max(1.,-m.z));a=(1.-smoothstep(9.,13.,d))*smoothstep(.6,2.,-m.z)*mix(.55+.45*sin(t*1.3+position.x*90.),pow(.5+.5*sin(t*1.9+position.z*120.),3.),n);}',fragmentShader:'uniform vec3 c;varying float a;void main(){float d=length(gl_PointCoord-.5)*2.;gl_FragColor=vec4(c,max(0.,1.-d)*a);}'}));m.frustumCulled=false;m.visible=false;S.add(m);return m;})();
const DIA=new THREE.Color(0xffe2a0),VAG=new THREE.Color(0xd8ff6a),VM=new THREE.Matrix4();
function prepara(c){const u=CEUG.u,t=performance.now()/1000,o=on(),ab=zonaSol();RF.ca.value.copy(PAT.c[0]);RF.cc.value.copy(PAT.c[2]);u.mt.value=V.monte&&!rAt?1:0;FL.value=V.folha&&o&&ab?(noite?0.25:1)*Math.min(1,u.so.value+0.1):0;
 PO.visible=!!(V.vida&&o&&ab&&(!rAt||rAt.k<6));if(PO.visible){const q=PO.material.uniforms;q.t.value=t;q.p.value.set(px,alturaChao?py:py,pz);q.n.value=noite;q.k.value=(R.domElement.height/720)*2.2;q.c.value.copy(DIA).lerp(VAG,noite).multiplyScalar(noite?1.6:0.45+ouro*0.6);}
 U.vK.value=V.ar&&o?CF.nevoa*(ab?1+ouro*0.7-noite*0.35:0.55):0;U.vG.value.set(V.cor&&NG>=2?(dg.on?0.6:1):0,ouro,noite);if(o){U.vS.value.copy(u.d.value);U.vN.value.copy(PAT.c[2]).lerp(PAT.c[1],0.45);U.vL.value.copy(sol.color).multiplyScalar(u.so.value*(noite?0.12:0.6));U.vB.value=py;}}
{const fg=fimG;fimG=(s,c,w,h,pas)=>{const g=U.vG.value.x;if(s!==S){U.vK.value=0;U.vG.value.x=0;}else{U.vD.value=POSG.rt.depthTexture;U.vC.value.copy(c.position);U.vI.value.copy(VM.multiplyMatrices(c.projectionMatrix,c.matrixWorldInverse)).invert();}fg(s,c,w,h,pas);U.vG.value.x=g;};
 const r1=R.render;R.render=(s,c)=>{if(s===S&&!R.getRenderTarget()&&c.isPerspectiveCamera){if(!V.t_)V.t_=1;prepara(c);if(NG>=2){poeSol();c.updateMatrixWorld();espelho((a,b)=>r1(a,b),c);}}r1(s,c);};}
}
