// t9: torres, portal, cavalo, escudo, forja, pedidos, amigos, morte dentro da torre e save
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
console.log(await roda(J+`
pede("nasce","humano","guerreiro",1,1) anda(1)
pede("dono","moedas") pede("dono","moedas")
pede("dono","torres") pede("arma","colossal1") local function sala() for i=1,900 do C().Humanoid.Health=C().Humanoid.MaxHealth local m,d=acha() if m and d<110 then luta(m,25) else anda(.2) end if not C():GetAttribute("Sala") then return "fora" end for _,b in desc(gui,{}) do if b._c=="TextLabel" and b.Text=="Vitória!" then return "venceu" end end end return "tempo" end
-- portal
vai(Mapa.DEZ) for _,f in {2,4,10} do diz("fase",f,pede("entra",0,f)) anda(.5) diz(sala()) diz("fases",ultimo.fases) if f<10 then pede("saiSala") anda(2) vai(Mapa.DEZ) end end
pede("saiSala") anda(1) diz("junto",pede("junto"))
for _,a in {{"entra","x",1},{"entra",2,0/0},{"entra",2,-1},{"peca","a"},{"peca",1,9},{"espec",{}},{"afia",5},{"cavalo","x"},{"dono","ir","x"}} do pede(table.unpack(a)) end age("defende",{}) age("poder",nil,{}) age("poder",nil,"r3") anda(.3)
local ok,f=pcall(function() ESTUDIO=false return pede("dono","moedas") end) diz("sem ser dono",ok,f)
M.Destroy(LP) Plrs.PlayerRemoving:fire(LP) anda(1) local d=dados["j_77"] diz("save",js(d):sub(1,900))
diz("warn",table.concat(avisosW,"\\n"):sub(1,900)) diz("ERROS",#erros) for i=1,math.min(5,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`));process.exit(0)
