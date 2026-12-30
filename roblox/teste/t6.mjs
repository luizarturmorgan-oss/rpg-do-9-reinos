import {roda} from './roda.mjs';import fs from 'fs';
const J='local SEM_JOGAR=true\n'+fs.readFileSync('jogo.luau','utf8');const [,,x,y,toque,saida]=process.argv;
let r=await roda(J+`
local function dump(o) local r={c=o._c,f={}} for k,v in o._v do local t=typeof(v)
 if t=="UDim2" then r[k]={v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset} elseif t=="Vector2" then r[k]={v.X,v.Y} elseif t=="UDim" then r[k]={v.Scale,v.Offset} elseif t=="Color3" then r[k]={v.R,v.G,v.B} elseif t=="EnumItem" then r[k]=v.Name elseif t=="Font" then r[k]={v.Peso,v.Estilo} elseif t=="ColorSequence" or t=="NumberSequence" then local q=v.a if type(q[1])=="table" and getmetatable(q[1])==nil then local L={} for i,p in q[1] do local x=p.a[2] L[i]={p.a[1],type(x)=="number" and x or {x.R,x.G,x.B}} end r[k]=L else local function c(x) return type(x)=="number" and x or {x.R,x.G,x.B} end r[k]={{0,c(q[1])},{1,c(q[2] or q[1])}} end elseif t=="number" or t=="string" or t=="boolean" then r[k]=v end end
 if o._c=="ViewportFrame" then r.p={} for _,m in o._ch do if m._c=="Model" then resolve(m) r.p=pecas(m) end end else for _,c in o._ch do table.insert(r.f,dump(c)) end end return r end
local o={} local function foto(n) anda(0.5) o[#o+1]={n=n,g=dump(gui)} end
local function toca(x) for _,b in desc(gui,{}) do if b._c=="TextButton" and (b.Name==x or b.Text:find(x,1,true)) then b.Activated:fire() anda(.3) return end end error("sem botao "..x) end
foto("titulo") toca("Opções") foto("opcoes") toca("Jogar") foto("roleta") toca("GIRAR") anda(4) foto("saiu") toca("Continuar") foto("classe")
toca("Guerreiro") toca("Visual") toca("Loiro") foto("visual") toca("COMEÇAR") anda(1) foto("chega") anda(5) foto("lenda") anda(3.5) foto("capitulo") anda(4) foto("guia") toca("VOLTAR")
for i=1,9 do pede("dono","maestria") end pede("dono","moedas") pede("dono","mats") pede("espec","cavaleiro") vai(Mapa.loc(1,"inicio")) anda(1.5) foto("jogo")
toca("☰") foto("pausa") toca("Personagem") foto("perso") toca("Voltar") toca("🎒") foto("perfil") toca("ARMAS") foto("armas") toca("ÁRVORE") foto("arvore") toca("Caminhos") foto("caminhos") for _,q in {"AMIGOS","CONFIG","MISSÕES","HONRA"} do toca(q) foto(q) end toca("MAPA") foto("mapa") toca("Valdoria") foto("mapa1") toca("DONO") foto("dono") toca("VOLTAR") toca("☰") toca("Avisar") foto("problema") toca("VOLTAR")
fala("Ferreiro") foto("ferreiro") toca("Forjar") foto("forja") toca("VOLTAR") fala("Cavalariço") foto("cavalos") toca("VOLTAR") fala("Costureira") foto("costura") toca("VOLTAR")
vai(Mapa.TORRE(2).Position+V3(8,0,8)) pede("dono","torres") ev.Abre:FireClient(LP,"torre","Torre das Presas",{2}) anda(.4) foto("torre") toca("VOLTAR") pede("entra",2,3) anda(3.5) foto("sala")
if #erros>0 then return "E "..erros[1] end
return js(o)`,{x:+x,y:+y,toque:toque=='1'});
if(r[0]!='[')console.log(r.slice(0,900));else fs.writeFileSync(saida,r);process.exit(0)
