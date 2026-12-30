import {roda} from './roda.mjs';import fs from 'fs';
const t0=Date.now();let r=await roda(`
local Mp=require(pastaL.Mapa) local m=Mp.construir(workspace)
local cel,nb={},0 local nm={}
VOX=function(r,ms,os_) nb+=1 for a=1,16 do for b=1,16 do
 local l,ant,w={},false,nil local g,gm,b2,t2,m2
 for y=1,r.ny do local o=os_[a][y][b] local mt=ms[a][y][b].Name local y0=r.a.Y+(y-1)*4
  if mt=="Water" then w=y0+o*4 elseif o>=.02 and mt~="Air" then local topo=y0+o*4
   if not g or (not b2 and ant) then g,gm=topo,mt else if not b2 then b2=y0+4-o*4 topo=y0+4 end t2,m2=topo,mt end ant=true else ant=false end
  if ant and os_[a][y][b]<1 and not b2 then ant=false end end
 cel[(r.a.X/4+a-1)..","..(r.a.Z/4+b-1)]={g or -32,gm or "Sand",w or false,b2 or false,t2 or false,m2 or false} end end end
local ok,e=pcall(Mp.terreno,m,workspace.Terrain) if not ok then return e end
local o={} local P=pecas(m)
for i=0,11 do local c=i==0 and V3() or Mp.lugar(i).Position local cx,cz=math.floor(c.X/4),math.floor(c.Z/4) local G={} for a=-88,88 do for b=-88,88 do G[#G+1]=cel[(cx+a)..","..(cz+b)] or false end end
 local q={} for _,p in P do if (p.c[1]-c.X)^2+(p.c[3]-c.Z)^2<560^2 and p.t<.95 then q[#q+1]=p end end
 local d=i==0 and V3(0,0,1) or -Mp.lugar(i).LookVector local x=i==0 and V3(1,0,0) or Mp.lugar(i).RightVector
 o[#o+1]={cx=cx,cz=cz,G=G,p=q,c={c.X,c.Z},x={x.X,x.Z},z={d.X,d.Z}} end
SOBE=o local s={} for i=1,12 do s[i]=js(o[i]) end return "OK"..nb.."\\n"..table.concat(s,"\\n")`,{pecas:true});
if(!r.startsWith('OK'))console.log(r.slice(0,1500));else{const l=r.split('\n');for(let i=0;i<12;i++)fs.writeFileSync('v_'+i+'.json',l[i+1]);console.log(l[0],Date.now()-t0,'ms')}process.exit(0)
