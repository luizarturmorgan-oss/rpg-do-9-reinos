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
	flamejante = { n = "Sopro Flamejante", ic = "🐉", cd = 9, mana = 25 },
}
D.HAB_RACA = { anjo = "curaAnjo", dragao = "flamejante" }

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
return D
