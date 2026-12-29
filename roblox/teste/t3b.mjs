import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');
let r=await roda(J.replace("nasce() poePai(LP,Plrs)",`dados["j_77"]={raca="anjo",classe="guerreiro",moedas=300,honra=20,xp=0,maestria=${+process.argv[2]-2},pontos=9,atr={vida=2,forca=6,mana=0,vel=0,poder=0},armas={espada=true,espadaGrande=true},arma="espadaGrande",roupas={comum=true},roupa="comum",missao=${process.argv[2]},conta=0,lugares={},kills=9,cabelo=1,corte=1,lembra={}} nasce() poePai(LP,Plrs)`)+`
diz("criacao aberta", #gui._ch, "moradores", #workspace.Moradores._ch)
anda(1) pede("estado") anda(.3) diz("save antigo ok",ultimo.missao,js(ultimo.mats),ultimo.fases)
diz("terreno", js(terr))
diz("vida", C().Humanoid.MaxHealth, "arma", C():GetAttribute("Arma"), "missao", ultimo.missao)
diz("prep") local p0=nil
local de,ate=${process.argv[2]},${process.argv[3]}
-- chefes na ordem
for i=de,ate do local ms=Dados.MISSOES[i] 
 if ms.i=="fala" then fala("Bruxa dos Nove Reinos") elseif ms.i=="chefe" then
  local pos=Mapa.COVIL for k,q in Dados.REINOS do if q.chefe.id==ms.k then pos=Mapa.ponto(k,Mapa.ARENA) end end
  vai(pos+V3(0,0,20)) anda(1.2) local m,d=acha(true) if not m or d>90 then diz("SEM CHEFE",ms.k) break end
  local n=m.Name diz(n,string.format("%.1f",luta(m,150)),"missao",ultimo.missao,"M",ultimo.maestria,"moedas",ultimo.moedas) anda(0.5) end end
anda(1) diz("honra",ultimo.honra) M.Destroy(LP) Plrs.PlayerRemoving:fire(LP) anda(1)
local d=dados["j_77"] diz("salvo", d and d.missao, d and d.moedas)
diz("remotos",js(remN)) diz("avisos",#vistos, table.concat(vistos," | "):sub(1,900))
diz("warn",table.concat(avisosW,"\\n"):sub(1,800)) diz("ERROS",#erros) for i=1,math.min(6,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`,{x:844,y:350,toque:true});
console.log(r);process.exit(0)
