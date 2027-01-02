-- Turno da Meia-Noite: regras da noite, bebê, criaturas e tarefas. Tudo que vale ponto é decidido aqui.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Caminhos = game:GetService("PathfindingService")
local Fisica = game:GetService("PhysicsService")
local Run = game:GetService("RunService")
local pasta = RS:WaitForChild("Turno")
local Bonecos = require(pasta:WaitForChild("Bonecos"))
local Acao, Efeito, Estado = pasta.Acao, pasta.Efeito, pasta.Estado
local Casa = workspace:WaitForChild("Casa")
local Lugares = Casa:WaitForChild("Lugares")
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local PLANO = V3(1, 0, 1)

-- mexa aqui para deixar mais fácil ou mais difícil
local REGRAS = {
	segundosPorHora = 70, espera = 12, coracoes = 3, levantar = 3.2, protecao = 3,
	fomePorSegundo = 100 / 170, panela = 3, chegada = { Mordomo = 20, Bailarina = 125, Coelhao = 245 },
}
local TIPOS = {
	Mordomo = { ronda = 8, corre = 17, ve = 60, pancadas = 4, aviso = "O Mordomo acordou. Ele escuta tudo." },
	Bailarina = { ronda = 7, corre = 21, ve = 70, pancadas = 5, aviso = "A Bailarina saiu da caixa. Não tire os olhos dela!" },
	Coelhao = { ronda = 10, corre = 14, ve = 65, pancadas = 1, aviso = "O Coelhão chegou. Ele corre reto: saia da frente!" },
}

Fisica:RegisterCollisionGroup("Bonecos")
Fisica:CollisionGroupSetCollidable("Bonecos", "Bonecos", false)
Players.CharacterAutoLoads = false
local Criaturas = Instance.new("Folder")
Criaturas.Name = "Criaturas"
Criaturas.Parent = workspace

local rodada, fase = 0, "espera"
local raiva, tarefa, feitas = 0, nil, 0
local vivos = {} -- criaturas em jogo
local ruido = nil -- {pos, ate}
local ficha = {} -- por jogador: {livre, bateu, falou, escondido, ...}
local daRodada = {} -- o que apagar quando a noite acaba
local bebe, dono, inicioNoite = nil, nil, 0
local fimDaNoite

local function agora()
	return os.clock()
end
local function raizDe(pl)
	local c = pl.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c
end
local function avisa(t, tipo)
	Efeito:FireAllClients("aviso", t, tipo or "normal")
end
local function som(nome, pos)
	Efeito:FireAllClients("som", nome, pos)
end
local function barulho(pos, forca)
	if not ruido or agora() > ruido.ate or forca >= ruido.forca then
		ruido = { pos = pos, ate = agora() + 7, forca = forca }
	end
end
local function emPe(pl)
	local r, c = raizDe(pl)
	return r and ficha[pl] and not pl:GetAttribute("Caido") and not c:GetAttribute("Mole") and c.Humanoid.Health > 0
end
local function ve(a, b)
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local fora = { Criaturas }
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(fora, pl.Character)
		end
	end
	if bebe then
		table.insert(fora, bebe)
	end
	p.FilterDescendantsInstances = fora
	local r = workspace:Raycast(a, b - a, p)
	return r == nil or r.Instance.Name == "Solto" or r.Instance.Name == "Parte"
end
-- botão "E" em cima de uma peça
local function botao(peca, objeto, acao, segura, f, fica)
	local p = Instance.new("ProximityPrompt")
	p.ObjectText = objeto
	p.ActionText = acao
	p.HoldDuration = segura
	p.MaxActivationDistance = 8
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	p.Parent = peca
	p.Triggered:Connect(function(pl)
		if fase == "noite" and emPe(pl) then
			f(pl, p)
		end
	end)
	if not fica then
		table.insert(daRodada, p)
	end
	return p
end
local function apaga(p)
	local i = table.find(daRodada, p)
	if i then
		table.remove(daRodada, i)
	end
	p:Destroy()
end

-- ---------- tarefas ----------
local function poeTarefa(id, texto)
	tarefa = id
	Estado:SetAttribute("Tarefa", texto)
end
local function fez(id)
	if tarefa ~= id then
		return
	end
	feitas += 1
	Estado:SetAttribute("Feitas", feitas)
	poeTarefa(nil, "Cuidem do bebê até as 6h")
	avisa("Tarefa feita!", "bom")
	som("tarefa")
end

-- ---------- bebê ----------
local solda
local function largaSolda()
	if solda then
		solda:Destroy()
		solda = nil
	end
	if dono and dono:IsA("Player") then
		dono:SetAttribute("Bebe", nil)
	end
	dono = nil
	Estado:SetAttribute("Levando", nil)
end
local voo = nil -- o bebê arremessado: {quem, ini}
local function pousa()
	if voo then
		voo = nil
		Bonecos.mole(bebe, false)
		bebe:SetAttribute("Mole", nil)
		bebe.PrimaryPart.CanCollide = false
		bebe.PrimaryPart.Massless = true
	end
end
-- põe o bebê sentado no chão embaixo do ponto
local function soltaBebe(pos)
	pousa()
	largaSolda()
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Include
	p.FilterDescendantsInstances = { Casa }
	pos = V3(math.clamp(pos.X, -42.5, 42.5), pos.Y, math.clamp(pos.Z, -32.5, 32.5))
	local r = workspace:Raycast(pos + V3(0, 1, 0), V3(0, -24, 0), p)
	local y = r and r.Position.Y or (pos.Y > 14 and 15 or 0)
	bebe.PrimaryPart.Anchored = true
	bebe:PivotTo(CF(pos.X, y + 0.8, pos.Z))
	bebe:SetAttribute("Pose", "chao")
end
local function pegaBebe(quem, torso, onde)
	pousa()
	largaSolda()
	dono = quem
	local r = bebe.PrimaryPart
	r.Anchored = false
	r.CFrame = torso.CFrame * onde
	solda = Instance.new("Weld")
	solda.Part0 = torso
	solda.Part1 = r
	solda.C0 = onde
	solda.Parent = r
	bebe:SetAttribute("Pose", "colo")
	if quem:IsA("Player") then
		quem:SetAttribute("Bebe", true)
		fez("pegar")
	else
		Estado:SetAttribute("Levando", quem.Name)
	end
end

-- ---------- jogadores ----------
local function acordados()
	local n = 0
	for pl in ficha do
		if pl.Character and not pl:GetAttribute("Caido") then
			n += 1
		end
	end
	return n
end
local function molenga(c, liga)
	if c:GetAttribute("Mole") == (liga or nil) then
		return
	end
	Bonecos.mole(c, liga)
	c:SetAttribute("Mole", liga or nil)
end
local function sai(pl)
	local f = ficha[pl]
	if not f or not f.escondido then
		return
	end
	local a = f.escondido
	f.escondido = nil
	a:SetAttribute("Cheio", nil)
	pl:SetAttribute("Escondido", nil)
	local r = raizDe(pl)
	if r then
		r.Anchored = false
		local q = a.PrimaryPart.CFrame * V3(0, 0, -3)
		r.CFrame = CF(q.X, r.Position.Y + 0.1, q.Z)
	end
end
-- derruba mole e arremessa. dano=true tira um coração
local function derruba(pl, vel, dano, tempo, sobe)
	local r, c = raizDe(pl)
	local f = ficha[pl]
	if not r or c:GetAttribute("Mole") then
		return
	end
	sai(pl)
	if dono == pl then
		soltaBebe(r.Position)
	end
	molenga(c, true)
	c:SetAttribute("Pose", nil)
	Efeito:FireClient(pl, "voa", vel, sobe)
	som("tombo", r.Position)
	if dano then
		local k = math.max(0, (pl:GetAttribute("Coracoes") or 1) - 1)
		pl:SetAttribute("Coracoes", k)
		if k == 0 then
			pl:SetAttribute("Caido", true)
			avisa(pl.DisplayName .. " desmaiou! Segurem E perto para acordar.", "ruim")
			local p
			p = botao(c.Torso, pl.DisplayName, "Acordar", 3, function(quem)
				if quem == pl then
					return
				end
				apaga(p)
				pl:SetAttribute("Coracoes", 1)
				pl:SetAttribute("Caido", nil)
				f.livre = agora() + REGRAS.protecao
				molenga(c, false)
				Efeito:FireClient(pl, "levanta")
			end)
			if acordados() == 0 then
				task.delay(2.5, function()
					if fase == "noite" and acordados() == 0 then
						fimDaNoite(false, "Todos os babás desmaiaram")
					end
				end)
			end
			return
		end
	end
	task.delay(tempo or REGRAS.levantar, function()
		if c.Parent and not pl:GetAttribute("Caido") and pl.Character == c then
			f.livre = agora() + REGRAS.protecao
			molenga(c, false)
			Efeito:FireClient(pl, "levanta")
		end
	end)
end

local CAMISAS = { 0x4fb4e0, 0x3aa84a, 0xd03a3a, 0xe8a82a, 0x8a4fc0, 0xe86aa0, 0x2f5ec0, 0xf0f0f0 }
local function veste(pl, c)
	local i = (pl.UserId % #CAMISAS) + 1
	local cor = Color3.fromRGB(math.floor(CAMISAS[i] / 65536), math.floor(CAMISAS[i] / 256) % 256, CAMISAS[i] % 256)
	for _, n in { "Torso", "BracoD", "BracoE" } do
		c[n].Color = cor
	end
end
local function nasce(pl, n)
	ficha[pl] = ficha[pl] or { livre = 0, bateu = 0, falou = 0 }
	local f = ficha[pl]
	f.escondido = nil
	for _, k in { "Caido", "Escondido", "Bebe", "Mamadeira", "Brinquedo", "Panela" } do
		pl:SetAttribute(k, nil)
	end
	pl:SetAttribute("Coracoes", REGRAS.coracoes)
	pl:LoadCharacter()
	local c = pl.Character or pl.CharacterAdded:Wait()
	local r = c:WaitForChild("HumanoidRootPart")
	veste(pl, c)
	for _, p in c:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Bonecos"
		end
	end
	local L = {}
	for _, p in Lugares:GetChildren() do
		if p.Name == "Nasce" then
			table.insert(L, p)
		end
	end
	local lugar = CF(L[(n - 1) % #L + 1].Position + V3(0, 2.6, 0))
	c:PivotTo(lugar)
	-- o Roblox às vezes move o boneco logo depois de criar: confere e põe de volta
	task.delay(0.4, function()
		if c.Parent and pl.Character == c and (r.Position - lugar.Position).Magnitude > 40 then
			c:PivotTo(lugar)
		end
	end)
	c:SetAttribute("Lanterna", true)
	c:SetAttribute("Olhar", V3(0, 0, -1))
	c.Humanoid.Died:Connect(function()
		if pl.Character ~= c then
			return
		end
		if dono == pl then
			soltaBebe(r.Position)
		end
		if fase == "noite" then
			pl:SetAttribute("Coracoes", 0)
			pl:SetAttribute("Caido", true)
			if acordados() == 0 then
				fimDaNoite(false, "Todos os babás desmaiaram")
			end
		else
			task.wait(2)
			if pl.Parent and pl.Character == c then
				nasce(pl, n)
			end
		end
	end)
	return r
end

-- ---------- portas ----------
local portas = {}
local function giraPorta(d, abre)
	d.aberta = abre
	d.f.CanCollide = not abre
	d.f.CanQuery = not abre
	Tween:Create(d.f, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { CFrame = abre and d.ab or d.fe }):Play()
	if d.p then
		d.p.ActionText = abre and "Fechar" or "Abrir"
	end
	som("porta", d.fe.Position)
end
local function porta(m, mao)
	local f = m.Folha
	local w = f.Size.X / 2 * mao
	local d = { m = m, f = f, fe = f.CFrame, ab = f.CFrame * CF(-w, 0, 0) * CFrame.Angles(0, rad(-95 * mao), 0) * CF(w, 0, 0), aberta = false, vida = 4 }
	return d
end
local function visivel(d, sim)
	for _, p in d.m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Transparency = sim and 0 or 1
		end
	end
end
local function lascas(pos, dir, n)
	for i = 1, n do
		local p = Instance.new("Part")
		p.Name = "Solto"
		p.Size = V3(0.6 + math.random() * 1.3, 0.4 + math.random() * 1.2, 0.35)
		p.Color = Color3.fromRGB(228, 226, 220)
		p.Material = Enum.Material.SmoothPlastic
		p.CFrame = CF(pos + V3(math.random() * 3 - 1.5, math.random() * 5 - 2, math.random() * 3 - 1.5)) * CFrame.Angles(math.random() * 6, math.random() * 6, 0)
		p.Parent = workspace
		p.AssemblyLinearVelocity = dir * (18 + math.random() * 22) + V3(0, 10 + math.random() * 12, 0)
		p.AssemblyAngularVelocity = V3(math.random() * 20 - 10, math.random() * 20 - 10, 0)
		Debris:AddItem(p, 14)
	end
end
local function batePorta(d, dir, forca)
	d.vida -= forca
	som("pancada", d.fe.Position)
	Efeito:FireAllClients("treme", d.fe.Position)
	lascas(d.fe.Position, dir, d.vida <= 0 and 9 or 2)
	if d.vida <= 0 then
		d.quebrada = true
		d.f.CanCollide = false
		d.f.CanQuery = false
		visivel(d, false)
		d.p.Enabled = false
		for pl in ficha do
			local r = raizDe(pl)
			if r and (r.Position - d.fe.Position).Magnitude < 6.5 and emPe(pl) then
				derruba(pl, dir * 45 + V3(0, 28, 0), false, 2)
			end
		end
	end
end
for _, m in Casa.Portas:GetChildren() do
	local d = porta(m, 1)
	table.insert(portas, d)
	d.p = botao(d.f, m.Name, "Fechar", 0, function()
		if not d.quebrada then
			giraPorta(d, not d.aberta)
		end
	end, true)
	giraPorta(d, true)
end
local frente = { porta(Casa.PortaDaFrente.Esquerda, 1), porta(Casa.PortaDaFrente.Direita, -1) }

-- ---------- luz ----------
local function energia(liga)
	Estado:SetAttribute("Energia", liga)
	for _, l in Casa:GetDescendants() do
		if l.Name == "Lampada" or l.Name == "TelaTV" then
			l.Material = liga and Enum.Material.Neon or Enum.Material.SmoothPlastic
			l:FindFirstChildOfClass("PointLight").Enabled = liga
		end
	end
	som(liga and "liga" or "apagao")
end

-- ---------- criaturas ----------
local function parado(mon, t, pose)
	mon.ate = math.max(mon.ate, agora() + t)
	mon.m:SetAttribute("Pose", pose)
	mon.h:MoveTo(mon.r.Position)
	task.delay(t, function()
		if mon.m.Parent and agora() >= mon.ate - 0.05 then
			mon.m:SetAttribute("Pose", mon.leva and "leva" or nil)
		end
	end)
end
local function anda(mon, destino, vel)
	mon.h.WalkSpeed = vel + raiva
	local pos = mon.r.Position
	local d = (destino - pos) * PLANO
	if d.Magnitude < 9 and math.abs(destino.Y - (pos.Y - mon.alt + 3)) < 4 and ve(pos, destino) then
		mon.h:MoveTo(V3(destino.X, pos.Y, destino.Z))
		mon.cam = nil
		return
	end
	if not mon.cam or agora() > mon.refaz or (destino - mon.fimCam).Magnitude > 7 then
		mon.refaz = agora() + 1.2
		mon.fimCam = destino
		local c = Caminhos:CreatePath({ AgentRadius = 2, AgentHeight = 6, AgentCanJump = false, WaypointSpacing = 5 })
		local ok = pcall(function()
			c:ComputeAsync(pos - V3(0, mon.alt - 1, 0), destino)
		end)
		if ok and c.Status == Enum.PathStatus.Success then
			mon.cam, mon.i = c:GetWaypoints(), 2
		elseif not mon.cam then
			mon.h:MoveTo(V3(destino.X, pos.Y, destino.Z))
			return
		end
		pos = mon.r.Position
	end
	local w = mon.cam[mon.i]
	while w and ((w.Position - pos) * PLANO).Magnitude < 2.2 and mon.i < #mon.cam do
		mon.i += 1
		w = mon.cam[mon.i]
	end
	if w then
		mon.h:MoveTo(V3(w.Position.X, pos.Y, w.Position.Z))
	end
	-- travou em algum móvel: pula para o próximo ponto do caminho
	if (pos - mon.ultima).Magnitude > 1.2 then
		mon.ultima, mon.desde = pos, agora()
	elseif agora() - mon.desde > 4 and w then
		mon.m:PivotTo(CF(w.Position + V3(0, mon.alt, 0)))
		mon.desde = agora()
	end
end
local function portaNaFrente(mon, destino)
	local pos = mon.r.Position
	local w = mon.cam and mon.cam[mon.i]
	local dir = ((w and w.Position or destino) - pos) * PLANO
	for _, d in portas do
		if not d.aberta and not d.quebrada then
			local q = d.fe.Position - pos
			if math.abs(q.Y) < 5 and (q * PLANO).Magnitude < 5.5 and dir.Magnitude > 0.1 and dir.Unit:Dot((q * PLANO).Unit) > 0.35 then
				return d, (q * PLANO).Unit
			end
		end
	end
	return nil
end
local function largaDaCriatura(mon)
	if mon.leva then
		mon.leva = false
		soltaBebe(mon.r.Position + mon.r.CFrame.LookVector * 2)
		avisa("O bebê se soltou! Peguem ele!", "bom")
	end
end
-- derruba a criatura mole, voando. ela levanta sozinha depois de t segundos
local function nocauteia(mon, vel, t, barulhoDe)
	largaDaCriatura(mon)
	mon.empurroes = 0
	parado(mon, t, "tonto")
	som(barulhoDe or "panela", mon.r.Position)
	Efeito:FireAllClients("treme", mon.r.Position)
	mon.caiu = (mon.caiu or 0) + 1
	local vez = mon.caiu
	if not mon.m:GetAttribute("Mole") then
		mon.m:SetAttribute("Mole", true)
		mon.h.PlatformStand = true
		Bonecos.mole(mon.m, true)
	end
	mon.r.AssemblyLinearVelocity = vel
	mon.r.AssemblyAngularVelocity = V3(math.random() * 14 - 7, math.random() * 10 - 5, math.random() * 14 - 7)
	task.delay(t - 0.3, function()
		if not mon.m.Parent or mon.caiu ~= vez then
			return
		end
		local q = mon.r.Position
		local p = RaycastParams.new()
		p.FilterType = Enum.RaycastFilterType.Include
		p.FilterDescendantsInstances = { Casa }
		local x, z = math.clamp(q.X, -42, 42), math.clamp(q.Z, -32, 32)
		local chao = workspace:Raycast(V3(x, q.Y + 1, z), V3(0, -24, 0), p)
		local y = chao and chao.Position.Y or (q.Y > 13 and 15 or 0)
		Bonecos.mole(mon.m, false)
		local olha = mon.r.CFrame.LookVector * PLANO
		local pe = V3(x, y + mon.alt + 0.1, z)
		mon.m:PivotTo(CFrame.lookAt(pe, pe + (olha.Magnitude > 0.1 and olha.Unit or V3(0, 0, -1))))
		mon.r.AssemblyLinearVelocity = V3(0, 0, 0)
		mon.r.AssemblyAngularVelocity = V3(0, 0, 0)
		mon.h.PlatformStand = false
		mon.m:SetAttribute("Mole", nil)
		mon.cam = nil
	end)
end
local function roubaBebe(mon)
	pegaBebe(mon.m, mon.m.Torso, CF(0.2, 0.2, -1.1))
	mon.leva = true
	mon.empurroes = 0
	mon.m:SetAttribute("Pose", "leva")
	local pior, md = nil, -1
	for _, p in Lugares:GetChildren() do
		if p.Name == "Toca" then
			local d = (p.Position - mon.r.Position).Magnitude
			if d > md then
				pior, md = p.Position, d
			end
		end
	end
	mon.toca, mon.naToca = pior, nil
	avisa("PEGARAM O BEBÊ! Batam na criatura para soltar!", "ruim")
	som("grito", mon.r.Position)
end
-- segura a vítima no ar e joga longe
local function agarra(mon, pl)
	local r, c = raizDe(pl)
	local tinha = dono == pl
	sai(pl)
	parado(mon, 1.5, "pega")
	Efeito:FireAllClients("pego", pl, r.Position)
	som("grito", r.Position)
	r.Anchored = true
	local frenteM = CFrame.lookAt(mon.r.Position, V3(r.Position.X, mon.r.Position.Y, r.Position.Z))
	mon.m:PivotTo(frenteM)
	r.CFrame = frenteM * CF(0, 1, -2.8) * CFrame.Angles(0, math.pi, 0)
	c:SetAttribute("Preso", true)
	task.wait(0.75)
	if not c.Parent then
		return
	end
	c:SetAttribute("Preso", nil)
	r.Anchored = false
	r:SetNetworkOwner(pl)
	-- um amigo derrubou a criatura na hora: salvo, só cai
	if not mon.m.Parent or mon.m:GetAttribute("Mole") then
		derruba(pl, V3(0, 8, 0), false, 1.2)
		return
	end
	local lado = (math.random() - 0.5) * 50
	derruba(pl, frenteM.LookVector * 62 + frenteM.RightVector * lado + V3(0, 32, 0), true)
	if tinha and fase == "noite" and mon.m.Parent and agora() < mon.ate + 1 then
		roubaBebe(mon)
	end
end
local function escolhe(mon)
	local melhor, nota = nil, 1e9
	local pos = mon.r.Position
	for pl, f in ficha do
		local r, c = raizDe(pl)
		if r and emPe(pl) and agora() > f.livre then
			local d = (r.Position - pos).Magnitude
			local visto = false
			if f.escondido then
				visto = mon.alvo == pl and f.viram
			elseif d < mon.t.ve then
				local u = (r.Position - pos).Unit
				local perto = c:GetAttribute("Agachado") and 7 or 16
				visto = (d < perto or mon.r.CFrame.LookVector:Dot(u) > 0.15) and ve(pos, r.Position)
			end
			local n = d - (dono == pl and 20 or 0)
			if visto and n < nota then
				melhor, nota = pl, n
			end
		end
	end
	return melhor
end
local function observada(mon)
	for pl in ficha do
		local r, c = raizDe(pl)
		if r and emPe(pl) and not pl:GetAttribute("Escondido") then
			local d = mon.r.Position - r.Position
			local o = c:GetAttribute("Olhar")
			if o and d.Magnitude < 65 and d.Unit:Dot(o) > 0.72 and ve(r.Position + V3(0, 1.5, 0), mon.r.Position) then
				return true
			end
		end
	end
	return false
end
local function investida(mon, r)
	local dir = ((r.Position - mon.r.Position) * PLANO).Unit
	parado(mon, 0.9, "carga")
	som("carga", mon.r.Position)
	mon.m:PivotTo(CFrame.lookAt(mon.r.Position, mon.r.Position + dir))
	task.wait(0.9)
	if not mon.m.Parent or mon.m:GetAttribute("Pose") == "tonto" then
		return
	end
	mon.m:SetAttribute("Pose", "correndo")
	mon.h.WalkSpeed = 40
	local ini, antes, feridos = agora(), mon.r.Position, {}
	while agora() - ini < 1.5 and mon.m.Parent and mon.m:GetAttribute("Pose") == "correndo" do
		mon.h:MoveTo(mon.r.Position + dir * 20)
		task.wait(0.05)
		for pl, f in ficha do
			local q = raizDe(pl)
			if q and not feridos[pl] and emPe(pl) and agora() > f.livre and not f.escondido and (q.Position - mon.r.Position).Magnitude < 5 then
				feridos[pl] = true
				local tinha = dono == pl
				Efeito:FireAllClients("pego", pl, q.Position)
				derruba(pl, dir * 75 + V3(0, 38, 0), true)
				if tinha then
					roubaBebe(mon)
					return
				end
			end
		end
		for _, d in portas do
			if not d.aberta and not d.quebrada and (d.fe.Position - mon.r.Position).Magnitude < 6 then
				batePorta(d, dir, 4)
			end
		end
		local pos = mon.r.Position
		if agora() - ini > 0.3 and (pos - antes).Magnitude < 0.5 then
			Efeito:FireAllClients("treme", pos)
			som("pancada", pos)
			break
		end
		antes = pos
	end
	parado(mon, 2.4, "tonto")
	mon.proxCarga = agora() + 6
end

local function pensa(mon)
	local pos = mon.r.Position
	if agora() < mon.ate then
		return
	end
	-- a Bailarina congela quando alguém olha
	if mon.nome == "Bailarina" then
		local o = observada(mon)
		mon.m:SetAttribute("Congelada", o or nil)
		if o then
			mon.h.WalkSpeed = 0
			mon.h:MoveTo(pos)
			mon.r.AssemblyLinearVelocity = V3(0, math.min(0, mon.r.AssemblyLinearVelocity.Y), 0)
			return
		end
	end
	local destino, vel
	if mon.leva then
		destino, vel = mon.toca, mon.t.corre * 0.62
		if (pos - mon.toca).Magnitude < 6 then
			mon.naToca = mon.naToca or agora()
			mon.h:MoveTo(pos)
			if agora() - mon.naToca > 4 then
				fimDaNoite(false, "Levaram o bebê")
			end
			return
		end
	else
		local alvo = escolhe(mon)
		mon.alvo = alvo or mon.alvo
		if alvo then
			local r = raizDe(alvo)
			if not mon.cacando or agora() > mon.cacando then
				som("viu", pos)
			end
			mon.visto, mon.cacando = r.Position, agora() + 5
			ficha[alvo].viram = true
			local d = r.Position - pos
			if (d * PLANO).Magnitude < 5 and math.abs(d.Y) < 5 then
				agarra(mon, alvo)
				return
			end
			if mon.nome == "Coelhao" and agora() > mon.proxCarga and d.Magnitude > 9 and d.Magnitude < 48 and math.abs(d.Y) < 4 and not ficha[alvo].escondido then
				investida(mon, r)
				return
			end
			destino, vel = r.Position, mon.t.corre
		elseif bebe and not dono and not voo and ((bebe.PrimaryPart.Position - pos).Magnitude < 32 and ve(pos, bebe.PrimaryPart.Position)) then
			destino, vel = bebe.PrimaryPart.Position, mon.t.corre * 0.8
			if (destino - pos).Magnitude < 7 then
				parado(mon, 1.6, "pega")
				task.wait(1.6)
				if not dono and not voo and mon.m.Parent and mon.m:GetAttribute("Pose") ~= "tonto" and fase == "noite" and (bebe.PrimaryPart.Position - mon.r.Position).Magnitude < 8 then
					roubaBebe(mon)
				end
				return
			end
		elseif mon.cacando and agora() < mon.cacando then
			destino, vel = mon.visto, mon.t.corre
			if ((destino - pos) * PLANO).Magnitude < 3 then
				mon.cacando = nil
			end
		elseif ruido and agora() < ruido.ate then
			destino, vel = ruido.pos, mon.t.corre * 0.75
			if ((destino - pos) * PLANO).Magnitude < 4 then
				ruido = nil
			end
		else
			mon.alvo = nil
			if not mon.ronda or ((mon.ronda - pos) * PLANO).Magnitude < 4 or agora() > mon.trocaRonda then
				local L = {}
				for _, p in Lugares:GetChildren() do
					if p.Name == "Ronda" then
						table.insert(L, p.Position)
					end
				end
				mon.ronda, mon.trocaRonda = L[math.random(#L)], agora() + 25
			end
			destino, vel = mon.ronda, mon.t.ronda
		end
	end
	anda(mon, destino, vel)
	local d, dir = portaNaFrente(mon, destino)
	if d then
		parado(mon, 0.85, "bate")
		batePorta(d, dir, 4 / mon.t.pancadas)
	end
end
local function chega(nome, onde)
	if vivos[nome] then
		return
	end
	local m = Bonecos[string.lower(nome)]()
	local h, r = m:FindFirstChildOfClass("Humanoid"), m.PrimaryPart
	h:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	h:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	local mon = { nome = nome, t = TIPOS[nome], m = m, h = h, r = r, alt = h.HipHeight + 1, ate = agora() + 1.5, refaz = 0, fimCam = V3(0, 0, 0), ultima = V3(0, 0, 0), desde = agora(), proxCarga = 0, empurroes = 0, trocaRonda = 0 }
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Bonecos"
		end
	end
	local p = onde or Lugares[nome .. "Nasce"].Position
	m:PivotTo(CF(p + V3(0, mon.alt - 0.4, 0)))
	m.Parent = Criaturas
	r:SetNetworkOwner(nil)
	vivos[nome] = mon
	avisa(TIPOS[nome].aviso, "ruim")
	local minha = rodada
	task.spawn(function()
		while m.Parent and rodada == minha and fase == "noite" do
			pensa(mon)
			task.wait(0.12)
		end
	end)
	return mon
end

-- ---------- visitas na porta da frente ----------
local function visita()
	local pr
	som("toc", frente[1].fe.Position)
	avisa("Toc, toc, toc... tem alguém na porta da frente.", "normal")
	local minha = rodada
	pr = botao(frente[1].f, "Porta da frente", "Abrir", 0, function(pl)
		apaga(pr)
		for _, d in frente do
			giraPorta(d, true)
		end
		local quem
		if math.random() < 0.5 then
			for _, n in { "Coelhao", "Bailarina" } do
				if not vivos[n] then
					quem = n
					break
				end
			end
		end
		if quem then
			local mon = chega(quem, Lugares.VisitaNasce.Position)
			mon.ate = agora() + 1
			task.delay(0.35, function()
				if emPe(pl) then
					Efeito:FireAllClients("pego", pl, raizDe(pl).Position)
					derruba(pl, V3(0, 30, -60), false)
				end
			end)
		else
			for p in ficha do
				if not p:GetAttribute("Caido") then
					p:SetAttribute("Coracoes", REGRAS.coracoes)
				end
			end
			avisa("Era só o entregador de pizza! Corações cheios para todo mundo.", "bom")
			som("tarefa")
		end
		task.delay(5, function()
			if rodada == minha then
				for _, d in frente do
					giraPorta(d, false)
				end
			end
		end)
	end)
	task.delay(25, function()
		if pr.Parent then
			apaga(pr)
		end
	end)
end

-- ---------- uma tarefa por hora ----------
local HORAS = {
	[0] = function()
		poeTarefa("pegar", "Peguem o bebê no berço (andar de cima)")
	end,
	function()
		Estado:SetAttribute("Fome", math.max(Estado:GetAttribute("Fome"), 55))
		poeTarefa("comer", "O bebê está com fome: mamadeira na cozinha")
	end,
	function()
		local L = {}
		for _, j in Casa:GetDescendants() do
			if j.Name == "Janela" then
				table.insert(L, j)
			end
		end
		local faltam = 3
		poeTarefa("janelas", "Fechem as 3 janelas que abriram sozinhas")
		for _ = 1, 3 do
			local j = table.remove(L, math.random(#L))
			local v = j.Vidro
			local certo = v.CFrame
			v.CFrame = certo + V3(0, 2.6, 0)
			local luz = Instance.new("PointLight")
			luz.Color, luz.Range, luz.Brightness = Color3.fromRGB(120, 160, 255), 14, 1.6
			luz.Parent = v
			table.insert(daRodada, luz)
			local p
			p = botao(j.Barra, "Janela", "Fechar", 1, function()
				apaga(p)
				apaga(luz)
				v.CFrame = certo
				som("porta", certo.Position)
				faltam -= 1
				if faltam == 0 then
					fez("janelas")
				elseif tarefa == "janelas" then
					Estado:SetAttribute("Tarefa", "Fechem as janelas: faltam " .. faltam)
				end
			end)
			p.Destroying:Connect(function()
				v.CFrame = certo
			end)
		end
	end,
	function()
		energia(false)
		avisa("A luz caiu!", "ruim")
		poeTarefa("luz", "Religuem o disjuntor na cozinha")
		local p
		p = botao(Casa.Disjuntor, "Disjuntor", "Religar", 3, function()
			apaga(p)
			energia(true)
			fez("luz")
		end)
	end,
	function()
		poeTarefa("banho", "Deem banho no bebê (banheira no andar de cima)")
		local p
		p = botao(Casa.Banheira, "Banheira", "Dar banho", 3, function(pl)
			if dono ~= pl then
				Efeito:FireClient(pl, "aviso", "Você precisa estar com o bebê no colo.", "normal")
				return
			end
			apaga(p)
			Estado:SetAttribute("Choro", 0)
			som("agua", p.Parent and p.Parent.Position or raizDe(pl).Position)
			fez("banho")
		end)
		p.MaxActivationDistance = 10
	end,
	function()
		poeTarefa("brinquedo", "Achem o ursinho perdido e levem para o bebê")
		local L = {}
		for _, q in Lugares:GetChildren() do
			if q.Name == "Bolinha" then
				table.insert(L, q)
			end
		end
		local lugar = L[math.random(#L)]
		local u = Instance.new("Part")
		u.Name = "Ursinho"
		u.Size = V3(0.9, 1, 0.7)
		u.Color = Color3.fromRGB(176, 112, 58)
		u.Material = Enum.Material.Fabric
		u.Anchored, u.CanCollide = true, false
		u.CFrame = lugar.CFrame
		for _, e in { { V3(0.9, 0.8, 0.8), CF(0, 0.85, 0) }, { V3(0.3, 0.3, 0.2), CF(0.35, 1.3, 0) }, { V3(0.3, 0.3, 0.2), CF(-0.35, 1.3, 0) }, { V3(0.4, 0.3, 0.1), CF(0, 0.75, -0.43), 0xecd6b0 } } do
			Bonecos.enfeite(u, e[1], e[2], e[3] or 0xb0703a, "Fabric")
		end
		local luz = Instance.new("PointLight")
		luz.Range, luz.Brightness, luz.Color = 8, 0.8, Color3.fromRGB(255, 210, 140)
		luz.Parent = u
		u.Parent = workspace
		table.insert(daRodada, u)
		botao(u, "Ursinho", "Pegar", 0, function(pl)
			pl:SetAttribute("Brinquedo", true)
			apaga(u)
			Estado:SetAttribute("Tarefa", "Levem o ursinho para o bebê")
		end)
	end,
}

-- ---------- começo e fim da noite ----------
local function limpa()
	for _, p in daRodada do
		if p.Parent then
			p:Destroy()
		end
	end
	daRodada = {}
	largaSolda()
	voo = nil
	if bebe then
		bebe:Destroy()
		bebe = nil
	end
	for _, mon in vivos do
		mon.m:Destroy()
	end
	vivos = {}
	ruido = nil
	for _, d in portas do
		d.vida, d.quebrada, d.p.Enabled = 4, nil, true
		visivel(d, true)
		giraPorta(d, true)
	end
	for _, d in frente do
		giraPorta(d, false)
	end
	for _, a in Casa:GetChildren() do
		if a.Name == "Armario" then
			a:SetAttribute("Cheio", nil)
		end
	end
end
-- guarda onde cada objeto solto começa, para arrumar a casa entre as noites
local soltos = {}
for _, p in Casa:GetDescendants() do
	if p.Name == "Solto" then
		p.CollisionGroup = "Default"
		table.insert(soltos, { p, p.CFrame })
	end
end
local function mudaFase(f, texto)
	fase = f
	Estado:SetAttribute("Fase", f)
	Estado:SetAttribute("Texto", texto or "")
end
fimDaNoite = function(venceu, texto)
	if fase ~= "noite" then
		return
	end
	mudaFase(venceu and "vitoria" or "derrota", texto)
	for _, mon in vivos do
		mon.h:MoveTo(mon.r.Position)
	end
end
local function comeca()
	rodada += 1
	limpa()
	raiva, feitas = 0, 0
	for _, s in soltos do
		s[1].CFrame = s[2]
		s[1].AssemblyLinearVelocity = V3(0, 0, 0)
	end
	for k, v in { Hora = 0, Fome = 20, Choro = 0, Feitas = 0 } do
		Estado:SetAttribute(k, v)
	end
	energia(true)
	bebe = Bonecos.bebe()
	for _, p in bebe:GetDescendants() do
		if p:IsA("BasePart") then
			p.CollisionGroup = "Bonecos"
		end
	end
	bebe.PrimaryPart.Anchored = true
	bebe:PivotTo(Casa.Berco.CFrame * CF(0, 1.1, 0) * CFrame.Angles(0, rad(-90), 0))
	bebe:SetAttribute("Pose", "chao")
	bebe.Parent = workspace
	local pb = botao(bebe.PrimaryPart, "Bebê", "Pegar no colo", 0, function(pl)
		if dono == pl then
			return
		end
		if dono and not dono:IsA("Player") then
			return
		end
		pegaBebe(pl, pl.Character.Torso, CF(-0.5, 0.35, -0.85) * CFrame.Angles(0, rad(200), 0))
	end)
	pb.MaxActivationDistance = 9
	local i = 0
	for _, pl in Players:GetPlayers() do
		i += 1
		task.spawn(nasce, pl, i)
	end
	-- fogão da mamadeira e frigideira
	botao(Casa.Mamadeira, "Mamadeira", "Preparar", 2, function(pl)
		pl:SetAttribute("Mamadeira", true)
		Efeito:FireClient(pl, "aviso", "Mamadeira pronta! Fique com o bebê no colo que ele mama.", "bom")
	end)
	local function frigideira()
		local p = Instance.new("Part")
		p.Name = "Frigideira"
		p.Shape = Enum.PartType.Cylinder
		p.Size = V3(0.3, 1.7, 1.7)
		p.Color = Color3.fromRGB(32, 32, 38)
		p.Material = Enum.Material.Metal
		p.Anchored, p.CanCollide = true, false
		p.CFrame = Lugares.Frigideira.CFrame * CFrame.Angles(0, 0, rad(90))
		Bonecos.enfeite(p, V3(0.2, 0.25, 1.4), CF(0, 0, 1.4), 0x3d2218, "Wood")
		p.Parent = workspace
		table.insert(daRodada, p)
		botao(p, "Frigideira", "Pegar", 0, function(pl)
			pl:SetAttribute("Panela", REGRAS.panela)
			apaga(p)
			local minha = rodada
			task.delay(40, function()
				if rodada == minha and fase == "noite" then
					frigideira()
				end
			end)
		end)
	end
	frigideira()
	inicioNoite = agora()
	mudaFase("noite")
	HORAS[0]()
end

-- esconderijos
for _, a in Casa:GetChildren() do
	if a.Name == "Armario" then
		botao(a.PrimaryPart, "Armário", "Entrar / sair", 0, function(pl)
			local f = ficha[pl]
			if f.escondido == a then
				sai(pl)
			elseif not a:GetAttribute("Cheio") and not f.escondido then
				local r = raizDe(pl)
				-- se alguma criatura está vendo, ela sabe onde você entrou
				f.viram = false
				for _, mon in vivos do
					if mon.alvo == pl and (mon.r.Position - r.Position).Magnitude < 30 and ve(mon.r.Position, r.Position) then
						f.viram = true
					end
				end
				f.escondido = a
				a:SetAttribute("Cheio", true)
				pl:SetAttribute("Escondido", true)
				local q = a.PrimaryPart.CFrame * CF(0, 0, 1.7)
				r.Anchored = true
				r.CFrame = q + V3(0, (a.PrimaryPart.Position.Y > 15 and 18 or 3) - q.Y, 0)
			end
		end, true)
	end
end

-- ---------- pedidos dos jogadores ----------
-- esbarrou numa porta: a voadora abre ou arromba
local function chutaPorta(pos, dir)
	for _, d in portas do
		if not d.aberta and not d.quebrada and (d.fe.Position - pos).Magnitude < 6.5 then
			batePorta(d, dir, 2)
			return true
		end
	end
	return false
end
local function empurraSoltos(pos, raio, vel)
	for _, p in workspace:GetPartBoundsInRadius(pos, raio) do
		if p.Name == "Solto" and not p.Anchored then
			p.AssemblyLinearVelocity = vel
			p.AssemblyAngularVelocity = V3(math.random() * 16 - 8, math.random() * 16 - 8, math.random() * 16 - 8)
		end
	end
end
local FAZ = {
	-- pulo com os dois pés: nocauteia criatura, derruba amigo, arromba porta. e você cai junto
	voadora = function(pl, r, c)
		local f = ficha[pl]
		if fase ~= "noite" or not emPe(pl) or f.escondido or c:GetAttribute("Preso") or agora() < (f.voadora or 0) then
			return
		end
		if dono == pl then
			Efeito:FireClient(pl, "aviso", "Com o bebê no colo não dá! Taque ele primeiro.", "normal")
			return
		end
		f.voadora = agora() + 2.4
		local dir = ((c:GetAttribute("Olhar") or r.CFrame.LookVector) * PLANO)
		dir = dir.Magnitude > 0.1 and dir.Unit or r.CFrame.LookVector
		c:SetAttribute("Pose", "voadora")
		Efeito:FireClient(pl, "voadora", dir)
		som("voadora", r.Position)
		task.spawn(function()
			local ini, acertou = agora(), false
			while agora() - ini < 0.75 and c.Parent and not acertou and emPe(pl) do
				task.wait(0.04)
				if fase ~= "noite" then
					break
				end
				local pos = r.Position + dir * 1.5
				for _, mon in vivos do
					local d = mon.r.Position - pos
					if (d * PLANO).Magnitude < 5 and math.abs(d.Y) < 6.5 and not mon.m:GetAttribute("Mole") then
						nocauteia(mon, dir * 62 + V3(0, 30, 0), 4, "chute")
						avisa("VOADORA de " .. pl.DisplayName .. "!", "bom")
						acertou = true
						break
					end
				end
				for outro in ficha do
					local q = raizDe(outro)
					if not acertou and outro ~= pl and q and emPe(outro) and (q.Position - pos).Magnitude < 4 then
						derruba(outro, dir * 44 + V3(0, 24, 0), false, 1.6)
						som("chute", q.Position)
						acertou = true
					end
				end
				empurraSoltos(pos, 4, dir * 46 + V3(0, 20, 0))
				if not acertou and chutaPorta(pos, dir) then
					acertou = true
				end
			end
			c:SetAttribute("Pose", nil)
			if emPe(pl) then
				derruba(pl, acertou and dir * -12 + V3(0, 16, 0) or nil, false, 1.3)
			end
		end)
	end,
	-- taca o bebê: nocauteia criatura, amigo perto agarra no ar, e ele quica sem se machucar
	tacar = function(pl, r, c)
		if dono ~= pl or fase ~= "noite" or not emPe(pl) or ficha[pl].escondido then
			return
		end
		local olha = c:GetAttribute("Olhar") or r.CFrame.LookVector
		c:SetAttribute("Golpe", (c:GetAttribute("Golpe") or 0) + 1)
		largaSolda()
		local b = bebe.PrimaryPart
		local esse = { quem = pl, ini = agora() }
		voo = esse
		local meu = bebe
		b.Anchored = false
		b.Massless = false
		b.CanCollide = true
		-- sai da frente do peito, mas nunca do outro lado de uma parede
		local saida = r.Position + V3(0, 1, 0)
		if ve(saida, saida + olha * 2.5) then
			saida = saida + olha * 1.6
		end
		bebe:PivotTo(CFrame.lookAt(saida, saida + olha))
		bebe:SetAttribute("Pose", "colo")
		bebe:SetAttribute("Mole", true)
		Bonecos.mole(bebe, true)
		b:SetNetworkOwner(nil)
		b.AssemblyLinearVelocity = olha * 62 + V3(0, 16, 0)
		b.AssemblyAngularVelocity = V3(math.random() * 20 - 10, math.random() * 12 - 6, math.random() * 20 - 10)
		som("taca", saida)
		task.spawn(function()
			local lento = 0
			while voo == esse and bebe == meu do
				local dt = task.wait(0.04)
				if voo ~= esse or bebe ~= meu then
					return
				end
				local pos, v = b.Position, b.AssemblyLinearVelocity
				for _, mon in vivos do
					local d = mon.r.Position - pos
					if (d * PLANO).Magnitude < 3.6 and math.abs(d.Y) < 5.5 and not mon.m:GetAttribute("Mole") then
						local para = v * PLANO
						para = para.Magnitude > 2 and para.Unit or olha
						nocauteia(mon, para * 55 + V3(0, 28, 0), 4.5, "chute")
						b.AssemblyLinearVelocity = para * -16 + V3(0, 24, 0)
						som("risada", pos)
						avisa("NENENZADA! O bebê adorou.", "bom")
						Estado:SetAttribute("Choro", math.max(0, Estado:GetAttribute("Choro") - 15))
						break
					end
				end
				for outro in ficha do
					local q, oc = raizDe(outro)
					if outro ~= pl and q and emPe(outro) and not ficha[outro].escondido and (q.Position - pos).Magnitude < 4.5 then
						pegaBebe(outro, oc.Torso, CF(-0.5, 0.35, -0.85) * CFrame.Angles(0, rad(200), 0))
						avisa(outro.DisplayName .. " agarrou o bebê no ar!", "bom")
						return
					end
				end
				lento = v.Magnitude < 4 and lento + dt or 0
				if lento > 0.35 or agora() - esse.ini > 5 or pos.Y < -4 then
					soltaBebe(V3(pos.X, math.max(pos.Y, 0.5), pos.Z))
					barulho(pos, 2)
					return
				end
			end
		end)
	end,
	-- correu para cima do corrimão: passa por cima e despenca
	corrimao = function(pl, r, _, dir)
		local q = r.Position
		if typeof(dir) ~= "Vector3" or not (dir.Magnitude > 0.5 and dir.Magnitude < 2) or not emPe(pl) or ficha[pl].escondido then
			return
		end
		if q.Y < 16 or q.Y > 24 or q.X < 0.5 or q.X > 12.5 or q.Z < -18 or q.Z > 17 then
			return
		end
		som("despenca", q)
		Efeito:FireAllClients("aviso", pl.DisplayName .. " caiu do corrimão igual um saco de batata", "normal")
		derruba(pl, (dir * PLANO).Unit * 30 + V3(0, 20, 0), false, 3, 2.6)
	end,
	-- deu de cara na parede correndo
	parede = function(pl, r, _, dir)
		local f = ficha[pl]
		if typeof(dir) ~= "Vector3" or not (dir.Magnitude > 0.5 and dir.Magnitude < 2) or not emPe(pl) or f.escondido or agora() < (f.parede or 0) then
			return
		end
		f.parede = agora() + 3
		som("pancada", r.Position)
		barulho(r.Position, 2)
		derruba(pl, (dir * PLANO).Unit * -18 + V3(0, 14, 0), false, 1.5)
	end,
	olhar = function(pl, _, c, v, agachado)
		if typeof(v) == "Vector3" and v.Magnitude > 0.5 and v.Magnitude < 2 then
			c:SetAttribute("Olhar", v.Unit)
			c:SetAttribute("Agachado", agachado == true or nil)
		end
	end,
	lanterna = function(_, _, c)
		c:SetAttribute("Lanterna", not c:GetAttribute("Lanterna"))
	end,
	soltar = function(pl, r)
		if dono == pl and not pl:GetAttribute("Escondido") then
			soltaBebe(r.Position + r.CFrame.LookVector * 2)
		end
	end,
	falou = function(pl, r)
		local f = ficha[pl]
		if fase == "noite" and agora() > f.falou then
			f.falou = agora() + 1
			barulho(r.Position, 2)
		end
	end,
	mole = function(pl)
		if emPe(pl) and not pl:GetAttribute("Escondido") then
			derruba(pl, nil, false, 1.6)
		end
	end,
	bater = function(pl, r, c)
		local f = ficha[pl]
		if not emPe(pl) or agora() < f.bateu or f.escondido or fase ~= "noite" then
			return
		end
		f.bateu = agora() + 0.75
		c:SetAttribute("Golpe", (c:GetAttribute("Golpe") or 0) + 1)
		local olha = ((c:GetAttribute("Olhar") or r.CFrame.LookVector) * PLANO).Unit
		local function naFrente(q)
			local d = q - r.Position
			return d.Magnitude < 9.5 and math.abs(d.Y) < 6 and ((d * PLANO).Magnitude < 3 or (d * PLANO).Unit:Dot(olha) > 0.3)
		end
		local panela = pl:GetAttribute("Panela")
		for _, mon in vivos do
			if naFrente(mon.r.Position) and mon.m:GetAttribute("Pose") ~= "tonto" then
				if panela then
					pl:SetAttribute("Panela", panela > 1 and panela - 1 or nil)
					nocauteia(mon, olha * 42 + V3(0, 26, 0), 4.5)
				else
					mon.empurroes += 1
					som("tapa", mon.r.Position)
					if mon.leva and mon.empurroes >= 3 then
						nocauteia(mon, olha * 22 + V3(0, 14, 0), 2.8, "tapa")
					end
				end
				return
			end
		end
		for outro in ficha do
			local q = raizDe(outro)
			if outro ~= pl and q and emPe(outro) and dono ~= outro and naFrente(q.Position) then
				derruba(outro, olha * (panela and 48 or 24) + V3(0, panela and 26 or 14, 0), false, 1.4)
				return
			end
		end
		empurraSoltos(r.Position + olha * 3, 4.5, olha * 40 + V3(0, 18, 0))
	end,
}
Acao.OnServerEvent:Connect(function(pl, nome, ...)
	local r, c = raizDe(pl)
	local f = type(nome) == "string" and FAZ[nome]
	if f and r and ficha[pl] then
		f(pl, r, c, ...)
	end
end)

-- ---------- o bebê sente ----------
local mamando, brincando = 0, 0
local function cuidaBebe(dt)
	local fome, choro = Estado:GetAttribute("Fome"), Estado:GetAttribute("Choro")
	local p = bebe.PrimaryPart.Position
	fome = math.min(100, fome + REGRAS.fomePorSegundo * dt)
	local colo = dono and dono:IsA("Player")
	local d = colo and -3 or 1.5
	if tarefa == "pegar" then
		d = 0.4
	end
	for _, mon in vivos do
		if (mon.r.Position - p).Magnitude < 25 then
			d += 2.5
			break
		end
	end
	if fome >= 90 then
		d += 4
	end
	mamando = colo and dono:GetAttribute("Mamadeira") and mamando + dt or 0
	if mamando > 3 then
		dono:SetAttribute("Mamadeira", nil)
		fome, choro, mamando = 0, 0, 0
		avisa("O bebê mamou tudo.", "bom")
		fez("comer")
	end
	brincando = colo and dono:GetAttribute("Brinquedo") and brincando + dt or 0
	if brincando > 1 then
		dono:SetAttribute("Brinquedo", nil)
		choro, brincando = 0, 0
		fez("brinquedo")
	end
	choro = math.clamp(choro + d * dt, 0, 100)
	Estado:SetAttribute("Fome", fome)
	Estado:SetAttribute("Choro", choro)
	bebe:SetAttribute("Chorando", choro >= 70 or nil)
	if choro >= 70 then
		barulho(p, 3)
	end
end

-- ---------- entrada e saída ----------
local function entra(pl)
	if ficha[pl] then
		return
	end
	task.spawn(nasce, pl, #Players:GetPlayers())
end
Players.PlayerAdded:Connect(entra)
Players.PlayerRemoving:Connect(function(pl)
	local r = raizDe(pl)
	if dono == pl and r then
		soltaBebe(r.Position)
	end
	sai(pl)
	ficha[pl] = nil
	if fase == "noite" and next(ficha) and acordados() == 0 then
		fimDaNoite(false, "Todos os babás desmaiaram")
	end
end)
for _, pl in Players:GetPlayers() do
	entra(pl)
end

-- ---------- a noite ----------
while true do
	mudaFase("espera", "A noite vai começar")
	for i = REGRAS.espera, 1, -1 do
		Estado:SetAttribute("Conta", i)
		task.wait(1)
	end
	while #Players:GetPlayers() == 0 do
		task.wait(1)
	end
	comeca()
	local hora = 0
	local toc = { 90 + math.random() * 25, 205 + math.random() * 30, 330 + math.random() * 20 }
	while fase == "noite" do
		local dt = task.wait(0.25)
		local t = agora() - inicioNoite
		Estado:SetAttribute("Hora", math.min(6, t / REGRAS.segundosPorHora))
		for nome, quando in REGRAS.chegada do
			if t > quando and not vivos[nome] then
				chega(nome)
			end
		end
		if toc[1] and t > toc[1] then
			table.remove(toc, 1)
			visita()
		end
		cuidaBebe(dt)
		-- ninguém fica preso do lado de fora quando a porta fecha
		for _, mon in vivos do
			if mon.r.Position.Z > 36.5 and not frente[1].aberta then
				mon.m:PivotTo(CF(0, mon.alt, 28))
			end
		end
		for pl in ficha do
			local r = raizDe(pl)
			if r and emPe(pl) then
				local v = (r.AssemblyLinearVelocity * PLANO).Magnitude
				if v > 15 then
					for _, mon in vivos do
						if (mon.r.Position - r.Position).Magnitude < 34 then
							barulho(r.Position, 1)
						end
					end
				end
				if r.Position.Y < -30 or (r.Position.Z > 36.5 and not frente[1].aberta) then
					r.CFrame = CF(0, 3, 26)
				end
			end
		end
		local h = math.floor(t / REGRAS.segundosPorHora)
		if h > hora and fase == "noite" then
			hora = h
			if h >= 6 then
				fimDaNoite(true, "Vocês sobreviveram ao turno! Tarefas feitas: " .. feitas .. " de 6")
				break
			end
			if tarefa then
				raiva = math.min(2, raiva + 0.5)
				avisa("Vocês não fizeram a tarefa. As criaturas ficaram mais rápidas!", "ruim")
			end
			som("sino")
			HORAS[h]()
		end
	end
	task.wait(9)
end
