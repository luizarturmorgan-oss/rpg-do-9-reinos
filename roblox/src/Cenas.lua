-- O que cada jogador vê só na tela dele: o treino dos botões, o final da história, as carroças na estrada,
-- a obra da torre, as luzes das peças perdidas e a vida que falta nos reinos (fumaça, faíscas, bichos).
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local Boneco = require(script.Parent.Boneco)
local Roupas = require(script.Parent.Roupas)
local Efeitos = require(script.Parent.Efeitos)
local Camera = require(script.Parent.Camera)
local E = require(script.Parent.Estilo)
local Animacao = require(script.Parent.Animacao)
local V3, V2, CF, U2, UO, rad = Vector3.new, Vector2.new, CFrame.new, UDim2.new, UDim2.fromOffset, math.rad
local hx = Dados.hx
local PLANO = V3(1, 0, 1)
local eu = Players.LocalPlayer
local novo, quadro, texto, botao = E.novo, E.quadro, E.texto, E.botao
local MEIO = { TextXAlignment = Enum.TextXAlignment.Center }

local pasta = Instance.new("Folder")
pasta.Name = "Cenario"
pasta.Parent = workspace
local function peca(pai, t: Vector3, cf: CFrame, c, mat: string?, forma: string?): any
	local p = Instance.new("Part")
	if forma == "c" then
		p.Shape = Enum.PartType.Cylinder
		t, cf = V3(t.Y, t.X, t.Z), cf * CFrame.Angles(0, 0, rad(90))
	elseif forma == "e" then
		p.Shape = Enum.PartType.Ball
	end
	p.Size, p.CFrame, p.Color = t, cf, hx(c)
	p.Material = (Enum.Material :: any)[mat or "Slate"]
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
	p.CastShadow = mat ~= "Neon" and t.Magnitude > 3
	p.Parent = pai
	return p
end
local TEX = { brilho = "rbxasset://textures/particles/sparkles_main.dds", fumaca = "rbxasset://textures/particles/smoke_main.dds", fogo = "rbxasset://textures/particles/fire_main.dds" }
local function emite(pos: Vector3, tam: Vector3, q): any
	local b = peca(pasta, tam, CF(pos), 0xffffff)
	b.Transparency = 1
	b.CastShadow = false
	local e = Instance.new("ParticleEmitter")
	e.Texture = TEX[q.tex]
	e.Color = ColorSequence.new(hx(q.c), hx(q.c2 or q.c))
	e.Size = NumberSequence.new(q.s, q.s2 or q.s)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, q.tr or 0.4), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(q.v * 0.7, q.v)
	e.Speed = NumberRange.new(q.vel * 0.7, q.vel)
	e.SpreadAngle = V2(q.ab or 10, q.ab or 10)
	e.Acceleration = V3(0, q.ac or 0, 0)
	e.Rate = q.n
	e.LightEmission = q.luz or 0
	e.LightInfluence = q.luz and 0 or 1
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-14, 14)
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = q.baixo and Enum.NormalId.Bottom or Enum.NormalId.Top
	e.Enabled = false
	e.Parent = b
	return e
end

return function(U)
	local M: any = { treinando = false, final = false }
	local gui = U.gui
	local function corpo(): (any, any, any)
		local c = eu.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		return c, r, c and c:FindFirstChildOfClass("Humanoid")
	end

	-- ===================== TREINO DOS BOTÕES =====================
	local atacou, defendeu = 0, 0
	function M.fez(o: string)
		if o == "atacar" then
			atacou += 1
		else
			defendeu += 1
		end
	end
	function M.treino(fim)
		if M.treinando then
			return
		end
		M.treinando = true
		atacou, defendeu = 0, 0
		local PAS = {
			{ "ANDAR", "Arraste o dedo no lado esquerdo da tela", "Use W A S D para andar" },
			{ "OLHAR EM VOLTA", "Arraste o dedo no lado direito da tela", "Mexa o mouse" },
			{ "CORRER", "Toque no botão do corredor e ande. Toque de novo para parar", "Segure Shift enquanto anda" },
			{ "PULAR", "Toque no botão de pular, no canto", "Aperte Espaço" },
			{ "ATACAR", "Toque na espada. Se segurar, ele ataca sem parar", "Clique com o botão esquerdo do mouse" },
			{ "DEFENDER", "Segure o escudo. Sem escudo na mão, sai o golpe forte", "Segure o botão direito do mouse. Sem escudo, sai o golpe forte" },
		}
		local cx = quadro(gui, U2(0.5, 0, 0, 56), UO(330, 104), 0x241709, 0.06, 10)
		cx.Name = "Treino"
		cx.AnchorPoint = V2(0.5, 0)
		cx.ZIndex = 9
		E.borda(cx, 0xffd45a, 2, 0)
		local tN = texto(cx, "", UO(12, 8), U2(1, -24, 0, 20), 16, 0xffd45a, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		local tD = texto(cx, "", UO(12, 28), U2(1, -24, 0, 34), 13, 0xf3e4c0, { TextXAlignment = Enum.TextXAlignment.Center })
		local ba = quadro(cx, UO(14, 66), U2(1, -28, 0, 6), 0x000000, 0.4, 4)
		local bi = quadro(ba, UO(0, 0), UDim2.fromScale(0, 1), 0xffd45a, 0, 4)
		local tP = texto(cx, "", UO(14, 78), UO(90, 20), 12, 0xc8b890)
		local i, v, ok, ult, olha, fechou = 0, 0, 0, nil :: Vector3?, nil :: Vector3?, false
		local function fecha(pulou)
			if fechou then
				return
			end
			fechou = true
			cx:Destroy()
			M.treinando = false
			task.spawn(function()
				U.pede("tutorial")
			end)
			fim(pulou)
		end
		botao(cx, "Já sei jogar", U2(1, -112, 1, -29), UO(100, 23), 12, function()
			fecha(true)
		end, 0x4e3214)
		local function mostra()
			i += 1
			v, ok = 0, 0
			atacou, defendeu = 0, 0
			local q = PAS[i]
			tN.Text, tD.Text, tP.Text = q[1], U.pc and q[3] or q[2], i .. " de " .. #PAS
		end
		mostra()
		task.spawn(function()
			while not fechou do
				local dt = task.wait(0.05)
				local c, r, h = corpo()
				cx.Visible = not U.ocupada()
				if r and h and cx.Visible then
					local cam = workspace.CurrentCamera.CFrame.LookVector
					local and_ = ult and ((r.Position - ult) * PLANO).Magnitude or 0
					if and_ > 6 then
						and_ = 0
					end
					if ok > 0 then
						ok += dt
						if ok > 0.7 then
							if i == #PAS then
								fecha(false)
								return
							end
							mostra()
						end
					else
						if i == 1 then
							v += and_ / 13
						elseif i == 2 then
							v += olha and math.acos(math.clamp(olha:Dot(cam), -1, 1)) / 1.1 or 0
						elseif i == 3 then
							v += and_ / dt > (c:GetAttribute("VelBase") or 16) * 1.12 and dt / 0.7 or 0
						elseif i == 4 then
							v = h.FloorMaterial == Enum.Material.Air and r.AssemblyLinearVelocity.Y > 5 and 1 or v
						elseif i == 5 then
							v = atacou / 2
						else
							v = defendeu
						end
						if v >= 1 then
							ok = 0.01
							tN.Text = "✔ " .. PAS[i][1]
							Efeitos.som("bom", nil, 0.5, 1.2)
						end
					end
					bi.Size = UDim2.fromScale(math.clamp(v, 0, 1), 1)
					ult, olha = r.Position, cam
				end
			end
		end)
	end

	-- ===================== O FINAL DA HISTÓRIA =====================
	function M.fim(acabou)
		local c = eu.Character
		if M.final or not c or not c:FindFirstChild("HumanoidRootPart") or Camera.cena then
			return
		end
		M.final = true
		local O = V3(0, 2600, 0)
		local f = Instance.new("Folder")
		f.Name = "Final"
		f.Parent = workspace
		local FIM = 150 -- comprimento do caminho até o trono
		-- caminho de pedra e luz, com uma ilha de cada reino dos lados
		for i = 0, 25 do
			local z = -i * 6
			peca(f, V3(9 - i % 2, 1.4, 5.6), CF(O + V3(math.sin(i * 1.7) * 0.5, -0.7 - i % 3 * 0.12, z)) * CFrame.Angles(0, rad((i % 5 - 2) * 3), 0), i % 2 == 0 and 0x5a5470 or 0x6a6484, "Slate")
			for s = -1, 1, 2 do
				if i % 3 == 0 then
					peca(f, V3(0.5, 0.5, 3), CF(O + V3(s * 4.4, 0.2, z)), 0xc8a8ff, "Neon")
				end
			end
		end
		local ilhas = {}
		for i, q in Dados.VOZES do
			local s = i % 2 == 0 and 1 or -1
			local p = O + V3(s * (19 + i % 3 * 4), 2 + i % 3 * 2.4, -i * 14)
			local cor = q[3]
			peca(f, V3(12, 2, 12), CF(p), Dados.REINOS[i].cor, "Grass", "c")
			peca(f, V3(9, 4, 9), CF(p - V3(0, 2.6, 0)), 0x4a4250, "Slate", "c")
			peca(f, V3(5, 4, 5), CF(p - V3(0, 5.6, 0)), 0x3a3440, "Slate", "c")
			local b = peca(f, V3(3, 260, 3), CF(p + V3(0, 130, 0)), cor, "Neon", "c")
			b.Transparency = 1
			local r = Dados.REINOS[i]
			local m = Boneco.novo({ nome = q[1], pele = Dados.RACAS[({ "humano", "fera", "elfo", "anao", "anjo", "dragao", "demonio", "vampiro", "peixe" })[i]].pele })
			Roupas.veste(m, { roupa = ({ "nobre", "cacador", "druida", "viajante", "clerigo", "draconico", "barbaro", "gotico", "nomade" })[i], raca = ({ "humano", "fera", "elfo", "anao", "anjo", "dragao", "demonio", "vampiro", "peixe" })[i], pele = Dados.RACAS.humano.pele, cabelo = Boneco.CABELOS[i % #Boneco.CABELOS + 1], corte = i % 3 + 1 })
			for _, x in m:GetDescendants() do
				if x:IsA("BasePart") then
					x.CanCollide = false
				end
			end
			m.PrimaryPart.Anchored = true
			m:PivotTo(CFrame.lookAt(p + V3(0, 4, 0), V3(O.X, p.Y + 4, p.Z)))
			m.Parent = f
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness = hx(cor), 26, 1.6
			l.Parent = m.PrimaryPart
			ilhas[i] = { b = b, z = i * 14, q = q, n = r.n }
		end
		-- o trono, no fim do caminho
		local T = CF(O + V3(0, 0, -FIM - 14))
		peca(f, V3(34, 2, 34), T * CF(0, -1, 0), 0x3a3450, "Slate", "c")
		peca(f, V3(22, 2, 22), T * CF(0, 0.4, 0), 0x4a4468, "Slate", "c")
		peca(f, V3(8, 1, 7), T * CF(0, 1.9, -2), 0x5a5480, "Slate")
		peca(f, V3(6, 2.4, 5), T * CF(0, 3.2, -3), 0xd8a83a, "Metal")
		peca(f, V3(6, 11, 1.4), T * CF(0, 8, -5.6), 0xd8a83a, "Metal")
		peca(f, V3(4.4, 8, 0.6), T * CF(0, 7.6, -4.8), 0x7a1a2a, "Fabric")
		for s = -1, 1, 2 do
			peca(f, V3(1.2, 3.6, 5), T * CF(s * 3.2, 4.6, -3), 0xe8c050, "Metal")
			peca(f, V3(1.4, 5, 1.4), T * CF(s * 3.2, 14, -5.6), 0xffe08a, "Neon")
		end
		for i, q in Dados.VOZES do
			local a = rad(-80 + i * 16 - 90)
			peca(f, V3(1.6, 5, 1), T * CF(math.cos(a) * 12, 9, math.sin(a) * 12 - 2) * CFrame.Angles(0, 0, 0), q[3], "Neon")
		end
		for i = 1, 90 do
			local a, d = i * 2.4, 140 + i % 7 * 34
			peca(f, V3(1, 1, 1) * (1 + i % 3), CF(O + V3(math.cos(a) * d, -60 + i * 37 % 200, math.sin(a) * d - 80)), i % 4 == 0 and 0xffd8a0 or 0xe8e4ff, "Neon", "e")
		end
		-- a cópia do jogador: o de verdade fica onde está
		c.Archivable = true
		local eu2 = c:Clone()
		for _, x in eu2:GetDescendants() do
			if x:IsA("Script") or x:IsA("LocalScript") then
				x:Destroy()
			elseif x:IsA("BasePart") then
				x.CanCollide = false
			end
		end
		local rz = eu2:FindFirstChild("HumanoidRootPart") :: BasePart
		rz.Anchored = true
		eu2.Parent = f
		Animacao.liga(eu2)
		local tela = novo("Frame", gui, { Name = "CenaFinal", Position = UO(0, -80), Size = U2(1, 0, 1, 80), BackgroundTransparency = 1, ZIndex = 24 })
		for _, y in { 0, 0.88 } do
			quadro(tela, UDim2.fromScale(0, y), UDim2.fromScale(1, 0.12), 0x000000)
		end
		local clar = quadro(tela, UO(0, 0), UDim2.fromScale(1, 1), 0xffffff, 0)
		local leg = texto(tela, "", UDim2.fromScale(0.06, 0.72), U2(0.88, 0, 0, 60), 26, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, RichText = true, ZIndex = 4 })
		local tit = texto(tela, "", UDim2.fromScale(0.04, 0.34), U2(0.92, 0, 0, 90), 40, 0xffe2a0, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, ZIndex = 4 })
		local dica = texto(tela, U.pc and "Segure W ou clique para andar" or "Segure o dedo na tela para andar", U2(0, 0, 0.9, 0), U2(1, 0, 0, 24), 14, 0xc8b8ff, MEIO)
		dica.ZIndex = 4
		local function diz(t: string)
			leg.Text = U.destaca(t)
			leg.TextTransparency = 1
			TS:Create(leg, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		end
		local fora = false
		local s1, s2
		local segura = false
		local function sai()
			if fora then
				return
			end
			fora = true
			s1:Disconnect()
			s2:Disconnect()
			Camera.cena = nil
			Animacao.desliga(eu2)
			f:Destroy()
			tela:Destroy()
			M.final = false
			acabou()
		end
		s1 = UIS.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.W or i.KeyCode == Enum.KeyCode.Up or i.KeyCode == Enum.KeyCode.ButtonA then
				segura = true
			end
		end)
		s2 = UIS.InputEnded:Connect(function()
			segura = false
		end)
		botao(tela, "Pular ›", U2(1, -110, 1, -44), UO(96, 34), 14, sai, E.ROXO).ZIndex = 6
		TS:Create(clar, TweenInfo.new(2), { BackgroundTransparency = 1 }):Play()
		local LEG = {
			{ 3.6, "Enfim…" }, { 3.6, "…agora *segura você*." }, { 3.6, "E o mundo começou a *quebrar*.", "treme" }, { 3.4, "O dragão não guardava o portal." }, { 3.6, "Ele segurava os *nove reinos*.", "feixes" }, { 4, "*E você segurou.*", "clarao" },
			{ 4, "Barrovelho acordou. *Ninguém soube de nada.*" }, { 3.4, "Só ela olhou para o céu.", "ceu" }, { 3.6, "“*Obrigada.*”" }, { 3.6, "Então, *outra pessoa* caiu do céu.", "cai" }, { 4, "E mais uma. *E mais uma.*", "cai3" },
		}
		local z, t0, fase, li, lt, voz, parado = 0, os.clock(), 1, 0, 0, 0, 0
		local ant = os.clock()
		local treme = 0
		local function estrela(k)
			for i = 1, k do
				task.delay(i * 0.5, function()
					if fora then
						return
					end
					local de = O + V3(-90 + i * 40, 120, -FIM - 120)
					local e = peca(f, V3(3, 3, 3), CF(de), 0xfff2c0, "Neon", "e")
					local a0, a1 = novo("Attachment", e, { Position = V3(0, 1.4, 0) }), novo("Attachment", e, { Position = V3(0, -1.4, 0) })
					novo("Trail", e, { Attachment0 = a0, Attachment1 = a1, Lifetime = 0.9, LightEmission = 1, FaceCamera = true, Color = ColorSequence.new(hx(0xffe8a0), hx(0xff5a18)), Transparency = NumberSequence.new(0.1, 1) })
					TS:Create(e, TweenInfo.new(2.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = de + V3(60, -190, 30) }):Play()
					Efeitos.som("tiro", nil, 0.6, 0.5)
				end)
			end
		end
		Camera.cena = function()
			local ag = os.clock()
			local dt = math.min(0.1, ag - ant)
			ant = ag
			local cam = V3()
			if fase == 1 then
				-- anda sozinho depois de um tempo parado; segurando, vai mais rápido
				parado = segura and 0 or parado + dt
				local vel = segura and 13 or parado > 2.5 and 6 or 0
				z = math.min(FIM, z + vel * dt)
				rz.CFrame = CF(O + V3(0, 3, -z))
				rz.AssemblyLinearVelocity = V3(0, 0, -vel)
				if voz < #ilhas and z > ilhas[voz + 1].z - 6 then
					voz += 1
					local q = ilhas[voz]
					diz('<font color="#c8b8ff">' .. q.q[1] .. ":</font> " .. q.q[2])
					q.b.Transparency = 0.45
					Efeitos.som("bom", nil, 0.5, 0.7 + voz * 0.06)
				end
				if z >= FIM then
					fase, t0 = 2, ag
					dica.Text = ""
					rz.AssemblyLinearVelocity = V3()
					rz.CFrame = T * CF(0, 6.2, -2.2) * CFrame.Angles(0, math.pi, 0)
					Efeitos.som("boom", nil, 0.7, 0.6)
				end
				local p = rz.Position
				cam = p + V3(math.sin(ag * 0.2) * 5, 5 + z * 0.03, 15)
				return CFrame.lookAt(cam, p + V3(0, 1, -10)), 64
			end
			local t = ag - t0
			lt -= dt
			if lt <= 0 then
				li += 1
				local q = LEG[li]
				if q then
					lt = q[1]
					diz(q[2])
					if q[3] == "treme" then
						treme = 3.4
						Efeitos.som("boom", nil, 1, 0.4)
					elseif q[3] == "feixes" then
						for _, i in ilhas do
							i.b.Transparency = 0.15
						end
					elseif q[3] == "clarao" then
						treme = 0
						clar.BackgroundTransparency = 0.1
						TS:Create(clar, TweenInfo.new(2.4), { BackgroundTransparency = 1 }):Play()
					elseif q[3] == "cai" then
						estrela(1)
					elseif q[3] == "cai3" then
						estrela(4)
					end
				elseif li == #LEG + 1 then
					lt = 6
					leg.Text = ""
					tit.Text = "FIM DO MODO HISTÓRIA"
				elseif li == #LEG + 2 then
					lt = 5
					tit.Text = "MULTIPLAYER"
					leg.Text = "CHAME OS AMIGOS"
				else
					sai()
					return nil
				end
			end
			treme = math.max(0, treme - dt)
			local s = treme > 0 and 0.5 or 0
			local a = t * 0.1
			local alvo = T * V3(0, 7, -2)
			local longe = 18 + math.min(26, t * 0.9)
			cam = alvo + V3(math.sin(a) * longe, 3 + t * 0.12, math.cos(a) * longe) + V3(math.random() - 0.5, math.random() - 0.5, 0) * s
			return CFrame.lookAt(cam, alvo + V3(0, li >= 8 and 8 or 1, 0)), 60
		end
	end

	-- ===================== CARROÇAS NA ESTRADA =====================
	-- todos veem a mesma carroça no mesmo lugar: a posição sai do relógio do servidor
	local ROTAS = {}
	for _, l in Mapa.CONT.ESTRADA do
		local L, tot = {}, 0
		for x, z in l:gmatch("([%-%d]+),([%-%d]+)") do
			local p = V3(tonumber(x), 0, tonumber(z))
			local a = L[#L]
			if a then
				tot += (p - a.p).Magnitude
			end
			table.insert(L, { p = p, s = tot })
		end
		if tot > 700 then
			table.insert(ROTAS, { L = L, tot = tot })
		end
	end
	local VIAJ = { { "Ilíria, a mercadora", 0x8a2a4a, 0x8a5630, "viajante" }, { "Tomé, o carreteiro", 0x2a5a8a, 0x2c2a30, "campones" }, { "Zaíra, das especiarias", 0xb8782a, 0xe8e4da, "nomade" }, { "Bento, o contador de histórias", 0x3a6a3a, 0x6a4628, "cacador" }, { "Safira das Marés", 0x2a7a8a, 0xb8b0a4, "nobre" }, { "Velho Anselmo", 0x5a4a6a, 0x4a3424, "druida" } }
	local carros = {}
	local chao = RaycastParams.new()
	chao.FilterType = Enum.RaycastFilterType.Include
	chao.FilterDescendantsInstances = { workspace:WaitForChild("Mapa"), workspace.Terrain }
	local function naRota(R, s: number): (Vector3, Vector3)
		for i = 2, #R.L do
			local a, b = R.L[i - 1], R.L[i]
			if s <= b.s or i == #R.L then
				local d = (b.p - a.p).Unit
				return a.p + d * (s - a.s), d
			end
		end
		return R.L[1].p, V3(0, 0, 1)
	end
	local function carroca(i, q)
		local m = Instance.new("Model")
		m.Name = q[1]
		local function B(t, cf, c, mat, forma)
			return peca(m, t, cf, c, mat, forma)
		end
		local raiz = B(V3(1, 1, 1), CF(), 0xffffff)
		raiz.Transparency = 1
		m.PrimaryPart = raiz
		B(V3(6, 0.6, 10), CF(0, 2.6, 3), 0x7a5230, "WoodPlanks")
		for s = -1, 1, 2 do
			B(V3(0.4, 2, 10), CF(s * 3, 3.8, 3), 0x8a6238, "WoodPlanks")
			for _, z in { 0, 6 } do
				B(V3(3.4, 0.5, 3.4), CF(s * 3.6, 1.7, z) * CFrame.Angles(0, 0, rad(90)), 0x4a3422, "Wood", "c")
				B(V3(0.9, 0.7, 0.9), CF(s * 3.7, 1.7, z) * CFrame.Angles(0, 0, rad(90)), 0xc8a040, "Metal", "c")
			end
			B(V3(0.3, 0.3, 9), CF(s * 1.5, 2.4, -5), 0x5a3a22, "Wood")
		end
		for z = 1, 7, 3 do
			for k = -2, 2 do
				B(V3(1.8, 0.25, 3.1), CF(math.sin(k * 0.62) * 3, 5.4 + math.cos(k * 0.62) * 2.6, z) * CFrame.Angles(0, 0, -k * 0.62), z == 4 and 0xf0e6d0 or q[2], "Fabric")
			end
		end
		for k = 0, 2 do
			B(V3(1.8, 1.8, 1.8), CF(k * 1.7 - 1.7, 3.8, 5 - k), 0x9a7040, "WoodPlanks")
		end
		local lu = B(V3(0.7, 1, 0.7), CF(3.2, 6, -1.6), 0xffc860, "Neon")
		novo("PointLight", lu, { Color = hx(0xffb050), Range = 18, Brightness = 1.2 })
		-- cavalo
		local cv = q[3]
		B(V3(2, 2.2, 5), CF(0, 4, -7), cv, "SmoothPlastic")
		B(V3(1.1, 3, 1.4), CF(0, 5.8, -9.8) * CFrame.Angles(rad(-28), 0, 0), cv, "SmoothPlastic")
		B(V3(1, 1.2, 2.4), CF(0, 7.1, -11), cv, "SmoothPlastic")
		B(V3(0.4, 2.8, 0.7), CF(0, 6.3, -9.2) * CFrame.Angles(rad(-28), 0, 0), 0x2a1a10, "Fabric")
		B(V3(0.5, 2.4, 0.6), CF(0, 3.8, -4.4) * CFrame.Angles(rad(14), 0, 0), 0x2a1a10, "Fabric")
		B(V3(2.2, 1, 1.6), CF(0, 5, -7.4), q[2], "Fabric")
		local pes = {}
		for s = -1, 1, 2 do
			for z = -9, -5, 4 do
				table.insert(pes, { p = B(V3(0.6, 3, 0.7), CF(s * 0.65, 1.5, z), cv, "SmoothPlastic"), c = CF(s * 0.65, 3, z), f = (s > 0) == (z == -9) and 0 or math.pi })
			end
		end
		-- quem conduz
		local n = Boneco.novo({ nome = q[1], pele = Dados.RACAS.humano.pele })
		Roupas.veste(n, { roupa = q[4], raca = "humano", pele = Dados.RACAS.humano.pele, cabelo = Boneco.CABELOS[i % #Boneco.CABELOS + 1], corte = i % 3 + 1 })
		Boneco.placa(n, q[1], 0xffd070, 2.6)
		for _, x in n:GetDescendants() do
			if x:IsA("BasePart") then
				x.CanCollide, x.CanQuery = false, false
			end
		end
		for k, a in { ["Right Hip"] = 1, ["Left Hip"] = -1 } do
			local j = n:FindFirstChild(k, true)
			if j then
				j.C0 = j.C0 * CFrame.Angles(0, 0, rad(80 * a))
			end
		end
		n.PrimaryPart.Anchored = true
		n:PivotTo(CF(0, 5.4, -2.2))
		n.Parent = m
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText, pp.ObjectText = "Falar", q[1]
		pp.MaxActivationDistance = 14
		pp.RequiresLineOfSight = false
		pp.KeyboardKeyCode, pp.GamepadKeyCode = Enum.KeyCode.G, Enum.KeyCode.ButtonB
		pp.Parent = raiz
		return m, pes, pp
	end
	local function passaCarros(dt: number, r: BasePart?)
		if #ROTAS == 0 then
			return
		end
		local t = workspace:GetServerTimeNow() % 86400
		for i, q in VIAJ do
			local R = ROTAS[(i - 1) % #ROTAS + 1]
			-- vai, descansa 20 s na ponta e volta
			local vai = R.tot - 80
			local ciclo = vai / 9 + 20
			local u = (t + i * 137) % (ciclo * 2)
			local volta_ = u > ciclo
			u = u % ciclo
			local s = math.min(vai, u * 9) + 40
			local p, d = naRota(R, volta_ and R.tot - s or s)
			d = volta_ and -d or d
			local lado = V3(-d.Z, 0, d.X) * 3.4
			p += lado
			local w = carros[i]
			local dist = r and ((r.Position - p) * PLANO).Magnitude or 1e9
			if dist > 480 then
				if w then
					w.m:Destroy()
					carros[i] = nil
				end
			else
				if not w then
					local m, pes, pp = carroca(i, q)
					w = { m = m, pes = pes, y = nil, ry = 0, para = 0, cf = nil }
					carros[i] = w
					local n = 0
					pp.Triggered:Connect(function()
						n += 1
						U.falar(q[1], { n % 2 == 1 and "Eia! …Opa. Bom dia! Ou boa tarde. A estrada *não tem relógio*." or "Você de novo! A estrada é longa, mas *não é grande*.", Dados.RUMOR[(n * 3 + i * 2) % #Dados.RUMOR + 1], "Boa estrada para você! *Eia, vamos!*" })
					end)
					m.Parent = pasta
				end
				w.ry -= dt
				if w.ry <= 0 then
					w.ry = 0.25
					local b = workspace:Raycast(p + V3(0, 40, 0), V3(0, -90, 0), chao)
					w.quer = b and b.Position.Y or 0
				end
				w.y = w.y and w.y + (w.quer - w.y) * math.min(1, dt * 4) or w.quer
				local andando = u * 9 < vai
				local cf = CFrame.lookAt(V3(p.X, w.y, p.Z), V3(p.X, w.y, p.Z) + d)
				cf = w.cf and w.cf:Lerp(cf, math.min(1, dt * 5)) or cf
				w.cf = cf
				w.m:PivotTo(cf * CF(0, andando and math.abs(math.sin(t * 5)) * 0.12 or 0, 0))
				for _, k in w.pes do
					k.p.CFrame = cf * k.c * CFrame.Angles(andando and math.sin(t * 5 + k.f) * 0.5 or 0, 0, 0) * CF(0, -1.5, 0)
				end
			end
		end
	end

	-- ===================== A OBRA DA TORRE =====================
	local ALTOS = { [0] = 5, 5, 20, 44, 68 }
	local entulho: any = nil
	local obraVista = nil
	local raizT = Mapa.TORRE(1)
	local ligados = {}
	local function parte(p, limite, luz)
		if p:IsA("BasePart") then
			local y = (raizT:Inverse() * p.CFrame).Position.Y
			local z = (raizT:Inverse() * p.CFrame).Position.Z
			-- a porta e a placa ficam de pé desde o começo
			local fica = y < limite or z < -9.5 and y < 16
			p.LocalTransparencyModifier = fica and 0 or 1
			if p:GetAttribute("Bate") == nil then
				p:SetAttribute("Bate", p.CanCollide)
			end
			p.CanCollide = fica and p:GetAttribute("Bate") or false
			for _, l in p:GetChildren() do
				if l:IsA("Light") then
					l.Enabled = fica and luz
				end
			end
		end
	end
	local function obra(e)
		local s = Dados.obraPronta(e) and 6 or e.obra and e.obra.s or 0
		if s == obraVista then
			return
		end
		obraVista = s
		local lim = ALTOS[s] or 1e9
		local f = workspace:WaitForChild("Mapa"):FindFirstChild("TorreValdoria")
		if f then
			for _, p in f:GetDescendants() do
				parte(p, lim, s > 5)
			end
			if ligados[1] then
				ligados[1]:Disconnect()
			end
			ligados[1] = f.DescendantAdded:Connect(function(p)
				task.defer(parte, p, lim, s > 5)
			end)
		end
		if entulho then
			entulho:Destroy()
			entulho = nil
		end
		if s < 6 then
			-- entulho em volta, cada vez menor, e andaimes de madeira
			entulho = Instance.new("Folder")
			entulho.Name = "Entulho"
			for i = 1, math.max(0, 26 - s * 6) do
				local a, d = i * 2.4, 13 + i % 5 * 2.6
				local t = 2 + i % 4 * 1.1
				local w = raizT * CF(math.cos(a) * d, 0, math.sin(a) * d)
				if w.Position.Y > -5 and math.sin(a) * d > -10 then
					peca(entulho, V3(t * 1.5, t, t * 1.2), w * CF(0, t * 0.3, 0) * CFrame.Angles(i * 0.4, i, i * 0.27), i % 3 == 0 and 0x8a8498 or 0x747082, "Slate")
				end
			end
			if s > 0 then
				local al = math.min(80, lim + 5)
				for i = 0, 7 do
					local a = i * math.pi / 4 + 0.39
					local w = raizT * CFrame.Angles(0, a, 0) * CF(0, 0, 15)
					peca(entulho, V3(0.7, al, 0.7), w * CF(0, al / 2, 0), 0x8a6238, "Wood")
					for y = 9, al, 12 do
						peca(entulho, V3(12.6, 0.4, 3), raizT * CFrame.Angles(0, a + math.pi / 8, 0) * CF(0, y, 13.6), 0x9a7040, "WoodPlanks")
					end
				end
			end
			entulho.Parent = pasta
		end
	end

	-- ===================== LUZ NAS PEÇAS DA OBRA =====================
	local pistas: any = {}
	local function luzes(e)
		local o = e.obra
		local q = o and Dados.OBRA[o.s]
		for i = 1, 5 do
			local quer = q and q.k and not (o.g and o.g[tostring(i)])
			local ch = quer and o.s or nil
			local p = pistas[i]
			if p and p.ch ~= ch then
				p.f:Destroy()
				pistas[i], p = nil, nil
			end
			if quer and not p then
				local pos = Dados.obraPos(Mapa, q.k, i)
				local f = Instance.new("Folder")
				f.Name = "Pista"
				local b = peca(f, V3(1.6, 90, 1.6), CF(pos + V3(0, 45, 0)), q.cor, "Neon", "c")
				b.Transparency = 0.6
				local g = q.id == "madeira" and peca(f, V3(1.8, 5, 1.8), CF(pos) * CFrame.Angles(0, i, rad(90)), 0x7a5230, "Wood", "c") or q.id == "cristal" and peca(f, V3(1.4, 3.6, 1.4), CF(pos + V3(0, 0.6, 0)) * CFrame.Angles(0.2, i, 0.2), 0xfff0b0, "Neon") or peca(f, V3(3.4, 2.4, 2.4), CF(pos) * CFrame.Angles(0, i, 0.05), 0x9a948c, "Slate")
				novo("PointLight", g, { Color = hx(q.cor), Range = 22, Brightness = 2 })
				f.Parent = pasta
				pistas[i] = { f = f, ch = ch, pos = pos }
			end
		end
	end
	-- para onde ir quando a história acabou e a torre ainda está em obras
	function M.destinoObra(e, p: Vector3): (number?, Vector3?)
		if Dados.obraPronta(e) then
			return nil, nil
		end
		local q = Dados.OBRA[e.obra and e.obra.s or 0]
		if not q or Dados.obraFeito(e) >= q.q then
			return 1, Mapa.ponto(1, Mapa.L[1].npc.prumo)
		elseif q.k then
			local mel, md = nil, 1e9
			for _, l in pistas do
				local d = (l.pos - p).Magnitude
				if d < md then
					mel, md = l.pos, d
				end
			end
			return q.k, mel
		elseif q.id == "limpa" then
			return 1, Mapa.ponto(1, Mapa.L[1].campos[4])
		end
		return nil, nil
	end

	-- ===================== VIDA NOS REINOS: fumaça, faíscas, folhas e bichos =====================
	local FUMO = {}
	local function fumo(reino, pos, tam, q)
		table.insert(FUMO, { pos = Mapa.ponto(reino, pos), tam = tam, q = q, longe = q.longe or 420 })
	end
	for _, v in Mapa.VIDA or {} do
		fumo(v[1], v[2], v[3], v[4])
	end
	-- bichos mansos, que fogem de quem chega perto
	local BIC = { coelho = { 0xb8a890, 0.8, 11 }, cervo = { 0x9a6a3c, 1.9, 15 }, ovelha = { 0xf0ece2, 1.3, 7 }, galinha = { 0xf4f0e8, 0.6, 8 }, raposa = { 0xd0702a, 1, 14 }, urso = { 0xf0f4f8, 2.2, 8 }, carang = { 0xe05a3a, 0.7, 7 }, corvo = { 0x22202a, 0.6, 10 } }
	local QUEM = { { "galinha", "ovelha", "coelho", "ovelha" }, { "raposa", "cervo", "coelho" }, { "cervo", "coelho", "raposa" }, {}, { "ovelha", "coelho" }, { "raposa" }, {}, { "corvo", "raposa" }, { "carang" }, { "urso", "coelho", "cervo" }, { "cervo", "ovelha" } }
	local bichos = {}
	local function bicho(k)
		local q = BIC[k]
		local s, c = q[2], q[1]
		local m = Instance.new("Model")
		m.Name = "Bicho"
		local function B(x, y, z, px, py, pz, cor, mat, forma)
			return peca(m, V3(x, y, z) * s, CF(V3(px, py, pz) * s), cor or c, mat or (k == "ovelha" and "Fabric" or "SmoothPlastic"), forma)
		end
		local pes = {}
		local raiz = B(1.3, 1.2, 2.2, 0, 1.6, 0)
		m.PrimaryPart = raiz
		if k == "ovelha" then
			B(1.9, 1.7, 2.6, 0, 1.8, 0)
			B(0.8, 0.9, 1, 0, 2.2, -1.6, 0x3a3230)
		elseif k == "carang" then
			B(2.4, 0.8, 1.6, 0, 1, 0)
			for l = -1, 1, 2 do
				B(0.9, 0.9, 0.9, l * 1.5, 1.5, -1.1)
				B(0.2, 0.7, 0.2, l * 0.4, 1.7, -0.7, 0x2a1a1a)
			end
		else
			B(0.9, 0.9, 1.1, 0, k == "cervo" and 3.2 or 2.3, -1.5)
			B(0.5, k == "cervo" and 1.6 or 0.7, 0.6, 0, k == "cervo" and 2.5 or 1.9, -1.15)
			B(0.4, 0.35, 0.6, 0, k == "cervo" and 3 or 2.1, -2.2, k == "galinha" and 0xe8a030 or k == "corvo" and 0x3a3640 or 0x4a3828)
			for l = -1, 1, 2 do
				if k == "coelho" then
					B(0.24, 1.2, 0.2, l * 0.25, 3.2, -1.3)
				elseif k == "cervo" then
					B(0.16, 1.6, 0.16, l * 0.5, 4.3, -1.3, 0xd8c8a0, "Wood")
					B(0.16, 0.9, 0.16, l * 0.8, 4.6, -1.5, 0xd8c8a0, "Wood")
				elseif k == "galinha" or k == "corvo" then
					B(0.2, 0.8, 1.4, l * 0.75, 1.7, 0.1)
				else
					B(0.3, 0.45, 0.2, l * 0.35, 2.9, -1.4)
				end
				B(0.14, 0.16, 0.14, l * 0.4, k == "cervo" and 3.35 or 2.45, -1.95, 0x101010)
			end
			B(0.5, k == "raposa" and 0.6 or 0.5, k == "raposa" and 1.7 or 0.5, 0, 1.9, 1.4, k == "raposa" and 0xf4ece0 or c)
			if k == "galinha" then
				B(0.2, 0.4, 0.6, 0, 2.9, -1.5, 0xd8302a)
			end
		end
		for l = -1, 1, 2 do
			for _, z in { -0.7, 0.7 } do
				if not ((k == "galinha" or k == "corvo") and z > 0) then
					table.insert(pes, { p = B(0.34, 1.2, 0.34, l * 0.42, 0.6, z, k == "ovelha" and 0x3a3230 or k == "galinha" and 0xe8a030 or nil), c = CF(V3(l * 0.42, 1.2, z) * s), f = l * z > 0 and 0 or math.pi })
				end
			end
		end
		m.Parent = pasta
		return { m = m, pes = pes, v = q[3], s = s, a = math.random() * 6.28, t = 0, pula = k == "coelho", x = 0 }
	end
	local function solta(reino: number, r: BasePart)
		local L = QUEM[reino]
		if not L or #L == 0 then
			return
		end
		local a = math.random() * 6.28
		local p = r.Position + V3(math.cos(a), 0, math.sin(a)) * (55 + math.random() * 45)
		local b = workspace:Raycast(p + V3(0, 60, 0), V3(0, -160, 0), chao)
		if b and b.Instance == workspace.Terrain and b.Material ~= Enum.Material.Water and b.Material ~= Enum.Material.CrackedLava and b.Normal.Y > 0.8 then
			local q = bicho(L[math.random(#L)])
			q.p, q.y, q.d = b.Position, b.Position.Y, 0
			table.insert(bichos, q)
		end
	end
	local function passaBichos(dt: number, r: BasePart)
		for i = #bichos, 1, -1 do
			local q = bichos[i]
			local d = (q.p - r.Position) * PLANO
			if d.Magnitude > 170 then
				q.m:Destroy()
				table.remove(bichos, i)
			else
				local foge = d.Magnitude < 13
				q.t -= dt
				if foge and q.t < 90 then
					q.a = math.atan2(-d.X, -d.Z) + (math.random() - 0.5)
					q.vai, q.t = q.v * 1.5, 100
				elseif q.t > 90 and q.t < 98.4 or q.t <= 0 then
					q.t = 2 + math.random() * 4
					q.a += (math.random() - 0.5) * 2.4
					q.vai = math.random() < 0.5 and 0 or q.v * 0.3
				end
				local v = q.vai or 0
				local o = V3(-math.sin(q.a), 0, -math.cos(q.a))
				q.ry = (q.ry or 0) - dt
				if v > 0 and q.ry <= 0 then
					q.ry = 0.2
					local b = workspace:Raycast(q.p + o * 1.6 + V3(0, 9, 0), V3(0, -24, 0), chao)
					if not b or b.Instance ~= workspace.Terrain or b.Material == Enum.Material.Water or math.abs(b.Position.Y - q.p.Y) > 3.4 then
						q.a += 1.4
						v = 0
					else
						q.y = b.Position.Y
					end
				end
				q.p = q.p + o * v * dt
				q.p = V3(q.p.X, q.p.Y + (q.y - q.p.Y) * math.min(1, dt * 8), q.p.Z)
				q.x += v * dt
				local w = q.x * 2.4 / q.s
				local cf = CF(q.p + V3(0, v > 0 and math.abs(math.sin(w)) * (q.pula and 1.3 or 0.15) * q.s or 0, 0)) * CFrame.Angles(0, q.a, 0)
				q.gira = q.gira and q.gira:Lerp(cf.Rotation, math.min(1, dt * 8)) or cf.Rotation
				cf = CF(cf.Position) * q.gira
				q.m:PivotTo(cf * CF(0, 1.6 * q.s, 0))
				for _, k in q.pes do
					k.p.CFrame = cf * k.c * CFrame.Angles(v > 0 and math.sin(w * 2 + k.f) * 0.7 or 0, 0, 0) * CF(0, -0.6 * q.s, 0)
				end
			end
		end
	end

	-- brilho na espada do Paladino
	local function lamina(c, e)
		local n = c:GetAttribute("Lamina") or 0
		if n ~= (M.lam or 0) then
			M.lam = n
			local a = c:FindFirstChild("Arma")
			local cb = a and a:FindFirstChild("Cabo")
			if cb and n > 0 then
				local l = novo("PointLight", cb, { Color = hx(0xffd860), Range = 16, Brightness = 3 })
				local p = novo("ParticleEmitter", cb, { Texture = TEX.brilho, Color = ColorSequence.new(hx(0xffe8a0)), Size = NumberSequence.new(0.9, 0), Lifetime = NumberRange.new(0.4, 0.8), Rate = 50, Speed = NumberRange.new(4, 9), LightEmission = 1, EmissionDirection = Enum.NormalId.Top, SpreadAngle = V2(12, 12) })
				task.delay(12, function()
					l:Destroy()
					p:Destroy()
				end)
			end
		end
	end

	-- ===================== A CADA PASSO =====================
	local lento, nasce = 0, 0
	M.bichos, M.carros, M.pistas, M.FUMO = bichos, carros, pistas, FUMO
	function M.passo(dt: number, reino: number)
		local c, r = corpo()
		local e = U.estado()
		if not r or not e or not e.classe then
			return
		end
		local sala = c:GetAttribute("Sala") ~= nil
		if not sala then
			passaCarros(dt, r)
			passaBichos(dt, r)
		end
		lento += dt
		if lento < 0.4 then
			return
		end
		lento = 0
		obra(e)
		luzes(e)
		lamina(c, e)
		nasce += 1
		if not sala and nasce % 3 == 0 and #bichos < U.bichos() then
			solta(reino, r)
		end
		local olho = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or r.Position
		for _, q in FUMO do
			local perto = not sala and (q.pos - olho).Magnitude < q.longe
			if perto and not q.e then
				q.e = emite(q.pos, q.tam, q.q)
			end
			if q.e then
				q.e.Enabled = perto
			end
		end
	end
	return M
end
