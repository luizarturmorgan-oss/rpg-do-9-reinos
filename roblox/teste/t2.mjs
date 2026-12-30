import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(`
local Mp=require(pastaL.Mapa) local m=Mp.construir(workspace)
local n,porP=0,{} for _,f in m._ch do local c=#desc(f,{}) porP[f.Name]=c n+=c end
local luz=0 for _,d in desc(m,{}) do if d._c=="PointLight" then luz+=1 end end
return js({n=n,luz=luz,porP=porP,p=pecas(m)})`,{pecas:true});
if(r[0]!='{')console.log(r.slice(0,1500));else{fs.writeFileSync('m.json',r);const j=JSON.parse(r);delete j.p;console.log(JSON.stringify(j))}
process.exit(0)
