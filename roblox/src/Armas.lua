-- Modelos das armas em blocos. O cabo fica no zero e a lâmina sobe em +Y
local Boneco = require(script.Parent.Boneco)
local Dados = require(script.Parent.Dados)
local Armas = {}
local CF, V3, rad = CFrame.new, Vector3.new, math.rad
local ACO, FE, OU, MAD, COU = 0xd4dae4, 0x5c6270, 0xe0b040, 0x7a4e2a, 0x4a2e1c

function Armas.modelo(id: string, alvo: BasePart, s: number, pasta: Instance)
	local a = Dados.ARMAS[id]
	local k, b = a.k or id, a.nv == 2
	local function p(x, y, z, px, py, pz, c, mat: string?, f: string?, rx: number?, ry: number?, rz: number?)
		return Boneco.peca(alvo, V3(x, y, z), CF(px, py, pz) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0)), c, mat, f, s, pasta)
	end
	local function cabo(h, c, pomo)
		p(0.26, h, 0.26, 0, 0, 0, c or COU, "Leather", "c")
		p(0.36, 0.3, 0.36, 0, -h / 2 - 0.1, 0, pomo or FE, "Metal", "e")
	end
	local function lamina(larg, comp, y, c, fio, mat: string?)
		p(0.16, comp, larg, 0, y + comp / 2, 0, c, mat or "Metal")
		p(0.06, comp - 0.05, larg + 0.16, 0, y + comp / 2, 0, fio or 0xf4f8ff, "Metal")
		p(0.15, larg * 0.72, larg * 0.72, 0, y + comp, 0, c, mat or "Metal", nil, 45)
	end
	local function haste(de, ate, c, d: number?)
		p(d or 0.24, ate - de, d or 0.24, 0, (ate + de) / 2, 0, c or MAD, "Wood", "c")
		p(0.34, 0.24, 0.34, 0, de, 0, b and OU or FE, "Metal", "c")
	end
	-- lâmina curva feita de pedaços
	local function curva(y, comp, larg, arco, n, c, sinal: number?, z0: number?)
		local seg, ang, cy, cz = comp / n, 0, y, z0 or 0
		for i = 1, n do
			ang += arco / n
			local ny, nz = cy + math.cos(rad(ang)) * seg, cz + math.sin(rad(ang)) * seg * (sinal or -1)
			local w = larg * (1 - (i / n) ^ 3 * 0.65)
			p(0.13, seg * 1.12, w, 0, (cy + ny) / 2, (cz + nz) / 2, c, "Metal", nil, ang * (sinal or -1))
			p(0.05, seg * 1.12, w + 0.14, 0, (cy + ny) / 2, (cz + nz) / 2, 0xf4f8ff, "Metal", nil, ang * (sinal or -1))
			cy, cz = ny, nz
		end
		return cy, cz
	end
	if k == "espada" or k == "espadaGrande" then
		local g = k == "espadaGrande"
		cabo(g and 1.1 or 0.8, COU, OU)
		p(0.3, 0.24, g and 1.7 or 1.3, 0, g and 0.62 or 0.5, 0, OU, "Metal")
		lamina(g and 0.62 or 0.46, g and 3.7 or 2.9, g and 0.7 or 0.58, ACO)
		p(0.2, g and 2.8 or 2, 0.12, 0, g and 2.2 or 1.7, 0, 0x8a94a4, "Metal")
		if a.bau then
			for i = 0, 4 do
				p(0.24, 0.3, 0.16, 0, 1.2 + i * 0.6, 0, 0x6ae0ff, "Neon", nil, i % 2 == 0 and 40 or -40)
			end
		end
	elseif k == "adaga" then
		cabo(0.7, COU, FE)
		p(0.24, 0.18, 0.8, 0, 0.42, 0, FE, "Metal")
		lamina(0.36, a.bau and 1.6 or 1.3, 0.5, a.bau and 0x4a3a66 or ACO, a.bau and 0xb07aff or nil)
	elseif k == "cajado" then
		p(0.24, 5, 0.24, 0, 0.9, 0, MAD, "Wood", "c")
		for i = 0, 2 do
			p(0.16, 0.95, 0.16, math.sin(i * 2.094) * 0.3, 3.7, math.cos(i * 2.094) * 0.3, 0x5a3418, "Wood")
		end
		local o = p(0.7, 0.7, 0.7, 0, 3.95, 0, b and 0xc88aff or 0x6ab8ff, "Neon", "e")
		o.Name = "Orbe"
		if b then
			for i = 0, 4 do
				p(0.16, 0.9, 0.2, math.sin(i * 1.257) * 0.72, 3.95 + math.cos(i * 1.257) * 0.72, 0, 0xffd860, "Neon", nil, 0, 0, -i * 72)
			end
		end
	elseif k == "arco" then
		p(0.24, 0.9, 0.3, 0, 0, 0, COU, "Leather")
		for _, l in { 1, -1 } do
			p(0.18, 1.3, 0.26, 0, l * 1, 0.14, MAD, "Wood", nil, l * 14)
			p(0.16, 1.1, 0.2, 0, l * 2.05, 0.5, MAD, "Wood", nil, l * 28)
			p(0.2, 0.2, 0.26, 0, l * 2.55, 0.76, OU, "Metal")
		end
		p(0.04, 5.1, 0.04, 0, 0, 0.8, b and 0x9affc0 or 0xf4f0e0, b and "Neon" or nil)
	elseif k == "garras" then
		p(1.14, 0.75, 1.14, 0, -0.05, 0, b and 0x3a3440 or COU, "Leather")
		p(1.2, 0.3, 0.5, 0, 0.35, -0.25, FE, "Metal")
		for i = -1, 1 do
			for j = 0, 2 do
				p(0.1, 0.72, 0.26 - j * 0.06, i * 0.34, 0.75 + j * 0.6, -0.25 - j * j * 0.07, b and 0xb8d0e8 or ACO, "Metal", nil, -j * 11)
			end
		end
		if b then
			p(0.3, 0.3, 0.12, 0, 0.35, -0.52, 0x6ad0ff, "Neon", nil, 0, 0, 45)
		end
	elseif k == "estoque" then
		cabo(0.8, b and 0x2a2a6a or COU, b and OU or FE)
		p(0.6, 0.2, 0.9, 0, 0.5, 0, b and OU or FE, "Metal", "e")
		p(0.1, 1, 0.1, 0, 0.05, 0.42, b and OU or FE, "Metal", nil, 14)
		p(0.14, 3.4, 0.18, 0, 2.2, 0, ACO, "Metal")
		p(0.08, 0.6, 0.1, 0, 4.1, 0, 0xffffff, "Metal")
	elseif k == "curva" then
		cabo(0.8, b and 0x8a1c24 or COU, b and OU or FE)
		p(0.24, 0.2, 1.1, 0, 0.5, 0, b and OU or FE, "Metal")
		curva(0.55, 3.3, 0.62, 58, 6, b and 0xf0d890 or ACO)
	elseif k == "katana" then
		cabo(1.2, b and 0xa82438 or 0x24242c, b and OU or FE)
		p(0.7, 0.12, 0.7, 0, 0.68, 0, b and 0xf0a0b8 or OU, "Metal", "c")
		curva(0.7, 3.7, 0.36, 20, 5, b and 0xfae4ec or ACO)
	elseif k == "gemeas" then
		p(0.28, 1.9, 0.28, 0, 0, 0, b and 0x3a6a6a or COU, "Leather", "c")
		p(0.4, 0.3, 0.4, 0, 0.95, 0, FE, "Metal", "e")
		p(0.4, 0.3, 0.4, 0, -0.95, 0, FE, "Metal", "e")
		curva(1, 2.3, 0.5, 40, 5, b and 0xb0f0f0 or ACO)
		local g, ang, cy, cz = 2.3 / 5, 0, -1, 0
		for i = 1, 5 do
			ang += 8
			local ny, nz = cy - math.cos(rad(ang)) * g, cz + math.sin(rad(ang)) * g
			local w = 0.5 * (1 - (i / 5) ^ 3 * 0.65)
			p(0.13, g * 1.12, w, 0, (cy + ny) / 2, (cz + nz) / 2, b and 0xb0f0f0 or ACO, "Metal", nil, -ang)
			p(0.05, g * 1.12, w + 0.14, 0, (cy + ny) / 2, (cz + nz) / 2, 0xf4f8ff, "Metal", nil, -ang)
			cy, cz = ny, nz
		end
	elseif k == "lanca" then
		haste(-2.6, 3.4, b and 0x2a4a8a or MAD)
		p(0.16, 1.1, 0.5, 0, 3.8, 0, b and OU or FE, "Metal")
		p(0.12, 0.75, 0.75, 0, 4.3, 0, ACO, "Metal", nil, 45)
		p(0.1, 0.9, 0.26, 0, 4.8, 0, 0xf4f8ff, "Metal")
		if b then
			p(0.08, 0.9, 0.5, 0, 2.95, 0.3, 0x3a6ad8, "Fabric")
		end
	elseif k == "mangual" then
		haste(-0.6, 2, b and 0x6a2a1a or MAD, 0.3)
		p(0.4, 0.3, 0.4, 0, 2, 0, b and OU or FE, "Metal", "e")
		for i = 0, 3 do
			p(0.14, 0.3, 0.24, 0, 2.3 + i * 0.26, -0.08 * i, FE, "Metal", nil, 0, i * 90)
		end
		p(1, 1, 1, 0, 3.7, -0.35, b and OU or 0x7a808e, "Metal", "e")
		for i = 0, 5 do
			local g = i * math.pi / 3
			p(0.18, 0.45, 0.18, math.sin(g) * 0.55, 3.7, -0.35 + math.cos(g) * 0.55, ACO, "Metal", nil, math.cos(g) * 90, 0, -math.sin(g) * 90)
		end
		p(0.18, 0.45, 0.18, 0, 4.3, -0.35, ACO, "Metal")
	elseif k == "alabarda" then
		haste(-2.4, 3.6, b and 0x7a1c24 or MAD)
		p(0.14, 1.3, 0.75, 0, 3.2, -0.55, ACO, "Metal")
		p(0.06, 1.6, 0.3, 0, 3.2, -0.95, 0xf4f8ff, "Metal")
		p(0.14, 0.3, 0.8, 0, 3.3, 0.5, FE, "Metal")
		p(0.12, 1.2, 0.3, 0, 4.2, 0, ACO, "Metal")
		if b then
			p(0.08, 0.9, 0.6, 0, 2.3, 0.35, 0xd8a83a, "Fabric")
		end
	elseif k == "foice" then
		haste(-2.4, 3.6, b and 0x2a2036 or MAD)
		p(0.3, 0.6, 0.4, 0, 3.5, 0, b and 0x9a6ad8 or FE, "Metal")
		local cy, cz, ang = 3.75, -0.1, 62
		for i = 1, 6 do
			ang += 13
			local ny, nz = cy + math.cos(rad(ang)) * 0.62, cz - math.sin(rad(ang)) * 0.62
			local w = 0.62 * (1 - (i / 6) ^ 2 * 0.7)
			p(0.12, 0.72, w, 0, (cy + ny) / 2, (cz + nz) / 2, b and 0x8a6ac8 or ACO, "Metal", nil, -ang)
			p(0.05, 0.72, w + 0.14, 0, (cy + ny) / 2, (cz + nz) / 2, b and 0xe0c8ff or 0xf4f8ff, "Metal", nil, -ang)
			cy, cz = ny, nz
		end
	elseif k == "machadao" then
		haste(-1.4, 3.1, b and 0x4a3018 or MAD, 0.3)
		local L = b and { -1, 1 } or { -1 }
		for _, l in L do
			p(0.2, 1.2, 0.7, 0, 2.6, l * 0.5, b and 0x8ab89a or ACO, "Metal")
			p(0.16, 1.75, 0.45, 0, 2.6, l * 0.98, b and 0x8ab89a or ACO, "Metal")
			p(0.06, 2.1, 0.28, 0, 2.6, l * 1.24, 0xf4f8ff, "Metal")
		end
		p(0.42, 0.7, 0.42, 0, 2.6, 0, b and 0x3a8a4a or FE, "Metal")
		p(0.14, 0.6, 0.14, 0, 3.3, 0, ACO, "Metal")
	elseif k == "marreta" then
		haste(-1.4, 2.9, b and 0x4a3a2a or MAD, 0.3)
		p(1.05, 1.1, 2, 0, 2.9, 0, b and 0x5a6a9a or 0x8a8f9a, b and "Slate" or "Metal")
		p(1.2, 1.25, 0.35, 0, 2.9, -0.95, b and OU or FE, "Metal")
		p(1.2, 1.25, 0.35, 0, 2.9, 0.95, b and OU or FE, "Metal")
		if b then
			p(1.08, 0.2, 1.4, 0, 2.9, 0, 0x6ad8ff, "Neon")
		end
	elseif k == "colossal" then
		cabo(1.6, COU, b and 0x3a4a6a or FE)
		p(0.42, 0.34, 2.2, 0, 0.95, 0, b and 0x3a4a6a or FE, "Metal")
		p(0.34, 5, 1.25, 0, 3.6, 0, b and 0x7a8aa4 or 0xa8b0bc, "Metal")
		p(0.12, 5, 1.5, 0, 3.6, 0, 0xe8eef8, "Metal")
		p(0.32, 0.9, 0.9, 0, 6.1, 0, b and 0x7a8aa4 or 0xa8b0bc, "Metal", nil, 45)
		if b then
			for i = 0, 3 do
				p(0.38, 0.5, 0.14, 0, 2 + i * 0.9, 0, 0xff7a2a, "Neon", nil, i % 2 == 0 and 35 or -35)
			end
		end
	end
end

-- põe a arma na mão direita. O punho gira numa junta própria, para as animações
function Armas.empunha(m: Model, id: string?)
	local velho = m:FindFirstChild("Arma")
	if velho then
		velho:Destroy()
	end
	m:SetAttribute("Arma", id or "")
	if not id or not Dados.ARMAS[id] or id == "maos" then
		return
	end
	local s = m:GetAttribute("Esc") or 1
	local function mao(nome, membro)
		local braco = m:FindFirstChild(membro) :: any
		if not braco then
			return
		end
		local f = m:FindFirstChild("Arma") or Instance.new("Folder")
		f.Name = "Arma"
		f.Parent = m
		local c = Instance.new("Part")
		c.Name = nome
		c.Size = V3(0.2, 0.2, 0.2) * s
		c.Transparency = 1
		c.CanCollide, c.CanTouch, c.CanQuery, c.Massless = false, false, false, true
		c.CFrame = braco.CFrame * CF(0, -1 * s, 0) * CFrame.Angles(rad(-90), 0, 0)
		local j = Instance.new("Motor6D")
		j.Name = "Punho"
		j.Part0, j.Part1 = braco, c
		j.C0 = CF(0, -1 * s, 0) * CFrame.Angles(rad(-90), 0, 0)
		j.Parent = c
		c.Parent = f
		Armas.modelo(id :: string, c, s, f)
		-- rastro da lâmina, aceso só na hora do golpe
		local w = Dados.ARMAS[id :: string]
		if nome == "Cabo" and not w.tiro then
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			local k = math.min(7, math.max(2.6, (w.al or 7) - 4.4)) * s
			a0.Position, a1.Position = V3(0, k * 0.35, 0), V3(0, k, 0)
			a0.Parent, a1.Parent = c, c
			local r = Instance.new("Trail")
			r.Name = "Rastro"
			r.Attachment0, r.Attachment1 = a0, a1
			r.Enabled = false
			r.Lifetime = 0.16
			r.LightEmission = 0.7
			r.Color = ColorSequence.new(Color3.fromRGB(255, 244, 214))
			r.Transparency = NumberSequence.new(0.45, 1)
			r.Parent = c
		end
	end
	mao("Cabo", Dados.ARMAS[id].g == "arco" and "Left Arm" or "Right Arm")
	if Dados.ARMAS[id].k == "garras" then
		mao("Cabo2", "Left Arm")
	end
end
return Armas
