local Dados,B,Mapa=require(pastaL.Dados),require(pastaL.Boneco),require(pastaL.Mapa)
LP=novaI("Player") LP._v.UserId=77 LP._v.Name="Teste" poePai(novaI("PlayerGui"),LP) LP._ch[1]._v.Name="PlayerGui"
Plrs._v.LocalPlayer=LP
local function nasce()
	if LP._v.Character then M.Destroy(LP._v.Character) end
	local c=B.novo({nome="Teste"}) local h=B.humanoide(c,"Teste",100,16,nil)
	LP._v.Character=c poePai(c,workspace) LP.CharacterAdded:fire(c)
	return c
end
local function anda(t,dt) for i=1,math.ceil(t/(dt or 1/20)) do passo(dt or 1/20) end end
local log={}
local function diz(...) local t={...} for i=1,#t do t[i]=tostring(t[i]) end table.insert(log,table.concat(t," ")) end
task.spawn(function() MOD.Servidor() end)
nasce() poePai(LP,Plrs) Plrs.PlayerAdded:fire(LP)
task.spawn(function() MOD.Cliente() end)
anda(2)
local gui=LP._ch[1].Legends
local function daTela(n) for _,b in desc(gui,{}) do if b._c=="TextButton" and b.Name==n then b.Activated:fire() return true end end end
if not SEM_JOGAR then assert(daTela("Jogar"),"sem tela inicial") anda(.3) end
local ev=pastaL
local function age(...) ev.Acao:FireServer(...) end
local ultimo
ev.Estado.OnClientEvent:Connect(function(e) ultimo=e end)
local vistos={}
ev.Aviso.OnClientEvent:Connect(function(t,tp) if t~="" then table.insert(vistos,tp..":"..t) end end)
local pede pede=function(...) local r={} local a={...} task.spawn(function() r={ev.Pede:InvokeServer(table.unpack(a))} end) anda(0.2) return r[1],r[2] end
-- nos testes a roleta gira uma vez e o painel do dono acerta a raça pedida
local pede0=pede
pede=function(n,...) if n~="nasce" then return pede0(n,...) end local a={...} pede0("gira") local r=pede0("nasce",a[2],a[3],a[4]) pede0("dono","raca",a[1]) return r end
local function C() return LP._v.Character end
local function vai(p) M.PivotTo(C(),CFrame.new(p.X,p.Y+3,p.Z)) end
local function mobs() return workspace.Monstros:GetChildren() end
local function acha(cl) local r,md=nil,1e9 for _,m in mobs() do if not m:GetAttribute("Morto") and (not cl or m:GetAttribute("Chefe")) then local d=(m.PrimaryPart.Position-C().PrimaryPart.Position).Magnitude if d<md then r,md=m,d end end end return r,md end
local function luta(m,t)
	local ini=agoraV
	while agoraV-ini<t and m._par and not m:GetAttribute("Morto") do
		C().Humanoid.Health=C().Humanoid.MaxHealth
		local q=m.PrimaryPart.Position local r=C().PrimaryPart
		local d=(q-r.Position)*V3(1,0,1)
		local e=(m:GetAttribute("Esc") or 1)*2
		if d.Magnitude>5+e then r.CFrame=look(r.Position+d.Unit*math.min(d.Magnitude-3,20/20),q*V3(1,0,1)+V3(0,r.Position.Y,0)) else r.CFrame=look(r.Position,V3(q.X,r.Position.Y,q.Z)) end
		age("atacar",(q-r.Position).Unit) passo(1/20)
	end
	return agoraV-ini
end
local function fala(n) for _,m in workspace.Moradores:GetChildren() do if m.Name==n then vai(m.PrimaryPart.Position) anda(0.3) m.PrimaryPart.ProximityPrompt.Triggered:fire(LP) anda(0.4) return end end error("sem "..n) end
