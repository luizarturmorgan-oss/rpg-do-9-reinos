import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(fs.readFileSync('jogo.luau','utf8')+`
local R,A,An,Cr=require(pastaL.Roupas),require(pastaL.Armas),require(pastaL.Animacao),require(pastaL.Criaturas)
pede("nasce","humano","guerreiro",2,1) anda(1)
local W=novaI("Folder") poePai(W,workspace) local mp=Mapa.construir(W)
local function heroi(pos,para,roupa,raca,arma,mov,t,vel,corte,cab,at) local pele=Dados.RACAS[raca].pele local m=B.novo({pele=pele}) R.veste(m,{roupa=roupa,raca=raca,pele=pele,corte=corte or 1,cabelo=B.CABELOS[cab or 1]}) A.empunha(m,arma) m.PrimaryPart.CFrame=look(pos+V3(0,3,0),V3(para.X,pos.Y+3,para.Z)) m.Parent=workspace An.liga(m) for k,v in at or {} do m:SetAttribute(k,v) end if vel then m.PrimaryPart._v.AssemblyLinearVelocity=m.PrimaryPart.CFrame.LookVector*vel end if mov then m:SetAttribute("Mov",mov) m:SetAttribute("Dur",1) m:SetAttribute("Golpe",1) end for i=1,math.floor(t*60) do agoraV+=1/60 An.passo(1/60,pos) end resolve(m) return m end
local function perto(p,r,ex) local o={} for _,q in pecas(ex or mp) do local dx,dz=q.c[1]-p.X,q.c[3]-p.Z local t=math.max(q.s[1],q.s[2],q.s[3])/2 if (dx*dx+dz*dz)^.5-t<r then o[#o+1]=q end end return o end
local function junta(a,...) for _,m in {...} do for _,q in pecas(m) do a[#a+1]=q end end return a end
local function P(i,x,z) return Mapa.ponto(i,V3(x,0,z)) end
local o={}
for _,m in workspace.Moradores:GetChildren() do resolve(m) end
o.vila=junta(perto(P(1,0,-60),620),heroi(P(1,-6,-99),P(1,-4,-140),"paladino","humano","espadaGrande",nil,.6),heroi(P(1,0,-101),P(1,0,-140),"arquimago","elfo","cajado",nil,.8),heroi(P(1,6,-99),P(1,4,-140),"n_lua","vampiro","katana2",nil,.7),workspace.Moradores)
-- torre ao entardecer, com cavaleiro
vai(Mapa.ponto(1,V3(-30,0,-130))) pede("dono","moedas") pede("cavalo",1) anda(.3)
local tw=Mapa.TORRE(2) local f=tw.LookVector local rt=tw.RightVector
local cv=C() cv.PrimaryPart.CFrame=look(tw.Position+f*52+rt*6+V3(0,5.4,0),tw.Position+rt*2+V3(0,5.4,0)) cv.PrimaryPart._v.AssemblyLinearVelocity=cv.PrimaryPart.CFrame.LookVector*24 for i=1,34 do agoraV+=1/60 An.passo(1/60,tw.Position) end resolve(cv)
o.torre=junta(perto(tw.Position,620),cv) o.tw={tw.Position.X,tw.Position.Z,f.X,f.Z,rt.X,rt.Z}
-- noite no Portal
local z=Mapa.DEZ
o.noite=junta(perto(z,420),heroi(z+V3(-3,0,24),z,"n_cinza","fera","garras2",nil,.4,nil),heroi(z+V3(4,0,25),z,"criomante","anjo","cajado",nil,.6),heroi(z+V3(10,0,24),z,"draconico","dragao","lanca2",nil,.5))
-- sala da torre
pede("dono","torres") age("montar") anda(.5) vai(Mapa.DEZ) anda(.3) diz(pede("entra",0,2)) anda(5) local S=C().PrimaryPart.Position for _,m in workspace.Monstros:GetChildren() do if m.PrimaryPart.Position.Y>300 then resolve(m) end end
local sl=workspace.Salas._ch[1] local cx=sl._ch[1].Position
local h1=heroi(cx+V3(4,3,20),cx+V3(-6,0,0),"cavaleiro","humano","colossal1","dir",.5) local h2=heroi(cx+V3(-13,3,16),cx,"n_vento","elfo","arco","arco",.35)
local ms={} for _,m in workspace.Monstros:GetChildren() do if m.PrimaryPart.Position.Y>300 then ms[#ms+1]=m end end
o.sala=junta(pecas(sl),h1,h2,table.unpack(ms)) o.cx={cx.X,cx.Y+3,cx.Z}
if #erros>0 then return erros[1] end
return js(o)`);
if(r[0]!='{')console.log(r.slice(0,900));else{const j=JSON.parse(r);for(const k of ['vila','torre','noite','sala'])fs.writeFileSync('q_'+k+'.json',JSON.stringify(j[k]));fs.writeFileSync('q_i.json',JSON.stringify({tw:j.tw,cx:j.cx}));console.log(Object.keys(j).map(k=>k+':'+j[k].length).join(' '))}process.exit(0)
