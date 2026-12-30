-- O mapa: o continente ilustrado do site, com a Região Central no ponto zero
local Dados = require(script.Parent.Dados)
local Cont = require(script.Parent.Continente)
local Mapa = {}
local CF, V3, rad, sin, cos = CFrame.new, Vector3.new, math.rad, math.sin, math.cos
Mapa.CONT = Cont

-- lê uma lista de números separados por vírgula
local function nums(t: string): { number }
	local o = {}
	for v in t:gmatch("[%-%d%.]+") do
		table.insert(o, tonumber(v) :: number)
	end
	return o
end
-- chão de cada letra do continente: material e cor
Mapa.SOLO = {
	g = { "Grass", 0x5f9f45 }, o = { "Grass", 0x788c40 }, f = { "Grass", 0x72a84e }, c = { "LeafyGrass", 0x54743a },
	k = { "LeafyGrass", 0x34684a }, s = { "LeafyGrass", 0x2c7543 }, e = { "Mud", 0xb8743a }, y = { "Ground", 0xceb454 },
	a = { "Sand", 0xe2c88c }, A = { "Marble", 0xe6e0c8 }, t = { "Sand", 0xe0cc98 }, b = { "Sandstone", 0x8a6048 },
	d = { "Slate", 0x6a4c40 }, l = { "Basalt", 0x4a2c28 }, v = { "Asphalt", 0x4a4460 }, n = { "Snow", 0xe8f2f8 },
	i = { "Snow", 0xdce8f0 }, j = { "Rock", 0x8a8070 }, m = { "Rock", 0x6e645a },
} :: any
-- pedaços do chão: letra, x, z, largura e fundura (em quadrados do continente)
function Mapa.chao(f: (string, number, number, number, number) -> ())
	for q in Cont.CHAO:gmatch("%S+") do
		local v = nums(q)
		f(q:sub(1, 1), v[1], v[2], v[3], v[4])
	end
end
-- onde fica cada reino; a entrada olha para a Região Central
function Mapa.lugar(i: number): CFrame
	local q = Cont.LUGAR[i]
	return CFrame.lookAt(V3(q[1], 0, q[2]), V3(0, 0, 0))
end
local Lug = require(script.Parent.Lugares)
Mapa.L = Lug
Mapa.COVIL = V3(Cont.COVIL[1], 0, Cont.COVIL[2])
Mapa.PVP, Mapa.DEZ = Lug[0].pvp, Lug[0].dez
Mapa.DENTRO, Mapa.CENTRO = 318, 286 -- até onde vai cada reino e a Região Central
-- lugares com música própria: a vila ninja, o Vale das Penas e a Grande Forja
Mapa.VILAN, Mapa.VALE, Mapa.FORJA = V3(-180, 0, -125), V3(-242, 0, -15), V3(0, 0, 0)
-- o que se mexe no ar de cada reino e só aparece na tela de quem está perto: {reino, ponto, tamanho da boca, como é}
local CINZA = { tex = "fumaca", c = 0x4a4248, c2 = 0x8a8088, s = 14, s2 = 46, v = 9, vel = 17, ab = 9, ac = 1.5, n = 9, tr = 0.35, longe = 1100 }
local BRASA = { tex = "brilho", c = 0xffd060, c2 = 0xff4a10, s = 1.6, s2 = 0.4, v = 2.6, vel = 46, ab = 24, ac = -30, n = 34, luz = 1, tr = 0, longe = 700 }
local FOGO = { tex = "fogo", c = 0xffa040, c2 = 0xff3a10, s = 9, s2 = 3, v = 1.6, vel = 12, ab = 14, ac = 6, n = 22, luz = 1, tr = 0.2, longe = 700 }
local CHUVISCO = { tex = "fumaca", c = 0xe8f8ff, s = 5, s2 = 11, v = 2.6, vel = 5, ab = 60, n = 14, tr = 0.72, longe = 320 }
local LAREIRA = { tex = "fumaca", c = 0x9a949a, s = 1.6, s2 = 6, v = 5, vel = 6, ab = 8, ac = 0.8, n = 5, tr = 0.6, longe = 300 }
local FAGULHA = { tex = "brilho", c = 0xffc050, c2 = 0xff6a20, s = 0.5, s2 = 0.1, v = 1.8, vel = 12, ab = 40, ac = -6, n = 16, luz = 1, tr = 0, longe = 260 }
local BOLHAS = { tex = "brilho", c = 0xd0faff, s = 0.8, s2 = 1.3, v = 6, vel = 6, ab = 5, n = 9, luz = 0.7, tr = 0.3, longe = 320 }
local VAGA = { tex = "brilho", c = 0xc890ff, c2 = 0x7a4aff, s = 0.9, s2 = 0.3, v = 5, vel = 3, ab = 40, ac = 0.6, n = 14, luz = 1, tr = 0.1, longe = 340 }
local PETALA = { tex = "brilho", c = 0xffa8c8, s = 0.7, s2 = 0.5, v = 7, vel = 2.4, ab = 40, ac = -0.6, n = 12, tr = 0.1, longe = 260, baixo = true }
Mapa.VIDA = {
	{ 1, V3(-150, 60, -247), V3(16, 2, 16), CINZA }, { 1, V3(-150, 60, -247), V3(14, 2, 14), BRASA }, { 1, V3(-150, 59, -247), V3(16, 2, 16), FOGO },
	{ 7, V3(55, 142, 245), V3(26, 2, 26), CINZA }, { 7, V3(55, 142, 245), V3(20, 2, 20), BRASA }, { 7, V3(55, 138, 245), V3(24, 2, 24), FOGO },
	{ 2, V3(-70, 2, 258), V3(16, 2, 8), CHUVISCO }, { 3, V3(-160, -2, -20), V3(10, 2, 16), CHUVISCO }, { 4, V3(0, 14, 0), V3(14, 2, 14), FAGULHA }, { 4, V3(0, 34, 0), V3(8, 2, 8), LAREIRA },
	{ 9, V3(0, -4, -60), V3(60, 2, 60), BOLHAS }, { 9, V3(-115, -4, 45), V3(40, 2, 40), BOLHAS }, { 9, V3(120, -4, 35), V3(40, 2, 40), BOLHAS }, { 9, V3(0, -4, 95), V3(70, 2, 40), BOLHAS },
	{ 0, V3(0, 3, 0), V3(90, 2, 90), VAGA }, { 0, V3(0, 60, 0), V3(20, 20, 20), VAGA }, { 0, V3(145, 6, 15), V3(16, 8, 16), VAGA },
	{ 8, V3(-180, 26, -125), V3(80, 4, 80), PETALA },
}
-- posição no mundo de um ponto do reino
function Mapa.ponto(i: number, l: Vector3): Vector3
	return i == 0 and l or (Mapa.lugar(i) * CF(l)).Position
end
-- lugar com nome: "arena", "portal", "inicio", "poco"…
function Mapa.loc(i: number, nome: string): Vector3
	return Mapa.ponto(i, Lug[i][nome])
end
-- portal de cada reino na Região Central
function Mapa.roda(i: number): Vector3
	return Lug[0].portais[i]
end
-- porta da torre de quinze andares (a frente é -Z)
function Mapa.TORRE(i: number): CFrame
	local t = Lug[i].torre
	local p = V3(t[1], t[2], t[3])
	return Mapa.lugar(i) * CFrame.lookAt(p, p + V3(t[4], 0, t[5]))
end
-- relevo copiado do site: altura do chão num ponto do reino
local COD = {}
for q, c in { "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_~" } do
	for e = 1, 64 do
		COD[c:byte(e)] = e - 1
	end
end
local REL: any = {}
local function relevo(i: number): any
	if not REL[i] then
		local q = require((script.Parent :: any)["Relevo" .. i])
		local h = table.create(q.n * q.n, 0)
		for e = 1, q.n * q.n do
			local x, y = q.h:byte(e * 2 - 1, e * 2)
			h[e] = (COD[x] * 64 + COD[y] - 800) / 4
		end
		REL[i] = { n = q.n, h = h, m = q.m, agua = q.agua, tipo = q.tipo, cor = q.cor }
	end
	return REL[i]
end
local function altura(r: any, x: number, z: number): (number, number)
	local n = r.n
	local u, v = math.clamp(x / 6 + (n - 1) / 2, 0, n - 1.001), math.clamp(z / 6 + (n - 1) / 2, 0, n - 1.001)
	local a, b = math.floor(u), math.floor(v)
	local f, g = u - a, v - b
	local e = b * n + a + 1
	local h = r.h
	local perto = e + (f > 0.5 and 1 or 0) + (g > 0.5 and n or 0)
	if r.tipo == "ilha" then
		-- a beira da ilha é um corte, não uma ladeira
		return h[perto], perto
	end
	return (h[e] * (1 - f) + h[e + 1] * f) * (1 - g) + (h[e + n] * (1 - f) + h[e + n + 1] * f) * g, perto
end
function Mapa.altura(i: number, x: number, z: number): number
	return i == 0 and 0 or altura(relevo(i), x, z)
end
-- ponto no chão do reino, já com a altura certa
function Mapa.chaoEm(i: number, l: Vector3): Vector3
	return Mapa.ponto(i, V3(l.X, Mapa.altura(i, l.X, l.Z), l.Z))
end

-- moradores: {reino, id, nome, tipo, posição, roupa, raça}
function Mapa.moradores()
	local v, c = Lug[1].npc, Lug[0].npc
	local L = {
		{ 1, "chefe", "Chefe da Aldeia", "fala", v.chefe, "nobre", "humano" },
		{ 1, "ferreiro", "Ferreiro", "armas", v.ferreiro, "c_guerreiro", "anao" },
		{ 1, "costureira", "Costureira", "roupas", v.costureira, "campones", "humano" },
		{ 1, "guarda", "Guarda", "fala", v.guarda, "cavaleiro", "humano" },
		{ 1, "guarda", "Guarda", "fala", v.guarda2, "cavaleiro", "humano" },
		{ 1, "aldeao", "Aldeão", "fala", v.aldeao1, "campones", "humano" },
		{ 1, "aldeao", "Aldeã", "fala", v.aldeao2, "comum", "humano" },
		{ 1, "aldeao", "Padeira", "fala", v.aldeao3, "comum", "humano" },
		{ 0, "bruxa", "Bruxa dos Nove Reinos", "fala", c.bruxa, "c_mago", "elfo" },
		{ 0, "arena", "Juiz da Arena", "arena", c.arena, "torneio", "humano" },
		{ 1, "cavalos", "Cavalariço", "cavalos", v.cavalos, "campones", "humano" },
		{ 0, "cavalos", "Cavalariço", "cavalos", c.cavalos, "viajante", "humano" },
		{ 1, "prumo", "Mestre Prumo", "prumo", v.prumo, "viajante", "anao" },
		{ 4, "escudo", "Mestre do Escudo", "mestre", Lug[4].npc.escudo, "templario", "humano" },
	}
	local R = { "humano", "fera", "elfo", "anao", "anjo", "dragao", "demonio", "vampiro", "peixe", "humano", "anao" }
	local G = { "cavaleiro", "barbaro", "cacador", "exilado", "clerigo", "draconico", "negro", "nobre", "comum", "norte", "barbaro" }
	for i = 2, #Dados.REINOS do
		local n = Lug[i].npc
		table.insert(L, { i, "ferreiro", i == 4 and "Balgrim, o Ferreiro" or "Ferreiro", "armas", n.ferreiro, "c_guerreiro", i == 4 and "anao" or R[i] })
		table.insert(L, { i, "costureira", "Costureira", "roupas", n.costureira, "viajante", R[i] })
		table.insert(L, { i, "guarda", "Guarda de " .. Dados.REINOS[i].n, "fala", n.guarda, G[i], R[i] })
		if n.guarda2 then
			table.insert(L, { i, "guarda", "Guarda de " .. Dados.REINOS[i].n, "fala", n.guarda2, G[i], R[i] })
		end
		table.insert(L, { i, "aldeao", "Morador", "fala", n.aldeao, "comum", R[i] })
		local q = Dados.PEDIDOS[i]
		if q then
			table.insert(L, { i, tostring(i), q.compra, "compra", n.compra, "viajante", R[i] })
			table.insert(L, { i, tostring(i), q.npc, "pedido", n.pedido, G[i], R[i] })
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
	local L_ = Cont.LADO
	local X0, Z0, LX, LZ = Cont.X0, Cont.Z0, Cont.NX * L_, Cont.NZ * L_
	nova("Chao")
	local seco = {}
	Mapa.chao(function(k, i, j, w, h)
		local q = Mapa.SOLO[k]
		-- a areia da praia fica um pouco mais baixa
		B(w * L_, 24, h * L_, X0 + (i + w / 2) * L_, k == "t" and -12.4 or -12, Z0 + (j + h / 2) * L_, q[2], q[1])
		for a = i, i + w - 1 do
			for b = j, j + h - 1 do
				seco[a * 1000 + b] = true
			end
		end
	end)
	-- cantos em triângulo: arredondam a costa
	for t in Cont.CANTO:gmatch("%S+") do
		local v = nums(t)
		local k = t:sub(1, 1)
		local q = Mapa.SOLO[k]
		local p = B(24, L_, L_, 0, 0, 0, q[2], q[1], "w")
		p.CFrame = CFrame.fromMatrix(V3(X0 + (v[1] + 0.5) * L_, k == "t" and -12.36 or -11.96, Z0 + (v[2] + 0.5) * L_), V3(0, -v[3] * v[4], 0), V3(0, 0, -v[4]), V3(v[3], 0, 0))
	end
	-- mar em volta, com fundo de areia e um limite invisível
	nova("Mar")
	local PX, PZ = math.ceil((LX + 600) / 640), math.ceil((LZ + 600) / 640)
	for a = 0, PX - 1 do
		for b = 0, PZ - 1 do
			local x, z = X0 - 300 + (a + 0.5) * 640, Z0 - 300 + (b + 0.5) * 640
			local molhado = false
			for c = math.floor((x - 320 - X0) / L_), math.floor((x + 319 - X0) / L_) do
				for d = math.floor((z - 320 - Z0) / L_), math.floor((z + 319 - Z0) / L_) do
					if not seco[c * 1000 + d] or c < 0 or d < 0 then
						molhado = true
						break
					end
				end
				if molhado then
					break
				end
			end
			if molhado then
				local w = B(640, 16, 640, x, -11, z, 0x2a7ab0, "SmoothPlastic", nil, 0, 0, 0, true)
				w.Transparency = 0.25
				w.Name = "Agua"
			end
		end
	end
	nova("Fundo")
	local FX, FZ = PX * 640, PZ * 640
	for a = 0, 3 do
		for b = 0, 2 do
			B(FX / 4, 4, FZ / 3, X0 - 300 + (a + 0.5) * FX / 4, -21, Z0 - 300 + (b + 0.5) * FZ / 3, 0x9a8a62, "Sand")
		end
	end
	for _, q in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } } do
		local lado = q[1] ~= 0
		for a = 0, 3 do
			local ao = (a + 0.5) / 4 - 0.5
			local w = B(lado and 6 or FX / 4, 400, lado and FZ / 4 or 6, X0 - 300 + FX / 2 + (lado and q[1] * FX / 2 or ao * FX), 160, Z0 - 300 + FZ / 2 + (lado and ao * FZ or q[2] * FZ / 2), 0xffffff)
			w.Transparency = 1
			w.CastShadow = false
			w.Name = "Limite"
		end
	end

	-- boca de cada masmorra: arco de pedra bruta com um redemoinho e a placa
	local function masmorras(i, L)
		for _, q in Dados.MASM do
			local p = q.k == i and L.masm[q.id]
			if p then
				local w = Mapa.ponto(i, p)
				local fr = i == 0 and V3() or Mapa.ponto(i, V3())
				base = CFrame.lookAt(w, V3(fr.X, w.Y, fr.Z))
				local c = esc(q.t[2], 0.72)
				B(11, 1, 7, 0, 0.2, 0, esc(c, 0.8), q.t[4] == "Marble" and "Marble" or "Slate")
				for n = 0, 8 do
					local a = -20 + n * 27.5
					local x, y = -math.cos(rad(a)) * 4.8, 4.6 + sin(rad(a)) * 4.8
					B(2.4 + n % 3 * 0.3, 2.5, 2.6 + n % 2 * 0.5, x, y, 0, n % 2 == 0 and c or esc(c, 1.14), "Slate", nil, 0, 0, a + (n % 3 - 1) * 9)
				end
				local v = B(8.2, 0.4, 8.2, 0, 4.6, 0, q.cor, "Neon", "c", 90, 0, 0, true)
				v.Transparency = 0.3
				v.Name = "Vortice"
				luz(v, q.cor, 20, 1.6)
				for s = -1, 1, 2 do
					B(0.7, 3.4, 0.7, s * 6.4, 1.8, -2, 0x3a2c22, "Wood")
					luz(B(1, 1.2, 1, s * 6.4, 4, -2, q.cor, "Neon", nil, 0, 45, 0, true), q.cor, 12, 1)
					B(2.6, 1.8, 2.2, s * 7.4, 0.6, 2, c, "Slate", nil, 12, s * 30, 8)
				end
				texto(B(10, 1.8, 0.5, 0, 11.4, -0.6, 0x2c2a34, "Wood"), q.n, 0xffe2a0)
				base = CF()
			end
		end
	end

	-- ========== lugares do site, peça por peça ==========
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
	-- fora dos reinos e da Região Central?
	local function fora(x: number, z: number, m: number): boolean
		if x * x + z * z < (Mapa.CENTRO + m) ^ 2 then
			return false
		end
		for _, q in Cont.LUGAR do
			if (x - q[1]) ^ 2 + (z - q[2]) ^ 2 < (Mapa.DENTRO + m) ^ 2 then
				return false
			end
		end
		return true
	end
	-- as peças só existem na hora de montar o arquivo do jogo
	local Pecas: any = script.Parent:FindFirstChild("Pecas") and require((script.Parent :: any).Pecas) or {}
	local function monta(i: number)
		local lug = i == 0 and CF() or Mapa.lugar(i)
		local acesa: any, nl = {}, 0
		for _, q in Pecas[i] or {} do
			local f = q[1]
			local p: any = Instance.new(f == "w" and "WedgePart" or "Part")
			if f == "C" then
				p.Shape = Enum.PartType.Cylinder
			elseif f == "E" then
				p.Shape = Enum.PartType.Ball
			end
			local t = V3(q[2], q[3], q[4])
			p.Size = t
			p.CFrame = lug * CF(q[5], q[6], q[7], q[8], q[9], q[10], q[11], q[12], q[13], q[14], q[15], q[16])
			p.Color = cor(q[17])
			p.Material = (Enum.Material :: any)[q[18]]
			p.Transparency = q[19]
			p.Anchored = true
			p.CanCollide = q[20] == 0
			if q[19] == 1 or t.Magnitude < 3 then
				p.CastShadow = false
			end
			if q[19] == 1 then
				p.Name = "Piso"
			end
			if f == "S" then
				local e = Instance.new("SpecialMesh")
				e.MeshType = Enum.MeshType.Sphere
				e.Parent = p
			end
			-- lampiões, velas e janelas iluminam de verdade, sem exagero
			if q[18] == "Neon" and nl < 30 and t.Magnitude < 9 then
				local ch = math.floor(q[5] / 22) .. "," .. math.floor(q[7] / 22)
				if not acesa[ch] then
					acesa[ch] = true
					nl += 1
					luz(p, q[17], 24, 1.2)
				end
			end
			p.Parent = pasta
		end
	end
	nova("Central")
	monta(0)
	masmorras(0, Mapa.L[0])
	for i, r in Dados.REINOS do
		local p = Mapa.roda(i)
		local cf = CFrame.lookAt(p, V3())
		local giro = math.deg(math.atan2(-p.X, -p.Z)) + 180
		if i == 1 then
			portal(p.X, p.Z, giro, r.cor, r.n)
		else
			base = cf
			texto(B(14, 2.6, 0.6, 0, i > 9 and 17 or 19.6, -3, 0x2c2a34, "Wood"), r.n, 0xffe2a0)
			base = CF()
		end
		gatilho(cf, "P" .. i)
	end
	-- arena de jogador contra jogador
	do
		local c = Mapa.PVP
		B(70, 1, 70, c.X, 0.2, c.Z, 0xd8bc88, "Sand", "c").Name = "PVP"
		anelPedras(c.X, c.Z, 38, 22, 9, 0x6a6474, "Slate", 0xff5a3a)
		for i = 0, 5 do
			local a = i * math.pi / 3
			B(0.6, 16, 0.6, c.X + sin(a) * 42, 8, c.Z + cos(a) * 42, 0x5a3a22, "Wood")
			B(4, 7, 0.3, c.X + sin(a) * 42, 12, c.Z + cos(a) * 42 - 0.5, i % 2 == 0 and 0xb02a2a or 0xd8a83a, "Fabric", nil, 0, math.deg(a), 0, true)
		end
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
	end

	-- ========== o continente entre os reinos ==========
	nova("Campos")
	-- serras: um cubo de ponta para cima vira um pico de pedra
	local ROCHA = { [0] = { 0x7e523c, "Sandstone" }, { 0x8a8c94, "Rock" }, { 0xbc9e5e, "Sandstone" }, { 0x3c3640, "Basalt" } }
	local function pico(x, z, h, giro, c, mat, lado: number?)
		local a = lado or h * 1.9
		B(a, a, a, x, h - a * 0.866, z, c, mat, nil, -35.264, giro, 45).Name = "Serra"
	end
	local np = 0
	for q in Cont.PICO:gmatch("%S+") do
		local v = nums(q)
		np += 1
		if not fora(v[2], v[3], 30) then
			continue
		end
		local r, h, giro = ROCHA[v[1]], v[4] * 1.15, rnd(0, 120)
		pico(v[2], v[3], h, giro, r[1], r[2])
		local a = rnd(0, 6.28)
		pico(v[2] + cos(a) * h * 0.4, v[3] + sin(a) * h * 0.4, h * 0.72, giro + 60, esc(r[1], 0.9), r[2])
		if v[1] == 1 then
			-- só a ponta fica branca: um cubo menor no alto
			pico(v[2], v[3], h + 2.4, giro, 0xf4faff, "Snow", h * 0.62)
		end
	end
	-- rios e lagos
	for _, l in Cont.RIO do
		local v = nums(l)
		for i = 1, #v - 3, 2 do
			local a, b = V3(v[i], 0, v[i + 1]), V3(v[i + 2], 0, v[i + 3])
			local m, d = (a + b) / 2, b - a
			if not fora(m.X, m.Z, 0) then
				continue
			end
			local w = B(24, 9, d.Magnitude, m.X, -4.3, m.Z, 0x3a9ac8, "Glass", nil, 0, math.deg(math.atan2(d.X, d.Z)), 0, true)
			w.Name = "Rio"
			w.Transparency = 0.15
			if i > 1 then
				local e = B(24, 9.04, 24, a.X, -4.3, a.Z, 0x3a9ac8, "Glass", "c", 0, 0, 0, true)
				e.Name = "Lagoa"
				e.Transparency = 0.15
			end
		end
	end
	for q in Cont.LAGO:gmatch("%S+") do
		local v = nums(q)
		if not fora(v[1], v[2], v[3] * 0.6) then
			continue
		end
		local e = B(v[3] * 2, 9.1, v[3] * 2, v[1], -4.3, v[2], 0x3a9ac8, "Glass", "c", 0, 0, 0, true)
		e.Name = "Lagoa"
		e.Transparency = 0.15
		for i = 0, 6 do
			local a = i * 0.9 + v[1]
			pedra(v[1] + cos(a) * (v[3] + 4), v[2] + sin(a) * (v[3] + 4), 0.7 + (i % 3) * 0.3, 0x8a8784)
		end
	end
	-- estradas e pontes
	-- a estrada para na entrada de cada reino: dali para dentro o caminho é o do site
	local beira = {}
	local function trecho(a: Vector3, b: Vector3)
		local d = b - a
		local n = math.max(1, math.ceil(d.Magnitude / 12))
		local ini: number? = nil
		for q = 0, n do
			local p = a + d * (q / n)
			local ok = fora(p.X, p.Z, 0)
			if ok and not ini then
				ini = q
			end
			if ini and (not ok or q == n) then
				local fim = ok and q or q - 1
				local s = a + d * (ini / n)
				B(13, 0.5, 13, s.X, 0.04, s.Z, 0x9a7a52, "Ground", "c")
				if fim > ini then
					estrada(s, a + d * (fim / n), 13, 0x9a7a52, "Ground")
				end
				table.insert(beira, s)
				table.insert(beira, a + d * (fim / n))
				ini = nil
			end
		end
	end
	for _, l in Cont.ESTRADA do
		local v = nums(l)
		for i = 1, #v - 3, 2 do
			trecho(V3(v[i], 0, v[i + 1]), V3(v[i + 2], 0, v[i + 3]))
		end
	end
	for i = 1, #Dados.REINOS do
		local e = Mapa.ponto(i, V3(0, 0, -Mapa.DENTRO))
		local mel, md = nil, 420
		for _, p in beira do
			if (p - e).Magnitude < md and (p - e).Magnitude > 4 then
				mel, md = p, (p - e).Magnitude
			end
		end
		if mel then
			-- contorna o reino em arco, sem cortar a montanha
			local c = Mapa.lugar(i).Position
			local g0, g1 = math.atan2(e.X - c.X, e.Z - c.Z), math.atan2(mel.X - c.X, mel.Z - c.Z)
			local dg = (g1 - g0 + math.pi) % (2 * math.pi) - math.pi
			local n = math.max(1, math.ceil(math.abs(dg) / 0.12))
			local ant = e
			for q = 1, n do
				local g = g0 + dg * q / n
				local p = q == n and mel or c + V3(sin(g), 0, cos(g)) * (Mapa.DENTRO + 14)
				estrada(ant, p, 13, 0x9a7a52, "Ground")
				B(13, 0.5, 13, p.X, 0.04, p.Z, 0x9a7a52, "Ground", "c")
				ant = p
			end
		end
	end
	for q in Cont.PONTE:gmatch("%S+") do
		local v = nums(q)
		local a, b = V3(v[1], 0, v[2]), V3(v[3], 0, v[4])
		local c = (b - a).Magnitude + 14
		if not fora((v[1] + v[3]) / 2, (v[2] + v[4]) / 2, 0) then
			continue
		end
		base = CFrame.lookAt((a + b) / 2, b)
		B(16, 1.4, c, 0, 0.1, 0, 0x7a5638, "WoodPlanks")
		for _, sx in { -7.6, 7.6 } do
			B(0.7, 0.7, c, sx, 4, 0, 0x5a3a22, "Wood")
			local n = math.max(1, math.floor(c / 14))
			for i = 0, n do
				B(1, 16, 1, sx, -3.6, -c / 2 + i * c / n, 0x5a3a22, "Wood")
			end
		end
		base = CF()
	end
	-- matas, cada bioma com a sua árvore (leves, porque são muitas)
	local function copa(x, z, s, c1, c2, tronco)
		B(2.2 * s, 10 * s, 2.2 * s, x, 5 * s, z, tronco or 0x6a4a2c, "Wood")
		B(11 * s, 10 * s, 11 * s, x, 12.4 * s, z, c1, "LeafyGrass", "e", 0, 0, 0, true)
		B(8 * s, 8 * s, 8 * s, x + sin(x) * 4 * s, 10.4 * s, z + cos(x) * 4 * s, c2, "LeafyGrass", "e", 0, 0, 0, true)
	end
	local function pinho(x, z, s, c, topo)
		B(1.9 * s, 5 * s, 1.9 * s, x, 2.5 * s, z, 0x5a4028, "Wood")
		-- saias redondas que vão afinando
		for i = 0, 3 do
			local w = (10.6 - i * 2.7) * s
			B(w, 3.7 * s, w, x, (5.4 + i * 3.3) * s, z, i == 3 and topo or esc(c, 1 + i * 0.09), topo == 0xf4faff and i == 3 and "Snow" or "LeafyGrass", "c", 0, 0, 0, true)
		end
	end
	local TIPO: any = {
		p = function(x, z, s) pinho(x, z, s, 0x2f5f3c, 0x3f7a4c) end,
		n = function(x, z, s) pinho(x, z, s, 0x3a6458, 0xf4faff) end,
		m = function(x, z, s)
			if s > 1.2 then pinho(x, z, s, 0x5a7034, 0x72883e) else copa(x, z, s, 0x66803a, 0x54702e) end
		end,
		c = function(x, z, s) copa(x, z, s, 0x5a9a42, 0x478236) end,
		v = function(x, z, s) copa(x, z, s * 1.35, 0x2f7a44, 0x3a8a4e, 0x5a4028) end,
		l = function(x, z, s) copa(x, z, s, 0xd8802a, 0xb8601e) end,
		d = function(x, z, s) copa(x, z, s * 0.8, 0xd8b03a, 0xc09a30) end,
		x = function(x, z, s)
			B(1.8 * s, 12 * s, 1.8 * s, x, 6 * s, z, 0x2e2830, "Wood", nil, 5, x)
			B(0.9 * s, 7 * s, 0.9 * s, x + 2 * s, 10 * s, z, 0x2e2830, "Wood", nil, 0, 0, -38, true)
			B(0.9 * s, 6 * s, 0.9 * s, x - 1.6 * s, 8.6 * s, z, 0x2e2830, "Wood", nil, 0, 0, 40, true)
		end,
		q = function(x, z, s)
			B(1.5 * s, 14 * s, 1.5 * s, x, 7 * s, z, 0x9a7a4a, "Wood", nil, 6, x)
			for i = 0, 4 do
				local a = i * 1.257 + x
				B(2 * s, 0.4 * s, 8 * s, x + sin(a) * 3.4 * s, 13.4 * s, z + cos(a) * 3.4 * s, 0x5aa040, "LeafyGrass", nil, 24, math.deg(a), 0, true)
			end
		end,
	}
	for q in Cont.MATA:gmatch("%S+") do
		local v = nums(q)
		if fora(v[1], v[2], 12) then
			TIPO[q:sub(1, 1)](v[1], v[2], rnd(0.95, 1.55))
		end
	end
	-- vilarejos de beira de estrada
	for q in Cont.VILA:gmatch("%S+") do
		local v = nums(q)
		if not fora(v[1], v[2], 26) then
			continue
		end
		casa(v[1] - 14, v[2], 90, Dados.REINOS[1].casa, 17, 15, 9.6)
		torre(v[1] + 14, v[2] + 4, 4.6, 26, 0x8a8784, 0x8a4a30, "Cobblestone")
		poste(v[1], v[2] + 12)
	end
	-- Portal das Dez Fases e estábulos
	nova("Aventura")
	base = CFrame.lookAt(Mapa.DEZ, V3())
	texto(B(16, 2.6, 0.6, 0, 15, -2.4, 0x2c2a34, "Wood"), "Portal das Dez Fases", 0xffe2a0)
	base = CF()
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
	for q = 0, 1 do
		local p = Lug[q].estabulo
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
		monta(i)
		local L = Lug[i]
		base = Mapa.lugar(i)
		-- portal de volta ao centro
		base = base * CF(0, L.portal.Y, 0)
		portal(L.portal.X, L.portal.Z, 0, 0xb07aff, "Região Central")
		base = Mapa.lugar(i)
		gatilho(base * CF(L.portal), "C" .. i)
		-- arena do guardião, onde o site não tem uma
		if L.anel then
			base = base * CF(0, L.arena.Y, 0)
			B(72, 4, 72, L.arena.X, -1.6, L.arena.Z, esc(r.chao[2], 0.72), "Slate", "c")
			anelPedras(L.arena.X, L.arena.Z, 38, 16, 13, i == 10 and 0xb8d8ec or 0x8a8784, "Slate", r.cor)
			base = Mapa.lugar(i)
		end
		-- bancas de quem o site não tem
		for id in L.banca or {} do
			local p = L.npc[id]
			base = Mapa.lugar(i) * CF(0, p.Y, 0)
			banca(p.X, p.Z + 4.6, 180, id == "ferreiro" and 0x3a5a8a or 0xb04a5a)
			if id == "ferreiro" then
				B(3, 2.4, 1.6, p.X + 4, 1.2, p.Z - 1, 0x3a3e48, "Metal")
				B(5, 1.2, 1.8, p.X + 4, 2.8, p.Z - 1, 0x4a4e5a, "Metal")
			end
		end
		-- fogueira e bandeira nos acampamentos
		for q, c in L.campos do
			base = Mapa.lugar(i) * CF(c)
			if q % 2 == 1 and i ~= 9 then
				fogueira(0, 0, ({ [8] = 0x9a5aff, [10] = 0x6ac8ff })[i])
			end
			B(1, 11, 1, 9, 3.5, 7, 0x4a3422, "Wood")
			B(4, 3, 0.2, 11, 7.4, 7, 0x8a1c1c, "Fabric", nil, 0, 0, 0, true)
		end
		-- torre de quinze andares, onde o site não tem uma
		local tq = Dados.TORRES[i]
		if tq then
			base = Mapa.TORRE(i)
			local t = tq.tm
			if L.torreG then
				local antes = pasta
				if i == 1 then
					-- em pasta própria: a tela de cada jogador mostra até onde a obra dele chegou
					pasta = Instance.new("Folder")
					pasta.Name = "TorreValdoria"
					pasta.Parent = raiz
				end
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
				pasta = antes
			else
				-- placa na frente do Porteiro da Torre
				B(0.6, 7, 0.6, -5, 3.5, -12, 0x4a3422, "Wood")
				B(0.6, 7, 0.6, 5, 3.5, -12, 0x4a3422, "Wood")
				texto(B(12, 2.6, 0.6, 0, 8, -12, 0x2c2a34, "Wood"), tq.n, 0xffe2a0)
			end
		end
		masmorras(i, L)
		-- Thalassia fica no fundo do mar: a água é um teto de vidro azul
		if i == 9 then
			base = Mapa.lugar(i)
			local w = B(560, 0.6, 560, 0, 32.5, 0, 0x1c86b0, "Glass", "c", 0, 0, 0, true)
			w.Transparency = 0.55
			w.CastShadow = false
			w.Name = "Superficie"
		end
	end
	base = CF()
	raiz.Parent = pai
	return raiz
end

-- esculpe o relevo de cada reino, igual ao do site: vales, montanhas, ilhas no céu, caverna e fundo do mar
local LETRA: any = {
	g = "Grass", l = "LeafyGrass", G = "Ground", M = "Mud", s = "Sand", S = "Sandstone", r = "Rock", L = "Slate", b = "Basalt", a = "Asphalt",
	c = "Cobblestone", p = "Pavement", v = "CrackedLava", i = "Glacier", I = "Ice", n = "Snow", t = "Salt", C = "Concrete", k = "Limestone",
}
local TINTA = {
	Grass = 0x609242, LeafyGrass = 0x3a7a42, Limestone = 0xe8e0c8, Basalt = 0x462e2a, Ground = 0xceb454, Sandstone = 0x8e644a,
	Mud = 0xa87848, Slate = 0x6a5042, Asphalt = 0x545064, Sand = 0xd8c498, Rock = 0x7a7466, Snow = 0xebf3fa,
	Cobblestone = 0xb0a48e, Pavement = 0x7a747a, Concrete = 0x4e4a46, CrackedLava = 0xff6a1a, Glacier = 0xb8d8ea, Ice = 0xc4e4f2, Salt = 0xeef2fa,
}
-- pinta o chão com as cores de um reino do site (nil: cores do continente). Cada jogador vê a do reino em que está.
function Mapa.pinta(T: Terrain, i: number?)
	local c = {}
	for n, v in TINTA do
		c[n] = v
	end
	if i then
		for k, v in relevo(i).cor do
			c[LETRA[k]] = v
		end
	end
	local a = i and ({ [8] = 0x1c2638, [10] = 0x8cc8e0, [11] = 0x3a5a6a, [2] = 0x2a78a8 })[i] or 0x2680a8
	T.WaterColor = Color3.fromRGB(math.floor(a / 65536), math.floor(a / 256) % 256, a % 256)
	for n, v in c do
		T:SetMaterialColor((Enum.Material :: any)[n], Color3.fromRGB(math.floor(v / 65536), math.floor(v / 256) % 256, v % 256))
	end
end
function Mapa.relevo(T: Terrain)
	local M: any = {}
	for k, n in LETRA do
		M[k] = (Enum.Material :: any)[n]
	end
	local AR, AGUA = Enum.Material.Air, Enum.Material.Water
	-- letra do continente em cada quadrado
	local cont = {}
	Mapa.chao(function(k, i, j, w, h)
		local m = Mapa.SOLO[k][1]
		m = (Enum.Material :: any)[m == "Marble" and "Limestone" or m]
		for a = i, i + w - 1 do
			for b = j, j + h - 1 do
				cont[a * 1000 + b] = m
			end
		end
	end)
	local lug = {}
	for i = 0, #Dados.REINOS do
		local c = i == 0 and CF() or Mapa.lugar(i)
		lug[i] = { p = c.Position, d = c.RightVector, t = -c.LookVector, r = relevo(i), i = i, raio = i == 0 and Mapa.CENTRO or 336 }
	end
	-- blocos de 64 passos que encostam em algum reino
	local blocos, feito = {}, {}
	for i = 0, #lug do
		local q = lug[i]
		local n = math.ceil(q.raio / 64)
		for a = math.floor(q.p.X / 64) - n, math.floor(q.p.X / 64) + n do
			for b = math.floor(q.p.Z / 64) - n, math.floor(q.p.Z / 64) + n do
				local dx, dz = math.max(0, math.abs(a * 64 + 32 - q.p.X) - 32), math.max(0, math.abs(b * 64 + 32 - q.p.Z) - 32)
				if dx * dx + dz * dz < q.raio * q.raio and not feito[a * 1000 + b] then
					feito[a * 1000 + b] = true
					table.insert(blocos, { a * 64, b * 64 })
				end
			end
		end
	end
	local rel = os.clock()
	local BAIXO = -32
	for _, bl in blocos do
		-- cada coluna: altura, material, água, pedra em cima (de, até), chão de baixo da ilha
		local col = table.create(256)
		local alto = 4
		for a = 0, 15 do
			for b = 0, 15 do
				local x, z = bl[1] + a * 4 + 2, bl[2] + b * 4 + 2
				local mel, md = nil, 1e9
				for i = 0, #lug do
					local q = lug[i]
					local d = (x - q.p.X) ^ 2 + (z - q.p.Z) ^ 2
					if d < q.raio * q.raio and d < md then
						mel, md = q, d
					end
				end
				local terra = cont[math.floor((x - Cont.X0) / Cont.LADO) * 1000 + math.floor((z - Cont.Z0) / Cont.LADO)]
				local c: any = terra and { h = 0, m = terra } or { h = -19, m = M.s, agua = -3 }
				if mel then
					md = math.sqrt(md)
					local w = math.clamp((336 - md) / 44, 0, 1)
					w = w * w * (3 - 2 * w)
					if terra or w > 0.5 then
						local dx, dz = x - mel.p.X, z - mel.p.Z
						local lx, lz = dx * mel.d.X + dz * mel.d.Z, dx * mel.t.X + dz * mel.t.Z
						local r = mel.r
						local h, e = altura(r, lx, lz)
						local m = M[r.m:sub(e, e)]
						if r.tipo == "ilha" then
							c = { h = 0, m = M.t }
							if h > 10 and w > 0.6 then
								c.de, c.ate, c.mt = h - 6, h, m
							end
						else
							c = { h = h * w, m = (w < 0.4 and terra) or m, agua = w > 0.6 and r.agua or nil }
							local rr = md / 2.5
							if r.tipo == "caverna" and rr < 123 then
								-- a montanha oca: teto da caverna por dentro, pedra e neve por fora
								local teto = rr < 107 and (math.sqrt(1 - (rr / 109) ^ 2) * 52 - 1) * 2.5 or 0
								if math.abs(lx) < 21 and lz < -190 then
									teto = math.max(teto, 27)
								end
								c.de, c.ate, c.mt = math.max(teto, c.h - 4), (math.sqrt(1 - (rr / 124) ^ 2) * 56 + 5) * 2.5, M.C
							end
						end
					end
				end
				alto = math.max(alto, c.h, c.ate or 0)
				col[a * 16 + b + 1] = c
			end
		end
		local ny = math.ceil((alto - BAIXO) / 4) + 1
		local ms, os_ = table.create(16), table.create(16)
		for a = 1, 16 do
			local mx, ox = table.create(ny), table.create(ny)
			for y = 1, ny do
				mx[y], ox[y] = table.create(16, AR), table.create(16, 0)
			end
			for b = 1, 16 do
				local c = col[(a - 1) * 16 + b]
				for y = 1, ny do
					local y0 = BAIXO + (y - 1) * 4
					local o = math.clamp((c.h - y0) / 4, 0, 1)
					local m = c.m
					if c.de and y0 + 4 > c.de and y0 < c.ate then
						local o2 = math.min(1, (c.ate - y0) / 4, (y0 + 4 - c.de) / 4)
						if o2 > o then
							o, m = o2, (c.mt == M.C and y0 > c.ate - 7 and c.ate > 84) and M.n or c.mt
						end
					end
					if o < 0.4 and c.agua and y0 < c.agua then
						o, m = math.clamp((c.agua - y0) / 4, 0.05, 1), AGUA
					end
					if o > 0.02 then
						mx[y][b], ox[y][b] = m, o
					end
				end
			end
			ms[a], os_[a] = mx, ox
		end
		T:WriteVoxels(Region3.new(V3(bl[1], BAIXO, bl[2]), V3(bl[1] + 64, BAIXO + ny * 4, bl[2] + 64)), 4, ms, os_)
		if os.clock() - rel > 0.012 then
			task.wait()
			rel = os.clock()
		end
	end
end

-- troca o chão de peças pelo terreno de verdade do Roblox (relevo macio, água e grama)
function Mapa.terreno(mapa: Instance, T: Terrain)
	local TROCA = { Marble = "Limestone" }
	local function mat(p: BasePart)
		local n = p.Material.Name
		return (Enum.Material :: any)[TROCA[n] or n]
	end
	Mapa.pinta(T)
	T.WaterTransparency = 0.62
	T.WaterReflectance = 0.85
	T.WaterWaveSize = 0.18
	T.WaterWaveSpeed = 12
	local feito = {}
	-- um respiro a cada tanto, para o servidor não engasgar
	local rel = os.clock()
	local function fim(p)
		table.insert(feito, p)
		if os.clock() - rel > 0.012 then
			task.wait()
			rel = os.clock()
		end
	end
	local function pecas(nome)
		local f = mapa:FindFirstChild(nome)
		return f and f:GetChildren() or {}
	end
	-- o mar vem primeiro; a terra entra por cima dele
	for _, p in pecas("Mar") do
		T:FillBlock(p.CFrame, p.Size, Enum.Material.Water)
		fim(p)
	end
	for _, p in pecas("Chao") do
		if p:IsA("WedgePart") then
			T:FillWedge(p.CFrame, p.Size, mat(p))
		else
			T:FillBlock(p.CFrame, p.Size, mat(p))
		end
		fim(p)
	end
	Mapa.relevo(T)
	local agua = {}
	for _, p in mapa:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name == "Morro" then
				T:FillBall(p.Position, p.Size.X / 2, mat(p))
				fim(p)
			elseif p.Name == "Serra" then
				T:FillBlock(p.CFrame, p.Size, mat(p))
				fim(p)
			elseif p.Name == "Lagoa" or p.Name == "Rio" then
				table.insert(agua, p)
			end
		end
	end
	-- rios e lagos por último, cavados no chão
	for _, p in agua do
		if p.Name == "Rio" then
			T:FillBlock(p.CFrame, V3(p.Size.X, 10, p.Size.Z + 2), Enum.Material.Water)
		else
			T:FillCylinder(CFrame.new(p.Position.X, -5, p.Position.Z), 10, p.Size.Y / 2, Enum.Material.Water)
		end
		fim(p)
	end
	for _, p in feito do
		p:Destroy()
	end
end
return Mapa
