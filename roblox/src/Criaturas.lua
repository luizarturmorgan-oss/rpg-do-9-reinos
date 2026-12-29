-- Corpos dos bichos e chefes que não são gente
local Boneco = require(script.Parent.Boneco)
local Armas = require(script.Parent.Armas)
local Criaturas = {}
local CF, V3, rad, E = CFrame.new, Vector3.new, math.rad, Boneco.escurece

-- devolve modelo, altura do quadril, altura da placa
function Criaturas.monta(d, extra: number?)
	local s = (d.esc or 1) * (extra or 1)
	if d.c == "humano" then
		local olhoProprio = d.r == "esquel" or d.r == "lobiso" or d.r == "malgroth"
		local m = Boneco.novo({ esc = s, pele = d.pele, nome = d.n, rosto = not olhoProprio })
		local f = Instance.new("Folder")
		f.Name = "Roupa"
		f.Parent = m
		Boneco.raca(m, d.r, d.pele, f)
		if d.arma then
			Armas.empunha(m, d.arma)
		end
		return m, nil, 2.6 * s
	end
	local m = Instance.new("Model")
	m.Name = d.n
	local raiz = Instance.new("Part")
	raiz.Name = "HumanoidRootPart"
	raiz.Size = V3(2, 2, 2) * s
	raiz.Transparency = 1
	raiz.CanCollide = true
	raiz.CFrame = CF()
	raiz.Parent = m
	m.PrimaryPart = raiz
	m:SetAttribute("Rig", d.c)
	m:SetAttribute("Esc", s)
	local function p(a, x, y, z, px, py, pz, c, mat: string?, f: string?, rx: number?, ry: number?, rz: number?)
		return Boneco.peca(a, V3(x, y, z), CF(px, py, pz) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0)), c, mat, f, s, m)
	end
	-- osso: peça invisível presa por uma junta que a animação mexe
	local function osso(nome, a, x, y, z)
		local o = Instance.new("Part")
		o.Name = nome
		o.Size = V3(0.2, 0.2, 0.2)
		o.Transparency = 1
		o.CanCollide, o.CanTouch, o.CanQuery, o.Massless = false, false, false, true
		local c0 = CF(V3(x, y, z) * s)
		o.CFrame = a.CFrame * c0
		o.Parent = m
		Boneco.junta(nome, a, o, c0, CF())
		return o
	end
	local function dois(f)
		f(1)
		f(-1)
	end
	local c1, c2 = d.cor or 0x888888, d.cor2 or 0xcccccc
	local quadril, placa = 1, 3
	if d.c == "slime" then
		local b = osso("Corpo", raiz, 0, -1, 0)
		p(b, 2.8, 2.2, 2.8, 0, 1.05, 0, c1, "Glass", "e").Transparency = 0.25
		p(b, 1.5, 1.2, 1.5, 0, 0.85, 0, E(c1, 0.75), "SmoothPlastic", "e")
		dois(function(l)
			p(b, 0.4, 0.5, 0.2, l * 0.45, 1.3, -1.2, 0xffffff, nil, "e")
			p(b, 0.2, 0.28, 0.12, l * 0.42, 1.28, -1.31, 0x101010, nil, "e")
		end)
		p(b, 0.6, 0.12, 0.1, 0, 0.85, -1.34, 0x2a4a18)
		quadril, placa = 0, 2
	elseif d.c == "quad" then
		local b = osso("Corpo", raiz, 0, 0.1, 0)
		p(b, 1.6, 1.5, 3.2, 0, 0.1, 0, c1, "Fabric")
		p(b, 1.75, 1.3, 1.3, 0, 0.3, -0.9, E(c1, 0.9), "Fabric")
		local h = osso("Cabeca", b, 0, 0.7, -1.6)
		p(h, 1.2, 1.15, 1.2, 0, 0.2, -0.4, c1, "Fabric")
		dois(function(l)
			p(h, 0.18, 0.16, 0.1, l * 0.32, 0.42, -1.02, d.fogo and 0xffb02a or 0xffe04a, "Neon")
		end)
		if d.presa and s > 1.5 then
			-- mamute: tromba e presas
			for i = 0, 3 do
				p(h, 0.5 - i * 0.07, 0.62, 0.5 - i * 0.07, 0, -0.3 - i * 0.48, -1.15 - i * 0.06, c1, "Fabric")
			end
			dois(function(l)
				p(h, 0.24, 0.24, 1, l * 0.5, -0.5, -1.3, 0xf4ecd8, nil, nil, -12)
				p(h, 0.2, 0.2, 0.8, l * 0.5, -0.22, -2.05, 0xf4ecd8, nil, nil, 34)
				p(h, 0.12, 0.95, 0.8, l * 0.72, 0.1, -0.1, E(c1, 0.85), "Fabric")
			end)
			p(b, 1.85, 0.7, 2.6, 0, -0.75, 0, c2, "Fabric")
		elseif d.asa and not d.chifre then
			p(h, 0.5, 0.42, 0.75, 0, 0.1, -1.25, 0xe8b040)
			p(h, 0.3, 0.26, 0.3, 0, -0.1, -1.6, 0xc89030)
			p(h, 1.3, 0.6, 1, 0, 0.6, -0.1, c2, "Fabric")
			p(b, 1.8, 1.1, 1, 0, 0.55, -1.3, c2, "Fabric")
		else
			p(h, 0.72, 0.55, 0.85, 0, -0.08, -1.3, d.presa and E(c1, 1.2) or c1, "Fabric")
			p(h, 0.3, 0.2, 0.14, 0, 0.1, -1.76, 0x141010)
			dois(function(l)
				p(h, 0.3, 0.6, 0.24, l * 0.4, 0.95, -0.25, E(c1, 0.8), "Fabric", "w", 0, l * 90)
				if d.presa then
					p(h, 0.12, 0.42, 0.12, l * 0.36, 0.05, -1.55, 0xf4ecd8, nil, nil, 0, 0, l * 14)
				end
			end)
			p(b, 0.4, 0.5, 2.6, 0, 1, 0, c2, d.fogo and "Neon" or "Fabric")
		end
		if d.chifre then
			dois(function(l)
				p(h, 0.22, 0.22, 1.1, l * 0.4, 0.85, 0.25, 0x2a1c18, nil, nil, 24)
			end)
		end
		if d.asa then
			dois(function(l)
				local a = osso(l == 1 and "AsaD" or "AsaE", b, l * 0.7, 0.8, -0.3)
				p(a, 1.5, 0.16, 1.9, l * 0.75, 0.1, 0, d.asa)
				p(a, 1.5, 0.12, 1.6, l * 2.1, 0.15, 0.25, E(d.asa, 1.2))
				p(a, 1, 0.1, 1.1, l * 3.1, 0.2, 0.5, d.asa)
			end)
		end
		local r = osso("Rabo", b, 0, 0.5, 1.6)
		p(r, 0.35, 0.35, 1.4, 0, -0.15, 0.6, d.fogo and c2 or E(c1, 0.9), d.fogo and "Neon" or "Fabric", nil, 18)
		for i, q in { { 0.55, -1.1 }, { -0.55, -1.1 }, { 0.55, 1.2 }, { -0.55, 1.2 } } do
			local o = osso("Pata" .. i, b, q[1], -0.45, q[2])
			p(o, 0.5, 1.5, 0.55, 0, -0.65, 0, E(c1, 0.88), "Fabric")
			p(o, 0.56, 0.3, 0.7, 0, -1.4, -0.08, d.presa and 0x241812 or E(c1, 0.6))
		end
		quadril, placa = 0.9 * s, 2.6 * s
	elseif d.c == "aranha" then
		local b = osso("Corpo", raiz, 0, -0.2, 0)
		if d.garra then
			p(b, 3.2, 1.1, 2.2, 0, 0.1, 0, c1, nil, "e")
			dois(function(l)
				p(b, 0.14, 0.7, 0.14, l * 0.4, 0.8, -0.9, c1)
				p(b, 0.34, 0.34, 0.34, l * 0.4, 1.2, -0.9, 0xffffff, nil, "e")
				p(b, 0.18, 0.18, 0.12, l * 0.4, 1.2, -1.06, 0x101010)
				local g = osso(l == 1 and "GarraD" or "GarraE", b, l * 1.4, 0, -1)
				p(g, 0.4, 0.4, 0.9, l * 0.2, 0, -0.3, c1)
				p(g, 0.95, 0.75, 1, l * 0.25, 0.1, -1, c1, nil, "e")
				p(g, 0.24, 0.24, 0.8, l * 0.5, 0.2, -1.6, c2, nil, nil, 0, -l * 14)
				p(g, 0.24, 0.24, 0.8, l * 0.02, 0.2, -1.6, c2, nil, nil, 0, l * 14)
			end)
		else
			p(b, 2, 1.7, 2.3, 0, 0.45, 1.3, c1, "Fabric", "e")
			p(b, 1.4, 1.1, 1.5, 0, 0.15, -0.3, E(c1, 0.85), "Fabric", "e")
			p(b, 0.9, 0.3, 1.2, 0, 1.2, 1.3, c2, nil, "e")
			for i = 0, 3 do
				p(b, 0.2, 0.2, 0.12, -0.33 + i * 0.22, 0.4 - math.abs(i - 1.5) * 0.08, -1.02, c2, "Neon")
			end
			dois(function(l)
				p(b, 0.16, 0.5, 0.16, l * 0.24, -0.35, -1.05, 0xf4ecd8, nil, nil, 12)
			end)
		end
		if d.cauda then
			for i = 0, 4 do
				local g = i * 0.52
				p(b, 0.6 - i * 0.06, 0.6 - i * 0.06, 0.7, 0, 1 + math.sin(g) * 1.8, 2 - (1 - math.cos(g)) * 1.7 + 0.4, c1)
			end
			p(b, 0.3, 0.7, 0.3, 0, 2.6, -0.6, c2, "Neon", nil, 35)
		end
		for i = 0, 7 do
			local l = i < 4 and 1 or -1
			local j = i % 4
			local o = osso("Pata" .. (i + 1), b, l * 0.6, 0.1, -0.75 + j * 0.5)
			local gy = l * (26 - j * 18)
			local g = CFrame.Angles(0, rad(gy), 0)
			local function q(x, y, tx, ty, rz)
				local v = g * V3(l * x, y, 0)
				local pp = Boneco.peca(o, V3(tx, ty, 0.24), CF(v) * g * CFrame.Angles(0, 0, rad(l * rz)), E(c1, 0.75), nil, nil, s, m)
				return pp
			end
			q(0.75, 0.45, 1.5, 0.24, 30)
			q(1.75, -0.1, 1.9, 0.2, -52)
		end
		quadril, placa = 0.1 * s, 2.4 * s
	elseif d.c == "cobra" then
		local a, z = raiz, 1.2
		for i = 1, 6 do
			local o = osso("Seg" .. i, a, 0, i == 1 and -0.45 or 0, i == 1 and z or 0.85)
			local w = 1.2 - i * 0.14
			p(o, w, w * 0.9, 1, 0, 0, 0, i % 2 == 0 and c1 or E(c1, 0.85), nil, "e").Size = V3(w, w * 0.9, 1.3) * s
			a = o
		end
		local b = osso("Corpo", raiz, 0, -0.4, 0.6)
		p(b, 1.1, 1.9, 1, 0, 0.7, -0.5, c1, nil, "e", 18)
		p(b, 0.7, 1.7, 0.3, 0, 0.7, -0.95, c2, nil, "e", 18)
		local h = osso("Cabeca", b, 0, 1.6, -0.75)
		p(h, 2, 1.5, 0.35, 0, -0.1, 0.25, E(c1, 0.9), nil, "e")
		p(h, 1.05, 0.7, 1.4, 0, 0.15, -0.4, c1, nil, "e")
		dois(function(l)
			p(h, 0.18, 0.18, 0.12, l * 0.32, 0.36, -0.88, 0xffe04a, "Neon")
			p(h, 0.1, 0.36, 0.1, l * 0.2, -0.2, -0.95, 0xffffff)
		end)
		p(h, 0.08, 0.04, 0.6, 0, -0.02, -1.3, 0xd83a4a)
		quadril, placa = 0, 3 * s
	elseif d.c == "golem" then
		local b = osso("Corpo", raiz, 0, 0.2, 0)
		local L = d.luz or 0x4ac8ff
		p(b, 3, 2.2, 1.9, 0, 0.8, 0, c1, "Slate")
		p(b, 1.9, 1, 1.5, 0, -0.6, 0, E(c1, 0.85), "Slate")
		p(b, 0.8, 0.8, 0.3, 0, 0.8, -0.95, L, "Neon", nil, 0, 0, 45)
		p(b, 0.16, 1, 0.1, 0.9, 1, -0.96, L, "Neon", nil, 0, 0, 24)
		p(b, 0.16, 0.8, 0.1, -0.85, 0.6, -0.96, L, "Neon", nil, 0, 0, -30)
		local h = osso("Cabeca", b, 0, 2, -0.2)
		p(h, 1.2, 1, 1.1, 0, 0.35, 0, E(c1, 1.08), "Slate")
		dois(function(l)
			p(h, 0.24, 0.16, 0.1, l * 0.28, 0.4, -0.57, L, "Neon")
			local o = osso(l == 1 and "BracoD" or "BracoE", b, l * 1.85, 1.4, 0)
			p(o, 1.3, 1.2, 1.4, l * 0.1, 0.1, 0, E(c1, 1.08), "Slate")
			p(o, 0.8, 1.6, 0.9, l * 0.2, -1.1, 0, c1, "Slate")
			p(o, 1.3, 1.2, 1.4, l * 0.2, -2.2, -0.1, E(c1, 0.9), "Slate")
			p(o, 0.6, 0.12, 0.1, l * 0.2, -2.1, -0.81, L, "Neon")
			local q = osso(l == 1 and "Pata1" or "Pata2", b, l * 0.65, -1, 0)
			p(q, 1, 1.3, 1.1, 0, -0.55, 0, E(c1, 0.85), "Slate")
			p(q, 1.2, 0.5, 1.5, 0, -1.25, -0.15, E(c1, 0.75), "Slate")
		end)
		quadril, placa = 1.3 * s, 4 * s
	elseif d.c == "ent" then
		local b = osso("Corpo", raiz, 0, 0.3, 0)
		p(b, 2.1, 3.4, 1.8, 0, 1, 0, 0x5a4028, "Wood")
		p(b, 1.6, 0.9, 0.3, 0, 1.9, -0.95, 0x4a3420, "Wood")
		dois(function(l)
			p(b, 0.4, 0.26, 0.12, l * 0.42, 1.9, -1.12, 0x9aff6a, "Neon")
		end)
		p(b, 1, 0.2, 0.12, 0, 1.2, -0.94, 0x1c120a)
		p(b, 1, 1.2, 0.4, 0, 0.6, -0.95, 0x4a8a3a, "LeafyGrass")
		for i = 0, 6 do
			local g = i * 0.9
			p(b, 2, 1.6, 2, math.sin(g) * 1.15, 3.4 + (i % 3) * 0.5, math.cos(g) * 1.1, ({ 0x3f7a34, 0x4e8f3e, 0x336a2c })[i % 3 + 1], "LeafyGrass", "e")
		end
		dois(function(l)
			local o = osso(l == 1 and "BracoD" or "BracoE", b, l * 1.2, 2, 0)
			p(o, 0.7, 2.2, 0.7, l * 0.35, -0.9, 0, 0x5a4028, "Wood", nil, 0, 0, l * 14)
			p(o, 0.85, 1.6, 0.85, l * 0.7, -2.4, -0.1, 0x4a3420, "Wood")
			for i = -1, 1 do
				p(o, 0.2, 0.7, 0.2, l * 0.7 + i * 0.28, -3.4, -0.1, 0x4a3420, "Wood", nil, 0, 0, i * 14)
			end
			local q = osso(l == 1 and "Pata1" or "Pata2", b, l * 0.6, -0.7, 0)
			p(q, 0.85, 1.7, 0.9, 0, -0.7, 0, 0x5a4028, "Wood")
			p(q, 1.3, 0.4, 1.5, 0, -1.5, -0.1, 0x4a3420, "Wood")
		end)
		quadril, placa = 1.1 * s, 5.4 * s
	elseif d.c == "cogu" then
		local b = osso("Corpo", raiz, 0, -1, 0)
		p(b, 1.5, 2, 1.4, 0, 1, 0, 0xf0e4c8, nil, "e")
		p(b, 3, 1.5, 3, 0, 2.3, 0, 0xc83a34, nil, "e")
		for i = 0, 5 do
			local g = i * 1.05
			p(b, 0.5, 0.5, 0.5, math.sin(g) * 1.05, 2.62, math.cos(g) * 1.05, 0xfff4e0, nil, "e")
		end
		p(b, 0.6, 0.4, 0.6, 0, 2.98, 0, 0xfff4e0, nil, "e")
		dois(function(l)
			p(b, 0.2, 0.3, 0.12, l * 0.3, 1.35, -0.68, 0x141010)
			p(b, 0.6, 0.4, 0.7, l * 0.4, 0.05, -0.1, 0xd8c8a0, nil, "e")
		end)
		quadril, placa = 0, 3
	elseif d.c == "mimico" then
		local b = osso("Corpo", raiz, 0, -1, 0)
		p(b, 2.8, 1.4, 1.9, 0, 0.8, 0, 0x7a4e2a, "WoodPlanks")
		p(b, 2.6, 0.1, 1.7, 0, 1.5, 0, 0x3a0a10)
		for _, x in { -1.1, 1.1 } do
			p(b, 0.3, 1.46, 1.96, x, 0.8, 0, 0xc89a3a, "Metal")
		end
		p(b, 0.9, 0.16, 1.7, 0, 1.55, -0.9, 0xd8485a)
		for i = -3, 3 do
			p(b, 0.24, 0.42, 0.2, i * 0.36, 1.6, -0.86, 0xf8f4e4)
		end
		local h = osso("Cabeca", b, 0, 1.55, 0.9)
		p(h, 2.8, 0.7, 1.9, 0, 0.5, -0.9, 0x7a4e2a, "WoodPlanks", nil, 0)
		p(h, 0.5, 0.6, 0.2, 0, 0.4, -1.92, 0xc89a3a, "Metal")
		for i = -3, 3 do
			p(h, 0.24, 0.4, 0.2, i * 0.36, 0, -1.74, 0xf8f4e4)
		end
		dois(function(l)
			p(h, 0.4, 0.3, 0.12, l * 0.7, 0.6, -1.88, 0xffd02a, "Neon")
		end)
		quadril, placa = 0, 3
	elseif d.c == "elem" then
		local b = osso("Corpo", raiz, 0, 0.6, 0)
		for i = 0, 4 do
			local w = 0.7 + i * 0.5
			local q = p(b, w, 0.7, w, math.sin(i * 1.4) * 0.16, -1.9 + i * 0.68, math.cos(i * 1.4) * 0.16, i % 2 == 0 and c1 or 0xffffff, "Glass", "c")
			q.Transparency = 0.35
		end
		p(b, 1.1, 1.1, 1.1, 0, 1.9, 0, c1, "Neon", "e")
		dois(function(l)
			p(b, 0.2, 0.26, 0.1, l * 0.24, 1.95, -0.54, 0x2a4a8a)
			p(b, 0.7, 0.7, 0.7, l * 1.7, 0.6, -0.4, 0xd8cfa8, "Slate")
		end)
		quadril, placa = 0.6, 3.6
	elseif d.c == "morcego" or d.c == "medusa" then
		local b = osso("Corpo", raiz, 0, 1.4, 0)
		if d.c == "morcego" then
			p(b, 1.1, 1.1, 1.1, 0, 0, 0, 0x3a2c40, "Fabric", "e")
			dois(function(l)
				p(b, 0.36, 0.75, 0.2, l * 0.32, 0.7, 0, 0x4a3a52, "Fabric", "w", 0, l * 90)
				p(b, 0.16, 0.16, 0.1, l * 0.2, 0.12, -0.52, 0xff3a3a, "Neon")
				p(b, 0.08, 0.2, 0.08, l * 0.12, -0.26, -0.5, 0xffffff)
				local a = osso(l == 1 and "AsaD" or "AsaE", b, l * 0.45, 0.1, 0)
				p(a, 1.4, 0.1, 1.1, l * 0.7, 0, 0, 0x2a2030)
				p(a, 1.2, 0.08, 0.8, l * 1.9, 0, 0.15, 0x3a2c40)
			end)
		else
			p(b, 2, 1.4, 2, 0, 0.2, 0, 0x9a7af0, "Glass", "e").Transparency = 0.3
			p(b, 1, 0.7, 1, 0, 0.1, 0, 0xe0d0ff, "Neon", "e")
			for i = 0, 5 do
				local g = i * 1.047
				local a = osso("Pata" .. (i + 1), b, math.sin(g) * 0.6, -0.2, math.cos(g) * 0.6)
				p(a, 0.14, 1.7, 0.14, 0, -0.85, 0, 0xc8b0ff, "Neon")
			end
		end
		quadril, placa = 1, 3
	elseif d.c == "dragao" then
		local b = osso("Corpo", raiz, 0, 1.5, 0)
		p(b, 4, 3.4, 7, 0, 0, 0, c1)
		p(b, 3, 0.6, 6.4, 0, -1.6, 0, c2)
		for i = 0, 5 do
			p(b, 0.4, 1, 0.9, 0, 2, -2.6 + i * 1.1, E(c1, 0.6), nil, "w", 0, 180)
		end
		local pe = osso("Pescoco", b, 0, 0.8, -3.2)
		p(pe, 2, 2, 2.4, 0, 0.6, -0.9, c1, nil, nil, 34)
		p(pe, 1.7, 1.7, 2.2, 0, 2, -2.3, c1, nil, nil, 34)
		local h = osso("Cabeca", pe, 0, 3, -3.3)
		p(h, 2.1, 1.7, 2.2, 0, 0, -0.5, c1)
		p(h, 1.5, 0.75, 2, 0, 0.05, -2.4, E(c1, 1.1))
		local q = osso("Queixo", h, 0, -0.5, -0.9)
		p(q, 1.4, 0.4, 2.2, 0, -0.15, -1.2, E(c1, 0.85))
		dois(function(l)
			p(h, 0.4, 0.3, 0.2, l * 0.7, 0.4, -1.62, 0xffd02a, "Neon")
			p(h, 0.4, 0.4, 1.9, l * 0.7, 1.1, 0.9, 0xe8dcc0, nil, nil, 26)
			for i = 0, 2 do
				p(h, 0.18, 0.4, 0.18, l * 0.55, -0.4, -3.2 + i * 0.6, 0xffffff)
			end
			local a = osso(l == 1 and "AsaD" or "AsaE", b, l * 1.8, 1.4, -1.2)
			p(a, 4, 0.5, 0.6, l * 2, 0.2, -0.6, E(c1, 0.8))
			p(a, 4, 0.16, 4, l * 2, 0.1, 1.4, d.asa)
			p(a, 3.6, 0.4, 0.5, l * 5.6, 0.3, -0.3, E(c1, 0.8), nil, nil, 0, -l * 8)
			p(a, 3.6, 0.14, 3.4, l * 5.6, 0.2, 1.5, E(d.asa, 1.15))
			p(a, 2.2, 0.12, 2.2, l * 8.2, 0.3, 1.6, d.asa)
		end)
		local a = b
		for i = 1, 5 do
			local o = osso("Seg" .. i, a, 0, i == 1 and -0.2 or 0, i == 1 and 3.6 or 1.7)
			local w = 2.4 - i * 0.38
			p(o, w, w, 2, 0, 0, 0.6, i % 2 == 0 and c1 or E(c1, 0.9))
			a = o
		end
		p(a, 1.6, 0.3, 1.4, 0, 0, 2, E(c1, 0.6), nil, nil, 0, 45)
		for i, v in { { 1.5, -2 }, { -1.5, -2 }, { 1.5, 2 }, { -1.5, 2 } } do
			local o = osso("Pata" .. i, b, v[1], -0.9, v[2])
			p(o, 1.3, 2.4, 1.5, 0, -0.7, 0, E(c1, 0.92))
			p(o, 1.5, 0.7, 2, 0, -2, -0.3, E(c1, 0.8))
			for j = -1, 1 do
				p(o, 0.26, 0.3, 0.5, j * 0.45, -2.2, -1.4, 0xf4ecd8)
			end
		end
		raiz.Size = V3(4, 3, 6) * s
		quadril, placa = 0.3 * s, 7.5 * s
	end
	return m, quadril, placa
end
return Criaturas
