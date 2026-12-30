// t15: masmorra inteira (salas, grades, espinhos, chefe e os dois baús)
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8')+fs.readFileSync('base2.luau','utf8'),i=+process.argv[2]||1;
const P=`dados["j_77"]={classe="guerreiro",raca="humano",missao=6,maestria=30,moedas=100,arma="colossal1",armas={espada=true,colossal1=true},roupas={comum=true},atr={forca=28,vida=20,vel=0,mana=0,poder=0},giros=5,tut=true}\n`;
console.log(await roda(P+J+`
anda(1) local q=Dados.MASM[${i}] diz(q.n,ultimo.maestria)
porta(q.n) op(1) anda(2.2) diz("dentro",C():GetAttribute("Sala"),#workspace.Salas._ch,"mobs",#mobs())
local o=C().PrimaryPart.Position
limpa(60) anda(3) diz("aviso",vistos[#vistos])
local g2=({[0]=0,-90,90})[q.L] local c2=V3(-4600,700,-78) local n=0
local function acheC() for _,s in workspace.Salas:GetChildren() do return s end end
local base=V3(math.floor(o.X/460+.5)*460,700,0)
for _,f in workspace.Salas:GetChildren() do diz("pecas",#desc(f,{})) end
local O for k=1,6 do local p=V3(-4600-k*460,700,0) if (p-o).Magnitude<60 then O=p end end diz("sala em",O)
vai(O+V3(0,0,-60)) anda(2) diz("aviso",vistos[#vistos]) limpa(80) anda(3) diz("aviso",vistos[#vistos])
porta("Baú escondido") diz(vistos[#vistos]) diz("moedas",ultimo.moedas)
local d=({[0]=V3(0,0,-1),V3(1,0,0),V3(-1,0,0)})[q.L]
vai(O+V3(0,0,-78)+d*70) anda(2.2) diz("aviso",vistos[#vistos]) limpa(120) anda(1) diz("aviso",vistos[#vistos])
porta("Baú grande") diz("tesouro",gui:FindFirstChild("Tesouro")~=nil,"moedas",ultimo.moedas,"mas",js(ultimo.mas),"mats",js(ultimo.mats),"pecas",js(ultimo.pecas),js(ultimo.armas))
porta("Portal") anda(2) diz("fora",C():GetAttribute("Sala"),C().PrimaryPart.Position)
porta(q.n) local e=prox() diz("de novo",#e._ch) op(1) anda(.5) diz("salas",#workspace.Salas._ch)
return fimT()`));process.exit(0)
