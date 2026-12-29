// t9: torres, portal, cavalo, escudo, forja, pedidos, amigos, morte dentro da torre e save
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
console.log(await roda(J+`
pede("nasce","humano","guerreiro",1,1) anda(1)
pede("dono","moedas") pede("dono","moedas")
pede("arma","colossal1")
-- torre
diz("longe",pede("entra",2,1)) vai(Mapa.TORRE(2).Position+V3(8,0,8)) diz("pula",pede("entra",2,5)) 
local function sala() for i=1,900 do if gui:FindFirstChild("x") then end C().Humanoid.Health=C().Humanoid.MaxHealth local m,d=acha() if m and d<110 then luta(m,25) else anda(.2) end if #vistos>0 and not C():GetAttribute("Sala") then return "fora" end local ok=false for _,b in desc(gui,{}) do if b._c=="TextLabel" and b.Text=="Vitória!" then ok=true end end if ok then return "venceu" end end return "tempo" end
diz("entra",pede("entra",2,1)) anda(.5) diz("sala",C():GetAttribute("Sala"),C().PrimaryPart.Position) diz(sala()) anda(.5) diz("torres",js(ultimo.torres)) diz("prox",pede("entra",2,2)) anda(.5) diz(sala()) diz("torres",js(ultimo.torres),"salas",#workspace.Salas._ch) diz("sai",pede("saiSala")) anda(3) diz(C().PrimaryPart.Position,"salas",#workspace.Salas._ch,"monstros longe",(function() local n=0 for _,m in mobs() do if m.PrimaryPart.Position.Y>300 then n+=1 end end return n end)())
pede("dono","torres") diz("topo",pede("entra",2,15)) for i=1,6 do pede("dono","maestria") pede("ponto","forca") end diz(sala()) diz(js(ultimo.torres),"feixe",workspace:FindFirstChild("Feixe")~=nil)
-- morre dentro
diz("de novo",pede("entra",2,3)) anda(3) C().Humanoid.Health=0 anda(2) nasce() anda(3) diz("morreu",C():GetAttribute("Sala"),"salas",#workspace.Salas._ch,"arma",ultimo.arma)
M.Destroy(LP) Plrs.PlayerRemoving:fire(LP) anda(1) local d=dados["j_77"] diz("save",js(d):sub(1,900))
diz("warn",table.concat(avisosW,"\\n"):sub(1,900)) diz("ERROS",#erros) for i=1,math.min(5,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`));process.exit(0)
