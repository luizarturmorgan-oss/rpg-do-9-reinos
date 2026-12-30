// t8 <raca> <classe>: todos os caminhos da classe, todas as técnicas, poderes da raça e a máxima
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');const [,,raca,classe]=process.argv;
console.log(await roda(J+`
pede("nasce","${raca}","${classe}",1,1) anda(1)
for i=1,11 do pede("dono","maestria") end diz("M",ultimo.maestria,"vida",C().Humanoid.MaxHealth)
local function perto() local m=acha() if m then vai(m.PrimaryPart.Position*V3(1,0,1)+V3(4,0,3)) end return m end
vai(Mapa.ponto(3,Mapa.L[3].campos[3])) anda(1.2)
local ja={}
local function usa(n,nome) pede("dono","vida") C().Humanoid.Health=C().Humanoid.MaxHealth*.6
 for w=1,30 do local m,d=acha() if m and d<140 then break end anda(1) end
 local m=perto() local v={} for _,x in vistos do v[#v+1]=x end local h0=C().Humanoid.Health local e0=remN.Efeito or 0
 local tot0=0 for _,q in mobs() do tot0+=1 end
 if nome=="domar" then for _,q in mobs() do local b=q:FindFirstChild("Placa") end end
 age("poder",m and (m.PrimaryPart.Position-C().PrimaryPart.Position).Unit or V3(0,0,-1),n) anda(0.4) local al=#workspace.Aliados._ch anda(1.8)
 local novos={} for i=#v+1,#vistos do novos[#novos+1]=vistos[i] end
 diz("  ",nome,"efeitos",(remN.Efeito or 0)-e0,"aliados",al,"vida",math.floor(C().Humanoid.Health-h0),"|",table.concat(novos,";"):sub(1,90)) end
for _,s in Dados.ESPEC["${classe}"] do if s then local a,b=pede("espec",s.id) pede("dono","moedas") diz(s.n,a,b,"vida",C().Humanoid.MaxHealth)
 for i,h in Dados.tecnicas("${classe}",s.id) do if not ja[h] then ja[h]=true usa(i,h) end end end end
for i,h in Dados.HAB_RACA["${raca}"] do if h~="visao" and h~="oficina" then usa("r"..i,h) end end
C().Humanoid.Health=C().Humanoid.MaxHealth perto() local e0=remN.Efeito age("maxima") anda(1) diz("MAX",C():GetAttribute("Max"),"vida",C().Humanoid.MaxHealth,"aliados",#workspace.Aliados._ch,"vel",C():GetAttribute("VelBase"))
for i=1,6 do perto() age("atacar",V3(0,0,-1)) anda(0.7) end diz("efeitos",remN.Efeito-e0) for i=1,8 do C().Humanoid.Health=C().Humanoid.MaxHealth anda(4) end diz("fim",C():GetAttribute("Max"),#workspace.Aliados._ch,C().Humanoid.MaxHealth)
diz("dom",js(ultimo.dom))
diz("warn",table.concat(avisosW,"\\n"):sub(1,900)) diz("ERROS",#erros) for i=1,math.min(5,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`));process.exit(0)
