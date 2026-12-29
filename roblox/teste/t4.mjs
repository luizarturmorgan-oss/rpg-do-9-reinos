import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
const [,,raca,classe]=process.argv;
let r=await roda(J+`
pede("nasce","${raca}","${classe}",2,3) anda(0.3)
local h=C().Humanoid
local golpes={}
diz("${raca} ${classe} vida",h.MaxHealth)
-- quanto dói ficar parado perto de cada chefe
for k,q in Dados.REINOS do
 h.Health=h.MaxHealth local pos=Mapa.ponto(k,Mapa.ARENA) vai(pos+V3(6,0,12)) anda(1) local ini=agoraV local tot,n=0,0 local ult=h.Health
 while agoraV-ini<14 do passo(1/20) if h.Health<ult-1.5 then tot+=ult-h.Health n+=1 end h.Health=h.MaxHealth ult=h.Health
  local m=acha(true) if m then golpes[m:GetAttribute("Mov") or "-"]=true end end
 local m,d=acha(true) diz(q.chefe.n,"dano em 14 s:",math.floor(tot),"golpes",n,"dist",math.floor(d))
end
local gs={} for g in golpes do gs[#gs+1]=g end diz("movs",table.concat(gs,","))
-- poderes
vai(Mapa.ponto(1,Mapa.CAMPOS[3])) anda(1)
for n=1,4 do C().Humanoid.Health=99 local P0=remN.Efeito for w=1,20 do local m=acha() if m and not m:GetAttribute("Morto") then vai(m.PrimaryPart.Position*V3(1,0,1)+V3(5,0,0)) end anda(1) if w>12 then break end end
 local m=acha() local cd0=#vistos age("poder",(m.PrimaryPart.Position-C().PrimaryPart.Position).Unit,n) anda(1.5) diz("poder",n,"efeitos",remN.Efeito-P0,"vida",math.floor(C().Humanoid.Health)) end
-- golpe forte cheio com cada arma
local m0=C()
for _,id in Dados.ORDEM_ARMAS do
 M.GetService(nil,"Players") C().Humanoid.Health=C().Humanoid.MaxHealth
end
local _,pp=pcall(function() end)
age("segura") anda(0.9) age("forte",V3(0,0,-1),1) anda(1)
-- ataques inválidos de quem tenta trapacear
age("atacar","x") age("atacar",V3(0/0,0,0)) age("forte",{},"z") age("poder",nil,99) age("poder",nil,"a") age("nada") anda(0.5)
diz("trapaça", pede("arma",{}), pede("roupa",5), pede("ponto",nil), pede("nasce","humano","mago"), pede("xx"))
-- cair e renascer
C().Humanoid.Health=0 anda(1) nasce() anda(1.5) diz("renasceu",C().Humanoid.Health,C():GetAttribute("Arma"))
diz("warn",#avisosW,(avisosW[1] or ""):sub(1,300)) diz("ERROS",#erros) for i=1,math.min(4,#erros) do diz(erros[i]:sub(1,600)) end
return table.concat(log,"\\n")`);
console.log(r);process.exit(0)
