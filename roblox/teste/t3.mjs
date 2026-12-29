import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
let r=await roda(J+`
diz("criacao aberta", #gui._ch, "moradores", #workspace.Moradores._ch)
diz("nasce", pede("nasce","anjo","guerreiro",2,3)) anda(0.5)
diz("terreno", js(terr))
diz("vida", C().Humanoid.MaxHealth, "arma", C():GetAttribute("Arma"), "missao", ultimo.missao)
fala("Chefe da Aldeia") diz("missao", ultimo.missao, "moedas", ultimo.moedas)
for _,q in {V3(0,0,-50),V3(0,0,44),V3(0,0,-126)} do vai(Mapa.ponto(1,q)) anda(0.6) end
diz("missao", ultimo.missao) fala("Chefe da Aldeia")
for i=1,5 do vai(Mapa.ponto(1,Mapa.CAMPOS[3])) anda(1) local m=acha() local n=m.Name diz(n,"morreu em",string.format("%.1f",luta(m,40)),"conta",ultimo.conta) anda(0.3) end
fala("Chefe da Aldeia") diz("missao", ultimo.missao)
fala("Bruxa dos Nove Reinos") diz("missao", ultimo.missao, "maestria", ultimo.maestria,"moedas",ultimo.moedas)
-- chefes na ordem
for i=7,#Dados.MISSOES do local ms=Dados.MISSOES[i]
 if ms.i=="fala" then fala("Bruxa dos Nove Reinos") elseif ms.i=="chefe" then
  local pos=Mapa.COVIL for k,q in Dados.REINOS do if q.chefe.id==ms.k then pos=Mapa.ponto(k,Mapa.ARENA) end end
  vai(pos+V3(0,0,20)) anda(1.2) local m,d=acha(true) if not m or d>90 then diz("SEM CHEFE",ms.k) break end
  local n=m.Name diz(n,string.format("%.1f",luta(m,150)),"missao",ultimo.missao,"M",ultimo.maestria,"moedas",ultimo.moedas) anda(0.5) end end
diz("arma", pede("arma","colossal1")) diz(pede("arma","colossal2")) diz(pede("arma","katana2"))
for _,q in Dados.ROUPAS do local a,b=pede("roupa",q[1]) if not a then diz(q[1],b) end end
diz("ponto",pede("ponto","forca"),pede("ponto","xx"))
anda(1) diz("honra",ultimo.honra) M.Destroy(LP) Plrs.PlayerRemoving:fire(LP) anda(1)
local d=dados["j_77"] diz("salvo", d and d.missao, d and d.moedas)
diz("remotos",js(remN)) diz("avisos",#vistos, table.concat(vistos," | "):sub(1,900))
diz("warn",table.concat(avisosW,"\\n"):sub(1,800)) diz("ERROS",#erros) for i=1,math.min(6,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`,{x:844,y:350,toque:true});
console.log(r);process.exit(0)
