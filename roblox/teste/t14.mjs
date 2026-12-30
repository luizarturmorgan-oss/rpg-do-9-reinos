// t14: a roleta só gira 5 vezes, respeita as chances, guarda o resultado e o jogador não escolhe a raça
import {roda} from './roda.mjs';import fs from 'fs';
console.log(await roda(fs.readFileSync('jogo.luau','utf8')+`
diz("sem girar",pede0("nasce","guerreiro",1,1)) diz("trapaça",pede0("nasce","dragao","guerreiro"))
diz("gira",pede0("gira")) diz("sem esperar",pede0("gira")) for i=1,5 do anda(3.2) diz("gira",pede0("gira")) end
anda(.5) diz("salvo",dados["j_77"].raca,dados["j_77"].giros,dados["j_77"].classe) nasce() anda(1) diz("renasce sem classe ok")
diz("nasce",pede0("nasce","mago",1,1)) anda(.3) diz(ultimo.raca,ultimo.classe) diz("depois",pede0("gira"))
diz("ERROS",#erros) for i=1,math.min(4,#erros) do diz(erros[i]:sub(1,400)) end return table.concat(log,"\\n")`));process.exit(0)
