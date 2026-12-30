-- Legends of Eternia: todos os números e nomes do jogo ficam aqui
local D = {}
local function hx(n: number): Color3
	return Color3.fromRGB(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
end
D.hx = hx

-- ===== RAÇAS (atributos: vida, força, velocidade, defesa, magia; 60 é o normal) =====
D.RACAS = {
	humano = { n = "Humano", ic = "👤", a = { 60, 60, 60, 60, 60 }, pele = 0xe8b48c, d = "Equilibrado, sem fraquezas." },
	demonio = { n = "Demônio", ic = "😈", a = { 89, 79, 70, 90, 85 }, pele = 0xb8443a, d = "Recupera vida aos poucos, mas o sol do meio-dia machuca." },
	anao = { n = "Anão", ic = "⛏️", a = { 60, 60, 60, 60, 60 }, pele = 0xd89a70, d = "Melhora armas pela metade do preço." },
	elfo = { n = "Elfo", ic = "🧝", a = { 55, 65, 95, 45, 90 }, pele = 0xf0cca8, d = "Rápido e certeiro com o arco. Pouca defesa." },
	anjo = { n = "Anjo", ic = "👼", a = { 90, 30, 60, 35, 90 }, pele = 0xf6d8bc, d = "Asas: pule de novo no ar, até 3 vezes." },
	fera = { n = "Homem-Fera", ic = "🐺", a = { 60, 60, 60, 60, 40 }, pele = 0x9a6a42, d = "Mais forte quando a vida está baixa. Pouca mana." },
	dragao = { n = "Dragão", ic = "🐲", a = { 85, 90, 80, 95, 90 }, pele = 0xa8442e, d = "Cospe fogo. Forte em tudo." },
	peixe = { n = "Homem-Peixe", ic = "🧜", a = { 75, 80, 45, 75, 50 }, pele = 0x4a9ab0, d = "Mais forte e mais rápido dentro d'água." },
	vampiro = { n = "Vampiro", ic = "🧛", a = { 65, 85, 90, 55, 75 }, pele = 0xe0d4d8, d = "Só recupera vida batendo nos inimigos." },
}
D.ORDEM_RACAS = { "humano", "elfo", "anao", "fera", "anjo", "dragao", "demonio", "vampiro", "peixe" }

-- roleta de raças: 5 giros, só na criação; vale a última que sair
D.GIROS = 5
function D.CHANCE(id: string): number
	return id == "dragao" and 4 or 12
end

-- ===== CLASSES =====
D.CLASSES = {
	guerreiro = { n = "Guerreiro", ic = "🛡️", mana = 40, vel = 0.95, dano = { perto = 1.3, leve = 0.9, arco = 0.8, magia = 0.7 }, arma = "espadaGrande", roupa = "c_guerreiro", hab = { "giratorio", "investida", "terremoto" }, def = 0.65, d = "Forte de perto. Recebe 35% menos dano." },
	mago = { n = "Mago", ic = "🪄", mana = 100, vel = 1, dano = { perto = 0.8, leve = 0.8, arco = 0.8, magia = 1.5 }, arma = "cajado", roupa = "c_mago", hab = { "bolaFogo", "gelo", "relampago" }, def = 1, d = "Fogo, gelo e raio. Dano mágico +50%." },
	assassino = { n = "Assassino", ic = "🗡️", mana = 50, vel = 1.25, dano = { perto = 0.9, leve = 1.5, arco = 0.9, magia = 0.7 }, arma = "adaga", roupa = "ninja", hab = { "passoSombrio", "estrelas", "maosSombra" }, def = 1, d = "Muito rápido. Armas leves batem mais forte." },
	arqueiro = { n = "Arqueiro", ic = "🏹", mana = 60, vel = 1.05, dano = { perto = 0.8, leve = 0.9, arco = 1.4, magia = 0.7 }, arma = "arco", roupa = "c_arqueiro", hab = { "tiroTriplo", "flechaVento", "chuvaFlechas" }, def = 1, d = "Acerta de longe. Dano de arco +40%." },
}
D.ORDEM_CLASSES = { "guerreiro", "mago", "assassino", "arqueiro" }

-- ===== PODERES =====
D.HAB = {
	giratorio = { n = "Golpe Giratório", ic = "🌀", cd = 6, mana = 20 },
	investida = { n = "Investida", ic = "🐏", cd = 7, mana = 20 },
	terremoto = { n = "Terremoto", ic = "💥", cd = 12, mana = 30 },
	bolaFogo = { n = "Bola de Fogo", ic = "🔥", cd = 5, mana = 30 },
	gelo = { n = "Rajada Gélida", ic = "❄️", cd = 7, mana = 25 },
	relampago = { n = "Relâmpago", ic = "⚡", cd = 6, mana = 30 },
	passoSombrio = { n = "Passo Sombrio", ic = "🌑", cd = 7, mana = 20 },
	estrelas = { n = "Estrelas Ninja", ic = "✴️", cd = 4, mana = 15 },
	maosSombra = { n = "Mãos de Sombra", ic = "🖐️", cd = 12, mana = 25 },
	tiroTriplo = { n = "Tiro Triplo", ic = "🏹", cd = 5, mana = 20 },
	flechaVento = { n = "Flecha do Vento", ic = "🍃", cd = 7, mana = 25 },
	chuvaFlechas = { n = "Chuva de Flechas", ic = "🌧️", cd = 12, mana = 30 },
	curaAnjo = { n = "Cura Mágica", ic = "💖", cd = 14, mana = 30 },
	flamejante = { n = "Liberação Flamejante", ic = "🔥", cd = 9, mana = 25 },
}

-- ===== ARMAS (d ritmo, f força, al alcance em studs, ang abertura, tipo de dano, mov movimentos) =====
D.ARMAS = {
	espada = { n = "Espada", ic = "🗡️", d = 0.45, f = 1.4, al = 8, ang = 0.2, g = "perto", mov = { "dir", "esq", "cima" }, o = 0, x = "Simples e confiável." },
	espadaGrande = { n = "Espada Grande", ic = "⚔️", d = 0.5, f = 2.6, al = 9, ang = 0.15, g = "perto", mov = { "dir", "esq", "cima" }, o = 90, x = "A arma do Guerreiro." },
	adaga = { n = "Adaga", ic = "🔪", d = 0.3, f = 1.3, al = 6.5, ang = 0.2, g = "leve", mov = { "dir", "esq", "fura" }, o = 60, x = "Rápida como um piscar." },
	cajado = { n = "Cajado", ic = "🪄", d = 0.55, f = 1.7, al = 80, g = "magia", tiro = "magia", mov = { "magia" }, o = 80, x = "Lança esferas de energia." },
	arco = { n = "Arco", ic = "🏹", d = 0.6, f = 1.9, al = 110, g = "arco", tiro = "flecha", mov = { "arco" }, o = 80, x = "Flechas que não acabam." },
}
D.ORDEM_ARMAS = { "espada", "espadaGrande", "adaga", "cajado", "arco" }
local ARS = {
	{ "garras", "🐾", "Garras de Ferro", "Garras do Lobo Cinzento", 0.26, 1.5, 2.25, 6.5, 0.1, "leve", { "dir", "esq", "cruz", "dir" }, 60, "Garras: as mais rápidas. Abrem feridas sem parar.", 16, false, "Salto rasgante" },
	{ "estoque", "🤺", "Estoque", "Estoque do Duelista", 0.36, 2.35, 3.3, 10.5, 0.75, "leve", { "fura", "fura", "fura", "dir" }, 70, "Estocadas em linha reta.", 0, false, "Estocada longa" },
	{ "curva", "🌙", "Lâmina Curva", "Lua das Areias", 0.36, 2.25, 3.15, 8.5, -0.1, "leve", { "dir", "esq", "gira" }, 70, "Uma dança: o corpo gira junto.", 9, false, "Dança dupla" },
	{ "katana", "⚔️", "Katana", "Katana da Cerejeira", 0.42, 2.5, 3.5, 9.5, 0.15, "perto", { "dir", "esq", "cima", "fura" }, 110, "Cortes secos que fazem sangrar.", 13, false, "Saque relâmpago" },
	{ "gemeas", "🪽", "Lâmina Gêmea", "Asas Gêmeas", 0.5, 3.1, 4.4, 9, -0.3, "perto", { "moinho", "dir", "moinho", "gira" }, 120, "Lâmina nas duas pontas.", 9, true, "Ciclone" },
	{ "lanca", "🔱", "Lança", "Lança do Vigia", 0.45, 2.4, 3.4, 13, 0.8, "perto", { "fura", "fura", "dir" }, 100, "Acerta de bem longe.", 0, false, "Perfura-fila" },
	{ "mangual", "⛓️", "Mangual", "Estrela da Manhã", 0.5, 2.7, 3.8, 9, 0, "perto", { "cima", "dir", "esq", "gira" }, 110, "Quebra pedra e armadura.", 5, false, "Giro da corrente" },
	{ "alabarda", "🪓", "Alabarda", "Alabarda da Guarda", 0.58, 3.2, 4.5, 12.5, 0.1, "perto", { "fura", "dir", "esq", "cima" }, 150, "Lança e machado juntos.", 4, true, "Volta completa" },
	{ "foice", "🌘", "Foice de Guerra", "Foice da Lua Negra", 0.6, 3.1, 4.4, 12, -0.35, "perto", { "dir", "esq", "gira" }, 150, "Arcos enormes, que pegam o grupo inteiro.", 12, true, "Colheita" },
	{ "machadao", "🪓", "Machado Grande", "Quebra-Tronco", 0.78, 4.8, 6.6, 10, 0.05, "perto", { "dir", "esq", "cima" }, 170, "Lento, mas cada acerto dói muito.", 5, true, "Racha-chão" },
	{ "marreta", "🔨", "Marreta de Guerra", "Trovão de Pedra", 0.82, 4.7, 6.5, 9.5, 0.15, "perto", { "dir", "esq", "cima" }, 170, "O melhor contra pedra e chefes.", 0, true, "Trovoada" },
	{ "colossal", "🗡️", "Espada Colossal", "Muralha de Aço", 1.02, 6.8, 9.4, 13, 0, "perto", { "dir", "esq", "cima" }, 240, "A mais pesada de todas.", 0, true, "Queda da montanha" },
}
for _, a in ARS do
	for n = 1, 2 do
		local id = a[1] .. n
		D.ARMAS[id] = { n = a[2 + n], ic = a[2], k = a[1], nv = n, d = a[5], f = a[5 + n], al = a[8], ang = a[9], g = a[10], mov = a[11], o = n == 1 and a[12] or a[12] * 3, x = a[13], sg = a[14], dm = a[15], F = a[16] }
		table.insert(D.ORDEM_ARMAS, id)
	end
end

-- ===== ROUPAS (o desenho de cada uma fica em Roupas) =====
D.ROUPAS = {
	{ "comum", "Roupa comum", 0, "Camisa e calça simples." },
	{ "c_guerreiro", "Roupa de Guerreiro", 0, "Peitoral marcado de batalha e faixa vermelha." },
	{ "c_mago", "Roupa de Mago", 0, "Chapéu de ponta torta e capa rasgada." },
	{ "c_arqueiro", "Roupa de Arqueiro", 0, "Colete de couro, gola de lã e aljava." },
	{ "ninja", "Traje Ninja", 0, "Capuz, máscara e panos rasgados." },
	{ "campones", "Traje de Camponês", 25, "Suspensório e chapéu de palha." },
	{ "viajante", "Manto de Viajante", 60, "Capuz, cachecol, bolsa e saco de dormir." },
	{ "barbaro", "Bárbaro das Colinas", 80, "Couro, pele e uma faixa na testa." },
	{ "nomade", "Nômade Azul", 90, "Tecido azul de quem atravessou o deserto a pé." },
	{ "cacador", "Traje de Caçador", 120, "Aljava e chapéu com pena." },
	{ "arquimago", "Manto de Arquimago", 120, "Manto de estrelas e chapéu pontudo." },
	{ "astrologo", "Astrólogo das Colinas", 120, "Robe comprido cheio de constelações." },
	{ "druida", "Traje do Druida", 130, "Folhas, casca de árvore e chifres de cervo." },
	{ "piromante", "Manto do Piromante", 140, "Barra em chamas e uma coroa de fogo." },
	{ "cavaleiro", "Armadura de Cavaleiro", 150, "Placas de aço, elmo com penacho e capa." },
	{ "criomante", "Vestes do Criomante", 150, "Gola de pele e cristais que nunca derretem." },
	{ "ronin", "Ronin da Chuva", 150, "Tiras de ferro, cordão vermelho e capa de palha." },
	{ "templario", "Cavaleiro Templário", 160, "Manto branco com a cruz vermelha." },
	{ "exilado", "Cavaleiro Exilado", 170, "Aço amassado e capa rasgada." },
	{ "clerigo", "Vestes da Luz", 170, "Branco e ouro, com um sol nas costas." },
	{ "necromante", "Manto do Necromante", 180, "Trapos escuros, ossos e um capuz fundo." },
	{ "magobatalha", "Mago de Batalha", 200, "Casaco comprido, ombreira de aço e runas acesas." },
	{ "gotico", "Armadura Gótica", 210, "Aço fino, cheio de pontas." },
	{ "nobre", "Traje de Nobre", 220, "Casaco azul com dourado e chapéu de pluma." },
	{ "n_lua", "Lua Nova", 220, "Capuz azul-escuro e duas espadas nas costas." },
	{ "torneio", "Cavaleiro de Torneio", 220, "Azul e amarelo, com um leão no peito." },
	{ "norte", "Guarda de Nivalgard", 240, "Aço azulado e pele de lobo nos ombros." },
	{ "negro", "Cavaleiro Negro", 260, "Aço preto, chifres e olhos acesos." },
	{ "n_vento", "Vento do Deserto", 280, "Panos brancos soltos e lenço no rosto." },
	{ "draconico", "Cavaleiro Dragão", 300, "Escamas vermelhas e elmo com cara de dragão." },
	{ "n_cinza", "Armadura de Cinzas", 400, "Couraça de bronze e um pergaminho gigante nas costas." },
	{ "rei", "Traje do Rei", 500, "Coroa, manto de arminho e colar de ouro." },
	{ "paladino", "Armadura do Paladino", 600, "Aço branco, ouro e uma capa que nunca suja." },
}

-- ===== MONSTROS (hp e dano como no jogo; no Roblox são multiplicados por 10 e por 7) =====
-- c: corpo (humano = boneco clássico; os outros estão em Criaturas)
D.BICHOS = {
	slime = { n = "Slime", c = "slime", hp = 4, d = 0.7, v = 11, xp = 10, m = 3, al = 5, cor = 0x7ac84a },
	goblin = { n = "Goblin", c = "humano", hp = 5, d = 0.8, v = 14, xp = 14, m = 4, al = 6, esc = 0.8, pele = 0x6a9a42, r = "goblin", arma = "adaga" },
	lobo = { n = "Lobo negro", c = "quad", hp = 6, d = 0.8, v = 20, xp = 18, m = 4, al = 6, cor = 0x4a4c56, cor2 = 0x8a8a90 },
	javali = { n = "Javali", c = "quad", hp = 9, d = 0.9, v = 17, xp = 20, m = 5, al = 6, cor = 0x6a4a34, cor2 = 0x3a261a, presa = true },
	orc = { n = "Orc bruto", c = "humano", hp = 14, d = 1.2, v = 13, xp = 32, m = 9, al = 8, esc = 1.15, pele = 0x5a7a3a, r = "orc", arma = "machadao1" },
	mino = { n = "Minotauro", c = "humano", hp = 30, d = 2.1, v = 13, xp = 80, m = 24, al = 10, esc = 1.5, pele = 0x7a4a2c, r = "mino", arma = "machadao1" },
	ent = { n = "Ent", c = "ent", hp = 28, d = 1.8, v = 9, xp = 70, m = 18, al = 10 },
	aranha = { n = "Aranha da floresta", c = "aranha", hp = 10, d = 1.1, v = 17, xp = 24, m = 6, al = 6.5, cor = 0x4a5a34, cor2 = 0xb8d84a },
	cogu = { n = "Micônide", c = "cogu", hp = 7, d = 0.8, v = 11, xp = 18, m = 5, al = 6 },
	serpe = { n = "Serpente gigante", c = "cobra", hp = 11, d = 1.3, v = 14, xp = 28, m = 7, al = 7.5, cor = 0x4a9a4a, cor2 = 0xe0e0a0 },
	kobold = { n = "Kobold", c = "humano", hp = 6, d = 0.8, v = 15, xp = 16, m = 6, al = 6, esc = 0.75, pele = 0xa8583a, r = "kobold", arma = "adaga" },
	golemP = { n = "Golem de pedra", c = "golem", hp = 26, d = 1.8, v = 9, xp = 60, m = 16, al = 9, cor = 0x8a8f9a, luz = 0x4ac8ff, duro = true },
	mimico = { n = "Mímico", c = "mimico", hp = 15, d = 1.7, v = 15, xp = 45, m = 30, al = 6 },
	troll = { n = "Troll", c = "humano", hp = 24, d = 1.7, v = 11, xp = 55, m = 15, al = 10, esc = 1.45, pele = 0x5f7f86, r = "troll", arma = "marreta1", duro = true },
	harpia = { n = "Harpia", c = "humano", hp = 9, d = 1.3, v = 18, xp = 28, m = 8, al = 6.5, pele = 0xd8a888, r = "harpia" },
	elemAr = { n = "Elemental do ar", c = "elem", hp = 13, d = 1.2, v = 12, xp = 36, m = 10, al = 45, tiro = 0x6ac0ff, cor = 0xbfe4ff },
	grifo = { n = "Grifo", c = "quad", hp = 24, d = 1.8, v = 17, xp = 65, m = 18, al = 7, cor = 0xc8985a, cor2 = 0xe8cc98, asa = 0xa87a40, esc = 1.3 },
	draco = { n = "Draco", c = "quad", hp = 20, d = 1.8, v = 15, xp = 55, m = 16, al = 40, tiro = 0xff8a1a, cor = 0xa03a24, cor2 = 0xe0a860, asa = 0x7a2218, chifre = true, esc = 1.25 },
	escor = { n = "Escorpião gigante", c = "aranha", hp = 13, d = 1.4, v = 15, xp = 32, m = 8, al = 7, cor = 0x8a4a24, cor2 = 0xffb060, cauda = true },
	cao = { n = "Cão infernal", c = "quad", hp = 12, d = 1.5, v = 20, xp = 32, m = 9, al = 6, cor = 0x2c1c1e, cor2 = 0xff7a1a, fogo = true },
	diab = { n = "Diabrete", c = "humano", hp = 7, d = 1.2, v = 17, xp = 22, m = 7, al = 6, esc = 0.75, pele = 0xb8342a, r = "diab" },
	golemL = { n = "Golem de lava", c = "golem", hp = 30, d = 2.2, v = 9, xp = 75, m = 22, al = 9, cor = 0x3a2a2c, luz = 0xff7a1a, duro = true },
	zumbi = { n = "Zumbi", c = "humano", hp = 9, d = 1.1, v = 8, xp = 18, m = 4, al = 6, pele = 0x7f9a78, r = "zumbi" },
	esquel = { n = "Esqueleto", c = "humano", hp = 8, d = 1.2, v = 13, xp = 20, m = 5, al = 7.5, pele = 0xe8e4d4, r = "esquel", arma = "espada", duro = true },
	morc = { n = "Morcego gigante", c = "morcego", hp = 5, d = 0.8, v = 20, xp = 14, m = 3, al = 5.5 },
	lobiso = { n = "Lobisomem", c = "humano", hp = 22, d = 1.9, v = 18, xp = 62, m = 16, al = 8, esc = 1.25, pele = 0x4a4048, r = "lobiso" },
	caran = { n = "Caranguejo gigante", c = "aranha", hp = 15, d = 1.3, v = 11, xp = 30, m = 8, al = 7, cor = 0xc84a34, cor2 = 0xffe0c0, garra = true },
	serpM = { n = "Serpente marinha", c = "cobra", hp = 18, d = 1.6, v = 14, xp = 45, m = 12, al = 8, cor = 0x2a7a9a, cor2 = 0xb8e8d8 },
	medu = { n = "Água-viva elétrica", c = "medusa", hp = 7, d = 1, v = 9, xp = 20, m = 6, al = 6 },
	loboG = { n = "Lobo das neves", c = "quad", hp = 9, d = 1.1, v = 21, xp = 24, m = 6, al = 6, cor = 0xdce6f0, cor2 = 0xa8c4dc },
	golemG = { n = "Golem de gelo", c = "golem", hp = 24, d = 1.7, v = 9, xp = 58, m = 16, al = 9, cor = 0xa8d4ee, luz = 0xe4f8ff, duro = true },
	mamute = { n = "Mamute", c = "quad", hp = 30, d = 1.9, v = 12, xp = 80, m = 22, al = 9, cor = 0x6a4a34, cor2 = 0x4a3222, presa = true, esc = 1.9 },
	gigante = { n = "Gigante menor", c = "humano", hp = 34, d = 2.2, v = 11, xp = 95, m = 26, al = 13, esc = 2, pele = 0x9a8c7a, r = "troll", arma = "marreta1", duro = true },
}

-- ===== REINOS =====
D.REINOS = {
	{ id = "valdoria", n = "Valdoria", r = "Humanos", ic = "🏰", cor = 0xd8a83a, chao = { "Grass", 0x5f9f45 }, casa = { 0xe6d8b8, 0x8a4a30, "Sand" }, arv = "carvalho", ceu = 0xbcd8f0, bichos = { "slime", "slime", "goblin", "lobo", "javali" },
		chefe = { id = "urrao", n = "Urrão, o Dono da Caverna", c = "humano", r = "troll", pele = 0x7a5a3a, esc = 2.2, hp = 60, d = 1.6, v = 13, xp = 150, m = 60, arma = "marreta1" } },
	{ id = "garra", n = "Garra Selvagem", r = "Homens-Fera", ic = "🐾", cor = 0xe08a3a, chao = { "Grass", 0x98a046 }, casa = { 0xa87a4a, 0xc8a050, "WoodPlanks" }, arv = "acacia", ceu = 0xf0dcb0, bichos = { "javali", "lobo", "orc", "goblin", "mino" },
		chefe = { id = "b1", n = "Rugnar, o Alfa Titã", c = "humano", r = "lobiso", pele = 0x8a5a34, esc = 2.5, hp = 110, d = 1.7, v = 17, xp = 260, m = 80 } },
	{ id = "sylvaris", n = "Sylvaris", r = "Elfos", ic = "🌳", cor = 0x5fe08a, chao = { "LeafyGrass", 0x2c7543 }, casa = { 0xd8d0b0, 0x3a8a52, "Wood" }, arv = "gigante", ceu = 0xa8e0c0, bichos = { "cogu", "aranha", "serpe", "goblin", "ent" },
		chefe = { id = "b2", n = "Faeldor, o Antigo da Mata", c = "ent", esc = 1.8, hp = 140, d = 1.7, v = 11, xp = 320, m = 90 } },
	{ id = "brumaforte", n = "Brumaforte", r = "Anões", ic = "⚒️", cor = 0xf0b040, chao = { "Slate", 0x77736f }, casa = { 0x8a8078, 0x5a4438, "Cobblestone" }, arv = "pinheiro", ceu = 0xc0c4c8, bichos = { "kobold", "kobold", "golemP", "troll", "mimico" },
		chefe = { id = "b3", n = "Dorgrim, Punho de Rocha", c = "golem", cor = 0x8a7a68, luz = 0xffb040, esc = 1.7, hp = 175, d = 1.9, v = 11, xp = 380, m = 100, duro = true } },
	{ id = "aurelion", n = "Aurelion", r = "Anjos", ic = "🕊️", cor = 0xffe9a0, chao = { "Marble", 0xe6e0c8 }, casa = { 0xf8f4e8, 0xe8c050, "Marble" }, arv = "dourada", ceu = 0xfff0c8, bichos = { "harpia", "harpia", "elemAr", "grifo" },
		chefe = { id = "b4", n = "Serafon, o Anjo Colossal", c = "humano", r = "serafon", pele = 0xf6e4cc, esc = 2.6, hp = 200, d = 1.9, v = 15, xp = 440, m = 110, arma = "colossal2" } },
	{ id = "drakmor", n = "Drakmor", r = "Dragões", ic = "🐉", cor = 0xd84f3a, chao = { "Sandstone", 0x8a6048 }, casa = { 0x9a6a4a, 0x7a2a20, "Sandstone" }, arv = "seca", ceu = 0xf0b890, bichos = { "kobold", "escor", "escor", "draco" },
		chefe = { id = "b5", n = "Vorthax, o Senhor das Escamas", c = "dragao", cor = 0x4a7a3a, cor2 = 0xd8c070, asa = 0x2c5a2a, esc = 1, hp = 240, d = 2, v = 15, xp = 520, m = 130 } },
	{ id = "nethrak", n = "Nethrak", r = "Demônios", ic = "🔥", cor = 0xff5a1a, chao = { "Basalt", 0x4a2c28 }, casa = { 0x3a2826, 0xa02a1a, "Basalt" }, arv = "queimada", ceu = 0xe07050, bichos = { "diab", "diab", "cao", "golemL" },
		chefe = { id = "b6", n = "Malgroth, o Tirano Infernal", c = "humano", r = "malgroth", pele = 0x8a1c1c, esc = 2.8, hp = 330, d = 2.4, v = 15, xp = 760, m = 180, arma = "machadao2" } },
	{ id = "nocthar", n = "Nocthar", r = "Vampiros", ic = "🦇", cor = 0xb04058, chao = { "Ground", 0x3a3450 }, casa = { 0x4a4458, 0x2a2030, "Brick" }, arv = "morta", ceu = 0x7a70a8, bichos = { "morc", "zumbi", "esquel", "lobiso" },
		chefe = { id = "b7", n = "Conde Valdrek, o Sangue Antigo", c = "humano", r = "valdrek", pele = 0xe0d4d8, esc = 2.1, hp = 280, d = 2.1, v = 18, xp = 620, m = 150, arma = "katana2" } },
	{ id = "thalassia", n = "Thalassia", r = "Homens-Peixe", ic = "🐟", cor = 0x4ad8e8, chao = { "Sand", 0xe0cc98 }, casa = { 0xd8f0ec, 0x2a9ab0, "Limestone" }, arv = "coral", ceu = 0xa0e8f0, bichos = { "caran", "caran", "medu", "serpM" },
		chefe = { id = "b8", n = "Abissar, o Rei do Abismo", c = "humano", r = "abissar", pele = 0x2a6a8a, esc = 2.6, hp = 300, d = 2.2, v = 15, xp = 700, m = 170, arma = "lanca2" } },
	{ id = "nivalgard", n = "Nivalgard", r = "Nortenhos", ic = "❄️", cor = 0x8adfff, chao = { "Snow", 0xe8f2f8 }, casa = { 0x8a6a50, 0xe6f0f6, "Wood" }, arv = "pinheiroNeve", ceu = 0xd8ecf8, bichos = { "loboG", "loboG", "troll", "golemG" },
		chefe = { id = "b9", n = "Colosso de Gelo", c = "golem", cor = 0x8ac4ea, luz = 0xffffff, esc = 1.9, hp = 260, d = 2, v = 11, xp = 560, m = 140, duro = true } },
	{ id = "jotunheim", n = "Jotunheim", r = "Gigantes", ic = "🏔️", cor = 0xb8a488, chao = { "Rock", 0x8a8070 }, casa = { 0x8a7a68, 0x6a5a48, "Rock" }, arv = "pinheiroNeve", ceu = 0xd0d4dc, bichos = { "mamute", "troll", "gigante", "golemP" },
		chefe = { id = "b10", n = "Hrungar, o Quebra-Montanhas", c = "humano", r = "jotun", pele = 0x9a9488, esc = 3.6, hp = 400, d = 2.6, v = 13, xp = 900, m = 220, arma = "machadao2", duro = true } },
}
D.IGNAROTH = { id = "ignaroth", n = "Ignaroth, o Dragão Vermelho", c = "dragao", cor = 0xb02a1c, cor2 = 0xe8b060, asa = 0x7a1810, esc = 1.45, hp = 480, d = 2.7, v = 16, xp = 1500, m = 400 }

-- alcance dos golpes dos guardiões, pelo tamanho de cada um
local function alcance(c)
	c.al = c.al or (c.c == "dragao" and 10 + 3 * c.esc or 5 + 2.6 * c.esc)
end
for _, r in D.REINOS do
	alcance(r.chefe)
end
alcance(D.IGNAROTH)

-- ===== HISTÓRIA (a mesma ordem do jogo) =====
D.MISSOES = {
	{ i = "fala", npc = "chefe", t = "Fale com o Chefe da Aldeia", p = { 10, 40 } },
	{ i = "lugares", q = 3, t = "Ande pela vila: o poço, o castelo e o portão", p = { 15, 50 } },
	{ i = "fala", npc = "chefe", t = "Conte ao Chefe da Aldeia o que você sentiu", p = { 10, 20 }, f = { "Um poço, um castelo e um portão… e você quase chorou?", "Há cinquenta anos, alguém saiu por esse portão com um *dragão*. Não voltou.", "Proteja a vila. Depois a gente conversa. E limpe as botas." } },
	{ i = "monstros", q = 5, t = "Proteja a vila: derrote monstros nos campos", p = { 30, 80 } },
	{ i = "fala", npc = "chefe", t = "Volte ao Chefe da Aldeia", p = { 50, 60 }, f = { "Cinco monstros! A minha avó fazia seis, mas ela tinha *joelhos bons*.", "Siga para o centro do mapa. A *Bruxa dos Nove Reinos* sabe quem você é.", "Use o portal da vila. Se enjoar, é normal." } },
	{ i = "fala", npc = "bruxa", t = "Encontre a Bruxa, na Região Central", p = { 30, 80 }, f = { "Demorou, hein? *Cinquenta anos* eu espero, e você chega com fome.", "Você entrou no portal de Nethrak com um dragão. Só a sua memória não voltou.", "Os guardiões dos reinos lembram de você. Vença cada um, e eles vão *falar*." } },
	{ i = "chefe", k = "b1", t = "Garra Selvagem: vença Rugnar", p = { 74, 260 }, m = "Rugnar conhece o seu cheiro: “Você voltou?”" },
	{ i = "chefe", k = "b2", t = "Sylvaris: vença Faeldor", p = { 78, 260 }, m = "Faeldor guarda uma sombra sua em Sylvaris." },
	{ i = "chefe", k = "b3", t = "Brumaforte: vença Dorgrim", p = { 82, 290 }, m = "Dorgrim diz que ensinou você a lutar." },
	{ i = "chefe", k = "b4", t = "Aurelion: vença Serafon", p = { 86, 290 }, m = "Serafon avisou: “Não mate o dragão.”" },
	{ i = "chefe", k = "b5", t = "Drakmor: vença Vorthax", p = { 90, 320 }, m = "Vorthax: dragão não destrói o que pode guardar." },
	{ i = "chefe", k = "b7", t = "Nocthar: vença o Conde Valdrek", p = { 98, 320 }, m = "Valdrek: alguém está mentindo para você." },
	{ i = "fala", npc = "bruxa", t = "Pergunte à Bruxa sobre o dragão", p = { 60, 160 }, f = { "Quem mentiu fui *eu*. Pronto, falei.", "O dragão não abriu o portal. Ele está *segurando* o portal, há cinquenta anos.", "Faltam dois guardiões. Depois, decida você." } },
	{ i = "chefe", k = "b8", t = "Thalassia: vença Abissar", p = { 102, 350 }, m = "Abissar: ninguém abriu o portal. Ele rachou." },
	{ i = "chefe", k = "b6", t = "Nethrak: vença Malgroth", p = { 94, 350 }, m = "Malgroth: os demônios só plantavam pimenta." },
	{ i = "chefe", k = "ignaroth", t = "Covil do Dragão, ao norte da Bruxa: enfrente Ignaroth", p = { 200, 400 }, m = "O dragão segurava os nove reinos. Agora é você." },
	{ i = "fim", t = "Você segura os nove reinos" },
}
D.LUGARES = { poco = "No poço, crianças gritavam um nome. O seu?", castelo = "No castelo, uma festa. Todos olhavam para você.", portao = "No portão, gente acenando. Você estava indo embora." }

D.FALAS = {
	chefe = { "Ah, você acordou! Caiu do céu, bem em cima do *repolho* da Dona Zulmira.", "Você não lembra de nada? Ande pela vila: o *poço*, o *castelo* e o *portão*.", "Quem sabe a cabeça volta. A do repolho, não." },
	chefeR = { "Os guardiões ficam nas *arenas* dos reinos. Leve comida.", "Se perder, eu digo que nunca te vi." },
	bruxa = { "Hoje não atendo sem memória. Volte *depois* de falar com o Chefe da Aldeia." },
	guarda = { "Parado! …Ah, é você. Pode ir. Eu treino essa frase *o dia inteiro*." },
	aldeao = { "Dizem que cada reino tem um guardião.", "Cuidado com os goblins à noite!", "Os slimes deixam uma gosma bem *estranha*.", "Quer lutar com amigos? A *Arena* fica na Região Central.", "O ferreiro faz as melhores armas do reino. Ele mesmo que disse." },
}
D.ATRIBUTOS = {
	{ "forca", "Combate de perto", "+10% de dano com armas de perto" },
	{ "vida", "Defesa", "+10 de vida e 1% menos dano" },
	{ "mana", "Energia", "+10 de mana e volta mais rápido" },
	{ "poder", "Magia", "+10% de dano dos poderes e do cajado" },
	{ "vel", "Armas", "+10% de dano com arcos e mais velocidade" },
}
-- treino necessário para a próxima maestria
function D.treino(nv: number): number
	return 60 + nv * 35
end
function D.reino(id)
	for i, r in D.REINOS do
		if r.id == id then
			return r, i
		end
	end
	return nil
end

-- ===== TÉCNICAS DAS ESPECIALIZAÇÕES (as mesmas do jogo do site) =====
local TEC = {
	{ "guardiao", "Guardião da Montanha", "🗿", 26, 30, "Um gigante de pedra luta ao seu lado por 12 s." },
	{ "falcao", "Falcão", "🦅", 20, 25, "O filhote da Brisa ataca os inimigos por 12 s." },
	{ "proteger", "Proteger", "🛡️", 16, 25, "Por 6 s você recebe metade do dano, e os inimigos por perto só atacam você." },
	{ "golpePesado", "Golpe Pesado", "🪓", 9, 22, "Uma pancada enorme na frente, que deixa os inimigos tontos." },
	{ "punhoCarregado", "Punho Carregado", "👊", 8, 20, "Junta força e solta um soco que atravessa tudo na frente." },
	{ "chamaCavalo", "Chamar o Cavalo", "🐴", 3, 8, "O seu cavalo vem correndo e você já monta. Use de novo para descer." },
	{ "carga", "Carga", "🏇", 10, 22, "Avança e atropela quem estiver no caminho. Montado, bate mais forte." },
	{ "invocaLobo", "Lobos Espirituais", "🐺", 22, 28, "Dois lobos feitos de luz caçam os seus inimigos por 16 s." },
	{ "invocaGolem", "Golem Arcano", "🗿", 30, 38, "Um golem esmaga os inimigos por 14 s, e eles vão atrás dele." },
	{ "labareda", "Labareda", "🌋", 5, 20, "Fogo: lança chamas à frente." },
	{ "mare", "Maré", "🌊", 6, 20, "Água: onda que fere, empurra e cura um pouco." },
	{ "peleDePedra", "Pele de Pedra", "🪨", 12, 20, "Terra: metade do dano recebido por 6 s." },
	{ "vendaval", "Vendaval", "🌪️", 10, 20, "Ar: +50% de velocidade por 5 s e empurra quem está perto." },
	{ "cura", "Luz Curativa", "💖", 8, 20, "Cura 60 de vida, e um pouco dos amigos por perto." },
	{ "maldicao", "Maldição", "👁️", 12, 28, "Marca até 5 inimigos por 6 s. Eles perdem vida e recebem 20% mais dano." },
	{ "dreno", "Dreno Vital", "🩸", 11, 26, "Puxa a vida de até 3 inimigos por perto." },
	{ "fumaca", "Bomba de Fumaça", "💨", 12, 20, "Os inimigos perdem você de vista por 3 s, e o próximo golpe causa x3." },
	{ "clone", "Clone de Sombra", "👥", 18, 30, "Duas sombras lutam ao seu lado por 8 s." },
	{ "esconde", "Esconder-se", "🌑", 14, 20, "Entra na própria sombra por 5 s. O golpe de surpresa causa x3." },
	{ "desafio", "Desafio", "⚔️", 14, 16, "Por 10 s, 40% mais dano no desafiado e 40% menos dano dele." },
	{ "contraAtaque", "Contra-Ataque", "🤺", 8, 14, "Em guarda por 1,2 s. Se alguém te acertar, você devolve o golpe." },
	{ "laminaVeneno", "Lâmina Envenenada", "🗡️", 16, 16, "Por 10 s, cada golpe envenena. Junta até 3 vezes." },
	{ "nuvemVeneno", "Nuvem de Veneno", "☠️", 14, 28, "Uma nuvem tóxica por 6 s." },
	{ "tiroPreciso", "Tiro de Precisão", "🎯", 8, 18, "Uma flecha que vai longe e atravessa todos no caminho." },
	{ "rajada", "Rajada Veloz", "🏹", 10, 22, "Sete flechas seguidas, uma atrás da outra." },
	{ "rastrear", "Rastrear", "🐾", 18, 12, "Mostra os inimigos por 14 s. Eles recebem 20% mais dano." },
	{ "armadilha", "Armadilha", "🪤", 7, 15, "Deixa uma armadilha no chão. Quem pisar fica preso por 3 s." },
	{ "chamaFera", "Chamar Fera", "🐗", 24, 28, "Uma criatura do reino onde você está luta ao seu lado por 20 s." },
	{ "domar", "Domar", "💚", 12, 22, "Faz amizade com uma criatura com metade da vida ou menos, por 45 s." },
	{ "flechasGuiadas", "Flechas Guiadas", "💫", 8, 24, "Cinco flechas de magia que perseguem os inimigos." },
	{ "flechaElemental", "Flecha Elemental", "🔥", 9, 26, "Muda a cada uso: fogo explode, gelo congela e raio salta." },
	-- poderes de raça
	{ "purifica", "Purificação", "🕊️", 10, 20, "Tira os efeitos ruins e cura um pouco." },
	{ "instinto", "Instinto Bestial", "🐾", 20, 10, "Por 8 s, mais força, velocidade e defesa, e você vê os inimigos." },
	{ "formaDragao", "Transformação Dracônica", "🐉", 40, 0, "Por 20 s, mais forte, mais rápido e mais resistente." },
	{ "sangue", "Beber sangue", "🩸", 4, 0, "Recupera um quarto da vida com o inimigo mais perto." },
	{ "visao", "Olhar ao longe", "👁️", 0, 0, "Enxerga mais longe." },
	{ "oficina", "Oficina do Anão", "⚒️", 0, 0, "Forja armas e armaduras em qualquer lugar." },
}
for _, t in TEC do
	D.HAB[t[1]] = { n = t[2], ic = t[3], cd = t[4], mana = t[5], d = t[6] }
end
local TX = { giratorio = "Gira a arma e fere todos ao redor.", investida = "Avança com o escudo e derruba quem está na frente.", terremoto = "Pula e racha o chão.", bolaFogo = "Lança uma bola que explode.", gelo = "Congela quem está na frente por 3 s.", relampago = "Um raio que salta entre 4 inimigos.", passoSombrio = "Avança, fica intocável, e o próximo golpe causa x3.", estrelas = "Cinco estrelas de metal em leque.", maosSombra = "As sombras agarram até 6 inimigos por perto.", tiroTriplo = "Três flechas em leque.", flechaVento = "Uma flecha que atravessa todos.", chuvaFlechas = "Flechas caem do céu em volta do inimigo.", curaAnjo = "Usa mana para recuperar vida.", flamejante = "Cospe fogo à frente. Mais forte na forma de dragão." }
for k, t in TX do
	D.HAB[k].d = t
end
table.insert(D.CLASSES.guerreiro.hab, "guardiao")
table.insert(D.CLASSES.arqueiro.hab, "falcao")
D.HAB_RACA = { anao = { "oficina" }, elfo = { "visao" }, anjo = { "curaAnjo", "purifica" }, fera = { "instinto" }, dragao = { "formaDragao", "flamejante" }, vampiro = { "sangue" }, humano = {}, demonio = {}, peixe = {} }
D.MAX_MAESTRIA, D.MAX_ESPERA = 10, 120
D.MAXIMA = {
	humano = { n = "Hora do Herói", ic = "🌟", dur = 20, d = "Por 20 s a sua vida, o seu dano, a sua velocidade e a sua defesa sobem 50%." },
	fera = { n = "Fera Total", ic = "🐺", dur = 30, d = "Você vira o Lobo Guerreiro por 30 s: muito forte e com um salto enorme." },
	elfo = { n = "Guardião da Floresta", ic = "🌳", dur = 30, d = "Uma árvore gigante luta por você durante 30 s. Os inimigos vão atrás dela." },
	anao = { n = "Armadura de Runas", ic = "🗿", dur = 30, d = "Por 30 s quase nada te machuca, e cada golpe racha o chão." },
	anjo = { n = "Julgamento Divino", ic = "⚖️", dur = 8, d = "Por 8 s, pilares de luz caem em cima dos inimigos." },
	demonio = { n = "Portal de Nethrak", ic = "🌋", dur = 30, d = "Solta 5 diabretes e um cão infernal para lutar por você durante 30 s." },
	vampiro = { n = "Noite Eterna", ic = "🌕", dur = 30, d = "O céu vira noite por 30 s. Você fica mais forte, mais rápido e suga vida." },
	peixe = { n = "Chamado do Kraken", ic = "🐙", dur = 20, d = "Por 20 s, tentáculos gigantes saem do chão e batem nos inimigos." },
	dragao = { n = "Forma de Ignaroth", ic = "🐉", dur = 30, d = "Por 30 s, atacar cospe fogo e você recebe muito menos dano." },
}

-- ===== ESPECIALIZAÇÕES: quatro caminhos para cada classe =====
D.ESPEC_MAESTRIA, D.ESPEC_TROCA = 5, 100
D.ESPEC = {
	guerreiro = {
		{ id = "guardiao", n = "Guardião", ic = "🛡️", b = "Vida +35%, 20% menos dano, um pouco mais lento", hab = { "proteger" } },
		{ id = "berserker", n = "Berserker", ic = "🔥", b = "Dano corpo a corpo +25%", hab = { "golpePesado" } },
		{ id = "monge", n = "Monge", ic = "👊", b = "15% de chance de golpe preciso (dano x2)", hab = { "punhoCarregado" } },
		{ id = "cavaleiro", n = "Cavaleiro", ic = "🐴", b = "Cavalo próprio, de graça, e luta montado", hab = { "chamaCavalo", "carga" } },
	},
	mago = {
		{ id = "invocador", n = "Invocador", ic = "🌀", b = "Nunca luta sozinho", hab = { "invocaLobo", "invocaGolem" } },
		{ id = "elemental", n = "Elemental", ic = "🌋", b = "Fogo, água, terra e ar", hab = { "labareda", "mare", "peleDePedra", "vendaval" } },
		{ id = "medico", n = "Médico", ic = "💚", b = "Cura a si mesmo e aos amigos", hab = { "cura" } },
		{ id = "bruxo", n = "Bruxo", ic = "🕯️", b = "Quem ele marca recebe 20% mais dano", hab = { "maldicao", "dreno" } },
	},
	assassino = {
		{ id = "ninja", n = "Ninja", ic = "🥷", b = "Corrida ninja, mais rápida", hab = { "fumaca", "clone" } },
		{ id = "sombra", n = "Sombra", ic = "🌑", b = "Entra na própria sombra", hab = { "esconde" } },
		{ id = "duelista", n = "Duelista", ic = "🤺", b = "Mais forte contra quem ele desafia", hab = { "desafio", "contraAtaque" } },
		{ id = "veneficista", n = "Veneficista", ic = "🧪", b = "Os venenos se juntam no inimigo", hab = { "laminaVeneno", "nuvemVeneno" } },
	},
	arqueiro = {
		{ id = "atirador", n = "Atirador", ic = "🎯", b = "Até 30% mais dano em quem está longe", hab = { "tiroPreciso", "rajada" } },
		{ id = "cacador", n = "Caçador", ic = "🐾", b = "Quem ele rastreia recebe 20% mais dano", hab = { "rastrear", "armadilha" } },
		{ id = "bestiario", n = "Bestiário", ic = "🦊", b = "Cada reino tem uma fera diferente", hab = { "chamaFera", "domar" } },
		{ id = "mistico", n = "Arqueiro Místico", ic = "✨", b = "As flechas dele têm vida própria", hab = { "flechasGuiadas", "flechaElemental" } },
	},
}
function D.espec(classe, id)
	for _, e in D.ESPEC[classe or ""] or {} do
		if e.id == id then
			return e
		end
	end
	return nil
end
-- técnicas que o personagem tem agora, na ordem dos botões (até 8)
function D.tecnicas(classe, esp)
	local o = {}
	for _, h in D.CLASSES[classe].hab do
		table.insert(o, h)
	end
	local e = D.espec(classe, esp)
	for _, h in e and e.hab or {} do
		table.insert(o, h)
	end
	return o
end

-- ===== FERREIRO: peças de armadura e espadas anãs, com durabilidade =====
D.MAT = { madeira = { "🪵", "Madeira" }, gosma = { "🟢", "Gosma de slime" }, dente = { "🦷", "Dente de goblin" }, couro = { "🟤", "Couro" }, ferro = { "⛓️", "Minério de ferro" } }
D.ORDEM_MAT = { "ferro", "couro", "dente", "madeira", "gosma" }
D.LARGA = { slime = "gosma", goblin = "dente", kobold = "dente", diab = "dente", lobo = "couro", javali = "couro", orc = "couro", mino = "couro", troll = "couro", lobiso = "couro", loboG = "couro", mamute = "couro", grifo = "couro", cao = "couro", harpia = "couro", gigante = "couro", draco = "couro", ent = "madeira", cogu = "madeira", aranha = "madeira", serpe = "madeira", morc = "dente", zumbi = "dente", serpM = "couro", medu = "gosma" }
D.PECAS = { { "elmo", "🪖", "Elmo" }, { "peito", "🛡️", "Peitoral" }, { "braco", "🧤", "Braçadeiras" }, { "perna", "👖", "Perneiras" }, { "bota", "🥾", "Botas" } }
D.METAIS = {
	{ n = "de Ferro", d = 60, cor = 0x8a929e, def = { 2, 4, 2, 2, 2 }, c = { { ferro = 3 }, { ferro = 5, couro = 1 }, { ferro = 2 }, { ferro = 3 }, { ferro = 2 } }, o = { 25, 45, 20, 25, 20 } },
	{ n = "de Aço", d = 110, cor = 0xd0d8e4, def = { 4, 6, 3, 4, 3 }, c = { { ferro = 6, couro = 1 }, { ferro = 9, couro = 2 }, { ferro = 5, couro = 1 }, { ferro = 6, couro = 1 }, { ferro = 5, couro = 1 } }, o = { 80, 130, 60, 80, 60 } },
	{ n = "da Montanha", d = 200, cor = 0x6a7c98, def = { 6, 9, 4, 6, 5 }, c = { { ferro = 11, dente = 3 }, { ferro = 16, dente = 4, couro = 3 }, { ferro = 9, dente = 2 }, { ferro = 11, dente = 3 }, { ferro = 9, dente = 2 } }, o = { 240, 380, 180, 240, 190 } },
}
for i, e in { { "anaF", "Espada Anã de Ferro", 2.6, 160, { ferro = 5, madeira = 2 }, 50 }, { "anaA", "Espada Anã de Aço", 3.8, 320, { ferro = 10, couro = 2, madeira = 2 }, 160 }, { "anaM", "Espada da Montanha", 5, 600, { ferro = 18, couro = 3, dente = 4 }, 480 } } do
	D.ARMAS[e[1]] = { n = e[2], ic = "⚒️", d = 0.45, f = e[3], al = 8.5, ang = 0.2, g = "perto", mov = { "dir", "esq", "cima" }, o = e[6], x = "Feita pelo ferreiro anão. Aguenta " .. e[4] .. " golpes até o conserto.", dur = e[4], c = e[5], ana = i }
	table.insert(D.ORDEM_ARMAS, e[1])
end

-- ===== CAVALOS DE ALUGUEL =====
D.CAVALOS = { { n = "Trigo, o castanho", c = 0x8a5630, j = 0x2a1a10, v = 1.5, o = 15 }, { n = "Noite, o negro", c = 0x2c2a30, j = 0x111014, v = 1.7, o = 25 }, { n = "Nevasca, o branco", c = 0xe8e4da, j = 0xb8b0a4, v = 1.9, o = 40 } }
D.ALUGUEL = 300

-- ===== CHEFES DO PORTAL E DAS TORRES =====
local function ara(n, cor, cor2, esc)
	return { n = n, c = "aranha", cor = cor, cor2 = cor2, esc = esc or 2.4, d = 1.5, v = 16 }
end
local function ogro(n, pele, arma, r)
	return { n = n, c = "humano", r = r or "troll", pele = pele, esc = 2.2, arma = arma or "marreta1", d = 1.7, v = 13 }
end
local function gol(n, cor, luz)
	return { n = n, c = "golem", cor = cor, luz = luz, esc = 1.7, d = 1.8, v = 11, duro = true }
end
local function lich(n, pele, r)
	return { n = n, c = "humano", r = r or "esquel", pele = pele, esc = 1.8, arma = "cajado", d = 1.6, v = 13 }
end
local CH = {
	aranha = ara("Arakna, a Aranha Gigante", 0x3a2c44, 0xc04aff, 2.8), ogro = ogro("Grumak, o Rei Ogro", 0x6a8a4a, "machadao1", "orc"), golem = gol("Colosso de Gelo", 0x8ac4ea, 0xffffff), lich = lich("Morvath, o Rei Lich", 0xd8e8d0),
	dragao = { n = "Ignaroth, o Dragão Vermelho", c = "dragao", cor = 0xb02a1c, cor2 = 0xe8b060, asa = 0x7a1810, esc = 1.1, d = 2.2, v = 15 },
	cAra = ara("Dona Juba, a Aranha-Leão", 0xb87a34, 0xffd070), cUrr = ogro("Urrão, o Dono da Caverna", 0x7a5a3a), cMus = ara("Musgosa, a Tecelã da Mata", 0x3a6a34, 0xb8ff7a), cToc = gol("Toco Velho, o Tronco que Anda", 0x6b4a2c, 0x5ac05a),
	cPed = gol("Pedregão, o Teimoso", 0x86807a, 0xe8a03a), cMar = ogro("Martelão, o Mestre da Fornalha", 0xa8705a, "marreta2"), cCol = gol("Colosso de Mármore", 0xf0ece2, 0xf0c860), cEsc = lich("O Escriba do Silêncio", 0xfff8ea),
	cEsm = ogro("Escamão, o Carrasco", 0x5a8a4a, "machadao1", "kobold"), cDra = { n = "Cinzento, o Dragão das Cinzas", c = "dragao", cor = 0x6a6a70, cor2 = 0xb8b8b0, asa = 0x44444c, esc = 0.8, d = 1.9, v = 15 }, cVcr = ara("Viúva Carmim", 0x6a1020, 0xff5a6a), cMor = lich("O Mordomo sem Rosto", 0xe0d8e0, "zumbi"),
	cCor = gol("Coralino, o Recife Vivo", 0xe07a7a, 0x5affea), cCap = lich("O Capitão Afogado", 0x7ab0a8, "zumbi"), tOgr = ogro("Gorvak, o Carcereiro", 0x8a3a2a, "mangual2"), tGol = gol("Colosso de Lava", 0x3a2a2c, 0xff7a1a), tAra = ara("Viúva de Brasa", 0x2a1a1a, 0xff7a1a), tLic = lich("Zahar, o Arquivista", 0xe8dcc0),
	tRei = { n = "O Senhor da Torre", c = "humano", r = "malgroth", pele = 0x3a3444, esc = 2.6, arma = "colossal2", d = 2.4, v = 15 },
}
for _, c in CH do
	alcance(c)
end
D.CHEFES = CH
D.BICHOS.arqueiroE = { n = "Esqueleto arqueiro", c = "humano", hp = 6, d = 0.9, v = 11, xp = 20, m = 5, al = 45, pele = 0xe8e4d4, r = "esquel", arma = "arco", tiro = 0xf4e8c8 }
D.BICHOS.cavaleiroC = { n = "Cavaleiro caído", c = "humano", hp = 14, d = 1.3, v = 13, xp = 34, m = 9, al = 8, esc = 1.1, pele = 0x9a94a8, r = "esquel", arma = "espadaGrande" }
D.BICHOS.cultista = { n = "Cultista", c = "humano", hp = 8, d = 1.2, v = 11, xp = 24, m = 7, al = 45, pele = 0xb8a8c0, r = "zumbi", arma = "cajado", tiro = 0xb04bff }
local ab = { esq = "esquel", gob = "goblin", ara = "aranha", arq = "arqueiroE", bru = "orc", gelo = "golemG", cav = "cavaleiroC", cul = "cultista", imp = "diab", bra = "golemL", ped = "golemP", gua = "cavaleiroC" }
D.ABREV = ab
-- temas das salas: chão, parede, luz, céu escuro
D.TEMAS = { { 0x4a4650, 0x77707f, 0xffa040, "Slate" }, { 0x5a5c4a, 0x68704a, 0x9aff5a, "Cobblestone" }, { 0x7f9fb4, 0x8fb8d4, 0x7ad4ff, "Glacier" }, { 0x524c5e, 0x5c4d73, 0xb04bff, "Slate" }, { 0x3a2c2a, 0x4a3834, 0xff5a1a, "Basalt" } }
D.FASES = {
	{ n = "Cripta dos Ossos", t = 1, o = { { { "esq", 3 } }, { { "esq", 3 }, { "gob", 2 } } } },
	{ n = "Ninho das Teias", t = 1, o = { { { "ara", 5 } } }, b = "aranha", hp = 70 },
	{ n = "Toca dos Goblins", t = 2, o = { { { "gob", 5 } }, { { "gob", 3 }, { "arq", 2 } }, { { "bru", 1 }, { "gob", 3 } } } },
	{ n = "Trono do Ogro", t = 2, o = { { { "bru", 2 }, { "gob", 2 } } }, b = "ogro", hp = 130 },
	{ n = "Salões Gelados", t = 3, o = { { { "gelo", 3 } }, { { "gelo", 2 }, { "arq", 3 } }, { { "gelo", 4 } } } },
	{ n = "Coração da Geleira", t = 3, o = { { { "gelo", 3 } } }, b = "golem", hp = 210 },
	{ n = "Necrópole Esquecida", t = 4, o = { { { "cav", 3 } }, { { "cul", 3 }, { "esq", 3 } }, { { "cav", 3 }, { "cul", 2 } } } },
	{ n = "Altar dos Mortos", t = 4, o = { { { "cav", 2 }, { "cul", 2 } } }, b = "lich", hp = 300 },
	{ n = "Boca do Vulcão", t = 5, o = { { { "imp", 4 } }, { { "imp", 3 }, { "bra", 2 } }, { { "bra", 3 }, { "imp", 4 } } } },
	{ n = "Covil do Dragão", t = 5, o = {}, b = "dragao", hp = 480 },
}
-- torres: chave = número do reino
D.ANDARES = 15
D.TORRES = {
	[1] = { n = "Torre de Valdoria", m = { "tAra", "tLic" }, f = { "esq", "arq", "cul", "imp" }, s = { "cav", "bra" }, nv = 26, se = { "Arsenal", "Biblioteca Proibida", "Salão do Trono" }, tm = { 0x6e6c78, 0x747082, 0xffc860, "Slate" }, top = "tRei" },
	[2] = { n = "Torre das Presas", m = { "cAra", "cUrr" }, f = { "gob", "ara", "esq" }, s = { "bru", "gob" }, nv = 2, se = { "Toca de Baixo", "Salão dos Caçadores", "Pico do Uivo" }, tm = { 0x8a6c46, 0x94703e, 0xffa83a, "WoodPlanks" } },
	[3] = { n = "Torre das Raízes", m = { "cMus", "cToc" }, f = { "ara", "gob", "arq" }, s = { "bru", "cul" }, nv = 4, se = { "Raízes", "Tronco Oco", "Copa" }, tm = { 0x5e6a42, 0x6e5a3a, 0x8aff8a, "Wood" } },
	[4] = { n = "Torre da Bigorna", m = { "cPed", "cMar" }, f = { "gob", "esq" }, s = { "ped", "bru" }, nv = 7, se = { "Mina", "Grande Fornalha", "Salão das Runas" }, tm = { 0x6c6864, 0x77716a, 0xffa040, "Slate" } },
	[5] = { n = "Torre das Nuvens", m = { "cCol", "cEsc" }, f = { "esq", "arq", "cul" }, s = { "gua", "cav" }, nv = 10, se = { "Jardim de Nuvens", "Biblioteca de Luz", "Salão dos Sinos" }, tm = { 0xe6dfcc, 0xe2dac8, 0xffe9a0, "Marble" } },
	[6] = { n = "Torre das Escamas", m = { "cEsm", "cDra" }, f = { "imp", "gob", "arq" }, s = { "bra", "bru" }, nv = 13, se = { "Ninho dos Ovos", "Salão das Escamas", "Boca do Vulcão" }, tm = { 0x5e443c, 0x6e463c, 0xff8a3a, "Sandstone" } },
	[7] = { n = "Torre de Nethrak", m = { "tOgr", "tGol" }, f = { "imp", "cul", "esq" }, s = { "bra", "ped" }, nv = 22, se = { "Prisão", "Fornalha", "Salão do Trono" }, tm = { 0x4a3630, 0x5e463e, 0xff6a1a, "Basalt" } },
	[8] = { n = "Torre da Meia-Noite", m = { "cVcr", "cMor" }, f = { "esq", "cul", "ara" }, s = { "cav", "gua" }, nv = 16, se = { "Adega", "Salão de Baile", "Quarto da Lua" }, tm = { 0x5a5268, 0x4c4660, 0xff7a8a, "Brick" } },
	[9] = { n = "Torre das Marés", m = { "cCor", "cCap" }, f = { "esq", "gob", "arq" }, s = { "gelo", "cav" }, nv = 19, se = { "Recife", "Naufrágio", "Fossa Funda" }, tm = { 0x5e8a94, 0x4a7c8c, 0x8af0ff, "Limestone" } },
}
function D.andar(k, i)
	local t = D.TORRES[k]
	local f = { n = t.se[math.min(3, math.ceil(i / 5))], t = t.tm, o = {}, nv = t.nv + (i - 1) * 0.3 }
	local q = 3 + math.floor(i / 5)
	if i == 15 then
		f.guarda = k
		f.o = { { { t.s[1], 2 }, { t.f[1], 2 } } }
	elseif i % 5 == 0 then
		f.b = t.m[i / 5]
		f.hp = 45 + (t.nv + i * 0.3) * 8
		f.o = { { { t.f[1], q } } }
	else
		f.o = { { { t.f[(i - 1) % #t.f + 1], q } }, { { t.f[i % #t.f + 1], q - 1 }, { t.s[i % 2 + 1], i > 5 and 2 or 1 } } }
	end
	return f
end
-- pedidos dos moradores e coisas que se acha no chão (chave = número do reino)
D.PEDIDOS = {
	[2] = { m = "ambar", ic = "🟠", n = "Âmbar da mata", pr = 12, cor = 0xffa020, compra = "Colhedora Iúna", npc = "Batedor Tork", rc = { "fera", "anao" }, qn = "O apito quebrado", b = "orc", q = 4, mo = 55, xp = 85,
		h = { "Olhe contra o sol. Viu o bichinho dentro? É *âmbar da mata*. Ele dorme aí há um milhão de anos.", "O Tronco Oco chora âmbar quando o vento muda. O resto fica caído pela savana. Eu pago *12 moedas* por pedaço." }, s = "O bichinho mandou lembranças.",
		qh = { "Fiu! …Fiu! …Nada. Está *quebrado*.", "Este apito chamava o meu irmão para jantar. Ele ouvia do outro lado do rio.", "Os orcs pisaram no apito. E agora eles acampam bem no caminho por onde ele volta.", "Eu conserto o apito. Você tira os orcs da trilha? São *4 orcs*. Eu pago *55 moedas de ouro*." }, qd = { "Orc faz barulho até *dormindo*. É só escutar." }, qf = { "Fiu! Ele veio! Veio *correndo* e já perguntou o que tinha para comer.", "Aqui, *55 moedas*. Ele comeu tudo. Nem deixou para você. *Desculpe.*" }, qz = { "Agora ele também tem um apito. Ninguém mais *dorme* nesta casa." } },
	[3] = { m = "florLunar", ic = "🌸", n = "Flor lunar", pr = 12, cor = 0xd8b8ff, compra = "Perfumista Naële", npc = "Luthier Orin", rc = { "elfo", "humano" }, qn = "A corda que falta", b = "serpe", q = 4, mo = 60, xp = 90,
		h = { "Sinta o cheiro. É *flor lunar*. Ela só abre quando acha que ninguém está olhando.", "Nascem pela floresta, longe das trilhas. Eu pago *12 moedas* por flor. Não arranque a raiz. Ela fica *triste*." }, s = "Vai virar perfume. Ou chá. Às vezes eu confundo.",
		qh = { "Silêncio… Ouviu? A harpa está tocando *errado*.", "Meu mestre fez esta harpa para ser tocada só pelo vento. Quando ele partiu, eu prometi cuidar dela.", "Uma serpente roubou uma corda. Uma *corda*! Para fazer ninho!", "Sem ela, o vento passa e não diz nada. Você enfrentaria *4 serpentes gigantes*? Eu tenho *60 moedas de ouro*." }, qd = { "A corda brilha. Se a serpente estiver brilhando, *é essa*." }, qf = { "Escute. …É a música dele. O vento *lembrou*.", "Suas *60 moedas*. E fique mais um pouco. A próxima parte é a mais bonita." }, qz = { "Hoje o vento tocou uma música nova. Acho que era para *você*." } },
	[4] = { m = "geodo", ic = "💠", n = "Geodo azul", pr = 14, cor = 0x58c8ff, compra = "Garimpeiro Dunk", npc = "Maquinista Hilda", rc = { "anao", "humano" }, qn = "A broca do papai", b = "golemP", q = 2, mo = 75, xp = 110,
		h = { "Por fora é pedra feia. Por dentro é céu. *Geodo azul!* Igualzinho ao meu cunhado… não, ele é feio *dos dois lados*.", "Tem pelos cantos da caverna. Pago *14 moedas* por geodo. Quebrado eu também pago. Mas eu *choro*." }, s = "Já ouvi este aqui *brilhar*. Juro.",
		qh = { "Cuidado onde pisa! …Tudo bem, essa peça já estava torta.", "Meu pai construiu esta broca. Dizia que ela ia chegar *do outro lado do mundo*. Chegou até aqui.", "Dois golens de pedra moram bem na frente. Toda vez que eu ligo o motor, eles vêm *reclamar do barulho*.", "Eu só queria ligar mais uma vez. Para ele. Você tira *2 golens de pedra* do caminho? Eu pago *75 moedas de ouro*." }, qd = { "Golem é lento, mas *guarda rancor*. Não fique parado." }, qf = { "Ligou! Andou *um palmo*! O maior palmo da história de Brumaforte!", "Toma, *75 moedas*. O pai ia dizer que faltou óleo. *E ia sorrir.*" }, qz = { "Mais um palmo hoje! Nesse ritmo, chego do outro lado em… *nove mil anos*." } },
	[5] = { m = "penaOuro", ic = "🪶", n = "Pena dourada", pr = 14, cor = 0xffd860, compra = "Costureira Célia", npc = "Sineiro Amadeu", rc = { "anjo", "elfo" }, qn = "O sino mudo", b = "harpia", q = 4, mo = 60, xp = 90,
		h = { "Não é minha! Quer dizer… *pena dourada* cai de todo mundo por aqui. É normal. *É da idade.*", "Elas ficam pousadas pelas ilhas. Eu pago *14 moedas* por pena. Faço travesseiros. Quem dorme neles *flutua* um pouco." }, s = "Vai dar um belo travesseiro. *Não olhe para baixo* quando acordar.",
		qh = { "BOM DIA! …Desculpe. Trabalho com sino. Falo ALTO.", "Todo dia eu tocava à tarde, para quem estava longe achar o caminho de casa.", "As harpias não gostam do som. Levaram o badalo. E ontem três pessoas *se perderam na neblina*.", "Elas voltam se virem o sino inteiro. Você espanta *4 harpias*? Eu guardei *60 moedas de ouro*." }, qd = { "Tape os ouvidos quando elas gritarem. Eu *já não ouço mais nada* mesmo." }, qf = { "BLÉM! Ouviu? Os três que se perderam *acabaram de chegar*!", "AQUI, *60 MOEDAS*! …Desculpe. Aqui, 60 moedas." }, qz = { "Hoje uma senhora veio só para dizer que ouviu lá de longe. *Eu chorei alto também.*" } },
	[6] = { m = "obsidiana", ic = "⬛", n = "Obsidiana", pr = 14, cor = 0x3a2a4a, compra = "Vidreira Kaya", npc = "Historiador Brann", rc = { "dragao", "anao" }, qn = "A página queimada", b = "escor", q = 4, mo = 65, xp = 95,
		h = { "Cuidado, corta! Isto é *obsidiana*. É lava que esfriou com raiva.", "Fica espalhada perto do vulcão e pelo deserto. Eu pago *14 moedas* por pedaço. Faço espelhos. Eles mostram você *um pouco mais bravo*." }, s = "Este vai virar um espelho dos bons.",
		qh = { "Não encoste no dente! …É que ele ainda *morde*. Às vezes.", "Este é o crânio do primeiro dragão. Eu escrevo a história dele. Já são quarenta anos e duzentas páginas.", "Ontem um escorpião subiu na mesa. Eu me assustei. O lampião caiu. Perdi a *última página*.", "Eu lembro cada palavra. Só não consigo escrever com escorpião na cadeira. Tiraria *4 escorpiões gigantes* daqui? Pago *65 moedas de ouro*." }, qd = { "Olhe a ponta da cauda, nunca as garras. *Página 87.*" }, qf = { "Terminei! A última frase é sobre alguém que ajudou um velho sem nem *saber a história*.", "São *65 moedas*. E o seu nome está lá. Com letra *bonita*." }, qz = { "Comecei outro livro. É sobre *escorpiões*. Tenho muita raiva para escrever." } },
	[7] = { m = "brasaEterna", ic = "🔥", n = "Brasa eterna", pr = 14, cor = 0xff5a1a, compra = "Foguista Mora", npc = "Carcereiro Vask", rc = { "demonio", "vampiro" }, qn = "Quatro cães soltos", b = "cao", q = 4, mo = 65, xp = 95,
		h = { "Frio? Aqui? Tome, segure. *Brasa eterna*. Nunca apaga. Minha avó usava como *travesseiro*.", "Tem no chão, por aí. É só não pisar descalço. Pago *14 moedas* por brasa." }, s = "Quentinha! Vai para o forno do pão.",
		qh = { "Está vendo estas correntes? São *quatro*. Contei de novo hoje. Todo dia eu conto.", "Cada uma segurava um cão infernal. O obelisco cantava e eles dormiam. Aí a pedra *partiu*.", "Eu criei os quatro desde filhotes. Agora não me conhecem mais.", "Eu não consigo. Você consegue. Pare os *4 cães infernais* antes que eles achem alguém. São *65 moedas de ouro*. É o meu ano inteiro." }, qd = { "O maior tem uma orelha caída. Foi ele que me ensinou a *rir*." }, qf = { "Acabou, então. …Obrigado por não fingir que foi fácil.", "*65 moedas*. E olhe só: um deles deixou *um filhote*. Está mordendo a minha bota." }, qz = { "O filhote dorme em cima da corrente. Eu *não prendo* mais ninguém." } },
	[8] = { m = "rosaNegra", ic = "🥀", n = "Rosa negra", pr = 13, cor = 0x7a1a38, compra = "Florista Morgana", npc = "Relojoeiro Edgar", rc = { "vampiro", "humano" }, qn = "Um minuto a mais", b = "zumbi", q = 5, mo = 60, xp = 90,
		h = { "Uma *rosa negra*. Ela só murcha quando alguém mente perto dela. Aqui na loja duram *três dias*.", "Crescem pela névoa, longe do lampião. Pago *13 moedas* por flor." }, s = "Que linda. E repare: *não murchou*.",
		qh = { "Que horas são? …Não precisa responder. Aqui são *sempre meia-noite*.", "Este relógio parou na noite em que a minha esposa saiu para comprar pão. Eu deixei parado. Para ela não chegar *atrasada*.", "Ontem eu quis dar corda. Pela primeira vez. Mas os zumbis batem na porta quando ouvem o tique-taque.", "Eu acho que está na hora. Você seguraria *5 zumbis* enquanto eu dou corda? Tenho *60 moedas de ouro*." }, qd = { "Eles são lentos. *Eu também fui.* Tenha paciência." }, qf = { "Tique. Taque. …Meia-noite *e um*.", "Aqui, *60 moedas*. Vou comprar pão. A padaria deve abrir *de manhã*. Vai ter manhã!" }, qz = { "Comprei dois pães. Um eu dei para a *florista*. Ela ficou vermelha. Vampira, mas ficou." } },
	[9] = { m = "coralVivo", ic = "🪸", n = "Coral vivo", pr = 13, cor = 0xff7a8a, compra = "Jardineira Marila", npc = "Vigia Nuno", rc = { "peixe", "anao" }, qn = "O sono da pérola", b = "caran", q = 4, mo = 60, xp = 90,
		h = { "Encoste o dedo. Ele *aperta de volta*! É *coral vivo*.", "Cresce solto no fundo. Eu replanto tudo no jardim. Pago *13 moedas* por muda." }, s = "Bem-vindo ao jardim, pequenino.",
		qh = { "Mais baixo. Ela está dormindo. A *ostra*.", "Quando ela dorme bem, a pérola acende. E quem mora no fundo escuro consegue ver o caminho.", "Os caranguejos descobriram que dá para *batucar* na concha. A noite inteira. Eles até dançam.", "Eu já pedi por favor. Eles me beliscaram. Você afasta *4 caranguejos gigantes*? Tenho *60 moedas de ouro*. Estão um pouco molhadas." }, qd = { "Caranguejo anda de lado. Ataque de *frente*. Ele se confunde." }, qf = { "Olhe! Acendeu! Dá para ver até a *minha casa*!", "São *60 moedas*. Escorrem um pouco, mas *valem*." }, qz = { "Um caranguejo voltou e pediu desculpas. Agora ele batuca *música de ninar*." } },
}
return D
