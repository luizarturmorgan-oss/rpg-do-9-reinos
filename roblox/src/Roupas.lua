-- As 33 roupas do jogo, refeitas em blocos para o boneco clássico do Roblox
local Boneco = require(script.Parent.Boneco)
local Roupas = {}
local CF, V3, rad, E = CFrame.new, Vector3.new, math.rad, Boneco.escurece
local OURO, ACO = 0xd8a83a, 0xb4bac4

local function kit(m: Model, pasta: Instance)
	local s = m:GetAttribute("Esc") or 1
	local k: any = { chapeu = false }
	k.T, k.C = m:FindFirstChild("Torso"), m:FindFirstChild("Head")
	k.BD, k.BE = m:FindFirstChild("Right Arm"), m:FindFirstChild("Left Arm")
	k.PD, k.PE = m:FindFirstChild("Right Leg"), m:FindFirstChild("Left Leg")
	-- p(membro, tamanho x y z, posição x y z, cor, material, forma, giro x y z)
	function k.p(a, x, y, z, px, py, pz, c, mat, f, rx, ry, rz)
		return Boneco.peca(a, V3(x, y, z), CF(px, py, pz) * CFrame.Angles(rad(rx or 0), rad(ry or 0), rad(rz or 0)), c, mat, f, s, pasta)
	end
	function k.dois(f)
		f(1, k.BD, k.PD)
		f(-1, k.BE, k.PE)
	end
	-- cores básicas; mangas: quanto do braço fica coberto (0 a 1)
	function k.base(tunica, calca, bota, mangas, altBota)
		k.T.Color = Boneco.cor3(tunica)
		k.T.Material = Enum.Material.Fabric
		k.dois(function(_, b, pe)
			pe.Color = Boneco.cor3(calca)
			pe.Material = Enum.Material.Fabric
			local h = altBota or 0.8
			if bota then
				k.p(pe, 1.1, h, 1.1, 0, -1 + h / 2, 0, bota, "Leather")
				k.p(pe, 1.12, 0.3, 0.3, 0, -0.85, -0.6, bota, "Leather")
				k.p(pe, 1.16, 0.16, 1.16, 0, -1 + h, 0, E(bota, 0.75), "Leather")
			end
			local mg = mangas or 1
			if mg > 0 then
				local a = 1.62 * mg
				k.p(b, 1.06, a, 1.06, 0, 1.02 - a / 2, 0, tunica, "Fabric")
			end

		end)
	end
	function k.cinto(c, fiv, y)
		k.p(k.T, 2.1, 0.32, 1.12, 0, y or -0.72, 0, c, "Leather")
		if fiv then
			k.p(k.T, 0.42, 0.4, 0.12, 0, y or -0.72, -0.58, fiv, "Metal")
		end
	end
	function k.luva(c, h, mat)
		k.dois(function(_, b)
			k.p(b, 1.12, h or 0.7, 1.12, 0, -1 + (h or 0.7) / 2, 0, c, mat or "Leather")
		end)
	end
	-- saia ou barra de túnica: abas que acompanham as pernas
	function k.saia(c, comp, barra, mat)
		k.dois(function(_, _, pe)
			k.p(pe, 1.12, comp, 1.14, 0, 1.02 - comp / 2, 0, c, mat or "Fabric")
			if barra then
				k.p(pe, 1.16, 0.18, 1.18, 0, 1.02 - comp + 0.09, 0, barra, mat or "Fabric")
			end

		end)
	end
	-- pano central na frente e atrás
	function k.tabardo(c, larg, comp, barra)
		for _, z in { -0.62, 0.62 } do
			k.p(k.T, larg, 1.7 + comp, 0.1, 0, 0.75 - (1.7 + comp) / 2, z, c, "Fabric")
			if barra then
				k.p(k.T, larg + 0.02, 0.2, 0.12, 0, 0.75 - (1.7 + comp) + 0.1, z, barra, "Fabric")
			end
		end
	end
	function k.peito(c, mat, det)
		k.p(k.T, 2.12, 1.25, 1.16, 0, 0.36, 0, c, mat or "Metal")
		k.p(k.T, 1.7, 0.7, 0.16, 0, 0.45, -0.62, E(c, 1.12), mat or "Metal")
		if det then
			k.p(k.T, 2.16, 0.12, 1.2, 0, -0.27, 0, det, "Metal")
			k.p(k.T, 0.12, 1, 0.1, 0, 0.36, -0.71, det, "Metal")
		end
	end
	function k.ombro(c, n, mat, tam, so)
		k.dois(function(l, b)
			if so and so ~= l then
				return
			end
			for i = 0, (n or 2) - 1 do
				k.p(b, (1.42 - i * 0.1) * (tam or 1), 0.42, (1.36 - i * 0.06) * (tam or 1), l * 0.08, 0.92 - i * 0.34, 0, i % 2 == 0 and c or E(c, 0.86), mat or "Metal")
			end
		end)
	end
	function k.placas(c, mat, det)
		k.dois(function(_, b, pe)
			k.p(b, 1.14, 0.72, 1.14, 0, -0.52, 0, c, mat or "Metal")
			k.p(pe, 1.12, 0.75, 1.12, 0, -0.4, 0, c, mat or "Metal")
			k.p(pe, 0.7, 0.5, 0.3, 0, 0.1, -0.5, E(c, 1.12), mat or "Metal")
			k.p(pe, 1.14, 0.26, 1.3, 0, -0.88, -0.1, E(c, 0.8), mat or "Metal")
			if det then
				k.p(b, 1.17, 0.12, 1.17, 0, -0.16, 0, det, "Metal")
				k.p(pe, 1.15, 0.12, 1.15, 0, -0.02, 0, det, "Metal")
			end
		end)
	end
	function k.capa(c, comp, forro, larg)
		local w = larg or 2.2
		local a = k.p(k.T, w, comp, 0.14, 0, 0.95 - comp / 2, 0.68, c, "Fabric")
		a.Name = "Capa"
		if forro then
			local b = k.p(k.T, w - 0.12, comp - 0.05, 0.06, 0, 0.95 - comp / 2, 0.59, forro, "Fabric")
			b.Name = "Capa"
		end
		k.p(k.T, 2.2, 0.26, 1.24, 0, 0.94, 0.02, E(c, 0.88), "Fabric")
		return a
	end
	-- retalhos na ponta da capa
	function k.trapo(c, comp, larg)
		local w = larg or 2.2
		for i = 0, 3 do
			local h = ({ 0.7, 0.35, 0.85, 0.5 })[i + 1]
			local q = k.p(k.T, w / 4 - 0.04, h, 0.12, -w / 2 + w / 8 + i * w / 4, 0.95 - comp - h / 2, 0.68, c, "Fabric")
			q.Name = "Capa"
		end
	end
	function k.gola(c, alt, mat)
		k.p(k.T, 1.7, alt or 0.4, 1.3, 0, 1.05, 0.02, c, mat or "Fabric")
	end
	function k.capuz(c, mascara)
		k.chapeu = true
		k.p(k.C, 1.42, 0.34, 1.42, 0, 0.56, 0.04, c, "Fabric")
		k.p(k.C, 1.42, 1.25, 0.4, 0, 0, 0.55, c, "Fabric")
		k.p(k.C, 0.22, 1.2, 1.2, 0.66, -0.02, 0.1, c, "Fabric")
		k.p(k.C, 0.22, 1.2, 1.2, -0.66, -0.02, 0.1, c, "Fabric")
		k.p(k.C, 1.2, 0.2, 0.24, 0, 0.45, -0.62, E(c, 0.85), "Fabric")
		k.p(k.T, 2, 0.34, 1.3, 0, 0.98, 0.02, E(c, 0.88), "Fabric")
		if mascara then
			k.p(k.C, 1.28, 0.55, 0.5, 0, -0.34, -0.44, mascara, "Fabric")
		end
	end
	-- chapéu de aba redonda
	function k.aba(c, faixa, larg, alt, mat)
		k.chapeu = true
		k.p(k.C, larg, 0.14, larg, 0, 0.45, 0, c, mat or "Fabric", "c")
		k.p(k.C, 1.4, alt, 1.4, 0, 0.5 + alt / 2, 0, c, mat or "Fabric", "c")
		if faixa then
			k.p(k.C, 1.46, 0.2, 1.46, 0, 0.62, 0, faixa, "Fabric", "c")
		end
	end
	-- chapéu pontudo de mago
	function k.pontudo(c, faixa, estrela)
		k.chapeu = true
		k.p(k.C, 2.7, 0.14, 2.7, 0, 0.42, 0, c, "Fabric", "c", 4)
		local x = { 1.42, 1.14, 0.84, 0.56, 0.3 }
		for i, d in x do
			k.p(k.C, d, 0.5, d, 0, 0.35 + i * 0.4, (i - 1) * (i - 1) * 0.05, i % 2 == 0 and E(c, 0.92) or c, "Fabric", "c", (i - 1) * 7)
		end
		if faixa then
			k.p(k.C, 1.48, 0.24, 1.48, 0, 0.6, 0, faixa, "Fabric", "c")
			k.p(k.C, 0.34, 0.34, 0.1, 0, 0.62, -0.76, estrela or OURO, "Metal")
		end
	end
	-- elmo fechado. est: "fenda", "cruz", "grade"
	function k.elmo(c, est, det, mat)
		k.chapeu = true
		mat = mat or "Metal"
		k.p(k.C, 1.42, 1.1, 1.42, 0, 0.02, 0, c, mat, "c")
		k.p(k.C, 1.3, 0.4, 1.3, 0, 0.62, 0, E(c, 1.06), mat, est == "cruz" and "c" or "e")
		k.p(k.C, 0.95, 0.16, 0.16, 0, 0.12, -0.66, 0x0a0a0e, "SmoothPlastic")
		if est == "cruz" then
			k.p(k.C, 1.06, 0.1, 0.1, 0, 0.26, -0.7, det or OURO, "Metal")
			k.p(k.C, 0.14, 1.05, 0.12, 0, 0, -0.72, det or OURO, "Metal")
		else
			k.p(k.C, 0.9, 0.55, 0.36, 0, -0.26, -0.58, E(c, 1.1), mat, "w", 0, 0, 180)
			for i = -1, 1 do
				k.p(k.C, 0.08, 0.3, 0.1, i * 0.2, -0.3, -0.76, 0x0a0a0e)
			end
			if det then
				k.p(k.C, 1.46, 0.12, 1.46, 0, 0.36, 0, det, "Metal", "c")
			end
		end
	end
	function k.pluma(c, x, tam)
		k.p(k.C, 0.22, 0.9 * tam, 0.45, x, 1.05, 0.2, c, "Fabric", nil, -18, 0, x > 0 and -14 or 14)
		k.p(k.C, 0.2, 0.7 * tam, 0.4, x * 1.15, 1.35 * (0.6 + tam * 0.4), 0.62, E(c, 0.9), "Fabric", nil, -62)
	end
	function k.chifres(c, comp, ab, mat)
		k.dois(function(l)
			k.p(k.C, 0.32, 0.6, 0.32, l * 0.72, 0.55, 0, c, mat, nil, 0, 0, -l * ab)
			k.p(k.C, 0.22, comp, 0.22, l * (0.8 + 0.3 * math.sin(rad(ab))), 0.75 + comp / 2, 0, c, mat, nil, 0, 0, l * 6)
		end)
	end
	function k.coroa(c, ped, chama)
		k.chapeu = true
		k.p(k.C, 1.42, 0.34, 1.42, 0, 0.55, 0, c, chama and "Neon" or "Metal", "c")
		for i = 0, 7 do
			local a = i * math.pi / 4
			k.p(k.C, 0.22, chama and 0.5 + (i % 2) * 0.35 or 0.42, 0.16, math.sin(a) * 0.62, 0.86, math.cos(a) * 0.62, chama and (i % 2 == 0 and 0xffc040 or 0xff6a1a) or c, chama and "Neon" or "Metal", nil, 0, math.deg(a), 0)
		end
		if ped then
			k.p(k.C, 0.24, 0.24, 0.12, 0, 0.56, -0.72, ped, "Neon")
		end
	end
	function k.estrelas(a, c, L)
		for _, q in L do
			k.p(a, 0.16, 0.16, 0.06, q[1], q[2], q[3], c, "Neon", nil, 0, 0, 45)
		end
	end
	function k.costas(c, comp, rz, cabo, x)
		k.p(k.T, 0.3, comp, 0.16, x or 0, 0.1, 0.78, c, "Leather", nil, 0, 0, rz)
		local a = rad(rz)
		k.p(k.T, 0.18, 0.7, 0.18, (x or 0) - math.sin(a) * (comp / 2 + 0.4), 0.1 + math.cos(a) * (comp / 2 + 0.4), 0.78, cabo, "Fabric", nil, 0, 0, rz)
		k.p(k.T, 0.6, 0.12, 0.24, (x or 0) - math.sin(a) * (comp / 2 + 0.06), 0.1 + math.cos(a) * (comp / 2 + 0.06), 0.78, OURO, "Metal", nil, 0, 0, rz)
	end
	return k
end

local function aljava(k, c)
	k.p(k.T, 0.62, 1.9, 0.5, 0.45, 0.25, 0.98, c, "Leather", nil, 0, 0, -22)
	for i = -1, 1 do
		k.p(k.T, 0.08, 0.7, 0.08, 0.86 + i * 0.16, 1.42, 0.98, 0xc8a878, "Wood", nil, 0, 0, -22)
		k.p(k.T, 0.2, 0.3, 0.06, 0.96 + i * 0.16, 1.68, 0.98, i == 0 and 0xf0f0e8 or 0xd8483a, "Fabric", nil, 0, 0, -22)
	end
	k.p(k.T, 0.2, 2.7, 1.16, 0, 0.05, 0, E(c, 0.75), "Leather", nil, 0, 0, 36)
end
local R: any = {}
function R.comum(k)
	k.base(0x5b84b8, 0x5a4634, 0x3e2a1c, 1)
	k.cinto(0x3a2618, OURO)
	k.gola(0xe8dcc0, 0.2)
end
function R.campones(k)
	k.base(0xe6dabc, 0x6a5233, 0x4a3018, 0.6)
	for _, x in { 0.55, -0.55 } do
		k.p(k.T, 0.26, 2.02, 1.1, x, 0, 0, 0x7a4a2a, "Leather")
	end
	k.cinto(0x7a4a2a, 0xb09040)
	k.p(k.T, 0.7, 0.55, 0.1, 0.4, 0.3, -0.56, 0xa87a4a, "Fabric")
	k.aba(0xe0bc62, 0x9a3a2a, 2.8, 0.55)
	k.p(k.C, 0.06, 0.06, 0.8, 0.2, -0.32, -0.95, 0xd8c060)
end
function R.viajante(k)
	k.base(0x6b5238, 0x4a4a44, 0x3a2818, 1, 1)
	k.capa(0x4a5a3c, 3.1, 0x37442c)
	k.capuz(0x4a5a3c)
	k.p(k.T, 1.5, 0.45, 1.36, 0, 0.98, -0.02, 0xb0452e, "Fabric")
	k.p(k.T, 0.42, 1.3, 0.14, 0.45, 0.35, -0.68, 0xb0452e, "Fabric", nil, 0, 0, -5)
	k.p(k.T, 0.26, 2.7, 1.2, 0, 0, 0, 0x3a2618, "Leather", nil, 0, 0, 40)
	k.p(k.T, 0.5, 0.95, 0.95, 1.2, -0.95, 0, 0x7a5230, "Leather")
	k.p(k.T, 0.7, 2.3, 0.7, 0, 0.7, 1.05, 0xc8b48a, "Fabric", "c", 0, 0, 90)
	k.cinto(0x3a2618, 0xb09040)
end
function R.cacador(k)
	k.base(0x4c8a42, 0x5e4c34, 0x4a2f1a, 0.75, 1)
	k.p(k.T, 2.1, 1.3, 1.12, 0, 0.3, 0, 0x6a4a2a, "Leather")
	k.p(k.T, 0.5, 1.2, 0.14, 0, 0.35, -0.55, 0x4c8a42, "Fabric")
	k.saia(0x3f7437, 0.7)
	k.cinto(0x3a2618, OURO)
	k.luva(0x6a4a2a, 0.6)
	k.capa(0x2f5a2e, 2.9)
	aljava(k, 0x6a4326)
	k.aba(0x4a6a34, 0x3a2618, 2.3, 0.6)
	k.pluma(0xd8483a, 0.55, 0.9)
end
local function manto(k, c, barra, comp)
	k.saia(c, comp or 1.75, barra)
	k.dois(function(_, b)
		k.p(b, 1.24, 0.75, 1.3, 0, -0.42, 0.04, c, "Fabric")
		k.p(b, 1.28, 0.14, 1.34, 0, -0.76, 0.04, barra, "Fabric")
	end)
end
function R.arquimago(k)
	k.base(0x5b2fa8, 0x3f1f7a, 0x2a1c40, 1)
	manto(k, 0x5b2fa8, OURO)
	k.tabardo(0x3f1f7a, 0.8, 0.9, OURO)
	k.capa(0x3f1f7a, 3.7, 0x8a5ad8, 2.4)
	k.estrelas(k.T, 0xffe27a, { { 0.6, 0.2, 0.78 }, { -0.5, -0.4, 0.78 }, { 0.2, -1.2, 0.78 }, { -0.7, -1.9, 0.78 }, { 0.7, -2.2, 0.78 } })
	k.ombro(OURO, 1)
	k.cinto(0x2a1c40, OURO)
	k.pontudo(0x5b2fa8, 0x2a1c40, 0xffe27a)
	k.p(k.C, 0.95, 1, 0.34, 0, -0.85, -0.5, 0xf0f0f4, "Fabric")
end
function R.cavaleiro(k)
	k.base(0x3c4554, 0x3c4554, 0x8b97a8, 1)
	k.peito(ACO, "Metal", OURO)
	k.ombro(ACO, 3)
	k.placas(ACO, "Metal", OURO)
	k.saia(0x9aa4b2, 0.62, OURO, "Metal")
	k.cinto(0x5a3a22, OURO)
	k.capa(0xa02c2c, 3.3, 0x7a1e1e)
	k.elmo(ACO, "fenda", OURO)
	k.pluma(0xc83030, 0.001, 1.3)
end
function R.nobre(k)
	k.base(0x24407c, 0xe8e2d2, 0x1c1a20, 1, 1.15)
	k.p(k.T, 0.62, 1.95, 0.12, 0, 0, -0.52, 0xf4efe2, "Fabric")
	for _, x in { 0.42, -0.42 } do
		k.p(k.T, 0.14, 1.9, 0.16, x, 0, -0.54, OURO, "Metal")
	end
	k.saia(0x24407c, 1.05, OURO)
	k.p(k.T, 0.42, 2.6, 1.14, 0, 0, 0, 0xb02a3a, "Fabric", nil, 0, 0, 38)
	k.cinto(0x1c1a20, OURO)
	k.ombro(OURO, 1, "Metal", 0.95)
	k.p(k.T, 0.62, 0.55, 0.24, 0, 0.72, -0.58, 0xffffff, "Fabric")
	k.dois(function(_, b)
		k.p(b, 1.16, 0.3, 1.16, 0, -0.6, 0, 0xf4efe2, "Fabric")
	end)
	k.aba(0x24407c, OURO, 2.5, 0.45)
	k.pluma(0xf4f4f8, -0.6, 1.2)
end
function R.ninja(k)
	k.base(0x24242c, 0x24242c, 0x18181e, 1, 1)
	k.capuz(0x24242c, 0x24242c)
	k.p(k.T, 0.5, 2.6, 1.12, 0, 0, 0, 0x343440, "Fabric", nil, 0, 0, 38)
	k.p(k.T, 0.5, 2.6, 1.14, 0, 0, 0, 0x343440, "Fabric", nil, 0, 0, -38)
	k.cinto(0x8a2028, nil)
	k.p(k.T, 0.3, 1.2, 0.1, 0.7, -1.4, -0.62, 0x8a2028, "Fabric", nil, 0, 0, 6)
	k.luva(0x3a3a46, 0.9, "Fabric")
	k.costas(0x18181e, 2.6, 38, 0x8a2028)
	local c = k.p(k.T, 0.4, 2, 0.1, 0.4, 0.2, 0.75, 0x8a2028, "Fabric", nil, -12, 0, 8)
	c.Name = "Capa"
end
function R.rei(k)
	k.base(0x9c2430, 0x4a1c26, 0x3a2018, 1, 1.1)
	manto(k, 0x9c2430, OURO, 1.5)
	k.tabardo(0x7a1824, 0.9, 0.7, OURO)
	k.capa(0x9c2430, 4, 0xf4f0e8, 2.8)
	k.p(k.T, 2.6, 0.55, 1.55, 0, 0.92, 0.02, 0xf4f0e8, "Fabric")
	for i = 0, 6 do
		k.p(k.T, 0.12, 0.2, 0.06, -1.1 + i * 0.36, 0.9 - (i % 2) * 0.12, -0.79, 0x1c1410)
	end
	local b = k.p(k.T, 2.85, 0.4, 0.22, 0, -2.95, 0.7, 0xf4f0e8, "Fabric")
	b.Name = "Capa"
	k.p(k.T, 1.2, 0.16, 0.12, 0, 0.55, -0.62, OURO, "Metal")
	k.p(k.T, 0.4, 0.4, 0.16, 0, 0.3, -0.64, 0x3a8af0, "Neon", nil, 0, 0, 45)
	k.cinto(0x3a2018, OURO)
	k.coroa(OURO, 0xe03a3a)
end
function R.c_guerreiro(k)
	k.base(0x57402c, 0x37302f, 0x6a4a30, 0.35, 1.1)
	k.peito(0x8c929c, "Metal")
	k.p(k.T, 0.5, 0.1, 0.1, 0.3, 0.5, -0.73, 0x4a4e58, "Metal", nil, 0, 0, 35)
	k.ombro(0x8c929c, 2, "Metal", 1, 1)
	k.luva(0x8c929c, 0.8, "Metal")
	k.cinto(0x4a3020, 0xb09040)
	k.saia(0x57402c, 0.7, nil, "Leather")
	k.p(k.BE, 1.14, 0.3, 1.14, 0, 0.35, 0, 0xc02c2c, "Fabric")
	k.p(k.BE, 0.14, 1, 0.3, -0.62, -0.1, 0.2, 0xc02c2c, "Fabric", nil, 0, 0, -8)
	k.dois(function(_, _, pe)
		k.p(pe, 0.8, 0.55, 0.3, 0, 0.05, -0.48, 0x8c929c, "Metal", "e")
	end)
end
function R.c_mago(k)
	k.base(0xf0e4cc, 0x33272f, 0x2c2020, 1)
	k.p(k.T, 2.08, 1.95, 1.1, 0, 0, 0, 0x33272f, "Fabric")
	k.p(k.T, 0.55, 1.95, 0.1, 0, 0, -0.54, 0xf0e4cc, "Fabric")
	manto(k, 0x7a2440, OURO, 1.4)
	k.p(k.T, 0.5, 0.55, 0.16, 0, 0.72, -0.6, 0x3affa0, "Neon", "e")
	k.cinto(0x4a2f1a, OURO)
	k.p(k.T, 0.5, 0.6, 0.34, 0.8, -0.95, -0.56, 0x6a4326, "Leather")
	k.capa(0x4a1c30, 3, 0x2c1420)
	k.trapo(0x4a1c30, 3)
	k.pontudo(0x33203a, 0x7a2440, 0x3affa0)
end
function R.c_arqueiro(k)
	k.base(0xd8ceb8, 0x454a42, 0x2e2a28, 1, 1.15)
	k.p(k.T, 2.1, 1.75, 1.12, 0, 0.1, 0, 0x6a4c32, "Leather")
	for i = 0, 2 do
		k.p(k.T, 2.13, 0.08, 1.15, 0, 0.6 - i * 0.45, 0, 0x4a3422, "Leather")
	end
	k.ombro(0x6a4c32, 2, "Leather", 1, -1)
	k.gola(0xe0d4bc, 0.5)
	k.cinto(0x3a2618, 0xb09040)
	k.saia(0x5a6048, 0.6)
	k.luva(0x4a3422, 0.75)
	aljava(k, 0x4a3020)
	k.p(k.C, 1.36, 0.2, 1.36, 0, 0.32, 0, 0x4a6a44, "Fabric", "c")
end
function R.n_lua(k)
	k.base(0x20273c, 0x1a1f31, 0x161a28, 1, 1.1)
	k.capuz(0x20273c, 0x161a28)
	k.p(k.C, 0.5, 0.5, 0.08, 0, 0.44, -0.74, 0xdfe8ff, "Neon", "e")
	k.p(k.C, 0.42, 0.42, 0.1, 0.1, 0.5, -0.76, 0x20273c, "Fabric", "e")
	k.costas(0x161a28, 2.7, 36, 0x5a6aa0)
	k.costas(0x161a28, 2.7, -36, 0x5a6aa0)
	k.cinto(0x5a6aa0, 0xb0c0e8)
	k.saia(0x20273c, 0.9, 0x5a6aa0)
	k.dois(function(_, b, pe)
		for i = 0, 2 do
			k.p(pe, 1.13, 0.12, 1.13, 0, -0.1 - i * 0.3, 0, 0x3a4668, "Fabric")
		end
		k.p(b, 1.12, 0.8, 1.12, 0, -0.5, 0, 0x3a4668, "Fabric")
	end)
	for i = 0, 4 do
		k.p(k.T, 0.16, 0.24, 0.12, 0.95 + (i % 2) * 0.08, -0.95 - i * 0.24, -0.45, 0x9aa0b0, "Metal")
	end
end
function R.n_vento(k)
	k.base(0x3c342e, 0x5e5148, 0x5a4430, 0.5, 0.7)
	k.capuz(0xf0e8d8, 0xf0e8d8)
	k.p(k.T, 2.2, 1, 1.24, 0, 0.55, 0, 0xf0e8d8, "Fabric")
	k.tabardo(0xf0e8d8, 0.95, 0.7, 0xc8b890)
	k.capa(0xf0e8d8, 3, nil, 2.3)
	k.trapo(0xe0d6c0, 3, 2.3)
	k.cinto(0x8a5a34, 0x3ab8f0)
	k.dois(function(_, b, pe)
		for i = 0, 3 do
			k.p(pe, 1.1, 0.14, 1.1, 0, 0 - i * 0.24, 0, 0xe0d6c0, "Fabric", nil, 0, 0, 5)
			k.p(b, 1.08, 0.14, 1.08, 0, -0.1 - i * 0.24, 0, 0xe0d6c0, "Fabric", nil, 0, 0, -5)
		end
	end)
	k.costas(0x8a5a34, 2.4, 40, 0x3ab8f0)
end
function R.n_cinza(k)
	k.base(0x2b2824, 0x37312a, 0x2a241e, 1, 1.1)
	k.peito(0x9a6a3a, "Metal", 0x5a3a20)
	k.ombro(0x9a6a3a, 3)
	k.luva(0x9a6a3a, 0.8, "Metal")
	k.saia(0x7a5230, 0.9, 0x5a3a20, "Metal")
	k.capuz(0x2b2824, nil)
	k.p(k.C, 1.16, 1.1, 0.2, 0, -0.05, -0.6, 0xf0e8d4, "Marble")
	k.dois(function(l)
		k.p(k.C, 0.3, 0.1, 0.1, l * 0.26, 0.1, -0.7, 0x0a0a0a, nil, nil, 0, 0, l * 12)
	end)
	k.p(k.C, 0.1, 0.5, 0.1, 0.26, -0.25, -0.71, 0xb02a2a)
	k.p(k.T, 0.75, 3, 0.75, 0, 0.1, 1.05, 0xe8dcb8, "Fabric", "c", 0, 0, 62)
	k.p(k.T, 0.86, 0.4, 0.86, 0, 0.1, 1.05, 0xb02a2a, "Fabric", "c", 0, 0, 62)
	k.cinto(0x3a2618, 0x9a6a3a)
end
function R.exilado(k)
	k.base(0x3c3a38, 0x34302c, 0x4a4440, 1)
	k.peito(0x8a8780, "Metal")
	k.p(k.T, 0.6, 0.08, 0.1, 0.4, 0.55, -0.73, 0x3a3834, nil, nil, 0, 0, 40)
	k.p(k.T, 0.5, 0.08, 0.1, -0.35, 0.2, -0.73, 0x3a3834, nil, nil, 0, 0, -30)
	k.ombro(0x8a8780, 3)
	k.placas(0x7c7a74, "Metal")
	k.saia(0x55524c, 0.8, nil, "Metal")
	k.cinto(0x4a3322, 0x7a5c34)
	k.capa(0x5a2a26, 2.8, 0x3c1c1a)
	k.trapo(0x5a2a26, 2.8)
	k.elmo(0x8a8780, "fenda", 0x55524c)
end
function R.nomade(k)
	k.base(0x8a7a60, 0x5a4632, 0x4a3422, 0.6)
	k.p(k.T, 2.2, 1.1, 1.24, 0, 0.5, 0, 0x2f62a8, "Fabric")
	k.tabardo(0x2f62a8, 1, 0.8, 0xe0b850)
	k.capa(0x2f62a8, 3.2, 0x244a80)
	k.capuz(0x2f62a8, 0x3a74c0)
	k.p(k.C, 1.48, 0.18, 1.48, 0, 0.42, 0.02, 0xe0b850, "Fabric")
	k.cinto(0x6a4326, 0xe0b850)
	k.luva(0x6a4326, 0.7)
	k.p(k.T, 0.4, 0.55, 0.4, -0.9, -1, -0.5, 0x9a6a3a, "Leather", "e")
end
function R.barbaro(k)
	k.T.Color = k.C.Color
	k.base(0x7a5232, 0x4a3424, 0x3e2a1a, 0, 1.1)
	k.T.Color = k.C.Color
	k.p(k.T, 0.42, 2.7, 1.12, 0, 0.05, 0, 0x5a3a22, "Leather", nil, 0, 0, 40)
	k.p(k.T, 2.4, 0.6, 1.4, 0, 0.85, 0.05, 0x8a6a48, "Fabric")
	k.p(k.BD, 1.35, 0.55, 1.35, 0.06, 0.85, 0, 0x8a6a48, "Fabric")
	k.p(k.BE, 1.35, 0.55, 1.35, -0.06, 0.85, 0, 0x8a6a48, "Fabric")
	k.cinto(0x3a2618, 0xe8e0cc)
	k.saia(0x7a5232, 0.95, 0x8a6a48, "Leather")
	k.dois(function(_, b, pe)
		k.p(b, 1.12, 0.6, 1.12, 0, -0.55, 0, 0x5a3a22, "Leather")
		k.p(pe, 1.18, 0.3, 1.18, 0, 0.12, 0, 0x8a6a48, "Fabric")
	end)
	k.p(k.C, 1.36, 0.2, 1.36, 0, 0.26, 0, 0xb02c2c, "Fabric", "c")
	k.p(k.C, 0.16, 0.7, 0.1, 0.2, -0.05, 0.72, 0xb02c2c, "Fabric", nil, 0, 0, 12)
end
function R.ronin(k)
	k.base(0x3a3230, 0x3a3a44, 0x2a2422, 1)
	for i = 0, 3 do
		k.p(k.T, 2.12, 0.34, 1.16, 0, 0.72 - i * 0.4, 0, i % 2 == 0 and 0x4a4a54 or 0x3c3c46, "Metal")
		k.p(k.T, 2.14, 0.06, 1.18, 0, 0.53 - i * 0.4, 0, 0xb02a2a, "Fabric")
	end
	k.ombro(0x4a4a54, 3, "Metal", 1.05)
	k.saia(0x3c3c46, 0.8, 0xb02a2a, "Metal")
	k.luva(0x4a4a54, 0.8, "Metal")
	k.capa(0xc8a860, 2.3, nil, 2.6)
	k.trapo(0xb89850, 2.3, 2.6)
	k.chapeu = true
	for i = 0, 4 do
		k.p(k.C, 3 - i * 0.62, 0.2, 3 - i * 0.62, 0, 0.42 + i * 0.17, 0, i % 2 == 0 and 0xc8a860 or 0xb89850, "Fabric", "c")
	end
	k.costas(0x2a2422, 2.8, 32, 0xb02a2a)
end
function R.astrologo(k)
	k.base(0x2a3058, 0x22264a, 0x3a2c20, 1)
	manto(k, 0x2a3058, OURO)
	k.tabardo(0x1c2044, 0.9, 1, OURO)
	k.capa(0x1c2044, 3.5, 0x3a4a8a, 2.3)
	local L = { { 0.6, 0.3, 0.78 }, { 0.1, -0.2, 0.78 }, { -0.5, -0.1, 0.78 }, { -0.7, -0.9, 0.78 }, { 0.3, -1.3, 0.78 }, { 0.8, -1.9, 0.78 } }
	k.estrelas(k.T, 0xfff0b0, L)
	for i = 1, #L - 1 do
		local a, b = L[i], L[i + 1]
		local dx, dy = b[1] - a[1], b[2] - a[2]
		k.p(k.T, math.sqrt(dx * dx + dy * dy), 0.04, 0.04, (a[1] + b[1]) / 2, (a[2] + b[2]) / 2, 0.77, 0xb8c8ff, "Neon", nil, 0, 0, math.deg(math.atan2(dy, dx)))
	end
	k.cinto(0x3a2c20, OURO)
	k.p(k.T, 0.6, 0.6, 0.12, 0, 0.45, -0.68, OURO, "Metal", "e")
	k.p(k.C, 1.38, 0.24, 1.38, 0, 0.4, 0, OURO, "Metal", "c")
	k.estrelas(k.C, 0xfff0b0, { { 0, 0.42, -0.74 } })
	k.p(k.T, 0.26, 1.2, 0.26, 1.15, -1, 0.1, 0xb08a3a, "Metal", nil, 14)
end
function R.piromante(k)
	k.base(0x3a1418, 0x241014, 0x1c1012, 1)
	manto(k, 0x3a1418, 0xff7a1a)
	k.dois(function(l, b, pe)
		for i = 0, 2 do
			k.p(pe, 0.24, 0.35 + (i % 2) * 0.2, 0.08, -0.36 + i * 0.36, -0.52, -0.6, i % 2 == 0 and 0xff6a1a or 0xffc040, "Neon")
		end
		k.p(b, 0.5, 0.5, 0.5, l * 0.2, 1.15, 0, 0xff7a1a, "Neon", nil, 45, 45)
	end)
	k.peito(0x4a1c1c, "Leather")
	k.p(k.T, 0.5, 0.6, 0.16, 0, 0.45, -0.7, 0xff5a14, "Neon", nil, 0, 0, 45)
	k.cinto(0x1c1012, 0xff9a30)
	k.capa(0x241014, 3, 0xa02a14)
	k.trapo(0xd84a14, 3)
	k.coroa(0xff8a1a, nil, true)
end
function R.criomante(k)
	k.base(0xcfe4f2, 0x5a7a9a, 0x3c546e, 1)
	manto(k, 0xcfe4f2, 0x7ac8f0)
	k.tabardo(0x7aa8cc, 0.8, 0.8, 0xffffff)
	k.p(k.T, 2.5, 0.6, 1.5, 0, 0.92, 0, 0xffffff, "Fabric")
	k.capa(0x8ab8dc, 3.5, 0xe8f4fc)
	k.dois(function(l, b)
		for i = 0, 2 do
			k.p(b, 0.28, 0.9 - i * 0.18, 0.28, l * (0.05 + i * 0.24), 1.25 - i * 0.14, 0, 0xa8e4ff, "Ice", nil, 0, 20 * i, -l * (6 + i * 18))
		end
	end)
	k.cinto(0x3c546e, 0x9ae8ff)
	k.chapeu = true
	k.p(k.C, 1.4, 0.26, 1.4, 0, 0.5, 0, 0xe8f6ff, "Metal", "c")
	for i = -2, 2 do
		k.p(k.C, 0.2, 0.95 - math.abs(i) * 0.2, 0.2, i * 0.28, 0.98, -0.55 + math.abs(i) * 0.1, 0xa8e4ff, "Ice", nil, 0, 0, -i * 9)
	end
end
function R.necromante(k)
	k.base(0x1e1c26, 0x16141c, 0x121016, 1)
	manto(k, 0x1e1c26, 0x4a3a6a)
	k.capuz(0x1e1c26, nil)
	k.capa(0x16141c, 3.2, 0x3a2a5a, 2.4)
	k.trapo(0x16141c, 3.2, 2.4)
	for i = 0, 2 do
		k.p(k.T, 1.5 - i * 0.2, 0.14, 0.14, 0, 0.5 - i * 0.32, -0.58, 0xe8e0cc)
	end
	k.p(k.T, 0.14, 1.1, 0.14, 0, 0.25, -0.6, 0xe8e0cc)
	local function caveira(a, x, y, z, s)
		k.p(a, 0.7 * s, 0.65 * s, 0.7 * s, x, y, z, 0xe8e0cc, nil, "e")
		k.p(a, 0.42 * s, 0.3 * s, 0.4 * s, x, y - 0.34 * s, z - 0.1 * s, 0xe8e0cc)
		for _, l in { 1, -1 } do
			k.p(a, 0.15 * s, 0.17 * s, 0.1, x + l * 0.15 * s, y, z - 0.33 * s, 0x8aff6a, "Neon")
		end
	end
	k.dois(function(l, b)
		caveira(b, l * 0.08, 1.12, 0, 1.1)
	end)
	caveira(k.T, 0, -0.72, -0.66, 0.7)
	k.p(k.T, 2.1, 0.24, 1.12, 0, -0.72, 0, 0x4a3a6a, "Fabric")
end
function R.druida(k)
	k.base(0x6a5233, 0x4a3a24, 0x3a2a18, 0.7)
	k.peito(0x6a4a2c, "Wood")
	local V = { 0x4a8a3a, 0x5aa044, 0x3a7030 }
	k.dois(function(l, b, pe)
		for i = 0, 3 do
			k.p(b, 0.6, 0.14, 0.85, l * (0.1 + (i % 2) * 0.3), 1.1 - i * 0.16, (i - 1.5) * 0.3, V[i % 3 + 1], "LeafyGrass", nil, 12 * i, 30 * i, -l * 24)
		end
		for i = 0, 2 do
			k.p(pe, 0.42, 0.9, 0.12, -0.34 + i * 0.34, 0.5, -0.56, V[i % 3 + 1], "LeafyGrass", nil, 6, 0, (i - 1) * 6)
			k.p(pe, 0.42, 0.9, 0.12, -0.34 + i * 0.34, 0.5, 0.56, V[(i + 1) % 3 + 1], "LeafyGrass", nil, -6)
		end
	end)
	k.cinto(0x4a3018, 0x8ad84a)
	k.capa(0x3a6a34, 3, 0x2c5028)
	k.trapo(0x4a8a3a, 3)
	k.p(k.C, 1.42, 0.3, 1.42, 0, 0.46, 0, 0x4a8a3a, "LeafyGrass", "c")
	k.dois(function(l)
		k.p(k.C, 0.2, 1.1, 0.2, l * 0.62, 1, 0, 0xc8a878, "Wood", nil, 0, 0, -l * 28)
		k.p(k.C, 0.16, 0.7, 0.16, l * 1.05, 1.55, 0, 0xc8a878, "Wood", nil, 0, 0, l * 16)
		k.p(k.C, 0.16, 0.6, 0.16, l * 1.12, 1.15, 0, 0xc8a878, "Wood", nil, 0, 0, -l * 68)
	end)
end
function R.clerigo(k)
	k.base(0xf4f1e8, 0xe0dac8, 0xc9a24a, 1)
	manto(k, 0xf4f1e8, OURO)
	k.tabardo(0xffffff, 0.9, 1, OURO)
	k.p(k.T, 0.16, 0.9, 0.1, 0, 0.1, -0.69, OURO, "Metal")
	k.p(k.T, 0.6, 0.16, 0.1, 0, 0.28, -0.69, OURO, "Metal")
	k.capa(0xf4f1e8, 3.6, 0xf0d890)
	k.p(k.T, 1.1, 1.1, 0.1, 0, -0.4, 0.78, 0xffd860, "Neon", "e")
	for i = 0, 7 do
		local a = i * math.pi / 4
		k.p(k.T, 0.14, 0.5, 0.08, math.sin(a) * 0.85, -0.4 + math.cos(a) * 0.85, 0.78, OURO, "Metal", nil, 0, 0, -math.deg(a))
	end
	k.ombro(OURO, 1)
	k.cinto(OURO, 0xffffff)
	k.chapeu = true
	k.p(k.C, 1.3, 0.9, 0.9, 0, 0.9, 0, 0xffffff, "Fabric")
	k.p(k.C, 0.92, 0.42, 0.92, 0, 1.35, 0, 0xffffff, "Fabric", nil, 0, 0, 45)
	k.p(k.C, 1.38, 0.24, 1, 0, 0.56, 0, OURO, "Metal")
	k.p(k.C, 0.12, 0.6, 0.1, 0, 1, -0.5, OURO, "Metal")
end
function R.magobatalha(k)
	k.base(0x24304a, 0x2a2c38, 0x2e2420, 1, 1.1)
	k.saia(0x24304a, 1.5, 0x6a7a9a)
	k.peito(0x3a4660, "Leather")
	k.ombro(0x98a4b4, 3, "Metal", 1.1, -1)
	k.luva(0x98a4b4, 0.85, "Metal")
	local az = 0x4ad0ff
	k.p(k.T, 0.12, 0.9, 0.08, 0, 0.35, -0.72, az, "Neon")
	k.p(k.T, 0.5, 0.12, 0.08, 0, 0.55, -0.72, az, "Neon", nil, 0, 0, 30)
	k.p(k.T, 0.5, 0.12, 0.08, 0, 0.2, -0.72, az, "Neon", nil, 0, 0, -30)
	k.dois(function(l, b, pe)
		k.p(b, 0.08, 0.6, 0.12, l * 0.58, -0.5, 0, az, "Neon")
		k.p(pe, 0.12, 0.8, 0.08, l * 0.2, 0.3, -0.6, az, "Neon")
	end)
	k.gola(0x24304a, 0.6)
	k.cinto(0x2e2420, az)
	k.p(k.C, 1.36, 0.2, 1.36, 0, 0.32, 0, 0x98a4b4, "Metal", "c")
	k.p(k.C, 0.24, 0.24, 0.1, 0, 0.34, -0.68, az, "Neon", nil, 0, 0, 45)
end
function R.templario(k)
	k.base(0x7a828e, 0x6a727e, 0x4a4e58, 1)
	k.placas(0x9aa2ae, "Metal")
	k.p(k.T, 2.1, 2.02, 1.12, 0, 0, 0, 0xf0ece0, "Fabric")
	k.tabardo(0xf0ece0, 1.7, 0.9)
	k.p(k.T, 0.32, 1.5, 0.1, 0, 0.05, -0.7, 0xc02828, "Fabric")
	k.p(k.T, 1.2, 0.32, 0.1, 0, 0.3, -0.7, 0xc02828, "Fabric")
	k.ombro(0x9aa2ae, 1)
	k.cinto(0x5a3a22, 0xb09040)
	k.capa(0xf0ece0, 3.4, 0xd8d2c2)
	local c = k.p(k.T, 0.3, 1.4, 0.06, 0, -0.5, 0.78, 0xc02828, "Fabric")
	c.Name = "Capa"
	c = k.p(k.T, 1.1, 0.3, 0.06, 0, -0.3, 0.78, 0xc02828, "Fabric")
	c.Name = "Capa"
	k.elmo(0xa4acb8, "cruz", 0xd8a83a)
end
function R.gotico(k)
	local A = 0xc4ccd8
	k.base(0x3e4452, 0x3a404c, 0x7c8696, 1)
	k.peito(A, "Metal")
	for i = -2, 2 do
		k.p(k.T, 0.07, 0.9, 0.08, i * 0.26, 0.38, -0.72, 0x7c8696, "Metal", nil, 0, 0, -i * 10)
	end
	k.ombro(A, 3, "Metal", 1.08)
	k.placas(A, "Metal")
	k.saia(A, 0.75, 0x7c8696, "Metal")
	k.dois(function(l, b, pe)
		k.p(b, 0.2, 0.75, 0.2, l * 0.6, 1.3, 0, A, "Metal", nil, 0, 0, -l * 30)
		k.p(b, 0.2, 0.2, 0.7, l * 0.1, -0.1, 0.75, A, "Metal", nil, 25)
		k.p(pe, 0.3, 0.2, 0.75, 0, -0.9, -0.85, A, "Metal")
	end)
	k.cinto(0x3a2618, A)
	k.elmo(A, "fenda")
	k.p(k.C, 0.14, 0.45, 1.3, 0, 0.86, 0.05, A, "Metal")
end
function R.negro(k)
	local A = 0x24242e
	k.base(0x1a1a22, 0x16161c, 0x202028, 1)
	k.peito(A, "Metal", 0x6a1a24)
	k.ombro(A, 3, "Metal", 1.12)
	k.placas(A, "Metal")
	k.saia(A, 0.85, 0x6a1a24, "Metal")
	k.dois(function(l, b)
		for i = 0, 2 do
			k.p(b, 0.2, 0.7, 0.2, l * (0.1 + i * 0.26), 1.32 - i * 0.12, 0, 0x3a3a46, "Metal", nil, 0, 0, -l * (5 + i * 20))
		end
	end)
	k.cinto(0x100e12, 0xb02a2a)
	k.capa(0x14121a, 3.6, 0x5a141c, 2.4)
	k.trapo(0x14121a, 3.6, 2.4)
	k.elmo(A, "fenda")
	k.chifres(0x3a3a46, 1.1, 48, "Metal")
	k.dois(function(l)
		k.p(k.C, 0.26, 0.12, 0.1, l * 0.24, 0.12, -0.72, 0xff2a2a, "Neon", nil, 0, 0, l * 12)
	end)
end
function R.draconico(k)
	local A, B = 0xa82c20, 0x7a1c16
	k.base(0x5a1a18, 0x3a1614, 0x4a1c18, 1)
	for i = 0, 3 do
		for j = -2, 2 do
			k.p(k.T, 0.44, 0.5, 0.14, j * 0.42 + (i % 2) * 0.1, 0.72 - i * 0.4, -0.56, (i + j) % 2 == 0 and A or B, "Metal", nil, 10)
		end
	end
	k.p(k.T, 2.12, 1.5, 1.02, 0, 0.2, 0.05, B, "Metal")
	k.ombro(A, 3, "Metal", 1.08)
	k.placas(A, "Metal", 0xe0a840)
	k.saia(B, 0.8, 0xe0a840, "Metal")
	k.cinto(0x3a1614, 0xe0a840)
	for i = 0, 2 do
		k.p(k.T, 0.18, 0.55, 0.55, 0, 0.7 - i * 0.6, 0.7, 0xe0a840, "Metal", "w")
	end
	k.chapeu = true
	k.p(k.C, 1.44, 1.05, 1.44, 0, 0.12, 0.04, A, "Metal", "c")
	k.p(k.C, 1.05, 0.4, 0.95, 0, 0.22, -0.95, A, "Metal")
	k.p(k.C, 0.85, 0.2, 0.7, 0, -0.42, -0.85, B, "Metal")
	k.dois(function(l)
		k.p(k.C, 0.12, 0.26, 0.12, l * 0.38, -0.05, -1.3, 0xf4ecd8)
		k.p(k.C, 0.22, 0.14, 0.1, l * 0.42, 0.42, -1.0, 0xffd040, "Neon")
		k.p(k.C, 0.24, 1.15, 0.24, l * 0.5, 0.75, 0.55, 0xe8d8b0, nil, nil, 50)
	end)
end
function R.norte(k)
	local A = 0x8aa4c0
	k.base(0x3c5470, 0x3a4454, 0x4a3a2c, 1, 1)
	k.peito(A, "Metal", 0xd8e8f8)
	k.placas(A, "Metal")
	k.saia(0x3c5470, 1, 0xe8f0f8)
	k.p(k.T, 2.7, 0.7, 1.6, 0, 0.92, 0.05, 0x9a9aa4, "Fabric")
	k.p(k.BD, 0.8, 0.6, 0.95, 0.1, 1.25, -0.1, 0x9a9aa4, "Fabric")
	k.p(k.BD, 0.42, 0.36, 0.5, 0.1, 1.16, -0.75, 0xb8b8c0, "Fabric")
	k.p(k.BD, 0.16, 0.14, 0.12, 0.1, 1.26, -1.02, 0x1c1c22)
	for _, x in { 0.32, -0.14 } do
		k.p(k.BD, 0.2, 0.32, 0.14, x, 1.66, 0, 0x8a8a94, "Fabric")
	end
	k.capa(0x8a8a94, 3.1, 0x3c5470, 2.4)
	k.cinto(0x4a3a2c, 0xd8e8f8)
	k.chapeu = true
	k.p(k.C, 1.42, 0.5, 1.42, 0, 0.45, 0, A, "Metal", "c")
	k.p(k.C, 1.3, 0.55, 1.3, 0, 0.72, 0, A, "Metal", "e")
	k.p(k.C, 1.48, 0.16, 1.48, 0, 0.28, 0, 0xd8e8f8, "Metal", "c")
	k.p(k.C, 0.16, 0.55, 0.12, 0, 0.05, -0.68, 0xd8e8f8, "Metal")
	k.chifres(0xe8dcc0, 0.8, 58)
end
function R.torneio(k)
	local AZ, AM = 0x2a56b8, 0xf0c030
	k.base(0x8a96a8, 0x7a8698, 0x98a4b4, 1)
	k.placas(ACO, "Metal", AM)
	k.p(k.T, 1.06, 2.02, 1.12, 0.52, 0, 0, AZ, "Fabric")
	k.p(k.T, 1.06, 2.02, 1.12, -0.52, 0, 0, AM, "Fabric")
	k.p(k.PD, 1.14, 1, 1.16, 0, 0.5, 0, AM, "Fabric")
	k.p(k.PE, 1.14, 1, 1.16, 0, 0.5, 0, AZ, "Fabric")
	k.p(k.T, 0.95, 0.95, 0.12, 0, 0.3, -0.6, 0xd87a1a, "Fabric", "e")
	k.p(k.T, 0.6, 0.6, 0.16, 0, 0.3, -0.64, 0xffd860, "Fabric", "e")
	k.dois(function(l)
		k.p(k.T, 0.1, 0.12, 0.08, l * 0.12, 0.4, -0.74, 0x241408)
	end)
	k.p(k.T, 0.16, 0.12, 0.08, 0, 0.24, -0.74, 0x241408)
	k.ombro(ACO, 2)
	k.p(k.BD, 1.3, 0.2, 1.3, 0, 1.12, 0, AZ, "Metal")
	k.p(k.BE, 1.3, 0.2, 1.3, 0, 1.12, 0, AM, "Metal")
	k.cinto(0x5a3a22, AM)
	k.capa(AZ, 3.1, AM)
	k.elmo(ACO, "fenda", AM)
	k.pluma(AZ, 0.22, 1.2)
	k.pluma(AM, -0.22, 1.2)
end
function R.paladino(k)
	local A = 0xeef1f8
	k.base(0xe6e9f0, 0x3a4258, 0xc9a24a, 1)
	k.peito(A, "Metal", OURO)
	k.p(k.T, 0.5, 0.5, 0.16, 0, 0.4, -0.74, 0xffe27a, "Neon", nil, 0, 0, 45)
	k.ombro(A, 3, "Metal", 1.12)
	k.dois(function(l, b)
		k.p(b, 1.62, 0.12, 1.56, l * 0.08, 0.74, 0, OURO, "Metal")
		k.p(k.C, 0.12, 0.7, 0.75, l * 0.78, 0.5, 0.15, OURO, "Metal", "w", 0, 180, -l * 10)
	end)
	k.placas(A, "Metal", OURO)
	k.saia(A, 0.7, OURO, "Metal")
	k.tabardo(0x2a56b8, 0.75, 1, OURO)
	k.cinto(0x5a3a22, OURO)
	k.capa(0xffffff, 3.7, 0x2a56b8, 2.4)
	k.elmo(A, "fenda", OURO)
	k.pluma(0xffffff, 0.001, 1.2)
end
Roupas.R = R

-- veste um boneco. o = {roupa, raca, pele, cabelo, corte}
function Roupas.veste(m: Model, o)
	local velho = m:FindFirstChild("Roupa")
	if velho then
		velho:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "Roupa"
	f.Parent = m
	local pele = o.pele or 0xe8b48c
	for _, n in { "Head", "Right Arm", "Left Arm", "Torso", "Right Leg", "Left Leg" } do
		local p = m:FindFirstChild(n) :: any
		if p then
			p.Color = Boneco.cor3(pele)
			p.Material = Enum.Material.SmoothPlastic
		end
	end
	local k = kit(m, f)
	local g = R[o.roupa] or R.comum
	g(k)
	if o.raca then
		Boneco.raca(m, o.raca, pele, f)
	end
	if not k.chapeu then
		Boneco.cabelo(m, o.cabelo, o.corte, f)
	end
	return f
end
return Roupas
