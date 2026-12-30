import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(fs.readFileSync('jogo.luau','utf8')+`
pede("nasce","humano","guerreiro",1,1) anda(9) local c=C() local p=Mapa.loc(1,"inicio") local v=Mapa.ponto(1,V3(-150,0,-250)) local d=((p-v)*V3(1,0,1)).Unit vai(p)
c.PrimaryPart.CFrame=look(c.PrimaryPart.Position,c.PrimaryPart.Position+d) anda(.4) c.PrimaryPart.CFrame=look(c.PrimaryPart.Position,c.PrimaryPart.Position+d) resolve(c) local q=c.PrimaryPart.Position
local P=pecas(c) for _,m in workspace.Moradores:GetChildren() do if (m.PrimaryPart.Position-p).Magnitude<300 then resolve(m) for _,x in pecas(m) do P[#P+1]=x end end end
return js({p=P,q={q.X,q.Y,q.Z},d={d.X,d.Z}})`);fs.writeFileSync('hero.json',r);console.log(r.slice(0,200).includes('ERRO')?r.slice(0,300):r.length,r.slice(-90));process.exit(0)
