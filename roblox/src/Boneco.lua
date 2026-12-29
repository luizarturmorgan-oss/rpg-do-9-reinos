-- O boneco clássico do Roblox (6 peças) e as ferramentas para prender roupa, arma e enfeite nele
local Boneco = {}
local CF, V3, rad = CFrame.new, Vector3.new, math.rad
local function cor3(c): Color3
	if typeof(c) == "Color3" then
		return c
	end
	return Color3.fromRGB(math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256)
end
Boneco.cor3 = cor3
function Boneco.escurece(c: number, f: number): number
	local function q(v)
		return math.clamp(math.floor(v * f), 0, 255)
	end
	return q(math.floor(c / 65536) % 256) * 65536 + q(math.floor(c / 256) % 256) * 256 + q(c % 256)
end

-- prende uma peça em outra. forma: nil bloco, "e" esfera achatável, "c" cilindro em pé, "w" cunha
function Boneco.peca(alvo: BasePart, tam: Vector3, onde: CFrame, cor, mat: string?, forma: string?, esc: number?, pai: Instance?)
	local s = esc or 1
	local p: any
	local cf = onde
	if s ~= 1 then
		tam = tam * s
		cf = CFrame.new(onde.Position * s) * (onde - onde.Position)
	end
	if forma == "w" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
	end
	if forma == "c" then
		p.Shape = Enum.PartType.Cylinder
		tam = V3(tam.Y, tam.X, tam.Z)
		cf = cf * CFrame.Angles(0, 0, rad(90))
	end
	p.Size = tam
	p.Color = cor3(cor)
	p.Material = (Enum.Material :: any)[mat or "SmoothPlastic"]
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.CastShadow = tam.Magnitude > 0.9
	if forma == "e" then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	p.CFrame = alvo.CFrame * cf
	local w = Instance.new("Weld")
	w.Part0 = alvo
	w.Part1 = p
	w.C0 = cf
	w.Parent = p
	p.Parent = pai or alvo
	return p
end

local function membro(m: Model, nome: string, tam: Vector3, cor, pos: Vector3)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.Color = cor3(cor)
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = CF(pos)
	p.Parent = m
	return p
end
local function junta(nome: string, a: BasePart, b: BasePart, c0: CFrame, c1: CFrame)
	local j = Instance.new("Motor6D")
	j.Name = nome
	j.Part0 = a
	j.Part1 = b
	j.C0 = c0
	j.C1 = c1
	j.Parent = a
	return j
end
Boneco.junta = junta

-- cria um boneco de 6 peças. o = {pele, esc, nome}
function Boneco.novo(o)
	local s, pele = o.esc or 1, o.pele or 0xe8b48c
	local m = Instance.new("Model")
	m.Name = o.nome or "Boneco"
	local raiz = membro(m, "HumanoidRootPart", V3(2, 2, 1) * s, 0x888888, V3(0, 3, 0) * s)
	raiz.Transparency = 1
	raiz.CanCollide = false
	local t = membro(m, "Torso", V3(2, 2, 1) * s, 0x6b8fb0, V3(0, 3, 0) * s)
	local h = membro(m, "Head", V3(2, 1, 1) * s, pele, V3(0, 4.5, 0) * s)
	local malha = Instance.new("SpecialMesh")
	malha.MeshType = Enum.MeshType.Head
	malha.Scale = V3(1.25, 1.25, 1.25)
	malha.Parent = h
	if o.rosto ~= false then
		local r = Instance.new("Decal")
		r.Name = "face"
		r.Face = Enum.NormalId.Front
		r.Texture = "rbxasset://textures/face.png"
		r.Parent = h
	end
	local bd = membro(m, "Right Arm", V3(1, 2, 1) * s, pele, V3(1.5, 3, 0) * s)
	local be = membro(m, "Left Arm", V3(1, 2, 1) * s, pele, V3(-1.5, 3, 0) * s)
	local pd = membro(m, "Right Leg", V3(1, 2, 1) * s, 0x4a4a55, V3(0.5, 1, 0) * s)
	local pe = membro(m, "Left Leg", V3(1, 2, 1) * s, 0x4a4a55, V3(-0.5, 1, 0) * s)
	for _, p in { bd, be, pd, pe } do
		p.CanCollide = false
	end
	junta("RootJoint", raiz, t, CF(), CF())
	junta("Neck", t, h, CF(0, 1 * s, 0), CF(0, -0.5 * s, 0))
	junta("Right Shoulder", t, bd, CF(1.5 * s, 0.6 * s, 0), CF(0, 0.6 * s, 0))
	junta("Left Shoulder", t, be, CF(-1.5 * s, 0.6 * s, 0), CF(0, 0.6 * s, 0))
	junta("Right Hip", t, pd, CF(0.5 * s, -1 * s, 0), CF(0, 1 * s, 0))
	junta("Left Hip", t, pe, CF(-0.5 * s, -1 * s, 0), CF(0, 1 * s, 0))
	m.PrimaryPart = raiz
	m:SetAttribute("Rig", "humano")
	m:SetAttribute("Esc", s)
	return m
end

function Boneco.humanoide(m: Model, nome: string, vida: number, vel: number, quadril: number?)
	local h = Instance.new("Humanoid")
	h.RigType = quadril and Enum.HumanoidRigType.R15 or Enum.HumanoidRigType.R6
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.DisplayName = nome
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.MaxHealth = vida
	h.Health = vida
	h.WalkSpeed = vel
	if quadril then
		h.HipHeight = quadril
	end
	h.Parent = m
	return h
end

-- plaquinha com nome (e vida, se for inimigo) por cima da cabeça
function Boneco.placa(m: Model, nome: string, cor, alt: number, vida: boolean?, titulo: string?)
	local alvo = m:FindFirstChild("Head") or m.PrimaryPart
	local g = Instance.new("BillboardGui")
	g.Name = "Placa"
	g.Size = UDim2.fromOffset(190, 40)
	g.StudsOffsetWorldSpace = V3(0, alt, 0)
	g.MaxDistance = vida and 70 or 55
	g.LightInfluence = 0
	g.Adornee = alvo :: any
	local t = Instance.new("TextLabel")
	t.Name = "Nome"
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, 0, 0, 20)
	t.Font = Enum.Font.Merriweather
	t.TextSize = 15
	t.TextColor3 = cor3(cor)
	t.TextStrokeTransparency = 0.35
	t.Text = titulo and (nome .. "\n" .. titulo) or nome
	t.Parent = g
	if vida then
		local b = Instance.new("Frame")
		b.Name = "Barra"
		b.AnchorPoint = Vector2.new(0.5, 0)
		b.Position = UDim2.new(0.5, 0, 0, 23)
		b.Size = UDim2.fromOffset(90, 7)
		b.BackgroundColor3 = Color3.fromRGB(24, 14, 14)
		b.BorderSizePixel = 0
		b.Parent = g
		local f = Instance.new("Frame")
		f.Name = "Cheio"
		f.Size = UDim2.fromScale(1, 1)
		f.BackgroundColor3 = Color3.fromRGB(214, 62, 48)
		f.BorderSizePixel = 0
		f.Parent = b
	end
	g.Parent = m
	return g
end

-- ===== enfeites de raça (jogador, moradores e monstros) =====
local E = Boneco.escurece
function Boneco.raca(m: Model, r: string, pele: number, pasta: Instance)
	local s = m:GetAttribute("Esc") or 1
	local T, C, BD, BE = m:FindFirstChild("Torso") :: any, m:FindFirstChild("Head") :: any, m:FindFirstChild("Right Arm") :: any, m:FindFirstChild("Left Arm") :: any
	local PD, PE = m:FindFirstChild("Right Leg") :: any, m:FindFirstChild("Left Leg") :: any
	local function p(a, x, y, z, px, py, pz, c, mat: string?, f: string?, rx: number?, ry: number?, rz: number?)
		return Boneco.peca(a, V3(x, y, z), CF(px, py, pz) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0)), c, mat, f, s, pasta)
	end
	local function dois(f)
		f(1)
		f(-1)
	end
	local function chifre(c, x, y, ab, tam)
		dois(function(l)
			p(C, 0.26 * tam, 0.55 * tam, 0.26 * tam, l * x, y, 0, c, "SmoothPlastic", nil, 0, 0, -l * ab)
			p(C, 0.18 * tam, 0.5 * tam, 0.18 * tam, l * (x + 0.36 * tam * math.sin(rad(ab))), y + 0.44 * tam, 0, c, "SmoothPlastic", nil, 0, 0, l * 8)
		end)
	end
	local function asas(c, c2, tam, pena)
		dois(function(l)
			local raizAsa = p(T, 0.25, 0.3, 0.25, l * 0.35, 0.5, 0.6, c)
			raizAsa.Name = l == 1 and "AsaD" or "AsaE"
			for i = 0, 3 do
				local q = p(T, 0.62 * tam, (2.5 - i * 0.42) * tam, 0.12, l * (0.75 + i * 0.52) * tam, (0.55 - i * 0.05) * tam, 0.72 + i * 0.12, i % 2 == 0 and c or c2, pena and "Fabric" or "SmoothPlastic", nil, 0, l * 12, -l * (10 + i * 9))
				q.Name = l == 1 and "AsaD" or "AsaE"
			end
		end)
	end
	local function orelha(c, alt, lx)
		dois(function(l)
			p(C, 0.2, alt, 0.3, l * lx, 0.18 + alt * 0.3, 0.05, c, "SmoothPlastic", "w", 0, l * 90, 0)
		end)
	end
	local function rabo(c, comp, ponta)
		p(T, 0.3, comp, 0.3, 0, -0.95 - comp * 0.18, 0.55 + comp * 0.36, c, "SmoothPlastic", nil, -50)
		if ponta then
			p(T, 0.5, 0.5, 0.5, 0, -0.95 - comp * 0.52, 0.55 + comp * 0.78, ponta, "SmoothPlastic", "e")
		end
	end
	if r == "elfo" then
		dois(function(l)
			p(C, 0.14, 0.32, 0.75, l * 0.68, 0.05, 0.22, pele, "SmoothPlastic", "w", 0, 180 - l * 25, 0)
		end)
	elseif r == "anao" then
		p(C, 1.12, 0.75, 0.42, 0, -0.5, -0.48, 0xa0582a, "Fabric")
		p(C, 0.75, 0.55, 0.36, 0, -1.05, -0.5, E(0xa0582a, 0.85), "Fabric")
		p(C, 0.22, 0.22, 0.4, 0, -1.3, -0.52, 0xe0b040, "Metal")
	elseif r == "fera" then
		orelha(pele, 0.6, 0.42)
		p(C, 0.5, 0.36, 0.4, 0, -0.16, -0.7, E(pele, 1.25))
		p(C, 0.2, 0.16, 0.16, 0, -0.04, -0.92, 0x241812)
		rabo(pele, 1.4, E(pele, 1.3))
	elseif r == "anjo" then
		asas(0xffffff, 0xf4ead0, 1.05, true)
		p(C, 1.15, 0.1, 1.15, 0, 1.05, 0, 0xffe27a, "Neon", "c")
		p(C, 0.75, 0.12, 0.75, 0, 1.05, 0, 0xfff6d0, "Glass", "c").Transparency = 0.55
	elseif r == "dragao" then
		chifre(0xe8d8b0, 0.42, 0.6, 28, 0.9)
		asas(E(pele, 0.7), pele, 1.05)
		rabo(pele, 1.9, E(pele, 0.7))
		for i = 0, 2 do
			p(T, 0.18, 0.42, 0.4, 0, 0.7 - i * 0.6, 0.62, E(pele, 0.6), "SmoothPlastic", "w")
		end
	elseif r == "demonio" then
		chifre(0x241418, 0.4, 0.62, 34, 1)
		rabo(E(pele, 0.8), 1.7, 0x241418)
	elseif r == "vampiro" then
		dois(function(l)
			p(C, 0.09, 0.2, 0.06, l * 0.14, -0.34, -0.61, 0xffffff)
		end)
		dois(function(l)
			p(C, 0.12, 0.26, 0.45, l * 0.66, 0.05, 0.12, pele, "SmoothPlastic", "w", 0, 180, 0)
		end)
	elseif r == "peixe" then
		p(C, 0.12, 0.75, 1, 0, 0.72, 0.1, E(pele, 0.65), "SmoothPlastic", "w")
		dois(function(l)
			p(C, 0.1, 0.6, 0.55, l * 0.68, -0.05, 0.18, E(pele, 1.35), "SmoothPlastic", "w", 0, 180, l * -20)
		end)
		p(BD, 0.12, 0.9, 0.5, 0.52, 0.1, 0.25, E(pele, 0.65), "SmoothPlastic", "w", 0, 180)
		p(BE, 0.12, 0.9, 0.5, -0.52, 0.1, 0.25, E(pele, 0.65), "SmoothPlastic", "w", 0, 180)
		-- daqui para baixo: monstros
	elseif r == "goblin" or r == "kobold" then
		dois(function(l)
			p(C, 0.12, 0.4, 0.95, l * 0.72, 0.08, 0.2, pele, "SmoothPlastic", "w", 0, 180 - l * 35, 0)
		end)
		p(C, 0.22, 0.24, 0.4, 0, -0.04, -0.72, E(pele, 1.12))
		T.Color, PD.Color, PE.Color = cor3(0x6a4a2c), cor3(0x4a3622), cor3(0x4a3622)
		p(T, 2.06, 0.3, 1.08, 0, -0.75, 0, 0x3a2618, "Leather")
		if r == "kobold" then
			chifre(0xd8c8a0, 0.35, 0.6, 20, 0.7)
			p(C, 0.45, 0.3, 0.5, 0, -0.22, -0.72, pele)
			rabo(pele, 1.4)
		end
	elseif r == "orc" or r == "troll" or r == "jotun" then
		dois(function(l)
			p(C, 0.14, 0.34, 0.14, l * 0.24, -0.26, -0.64, 0xf4ecd8)
		end)
		T.Color = cor3(pele)
		PD.Color, PE.Color = cor3(0x4a3a2c), cor3(0x4a3a2c)
		p(T, 2.08, 0.42, 1.12, 0, -0.75, 0, 0x5a3a26, "Leather")
		p(T, 0.95, 1, 0.12, 0, -1.4, -0.56, 0x5a3a26, "Fabric")
		p(T, 0.36, 0.42, 0.18, 0, -0.75, -0.6, 0xe8e0cc)
		if r == "orc" then
			p(BD, 1.25, 0.6, 1.25, 0, 0.85, 0, 0x4a4e58, "Metal")
			p(C, 0.35, 0.65, 0.9, 0, 0.75, 0.1, 0x1c1410, "Fabric")
			p(T, 0.35, 2.6, 1.1, 0, 0.1, 0, 0x3a2a1c, "Leather", nil, 0, 0, 38)
		else
			p(C, 0.3, 0.36, 0.45, 0, -0.02, -0.72, E(pele, 1.12))
			local cb = r == "jotun" and 0xd8dce4 or 0xc8602a
			p(C, 1.3, 0.4, 1.3, 0, 0.55, 0.05, cb, "Fabric")
			p(C, 1.3, 0.9, 0.35, 0, 0.1, 0.55, cb, "Fabric")
			p(C, 1.1, 0.8, 0.4, 0, -0.62, -0.5, cb, "Fabric")
			if r == "jotun" then
				p(C, 1.45, 0.34, 1.45, 0, 0.72, 0, 0x7a7468, "Slate")
				for i = -2, 2 do
					p(C, 0.2, 0.7, 0.2, i * 0.3, 1.1, -0.45, 0xa8dcf4, "Ice", nil, 0, 0, -i * 8)
				end
				dois(function(l)
					p(l == 1 and BD or BE, 1.4, 0.75, 1.4, 0, 0.8, 0, 0x7a7468, "Slate")
					p(l == 1 and BD or BE, 0.4, 0.6, 0.4, l * 0.35, 1.3, 0, 0xa8dcf4, "Ice", nil, 0, 0, -l * 20)
				end)
				p(T, 2.3, 0.9, 1.3, 0, 0.75, 0, 0x5a4636, "Fabric")
			end
		end
	elseif r == "mino" then
		T.Color, PD.Color, PE.Color = cor3(pele), cor3(E(pele, 0.7)), cor3(E(pele, 0.7))
		p(C, 0.8, 0.6, 0.7, 0, -0.2, -0.75, E(pele, 1.3))
		p(C, 0.5, 0.1, 0.1, 0, -0.35, -1.12, 0xd8b040, "Metal")
		dois(function(l)
			p(C, 0.75, 0.26, 0.26, l * 0.85, 0.42, 0, 0xe8dcc0)
			p(C, 0.24, 0.65, 0.24, l * 1.2, 0.75, 0, 0xe8dcc0, "SmoothPlastic", nil, 0, 0, l * 10)
		end)
		p(T, 2.08, 0.4, 1.1, 0, -0.75, 0, 0x7a2a22, "Leather")
		p(T, 1, 1.1, 0.12, 0, -1.4, -0.56, 0x7a2a22, "Fabric")
		rabo(pele, 1.5, 0x3a2418)
	elseif r == "harpia" then
		asas(0xb8945a, 0xe8d8b0, 1.15, true)
		p(C, 1.32, 0.5, 1.32, 0, 0.45, 0.06, 0x8a3a2a, "Fabric")
		p(C, 1.3, 1.1, 0.35, 0, -0.1, 0.6, 0x8a3a2a, "Fabric")
		T.Color, PD.Color, PE.Color = cor3(0x9a7a4a), cor3(0xd8a83a), cor3(0xd8a83a)
	elseif r == "diab" then
		chifre(0x1c1010, 0.36, 0.6, 26, 0.85)
		asas(0x5a1814, 0x8a2a1e, 0.8)
		rabo(pele, 1.5, 0x1c1010)
		PD.Color, PE.Color, T.Color = cor3(E(pele, 0.7)), cor3(E(pele, 0.7)), cor3(pele)
	elseif r == "zumbi" then
		T.Color, PD.Color, PE.Color = cor3(0x5a5248), cor3(0x3f3a40), cor3(0x3f3a40)
		p(T, 0.8, 0.7, 0.1, 0.4, -0.3, -0.5, pele)
		p(T, 0.6, 0.5, 0.12, -0.5, 0.45, -0.5, 0x8a3a34)
		p(PD, 1.04, 0.5, 1.04, 0, -0.76, 0, pele)
	elseif r == "esquel" then
		T.Color, PD.Color, PE.Color = cor3(0x2a2624), cor3(pele), cor3(pele)
		for i = 0, 3 do
			p(T, 1.7 - i * 0.12, 0.18, 1.08, 0, 0.7 - i * 0.38, 0, pele)
		end
		p(T, 0.3, 2, 1.1, 0, 0, 0, pele)
		dois(function(l)
			p(C, 0.32, 0.32, 0.1, l * 0.24, 0.06, -0.58, 0x14100e)
			p(C, 0.12, 0.12, 0.1, l * 0.24, 0.06, -0.64, 0xff5a2a, "Neon")
		end)
	elseif r == "lobiso" then
		T.Color, PD.Color, PE.Color = cor3(pele), cor3(E(pele, 0.8)), cor3(E(pele, 0.8))
		orelha(pele, 0.7, 0.4)
		p(C, 0.6, 0.45, 0.75, 0, -0.18, -0.85, E(pele, 1.15))
		p(C, 0.22, 0.18, 0.16, 0, 0, -1.26, 0x100a0a)
		dois(function(l)
			p(C, 0.16, 0.14, 0.1, l * 0.24, 0.16, -0.6, 0xffc02a, "Neon")
			for i = -1, 1 do
				p(l == 1 and BD or BE, 0.14, 0.4, 0.14, i * 0.28, -1.15, -0.25, 0xe8e0d0)
			end
		end)
		p(T, 2.3, 0.7, 1.35, 0, 0.75, 0, E(pele, 1.25), "Fabric")
		rabo(pele, 1.5)
	elseif r == "serafon" then
		asas(0xffffff, 0xf0d890, 1.5, true)
		p(C, 1.4, 0.12, 1.4, 0, 1.1, 0, 0xffe27a, "Neon", "c")
		T.Color, BD.Color, BE.Color, PD.Color, PE.Color = cor3(0xf4f0e4), cor3(0xf4f0e4), cor3(0xf4f0e4), cor3(0xe0d8c0), cor3(0xe0d8c0)
		p(T, 2.12, 1.2, 1.14, 0, 0.35, 0, 0xe8c050, "Metal")
		p(T, 0.5, 0.5, 0.2, 0, 0.4, -0.6, 0x8ae0ff, "Neon", "e")
		dois(function(l)
			p(l == 1 and BD or BE, 1.4, 0.6, 1.4, l * 0.1, 0.85, 0, 0xe8c050, "Metal")
		end)
		p(C, 1.34, 0.3, 1.34, 0, 0.36, 0, 0xe8c050, "Metal")
	elseif r == "malgroth" then
		chifre(0x1c1010, 0.42, 0.62, 40, 1.7)
		asas(0x3a1010, 0x6a1a14, 1.4)
		rabo(pele, 2, 0xff6a1a)
		T.Color, PD.Color, PE.Color = cor3(0x2a1414), cor3(0x241012), cor3(0x241012)
		p(T, 2.1, 1.1, 1.14, 0, 0.4, 0, 0x2c2226, "Basalt")
		p(T, 0.7, 0.7, 0.2, 0, 0.35, -0.6, 0xff5a14, "Neon", nil, 0, 0, 45)
		dois(function(l)
			p(l == 1 and BD or BE, 1.4, 0.7, 1.4, l * 0.1, 0.85, 0, 0x2c2226, "Basalt")
			p(l == 1 and BD or BE, 0.3, 0.8, 0.3, l * 0.4, 1.4, 0, 0xff6a1a, "Neon", nil, 0, 0, -l * 25)
			p(C, 0.22, 0.14, 0.1, l * 0.24, 0.1, -0.6, 0xffe04a, "Neon")
		end)
	elseif r == "valdrek" then
		T.Color, BD.Color, BE.Color, PD.Color, PE.Color = cor3(0x1c1a22), cor3(0x1c1a22), cor3(0x1c1a22), cor3(0x141218), cor3(0x141218)
		p(C, 1.34, 0.45, 1.34, 0, 0.45, 0.05, 0xf0f0f4, "Fabric")
		p(C, 1.3, 1.5, 0.4, 0, -0.3, 0.55, 0xf0f0f4, "Fabric")
		p(T, 0.9, 1.4, 0.12, 0, 0.25, -0.52, 0x8a1a2a, "Fabric")
		p(T, 0.5, 0.6, 0.14, 0, 0.7, -0.58, 0xf4f0f0, "Fabric")
		dois(function(l)
			p(C, 0.14, 0.12, 0.1, l * 0.24, 0.1, -0.6, 0xff2a3a, "Neon")
			p(T, 0.8, 1.2, 0.2, l * 0.95, 1.1, 0.35, 0x8a1a2a, "Fabric", nil, -8, l * 25, -l * 14)
		end)
		local cp = p(T, 2.9, 4.2, 0.16, 0, -1.1, 0.75, 0x141218, "Fabric")
		cp.Name = "Capa"
		local c2 = p(T, 2.7, 4.1, 0.08, 0, -1.1, 0.64, 0x8a1a2a, "Fabric")
		c2.Name = "Capa"
	elseif r == "abissar" then
		T.Color, PD.Color, PE.Color = cor3(pele), cor3(E(pele, 0.75)), cor3(E(pele, 0.75))
		p(T, 2.12, 1.1, 1.14, 0, 0.4, 0, 0xd8a84a, "Metal")
		p(T, 0.6, 0.6, 0.2, 0, 0.4, -0.6, 0x3affe0, "Neon", "e")
		for i = -2, 2 do
			p(C, 0.18, 0.9 - math.abs(i) * 0.16, 0.18, i * 0.28, 0.95, -0.3 + math.abs(i) * 0.12, 0xe8b84a, "Metal")
		end
		p(C, 1.36, 0.28, 1.36, 0, 0.55, 0, 0xe8b84a, "Metal")
		for i = -2, 2 do
			p(C, 0.2, 1.1, 0.2, i * 0.22, -0.95, -0.55, 0x3ab0a0, "SmoothPlastic", nil, 10, 0, i * 7)
		end
		dois(function(l)
			p(l == 1 and BD or BE, 1.35, 0.6, 1.35, l * 0.1, 0.85, 0, 0xf0a090, "SmoothPlastic", "e")
			p(C, 0.12, 0.9, 0.8, l * 0.7, 0.05, 0.3, 0x3ab0a0, "SmoothPlastic", "w", 0, 180, -l * 15)
		end)
		local cp = p(T, 2.6, 3.6, 0.14, 0, -0.9, 0.66, 0x1a5a6a, "Fabric")
		cp.Name = "Capa"
	end
end

local CABELOS = { 0x3a2418, 0x1c1410, 0x8a5a2a, 0xc89a4a, 0x7a3020, 0x9a9aa2 }
-- cabelo simples de blocos. est: 1 curto, 2 comprido, 3 coque, 4 careca
function Boneco.cabelo(m: Model, cor: number?, est: number?, pasta: Instance)
	local s = m:GetAttribute("Esc") or 1
	local C = m:FindFirstChild("Head") :: any
	local c = cor or CABELOS[1]
	local function p(x, y, z, px, py, pz, f: string?)
		return Boneco.peca(C, V3(x, y, z), CF(px, py, pz), c, "Fabric", f, s, pasta)
	end
	if est == 4 then
		return
	end
	p(1.36, 0.42, 1.36, 0, 0.5, 0.05)
	p(1.36, 0.7, 0.4, 0, 0.12, 0.52)
	p(1.3, 0.22, 0.2, 0, 0.4, -0.62)
	for _, l in { 1, -1 } do
		p(0.16, 0.5, 0.75, l * 0.64, 0.22, 0.22)
	end
	if est == 2 then
		p(1.34, 1.5, 0.34, 0, -0.5, 0.56)
	elseif est == 3 then
		p(0.7, 0.6, 0.7, 0, 0.85, 0.3, "e")
	end
end
Boneco.CABELOS = CABELOS
return Boneco
