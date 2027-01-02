-- A mansão inteira, feita de peças. É montada uma vez e fica salva no arquivo, dá para mexer nela no Studio.
-- Frente da casa = +Z. Térreo no y 0, andar de cima no y 15.
local Casa = {}
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local function cor3(c)
	return Color3.fromRGB(math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256)
end
Casa.cor3 = cor3
local BRANCO, MADEIRA, ESCURA = 0xd9dce6, 0x7a4526, 0x3d2218
local pai: Instance

local function peca(tam, cf, cor, mat, nome, classe)
	local p = Instance.new(classe or "Part")
	p.Name = nome or "Peca"
	p.Anchored = true
	p.Size = tam
	p.CFrame = cf
	p.Color = cor3(cor)
	p.Material = (Enum.Material :: any)[mat or "SmoothPlastic"]
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = pai
	return p
end
-- bloco apoiado no y dado (x,z no centro)
local function b(x, y, z, sx, sy, sz, cor, mat, nome)
	return peca(V3(sx, sy, sz), CF(x, y + sy / 2, z), cor, mat, nome)
end
local function grupo(nome, f)
	local antes = pai
	local m = Instance.new("Model")
	m.Name = nome
	m.Parent = antes
	pai = m
	f(m)
	pai = antes
	return m
end
local function fantasma(p)
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

-- parede ao longo de um eixo, com duas caras pintadas e buracos {centro, largura, de baixo, de cima}
local function parede(eixo, fixo, de, ate, y0, h, furos, corA, corB)
	table.sort(furos, function(p, q)
		return p[1] < q[1]
	end)
	local function trecho(a, c, y1, y2)
		if c - a < 0.02 or y2 - y1 < 0.02 then
			return
		end
		for lado = -1, 1, 2 do
			local cor = lado < 0 and corA or corB
			local function faixa(q1, q2, k, grosso)
				q1, q2 = math.max(q1, y1), math.min(q2, y2)
				if q2 - q1 < 0.02 then
					return
				end
				local off = fixo + lado * grosso / 2
				if eixo == "x" then
					peca(V3(c - a, q2 - q1, grosso), CF((a + c) / 2, y0 + (q1 + q2) / 2, off), k, nil, "Parede")
				else
					peca(V3(grosso, q2 - q1, c - a), CF(off, y0 + (q1 + q2) / 2, (a + c) / 2), k, nil, "Parede")
				end
			end
			faixa(0, 0.7, BRANCO, 0.62)
			faixa(0.7, 4, cor[1], 0.5)
			faixa(4, 4.35, BRANCO, 0.65)
			faixa(4.35, h, cor[2], 0.5)
		end
	end
	local x = de
	for _, f in furos do
		trecho(x, f[1] - f[2] / 2, 0, h)
		trecho(f[1] - f[2] / 2, f[1] + f[2] / 2, 0, f[3])
		trecho(f[1] - f[2] / 2, f[1] + f[2] / 2, f[4], h)
		x = f[1] + f[2] / 2
		-- moldura branca
		local meio = (f[3] + f[4]) / 2
		local function mold(c, y, larg, alt)
			local p
			if eixo == "x" then
				p = peca(V3(larg, alt, 1.5), CF(c, y0 + y, fixo), BRANCO, nil, "Moldura")
			else
				p = peca(V3(1.5, alt, larg), CF(fixo, y0 + y, c), BRANCO, nil, "Moldura")
			end
			fantasma(p)
		end
		mold(f[1] - f[2] / 2 - 0.2, meio, 0.8, f[4] - f[3])
		mold(f[1] + f[2] / 2 + 0.2, meio, 0.8, f[4] - f[3])
		mold(f[1], f[4] + 0.35, f[2] + 2, 0.9)
		if f[3] > 1 then
			mold(f[1], f[3] - 0.2, f[2] + 1.6, 0.5)
		end
	end
	trecho(x, ate, 0, h)
end

local function piso(x0, x1, z0, z1, y, cores, tipo)
	if tipo == "xadrez" then
		local nx, nz = math.floor((x1 - x0) / 4 + 0.5), math.floor((z1 - z0) / 4 + 0.5)
		local sx, sz = (x1 - x0) / nx, (z1 - z0) / nz
		for i = 1, nx do
			for j = 1, nz do
				peca(V3(sx, 1, sz), CF(x0 + (i - 0.5) * sx, y - 0.5, z0 + (j - 0.5) * sz), cores[(i + j) % 2 + 1], nil, "Piso")
			end
		end
	else
		local n = math.max(1, math.floor((x1 - x0) / 4 + 0.5))
		local sx = (x1 - x0) / n
		for i = 1, n do
			peca(V3(sx, 1, z1 - z0), CF(x0 + (i - 0.5) * sx, y - 0.5, (z0 + z1) / 2), cores[i % #cores + 1], nil, "Piso")
		end
	end
end
local function tapete(x, z, sx, sz, y, c1, c2)
	for i, q in { { 0, c1 }, { 1.2, c2 }, { 2, c1 } } do
		fantasma(peca(V3(sx - q[1] * 2, 0.06, sz - q[1] * 2), CF(x, y + 0.02 + i * 0.03, z), q[2], "Fabric", "Tapete"))
	end
end

-- porta de quarto: a "Folha" gira, o resto vai preso nela
local function porta(nome, x, y, z, larg, alt, giro, cor, mao)
	grupo(nome, function(m)
		local f = peca(V3(larg, alt, 0.5), CF(x, y + alt / 2, z) * CFrame.Angles(0, rad(giro), 0), cor or 0xe4e2dc, nil, "Folha")
		m.PrimaryPart = f
		local function preso(tam, onde, c, mat)
			local p = fantasma(peca(tam, f.CFrame * onde, c, mat, "Enfeite"))
			p.Anchored = false
			p.Massless = true
			local w = Instance.new("Weld")
			w.Part0 = f
			w.Part1 = p
			w.C0 = onde
			w.Parent = p
		end
		local clara = cor and 0x8e1a1a or 0xcfc8b4
		preso(V3(larg * 0.72, alt * 0.38, 0.62), CF(0, alt * 0.22, 0), clara)
		preso(V3(larg * 0.72, alt * 0.3, 0.62), CF(0, -alt * 0.24, 0), clara)
		local lado = (mao or 1) * (larg / 2 - 0.7)
		preso(V3(0.3, 0.5, 0.9), CF(lado, -0.4, 0), 0xc9982f, "Metal")
		preso(V3(1, 0.25, 0.3), CF(lado - (mao or 1) * 0.4, -0.4, 0.5), 0xc9982f, "Metal")
		preso(V3(1, 0.25, 0.3), CF(lado - (mao or 1) * 0.4, -0.4, -0.5), 0xc9982f, "Metal")
		local pm = Instance.new("PathfindingModifier")
		pm.PassThrough = true
		pm.Parent = f
	end)
end
-- janela de guilhotina; o servidor levanta o "Vidro" quando ela abre
local function janela(x, y, z, larg, alt, giro)
	grupo("Janela", function(m)
		local base = CF(x, y, z) * CFrame.Angles(0, rad(giro), 0)
		local barra = peca(V3(larg, alt, 0.3), base, 0xffffff, nil, "Barra")
		barra.Transparency = 1
		barra.CanQuery = false
		m.PrimaryPart = barra
		local function vidro(nome, dy, dz)
			local v = fantasma(peca(V3(larg, alt / 2, 0.15), base * CF(0, dy, dz), 0x8fb4ff, "Glass", nome))
			v.Transparency = 0.6
			for _, q in { { V3(larg, 0.3, 0.3), CF(0, alt / 4 - 0.15, 0) }, { V3(larg, 0.3, 0.3), CF(0, -alt / 4 + 0.15, 0) }, { V3(0.3, alt / 2, 0.3), CF(0, 0, 0) } } do
				local p = fantasma(peca(q[1], v.CFrame * q[2], BRANCO, nil, "Enfeite"))
				p.Anchored = false
				p.Massless = true
				local w = Instance.new("Weld")
				w.Part0 = v
				w.Part1 = p
				w.C0 = q[2]
				w.Parent = p
			end
		end
		vidro("Fixo", alt / 4, 0.1)
		vidro("Vidro", -alt / 4, -0.1)
	end)
end
local function ponto(nome, x, y, z)
	local p = fantasma(b(x, y, z, 1, 1, 1, 0xffffff, nil, nome))
	p.Transparency = 1
	return p
end
-- luminária de teto: "Lampada" apaga e acende junto com a energia
local function lampada(x, y, z, alcance, forca, cor)
	fantasma(b(x, y - 0.35, z, 2.6, 0.35, 2.6, 0x4a4a55))
	local l = fantasma(b(x, y - 0.8, z, 2.1, 0.5, 2.1, 0xfff0cc, "Neon", "Lampada"))
	local p = Instance.new("PointLight")
	p.Range = alcance or 26
	p.Brightness = forca or 0.9
	p.Color = cor3(cor or 0xffd9a0)
	p.Shadows = true
	p.Parent = l
end
-- guarda-roupa onde dá para se esconder. a frente é o lado -Z da peça girada
local function armario(x, y, z, giro)
	grupo("Armario", function(m)
		local base = CF(x, y, z) * CFrame.Angles(0, rad(giro), 0)
		local function q(tam, onde, c, n)
			return peca(tam, base * onde, c, "Wood", n)
		end
		q(V3(5, 0.4, 3.4), CF(0, 0.2, 0), ESCURA)
		q(V3(5.4, 0.5, 3.8), CF(0, 8.25, 0), ESCURA)
		q(V3(0.3, 8, 3.4), CF(-2.35, 4.2, 0), MADEIRA)
		q(V3(0.3, 8, 3.4), CF(2.35, 4.2, 0), MADEIRA)
		q(V3(4.6, 8, 0.3), CF(0, 4.2, 1.5), MADEIRA)
		local f = q(V3(4.6, 7.6, 0.3), CF(0, 4.2, -1.5), 0x8d5330, "Frente")
		m.PrimaryPart = f
		q(V3(0.12, 7.4, 0.36), CF(0, 4.2, -1.5), ESCURA)
		for i = -1, 1, 2 do
			q(V3(0.25, 0.9, 0.5), CF(i * 0.45, 4.2, -1.6), 0xc9982f)
			for k = 0, 3 do
				q(V3(1.6, 0.18, 0.4), CF(i * 1.15, 5.6 + k * 0.5, -1.5), ESCURA)
			end
		end
	end)
end
-- objeto solto: cai, rola e sai voando quando esbarram nele. extras = {{tam, onde, cor}}
local function solto(x, y, z, sx, sy, sz, cor, extras, mat)
	local p = b(x, y + 0.02, z, sx, sy, sz, cor, mat, "Solto")
	p.Anchored = false
	p.CustomPhysicalProperties = PhysicalProperties.new(0.35, 0.5, 0.35)
	for _, e in extras or {} do
		local q = peca(e[1], p.CFrame * e[2], e[3] or cor, mat, "Parte")
		q.Anchored = false
		q.Massless = true
		local w = Instance.new("Weld")
		w.Part0 = p
		w.Part1 = q
		w.C0 = e[2]
		w.Parent = q
	end
	return p
end
local function cama(x, y, z, cor, l)
	l = l or 7
	b(x, y, z, l, 1.4, 11, MADEIRA, "Wood")
	b(x, y + 1.4, z, l - 0.3, 1, 10.6, 0xe8e6ea, "Fabric")
	b(x, y + 1.5, z + 1.8, l + 0.1, 1.05, 7, cor, "Fabric")
	b(x, y + 2.3, z - 4, l - 2, 0.6, 2, 0xffffff, "Fabric")
	b(x, y, z - 5.6, l + 0.6, 5, 0.6, ESCURA, "Wood")
end
local function estante(x, y, z, giro)
	local base = CF(x, y, z) * CFrame.Angles(0, rad(giro), 0)
	peca(V3(7, 9, 0.3), base * CF(0, 4.5, 0.9), ESCURA, "Wood")
	for i = -1, 1, 2 do
		peca(V3(0.4, 9, 2), base * CF(i * 3.4, 4.5, 0), MADEIRA, "Wood")
	end
	local cs = { 0x9c2b2b, 0x2f5e9c, 0x3f8a4c, 0xc29a35, 0x6c3f86, 0xd8d2c0 }
	for k = 0, 4 do
		peca(V3(6.6, 0.3, 2), base * CF(0, 0.2 + k * 2.15, 0), MADEIRA, "Wood")
		if k < 4 then
			for i = 0, 5 do
				local h = 1.1 + ((i * 7 + k * 3) % 5) * 0.13
				peca(V3(0.85, h, 1.3), base * CF(-2.6 + i * 1.03, 0.35 + k * 2.15 + h / 2, 0.1), cs[(i + k * 2) % 6 + 1])
			end
		end
	end
end
local function quadro(x, y, z, giro, cor)
	local base = CF(x, y, z) * CFrame.Angles(0, rad(giro), 0)
	peca(V3(3.4, 4.2, 0.3), base, 0xc2963a, "Wood")
	peca(V3(2.7, 3.5, 0.4), base, cor)
end
local function arvore(x, z, e)
	b(x, -1, z, 2 * e, 9 * e, 2 * e, 0x2f2530, "Wood")
	for i = 0, 2 do
		peca(V3((10 - i * 2.4) * e, 4 * e, (10 - i * 2.4) * e), CF(x, (8 + i * 3.4) * e, z) * CFrame.Angles(0, i * 0.6, 0), i % 2 == 0 and 0x1d4434 or 0x25543c)
	end
end

function Casa.construir(mundo)
	local raiz = Instance.new("Folder")
	raiz.Name = "Casa"
	raiz.Parent = mundo
	pai = raiz
	local fora = { 0x8d93ab, 0xa9afc6 }
	local HALL, SALA, BRINQ = { 0xc3c8d6, 0xdcc9a2 }, { 0x8a4f2d, 0xc79c60 }, { 0x2f62b8, 0x8f8c2c }
	local JANTAR, COZ = { 0xb4b9ca, 0x6a221d }, { 0x7cc3a5, 0xe6d8b8 }
	local BANHO, CASAL, BEBE, HOSP = { 0x2f8f88, 0xa5a4d6 }, { 0x7a5a86, 0xcfa9b4 }, { 0x3f86c4, 0xf0d58a }, { 0x4f6b4c, 0xb9b58a }

	-- ---------- chão ----------
	local tab = { 0xa85c2c, 0xb5662f, 0x9c5427 }
	piso(-12, 12, -34, 34, 0, tab)
	piso(-44, -12, 0, 34, 0, tab)
	piso(-44, -12, -34, 0, 0, { 0xc08a52, 0xb37d48 })
	piso(12, 44, 0, 34, 0, { 0x7c3d22, 0x86452a })
	piso(12, 44, -34, 0, 0, { 0xb04a3e, 0xe9e4e0 }, "xadrez")
	-- andar de cima (com o buraco da escada em x 5..12, z -16..12)
	piso(-44, -12, 0, 34, 15, { 0x8b5a3a, 0x7f5033 })
	piso(-44, -12, -34, 0, 15, { 0xc79a63, 0xbb8d57 })
	piso(12, 44, 0, 34, 15, { 0x86573a, 0x7c4e32 })
	piso(12, 44, -34, 0, 15, { 0x5db4ae, 0xe6eef2 }, "xadrez")
	piso(-12, 5, -34, 34, 15, tab)
	piso(5, 12, -34, -16, 15, tab)
	piso(5, 12, 12, 34, 15, tab)
	-- forros
	for _, q in { { -44, 5, -34, 34 }, { 12, 44, -34, 34 }, { 5, 12, -34, -16 }, { 5, 12, 12, 34 } } do
		fantasma(peca(V3(q[2] - q[1], 0.1, q[4] - q[3]), CF((q[1] + q[2]) / 2, 13.95, (q[3] + q[4]) / 2), 0xaab0cc, nil, "Forro"))
	end
	peca(V3(89, 1, 69), CF(0, 27.5, 0), 0xa4aac8, nil, "Forro")

	-- ---------- paredes ----------
	local jan = 4.4
	for andar = 0, 1 do
		local y, h = andar * 15, andar == 0 and 15 or 12
		local e, f, g, k, c = SALA, BRINQ, JANTAR, COZ, HALL
		if andar == 1 then
			e, f, g, k = CASAL, BEBE, HOSP, BANHO
		end
		-- frente
		parede("x", 34, -44, -12, y, h, { { -28, 7, jan, 10 } }, e, fora)
		parede("x", 34, -12, 12, y, h, andar == 0 and { { -8.5, 3.6, jan, 10 }, { 0, 9, 0, 11 }, { 8.5, 3.6, jan, 10 } } or { { 0, 7, jan, 10 } }, c, fora)
		parede("x", 34, 12, 44, y, h, { { 28, 7, jan, 10 } }, g, fora)
		-- fundos
		parede("x", -34, -44, -12, y, h, { { -28, 7, jan, 10 } }, fora, f)
		parede("x", -34, -12, 12, y, h, { { -2, 7, andar == 0 and 0 or jan, andar == 0 and 10.5 or 10 } }, fora, c)
		parede("x", -34, 12, 44, y, h, { { 28, 7, jan, 10 } }, fora, k)
		-- lados
		parede("z", -44, -34, 0, y, h, { { -17, 7, jan, 10 } }, fora, f)
		parede("z", -44, 0, 34, y, h, { { 17, 7, jan, 10 } }, fora, e)
		parede("z", 44, -34, 0, y, h, { { -17, 7, jan, 10 } }, k, fora)
		parede("z", 44, 0, 34, y, h, { { 17, 7, jan, 10 } }, g, fora)
		for _, s in { -1, 1 } do
			for _, t in { -1, 1 } do
				janela(s * 28, y + 7.2, t * 34, 7, 5.6, t > 0 and 0 or 180)
				janela(s * 44, y + 7.2, t * 17, 7, 5.6, s > 0 and 90 or -90)
			end
		end
		-- de dentro
		parede("z", -12, -34, 0, y, h, { { andar == 0 and -18 or -20, 6, 0, 10 } }, f, c)
		parede("z", -12, 0, 34, y, h, { andar == 0 and { 20, 8, 0, 11 } or { 20, 6, 0, 10 } }, e, c)
		parede("z", 12, -34, 0, y, h, { { -25, 6, 0, 10 } }, c, k)
		parede("z", 12, 0, 34, y, h, { andar == 0 and { 24, 8, 0, 11 } or { 24, 6, 0, 10 } }, c, g)
		parede("x", 0, -44, -12, y, h, { { -28, andar == 0 and 8 or 6, 0, andar == 0 and 11 or 10 } }, f, e)
		parede("x", 0, 12, 44, y, h, { { 30, andar == 0 and 10 or 6, 0, andar == 0 and 11 or 10 } }, k, g)
	end
	for _, s in { -1, 1 } do
		janela(s * 8.5, 7.2, 34, 3.6, 5.6, 0)
	end
	janela(0, 22.2, 34, 7, 5.6, 0)
	janela(-2, 22.2, -34, 7, 5.6, 180)
	-- porta de vidro dos fundos, trancada
	for s = -1, 1, 2 do
		local v = peca(V3(3.4, 10.4, 0.3), CF(-2 + s * 1.75, 5.2, -34), 0x8fb4ff, "Glass", "PortaVidro")
		v.Transparency = 0.6
		for _, q in { { 0, 0.7, 3.4, 1.4 }, { 0, 10, 3.4, 0.7 }, { 0, 5, 3.4, 0.5 } } do
			b(-2 + s * 1.75, q[2] - q[4] / 2, -34, 3.4, q[4], 0.5, BRANCO)
		end
		for t = -1, 1, 2 do
			b(-2 + s * 1.75 + t * 1.5, 0, -34, 0.45, 10.4, 0.5, BRANCO)
		end
		b(-2 + s * 0.5, 4.6, -33.6, 0.9, 0.25, 0.4, 0xc9982f, "Metal")
	end

	-- ---------- portas ----------
	local P = Instance.new("Folder")
	P.Name = "Portas"
	P.Parent = raiz
	pai = P
	porta("Quarto de brinquedos", -12, 0, -18, 6, 10, 90)
	porta("Cozinha", 12, 0, -25, 6, 10, 90)
	porta("Quarto do casal", -12, 15, 20, 6, 10, 90)
	porta("Quarto do bebê", -12, 15, -20, 6, 10, 90)
	porta("Banheiro", 12, 15, -25, 6, 10, 90)
	porta("Quarto de hóspedes", 12, 15, 24, 6, 10, 90)
	porta("Passagem azul", -28, 15, 0, 6, 10, 0)
	porta("Passagem verde", 30, 15, 0, 6, 10, 0)
	pai = raiz
	-- porta da frente: duas folhas vermelhas
	local F = Instance.new("Folder")
	F.Name = "PortaDaFrente"
	F.Parent = raiz
	pai = F
	porta("Esquerda", -2.25, 0, 34, 4.5, 11, 0, 0xa82020, 1)
	porta("Direita", 2.25, 0, 34, 4.5, 11, 0, 0xa82020, -1)
	for _, m in F:GetChildren() do
		m.Folha.PathfindingModifier:Destroy()
	end
	pai = raiz

	-- ---------- escada ----------
	for i = 1, 15 do
		local z = 12 - (i - 0.5) * 28 / 15
		fantasma(b(8.6, i - 1, z, 6.6, 0.75, 28 / 15, BRANCO))
		fantasma(b(8.6, i - 0.25, z + 0.1, 6.8, 0.25, 28 / 15 + 0.2, 0x5a2a1c, "Wood"))
		if i % 2 == 1 then
			fantasma(b(5.3, i, z, 0.3, 3.2, 0.3, BRANCO))
		end
	end
	local rampa = peca(V3(7, 15, 28), CF(8.5, 7.5, -2) * CFrame.Angles(0, math.pi, 0), 0xdcc9a2, nil, "Rampa", "WedgePart")
	rampa.Transparency = 1
	local lado = fantasma(peca(V3(0.3, 14.6, 27.4), CF(5.15, 7.1, -2.3) * CFrame.Angles(0, math.pi, 0), 0xe2d6bd, nil, "LadoDaEscada", "WedgePart"))
	lado.CastShadow = true
	b(8.5, 0, -16.1, 7, 14, 0.3, 0xe2d6bd)
	local inc = math.atan2(15, 28)
	fantasma(peca(V3(0.6, 0.5, math.sqrt(15 * 15 + 28 * 28)), CF(5.3, 11.3, -2) * CFrame.Angles(inc, 0, 0), ESCURA, "Wood", "Corrimao"))
	b(5.3, 0, 12.6, 1.2, 4.6, 1.2, BRANCO)
	b(5.3, 4.6, 12.6, 1.6, 0.6, 1.6, ESCURA, "Wood")
	-- guarda-corpo em cima
	for z = -14, 12, 2 do
		b(4.8, 15, z, 0.3, 3.4, 0.3, BRANCO)
	end
	b(4.8, 18.4, -1.5, 0.6, 0.4, 28, ESCURA, "Wood")
	for x = 6, 11, 1.6 do
		b(x, 15, 12.3, 0.3, 3.4, 0.3, BRANCO)
	end
	b(8.4, 18.4, 12.3, 7.4, 0.4, 0.6, ESCURA, "Wood")
	-- esconderijo embaixo da escada
	grupo("Armario", function(m)
		local f = b(4.9, 0, -11.5, 0.4, 8, 4.4, 0xe4e2dc, nil, "Frente")
		-- a frente (-Z da peça) olha para o corredor (-X)
		f.Size = V3(4.4, 8, 0.4)
		f.CFrame = CF(4.9, 4, -11.5) * CFrame.Angles(0, rad(90), 0)
		m.PrimaryPart = f
		fantasma(b(4.8, 4.2, -11.5, 0.5, 2.8, 3, 0xcfc8b4))
		fantasma(b(4.8, 0.9, -11.5, 0.5, 2.6, 3, 0xcfc8b4))
		fantasma(b(4.5, 3.6, -13, 0.6, 0.4, 0.4, 0xc9982f, "Metal"))
	end)

	-- ---------- corredor ----------
	tapete(-4, 2, 7, 54, 0, 0x8c1f4a, 0xe2cf8a)
	tapete(-4, 2, 7, 44, 15, 0x8c1f4a, 0xe2cf8a)
	b(-10.6, 0, 8, 2, 1.2, 3, MADEIRA, "Wood")
	b(-10.6, 1.2, 8, 1.5, 6, 2.2, 0x6a3519, "Wood")
	b(-10.6, 7.2, 8, 2, 3, 3, MADEIRA, "Wood")
	b(-10.6, 10.2, 8, 2.3, 0.5, 3.4, 0x94552c, "Wood")
	b(-9.75, 1.8, 8, 0.15, 4.6, 1.5, 0x93b4c8)
	b(-9.65, 7.6, 8, 0.15, 2.2, 2.2, 0xf6f2e6)
	b(-9.55, 8.6, 8, 0.15, 1, 0.2, 0x111111)
	b(-9.55, 8.6, 8.3, 0.15, 0.2, 0.7, 0x111111)
	b(-10.6, 3, -3, 2.4, 0.4, 7, 0x8d5330, "Wood")
	for _, z in { -6, 0 } do
		b(-10.6, 0, z, 1.8, 3, 0.5, MADEIRA, "Wood")
	end
	solto(-10.6, 3.4, -5, 1, 0.9, 1, 0xa83232)
	solto(-10.6, 3.4, -1, 0.9, 1.5, 0.9, 0x2f9aa0)
	quadro(-11.3, 8, -3, 90, 0xb9d6e6)
	quadro(-11.3, 23, 2, 90, 0x4a3038)
	quadro(-11.3, 23, -8, 90, 0x2f4058)
	quadro(11.3, 8, 17, 90, 0x58422f)
	lampada(-3, 14, -24, 30, 1)
	lampada(-3, 14, 22, 30, 0.7)
	lampada(-4, 27, 4, 30, 0.8)

	-- ---------- sala ----------
	tapete(-28, 17, 18, 14, 0, 0xc8553a, 0xe8d9b0)
	b(-28, 0, 27, 12, 1.8, 4, 0x1f7f78, "Fabric")
	b(-28, 0, 29.4, 12, 4.4, 1.2, 0x23877f, "Fabric")
	for s = -1, 1, 2 do
		b(-28 + s * 6.4, 0, 27.4, 1.2, 3, 5, 0x23877f, "Fabric")
	end
	solto(-28, 0, 18, 7, 1.7, 3.6, MADEIRA, nil, "Wood")
	solto(-27, 1.75, 18, 1.4, 0.4, 1, 0x2f5e9c)
	solto(-18, 0, 12, 2.4, 2.4, 2.4, 0xc8553a, nil, "Fabric")
	solto(-33, 15, -12, 1.6, 1.6, 1.6, 0xd03a3a)
	solto(-31, 15, -10.5, 1.6, 1.6, 1.6, 0x3a6fd0)
	-- a TV fica fora da passagem
	b(-41.5, 0, 6, 3, 2, 9, ESCURA, "Wood")
	local tv = b(-42, 2, 6, 0.5, 4.6, 7.6, 0x101018, nil, "TV")
	local tl = b(-41.7, 2.3, 6, 0.1, 4, 7, 0x3f6fd0, "Neon", "TelaTV")
	local lt = Instance.new("PointLight")
	lt.Color = cor3(0x6f9cff)
	lt.Range = 16
	lt.Brightness = 0.7
	lt.Parent = tl
	tv.CastShadow = true
	estante(-15.5, 0, 1.9, 180)
	b(-41, 0, 30, 1.6, 0.3, 1.6, 0x222222, "Metal")
	b(-41, 0.3, 30, 0.3, 7, 0.3, 0x222222, "Metal")
	local ab = b(-41, 7.2, 30, 2.4, 2.2, 2.4, 0xffe2a8, "Neon", "Lampada")
	local la = Instance.new("PointLight")
	la.Color, la.Range, la.Brightness, la.Shadows = cor3(0xffc983), 28, 1.2, true
	la.Parent = ab
	armario(-41.6, 0, 23, -90)

	-- ---------- quarto de brinquedos ----------
	tapete(-28, -17, 18, 18, 0, 0xe0874a, 0xe9d36a)
	b(-40, 0, -6, 5, 2.4, 7, 0x3b8fd0)
	b(-40, 2.4, -6, 5.3, 0.4, 7.3, 0xf0f0f0)
	b(-38, 0, -30, 6, 2.6, 3.4, 0x2a4fa8)
	b(-38, 2.6, -30, 6.3, 0.4, 3.7, 0xd8b13a)
	for i, c in { 0xd03a3a, 0x3aa85a, 0xe8c23a, 0x3a6fd0 } do
		solto(-20 + (i % 2) * 1.5, math.floor((i - 1) / 2) * 1.42, -30, 1.4, 1.4, 1.4, c)
	end
	estante(-15.4, 0, -30, 90)
	armario(-41.6, 0, -24, -90)
	lampada(-28, 14, -17, 26, 0.6)

	-- ---------- jantar ----------
	tapete(28, 17, 20, 15, 0, 0x2f6fd0, 0xe8dfa8)
	b(28, 3, 17, 13, 0.5, 6, 0xb89f86, "Wood")
	b(28, 0, 17, 2, 3, 2, ESCURA, "Wood")
	b(28, 0, 17, 7, 0.5, 3, ESCURA, "Wood")
	for i = -1, 1 do
		for s = -1, 1, 2 do
			solto(28 + i * 4, 0, 17 + s * 5, 2.2, 2, 2.2, 0xc9ab8a, { { V3(2.2, 3.6, 0.4), CF(0, 2.8, s * 0.9), 0xd8bd9c } }, "Wood")
		end
	end
	b(27, 3.5, 17, 3, 0.3, 2, 0xe8eef2)
	solto(26.4, 3.8, 17, 0.9, 0.9, 0.9, 0xa83232)
	solto(27.6, 3.8, 17, 0.9, 1, 0.9, 0x3f8a4c)
	b(41.6, 0, 27, 3.4, 4, 8, ESCURA, "Wood")
	b(41.6, 4, 27, 3.7, 0.4, 8.3, MADEIRA, "Wood")
	quadro(43.3, 9, 28, 90, 0x6c5a3a)
	b(41.5, 0, 4, 2, 2, 2, 0xa85a3a)
	b(41.5, 2, 4, 3.4, 4, 3.4, 0x2b6a3c)
	lampada(28, 14, 17, 26, 0.7)

	-- ---------- cozinha ----------
	for i = 0, 3 do
		b(20 + i * 4.2, 0, -32, 4, 3.4, 3, 0x6fb8b0)
		b(20 + i * 4.2, 1.9, -30.4, 0.9, 0.25, 0.3, 0xc9982f, "Metal")
	end
	b(26.3, 3.4, -32, 17, 0.4, 3.3, 0xd9a866, "Wood")
	b(38.5, 0, -31.6, 4, 9, 4, 0x57aeb0)
	b(36.9, 5.4, -29.5, 0.3, 2, 0.4, 0xe0e0e0, "Metal")
	b(41.9, 0, -24, 3.6, 3.8, 4.4, 0xe8e8ec)
	b(41.9, 3.8, -24, 3.6, 0.2, 4.4, 0x1a1a20)
	b(40, 0.8, -24, 0.2, 2, 3.2, 0x20202a)
	b(41.9, 0, -8, 3.6, 3.4, 9, 0x7cc3a5)
	b(41.9, 3.4, -8, 3.9, 0.4, 9.3, 0xd9a866, "Wood")
	b(28, 0, -17, 10, 3.2, 4.6, 0x1f6f78)
	b(28, 3.2, -17, 11.4, 0.5, 6, 0xf0eef0)
	solto(30.5, 3.7, -17, 2, 1.1, 1.3, 0xd99a3c)
	solto(22, 3.8, -32, 1.3, 1, 1.3, 0xa83232)
	solto(33, 0, -27, 1.8, 2.4, 1.8, 0x1f6f78)
	solto(22, 0, -14, 1.8, 2.4, 1.8, 0x1f6f78)
	lampada(28, 11, -17, 26, 1)
	fantasma(b(28, 11, -17, 0.15, 3, 0.15, 0x222222))
	local cx = b(14, 0, -7, 2.6, 4, 2.6, 0x555b66)
	cx.Name = "Caixote"
	local q = b(12.9, 4.6, -12, 0.7, 3.6, 2.6, 0x7a828e, "Metal", "Disjuntor")
	b(13.3, 5.4, -12, 0.2, 0.8, 0.6, 0xd03a3a)
	q.CastShadow = true
	fantasma(b(41.6, 3.8, -6, 0.7, 1.1, 0.7, 0xf6f6fa, nil, "Mamadeira"))
	fantasma(b(41.6, 4.9, -6, 0.45, 0.35, 0.45, 0xf0b060))

	-- ---------- quarto do casal ----------
	tapete(-28, 17, 14, 14, 15, 0x6a3a78, 0xd8b8c8)
	cama(-37, 15, 27.5 - 1, 0x7a3f90, 9)
	b(-30.5, 15, 31, 3, 3, 3, MADEIRA, "Wood")
	b(-17, 15, 31, 7, 3.4, 3, 0x8d5330, "Wood")
	b(-17, 18.4, 32.7, 5, 5, 0.3, 0xb9d6e6)
	armario(-15, 15, 6, 90)
	lampada(-28, 27, 17, 26, 0.6)

	-- ---------- quarto do bebê ----------
	tapete(-28, -17, 16, 16, 15, 0x3a8fc0, 0xf4e08a)
	-- berço
	b(-39, 15, -27, 5, 1.6, 8, 0xf0ece0, "Wood")
	b(-39, 16.6, -27, 4.6, 0.5, 7.6, 0xa9d8f0, "Fabric", "Berco")
	for i = -4, 4, 1 do
		for s = -1, 1, 2 do
			b(-39 + s * 2.4, 16.6, -27 + i * 0.95, 0.18, 1.5, 0.18, 0xf0ece0, "Wood")
		end
	end
	for s = -1, 1, 2 do
		b(-39 + s * 2.4, 18.1, -27, 0.35, 0.3, 8.2, 0xf0ece0, "Wood")
		b(-39, 15, -27 + s * 4, 5.1, 3.9, 0.35, 0xf0ece0, "Wood")
	end
	b(-40, 15, -6, 5, 3, 7, 0xd8b13a)
	estante(-20, 15, -32.4, 180)
	armario(-15, 15, -6, 90)
	lampada(-28, 27, -17, 26, 0.8)

	-- ---------- banheiro ----------
	b(40.6, 15, -22, 5.6, 3.2, 12, 0x3fa39b)
	b(40.6, 18.2, -22, 6, 0.4, 12.4, 0xf0f4f8)
	fantasma(b(40.6, 18.45, -22, 4.2, 0.2, 10.6, 0x6fc6e8, "Glass", "Banheira"))
	b(28, 15, -32, 6, 3.4, 3, 0x3fa39b)
	b(28, 18.4, -32, 6.4, 0.4, 3.3, 0xf0f4f8)
	b(18, 15, -31.4, 2.4, 2, 3.6, 0xf4f6fa)
	b(18, 17, -32.8, 2.8, 2.6, 1.2, 0xf4f6fa)
	armario(15, 15, -5, -90)
	lampada(28, 27, -17, 26, 0.7, 0xdde8ff)

	-- ---------- quarto de hóspedes ----------
	tapete(28, 17, 14, 14, 15, 0x3f6a4a, 0xd8d0a0)
	cama(38, 15, 26.5, 0x4f8a5a, 7)
	b(17, 15, 3, 6, 3.4, 3.4, 0x8d5330, "Wood")
	estante(20, 15, 32.4, 0)
	armario(41.6, 15, 6, 90)
	lampada(28, 27, 17, 26, 0.6)

	-- ---------- telhado e quintal ----------
	for s = -1, 1, 2 do
		local t = peca(V3(92, 17, 37), CF(0, 36.5, s * 18.5) * CFrame.Angles(0, s > 0 and math.pi or 0, 0), 0x2b3350, "Slate", "Telhado", "WedgePart")
		t.CanCollide = false
	end
	b(26, 34, -10, 5, 22, 5, 0x6a3a34, "Brick")
	b(0, -2, 0, 360, 1.3, 360, 0x24513a, "Grass", "Grama")
	b(0, -1, 40, 18, 0.95, 11, 0xc9ccd8, "Concrete", "Varanda")
	b(0, -0.72, 66, 9, 0.2, 42, 0x9aa0b4, "Concrete")
	for s = -1, 1, 2 do
		b(s * 7.6, -0.1, 44, 1.4, 12.4, 1.4, BRANCO)
	end
	b(0, 12.3, 40, 19, 0.8, 12, 0x2b3350, "Slate")
	for x = -66, 66, 3 do
		if math.abs(x) > 5 then
			b(x, -0.7, 86, 1.6, 4.4, 0.4, 0xe4e8f4)
			peca(V3(1.13, 1.13, 0.4), CF(x, 3.7, 86) * CFrame.Angles(0, 0, rad(45)), 0xe4e8f4)
		end
	end
	for s = -1, 1, 2 do
		b(s * 35.5, 0.6, 86.3, 61, 0.5, 0.3, 0xe4e8f4)
		b(s * 35.5, 2.4, 86.3, 61, 0.5, 0.3, 0xe4e8f4)
	end
	for i, a in { { -58, 60, 1.2 }, { 60, 56, 1.4 }, { -70, -20, 1.6 }, { 72, -10, 1.3 }, { -30, 110, 1.5 }, { 36, 114, 1.7 }, { 0, -70, 1.6 }, { -46, -66, 1.3 }, { 48, -64, 1.5 } } do
		arvore(a[1], a[2], a[3])
	end
	for s = -1, 1, 2 do
		b(s * 60, -1, 150, 50, 26, 20, 0x3a4464)
		for i = -1, 1 do
			b(s * 60 + i * 14, 10, 139.8, 5, 6, 0.4, 0xffc85a, "Neon")
		end
	end

	-- ---------- bagunça: tudo isto cai, rola e voa ----------
	for i, q in {
		{ -25, 1.85, 27, 2, 1.4, 0.7, 0xd8a23a, "Fabric" }, { -31, 1.85, 27, 2, 1.4, 0.7, 0xc8553a, "Fabric" },
		{ -6, 0, -31, 2, 2, 2, 0xa9814f }, { -7.5, 0, -28.5, 1.7, 1.7, 1.7, 0xb58c58 }, { 7.5, 0, 20, 2.2, 2.2, 2.2, 0xa9814f },
		{ -5, 15, -12, 1.8, 1.8, 1.8, 0xb58c58 }, { 2, 15, 20, 2, 2, 2, 0xa9814f }, { 0, 15, 20.5, 1.5, 1.5, 1.5, 0xd03a3a },
		{ 25, 3.75, -18, 1, 1.2, 1, 0xe8eef2 }, { 31.5, 3.75, -16, 0.8, 1.4, 0.8, 0x3f8a4c }, { 41.6, 3.85, -9, 1.2, 1, 1.2, 0xd03a3a },
		{ 30, 3.55, 16, 1, 0.8, 1, 0xe8c23a }, { 41.6, 4.45, 24.6, 1, 1.8, 1, 0x2f9aa0 }, { 35, 15, 8, 2, 2, 2, 0xa9814f },
		{ -30, 0, -10, 2.2, 2.2, 2.2, 0x3aa85a }, { -25, 0, -23, 1.6, 1.6, 1.6, 0xe8c23a }, { 22, 15, -8, 1.8, 2.2, 1.8, 0xf0f4f8 },
		{ -24, 15, 24, 2, 1, 1.4, 0xffffff, "Fabric" },
	} do
		solto(q[1], q[2], q[3], q[4], q[5], q[6], q[7], nil, q[8])
	end

	-- ---------- lugares que o servidor usa ----------
	local L = Instance.new("Folder")
	L.Name = "Lugares"
	L.Parent = raiz
	pai = L
	for i = 0, 7 do
		ponto("Nasce", -9 + (i % 4) * 3.2, 0, 24 + math.floor(i / 4) * 4)
	end
	for _, r in { { -3, 0, 10 }, { -3, 0, -26 }, { -28, 0, 12 }, { -28, 0, -12 }, { 20, 0, 8 }, { 20, 0, -24 }, { -3, 15, 20 }, { -3, 15, -24 }, { -26, 15, 12 }, { -26, 15, -14 }, { 24, 15, -14 }, { 24, 15, 12 } } do
		ponto("Ronda", r[1], r[2], r[3])
	end
	ponto("MordomoNasce", -3, 15, -28)
	ponto("BailarinaNasce", -28, 15, 10)
	ponto("VisitaNasce", 0, -0.05, 41)
	for _, r in { { -28, 1.7, 18 }, { -38.6, 2.8, -6 }, { 40.4, 4.4, 27 }, { 41.9, 3.8, -10 }, { -30.5, 18, 31 }, { -38.6, 18, -6 }, { 28, 18.8, -32 }, { 17, 18.4, 3 } } do
		ponto("Bolinha", r[1], r[2], r[3])
	end
	ponto("Frigideira", 24, 3.7, -17)
	ponto("Toca", 2, 15, -30)
	ponto("Toca", -22, 0, -27)
	ponto("CoelhaoNasce", -28, 0, -14)
	pai = raiz
	return raiz
end
return Casa
