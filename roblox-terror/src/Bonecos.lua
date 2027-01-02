-- Bonecos de blocos com joelho e cotovelo: os babás, o Mordomo, a Bailarina o Coelhão e o bebê.
-- Frente do boneco = -Z. Todos usam a mesma lista de juntas, então a mesma animação serve para todos.
local Bonecos = {}
local V3, CF = Vector3.new, CFrame.new
local function cor3(c)
	return Color3.fromRGB(math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256)
end
Bonecos.JUNTAS = { "RootJoint", "Neck", "OmbroD", "OmbroE", "CotoveloD", "CotoveloE", "QuadrilD", "QuadrilE", "JoelhoD", "JoelhoE" }

local function parte(m, nome, tam, cf, cor, mat, pai)
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tam
	p.CFrame = cf
	p.Color = cor3(cor)
	p.Material = (Enum.Material :: any)[mat or "SmoothPlastic"]
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.Massless = true
	p.Parent = pai or m
	return p
end
local function enfeite(alvo, tam, onde, cor, mat, nome)
	local p = parte(nil, nome or "Enfeite", tam, alvo.CFrame * onde, cor, mat, alvo)
	local w = Instance.new("Weld")
	w.Part0 = alvo
	w.Part1 = p
	w.C0 = onde
	w.Parent = p
	return p
end
Bonecos.enfeite = enfeite

-- d: medidas e cores. base = altura do chão até o meio da raiz
local function esqueleto(d)
	local m = Instance.new("Model")
	m.Name = d.nome
	local raiz = parte(m, "HumanoidRootPart", V3(2, 2, 1), CF(0, d.base, 0), 0xffffff)
	raiz.Transparency = 1
	raiz.CanCollide = true
	raiz.Massless = false
	raiz.CanQuery = true
	m.PrimaryPart = raiz
	local function liga(nome, a, c0, pn, tam, c1, cor)
		local p = parte(m, pn, tam, a.CFrame * c0 * c1:Inverse(), cor, d.mat)
		local j = Instance.new("Motor6D")
		j.Name = nome
		j.Part0 = a
		j.Part1 = p
		j.C0 = c0
		j.C1 = c1
		j.Parent = a
		return p
	end
	local perna = d.coxa + d.canela
	local t = liga("RootJoint", raiz, CF(0, perna - d.base, 0), "Torso", d.torso, CF(0, -d.torso.Y / 2, 0), d.cTorso)
	local cab = liga("Neck", t, CF(0, d.torso.Y / 2 + (d.pescoco or 0), 0), "Head", d.cabeca, CF(0, -d.cabeca.Y / 2, 0), d.pele)
	local P = { m = m, raiz = raiz, torso = t, cabeca = cab }
	for _, s in { { "D", 1 }, { "E", -1 } } do
		local g = d.braco
		local o = liga("Ombro" .. s[1], t, CF(s[2] * (d.torso.X / 2 + g / 2), d.torso.Y / 2 - g / 2, 0), "Braco" .. s[1], V3(g, d.bra1, g), CF(0, d.bra1 / 2 - g / 2, 0), d.cManga)
		local a = liga("Cotovelo" .. s[1], o, CF(0, -d.bra1 / 2, 0), "Antebraco" .. s[1], V3(g * 0.9, d.bra2, g * 0.9), CF(0, d.bra2 / 2, 0), d.pele)
		local q = liga("Quadril" .. s[1], t, CF(s[2] * d.torso.X * 0.26, -d.torso.Y / 2, 0), "Coxa" .. s[1], V3(d.perna, d.coxa, d.perna), CF(0, d.coxa / 2, 0), d.cCalca)
		local c = liga("Joelho" .. s[1], q, CF(0, -d.coxa / 2, 0), "Canela" .. s[1], V3(d.perna * 0.88, d.canela, d.perna * 0.88), CF(0, d.canela / 2, 0), d.cCanela or d.cCalca)
		P["ante" .. s[1]], P["canela" .. s[1]], P["braco" .. s[1]], P["coxa" .. s[1]] = a, c, o, q
	end
	local h = Instance.new("Humanoid")
	h.RigType = Enum.HumanoidRigType.R15
	h.AutomaticScalingEnabled = false
	h.HipHeight = d.base - 1
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	h.WalkSpeed = 11
	h.Parent = m
	P.h = h
	return P
end

function Bonecos.baba()
	local P = esqueleto({
		nome = "StarterCharacter", base = 3, coxa = 1.25, canela = 1.15, torso = V3(1.5, 1.85, 0.8), cabeca = V3(1.35, 1.3, 1.3),
		braco = 0.5, bra1 = 1.15, bra2 = 1.05, perna = 0.66, pele = 0xe0a878, cTorso = 0x4fb4e0, cManga = 0x4fb4e0, cCalca = 0xc02a8c,
	})
	local c = P.cabeca
	enfeite(c, V3(1.5, 0.5, 1.45), CF(0, 0.55, 0.03), 0x1c1512, nil, "Cabelo")
	enfeite(c, V3(1.5, 0.75, 0.45), CF(0, 0.1, 0.55), 0x1c1512, nil, "Cabelo")
	enfeite(c, V3(1.1, 0.28, 0.2), CF(0.15, 0.42, -0.68), 0x1c1512, nil, "Cabelo")
	for s = -1, 1, 2 do
		enfeite(c, V3(0.24, 0.26, 0.06), CF(s * 0.32, -0.02, -0.66), 0xffffff)
		enfeite(c, V3(0.12, 0.18, 0.08), CF(s * 0.3, -0.03, -0.67), 0x111111)
		enfeite(c, V3(0.34, 0.08, 0.08), CF(s * 0.32, 0.2, -0.67) * CFrame.Angles(0, 0, -s * 0.16), 0x1c1512)
	end
	enfeite(c, V3(0.42, 0.08, 0.06), CF(0, -0.38, -0.66), 0x7a3a30)
	for _, s in { "D", "E" } do
		enfeite(P["ante" .. s], V3(0.52, 0.32, 0.52), CF(0, -0.55, 0), 0xe0a878, nil, "Mao")
		enfeite(P["canela" .. s], V3(0.64, 0.35, 1.05), CF(0, -0.44, -0.2), 0x17171c, nil, "Sapato")
	end
	return P.m
end

-- O Mordomo: o antigo mordomo da casa. Alto, só osso e fraque rasgado
function Bonecos.mordomo()
	local OSSO = 0xd8d4c6
	local P = esqueleto({
		nome = "Mordomo", base = 5, coxa = 2.3, canela = 2.2, torso = V3(1.7, 2.7, 0.7), cabeca = V3(1.15, 1.7, 1.15), pescoco = 0.5,
		braco = 0.36, bra1 = 2.5, bra2 = 2.5, perna = 0.42, pele = OSSO, cTorso = 0x1b1a22, cManga = 0x1b1a22, cCalca = 0x23222b, cCanela = OSSO,
	})
	local t, c = P.torso, P.cabeca
	enfeite(t, V3(0.35, 0.7, 0.35), CF(0, 1.55, 0), OSSO)
	enfeite(t, V3(0.7, 2.3, 0.1), CF(0, 0.1, -0.34), 0xcac4b4)
	for i = 0, 3 do
		enfeite(t, V3(0.9, 0.14, 0.14), CF(0, 0.75 - i * 0.42, -0.38), 0x8f8a7c)
	end
	enfeite(t, V3(0.35, 0.3, 0.15), CF(-0.2, 1.22, -0.4) * CFrame.Angles(0, 0, 0.3), 0x8e1a1a)
	enfeite(t, V3(0.35, 0.3, 0.15), CF(0.2, 1.22, -0.4) * CFrame.Angles(0, 0, -0.3), 0x8e1a1a)
	for s = -1, 1, 2 do
		enfeite(t, V3(0.7, 2.2, 0.12), CF(s * 0.42, -2.1, 0.42) * CFrame.Angles(-0.12, 0, s * 0.08), 0x1b1a22)
		enfeite(c, V3(0.34, 0.42, 0.1), CF(s * 0.27, 0.3, -0.56), 0x08080a)
		local o = enfeite(c, V3(0.14, 0.16, 0.06), CF(s * 0.27, 0.3, -0.62), 0xffe9b0, "Neon")
		o.Name = "Olho"
		enfeite(c, V3(0.14, 0.5, 0.9), CF(s * 0.6, 0.35, 0.15), 0x6a6a72)
	end
	enfeite(c, V3(0.5, 0.95, 0.1), CF(0, -0.55, -0.56), 0x050506, nil, "Boca")
	enfeite(c, V3(0.44, 0.1, 0.06), CF(0, -0.13, -0.61), 0xe8e2cc)
	for _, s in { "D", "E" } do
		local a = P["ante" .. s]
		enfeite(a, V3(0.46, 0.35, 0.46), CF(0, 1.1, 0), 0xe8e4da)
		enfeite(a, V3(0.6, 0.5, 0.25), CF(0, -1.4, 0), OSSO, nil, "Mao")
		for i = -1, 1 do
			enfeite(a, V3(0.11, 0.95, 0.11), CF(i * 0.22, -2.05, -0.05) * CFrame.Angles(0.15, 0, i * 0.12), OSSO)
		end
		enfeite(P["canela" .. s], V3(0.5, 0.3, 1.2), CF(0, -0.95, -0.3), 0x111114, nil, "Sapato")
	end
	return P.m
end

-- A Bailarina: boneca de porcelana rachada. Só anda quando ninguém olha
function Bonecos.bailarina()
	local LOUCA = 0xf2ece8
	local P = esqueleto({
		nome = "Bailarina", base = 4, coxa = 1.9, canela = 1.8, torso = V3(1.3, 1.9, 0.75), cabeca = V3(1.4, 1.5, 1.35), pescoco = 0.15,
		braco = 0.36, bra1 = 1.6, bra2 = 1.5, perna = 0.44, pele = LOUCA, cTorso = 0xd98aa8, cManga = LOUCA, cCalca = LOUCA,
	})
	local t, c = P.torso, P.cabeca
	for i = 0, 3 do
		enfeite(t, V3(3.6, 0.12, 3.6), CF(0, -0.95 - i * 0.1, 0) * CFrame.Angles(0, i * math.pi / 8, 0), i % 2 == 0 and 0xf0b8cc or 0xe49ab6, "Fabric")
	end
	enfeite(c, V3(1.5, 0.5, 1.45), CF(0, 0.6, 0.01), 0x5a2f20)
	enfeite(c, V3(1.5, 1, 0.4), CF(0, 0.2, 0.6), 0x5a2f20)
	enfeite(c, V3(0.8, 0.7, 0.8), CF(0, 1.1, 0.2), 0x5a2f20)
	enfeite(c, V3(0.9, 0.2, 0.9), CF(0, 0.85, 0.2), 0xd05a82)
	for s = -1, 1, 2 do
		enfeite(c, V3(0.36, 0.36, 0.06), CF(s * 0.33, 0.08, -0.68), 0x050506)
		local o = enfeite(c, V3(0.1, 0.1, 0.06), CF(s * 0.33, 0.08, -0.72), 0xff4a4a, "Neon")
		o.Name = "Olho"
		enfeite(c, V3(0.3, 0.16, 0.05), CF(s * 0.45, -0.3, -0.68), 0xe48aa0)
	end
	enfeite(c, V3(0.9, 0.1, 0.05), CF(0, -0.5, -0.68), 0x8e1a2a, nil, "Boca")
	enfeite(c, V3(0.06, 0.7, 0.05), CF(0.42, 0.35, -0.68) * CFrame.Angles(0, 0, 0.4), 0x2a2326)
	enfeite(c, V3(0.06, 0.45, 0.05), CF(0.28, 0.5, -0.68) * CFrame.Angles(0, 0, -0.5), 0x2a2326)
	for _, s in { "D", "E" } do
		enfeite(P["ante" .. s], V3(0.4, 0.5, 0.3), CF(0, -0.85, 0), LOUCA, nil, "Mao")
		enfeite(P["canela" .. s], V3(0.5, 0.7, 0.55), CF(0, -0.7, 0), 0xd05a82, nil, "Sapato")
	end
	return P.m
end

-- O Coelhão: fantasia velha de mascote, sem ninguém dentro. Corre em linha reta e leva tudo
function Bonecos.coelhao()
	local PELO = 0x6f9a86
	local P = esqueleto({
		nome = "Coelhao", base = 4, coxa = 1.5, canela = 1.5, torso = V3(2.6, 2.9, 1.9), cabeca = V3(2.3, 2, 2),
		braco = 0.85, bra1 = 1.7, bra2 = 1.6, perna = 0.95, pele = PELO, cTorso = 0xb8432f, cManga = PELO, cCalca = 0xb8432f, cCanela = PELO, mat = "Fabric",
	})
	local t, c = P.torso, P.cabeca
	enfeite(t, V3(1.9, 2.1, 0.2), CF(0, -0.45, -0.95), 0x9c3525, "Fabric")
	enfeite(t, V3(2.7, 0.55, 2), CF(0, 1.3, 0), 0xe6dcc0, "Fabric")
	enfeite(t, V3(0.6, 1.7, 0.25), CF(-0.7, 0.5, -1.02) * CFrame.Angles(0, 0, 0.1), 0xe6dcc0, "Fabric")
	enfeite(t, V3(0.5, 0.7, 0.24), CF(0.5, 0.2, -0.98), 0xd8b34a, "Fabric")
	for s = -1, 1, 2 do
		enfeite(c, V3(0.55, 2.2, 0.35), CF(s * 0.6, s > 0 and 1.9 or 1.6, 0.1) * CFrame.Angles(s > 0 and 0 or 0.5, 0, -s * 0.12), PELO, "Fabric")
		enfeite(c, V3(0.3, 1.6, 0.1), CF(s * 0.6, s > 0 and 1.85 or 1.5, -0.1) * CFrame.Angles(s > 0 and 0 or 0.5, 0, -s * 0.12), 0xd88aa0)
		enfeite(c, V3(0.55, 0.55, 0.1), CF(s * 0.55, 0.25, -1.02), 0x0a080c)
	end
	local o = enfeite(c, V3(0.2, 0.2, 0.08), CF(-0.55, 0.25, -1.08), 0xff6a2a, "Neon")
	o.Name = "Olho"
	enfeite(c, V3(0.4, 0.25, 0.2), CF(0, -0.08, -1.05), 0xd88aa0)
	enfeite(c, V3(1.5, 0.55, 0.1), CF(0, -0.58, -1.02), 0x0a080c, nil, "Boca")
	for i = -2, 2 do
		enfeite(c, V3(0.2, 0.26, 0.08), CF(i * 0.27, -0.42, -1.07), 0xf0e8d0)
	end
	for _, s in { "D", "E" } do
		enfeite(P["ante" .. s], V3(1, 0.7, 1), CF(0, -0.8, 0), 0xd6d2b8, "Fabric", "Mao")
		enfeite(P["canela" .. s], V3(1.1, 0.5, 1.9), CF(0, -0.5, -0.35), 0xd6d2b8, "Fabric", "Sapato")
	end
	return P.m
end

-- O bebê. Não tem Humanoid: ou está no colo de alguém, ou sentado no chão
function Bonecos.bebe()
	local P = esqueleto({
		nome = "Bebe", base = 1.15, coxa = 0.45, canela = 0.4, torso = V3(0.95, 0.95, 0.7), cabeca = V3(1.05, 1, 1),
		braco = 0.34, bra1 = 0.5, bra2 = 0.45, perna = 0.4, pele = 0xf0c098, cTorso = 0xf2c230, cManga = 0xf2c230, cCalca = 0xf2c230,
	})
	P.h:Destroy()
	P.raiz.Size = V3(1, 1.4, 1)
	P.raiz.CanCollide = false
	P.raiz.CanQuery = false
	P.raiz.Massless = true
	local c = P.cabeca
	enfeite(P.torso, V3(0.55, 0.45, 0.08), CF(0, 0, -0.36), 0xffffff)
	enfeite(c, V3(1.12, 0.3, 1.1), CF(0, 0.42, 0), 0x8a4a20)
	enfeite(c, V3(0.2, 0.4, 0.2), CF(0, 0.7, -0.15) * CFrame.Angles(0.4, 0, 0.3), 0x8a4a20)
	for s = -1, 1, 2 do
		enfeite(c, V3(0.17, 0.22, 0.06), CF(s * 0.25, 0.02, -0.51), 0x16110f)
		enfeite(c, V3(0.2, 0.1, 0.05), CF(s * 0.36, -0.2, -0.51), 0xf09a90)
	end
	enfeite(c, V3(0.32, 0.26, 0.12), CF(0, -0.24, -0.53), 0x4fb4e0, nil, "Chupeta")
	return P.m
end

-- solta as juntas: o boneco cai mole. ligar=false levanta de novo
function Bonecos.mole(m, ligar)
	for _, j in m:GetDescendants() do
		if j:IsA("Motor6D") and j.Name ~= "RootJoint" then
			j.Enabled = not ligar
			local p = j.Part1
			if ligar then
				if not p:FindFirstChild("Mola") then
					local a, b = Instance.new("Attachment"), Instance.new("Attachment")
					a.Name, b.Name = "Mola_" .. j.Name, "Mola"
					a.CFrame, b.CFrame = j.C0, j.C1
					a.Parent, b.Parent = j.Part0, p
					local s = Instance.new("BallSocketConstraint")
					s.Name = "MolaJunta"
					s.Attachment0, s.Attachment1 = a, b
					s.LimitsEnabled = true
					s.UpperAngle = j.Name == "Neck" and 60 or 120
					s.MaxFrictionTorque = 0
					s.Parent = p
				end
			else
				for _, n in { "Mola", "MolaJunta" } do
					local q = p:FindFirstChild(n)
					if q then
						q:Destroy()
					end
				end
				local q = j.Part0:FindFirstChild("Mola_" .. j.Name)
				if q then
					q:Destroy()
				end
			end
			p.CanCollide = ligar
		end
	end
	local t = m:FindFirstChild("Torso")
	if t then
		t.CanCollide = ligar
	end
end
return Bonecos
