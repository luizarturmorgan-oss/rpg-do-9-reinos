// t9: torres, portal, cavalo, escudo, forja, pedidos, amigos, morte dentro da torre e save
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
console.log(await roda(J+`
pede("nasce","humano","guerreiro",1,1) anda(1)
pede("dono","moedas") pede("dono","moedas")
-- cavalo
fala("Cavalariço") diz("cavalo sem aluguel") age("montar") anda(.3) diz(vistos[#vistos]) diz(pede("cavalo",3)) diz("montado",C():GetAttribute("Montado"),C().Humanoid.HipHeight,C():GetAttribute("VelBase"),#C().Cavalo._ch) age("atacar",V3(0,0,-1)) anda(.3) diz(vistos[#vistos]) age("montar") anda(.3) diz("desceu",C():GetAttribute("Montado"),C():FindFirstChild("Cavalo"),C().Humanoid.HipHeight)
-- escudo
age("trocaMao") anda(.3) diz("espadao",vistos[#vistos]) diz(pede("arma","espada1")) pede("dono","moedas") for _,id in Dados.ORDEM_ARMAS do if ultimo.armas[id] then diz("tem",id) end end
pede("arma","adaga") if not ultimo.escudo then age("trocaMao") end anda(.3) diz("escudo",ultimo.escudo,ultimo.arma, C():FindFirstChild("Escudo") and #C().Escudo._ch) age("defende",true) anda(.3) diz("defende",C():GetAttribute("Defende"),C():GetAttribute("VelBase")) age("defende",false)
age("agacha",true) anda(.2) diz("agacha",C():GetAttribute("Agacha")) age("agacha",false)
-- forja
vai(V3(500,0,500)) diz("forja longe",pede("peca",1,1)) vai(Mapa.ponto(1,Mapa.L[1].npc.ferreiro)) diz("sem ferro",pede("peca",2,1)) for i=1,3 do pede("dono","mats") pede("dono","moedas") end
for i=1,5 do diz("peca",i,pede("peca",i,i%3+1)) end diz("anas",pede("arma","anaM"),ultimo.arma) diz("pecas",js(ultimo.pecas),js(ultimo.uso),#C().Pecas._ch,"mats",js(ultimo.mats))
-- dano recebido e desgaste
vai(Mapa.ponto(2,Mapa.L[2].campos[3])) for i=1,12 do local m=acha() if m then vai(m.PrimaryPart.Position*V3(1,0,1)+V3(4,0,0)) end C().Humanoid.Health=C().Humanoid.MaxHealth anda(1) end pede("estado") anda(.2) diz("desgaste",js(ultimo.pecas))
-- pedido de Garra
fala("Batedor Tork") anda(.3) diz("pedido",js(ultimo.ped)) local n=0 while (ultimo.ped.r2 or 0)<4 and n<40 do n+=1 for _,q in mobs() do if q:FindFirstChild("Humanoid") and q.Name:find("Orc") and not q:GetAttribute("Morto") then luta(q,20) break end end vai(Mapa.ponto(2,Mapa.L[2].campos[n%6+1])) anda(1.5) pede("estado") anda(.1) end diz("matou",js(ultimo.ped),"voltas",n) local mo=ultimo.moedas fala("Batedor Tork") anda(.3) diz("pago",ultimo.moedas-mo,js(ultimo.ped)) fala("Batedor Tork") anda(.2)
local pegou for _,g in workspace.Coisas:GetChildren() do if g.Name=="Achado" and pegou==nil and (g.Position-Mapa.lugar(2).Position).Magnitude<300 then vai(g.Position-V3(0,3,0)) anda(.8) pegou=g.Transparency end end pede("estado") anda(.2) diz("achado",js(ultimo.mats),pegou) mo=ultimo.moedas fala("Colhedora Iúna") anda(.3) diz("vendeu",ultimo.moedas-mo)
M.Destroy(LP) Plrs.PlayerRemoving:fire(LP) anda(1) local d=dados["j_77"] diz("save",js(d):sub(1,900))
diz("warn",table.concat(avisosW,"\\n"):sub(1,900)) diz("ERROS",#erros) for i=1,math.min(5,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`));process.exit(0)
