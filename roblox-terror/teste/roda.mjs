// Roda os scripts de verdade dentro do simulador do projeto ao lado (roblox/teste/mock.luau) + extras.luau
import {LuauState} from 'luau-web'; import fs from 'fs'; import path from 'path'; import {fileURLToPath} from 'url';
const D=path.dirname(fileURLToPath(import.meta.url)),SRC=D+'/../src/';
export const fonte=n=>fs.readFileSync(SRC+n+'.lua','utf8');
export async function roda(teste,troca=[],cel=false){
  let s=`local API_=(function() ${fs.readFileSync('api.luau','utf8')} end)()\nlocal TELA,TOQUE={X=${cel?800:1280},Y=${cel?302:662}},${cel}\n`+fs.readFileSync(D+'/../../roblox/teste/mock.luau','utf8').replaceAll('"Legends"','"Turno"')+'\n'+fs.readFileSync(D+'/extras.luau','utf8');
  const mapa=[];
  for(const n of ['Casa','Bonecos','Anim','Servidor','Cliente']){s+=`\nMOD.${n}=function(script)\n`;mapa.push([n,s.split('\n').length-1]);let f=fonte(n);for(const [a,b] of troca)f=f.replace(a,b);s+=f+'\nend\n';
    if(n!='Servidor'&&n!='Cliente')s+=`do local q=novaI("ModuleScript") q.Name="${n}" q.Parent=pastaL end\n`}
  s+='pastaL.Parent=RS\n';mapa.push(['teste',s.split('\n').length-1]);s+=teste;
  const L=await LuauState.createAsync({});
  const fix=t=>String(t).replace(/(?:\[string "\w+"\]|jogo):(\d+)/g,(a,l)=>{l=+l;let q=['mock',0];for(const m of mapa)if(l>m[1])q=m;return q[0]+':'+(l-q[1])});
  try{let r=await L.loadstring(s,'jogo',true)();if(Array.isArray(r))r=r[0];return fix(r)}catch(e){return 'ERRO '+fix(e.message||e)}
}
