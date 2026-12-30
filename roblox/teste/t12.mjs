// t12 <0 pc|1 toque>: aperta teclas, mouse, controle e botões da tela
import {roda} from './roda.mjs';import fs from 'fs';
const J=fs.readFileSync('jogo.luau','utf8');const t=process.argv[2]=='1';
console.log(await roda(J+`
local ESC=${t} and "arqueiro" or "guerreiro" pede("nasce","dragao",ESC,1,1) anda(13) for i=1,10 do pede("dono","maestria") end pede("dono","moedas")
local function acheB(txt) for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text:find(txt,1,true) then return b end end end
local function toca(txt) local b=acheB(txt) if not b then diz("SEM BOTAO",txt) return end b.Activated:fire() anda(.3) end
diz("ajuda aberta",acheB("✕")~=nil) toca("✕")
local ac={} ev.Acao.OnServerEvent:Connect(function(_,n,...) local a={...} local q=n for i=1,2 do if type(a[i])=="string" or type(a[i])=="number" or type(a[i])=="boolean" then q=q..":"..tostring(a[i]) end end ac[#ac+1]=q end)
local function K(n,dur) local i={KeyCode=Enum.KeyCode[n],UserInputType=Enum.UserInputType.Keyboard} UIS.InputBegan:fire(i,false) anda(dur or .3) UIS.InputEnded:fire(i,false) anda(.15) end
local function mouse(b,dur) local i={KeyCode=Enum.KeyCode.World0,UserInputType=Enum.UserInputType[b]} UIS.InputBegan:fire(i,false) anda(dur) UIS.InputEnded:fire(i,false) anda(.15) end
local function reg(n) diz(n,"→",table.concat(ac,","):sub(1,150)) ac={} end
local tit=function() for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Name=="AbaAtual" then return b.Text end end return "nenhuma" end
if not TOQUE then
 vai(Mapa.ponto(1,Mapa.L[1].campos[3])) anda(1)
 diz("camera",cam.CameraType,UIS.MouseBehavior,cam.CFrame.Position-C().PrimaryPart.Position) MOUSE=V2(40,10) anda(.2) MOUSE=nil diz("gira",cam.CFrame.LookVector)
 mouse("MouseButton1",1.6) reg("clique 1,6s") mouse("MouseButton2",.9) reg("direito") K("F") reg("F")
 pede("arma","espada1") for _,k in {"R","Y","U","V","Z","X","O","H","F"} do K(k) reg(k) anda(.6) end
 pede("dono","vida") K("One") diz("arma",ultimo.arma) K("Two") diz("arma",ultimo.arma,ultimo.escudo) K("F") mouse("MouseButton2",.4) reg("escudo")
 UIS.InputChanged:fire({UserInputType=Enum.UserInputType.MouseWheel,Position=V3(0,0,1)},false) anda(.4) diz("roda",ultimo.arma) TECLAB.LeftControl=true UIS.InputChanged:fire({UserInputType=Enum.UserInputType.MouseWheel,Position=V3(0,0,1)},false) TECLAB={}
 K("LeftShift",.1) anda(.3) local n=0 for _,m in mobs() do if m:FindFirstChild("Brilho") then n+=1 end end diz("mira travada",n) K("LeftShift",.1) K("LeftShift",.6) K("Backquote") K("LeftAlt") K("Q") K("J",.6) K("K",.5) reg("resto") K("Backquote")
 K("Zero") diz("pausa",acheB("Continuar")~=nil) K("Zero") K("F2") diz("limpa",gui.Painel.Visible) K("F2") diz("volta",gui.Painel.Visible) for _,k in {"E","P","T","Tab","F1"} do K(k) diz(k,tit(),UIS.MouseBehavior) K(k) diz("fecha",acheB("✕")==nil) end
 K("I") diz(vistos[#vistos]) K("Backspace")
 for _,q in {{"ButtonL1","ButtonA"},{"ButtonR1","ButtonA"}} do local i={KeyCode=Enum.KeyCode[q[1]],UserInputType=Enum.UserInputType.Gamepad1} UIS.InputBegan:fire(i,false) K(q[2]) UIS.InputEnded:fire(i,false) reg(q[1]) end for _,k in {"ButtonR2","ButtonL2","ButtonY","DPadUp","DPadDown","DPadLeft","ButtonL3","ButtonR3","ButtonSelect"} do K(k) end reg("controle") toca("✕")
else
 for _,b in {"⚔️","🛡️"} do local x=acheB(b) local i=novaI("InputObject") i._v.UserInputType=Enum.UserInputType.Touch i._v.UserInputState=Enum.UserInputState.Begin x.InputBegan:fire(i) anda(1.3) i._v.UserInputState=Enum.UserInputState.End i.Changed:fire() anda(.3) reg(b) end
 for _,b in {"💨","🏃","🎯","🐴","🧎","🔄","✋","🎒"} do toca(b) reg(b) end for _,a in {"ARMAS","ROUPAS","MATERIAIS","ÁRVORE","Caminhos","AMIGOS","CONFIG","Gráficos","MISSÕES","HONRA","MAPA","Nethrak","GUIA","DONO"} do toca(a) end toca("VOLTAR") toca("🗺️") toca("✕") toca("👑") toca("Chefe de Garra") anda(1) diz(#mobs())
 for _,a in {"Continuar","Arena","amigos","Personagem","Missões","Honra","Mapa","Habilidades","Config","Controles","Salvar","Avisar","Voltar para casa"} do toca("☰") toca(a) diz(a,tit(),vistos[#vistos]) if acheB("✕") then toca("✕") end end
 toca("☰") toca("Personagem") toca("›") daTela("Ruivo") anda(.3) toca("Salvar visual") anda(.3) diz("visual",ultimo.corte,ultimo.cabelo)
 toca("☰") toca("Avisar") toca("Fiquei") toca("Enviar") anda(.3) diz("aviso",acheB("enviado")~=nil or acheB("Tente")~=nil) toca("✕") diz("arena",C().PrimaryPart.Position)
 pede("arena") anda(.5) diz("arena",(C().PrimaryPart.Position-Mapa.PVP).Magnitude) toca("☰") do local u for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Text=="🚪 Sair" and b.Visible then u=b end end u.Activated:fire() end pede("dono","moedas") pede("arma","espada1") pede("roupa","viajante") anda(.5) diz("titulo",cam.CameraType,acheB("Opções")~=nil) daTela("Jogar") anda(1) diz("voltou",gui.Painel.Visible,ultimo.honra,js(ultimo.hr)) diz("camera",cam.CameraType)
end
diz("caminho",pede("espec",ESC=="arqueiro" and "mistico" or "cavaleiro")) anda(.4) local n=0 for _,b in desc(gui,{}) do if b._c=="TextButton" then n+=1 end end diz("botoes",n)
diz("warn",table.concat(avisosW,"\\n"):sub(1,900)) diz("ERROS",#erros) for i=1,math.min(5,#erros) do diz(erros[i]:sub(1,500)) end
return table.concat(log,"\\n")`,{toque:t,x:t?844:1280,y:t?350:720}));process.exit(0)
