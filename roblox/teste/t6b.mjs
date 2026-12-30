import {roda} from './roda.mjs';import fs from 'fs';
const J='dados["j_77"]={classe="guerreiro",raca="humano",esp="berserker",missao=6,maestria=30,moedas=1000,arma="espadaGrande",armas={espada=true,espadaGrande=true},roupas={comum=true},atr={forca=8,vida=20,vel=0,mana=0,poder=0},giros=5,mas={gob=1,cri=2},itr={["5_1"]=true,["5_2"]=true,["2_1"]=true},torres={t2=15},dom={golpePesado=70}}\nlocal SEM_JOGAR=true\n'+fs.readFileSync('jogo.luau','utf8');const [,,x,y,toque,saida]=process.argv;
let r=await roda(J+`
local function dump(o) local r={c=o._c,f={}} for k,v in o._v do local t=typeof(v)
 if t=="UDim2" then r[k]={v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset} elseif t=="Vector2" then r[k]={v.X,v.Y} elseif t=="UDim" then r[k]={v.Scale,v.Offset} elseif t=="Color3" then r[k]={v.R,v.G,v.B} elseif t=="EnumItem" then r[k]=v.Name elseif t=="Font" then r[k]={v.Peso,v.Estilo} elseif t=="ColorSequence" or t=="NumberSequence" then local q=v.a if type(q[1])=="table" and getmetatable(q[1])==nil then local L={} for i,p in q[1] do local x=p.a[2] L[i]={p.a[1],type(x)=="number" and x or {x.R,x.G,x.B}} end r[k]=L else local function c(x) return type(x)=="number" and x or {x.R,x.G,x.B} end r[k]={{0,c(q[1])},{1,c(q[2] or q[1])}} end elseif t=="number" or t=="string" or t=="boolean" then r[k]=v end end
 if o._c=="ViewportFrame" then r.p={} for _,m in o._ch do if m._c=="Model" then resolve(m) r.p=pecas(m) end end else for _,c in o._ch do table.insert(r.f,dump(c)) end end return r end
local o={} local function foto(n) anda(0.5) o[#o+1]={n=n,g=dump(gui)} end
local function toca(x) for _,b in desc(gui,{}) do if b._c=="TextButton" and (b.Name==x or b.Text:find(x,1,true)) then b.Activated:fire() anda(.3) return end end error("sem botao "..x) end
toca("Jogar") vai(Mapa.ponto(1,Mapa.L[1].npc.prumo)) anda(2.5) pede("estado") anda(.3)
local function fim() for i=1,14 do if gui:FindFirstChild("Escolhas") then return end for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="" and b.Parent.ZIndex==12 and b.Parent.Visible then b.Activated:fire() break end end anda(.6) end end
fala("Mestre do Escudo") fim() foto("escolha") for _,b in gui.Escolhas:GetChildren() do if b._c=="TextButton" and b.Text=="Preciso pensar" then b.Activated:fire() break end end anda(.3) for i=1,4 do for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="" and b.Parent.ZIndex==12 and b.Parent.Visible then b.Activated:fire() break end end anda(.5) end
ev.Abre:FireClient(LP,"tesouro","✨ BAÚ DO TESOURO ✨",{"🪙 +84 moedas","⚔️ Espada Rúnica","+4 ⛏️ Ferro"}) anda(1.5) foto("tesouro") anda(5)
ev.Abre:FireClient(LP,"racas","Bruxa dos Nove Reinos") anda(.4) foto("racas") toca("VOLTAR") ev.Abre:FireClient(LP,"classes","Bruxa dos Nove Reinos") anda(.4) foto("classes") toca("VOLTAR")
ev.Abre:FireClient(LP,"mapa","") anda(.4) toca("VOLTAR") toca(TOQUE and "☰" or "☰") anda(.3) toca("Mapa") foto("mapa") toca("GUIA") foto("guia") toca("Treinar") anda(.4) foto("treino") toca("Já sei") anda(.5)
ev.Abre:FireClient(LP,"missoes","") anda(.4) foto("missoes") toca("VOLTAR")
if #erros>0 then return "E "..erros[1] end
return js(o)`,{x:+x,y:+y,toque:toque=='1'});
if(r[0]!='[')console.log(r.slice(0,900));else fs.writeFileSync(saida,r);process.exit(0)
