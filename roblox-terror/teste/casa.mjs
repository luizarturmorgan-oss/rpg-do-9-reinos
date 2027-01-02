// monta a casa e confere: caminhos entre todos os lugares, e salva as peças para fotografar
import {roda} from './roda.mjs';import fs from 'fs';
const r=await roda(`
monta()
local Lg=workspace.Casa.Lugares local P={} for _,p in Lg:GetChildren() do P[#P+1]=p end
for _,a in workspace.Casa:GetChildren() do if a.Name=="Armario" then local q=a.PrimaryPart.CFrame*V3(0,0,-3) local p=novaI("Part") p.Name="SaidaArmario" p.CFrame=CFrame.new(q.X,q.Y>15 and 15 or 0,q.Z) P[#P+1]=p end end
for _,n in {"Disjuntor","Mamadeira","Banheira","Berco"} do P[#P+1]=workspace.Casa[n] end
local o=V3(-3,0,26) local ruim=0
for _,p in P do if p.Name~="VisitaNasce" then local c=caminho(o,p.Position) local f=c and c[#c].Position local d=f and ((f-p.Position)*V3(1,0,1)).Magnitude or 99
 if d>6 then ruim+=1 diz("LONGE",p.Name,p.Position,"dist",d) end end end
diz("lugares",#P,"ruins",ruim,"pecas",#pecasQ())
-- portas: o ponto certo fica livre
for _,m in workspace.Casa.Portas:GetChildren() do local p=m.Folha.Position local G=grade()[p.Y>15 and 1 or 0] if not G[math.round(p.X)][math.round(p.Z)] then diz("PORTA ENTUPIDA",m.Name) end end
local B=require(pastaL.Bonecos) local bs={} for _,n in {"baba","mordomo","bailarina","coelhao","bebe"} do local m=B[n]() local s=resolve(m) if s>0 then diz("PECA SOLTA",n,s) end bs[#bs+1]={n=n,p=pecas(m)} end
return table.concat(log,"\\n").."\\n@@"..js({casa=pecas(workspace.Casa),b=bs})`);
const [a,b]=r.split('\n@@');console.log(a.slice(0,3000));if(b){fs.writeFileSync('casa.json',b);console.log('ok',b.length)}process.exit(0)
