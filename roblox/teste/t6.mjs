import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');const [,,x,y,toque,saida]=process.argv;
let r=await roda(J+`
local function dump(o) local r={c=o._c,f={}} for k,v in o._v do local t=typeof(v)
 if t=="UDim2" then r[k]={v.X.Scale,v.X.Offset,v.Y.Scale,v.Y.Offset} elseif t=="Vector2" then r[k]={v.X,v.Y} elseif t=="UDim" then r[k]={v.Scale,v.Offset} elseif t=="Color3" then r[k]={v.R,v.G,v.B} elseif t=="EnumItem" then r[k]=v.Name elseif t=="number" or t=="string" or t=="boolean" then r[k]=v end end
 if o._c=="ViewportFrame" then r.p={} for _,m in o._ch do if m._c=="Model" then resolve(m) r.p=pecas(m) end end else for _,c in o._ch do table.insert(r.f,dump(c)) end end return r end
local o={} local function foto(n) anda(0.5) o[#o+1]={n=n,g=dump(gui)} end
foto("roleta") local function toca(x) for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text:find(x,1,true) then b.Activated:fire() anda(.3) return end end end
toca("GIRAR") foto("girando") anda(4) foto("saiu") toca("Continuar") foto("criar")
for _,q in {"Comprido","Loiro","Guerreiro","COMEÇAR"} do toca(q) end anda(1.4) foto("ajuda") toca("✕")
for i=1,9 do pede("dono","maestria") end pede("dono","moedas") pede("dono","mats") pede("espec","cavaleiro") pede("peca",2,1) vai(Mapa.ponto(1,V3(-48,0,-40))) pede("peca",2,1) pede("peca",1,1) anda(.5) foto("jogo")
fala("Ferreiro") foto("ferreiro") toca("Forjar") foto("forja") toca("✕") toca("🎒") foto("mochila") toca("Técnicas") foto("tecnicas") toca("Atributos") foto("atributos") toca("Mapa") foto("mapa") toca("Dono") foto("dono") toca("✕")
fala("Cavalariço") foto("cavalos") toca("✕") vai(Mapa.TORRE(2).Position+V3(8,0,8)) pede("dono","torres") ev.Abre:FireClient(LP,"torre","Torre das Presas",{2}) anda(.4) foto("torre") toca("✕") pede("entra",2,3) anda(3.5) foto("sala") ev.Abre:FireClient(LP,"venceu","Torre das Presas, andar 3",{2,3,31,1}) anda(1.2) foto("venceu") toca("Sair")
if #erros>0 then return "E "..erros[1] end
return js(o)`,{x:+x,y:+y,toque:toque=='1'});
if(r[0]!='[')console.log(r.slice(0,900));else fs.writeFileSync(saida,r);process.exit(0)
