// joga noites inteiras no simulador. uso: node noite.mjs tarefas|roubo|bailarina|coelhao|porta|visita|dupla|celular
import {roda} from './roda.mjs';
const qual=process.argv[2]||'tarefas';
const so=n=>[['chegada = { Mordomo = 20, Bailarina = 125, Coelhao = 245 }',`chegada = { ${n} }`]];
const base=`
local E=monta() math.randomseed(SEMENTE)
LP=jogador("Ana",3) LP._v.UserId=3 Plrs._v.LocalPlayer=LP
local BIA=jogador("Bia",5)
poePai(LP,Plrs) if DOIS then poePai(BIA,Plrs) end
task.spawn(function() MOD.Servidor() end) task.spawn(function() MOD.Cliente() end)
anda(.5)
local gui=LP.PlayerGui.Turno
gui.Inicio.Caixa.Jogar.Activated:fire()
local vis={} local function at(k) return E:GetAttribute(k) end
pastaL.Efeito.OnClientEvent:Connect(function(t,a,b) if t=="aviso" then vis[#vis+1]=a end end)
local t=0 while at("Fase")~="noite" and t<40 do anda(.5) t+=.5 end
local function R(p) return (p or LP).Character.HumanoidRootPart end
local function poe(p,pl) R(pl).CFrame=CFrame.new(p.X,p.Y,p.Z) end
local function vaiA(q,pl) local r=R(pl) local c=caminho(r.Position-V3(0,3,0),q) assert(c,"sem caminho") for _,w in c do poe(w.Position+V3(0,3,0),pl) anda(.1) end end
local function prompt(nome,pl) local m,md for _,p in desc(workspace,{}) do if p._c=="ProximityPrompt" and p.ObjectText==nome then local d=(p.Parent.CFrame.Position-R(pl).Position).Magnitude if not md or d<md then m,md=p,d end end end return m,md end
local function usa(nome,pl) pl=pl or LP local p=prompt(nome,pl) if not p then diz("SEM BOTAO",nome) return end vaiA(p.Parent.CFrame.Position,pl) local d=(p.Parent.CFrame.Position-R(pl).Position).Magnitude if d>p.MaxActivationDistance then diz("LONGE DEMAIS",nome,d) end anda(p.HoldDuration) p.Triggered:fire(pl) anda(.2) end
local function bebeN() return workspace:FindFirstChild("Bebe") end
local function est(...) diz("["..math.floor((at("Hora") or 0)*10)/10 .."h]",...) end
local function fim() diz("avisos:",table.concat(vis," / ")) diz("SEM CAMINHO:",#SEMCAMINHO,SEMCAMINHO[1]) diz("warn:",table.concat(avisosW,"|"):sub(1,500)) diz("ERROS:",#erros) for i=1,math.min(4,#erros) do diz(erros[i]:sub(1,700)) end return table.concat(log,"\\n") end
est("fase",at("Fase"),"tarefa",at("Tarefa"),"hud",gui.Hud.Visible)
`;
const T={
tarefas:[so(''),`
local function hora(h) while at("Hora")<h and at("Fase")=="noite" do anda(1) end anda(.5) end
usa("Bebê") est("colo",LP:GetAttribute("Bebe"),at("Tarefa"))
hora(1) est(at("Tarefa"),"fome",at("Fome")) usa("Mamadeira") anda(4) est("fome",at("Fome"),"feitas",at("Feitas"))
hora(2) est(at("Tarefa")) for i=1,3 do usa("Janela") end est("feitas",at("Feitas"),at("Tarefa"))
hora(3) est(at("Tarefa"),"energia",at("Energia")) usa("Disjuntor") est("energia",at("Energia"),"feitas",at("Feitas"))
hora(4) est(at("Tarefa")) usa("Banheira") est("feitas",at("Feitas"))
hora(5) est(at("Tarefa")) usa("Ursinho") anda(2) est("feitas",at("Feitas"))
pastaL.Acao:FireServer("soltar") anda(.3) est("no chao",bebeN():GetAttribute("Pose"),bebeN().PrimaryPart.Position,LP:GetAttribute("Bebe"))
hora(6) est(at("Fase"),at("Texto")) anda(26) est(at("Fase"),at("Hora"),at("Tarefa"),"energia",at("Energia"))
return fim()`],
roubo:[so('Mordomo = 2'),`
usa("Bebê") local m local t=0 while LP.Character and not LP.Character:GetAttribute("Preso") and t<60 do anda(.2) t+=.2 end
est("agarrado em",t,"s") anda(.9) est("mole",LP.Character:GetAttribute("Mole"),"coracoes",LP:GetAttribute("Coracoes"),"levando",at("Levando"),"plat",LP.Character.Humanoid.PlatformStand)
t=0 while LP.Character:GetAttribute("Mole") do anda(.2) t+=.2 end est("levantou em",t,LP.Character.Humanoid.PlatformStand) local pres=0 for _,j in desc(LP.Character,{}) do if j.Name=="MolaJunta" then pres+=1 end end diz("molas que sobraram",pres)
local mo=workspace.Criaturas.Mordomo
for i=1,3 do poe(mo.PrimaryPart.Position+V3(3,-2,0)) LP.Character:SetAttribute("Olhar",V3(-1,0,0)) yawT=1 pastaL.Acao:FireServer("olhar",V3(-1,0,0),false) pastaL.Acao:FireServer("bater") anda(.8) end
est("depois de 3 empurroes: levando",at("Levando"),"pose",mo:GetAttribute("Pose"),"bebe",bebeN():GetAttribute("Pose"))
local p0=at("Fase") t=0 while at("Fase")=="noite" and t<200 do anda(.5) t+=.5 end est("fim sozinho",at("Fase"),at("Texto"),"apos",t)
return fim()`],
bailarina:[so('Bailarina = 2'),`
anda(4) local b=workspace.Criaturas.Bailarina local r=b.PrimaryPart
poe(V3(-28,18,28)) local p=V3(-28,19,12) r.CFrame=CFrame.new(p)
-- a camera do teste olha para -Z (yaw 0)
anda(.5) local a=r.Position anda(3) est("olhando: andou",(r.Position-a).Magnitude,"congelada",b:GetAttribute("Congelada"))
MOUSE=Vector2.new(50,0) anda(1) MOUSE=nil local a=r.Position anda(.8) est("sem olhar: andou",(r.Position-a).Magnitude,"preso",LP.Character:GetAttribute("Preso"),"mole",LP.Character:GetAttribute("Mole"),LP:GetAttribute("Coracoes"))
return fim()`],
coelhao:[so('Coelhao = 2'),`
anda(4) local b=workspace.Criaturas.Coelhao local r=b.PrimaryPart local poses={}
for i=1,40 do if not LP.Character:GetAttribute("Mole") then poe(V3(-3,3,26)) end if i==1 then r.CFrame=look(V3(-3,4,-4),V3(-3,4,10)) b.Humanoid._vai=nil end anda(.1) local q=b:GetAttribute("Pose") or "-" if poses[#poses]~=q then poses[#poses+1]=q end end
est("poses",table.concat(poses,">"),"coracoes",LP:GetAttribute("Coracoes"),"mole",LP.Character:GetAttribute("Mole"))
local t=0 while at("Fase")=="noite" and t<120 do anda(.5) t+=.5 end est(at("Fase"),at("Texto"),t) anda(25) est("de novo",at("Fase"),"coracoes",LP:GetAttribute("Coracoes"),"caido",LP:GetAttribute("Caido"))
return fim()`],
porta:[so('Mordomo = 2'),`
anda(3) local m=workspace.Criaturas.Mordomo local r=m.PrimaryPart
usa("Banheiro") local P=workspace.Casa.Portas.Banheiro.Folha est("fechada",P.CanCollide)
poe(V3(24,18,-20)) r.CFrame=CFrame.new(-3,20,-25)
for i=1,14 do pastaL.Acao:FireServer("falou") anda(1) if P.Transparency==1 then est("quebrou em",i,"s") break end end
local n=0 for _,q in workspace:GetChildren() do if q.Name=="Solto" then n+=1 end end est("lascas",n,"colide",P.CanCollide) anda(6) est("coracoes",LP:GetAttribute("Coracoes"))
-- esconderijo
poe(V3(-19,18,6)) usa("Armário") est("escondido",LP:GetAttribute("Escondido"),R().Position,R().Anchored) usa("Armário") est("saiu",LP:GetAttribute("Escondido"),R().Position)
return fim()`],
celular:[so(''),`
anda(1) local function toca(n) local b=gui.Hud["Toque"..n] b.Activated:fire() anda(.3) end
local lv=cam.CFrame.LookVector local i={Position=V3(600,150,0)} UIS.TouchStarted:fire(i,false) i.Position=V3(500,150,0) UIS.TouchMoved:fire(i,false) UIS.TouchEnded:fire(i,false) anda(.2) est("girou",(cam.CFrame.LookVector-lv).Magnitude)
lv=cam.CFrame.LookVector i={Position=V3(100,150,0)} UIS.TouchStarted:fire(i,false) i.Position=V3(50,150,0) UIS.TouchMoved:fire(i,false) anda(.2) est("direcional nao gira",(cam.CFrame.LookVector-lv).Magnitude)
local h=LP.Character.Humanoid toca("Agachar") est("agachado",h.WalkSpeed) toca("Agachar") est("em pe",h.WalkSpeed) h._v.MoveDirection=V3(0,0,-1) toca("Correr") est("correndo",h.WalkSpeed) toca("Correr")
toca("Luz") est("lanterna",LP.Character:GetAttribute("Lanterna")) toca("Bater") est("golpe",LP.Character:GetAttribute("Golpe")) usa("Bebê") est("botao chao",gui.Hud["ToqueChão"].Visible) toca("Chão") est("bebe",bebeN():GetAttribute("Pose")) toca("Cair") est("mole",LP.Character:GetAttribute("Mole"))
return fim()`],
nenem:[so('Mordomo = 2'),`
usa("Bebê") anda(3) local m=workspace.Criaturas.Mordomo local r=m.PrimaryPart
local function olha(v) LP.Character:SetAttribute("Olhar",v) end
local function frente(d) poe(V3(-3,3,10)) r.CFrame=look(V3(-3,5,10-d),V3(-3,5,-30)) m.Humanoid._vai=nil end
-- neném no bicho
frente(14) anda(.07) olha(V3(0,0,-1)) pastaL.Acao:FireServer("voadora") anda(.1) est("voadora com bebe recusada",LP.Character:GetAttribute("Pose"))
frente(6) pastaL.Acao:FireServer("tacar") for i=1,6 do anda(.06) local b=bebeN().PrimaryPart if not b.Anchored and not LP:GetAttribute("Bebe") then b.CFrame=b.CFrame+b.AssemblyLinearVelocity*.06 end if m:GetAttribute("Mole") then break end end
est("nenenzada: bicho mole",m:GetAttribute("Mole"),"bebe vel",bebeN().PrimaryPart.AssemblyLinearVelocity,"colide",bebeN().PrimaryPart.CanCollide)
bebeN().PrimaryPart.AssemblyLinearVelocity=V3(0,0,0) anda(.8) est("bebe pousou",bebeN():GetAttribute("Pose"),bebeN():GetAttribute("Mole"),bebeN().PrimaryPart.Anchored,bebeN().PrimaryPart.Position)
est("feliz",at("Choro")) return fim()`],
corrida:[so(''),`
-- corre de verdade (tecla Shift + direção) e deixa o cliente perceber sozinho
local h=LP.Character.Humanoid UIS.InputBegan:fire({KeyCode=Enum.KeyCode.LeftShift,UserInputType=Enum.UserInputType.Keyboard},false)
local function corre(nome,de,dir,ate) LP:SetAttribute("Coracoes",3) poe(de) h._v.MoveDirection=dir local alto=0 for i=1,40 do local q=R().Position local n=q+dir*(20/15) local para=ate(n) if not LP.Character:GetAttribute("Mole") then R().AssemblyLinearVelocity=para and V3() or dir*20 if not para then poe(n) end end quadro(1/15) alto=math.max(alto,R().Position.Y) if LP.Character:GetAttribute("Mole") then break end end est(nome,"mole",LP.Character:GetAttribute("Mole"),"parou em",R().Position,"vel",R().AssemblyLinearVelocity) h._v.MoveDirection=V3() R().AssemblyLinearVelocity=V3() anda(5) end
corre("corrimao do corredor",V3(-9,18,0),V3(1,0,0),function(n) return n.X>3.4 end)
corre("corrimao da ponta",V3(8,18,24),V3(0,0,-1),function(n) return n.Z<13.4 end)
corre("parede",V3(-3,3,-10),V3(0,0,-1),function(n) return n.Z<-32.4 end)
corre("corredor livre nao cai",V3(-3,18,25),V3(0,0,-1),function(n) return false end)
return fim()`],
bagunca:[so('Mordomo = 2'),`
anda(3) local m=workspace.Criaturas.Mordomo local r=m.PrimaryPart
local function olha(v) LP.Character:SetAttribute("Olhar",v) end
local function frente(d) poe(V3(-3,3,10)) r.CFrame=look(V3(-3,5,10-d),V3(-3,5,-30)) m.Humanoid._vai=nil end
-- voadora
frente(5) olha(V3(0,0,-1)) pastaL.Acao:FireServer("voadora") anda(.25) est("voadora: bicho mole",m:GetAttribute("Mole"),"vel",r.AssemblyLinearVelocity,"eu mole",LP.Character:GetAttribute("Mole"),"vida",LP:GetAttribute("Coracoes"))
local sobra=0 anda(4.2) for _,j in desc(m,{}) do if j.Name=="MolaJunta" or (j._c=="Motor6D" and j.Enabled==false) then sobra+=1 end end est("bicho levantou",m:GetAttribute("Mole"),m.Humanoid.PlatformStand,"sobras",sobra,"altura",r.Position.Y,"eu",LP.Character:GetAttribute("Mole"))
-- corrimão
anda(1) poe(V3(3,18,0)) pastaL.Acao:FireServer("corrimao",V3(1,0,0)) anda(.2) est("corrimao: mole",LP.Character:GetAttribute("Mole"),"altura",R().Position.Y,"vel",R().AssemblyLinearVelocity,"vida",LP:GetAttribute("Coracoes"))
anda(4) poe(V3(-3,3,10)) pastaL.Acao:FireServer("corrimao",V3(1,0,0)) anda(.2) est("longe do corrimao nao cai",LP.Character:GetAttribute("Mole"))
pastaL.Acao:FireServer("parede",V3(0,0,1)) anda(.2) est("parede: mole",LP.Character:GetAttribute("Mole"))
pastaL.Acao:FireServer("parede","x") pastaL.Acao:FireServer("corrimao") anda(.2)
return fim()`],
passe:[so(''),`
usa("Bebê") poe(V3(-3,3,10)) poe(V3(-3,3,2),BIA) LP.Character:SetAttribute("Olhar",V3(0,0,-1)) anda(.05) pastaL.Acao:FireServer("tacar") for i=1,8 do anda(.06) local b=bebeN().PrimaryPart if not LP:GetAttribute("Bebe") and not BIA:GetAttribute("Bebe") then b.CFrame=b.CFrame+b.AssemblyLinearVelocity*.06 end end
est("Bia agarrou",BIA:GetAttribute("Bebe"),"mole",bebeN():GetAttribute("Mole"),"colide",bebeN().PrimaryPart.CanCollide) return fim()`],
visita:[so(''),`
usa("Bebê") while at("Hora")<5 and at("Fase")=="noite" do anda(1) if prompt("Porta da frente") then usa("Porta da frente") anda(1.5) local c={} for _,m in workspace.Criaturas:GetChildren() do c[#c+1]=m.Name end est("abriu",table.concat(c,","),"mole",LP.Character:GetAttribute("Mole"),"porta aberta",not workspace.Casa.PortaDaFrente.Esquerda.Folha.CanCollide) anda(6) est("porta fechou",workspace.Casa.PortaDaFrente.Esquerda.Folha.CanCollide) end end
-- amigo acorda amigo
est(at("Fase"),at("Texto")) return fim()`],
dupla:[so('Mordomo = 2'),`
-- sem pegar o bebê, para a noite não acabar antes
local t=0 while not BIA:GetAttribute("Caido") and t<150 and at("Fase")=="noite" do anda(.25) t+=.25 poe(V3(-41.6,3,-14)) local m=M.FindFirstChild(workspace.Criaturas,"Mordomo") if m and not BIA.Character:GetAttribute("Mole") and not BIA.Character:GetAttribute("Preso") then poe(m.PrimaryPart.Position+m.PrimaryPart.CFrame.LookVector*4-V3(0,2,0),BIA) end end
est("Bia caiu",BIA:GetAttribute("Caido"),t,at("Fase"))
local p=prompt("Bia") if p then poe(p.Parent.Position+V3(2,1,0)) p.Triggered:fire(LP) anda(.3) est("acordou: caido",BIA:GetAttribute("Caido"),"coracoes",BIA:GetAttribute("Coracoes"),"mole",BIA.Character:GetAttribute("Mole")) else diz("sem prompt") end
return fim()`]};
const [tr,c]=T[qual];console.log('== '+qual+'\n'+(await roda(`local DOIS=${qual=='dupla'||qual=='passe'} local SEMENTE=${process.argv[3]||7}\n`+base+c,tr,qual=='celular')).slice(0,4500));process.exit(0)
