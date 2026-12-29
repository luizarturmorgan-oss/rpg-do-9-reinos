import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(`
local D,B,R,A,An=require(pastaL.Dados),require(pastaL.Boneco),require(pastaL.Roupas),require(pastaL.Armas),require(pastaL.Animacao)
local o={}
local function q(nome,arma,mov,ts,vel,porte)
 for _,t in ts do local m=B.novo({}) R.veste(m,{roupa="cavaleiro",pele=0xe8b48c}) A.empunha(m,arma) m.Parent=workspace local h=B.humanoide(m,"x",100,16) An.liga(m)
 m.PrimaryPart._v.AssemblyLinearVelocity=V3(0,0,-(vel or 0))
 if mov then m:SetAttribute("Mov",mov) m:SetAttribute("Dur",1) m:SetAttribute("Golpe",1) end
 for i=1,math.floor(t*60) do agoraV+=1/60 An.passo(1/60,V3()) end resolve(m) o[#o+1]={n=nome.." "..t,p=pecas(m)} An.desliga(m) m:Destroy() end end
q("parado","espada",nil,{.5}) q("andando","espada",nil,{.4,.7},16) q("correndo","lanca1",nil,{.4,.6},24) q("machadão","machadao1",nil,{.5}) q("colossal","colossal1",nil,{.5})
for _,x in {{"dir","espada"},{"esq","espada"},{"cima","machadao1"},{"fura","estoque1"},{"gira","alabarda1"},{"cruz","garras1"},{"magia","cajado"},{"arco","arco"},{"ombro","espadaGrande"},{"rola","espada"},{"moinho","gemeas1"}} do q(x[1],x[2],x[1],{.3,.5,.62}) end
return js(o)`);
if(r[0]!='[')console.log(r.slice(0,900));else fs.writeFileSync('p.json',JSON.stringify({x:JSON.parse(r)}));process.exit(0)
