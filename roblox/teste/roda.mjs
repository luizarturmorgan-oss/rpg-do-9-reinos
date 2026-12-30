import {LuauState} from 'luau-web'; import fs from 'fs';
const SRC='/home/user/rpg-do-9-reinos/roblox/src/';
export async function roda(teste,{x=1280,y=720,toque=false,pecas=false}={}){
  let s=`local API_=(function() ${fs.readFileSync('api.luau','utf8')} end)()\nlocal TELA,TOQUE={X=${x},Y=${y}},${toque}\n`+fs.readFileSync('mock.luau','utf8');
  const mapa=[];
  for(const f of fs.readdirSync(SRC)){const n=f.split('.')[0]; s+=`\nMOD.${n}=function(script)\n`; mapa.push([n,s.split('\n').length-1]); s+=fs.readFileSync(SRC+f,'utf8')+'\nend\n';
    s+=`do local q=novaI("ModuleScript") q.Name="${n}" q.Parent=pastaL end\n`;}
  if(pecas)s+=`\nMOD.Pecas=function(script)\n${fs.readFileSync('pecas.luau','utf8')}\nend\ndo local q=novaI("ModuleScript") q.Name="Pecas" q.Parent=pastaL end\n`;
  s+='pastaL.Parent=RS\n'; mapa.push(['teste',s.split('\n').length-1]); s+=teste;
  const L=await LuauState.createAsync({});
  const fix=t=>String(t).replace(/(?:\[string "\w+"\]|jogo):(\d+)/g,(a,l)=>{l=+l;let q=['mock',0];for(const m of mapa)if(l>m[1])q=m;return q[0]+':'+(l-q[1])});
  try{const f=L.loadstring(s,'jogo',true); let r=await f(); if(Array.isArray(r))r=r[0]; return fix(r)}catch(e){return 'ERRO '+fix(e.message||e)}
}
