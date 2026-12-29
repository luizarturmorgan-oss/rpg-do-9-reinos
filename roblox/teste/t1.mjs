import {roda} from './roda.mjs';import fs from 'fs';
let r=await roda(`
local D,B,R,A,C=require(pastaL.Dados),require(pastaL.Boneco),require(pastaL.Roupas),require(pastaL.Armas),require(pastaL.Criaturas)
local o={roupas={},racas={},bichos={},armas={}}
local solto=0
for _,q in D.ROUPAS do local m=B.novo({pele=0xe8b48c}) R.veste(m,{roupa=q[1],pele=0xe8b48c}) solto+=resolve(m) o.roupas[#o.roupas+1]={n=q[2],p=pecas(m)} end
for i,id in D.ORDEM_RACAS do local q=D.RACAS[id] local cl=D.CLASSES[D.ORDEM_CLASSES[i%4+1]] local m=B.novo({pele=q.pele}) R.veste(m,{roupa="comum",raca=id,pele=q.pele,corte=i%3+1}) A.empunha(m,cl.arma) resolve(m) o.racas[#o.racas+1]={n=q.n,p=pecas(m)} end
local function bic(d) local m,q,a=C.monta(d) solto+=resolve(m) o.bichos[#o.bichos+1]={n=d.n,p=pecas(m)} end
for _,d in D.BICHOS do bic(d) end for _,r in D.REINOS do bic(r.chefe) end bic(D.IGNAROTH)
for _,id in D.ORDEM_ARMAS do local m=B.novo({}) R.veste(m,{roupa="comum",pele=0xe8b48c}) A.empunha(m,id) resolve(m) o.armas[#o.armas+1]={n=D.ARMAS[id].n,p=pecas(m)} end
o.solto=solto
return js(o)`);
if(r[0]!='{')console.log(r.slice(0,1500));else{fs.writeFileSync('p.json',r);const j=JSON.parse(r);console.log(r.length,'soltas',j.solto,j.roupas.map(q=>q.p.length).join(' '),'|',j.bichos.map(q=>q.p.length).join(' '))}
process.exit(0)
