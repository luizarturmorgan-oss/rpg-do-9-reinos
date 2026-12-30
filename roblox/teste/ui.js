const {chromium}=require('playwright');const fs=require('fs');const [,,arq,W,H,cols]=process.argv;const N=JSON.parse(fs.readFileSync(arq));
const esc=s=>String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;');
const co=(c,t)=>`rgba(${c.map(v=>Math.round(v*255))},${1-(t||0)})`;
function H_(o,pl){ // pl: tipo de layout do pai
 if(o.Visible===false)return'';const isG=/Frame|CanvasGroup|Text(Label|Button)/.test(o.c);if(!isG)return'';
 const S=o.Size||[0,0,0,0],P=o.Position||[0,0,0,0],A=o.AnchorPoint||[0,0];let st='box-sizing:border-box;';
 const L=o.f.find(c=>/UI(List|Grid)Layout/.test(c.c)),k=o.f.find(c=>c.c=='UICorner'),b=o.f.find(c=>c.c=='UIStroke'),m=o.f.find(c=>c.c=='UISizeConstraint'),pd=o.f.find(c=>c.c=='UIPadding');
 if(pl?.c=='UIGridLayout'){const c=pl.CellSize;st+=`position:relative;width:calc(${c[0]*100}% + ${c[1]}px);height:${c[3]}px;flex:none;`}
 else{st+=pl?'position:relative;flex:none;':`position:absolute;left:calc(${P[0]*100}% + ${P[1]}px);top:calc(${P[2]*100}% + ${P[3]}px);transform:translate(${-A[0]*100}%,${-A[1]*100}%) rotate(${o.Rotation||0}deg);`;
  const au=o.AutomaticSize;st+=`width:${au=='XY'?'max-content':`calc(${S[0]*100}% + ${S[1]}px)`};${/Y/.test(au||'')?`min-height:${S[3]}px`:`height:calc(${S[2]*100}% + ${S[3]}px)`};`}
 if(o.ClipsDescendants||o.c=="CanvasGroup")st+="overflow:hidden;";if(m)st+=`max-width:${m.MaxSize?.[0]??9999}px;${m.MaxSize?`max-height:${m.MaxSize[1]}px;`:''}min-width:${m.MinSize?.[0]??0}px;`;
 st+=`background:${co(o.BackgroundColor3||[.6,.6,.6],o.BackgroundTransparency||0)};`;if(k)st+=`border-radius:${k.CornerRadius[1]}px;`;if(b)st+=`box-shadow:0 0 0 ${b.Thickness}px ${co(b.Color,b.Transparency)};`;
 if(pd)st+=`padding:${pd.PaddingTop[1]}px ${pd.PaddingRight[1]}px;`;if(o.c=='ScrollingFrame')st+='overflow:hidden;';if(o.ZIndex)st+=`z-index:${o.ZIndex};`;
 let t='';if(o.Text!==undefined&&o.TextTransparency!==1){const c={Left:'flex-start',Right:'flex-end'}[o.TextXAlignment]||'center';t=`<div style="${pd?'':'position:absolute;inset:0;'}display:flex;align-items:${o.TextYAlignment=='Top'?'flex-start':'center'};justify-content:${o.c=='TextButton'?'center':c};text-align:${o.c=='TextButton'||c=='center'?'center':c=='flex-end'?'right':'left'};color:${co(o.TextColor3||[0,0,0])};font:${/Bold|Black/.test(o.Font)?700:500} ${o.TextSize*(o.Font=='Merriweather'?.86:.86)}px ${o.Font=='Merriweather'?'Georgia,serif':'Montserrat,Arial,sans-serif'};line-height:1.15;${o.TextStrokeTransparency<1?'text-shadow:0 0 3px #000;':''}white-space:pre-wrap"><span>${o.RichText?o.Text.replace(/<font color="(.*?)">/g,'<span style="color:$1">').replace(/<\/font>/g,'</span>'):esc(o.Text)}</span></div>`}
 let f=o.f.map(c=>H_(c,L)).join('');
 if(L){const g=L.c=='UIGridLayout'?L.CellPadding[1]:L.Padding[1];const ord=o.f.filter(c=>!/^UI/.test(c.c)).sort((a,b)=>(a.LayoutOrder||0)-(b.LayoutOrder||0)).map(c=>H_(c,L)).join('');st+=`display:flex;gap:${g}px;align-content:flex-start;${L.c=='UIGridLayout'?'flex-wrap:wrap;':`flex-direction:column;align-items:${L.HorizontalAlignment=='Center'?'center':'flex-start'};`}`;f=ord}
 if(o.p){const id='v'+(H_.n=(H_.n||0)+1);(H_.v??=[]).push([id,o.p]);t=`<img id=${id} style="width:100%;height:100%;object-fit:contain">`}
 return `<div style="${st}">${t}${f}</div>`}
const foto=require('./foto');
const jump=process.argv[6]?`<div style="position:absolute;right:25px;bottom:20px;width:70px;height:70px;border-radius:50%;background:#fff5;display:grid;place-items:center;color:#fff;font:11px Arial">Pular</div><div style="position:absolute;left:40px;bottom:30px;width:110px;height:110px;border-radius:50%;border:3px solid #fff6"></div>`:'';
(async()=>{let h='';for(const s of N){const raiz=s.g;h+=`<div style="position:relative;width:${W}px;height:${H}px;overflow:hidden;background:linear-gradient(#a8c4ec,#8ab070 60%)">${raiz.f.map(c=>H_(c)).join('')}${!/criar|roleta|girando|saiu/.test(s.n)?jump:''}</div>`}
 fs.writeFileSync('v.json',JSON.stringify((H_.v||[]).map(v=>({n:'',p:v[1]}))));
 await foto([{o:'vv.png',f:p=>p.evaluate(async()=>{const j=await(await fetch('/v.json')).json();grade(j,1,300,{r:4,an:.4,fundo:0x2a2432});document.querySelectorAll('div').forEach(d=>d.remove())})}]);
 const b=await chromium.launch();const p=await b.newPage({viewport:{width:W*cols,height:800}});await p.setContent(`<body style="margin:0;display:flex;flex-wrap:wrap;width:${W*cols}px">${h}`);
 const img='data:image/png;base64,'+fs.readFileSync('vv.png','base64');await p.evaluate(async([img,ids])=>{const I=new Image;I.src=img;await I.decode();ids.forEach((id,i)=>{const c=document.createElement('canvas');c.width=c.height=300;c.getContext('2d').drawImage(I,0,i*300,300,300,0,0,300,300);document.getElementById(id).src=c.toDataURL()})},[img,(H_.v||[]).map(v=>v[0])]);
 await p.screenshot({path:arq.replace('.json','.png'),fullPage:true});process.exit()})();
