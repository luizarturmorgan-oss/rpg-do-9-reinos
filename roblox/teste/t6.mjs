import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');const [,,x,y,toque,saida]=process.argv;
let r=await roda(J+`
local function dump(o) local r={c=o._c,f={}} for k,v in o._v do local t=typeof(v)
 if t=="UDim2" then r[k]={v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset} elseif t=="Vector2" then r[k]={v.X,v.Y} elseif t=="UDim" then r[k]={v.Scale,v.Offset} elseif t=="Color3" then r[k]={v.R,v.G,v.B} elseif t=="EnumItem" then r[k]=v.Name elseif t=="number" or t=="string" or t=="boolean" then r[k]=v end end
 if o._c=="ViewportFrame" then r.p={} for _,m in o._ch do if m._c=="Model" then resolve(m) r.p=pecas(m) end end else for _,c in o._ch do table.insert(r.f,dump(c)) end end return r end
local o={} local function foto(n) anda(0.5) o[#o+1]={n=n,g=dump(gui)} end
foto("criar") for _,t in {"Anjo","Comprido","Loiro","COMEÇAR"} do for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text:find(t) then b.Activated:fire() anda(.2) break end end end anda(1.2) foto("jogo")
fala("Chefe da Aldeia") anda(1) foto("fala") for _,b in desc(gui,{}) do if b._c=="TextButton" and b.ZIndex==14 then for i=1,4 do b.Activated:fire() anda(.2) end end end
fala("Ferreiro") anda(.5) foto("ferreiro") for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="✕" then b.Activated:fire() end end anda(.3)
fala("Costureira") anda(.4) for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text:find("Paladino") then b.Activated:fire() break end end foto("costureira")
for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="✕" then b.Activated:fire() break end end anda(.3)
for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="🎒" then b.Activated:fire() break end end anda(.3)
for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text:find("Atributos") then b.Activated:fire() break end end foto("atributos")
for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="✕" then b.Activated:fire() break end end
vai(Mapa.ponto(2,Mapa.ARENA)+V3(0,0,20)) anda(1.5) age("poder",nil,1) foto("chefe")
if #erros>0 then return "E "..erros[1] end
return js(o)`,{x:+x,y:+y,toque:toque=='1'});
if(r[0]!='[')console.log(r.slice(0,900));else fs.writeFileSync(saida,r);process.exit(0)
