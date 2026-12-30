// t16: a obra da torre, a Bruxa (raça e classe) e a Prova do Veneno
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8')+fs.readFileSync('base2.luau','utf8'),parte=process.argv[2]||'0';
const P=`dados["j_77"]={classe="assassino",raca="humano",missao=6,maestria=30,moedas=1000,arma="adaga",armas={espada=true,adaga=true},roupas={comum=true},atr={forca=28,vida=20,vel=0,mana=0,poder=0},giros=5,itr={["5_1"]=true,["5_2"]=true,["2_1"]=true},torres={t2=15,t3=15,t4=15,t5=15,t6=15,t7=15,t8=15,t9=14},tut=true}\n`;
console.log(await roda(P+J+(parte=='0'?`
anda(1) vai(Mapa.ponto(1,Mapa.L[1].npc.prumo)) anda(1) diz("obra",js(ultimo.obra)) local T=workspace.Mapa.TorreValdoria
local function altura() local n,t=0,0 for _,p in desc(T,{}) do if p._c=="Part" then t=t+1 if (p.LocalTransparencyModifier or 0)<1 then n=n+1 end end end return n.."/"..t end
diz("torre",altura(),pede("entra",1,1))
fala("Mestre Prumo") anda(1) diz("obra",js(ultimo.obra),altura())
for _,k in {4,4,4,4} do end
local ini=agoraV while ultimo.obra.n<8 and agoraV-ini<200 do vai(Mapa.ponto(1,Mapa.L[1].campos[4])) anda(.5) local m=acha() if m then luta(m,20) end anda(.6) end diz("matou",ultimo.obra.n)
for s=1,3 do fala("Mestre Prumo") anda(1) local o=ultimo.obra diz("etapa",o.s,o.n,altura()) local q=Dados.OBRA[o.s] diz("pistas",#workspace.Cenario:GetChildren())
for i=1,5 do vai(Dados.obraPos(Mapa,q.k,i)-V3(0,3,0)) anda(1) end diz("juntou",ultimo.obra.n) end
fala("Mestre Prumo") anda(1) diz("etapa",js(ultimo.obra),altura(),Dados.obraFeito(ultimo))
return fimT()`:`
anda(1) fala("Bruxa dos Nove Reinos") for _,b in desc(gui,{}) do if b._c=="TextLabel" and b.Parent and b.Parent.ZIndex==12 then diz(b.Parent.Visible,b.Text) end end op(1) anda(.3) diz("racas aberta",gui:FindFirstChild("Escolhas")) 
diz("anjo",pede("trocaRaca","anjo")) anda(2) diz(ultimo.raca,js(ultimo.itr)) diz("fera",pede("trocaRaca","fera")) diz("humano",pede("trocaRaca","humano")) anda(2) diz(ultimo.raca)
fala("Bruxa dos Nove Reinos") op(2) anda(.3) diz("mago",pede("trocaClasse","mago")) anda(.5) diz(ultimo.classe,ultimo.arma,ultimo.esp)
diz(pede("espec","elemental")) diz("volta",pede("trocaClasse","assassino")) anda(.3) diz(ultimo.classe,ultimo.esp) diz(pede("trocaClasse","mago")) anda(.3) diz("lembra",ultimo.esp) pede("trocaClasse","assassino")
diz("espec",pede("espec","veneficista")) op(1) anda(2.5) diz("sala",C():GetAttribute("Sala")) local v={} for i=1,8 do anda(1) table.insert(v,math.floor(C().Humanoid.Health)) end diz("vida",table.concat(v," "))
anda(12) diz("perdeu",C():GetAttribute("Sala"),ultimo.esp,ultimo.ven)
pede("espec","veneficista") op(1) anda(1) for i=1,70 do imortal() anda(.5) end anda(3) diz("ganhou",C():GetAttribute("Sala"),ultimo.esp,ultimo.ven)
return fimT()`)));process.exit(0)
