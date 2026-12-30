// t18: música (escolha, luta, volta à calma), treino dos botões, janelas novas
import {roda} from './roda.mjs';import fs from 'fs';
console.log(await roda(`dados["j_77"]={classe="guerreiro",raca="humano",missao=6,maestria=30,moedas=1000,arma="espada",armas={espada=true},roupas={comum=true},atr={forca=5,vida=20,vel=0,mana=0,poder=0},giros=5}\n`+fs.readFileSync('jogo.luau','utf8')+fs.readFileSync('base2.luau','utf8')+`
local Mu=require(pastaL.Musica) pcall(function() pastaL:SetAttribute("Musicas",'{"manha":1,"estrada":2,"aco":3,"furia":4,"chefe":5}') end) diz("tem",Mu.tem()) if not Mu.tem() then Mu.recebe('{"manha":1,"estrada":2,"aco":3,"furia":4,"chefe":5}') diz("tem",Mu.tem()) end
anda(3) diz("toca",Mu.agora()) vai(Mapa.ponto(1,Mapa.L[1].campos[4])) anda(3) diz("luta",Mu.agora()) vai(Mapa.ponto(1,Mapa.L[1].inicio)) anda(12) diz("calma",Mu.agora())
diz("cfg",pede("cfg",.5,.5,false,2,.3)) pede("estado") anda(.3) diz(js(ultimo.cfg))
for _,a in {"racas","classes","tecnicas","missoes","mapa","ajuda","config","armas"} do ev.Abre:FireClient(LP,a,"X") anda(.4) local n=0 for _,o in desc(gui,{}) do n=n+1 end diz(a,n) end
return fimT()`));process.exit(0)
