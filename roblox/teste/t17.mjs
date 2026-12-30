// t17: Paladino e a Vigília; o final, a onipresença, o treino e as carroças
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8')+fs.readFileSync('base2.luau','utf8'),parte=process.argv[2]||'0';
const P=`dados["j_77"]={classe="guerreiro",raca="humano",esp="berserker",missao=${parte=='0'?6:'FIM'},maestria=30,moedas=1000,arma="espadaGrande",armas={espada=true,espadaGrande=true},roupas={comum=true},atr={forca=28,vida=20,vel=0,mana=0,poder=0},giros=5,dom=DOM,torres={t2=15},tut=true}\n`.replace('FIM','#require(pastaL.Dados).MISSOES').replace('DOM','(function() local D=require(pastaL.Dados) local d={golpePesado=70} for _,h in D.espec("mago","elemental").hab do d[h]=65 end return d end)()');
console.log(await roda('CHAOR=true\n'+P+J+(parte=='0'?`
anda(1) diz("req",js(Dados.reqPaladino(ultimo))) fala("Mestre do Escudo") op(1) op(1) anda(3) diz("sala",C():GetAttribute("Sala"))
local ini=agoraV while C():GetAttribute("Sala") and agoraV-ini<90 do imortal() local m=acha() if m then luta(m,3) else anda(.3) end end diz("durou",agoraV-ini,"vig",ultimo.vig) anda(2)
op(1) anda(1) diz("evo",js(ultimo.evo),ultimo.roupa,ultimo.moedas) for i=1,3 do prox() end
local L=Dados.tecnicas(ultimo.classe,ultimo.esp,ultimo.evo) diz(table.concat(L," ")) anda(3)
vai(Mapa.ponto(1,Mapa.L[1].campos[4])) anda(2)
for i=#L-2,#L do local a=ultimo.mana age("poder",V3(0,0,-1),i) anda(1.4) diz(L[i],a,ultimo.mana,C():GetAttribute("Lamina")) end anda(8)
return fimT()`:`
anda(2) diz("missao",Dados.MISSOES[ultimo.missao].i)
diz("aparece",pede("aparece",300,-60)) diz(C().PrimaryPart.Position) diz("mar",pede("aparece",-3900,-3900)) anda(4) diz("no reino 3",pede("aparece",580,-1404)) anda(1) diz(C().PrimaryPart.Position)
local n=#workspace.Cenario:GetChildren() anda(8) diz("cenario",n,#workspace.Cenario:GetChildren())
local L=Mapa.CONT.ESTRADA local ja=false for x=1,40 do local p=Mapa.CONT.ESTRADA[1+x%#L] local a,b=p:match("([%-%d]+),([%-%d]+)") vai(V3(tonumber(a),3,tonumber(b))) anda(1) for _,m in workspace.Cenario:GetChildren() do if m:FindFirstChild("Cabo") or m._c=="Model" and m.Name~="Bicho" then ja=m end end if ja then break end end
diz("carroca",ja and ja.Name) if ja then ja.PrimaryPart.ProximityPrompt.Triggered:fire(LP) anda(.2) for i=1,5 do prox() end end
pede("dono","x")
ev.Abre:FireClient(LP,"final","") anda(1) diz("final",workspace:FindFirstChild("Final")~=nil,gui:FindFirstChild("CenaFinal")~=nil) local t0=agoraV for i=1,200 do anda(.5) if not workspace:FindFirstChild("Final") then break end end diz("acabou em",agoraV-t0,gui:FindFirstChild("CenaFinal"))
return fimT()`)));process.exit(0)
