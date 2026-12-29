-- O mapa: onze reinos em volta da Região Central
local Dados = require(script.Parent.Dados)
local Mapa = {}
local CF, V3, rad, sin, cos = CFrame.new, Vector3.new, math.rad, math.sin, math.cos
Mapa.RAIO, Mapa.ANEL = 290, 1150

-- onde fica cada reino (Valdoria embaixo, os outros no sentido do relógio)
function Mapa.lugar(i: number): CFrame
	local g = math.pi / 2 + (i - 1) * 2 * math.pi / #Dados.REINOS
	local p = V3(cos(g) * Mapa.ANEL, 0, sin(g) * Mapa.ANEL)
	return CFrame.lookAt(p, V3(0, 0, 0))
end
Mapa.VILA, Mapa.ARENA, Mapa.PORTAL = V3(0, 0, -50), V3(0, 0, 200), V3(34, 0, -150)
-- acampamentos de monstros, no lugar do reino
Mapa.CAMPOS = { V3(-190, 0, -60), V3(190, 0, -70), V3(-170, 0, 110), V3(170, 0, 110), V3(-60, 0, 135), V3(70, 0, 130) }
Mapa.COVIL = V3(0, 0, -520)
Mapa.PVP = V3(-120, 0, 90)
Mapa.INICIO = V3(0, 0, -22)
Mapa.DEZ = V3(63, 0, 55) -- Portal das Dez Fases
Mapa.ESTABULO = { V3(-36, 0, -146), V3(80, 0, -42) } -- Valdoria e Região Central
-- torre de quinze andares de cada reino; a porta olha para a praça
function Mapa.TORRE(i: number): CFrame
	local p = i == 9 and V3(-60, 0, 95) or V3(85, 0, 60)
	return Mapa.lugar(i) * CFrame.lookAt(p, V3(0, 0, -20))
end
function Mapa.ponto(i: number, l: Vector3): Vector3
	return (Mapa.lugar(i) * CF(l)).Position
end

-- moradores: {reino, id, nome, tipo, posição, roupa, raça}
function Mapa.moradores()
	local L = {
		{ 1, "chefe", "Chefe da Aldeia", "fala", V3(-14, 0, -34), "nobre", "humano" },
		{ 1, "ferreiro", "Ferreiro", "armas", V3(-52, 0, -40), "c_guerreiro", "anao" },
		{ 1, "costureira", "Costureira", "roupas", V3(50, 0, -36), "campones", "humano" },
		{ 1, "guarda", "Guarda", "fala", V3(-16, 0, -128), "cavaleiro", "humano" },
		{ 1, "guarda", "Guarda", "fala", V3(16, 0, -128), "cavaleiro", "humano" },
		{ 1, "aldeao", "Aldeão", "fala", V3(26, 0, -72), "campones", "humano" },
		{ 1, "aldeao", "Aldeã", "fala", V3(-30, 0, -76), "comum", "humano" },
		{ 1, "aldeao", "Padeira", "fala", V3(18, 0, -8), "comum", "humano" },
		{ 0, "bruxa", "Bruxa dos Nove Reinos", "fala", V3(0, 0, -48), "c_mago", "elfo" },
		{ 0, "arena", "Juiz da Arena", "arena", V3(-88, 0, 62), "torneio", "humano" },
		{ 1, "cavalos", "Cavalariço", "cavalos", V3(-30, 0, -138), "campones", "humano" },
		{ 0, "cavalos", "Cavalariço", "cavalos", V3(72, 0, -38), "viajante", "humano" },
	}
	local R = { "humano", "fera", "elfo", "anao", "anjo", "dragao", "demonio", "vampiro", "peixe", "humano", "anao" }
	local G = { "cavaleiro", "barbaro", "cacador", "exilado", "clerigo", "draconico", "negro", "nobre", "comum", "norte", "barbaro" }
	for i = 2, #Dados.REINOS do
		table.insert(L, { i, "ferreiro", i == 4 and "Balgrim, o Ferreiro" or "Ferreiro", "armas", V3(-34, 0, -50), "c_guerreiro", i == 4 and "anao" or R[i] })
		table.insert(L, { i, "costureira", "Costureira", "roupas", V3(34, 0, -46), "viajante", R[i] })
		table.insert(L, { i, "guarda", "Guarda de " .. Dados.REINOS[i].n, "fala", V3(12, 0, -118), G[i], R[i] })
		table.insert(L, { i, "aldeao", "Morador", "fala", V3(-14, 0, -74), "comum", R[i] })
		local q = Dados.PEDIDOS[i]
		if q then
			table.insert(L, { i, tostring(i), q.compra, "compra", V3(20, 0, -84), "viajante", R[i] })
			table.insert(L, { i, tostring(i), q.npc, "pedido", V3(-20, 0, -90), G[i], R[i] })
		end
	end
	return L
end

function Mapa.construir(pai: Instance)
	local raiz = Instance.new("Folder")
	raiz.Name = "Mapa"
	local semente = 7
	local function rnd(a: number?, b: number?): number
		semente = (semente * 16807) % 2147483647
		local v = semente / 2147483647
		return a and (a + (b :: number - a) * v) or v
	end
	local pasta: Instance = raiz
	local function nova(nome)
		local f = Instance.new("Folder")
		f.Name = nome
		f.Parent = raiz
		pasta = f
		return f
	end
	local function cor(c)
		return Color3.fromRGB(math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256)
	end
	local function esc(c, f)
		local function q(v)
			return math.clamp(math.floor(v * f), 0, 255)
		end
		return q(math.floor(c / 65536) % 256) * 65536 + q(math.floor(c / 256) % 256) * 256 + q(c % 256)
	end
	local base = CF()
	-- bloco: tamanho, posição (centro) no lugar atual, cor, material, forma, giros, sem colisão
	local function B(x, y, z, px, py, pz, c, mat: string?, f: string?, rx: number?, ry: number?, rz: number?, livre: boolean?)
		local p: any = Instance.new(f == "w" and "WedgePart" or "Part")
		local cf = base * CF(px, py, pz) * CFrame.Angles(0, rad(ry or 0), 0) * CFrame.Angles(rad(rx or 0), 0, rad(rz or 0))
		local t = V3(x, y, z)
		if f == "c" then
			p.Shape = Enum.PartType.Cylinder
			cf = cf * CFrame.Angles(0, 0, rad(90))
			t = V3(y, x, z)
		elseif f == "e" then
			p.Shape = Enum.PartType.Ball
		end
		p.Size = t
		p.CFrame = cf
		p.Color = cor(c)
		p.Material = (Enum.Material :: any)[mat or "SmoothPlastic"]
		p.Anchored = true
		p.CanCollide = not livre
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = pasta
		return p
	end
	local function luz(p, c, alc, forca)
		local l = Instance.new("PointLight")
		l.Color = cor(c)
		l.Range = alc
		l.Brightness = forca or 1.4
		l.Parent = p
	end
	local function texto(p, t, c, face)
		local g = Instance.new("SurfaceGui")
		g.Face = face or Enum.NormalId.Front
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.Text = t
		l.TextScaled = true
		l.Font = Enum.Font.Merriweather
		l.TextColor3 = cor(c)
		l.Parent = g
		g.Parent = p
	end

	-- ========== natureza ==========
	local ARV: any = {}
	function ARV.carvalho(x, z, s)
		B(2.4 * s, 11 * s, 2.4 * s, x, 5.5 * s, z, 0x6a4a2c, "Wood")
		B(3.4 * s, 1.6 * s, 3.4 * s, x, 0.6 * s, z, 0x5c4026, "Wood", nil, 0, x * 9)
		for i = 0, 1 do
			B(1 * s, 6 * s, 1 * s, x + sin(i * 3 + x) * 1.8 * s, 9.6 * s, z + cos(i * 3 + x) * 1.8 * s, 0x6a4a2c, "Wood", nil, 34, math.deg(i * 3 + x))
		end
		for i = 0, 5 do
			local g = i * 1.05 + x
			local t = ({ 8, 6.6, 7.4 })[i % 3 + 1] * s
			B(t, t, t, x + sin(g) * 4 * s, (11.6 + (i % 2) * 2.4) * s, z + cos(g) * 4 * s, ({ 0x4f8f3a, 0x64a64a, 0x3f7a30 })[i % 3 + 1], "LeafyGrass", "e", 0, 0, 0, true)
		end
		B(8.4 * s, 8.4 * s, 8.4 * s, x, 15.6 * s, z, 0x6cb050, "LeafyGrass", "e", 0, 0, 0, true)
	end
	function ARV.acacia(x, z, s)
		B(1.8 * s, 12 * s, 1.8 * s, x, 6 * s, z, 0x7a5230, "Wood", nil, 0, x * 7, 7)
		B(17 * s, 2.4 * s, 17 * s, x, 12.6 * s, z, 0x8aa040, "LeafyGrass", "c", 0, 0, 0, true)
		B(11 * s, 2.2 * s, 11 * s, x + 2, 14.6 * s, z, 0x9ab04a, "LeafyGrass", "c", 0, 0, 0, true)
	end
	function ARV.gigante(x, z, s)
		B(4.6 * s, 26 * s, 4.6 * s, x, 13 * s, z, 0x5a4028, "Wood", nil, 0, x * 5)
		for i = 0, 3 do
			B(2 * s, 5 * s, 4 * s, x + sin(i * 1.57) * 2.8 * s, 1.6 * s, z + cos(i * 1.57) * 2.8 * s, 0x5a4028, "Wood", "w", 0, i * 90 + 180)
		end
		for i = 0, 4 do
			local g = i * 1.26 + z
			B(15 * s, 15 * s, 15 * s, x + sin(g) * 6 * s, (26 + (i % 2) * 5) * s, z + cos(g) * 6 * s, ({ 0x2f7a44, 0x3a8a4e, 0x276a3a })[i % 3 + 1], "LeafyGrass", "e", 0, 0, 0, true)
		end
	end
	local function pinheiro(x, z, s, c, neve)
		B(1.8 * s, 5 * s, 1.8 * s, x, 2.5 * s, z, 0x5a4028, "Wood")
		for i = 0, 4 do
			local w = (11 - i * 2.1) * s
			B(w, 3.4 * s, w, x, (5.4 + i * 3) * s, z, i % 2 == 0 and c or esc(c, 1.1), "LeafyGrass", nil, 0, i * 32 + x, 0, true)
			if neve then
				B(w * 0.86, 0.6 * s, w * 0.86, x, (7.3 + i * 3) * s, z, 0xf4faff, "Snow", nil, 0, i * 32 + x, 0, true)
			end
		end
	end
	function ARV.pinheiro(x, z, s)
		pinheiro(x, z, s, 0x3a6a3e)
	end
	function ARV.pinheiroNeve(x, z, s)
		pinheiro(x, z, s, 0x3a6458, true)
	end
	function ARV.dourada(x, z, s)
		B(2 * s, 12 * s, 2 * s, x, 6 * s, z, 0xf4eee0, "Wood")
		for i = 0, 5 do
			local g = i * 1.05 + x
			local t = ({ 7.6, 6.2, 7 })[i % 3 + 1] * s
			B(t, t, t, x + sin(g) * 3.6 * s, (12 + i % 2 * 2.6) * s, z + cos(g) * 3.6 * s, ({ 0xf0cc60, 0xffe08a, 0xd8a83a })[i % 3 + 1], "LeafyGrass", "e", 0, 0, 0, true)
		end
	end
	local function galhos(x, z, s, c, folha)
		B(1.9 * s, 11 * s, 1.9 * s, x, 5.5 * s, z, c, "Wood")
		for i = 0, 4 do
			local a = i * 1.3 + x
			B(0.8 * s, 6 * s, 0.8 * s, x + sin(a) * 2.2 * s, (9 + i) * s, z + cos(a) * 2.2 * s, c, "Wood", nil, 38, math.deg(a), 0, true)
		end
		if folha then
			for i = 0, 2 do
				B(1, 1, 1, x + sin(i * 2) * 3 * s, (11 + i) * s, z + cos(i * 2) * 3 * s, folha, "Neon", nil, 20, 30, 0, true)
			end
		end
	end
	function ARV.seca(x, z, s)
		galhos(x, z, s, 0x8a6a48)
	end
	function ARV.queimada(x, z, s)
		galhos(x, z, s, 0x241c1a, 0xff7a1a)
	end
	function ARV.morta(x, z, s)
		galhos(x, z, s, 0x3a3444)
	end
	function ARV.coral(x, z, s)
		local c = ({ 0xf07a8a, 0xf0a04a, 0xb06ad8 })[math.floor(math.abs(x)) % 3 + 1]
		for i = 0, 5 do
			local a = i * 1.05
			B(1.4 * s, (6 + (i % 3) * 2) * s, 1.4 * s, x + sin(a) * 1.8 * s, 3.6 * s, z + cos(a) * 1.8 * s, c, "SmoothPlastic", nil, 18, math.deg(a), 0)
			B(2 * s, 2 * s, 2 * s, x + sin(a) * 3.2 * s, (6.6 + (i % 3)) * s, z + cos(a) * 3.2 * s, esc(c, 1.15), "SmoothPlastic", "e", 0, 0, 0, true)
		end
	end
	local function pedra(x, z, s, c, mat)
		B(5 * s, 4 * s, 4.4 * s, x, 1.2 * s, z, c, mat or "Slate", nil, 12, x * 9, 8)
		B(3 * s, 2.6 * s, 3 * s, x + 3 * s, 0.8 * s, z + 1.4 * s, esc(c, 0.9), mat or "Slate", nil, 20, z * 7, -9)
	end
	-- moita com flores
	local function moita(x, z, s, c, flor)
		for i = 0, 2 do
			local t = (2.6 - i * 0.5) * s
			B(t, t, t, x + sin(i * 2.1 + x) * 1.1 * s, t * 0.34, z + cos(i * 2.1 + x) * 1.1 * s, i == 1 and esc(c, 1.15) or c, "LeafyGrass", "e", 0, 0, 0, true)
		end
		if flor then
			for i = 0, 2 do
				B(0.5, 0.5, 0.5, x + sin(i * 2.4) * 1.3 * s, 1.5 * s, z + cos(i * 2.4) * 1.3 * s, flor, "SmoothPlastic", "e", 0, 0, 0, true)
			end
		end
	end
	local function cristal(x, z, s, c)
		for i = 0, 3 do
			local a = i * 1.7
			local p = B(1.4 * s, (7 - i * 1.2) * s, 1.4 * s, x + sin(a) * 1.4 * s, (2.8 - i * 0.4) * s, z + cos(a) * 1.4 * s, c, i == 0 and "Neon" or "Glass", nil, 8 + i * 9, math.deg(a), 0)
			if i == 0 then
				luz(p, c, 16, 1)
			end
		end
	end
	local function poste(x, z, c)
		B(0.7, 9, 0.7, x, 4.5, z, 0x4a3422, "Wood")
		B(2.6, 0.5, 0.5, x + 1, 8.6, z, 0x4a3422, "Wood")
		local l = B(1.1, 1.4, 1.1, x + 2, 7.5, z, c or 0xffd890, "Neon")
		luz(l, c or 0xffd890, 26, 1.3)
	end

	-- ========== construções ==========
	local function casa(x, z, giro, st, l, f, alt)
		local ant = base
		base = base * CF(x, 0, z) * CFrame.Angles(0, rad(giro), 0)
		local cp, ct, mat = st[1], st[2], st[3]
		B(l + 1.6, 1.2, f + 1.6, 0, 0.6, 0, 0x8a8680, "Cobblestone")
		-- paredes com porta na frente (-Z) e janelas
		B(l, alt, 1, 0, 1.2 + alt / 2, f / 2, cp, mat)
		B(1, alt, f, l / 2 - 0.5, 1.2 + alt / 2, 0, cp, mat)
		B(1, alt, f, -l / 2 + 0.5, 1.2 + alt / 2, 0, cp, mat)
		local vao = (l - 5) / 2
		B(vao, alt, 1, -(5 + vao) / 2, 1.2 + alt / 2, -f / 2, cp, mat)
		B(vao, alt, 1, (5 + vao) / 2, 1.2 + alt / 2, -f / 2, cp, mat)
		B(5, alt - 7.4, 1, 0, 1.2 + alt - (alt - 7.4) / 2, -f / 2, cp, mat)
		-- madeiras
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				B(1.3, alt + 0.4, 1.3, sx * (l / 2 - 0.3), 1.2 + alt / 2, sz * (f / 2 - 0.1), 0x5a3a22, "Wood")
			end
			B(0.7, 7.6, 1.4, sx * 2.8, 5, -f / 2 - 0.1, 0x5a3a22, "Wood")
			local j = B(3, 3, 0.4, sx * (5 + vao) / 2, 6, -f / 2 - 0.55, 0xffd48a, "Neon", nil, 0, 0, 0, true)
			if sx == 1 then
				luz(j, 0xffcc80, 14, 0.9)
			end
			B(3.6, 0.5, 0.7, sx * (5 + vao) / 2, 4.3, -f / 2 - 0.6, 0x5a3a22, "Wood", nil, 0, 0, 0, true)
			B(0.35, 3, 0.6, sx * (5 + vao) / 2, 6, -f / 2 - 0.6, 0x5a3a22, "Wood", nil, 0, 0, 0, true)
		end
		B(6.3, 0.7, 1.4, 0, 9, -f / 2 - 0.1, 0x5a3a22, "Wood")
		-- telhado de duas águas em degraus de tábua
		local h = l * 0.42
		for _, sx in { -1, 1 } do
			local comp = math.sqrt((l / 2 + 2) ^ 2 + h ^ 2)
			local g = math.deg(math.atan2(h, l / 2 + 2))
			B(comp, 1, f + 4, sx * (l / 4 + 1), 1.2 + alt + h / 2 - 0.6, 0, ct, "WoodPlanks", nil, 0, 0, -sx * g)
			B(l / 2, h * 0.86, 0.9, sx * l / 4, 1.2 + alt + h * 0.43, f / 2 - 0.1, cp, mat, "w", 0, -sx * 90, 0).Size = V3(0.9, h * 0.86, l / 2)
			B(l / 2, h * 0.86, 0.9, sx * l / 4, 1.2 + alt + h * 0.43, -f / 2 + 0.1, cp, mat, "w", 0, -sx * 90, 0).Size = V3(0.9, h * 0.86, l / 2)
		end
		B(1.4, 1, f + 4.4, 0, 1.2 + alt + h - 0.2, 0, esc(ct, 0.8), "Wood")
		B(2.6, 7, 2.6, l * 0.3, 1.2 + alt + h * 0.8, f * 0.25, 0x7a7672, "Brick")
		base = ant
	end
	local function torre(x, z, r, h, cp, ct, mat, band)
		B(r * 2 + 2, 3, r * 2 + 2, x, 1.5, z, esc(cp, 0.85), mat, "c")
		B(r * 2, h, r * 2, x, h / 2, z, cp, mat, "c")
		B(r * 2 + 2.4, 2.4, r * 2 + 2.4, x, h, z, esc(cp, 0.92), mat, "c")
		for i = 0, 5 do
			local w = (r * 2 + 3) * (1 - i / 6)
			B(w, r * 0.62, w, x, h + 1.2 + r * 0.3 + i * r * 0.6, z, i % 2 == 0 and ct or esc(ct, 0.9), "WoodPlanks", "c")
		end
		for i = 0, 3 do
			local g = i * math.pi / 2 + 0.4
			B(1.6, 3.4, 0.6, x + sin(g) * r, h * 0.7, z + cos(g) * r, 0xffd48a, "Neon", nil, 0, math.deg(g), 0, true)
		end
		if band then
			B(0.4, 9, 0.4, x, h + r * 4 + 3, z, 0x5a4028, "Wood")
			B(5, 3, 0.2, x + 2.6, h + r * 4 + 6, z, band, "Fabric", nil, 0, 0, 0, true)
		end
	end
	local function muro(x1, z1, x2, z2, alt, c, mat)
		local dx, dz = x2 - x1, z2 - z1
		local d = math.sqrt(dx * dx + dz * dz)
		local g = math.deg(math.atan2(dx, dz))
		B(4, alt, d, (x1 + x2) / 2, alt / 2, (z1 + z2) / 2, c, mat, nil, 0, g)
		local n = math.floor(d / 7)
		for i = 0, n do
			local t = (i + 0.5) / (n + 1)
			B(4.4, 2.4, 3.4, x1 + dx * t, alt + 1.2, z1 + dz * t, esc(c, 1.05), mat, nil, 0, g)
		end
	end
	local function portal(x, z, giro, c, nome)
		local ant = base
		base = base * CF(x, 0, z) * CFrame.Angles(0, rad(giro), 0)
		B(16, 1.2, 9, 0, 0.6, 0, 0x7a7680, "Slate")
		for i = 0, 11 do
			local a = i * math.pi / 6
			B(3.7, 2.4, 2.6, sin(a) * 6.6, 8.4 + cos(a) * 6.6, 0, i % 3 == 0 and esc(c, 0.8) or 0x5c5866, "Slate", nil, 0, 0, -i * 30)
		end
		local v = B(11, 0.5, 11, 0, 8.4, 0, c, "Neon", "c", 90, 0, 0, true)
		v.Transparency = 0.35
		v.Name = "Vortice"
		luz(v, c, 24, 1.6)
		local pl = B(12, 2.6, 0.6, 0, 17.2, 0, 0x2c2a34, "Wood")
		texto(pl, nome, 0xffe2a0)
		texto(pl, nome, 0xffe2a0, Enum.NormalId.Back)
		base = ant
		return v
	end
	local function anelPedras(x, z, r, n, alt, c, mat, brilho)
		for i = 0, n - 1 do
			local a = i * 2 * math.pi / n
			local h = alt * (0.8 + (i % 3) * 0.14)
			B(5, h, 3.4, x + sin(a) * r, h / 2, z + cos(a) * r, i % 2 == 0 and c or esc(c, 0.88), mat, nil, 0, math.deg(a))
			if brilho and i % 3 == 0 then
				local p = B(1.6, 2.6, 0.5, x + sin(a) * (r - 1.8), h * 0.65, z + cos(a) * (r - 1.8), brilho, "Neon", nil, 0, math.deg(a), 0, true)
				luz(p, brilho, 18, 1)
			end
		end
	end
	local function fogueira(x, z, c)
		for i = 0, 5 do
			B(1.4, 1.2, 1.4, x + sin(i * 1.05) * 2.4, 0.5, z + cos(i * 1.05) * 2.4, 0x6a6660, "Slate", nil, 0, i * 40)
		end
		local f = B(1.6, 2.4, 1.6, x, 1.6, z, c or 0xff8a2a, "Neon", nil, 0, 45, 0, true)
		luz(f, c or 0xff9a40, 30, 1.8)
		local fo = Instance.new("Fire")
		fo.Size = 6
		fo.Heat = 8
		fo.Parent = f
	end
	local function banca(x, z, giro, c)
		local ant = base
		base = base * CF(x, 0, z) * CFrame.Angles(0, rad(giro), 0)
		B(10, 3.4, 3, 0, 1.7, 0, 0x7a5230, "WoodPlanks")
		for _, sx in { -4.6, 4.6 } do
			B(0.6, 9, 0.6, sx, 4.5, -1.2, 0x5a3a22, "Wood")
			B(0.6, 9, 0.6, sx, 4.5, 4, 0x5a3a22, "Wood")
		end
		for i = 0, 4 do
			B(2.2, 0.4, 7.6, -4.4 + i * 2.2, 9.3, 1.4, i % 2 == 0 and c or 0xf4eee0, "Fabric", nil, -7)
		end
		base = ant
	end
	local function estrada(a: Vector3, b: Vector3, larg, c, mat)
		local ant = base
		base = CF()
		local m = (a + b) / 2
		local d = b - a
		B(larg, 0.5, d.Magnitude, m.X, 0.05, m.Z, c, mat, nil, 0, math.deg(math.atan2(d.X, d.Z)))
		base = ant
	end

	-- ========== chão ==========
	local chao = nova("Chao")
	for _, x in { -800, 800 } do
		for _, z in { -800, 800 } do
			B(1600, 24, 1600, x, -12, z, 0x5f9f45, "Grass")
		end
	end
	local mar = nova("Mar")
	for _, q in { { 0, 2100, 5200, 1000 }, { 0, -2100, 5200, 1000 }, { 2100, 0, 1000, 3200 }, { -2100, 0, 1000, 3200 } } do
		for i = -1, 1 do
			local gx, gz = q[3] > q[4] and q[3] / 3 or q[3], q[3] > q[4] and q[4] or q[4] / 3
			local w = B(gx, 16, gz, q[1] + (q[3] > q[4] and i * gx or 0), -11, q[2] + (q[3] > q[4] and 0 or i * gz), 0x2a7ab0, "SmoothPlastic", nil, 0, 0, 0, true)
			w.Transparency = 0.25
			w.Name = "Agua"
		end
	end
	pasta = chao
	for i, r in Dados.REINOS do
		base = Mapa.lugar(i)
		local d = B(Mapa.RAIO * 2, 24, Mapa.RAIO * 2, 0, -11.9, 0, r.chao[2], r.chao[1], "c")
		d.Name = "Reino" .. i
	end
	base = CF()
	B(360, 24, 360, 0, -11.9, 0, 0x74a858, "Grass", "c").Name = "Centro"
	B(260, 24, 260, Mapa.COVIL.X, -11.8, Mapa.COVIL.Z, 0x4a2c28, "Basalt", "c").Name = "Covil"

	-- ========== região central ==========
	nova("Central")
	B(110, 1, 110, 0, 0.1, 0, 0xa8a296, "Cobblestone", "c")
	B(60, 1.1, 60, 0, 0.35, 0, 0xc4bca8, "Pavement", "c")
	-- torre da Bruxa no meio
	torre(0, 0, 13, 62, 0x8a8498, 0x5a2f8a, "Cobblestone", 0xd8a83a)
	torre(17, 6, 5, 34, 0x8a8498, 0x5a2f8a, "Cobblestone")
	torre(-15, 9, 4.4, 26, 0x8a8498, 0x5a2f8a, "Cobblestone")
	B(7, 11, 2, 0, 5.5, -13, 0x4a2f1c, "WoodPlanks")
	B(9.4, 1.6, 3, 0, 11.6, -13, 0xd8a83a, "Metal")
	for i = 0, 7 do
		local a = i * math.pi / 4 + 0.4
		local orbe = B(2.4, 2.4, 2.4, sin(a) * 20, 30 + (i % 3) * 7, cos(a) * 20, 0xb07aff, "Neon", "e", 0, 0, 0, true)
		orbe.Name = "Orbe"
	end
	local portais = Instance.new("Folder")
	portais.Name = "Portais"
	portais.Parent = raiz
	-- marca invisível que o jogo usa para o teleporte
	local function gatilho(cf: CFrame, destino: string)
		local g = Instance.new("Part")
		g.Name = destino
		g.Size = V3(10, 11, 3)
		g.Transparency = 1
		g.Anchored = true
		g.CanCollide = false
		g.CFrame = cf * CF(0, 7.5, 0)
		g.Parent = portais
	end
	for i, r in Dados.REINOS do
		local g = math.pi / 2 + (i - 1) * 2 * math.pi / #Dados.REINOS
		local x, z = cos(g) * 118, sin(g) * 118
		local giro = 90 - math.deg(g)
		portal(x, z, giro, r.chao and Dados.REINOS[i].cor or 0, r.n)
		gatilho(CF(x, 0, z) * CFrame.Angles(0, rad(giro), 0), "P" .. i)
		estrada(V3(cos(g) * 54, 0, sin(g) * 54), V3(cos(g) * 111, 0, sin(g) * 111), 9, 0xb0a88f, "Cobblestone")
		estrada(V3(cos(g) * 128, 0, sin(g) * 128), V3(cos(g) * (Mapa.ANEL - 120), 0, sin(g) * (Mapa.ANEL - 120)), 14, 0x9a7a52, "Ground")
	end
	-- arena de jogador contra jogador
	do
		local c = Mapa.PVP
		B(70, 1, 70, c.X, 0.2, c.Z, 0xd8bc88, "Sand", "c").Name = "PVP"
		anelPedras(c.X, c.Z, 38, 22, 9, 0xb09a74, "Sandstone", 0xff5a3a)
		for i = 0, 5 do
			local a = i * math.pi / 3
			B(0.6, 16, 0.6, c.X + sin(a) * 42, 8, c.Z + cos(a) * 42, 0x5a3a22, "Wood")
			B(4, 7, 0.3, c.X + sin(a) * 42, 12, c.Z + cos(a) * 42 - 0.5, i % 2 == 0 and 0xb02a2a or 0xd8a83a, "Fabric", nil, 0, math.deg(a), 0, true)
		end
	end
	for i = 0, 25 do
		local a, d = rnd(0, 6.28), rnd(140, 172)
		ARV.carvalho(cos(a) * d, sin(a) * d, rnd(0.9, 1.3))
	end
	for i = 0, 9 do
		local a = i * 0.628
		poste(cos(a) * 62, sin(a) * 62)
	end

	-- ========== covil do dragão ==========
	nova("Covil")
	do
		local c = Mapa.COVIL
		anelPedras(c.X, c.Z, 84, 26, 26, 0x2c2224, "Basalt", 0xff5a1a)
		for i = 0, 9 do
			local a, d = i * 0.63, 60 + (i % 3) * 7
			local l = B(16, 0.6, 16, c.X + cos(a) * d, 0.1, c.Z + sin(a) * d, 0xff6a1a, "CrackedLava", "c")
			l.Name = "Lava"
		end
		for i = 0, 11 do
			local a = i * 0.52
			B(10, 40 + (i % 4) * 14, 10, c.X + cos(a) * 104, 16, c.Z + sin(a) * 104, 0x3a2a2a, "Basalt", nil, 14, -math.deg(a) + 90, 0)
		end
		B(14, 3, 14, c.X, 1, c.Z - 58, 0xd8a83a, "Foil", "c")
		for i = 0, 8 do
			B(3, 3, 3, c.X + rnd(-9, 9), 3, c.Z - 58 + rnd(-6, 6), 0xf0c850, "Foil", "e")
		end
		estrada(V3(0, 0, -128), V3(0, 0, -430), 12, 0x6a4a3a, "Ground")
	end

	-- ========== campos entre a Região Central e os reinos ==========
	nova("Campos")
	for i = 1, #Dados.REINOS do
		local g = math.pi / 2 + (i - 0.5) * 2 * math.pi / #Dados.REINOS
		-- serra entre uma estrada e outra
		for q = 0, 3 do
			local d = 470 + q * 120
			local a = g + (q % 2 == 0 and 0.03 or -0.04)
			local t = 90 + q * 34 + (i % 3) * 14
			local m = B(t, t, t, cos(a) * d, -t * 0.2, sin(a) * d, 0x7a7a74, "Rock", "e")
			m.Name = "Morro"
			local v = B(t * 1.25, t * 1.25, t * 1.25, cos(a + 0.05) * d, -t * 0.42, sin(a + 0.05) * d, 0x5f9f45, "Grass", "e")
			v.Name = "Morro"
			if q > 1 then
				local n = B(t * 0.5, t * 0.5, t * 0.5, cos(a) * d, t * 0.08, sin(a) * d, 0xf4faff, "Snow", "e")
				n.Name = "Morro"
			end
		end
		-- cordilheira por trás dos reinos, para o horizonte
		for q = -1, 1 do
			local a = g + q * 0.17
			local t = 190 + ((i + q) % 3) * 40
			local m = B(t, t, t, cos(a) * 1520, -t * 0.16, sin(a) * 1520, 0x7a7a74, "Rock", "e")
			m.Name = "Morro"
			local n = B(t * 0.5, t * 0.5, t * 0.5, cos(a) * 1520, t * 0.13, sin(a) * 1520, 0xf4faff, "Snow", "e")
			n.Name = "Morro"
		end
		-- bosques
		for q = 0, 9 do
			local a = g + rnd(-0.17, 0.17)
			local d = rnd(200, 440)
			if d * math.abs(math.sin(a - g + math.pi / #Dados.REINOS)) > 26 and d * math.abs(math.sin(a - g - math.pi / #Dados.REINOS)) > 26 then
				local x, z = cos(a) * d, sin(a) * d
				if q % 4 == 3 then
					pedra(x, z, rnd(0.8, 1.6), 0x8a8784)
				elseif q % 4 == 2 then
					moita(x, z, rnd(1, 1.6), 0x4f8f3a, ({ 0xf0f0f0, 0xf0c040, 0xd86a9a })[q % 3 + 1])
				else
					ARV[i % 2 == 0 and "pinheiro" or "carvalho"](x, z, rnd(1, 1.6))
				end
			end
		end
	end
	-- Portal das Dez Fases e estábulos
	nova("Aventura")
	portal(Mapa.DEZ.X, Mapa.DEZ.Z, 0, 0xff5a3a, "Portal das Dez Fases")
	base = CF(Mapa.DEZ) * CFrame.Angles(0, rad(22.5), 0)
	anelPedras(0, 0, 19, 8, 8, 0x6a6474, "Slate", 0xff7a3a)
	base = CF()
	B(34, 0.7, 34, Mapa.DEZ.X, 0.1, Mapa.DEZ.Z, 0x8a8496, "Cobblestone", "c")
	local function cavalo(x, z, giro, c, crina)
		local ant = base
		base = base * CF(x, 0, z) * CFrame.Angles(0, rad(giro), 0)
		B(1.9, 2, 4.8, 0, 3.4, 0, c, "Fabric")
		B(1, 2.6, 1.2, 0, 5, -2.7, c, "Fabric", nil, -28)
		B(0.9, 1, 2, 0, 6.2, -3.7, c, "Fabric", nil, 8)
		B(0.35, 2.6, 0.7, 0, 5.3, -2, crina, "Fabric", nil, -28)
		B(0.5, 2.2, 0.5, 0, 3, 2.6, crina, "Fabric", nil, 14)
		for q = 0, 3 do
			B(0.6, 2.8, 0.7, q % 2 == 0 and 0.6 or -0.6, 1.4, q < 2 and -1.7 or 1.7, c, "Fabric")
		end
		base = ant
	end
	for q, p in Mapa.ESTABULO do
		base = q == 1 and Mapa.lugar(1) or CF()
		for _, sx in { -9, 0, 9 } do
			B(0.9, 10, 0.9, p.X + sx, 5, p.Z - 5, 0x5a3a22, "Wood")
			B(0.9, 8, 0.9, p.X + sx, 4, p.Z + 5, 0x5a3a22, "Wood")
		end
		B(22, 0.8, 14, p.X, 9.6, p.Z, 0x8a5a34, "WoodPlanks", nil, 10)
		B(20, 4, 0.6, p.X, 2, p.Z + 5, 0x6a4628, "WoodPlanks")
		B(6, 2, 2.4, p.X + 5, 1, p.Z + 3, 0xd8b050, "Fabric")
		cavalo(p.X - 5, p.Z, 170, 0x8a5630, 0x2a1a10)
		cavalo(p.X + 3, p.Z - 1, 195, 0x2c2a30, 0x111014)
	end
	base = CF()

	-- ========== os reinos ==========
	for i, r in Dados.REINOS do
		nova(r.n)
		base = Mapa.lugar(i)
		local st = r.casa
		local pedraC = ({ [5] = 0xf0ead8, [6] = 0x9a6a4a, [7] = 0x2c2224, [9] = 0xc8c0a8, [10] = 0xc8dcea })[i] or 0x8a8784
		-- praça e ruas
		B(52, 0.6, 52, 0, 0.1, -50, ({ [5] = 0xfaf6ea, [7] = 0x3a2c2a, [8] = 0x4a4458 })[i] or 0xa8a094, i == 5 and "Marble" or "Cobblestone", "c")
		B(12, 0.5, 60, 0, 0.1, -105, 0x9a8a6e, "Cobblestone")
		B(9, 0.5, 170, 0, 0.1, 60, 0x8a7452, "Ground")
		-- casas em volta da praça
		local n = i == 1 and 9 or 7
		for c = 0, n - 1 do
			local a = rad(35 + c * (290 / (n - 1)))
			local x, z = sin(a) * 66, -50 - cos(a) * 60
			local g = math.deg(math.atan2(x, z + 50))
			-- a rua para o fundo do reino passa no meio: ali não vai casa
			if c ~= (n - 1) / 2 then
				casa(x, z, g, st, rnd(17, 21), rnd(15, 18), rnd(9.4, 11))
			end
		end
		for c = 0, 5 do
			local a = c * 1.047 + 0.5
			poste(sin(a) * 30, -50 + cos(a) * 30, ({ [7] = 0xff7a2a, [8] = 0xff5a7a, [9] = 0x5affea, [10] = 0x9ae4ff })[i])
		end
		banca(-40, -44, 90, 0x3a5a8a)
		banca(42, -40, -90, 0xb04a5a)
		B(3, 2.4, 1.6, -31, 1.2, -38, 0x3a3e48, "Metal") -- bigorna
		B(5, 1.2, 1.8, -31, 2.8, -38, 0x4a4e5a, "Metal")
		-- portal de volta ao centro
		portal(Mapa.PORTAL.X, Mapa.PORTAL.Z, 0, 0xb07aff, "Região Central")
		gatilho(base * CF(Mapa.PORTAL), "C" .. i)
		-- arena do guardião
		B(88, 0.8, 88, 0, 0.1, Mapa.ARENA.Z, esc(r.chao[2], 0.72), i == 9 and "Sand" or "Slate", "c")
		anelPedras(0, Mapa.ARENA.Z, 47, 18, 15, pedraC, "Slate", r.cor)
		-- marco no meio da praça
		if i == 1 then
			-- poço
			B(9, 4, 9, 0, 2, -50, 0x9a968e, "Cobblestone", "c")
			B(6.4, 4.1, 6.4, 0, 2.05, -50, 0x2a6a9a, "Glass", "c")
			for _, sx in { -4.4, 4.4 } do
				B(0.8, 9, 0.8, sx, 6, -50, 0x5a3a22, "Wood")
			end
			for _, sx in { -1, 1 } do
				B(6.6, 0.7, 7, sx * 2.6, 11.4, -50, 0x8a4a30, "WoodPlanks", nil, 0, 0, -sx * 32)
			end
			-- castelo atrás da vila
			local P = 0xb8b4ac
			muro(-44, 40, -44, 96, 20, P, "Brick")
			muro(44, 40, 44, 96, 20, P, "Brick")
			muro(-44, 96, 44, 96, 20, P, "Brick")
			muro(-44, 40, -9, 40, 20, P, "Brick")
			muro(9, 40, 44, 40, 20, P, "Brick")
			B(20, 6, 5, 0, 18, 40, P, "Brick")
			for _, q in { { -44, 40 }, { 44, 40 }, { -44, 96 }, { 44, 96 } } do
				torre(q[1], q[2], 7, 32, P, 0x3a5a9a, "Brick", 0xd8a83a)
			end
			B(46, 34, 30, 0, 17, 76, esc(P, 1.05), "Brick")
			torre(-18, 70, 6, 50, P, 0x3a5a9a, "Brick", 0xb02a2a)
			torre(18, 70, 6, 50, P, 0x3a5a9a, "Brick", 0xb02a2a)
			torre(0, 84, 8, 62, P, 0x3a5a9a, "Brick", 0xd8a83a)
			B(9, 13, 1, 0, 6.5, 60.6, 0x5a3a22, "WoodPlanks")
			for _, sx in { -12, 12 } do
				B(4, 14, 0.4, sx, 22, 60.6, 0xb02a2a, "Fabric", nil, 0, 0, 0, true)
				B(4, 1, 0.5, sx, 15, 60.6, 0xd8a83a, "Fabric", nil, 0, 0, 0, true)
			end
			-- paliçada e portão
			for a = 24, 336, 6 do
				local g = rad(a)
				local x, z = sin(g) * 112, -26 - cos(g) * 104
				if z < 30 then
					local h = 12 + (a % 4)
					B(11.4, h, 2.4, x, h / 2, z, a % 12 == 0 and 0x7a5432 or 0x6a4628, "Wood", nil, 0, math.deg(math.atan2(x, z + 26)))
				end
			end
			for _, sx in { -13, 13 } do
				B(6, 22, 6, sx, 11, -128, 0x7a5432, "Wood")
				B(8, 1.4, 8, sx, 22.6, -128, 0x5a3a22, "WoodPlanks")
				B(5, 4, 5, sx, 25, -128, 0xd8b050, "WoodPlanks")
			end
			B(32, 3, 3, 0, 18, -128, 0x5a3a22, "Wood")
			local pl = B(16, 4, 0.8, 0, 14.5, -129, 0x4a3018, "WoodPlanks")
			texto(pl, "BARROVELHO", 0xffe2a0)
		elseif i == 2 then
			fogueira(0, -50)
			for q = 0, 5 do
				local a = q * 1.047
				B(1.6, 14, 1.6, sin(a) * 14, 7, -50 + cos(a) * 14, 0xf0e4cc, "SmoothPlastic", nil, 14, math.deg(a) + 180)
			end
			B(26, 18, 22, 0, 6, 60, 0x8a7a5a, "Rock", nil, 8, 14, 5)
			B(10, 10, 2, 0, 4, 47, 0x1c1410, "Slate")
		elseif i == 3 then
			B(16, 74, 16, 0, 37, 62, 0x5a4028, "Wood", "c")
			for q = 0, 6 do
				local a = q * 0.9
				B(40, 40, 40, sin(a) * 20, 78 + (q % 2) * 12, 62 + cos(a) * 20, q % 2 == 0 and 0x2f8a4a or 0x3a9a58, "LeafyGrass", "e", 0, 0, 0, true)
				B(5, 10, 14, sin(a) * 10, 3, 62 + cos(a) * 10, 0x5a4028, "Wood", "w", 0, math.deg(a) + 180)
				luz(B(2, 2, 2, sin(a) * 12, 24 + q * 5, 62 + cos(a) * 12, 0xb8ff8a, "Neon", "e", 0, 0, 0, true), 0xb8ff8a, 20, 1)
			end
			cristal(0, -50, 1.4, 0x8affb0)
		elseif i == 4 then
			B(70, 52, 30, 0, 22, 84, 0x6a6662, "Slate", nil, -8, 0, 0)
			B(16, 20, 4, 0, 10, 66, 0x2a2420, "Slate")
			for _, sx in { -10, 10 } do
				B(5, 24, 6, sx, 12, 65, 0xc89a4a, "Metal")
				luz(B(2.4, 3, 2.4, sx, 25, 65, 0xff9a3a, "Neon", nil, 0, 0, 0, true), 0xff9a3a, 30, 1.8)
			end
			B(26, 4, 7, 0, 25, 65, 0xc89a4a, "Metal")
			B(9, 5, 5, 0, 2.5, -50, 0x3a3e48, "Metal")
			B(14, 3, 6, 0, 6.4, -50, 0x5a606e, "Metal")
			B(1.4, 14, 1.4, 6, 12, -50, 0x7a4e2a, "Wood", nil, 0, 0, 24)
			B(7, 4.4, 4.4, 3.2, 18.4, -50, 0x8a909c, "Metal", nil, 0, 0, 24)
		elseif i == 5 then
			for q = 0, 11 do
				local a = q * 0.5236
				B(3, 26, 3, sin(a) * 30, 13, 66 + cos(a) * 30, 0xfaf6ea, "Marble", "c")
				B(4.4, 1.6, 4.4, sin(a) * 30, 26.6, 66 + cos(a) * 30, 0xe8c050, "Metal", "c")
			end
			B(68, 3, 68, 0, 28.6, 66, 0xfaf6ea, "Marble", "c")
			for q = 0, 5 do
				local w = 58 - q * 10
				B(w, 4, w, 0, 31 + q * 4, 66, q % 2 == 0 and 0xe8c050 or 0xf0d070, "Metal", "c")
			end
			luz(B(6, 6, 6, 0, 12, 66, 0xfff0b0, "Neon", "e", 0, 0, 0, true), 0xfff0b0, 50, 2)
			for q = 0, 8 do
				local a = q * 0.7
				local y = 34 + (q % 4) * 11
				B(26, 5, 20, sin(a) * 150, y, cos(a) * 150, 0xffffff, "Foil", nil, 0, q * 40, 0, true).Transparency = 0.2
				B(18, 9, 16, sin(a) * 150 + 5, y + 3, cos(a) * 150, 0xffffff, "Foil", nil, 0, q * 40 + 20, 0, true).Transparency = 0.2
			end
			B(8, 12, 8, 0, 6, -50, 0xe8c050, "Metal", "c")
			B(5, 9, 5, 0, 15, -50, 0xfaf6ea, "Marble", "c")
			luz(B(5, 5, 5, 0, 22, -50, 0xffe89a, "Neon", "e"), 0xffe89a, 40, 1.8)
		elseif i == 6 then
			for q = 0, 6 do
				local w = 110 - q * 14
				B(w, 12, w, -40, q * 11, 78, q % 2 == 0 and 0x6a4a3a or 0x5a3c30, "Basalt", "c")
			end
			B(20, 3, 20, -40, 72.6, 78, 0xff6a1a, "Neon", "c")
			for q = 0, 2 do
				B(5, 70, 2, -40 + sin(q * 2) * 32, 34, 78 + cos(q * 2) * 32, 0xff7a2a, "CrackedLava", nil, -26, math.deg(q * 2), 0, true)
			end
			for q = 0, 6 do
				B(3.4 - q * 0.3, 16, 3.4 - q * 0.3, 44 + (q % 2) * 8, 8, 40 + q * 8, 0xf0e4cc, "SmoothPlastic", nil, 0, 0, q % 2 == 0 and -22 or 22)
			end
			fogueira(0, -50, 0xff6a2a)
		elseif i == 7 then
			for q = 0, 11 do
				local a, d = rnd(0, 6.28), rnd(120, 250)
				local l = B(rnd(18, 34), 0.7, rnd(16, 30), cos(a) * d, 0.05, sin(a) * d, 0xff6a1a, "CrackedLava", nil, 0, q * 33)
				l.Name = "Lava"
				luz(l, 0xff6a1a, 24, 1)
			end
			torre(-24, 74, 8, 58, 0x3a2826, 0xa02a1a, "Basalt", 0xff5a1a)
			torre(24, 74, 8, 58, 0x3a2826, 0xa02a1a, "Basalt", 0xff5a1a)
			B(44, 38, 20, 0, 19, 80, 0x3a2826, "Basalt")
			B(12, 18, 2, 0, 9, 69.6, 0xff5a1a, "Neon")
			for q = -2, 2 do
				B(3, 16, 3, q * 9, 44, 80, 0x241a18, "Basalt", nil, 0, 45, q * 6)
			end
			fogueira(0, -50, 0xff4a1a)
		elseif i == 8 then
			B(40, 44, 26, 0, 22, 84, 0x3a3448, "Brick")
			for _, q in { { -24, 74, 66 }, { 24, 74, 58 }, { 0, 92, 82 } } do
				torre(q[1], q[2], 7, q[3], 0x3a3448, 0x5a1a2a, "Brick", 0x8a1a2a)
			end
			B(10, 14, 1, 0, 7, 70.6, 0x241a20, "WoodPlanks")
			luz(B(9, 9, 0.8, 0, 28, 70.5, 0xd02a4a, "Neon", nil, 0, 0, 45), 0xd02a4a, 40, 1.6)
			for q = 0, 13 do
				B(3, 5, 1, -90 + (q % 5) * 11, 2.2, 30 + math.floor(q / 5) * 14, 0x7a7888, "Slate", nil, rnd(-8, 8), rnd(-14, 14), rnd(-6, 6))
			end
			B(10, 3, 10, 0, 1.5, -50, 0x4a4458, "Brick", "c")
			B(7, 3.1, 7, 0, 1.55, -50, 0xa01a2a, "Glass", "c")
		elseif i == 9 then
			for _, q in { { -110, 40, 90 }, { 120, 30, 80 }, { 60, 80, 60 } } do
				local a = B(q[3], 10, q[3], q[1], -4.7, q[2], 0x3ab0d8, "Glass", "c", 0, 0, 0, true)
				a.Name = "Lagoa"
				a.Transparency = 0.2
			end
			for q = 0, 5 do
				local w = 34 - q * 5
				B(w, 8, w, 0, 4 + q * 7.4, 66, q % 2 == 0 and 0xd8f0ec or 0xf0b0b8, "Limestone", "c", 0, 0, 0)
			end
			luz(B(6, 6, 6, 0, 50, 66, 0x5affea, "Neon", "e"), 0x5affea, 60, 2)
			B(10, 3, 10, 0, 1.5, -50, 0xd8f0ec, "Limestone", "c")
			B(6, 6, 6, 0, 6, -50, 0xf8f0ff, "Neon", "e")
		elseif i == 10 then
			B(18, 24, 60, 0, 10, 74, 0x7a5638, "WoodPlanks")
			for _, sx in { -1, 1 } do
				B(22, 1.6, 66, sx * 7, 26, 74, 0xe6f0f6, "Snow", nil, 0, 0, -sx * 52)
				B(1.4, 12, 1.4, sx * 4, 40, 42, 0x7a5638, "Wood", nil, 0, 0, -sx * 26)
			end
			B(8, 11, 1, 0, 5.5, 43.6, 0x4a3018, "WoodPlanks")
			fogueira(0, -50, 0x6ac8ff)
			for q = 0, 9 do
				local a, d = rnd(0, 6.28), rnd(150, 250)
				cristal(cos(a) * d, sin(a) * d, rnd(1.2, 2.4), 0x9ae4ff)
			end
		elseif i == 11 then
			-- trono e machado de gigante
			B(40, 12, 30, 0, 6, 84, 0x7a6e60, "Slate")
			B(40, 60, 8, 0, 34, 98, 0x7a6e60, "Slate")
			for _, sx in { -17, 17 } do
				B(7, 22, 26, sx, 22, 84, 0x6a5e52, "Slate")
			end
			B(4, 90, 4, -74, 38, 30, 0x5a4028, "Wood", nil, 0, 0, 24)
			B(4, 34, 26, -92, 74, 30, 0x9aa0ac, "Metal", nil, 0, 0, 24)
			fogueira(0, -50)
			for q = 0, 7 do
				local a = q * 0.785 + 0.2
				B(46, 90 + (q % 3) * 26, 40, cos(a) * 262, 26, sin(a) * 262, 0x7a7468, "Rock", nil, 12, -math.deg(a) + 90, (q % 2) * 10 - 5)
				B(26, 16, 24, cos(a) * 262, 78 + (q % 3) * 14, sin(a) * 262, 0xf0f6fa, "Snow", nil, 12, -math.deg(a) + 90, 0)
			end
		end
		-- torre de quinze andares
		local tq = Dados.TORRES[i]
		if tq then
			local ant = base
			base = Mapa.TORRE(i)
			local t = tq.tm
			torre(0, 0, 11, 92, t[2], esc(t[1], 0.8), t[4], r.cor)
			for q = 1, 4 do
				B(24.6, 1.6, 24.6, 0, q * 18, 0, esc(t[2], 0.78), t[4], "c")
				for w = 0, 3 do
					local a = w * 1.571 + q * 0.5
					B(1.8, 4, 0.6, sin(a) * 11, q * 18 - 8, cos(a) * 11, t[3], "Neon", nil, 0, math.deg(a), 0, true)
				end
			end
			B(9, 12, 3, 0, 6, -10.6, esc(t[1], 0.7), t[4])
			luz(B(6, 9, 0.6, 0, 4.6, -12.2, t[3], "Neon", nil, 0, 0, 0, true), t[3], 26, 1.4)
			texto(B(15, 2.8, 0.6, 0, 13.6, -12.2, 0x2c2a34, "Wood"), tq.n, 0xffe2a0)
			B(18, 0.8, 12, 0, 0.2, -14, esc(t[1], 1.1), "Cobblestone")
			base = ant
		end
		-- morros nas bordas, árvores e pedras longe das ruas
		for q = 0, 7 do
			local a = q * 0.785 + 0.39
			local d = rnd(222, 262)
			local x, z = cos(a) * d, sin(a) * d
			if not (math.abs(x) < 70 and (z > 120 or z < -120)) then
				local t = rnd(46, 78)
				local m = B(t, t, t, x, -t * 0.32, z, esc(r.chao[2], 0.94), r.chao[1], "e")
				m.Name = "Morro"
			end
		end
		local feitas, tent = 0, 0
		local alvo = i == 3 and 46 or i == 5 and 26 or 38
		while feitas < alvo and tent < 400 do
			tent += 1
			local a, d = rnd(0, 6.283), math.sqrt(rnd()) * 272
			local x, z = cos(a) * d, sin(a) * d
			local ok = math.abs(x) > 16 and (x * x + (z + 40) ^ 2) > 118 ^ 2 and (x * x + (z - 200) ^ 2) > 64 ^ 2 and not (math.abs(x) < 104 and z > 0 and z < 130)
			for _, c in Mapa.CAMPOS do
				if (x - c.X) ^ 2 + (z - c.Z) ^ 2 < 26 ^ 2 then
					ok = false
				end
			end
			if (x - Mapa.PORTAL.X) ^ 2 + (z - Mapa.PORTAL.Z) ^ 2 < 24 ^ 2 then
				ok = false
			end
			if ok then
				feitas += 1
				if feitas % 3 == 0 and i ~= 7 and i ~= 6 and i ~= 10 then
					moita(x + 9, z + 5, rnd(0.9, 1.5), ({ [2] = 0x8aa040, [3] = 0x2f7a44, [5] = 0xe8bc4a, [8] = 0x3a3450, [9] = 0x3ab09a })[i] or 0x4f8f3a, ({ [3] = 0xb8d0ff, [8] = 0xb01a3a, [9] = 0xf07a8a })[i] or 0xf0e0a0)
				end
				if feitas % 5 == 0 then
					pedra(x, z, rnd(0.8, 1.7), pedraC, "Slate")
				else
					ARV[r.arv](x, z, rnd(0.8, 1.35))
				end
			end
		end
		-- tendas e fogueira nos acampamentos
		for q, c in Mapa.CAMPOS do
			if q % 2 == 1 and i ~= 5 and i ~= 9 then
				fogueira(c.X, c.Z, ({ [8] = 0x9a5aff, [10] = 0x6ac8ff })[i])
			end
			B(1, 9, 1, c.X + 13, 4.5, c.Z + 9, 0x4a3422, "Wood")
			B(4, 3, 0.2, c.X + 15, 7.4, c.Z + 9, 0x8a1c1c, "Fabric", nil, 0, 0, 0, true)
		end
	end
	base = CF()
	raiz.Parent = pai
	return raiz
end

-- troca o chão de peças pelo terreno de verdade do Roblox (relevo macio, água e grama)
function Mapa.terreno(mapa: Instance, T: Terrain)
	local TROCA = { Marble = "Limestone" }
	local function mat(p: BasePart)
		local n = p.Material.Name
		return (Enum.Material :: any)[TROCA[n] or n]
	end
	T:SetMaterialColor(Enum.Material.Grass, Color3.fromRGB(96, 146, 66))
	T:SetMaterialColor(Enum.Material.LeafyGrass, Color3.fromRGB(58, 122, 66))
	T:SetMaterialColor(Enum.Material.Limestone, Color3.fromRGB(232, 224, 200))
	T:SetMaterialColor(Enum.Material.Basalt, Color3.fromRGB(70, 46, 42))
	T:SetMaterialColor(Enum.Material.Ground, Color3.fromRGB(72, 62, 86))
	T:SetMaterialColor(Enum.Material.Sandstone, Color3.fromRGB(142, 100, 74))
	T.WaterColor = Color3.fromRGB(38, 128, 168)
	T.WaterTransparency = 0.62
	T.WaterReflectance = 0.85
	T.WaterWaveSize = 0.18
	T.WaterWaveSpeed = 12
	local feito = {}
	local chao = mapa:FindFirstChild("Chao")
	if chao then
		for _, p in chao:GetChildren() do
			if p:IsA("BasePart") then
				if p.Size.X > 1000 then
					T:FillBlock(CFrame.new(p.Position), p.Size, mat(p))
				else
					T:FillCylinder(CFrame.new(p.Position.X, -12, p.Position.Z), 24, p.Size.Y / 2, mat(p))
				end
				table.insert(feito, p)
				task.wait()
			end
		end
	end
	local mar = mapa:FindFirstChild("Mar")
	if mar then
		for _, p in mar:GetChildren() do
			if p:IsA("BasePart") then
				T:FillBlock(p.CFrame, p.Size, Enum.Material.Water)
				table.insert(feito, p)
				task.wait()
			end
		end
	end
	for _, p in mapa:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name == "Morro" then
				T:FillBall(p.Position, p.Size.X / 2, mat(p))
				table.insert(feito, p)
			elseif p.Name == "Lagoa" then
				T:FillCylinder(CFrame.new(p.Position.X, -5, p.Position.Z), 10, p.Size.Y / 2, Enum.Material.Water)
				table.insert(feito, p)
			end
		end
	end
	for _, p in feito do
		p:Destroy()
	end
end
return Mapa
