-- Legends of Eternia no Roblox: tudo que vale (dano, moedas, missões e save) acontece aqui, no servidor
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local DSS = game:GetService("DataStoreService")
local Debris = game:GetService("Debris")
local L = RS:WaitForChild("Legends")
local Dados = require(L.Dados)
local Boneco = require(L.Boneco)
local Roupas = require(L.Roupas)
local Armas = require(L.Armas)
local Criaturas = require(L.Criaturas)
local Mapa = require(L.Mapa)
local CF, V3 = CFrame.new, Vector3.new

local function remoto(classe, nome)
	local r = Instance.new(classe)
	r.Name = nome
	r.Parent = L
	return r
end
local evAcao = remoto("RemoteEvent", "Acao") :: RemoteEvent
local evAviso = remoto("RemoteEvent", "Aviso") :: RemoteEvent
local evEfeito = remoto("RemoteEvent", "Efeito") :: RemoteEvent
local evEstado = remoto("RemoteEvent", "Estado") :: RemoteEvent
local evAbre = remoto("RemoteEvent", "Abre") :: RemoteEvent
local fnPede = remoto("RemoteFunction", "Pede") :: RemoteFunction

local function pastaNova(n)
	local f = Instance.new("Folder")
	f.Name = n
	f.Parent = workspace
	return f
end
local fMon, fNpc = pastaNova("Monstros"), pastaNova("Moradores")
local mapa = workspace:FindFirstChild("Mapa") or Mapa.construir(workspace)

-- ===================== SAVE =====================
local loja: any = nil
pcall(function()
	loja = DSS:GetDataStore("LegendsOfEternia_v1")
end)
type Perfil = { [string]: any }
local P: { [Player]: Perfil } = {}
-- ferramentas compartilhadas com o módulo Aventura (técnicas, torres, forja, cavalo...)
local S: any = { P = P }
local SALVA = { "giros", "raca", "classe", "moedas", "honra", "xp", "maestria", "pontos", "atr", "armas", "arma", "roupas", "roupa", "missao", "conta", "lugares", "kills", "cabelo", "corte", "lembra", "esp", "dom", "mats", "pecas", "uso", "gasta", "torres", "fases", "ped", "hr", "cfg", "obra", "itr", "mas", "evo", "espDe", "ven", "vig", "brx", "tut", "fim" }
-- a honra soma no total e no reino em que o jogador está
function S.honra(pl: Player, p: Perfil, n: number)
	p.honra += n
	local r = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not r then
		return
	end
	for i = 1, #Dados.REINOS do
		if ((Mapa.lugar(i).Position - r.Position) * V3(1, 0, 1)).Magnitude < 330 then
			local k = "r" .. i
			p.hr[k] = (p.hr[k] or 0) + n
			return
		end
	end
end
local function novoPerfil(): Perfil
	return { giros = Dados.GIROS, moedas = 50, honra = 0, xp = 0, maestria = 1, pontos = 0, atr = { forca = 0, vida = 0, mana = 0, poder = 0, vel = 0 }, armas = { espada = true }, arma = "espada", roupas = { comum = true, c_guerreiro = true, c_mago = true, c_arqueiro = true, ninja = true }, roupa = "comum", missao = 1, conta = 0, lugares = {}, kills = 0, cabelo = 1, corte = 1, lembra = {}, dom = {}, mats = {}, pecas = {}, uso = {}, gasta = {}, torres = {}, fases = 0, ped = {}, hr = {}, obra = { s = 0, n = 0, g = {} }, itr = {}, mas = {}, masT = {}, evo = {}, espDe = {}, cd = {}, carregado = false }
end
local function carrega(pl: Player): Perfil
	local p = novoPerfil()
	if not loja then
		return p
	end
	local ok, d
	for _ = 1, 3 do
		ok, d = pcall(function()
			return loja:GetAsync("j_" .. pl.UserId)
		end)
		if ok then
			break
		end
		task.wait(1)
	end
	if not ok then
		-- sem leitura não se grava por cima do progresso antigo
		p.semSave = true
		return p
	end
	if type(d) == "table" then
		for _, k in SALVA do
			if d[k] ~= nil then
				p[k] = d[k]
			end
		end
		if not Dados.ARMAS[p.arma] then
			p.arma = "espada"
		end
	end
	return p
end
local function salva(pl: Player)
	local p = P[pl]
	if not p or not loja or p.semSave or not p.raca then
		return
	end
	local d = {}
	for _, k in SALVA do
		d[k] = p[k]
	end
	pcall(function()
		loja:SetAsync("j_" .. pl.UserId, d)
	end)
end

-- ===================== CONTAS DO JOGADOR =====================
local function atrRaca(p, i): number
	local r = Dados.RACAS[p.raca or "humano"]
	return 1 + (r.a[i] - 60) / 100
end
local function vidaMax(p): number
	return math.floor((100 + 10 * p.atr.vida) * atrRaca(p, 1) * S.mulVida(p))
end
local function manaMax(p): number
	return math.floor((Dados.CLASSES[p.classe or "guerreiro"].mana + 10 * p.atr.mana) * atrRaca(p, 5) + S.maisMana(p))
end
local function velocidade(p): number
	local c = Dados.CLASSES[p.classe or "guerreiro"]
	return 16 * c.vel * (1 + (atrRaca(p, 3) - 1) * 0.5) * (1 + 0.01 * p.atr.vel) * S.mulVel(p)
end
local function estado(pl: Player)
	local p = P[pl]
	if not p then
		return
	end
	local ms = Dados.MISSOES[math.min(p.missao, #Dados.MISSOES)]
	evEstado:FireClient(pl, {
		raca = p.raca, giros = p.giros, classe = p.classe, moedas = p.moedas, honra = p.honra, xp = p.xp, maestria = p.maestria, falta = Dados.treino(p.maestria), pontos = p.pontos, atr = p.atr,
		armas = p.armas, arma = p.arma, roupas = p.roupas, roupa = p.roupa, missao = p.missao, conta = p.conta, alvo = ms.q, lugares = p.lugares,
		mana = p.mana, manaMax = manaMax(p), cabelo = p.cabelo, corte = p.corte, lembra = p.lembra, esp = p.esp, dom = p.dom, mats = p.mats, pecas = p.pecas, uso = p.uso, gasta = p.gasta, torres = p.torres, fases = p.fases, ped = p.ped, hr = p.hr, cfg = p.cfg, obra = p.obra, itr = p.itr, mas = p.mas, evo = p.evo, ven = p.ven, vig = p.vig, tut = p.tut, escudo = p.escudo, dono = S.dono(pl), semSave = p.semSave or loja == nil,
	})
end
local function aviso(pl: Player, t: string, tipo: string?)
	evAviso:FireClient(pl, t, tipo or "normal")
end
local function perto(pos: Vector3, r: number, semOculto: boolean?)
	local o = {}
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		local h = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		local hu = c and c:FindFirstChildOfClass("Humanoid")
		if h and hu and hu.Health > 0 and P[pl] and P[pl].classe and (h.Position - pos).Magnitude < r * (semOculto and P[pl].agacha and 0.55 or 1) and not (semOculto and (P[pl].oculto or 0) > os.clock()) then
			table.insert(o, { pl = pl, c = c, h = h, hu = hu, d = (h.Position - pos).Magnitude })
		end
	end
	return o
end
local function efeito(pos: Vector3, tipo: string, dados)
	for _, q in perto(pos, 260) do
		evEfeito:FireClient(q.pl, tipo, pos, dados)
	end
end

local function aplicaCorpo(pl: Player)
	local p, c = P[pl], pl.Character
	if not p or not c or not c:FindFirstChild("Torso") then
		return
	end
	local r = Dados.RACAS[p.raca or "humano"]
	Roupas.veste(c, { roupa = p.roupa, raca = (p.maxAte or 0) > os.clock() and p.raca == "fera" and "lobiso" or p.raca, pele = r.pele, cabelo = Boneco.CABELOS[p.cabelo] or Boneco.CABELOS[1], corte = p.corte })
	Armas.empunha(c, p.classe and p.arma or nil)
	S.vestePecas(pl)
	S.escudo(pl)
	local h = c:FindFirstChildOfClass("Humanoid")
	if h then
		local f = h.MaxHealth > 0 and h.Health / h.MaxHealth or 1
		h.MaxHealth = vidaMax(p)
		h.Health = math.max(1, h.MaxHealth * f)
		h.WalkSpeed = velocidade(p)
	end
	p.mana = math.min(p.mana or manaMax(p), manaMax(p))
	c:SetAttribute("Raca", p.raca or "humano")
	c:SetAttribute("Classe", p.classe or "")
end

local function ganhaXp(pl: Player, n: number)
	local p = P[pl]
	p.xp += n
	local subiu = false
	while p.maestria < 60 and p.xp >= Dados.treino(p.maestria) do
		p.xp -= Dados.treino(p.maestria)
		p.maestria += 1
		p.pontos += 3
		subiu = true
	end
	if subiu then
		aviso(pl, "Maestria " .. p.maestria .. "! Você ganhou 3 pontos", "bom")
		local c = pl.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if h and p.raca ~= "vampiro" then
			h.Health = h.MaxHealth
		end
		if c and c.PrimaryPart then
			efeito(c.PrimaryPart.Position, "sobe", {})
		end
	end
end

-- ===================== MISSÕES =====================
local function avancaMissao(pl: Player)
	local p = P[pl]
	local m = Dados.MISSOES[p.missao]
	if not m or m.i == "fim" then
		return
	end
	p.moedas += m.p[1]
	S.honra(pl, p, 2)
	p.missao += 1
	p.conta = 0
	if m.m then
		table.insert(p.lembra, m.m)
		aviso(pl, "Lembrança: " .. m.m, "lembra")
	end
	ganhaXp(pl, m.p[2])
	aviso(pl, "Missão completa! +" .. m.p[1] .. " moedas", "bom")
	local n = Dados.MISSOES[p.missao]
	if n.i == "fim" then
		aviso(pl, "O dragão segurava os nove reinos. Agora é você.", "lembra")
		p.fim = true
		S.aoFim(pl)
	elseif n.i == "chefe" and p["venceu_" .. n.k] then
		-- já venceu este guardião nesta visita: não precisa repetir
		task.delay(3, function()
			if P[pl] == p and Dados.MISSOES[p.missao] == n then
				avancaMissao(pl)
				estado(pl)
			end
		end)
	end
	estado(pl)
	task.spawn(salva, pl)
end

-- ===================== DANO NOS MONSTROS =====================
local mobs: { [Model]: any } = {}
local function placaVida(e)
	local b = e.m:FindFirstChild("Placa")
	local f = b and b:FindFirstChild("Barra")
	local c = f and f:FindFirstChild("Cheio") :: Frame?
	if c then
		c.Size = UDim2.fromScale(math.clamp(e.hp / e.hpM, 0, 1), 1)
	end
end
local function morreMob(e)
	if e.morto then
		return
	end
	e.morto = true
	mobs[e.m] = nil
	e.hu.WalkSpeed = 0
	e.m:SetAttribute("Morto", true)
	efeito(e.raiz.Position, "morre", { cor = e.d.cor or e.d.pele or 0xaaaaaa, tam = e.d.esc or 1 })
	for pl, dano in e.quem do
		local p = P[pl]
		if p and dano > 0 then
			local m = e.d.m
			p.moedas += m
			p.kills += 1
			ganhaXp(pl, e.d.xp)
			aviso(pl, "+" .. m .. " moedas", "moeda")
			local ms = Dados.MISSOES[p.missao]
			if e.chefe then
				S.honra(pl, p, 10)
				if e.d.id then
					p["venceu_" .. e.d.id] = true
				end
				aviso(pl, e.d.n .. " foi vencido!", "chefe")
			end
			if ms.i == "monstros" then
				p.conta += 1
				if p.conta >= ms.q then
					avancaMissao(pl)
				end
			elseif ms.i == "chefe" and e.chefe and e.d.id and ms.k == e.d.id then
				avancaMissao(pl)
			end
			estado(pl)
		end
	end
	S.aoMorrer(e)
	Debris:AddItem(e.m, 1.6)
	if e.volta then
		e.volta.t = os.clock() + (e.chefe and 45 or 14)
		e.volta.e = nil
	end
end
local function fereMob(e, dano: number, pl: Player?, de: Vector3?, forca: number?, cor: number?)
	if e.morto then
		return
	end
	dano = S.aoFerir(e, dano, pl)
	e.hp -= dano
	if pl then
		e.quem[pl] = (e.quem[pl] or 0) + dano
		e.alvo = pl
		local p = P[pl]
		if p.raca == "vampiro" and pl.Character then
			local h = pl.Character:FindFirstChildOfClass("Humanoid")
			if h and h.Health > 0 then
				h.Health = math.min(h.MaxHealth, h.Health + dano * 0.12)
			end
		end
	end
	placaVida(e)
	evEfeito:FireAllClients("dano", e.raiz.Position + V3(0, 3 * (e.d.esc or 1), 0), { n = math.floor(dano + 0.5), cor = cor or 0xffffff })
	e.m:SetAttribute("Ferido", (e.m:GetAttribute("Ferido") or 0) + 1)
	if de and forca and not e.chefe then
		local d = (e.raiz.Position - de) * V3(1, 0, 1)
		if d.Magnitude > 0.1 then
			e.raiz.AssemblyLinearVelocity = d.Unit * forca + V3(0, forca * 0.28, 0)
			e.tonto = math.max(e.tonto, os.clock() + 0.22)
		end
	end
	if e.hp <= 0 then
		morreMob(e)
	end
end
local function sangra(e, pl, n, dano)
	if n <= 0 or e.d.duro or e.morto then
		return
	end
	e.sg = (e.sg or 0) + n
	if e.sg >= 100 then
		e.sg = 0
		fereMob(e, dano * 2.2, pl, nil, nil, 0xff3040)
		efeito(e.raiz.Position, "sangue", {})
	end
end
local function alvosEm(pos: Vector3, olha: Vector3, al: number, ang: number, larg: number?)
	local o = {}
	for _, e in mobs do
		local d = (e.raiz.Position - pos) * V3(1, 0, 1)
		local r = e.r
		local dist = d.Magnitude
		if dist - r < al and math.abs(e.raiz.Position.Y - pos.Y) < 9 + r * 2 then
			local fr = d:Dot(olha)
			local ok
			if larg then
				local lado = math.sqrt(math.max(0, dist * dist - fr * fr))
				ok = fr > -1 and lado < larg + r
			else
				ok = dist < r + 1.5 or fr / math.max(dist, 0.01) > ang
			end
			if ok then
				table.insert(o, e)
			end
		end
	end
	return o
end

-- ===================== DANO NOS JOGADORES =====================
local function fereJogador(pl: Player, dano: number, de: Vector3?, forca: number?, quem: any)
	local p, c = P[pl], pl.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not p or not h or h.Health <= 0 or not p.classe then
		return
	end
	if os.clock() < (p.intocavel or 0) then
		return
	end
	local f = Dados.CLASSES[p.classe].def * (1 - (atrRaca(p, 4) - 1) * 0.5) * (1 - 0.01 * p.atr.vida)
	dano = S.recebe(pl, p, dano, de, quem)
	if dano <= 0 then
		return
	end
	h:TakeDamage(dano * f)
	evAviso:FireClient(pl, "", "ferido", de, forca)
end
local function naArena(pos: Vector3): boolean
	return ((pos - Mapa.PVP) * V3(1, 0, 1)).Magnitude < 37
end
local function inimigosJog(pl: Player, pos: Vector3, olha: Vector3, al: number, ang: number, larg: number?)
	local o = {}
	if not naArena(pos) then
		return o
	end
	for _, q in perto(pos, al + 2) do
		if q.pl ~= pl and naArena(q.h.Position) then
			local d = (q.h.Position - pos) * V3(1, 0, 1)
			local fr = d:Dot(olha)
			local ok
			if larg then
				ok = fr > 0 and math.sqrt(math.max(0, d.Magnitude ^ 2 - fr * fr)) < larg + 1
			else
				ok = fr / math.max(d.Magnitude, 0.01) > ang or d.Magnitude < 2.5
			end
			if ok then
				table.insert(o, q)
			end
		end
	end
	return o
end

-- ===================== ATAQUES DO JOGADOR =====================
local function danoArma(p, a): number
	local cl = Dados.CLASSES[p.classe]
	local m = cl.dano[a.g] or 1
	if a.g == "perto" or a.g == "leve" then
		m *= (1 + 0.1 * p.atr.forca) * atrRaca(p, 2)
	elseif a.g == "arco" then
		m *= (1 + 0.1 * p.atr.vel) * (p.raca == "elfo" and 1.2 or 1)
	else
		m *= (1 + 0.1 * p.atr.poder) * atrRaca(p, 5)
	end
	if p.molhado and p.raca == "peixe" then
		m *= 1.25
	end
	return a.f * 10 * m * S.mulDano(p, a, p.arma)
end
local function corpo(pl: Player)
	local c = pl.Character
	local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 then
		return c :: Model, r, h
	end
	return nil
end
local function bate(pl: Player, al, ang, larg, dano, forca, sg)
	local _, r = corpo(pl)
	if not r then
		return 0
	end
	local p = P[pl]
	local olha = (r.CFrame.LookVector * V3(1, 0, 1)).Unit
	if p.raca == "fera" and r.Parent then
		local h = r.Parent:FindFirstChildOfClass("Humanoid")
		if h and h.Health < h.MaxHealth * 0.4 then
			dano *= 1.35
		end
	end
	if p.emboscada and os.clock() < p.emboscada then
		dano *= 3
		p.emboscada = nil
	end
	local n = 0
	for _, e in alvosEm(r.Position, olha, al, ang, larg) do
		n += 1
		fereMob(e, dano * (0.92 + math.random() * 0.16), pl, r.Position, forca)
		sangra(e, pl, sg or 0, dano)
	end
	for _, q in inimigosJog(pl, r.Position, olha, al, ang, larg) do
		n += 1
		fereJogador(q.pl, math.min(dano * 0.45, 34), r.Position, forca)
	end
	return n
end
-- tiro reto: acha o primeiro alvo no caminho e só machuca quando o projétil chega
local function tiro(pl: Player, tipo, olha, alc, vel, dano, raioExp, atravessa, cor)
	local c, r = corpo(pl)
	if not c or not r then
		return
	end
	local de = r.Position + V3(0, 0.6, 0)
	local par = RaycastParams.new()
	par.FilterDescendantsInstances = { c, fMon, fNpc }
	par.FilterType = Enum.RaycastFilterType.Exclude
	local lim = alc
	local rr = workspace:Raycast(de, olha * alc, par)
	if rr then
		lim = (rr.Position - de).Magnitude
	end
	local plano = olha
	local L_ = {}
	for _, e in mobs do
		local d = e.raiz.Position - de
		local fr = d:Dot(plano)
		if fr > 0 and fr < lim + e.r and (d - plano * fr).Magnitude < e.r + 1.7 then
			table.insert(L_, { e = e, d = fr })
		end
	end
	for _, q in inimigosJog(pl, r.Position, (olha * V3(1, 0, 1)).Unit, lim, 0, 1.4) do
		table.insert(L_, { q = q, d = q.d })
	end
	table.sort(L_, function(a, b)
		return a.d < b.d
	end)
	local fimD = (#L_ > 0 and not atravessa) and L_[1].d or lim
	efeito(de, "tiro", { tipo = tipo, ate = de + olha * fimD, vel = vel, cor = cor, raio = raioExp })
	local function acerta(x)
		if x.e and not x.e.morto then
			fereMob(x.e, dano, pl, de, 16)
		elseif x.q then
			fereJogador(x.q.pl, math.min(dano * 0.45, 30), de, 14)
		end
	end
	if atravessa then
		for _, x in L_ do
			task.delay(x.d / vel, acerta, x)
		end
	else
		task.delay(fimD / vel, function()
			if raioExp then
				local ponto = de + olha * fimD
				efeito(ponto, "explode", { cor = cor, raio = raioExp })
				for _, e in alvosEm(ponto, olha, raioExp, -2) do
					fereMob(e, dano, pl, ponto, 26)
				end
				for _, q in inimigosJog(pl, ponto, olha, raioExp, -2) do
					fereJogador(q.pl, math.min(dano * 0.45, 34), ponto, 20)
				end
			elseif L_[1] then
				acerta(L_[1])
			end
		end)
	end
end
local function mira(r: BasePart, dir: any): Vector3
	local frente = r.CFrame.LookVector
	if typeof(dir) == "Vector3" and dir.Magnitude > 0.5 and dir.Magnitude < 2 and dir.X == dir.X and dir.Y == dir.Y and dir.Z == dir.Z then
		return dir.Unit
	end
	return frente
end
local function marcaGolpe(c: Model, mov: string, dur: number)
	c:SetAttribute("Mov", mov)
	c:SetAttribute("Dur", dur)
	c:SetAttribute("Golpe", (c:GetAttribute("Golpe") or 0) + 1)
end

local acoes: any = {}
function acoes.atacar(pl, p, dir)
	local c, r = corpo(pl)
	if not c or not r or not p.classe then
		return
	end
	local a = Dados.ARMAS[p.arma]
	local agora = os.clock()
	if agora < (p.prox or 0) - 0.06 then
		return
	end
	if p.montado and p.esp ~= "cavaleiro" then
		aviso(pl, "Desmonte para lutar")
		p.prox = agora + 1
		return
	end
	p.defende = false
	if S.golpeEspecial(pl, p, c, r) then
		return
	end
	local d = a.d * ((a.g == "leve" and p.classe == "assassino") and 0.85 or 1) * (p.esp == "guardiao" and 1.2 or 1)
	p.prox = agora + d
	if agora > (p.ultimo or 0) + d + 0.9 then
		p.combo = 0
	end
	p.ultimo = agora
	p.combo = (p.combo or 0) % #a.mov + 1
	local mov = a.mov[p.combo]
	marcaGolpe(c, mov, d)
	if a.tiro then
		local o = mira(r, dir)
		task.delay(d * 0.35, function()
			if a.tiro == "flecha" then
				tiro(pl, "flecha", o, a.al, 150, danoArma(p, a), nil, false, 0xf4e8c8)
			else
				tiro(pl, "orbe", o, a.al, 95, danoArma(p, a), nil, false, 0x7ac0ff)
			end
		end)
		return
	end
	task.delay(d * 0.4, function()
		local dano = danoArma(p, a) * (a.gm and a.gm[p.combo] or 1)
		local reto = mov == "fura" and 2.2 or nil
		local ang = mov == "gira" and -2 or a.ang
		bate(pl, a.al, ang, reto, dano, a.dm and 24 or 14, a.sg)
		if a.dm and mov == "cima" then
			efeito((r.CFrame * CF(0, -2.8, -a.al * 0.7)).Position, "chao", { raio = 5 })
		end
	end)
end
function acoes.forte(pl, p, dir, carga)
	local c, r = corpo(pl)
	if not c or not r or not p.classe then
		return
	end
	local a = Dados.ARMAS[p.arma]
	local agora = os.clock()
	if agora < (p.prox or 0) then
		return
	end
	if p.montado and p.esp ~= "cavaleiro" then
		return
	end
	carga = (type(carga) == "number" and carga == carga) and math.clamp(carga, 0, 1) or 0
	-- a carga não pode ser maior que o tempo que passou segurando
	carga = math.min(carga, (agora - (p.segurou or agora)) / 0.75)
	p.segurou = nil
	local d = a.d * 1.7 + 0.15
	p.prox = agora + d
	local cheio = carga >= 0.95 and p.mana >= 10 and a.F ~= nil
	if cheio then
		p.mana -= 10
		aviso(pl, a.F .. "!", "golpe")
	end
	local dano = danoArma(p, a) * (1.8 + 0.6 * carga)
	if a.tiro then
		marcaGolpe(c, a.mov[1], d)
		local o = mira(r, dir)
		task.delay(d * 0.4, function()
			tiro(pl, a.tiro == "flecha" and "flecha" or "orbe", o, a.al * 1.2, 170, dano, a.tiro == "magia" and 5 or nil, a.tiro == "flecha", a.tiro == "flecha" and 0xffe08a or 0xb07aff)
		end)
		return
	end
	local k = a.k
	local voltas = k == "gemeas" and 3 or 2
	local mov = (k == "curva" or k == "gemeas" or k == "alabarda" or k == "mangual") and "gira" or (k == "estoque" or k == "lanca" or k == "katana") and "fura" or k == "foice" and "dir" or k == "maos" and "chute" or "cima"
	marcaGolpe(c, mov, d)
	task.delay(d * 0.45, function()
		local _, r2 = corpo(pl)
		if not r2 then
			return
		end
		local pos = r2.Position
		if not cheio then
			bate(pl, a.al + 1.5, mov == "gira" and -2 or a.ang, mov == "fura" and 2.8 or nil, dano, a.dm and 34 or 22, (a.sg or 0) * 1.6)
			if mov == "cima" and k ~= "maos" then
				efeito((r2.CFrame * CF(0, -2.8, -a.al * 0.7)).Position, "chao", { raio = 7 })
			end
			return
		end
		if mov == "gira" then
			for i = 1, voltas do
				task.delay((i - 1) * 0.18, function()
					bate(pl, a.al + 3.5, -2, nil, dano * (voltas == 3 and 0.55 or 0.75), 18, (a.sg or 0) * 1.4)
					efeito(pos, "giro", { raio = a.al + 3.5 })
				end)
			end
		elseif mov == "fura" then
			evAviso:FireClient(pl, "", "avanca", r2.CFrame.LookVector, k == "lanca" and 20 or 70)
			bate(pl, a.al + 14, 0.5, 3, dano * 1.25, 24, (a.sg or 0) * 3)
			efeito(pos, "linha", { ate = pos + r2.CFrame.LookVector * (a.al + 14) })
		elseif k == "foice" then
			bate(pl, a.al + 5, -0.5, nil, dano * 1.1, 26, 30)
			efeito(pos, "giro", { raio = a.al + 5 })
		else
			bate(pl, a.al + 7, k == "marreta" and -2 or 0.1, nil, dano * 1.25, 44, (a.sg or 0) * 2)
			efeito((r2.CFrame * CF(0, -2.8, -a.al * 0.6)).Position, "chao", { raio = 14 })
		end
	end)
end
function acoes.segura(_, p)
	p.segurou = os.clock()
end
function acoes.esquiva(pl, p)
	local agora = os.clock()
	if agora < (p.proxEsq or 0) then
		return
	end
	p.proxEsq = agora + 0.85
	p.intocavel = math.max(p.intocavel or 0, agora + 0.4)
	local c = corpo(pl)
	if c and not p.montado then
		marcaGolpe(c, "rola", 0.45)
	end
end

-- ---------- poderes ----------
local poder: any = {}
local function magia(p, base, tipo)
	local cl = Dados.CLASSES[p.classe]
	local m = cl.dano[tipo] or 1
	local e = tipo == "magia" and (1 + 0.1 * p.atr.poder) * atrRaca(p, 5) or tipo == "arco" and (1 + 0.1 * p.atr.vel) or (1 + 0.1 * p.atr.forca) * atrRaca(p, 2)
	return base * 10 * m * e * S.mulDano(p, nil, p.usando)
end
local function emVolta(pl, pos, raio, dano, forca, tonto: number?)
	for _, e in alvosEm(pos, V3(0, 0, -1), raio, -2) do
		fereMob(e, dano, pl, pos, forca)
		if tonto and not e.chefe then
			e.tonto = math.max(e.tonto, os.clock() + tonto)
		end
	end
	for _, q in inimigosJog(pl, pos, V3(0, 0, -1), raio, -2) do
		fereJogador(q.pl, math.min(dano * 0.45, 34), pos, forca)
	end
end
function poder.giratorio(pl, p, _, c, r)
	marcaGolpe(c, "gira", 0.55)
	task.delay(0.2, function()
		emVolta(pl, r.Position, 13, magia(p, 3.4, "perto"), 26)
		efeito(r.Position, "giro", { raio = 13 })
	end)
end
function poder.investida(pl, p, _, c, r)
	marcaGolpe(c, "ombro", 0.6)
	p.intocavel = os.clock() + 0.5
	evAviso:FireClient(pl, "", "avanca", r.CFrame.LookVector, 90)
	local ja = {}
	for i = 1, 5 do
		task.delay(i * 0.08, function()
			local _, r2 = corpo(pl)
			if r2 then
				for _, e in alvosEm(r2.Position, r2.CFrame.LookVector, 7, -0.2) do
					if not ja[e] then
						ja[e] = true
						fereMob(e, magia(p, 3.2, "perto"), pl, r2.Position, 40)
						e.tonto = math.max(e.tonto, os.clock() + (e.chefe and 0 or 1))
					end
				end
			end
		end)
	end
end
function poder.terremoto(pl, p, _, c, r)
	marcaGolpe(c, "cima", 1)
	evAviso:FireClient(pl, "", "pula", V3(0, 1, 0), 52)
	task.delay(0.75, function()
		emVolta(pl, r.Position, 20, magia(p, 5, "perto"), 38, 1.6)
		efeito(r.Position - V3(0, 2.8, 0), "chao", { raio = 20 })
	end)
end
function poder.bolaFogo(pl, p, dir, c, r)
	marcaGolpe(c, "magia", 0.6)
	local o = mira(r, dir)
	task.delay(0.2, function()
		tiro(pl, "fogo", o, 110, 85, magia(p, 4.4, "magia"), 11, false, 0xff7a1a)
	end)
end
function poder.gelo(pl, p, _, c, r)
	marcaGolpe(c, "magia", 0.6)
	efeito(r.Position, "cone", { olha = r.CFrame.LookVector, cor = 0x9ae4ff, alc = 24 })
	for _, e in alvosEm(r.Position, (r.CFrame.LookVector * V3(1, 0, 1)).Unit, 24, 0.55) do
		fereMob(e, magia(p, 3, "magia"), pl, r.Position, 0)
		if not e.chefe then
			e.tonto = math.max(e.tonto, os.clock() + 3)
			e.m:SetAttribute("Gelo", os.clock())
		end
	end
	for _, q in inimigosJog(pl, r.Position, r.CFrame.LookVector, 24, 0.55) do
		fereJogador(q.pl, 22, r.Position, 10)
	end
end
function poder.relampago(pl, p, _, c, r)
	marcaGolpe(c, "magia", 0.6)
	local de, ja, n = r.Position, {}, 0
	for _ = 1, 4 do
		local mel, md = nil, n == 0 and 60 or 30
		for _, e in mobs do
			local d = (e.raiz.Position - de).Magnitude
			if d < md and not ja[e] then
				mel, md = e, d
			end
		end
		if not mel then
			break
		end
		ja[mel] = true
		n += 1
		efeito(de, "raio", { ate = mel.raiz.Position })
		de = mel.raiz.Position
		fereMob(mel, magia(p, 3.4 - n * 0.3, "magia"), pl, r.Position, 10, 0xffe860)
	end
	if n == 0 then
		aviso(pl, "Nenhum inimigo por perto")
		return false
	end
	return true
end
function poder.passoSombrio(pl, p, _, c, r)
	marcaGolpe(c, "rola", 0.35)
	p.intocavel = os.clock() + 2
	p.emboscada = os.clock() + 4
	evAviso:FireClient(pl, "", "avanca", r.CFrame.LookVector, 120)
	efeito(r.Position, "fumaca", { cor = 0x2a1c3a })
	aviso(pl, "O próximo golpe causa x3", "golpe")
end
function poder.estrelas(pl, p, dir, c, r)
	marcaGolpe(c, "dir", 0.4)
	local o = mira(r, dir)
	for i = -2, 2 do
		tiro(pl, "estrela", (CFrame.Angles(0, i * 0.12, 0) * CF(o)).Position, 70, 130, magia(p, 1.3, "leve"), nil, false, 0xd8e0ea)
	end
end
function poder.maosSombra(pl, p, _, c, r)
	marcaGolpe(c, "magia", 0.7)
	local n = 0
	for _, e in alvosEm(r.Position, V3(0, 0, -1), 26, -2) do
		n += 1
		if n > 6 then
			break
		end
		fereMob(e, magia(p, 1.8, "leve"), pl)
		e.tonto = math.max(e.tonto, os.clock() + (e.chefe and 0.6 or 2.4))
		efeito(e.raiz.Position - V3(0, 2.5, 0), "maos", {})
	end
end
function poder.tiroTriplo(pl, p, dir, c, r)
	marcaGolpe(c, "arco", 0.6)
	local o = mira(r, dir)
	task.delay(0.2, function()
		for i = -1, 1 do
			tiro(pl, "flecha", (CFrame.Angles(0, i * 0.16, 0) * CF(o)).Position, 110, 160, magia(p, 2.1, "arco"), nil, false, 0xf4e8c8)
		end
	end)
end
function poder.flechaVento(pl, p, dir, c, r)
	marcaGolpe(c, "arco", 0.7)
	local o = mira(r, dir)
	task.delay(0.28, function()
		tiro(pl, "vento", o, 150, 140, magia(p, 4.6, "arco"), nil, true, 0x9affc0)
	end)
end
function poder.chuvaFlechas(pl, p, _, c, r)
	marcaGolpe(c, "arco", 0.7)
	local alvo, md = nil, 80
	for _, e in mobs do
		local d = (e.raiz.Position - r.Position).Magnitude
		if d < md then
			alvo, md = e, d
		end
	end
	local pos = alvo and alvo.raiz.Position or (r.CFrame * CF(0, 0, -30)).Position
	efeito(pos, "chuva", { raio = 15 })
	for i = 1, 5 do
		task.delay(0.4 + i * 0.3, function()
			emVolta(pl, pos, 15, magia(p, 1.25, "arco"), 0)
		end)
	end
end
function poder.curaAnjo(_, _, _, c, r)
	local h = c:FindFirstChildOfClass("Humanoid")
	if h then
		h.Health = math.min(h.MaxHealth, h.Health + 60)
	end
	marcaGolpe(c, "magia", 0.6)
	for _, q in perto(r.Position, 16) do
		if q.c ~= c then
			q.hu.Health = math.min(q.hu.MaxHealth, q.hu.Health + 30)
		end
	end
	efeito(r.Position, "cura", {})
end
function poder.flamejante(pl, p, _, c, r)
	marcaGolpe(c, "sopro", 1)
	efeito(r.Position, "cone", { olha = r.CFrame.LookVector, cor = 0xff7a1a, alc = 26 })
	for i = 1, 4 do
		task.delay(i * 0.18, function()
			local _, r2 = corpo(pl)
			if r2 then
				for _, e in alvosEm(r2.Position, (r2.CFrame.LookVector * V3(1, 0, 1)).Unit, 26, 0.5) do
					fereMob(e, 14 * (1 + 0.1 * p.atr.poder), pl, r2.Position, 6, 0xffa040)
				end
			end
		end)
	end
end
-- n de 1 a 8: técnicas; "r1" e "r2": poderes da raça
function acoes.poder(pl, p, dir, n)
	if not p.classe then
		return
	end
	local id = nil
	if type(n) == "number" then
		id = Dados.tecnicas(p.classe, p.esp, p.evo)[n]
	elseif n == "r1" or n == "r2" then
		id = Dados.HAB_RACA[p.raca][n == "r1" and 1 or 2]
	end
	local h = id and Dados.HAB[id]
	local c, r = corpo(pl)
	if not h or not c or not r or not poder[id] then
		return
	end
	local agora = os.clock()
	if agora < (p.cd[id] or 0) then
		return
	end
	if p.montado and p.esp ~= "cavaleiro" then
		aviso(pl, "Desmonte para lutar")
		return
	end
	if p.mana < h.mana then
		aviso(pl, "Sem mana")
		return
	end
	if id ~= "contraAtaque" and id ~= "proteger" then
		p.defende = false
	end
	p.usando = id
	local ok = poder[id](pl, p, dir, c, r)
	if ok == false then
		return
	end
	p.mana -= h.mana
	p.cd[id] = agora + h.cd * (1 - 0.01 * math.min(30, p.atr.poder))
	-- a técnica melhora com o treino
	if type(n) == "number" and (p.dom[id] or 0) < 100 then
		local antes = p.dom[id] or 0
		p.dom[id] = math.min(100, antes + (#alvosEm(r.Position, V3(0, 0, -1), 45, -2) > 0 and 2 or 0.5))
		if math.floor(antes / 25) < math.floor(p.dom[id] / 25) then
			aviso(pl, "🥋 " .. h.n .. ": " .. math.floor(p.dom[id]) .. "% de domínio", "bom")
		end
	end
	evAviso:FireClient(pl, "", "espera", id, p.cd[id] - agora)
	estado(pl)
end
evAcao.OnServerEvent:Connect(function(pl, nome, ...)
	local p = P[pl]
	if p and type(nome) == "string" and acoes[nome] then
		acoes[nome](pl, p, ...)
	end
end)

-- ===================== PEDIDOS DAS JANELAS =====================
local pedidos: any = {}
-- a roleta gira aqui no servidor, para ninguém escolher a raça; o resultado já fica guardado
function pedidos.gira(pl, p)
	if p.classe or p.giros < 1 or os.clock() < (p.giroProx or 0) then
		return false
	end
	p.giroProx = os.clock() + 3
	p.giros -= 1
	local tot = 0
	for _, id in Dados.ORDEM_RACAS do
		tot += Dados.CHANCE(id)
	end
	local v = math.random() * tot
	p.raca = Dados.ORDEM_RACAS[1]
	for _, id in Dados.ORDEM_RACAS do
		v -= Dados.CHANCE(id)
		if v < 0 then
			p.raca = id
			break
		end
	end
	task.spawn(salva, pl)
	return p.raca, p.giros
end
function pedidos.nasce(pl, p, classe, cabelo, corte)
	if p.classe or not p.raca or type(classe) ~= "string" or not Dados.CLASSES[classe] then
		return false
	end
	p.classe = classe
	p.cabelo = (type(cabelo) == "number" and Boneco.CABELOS[cabelo]) and cabelo or 1
	p.corte = (corte == 2 or corte == 3 or corte == 4) and corte or 1
	local cl = Dados.CLASSES[classe]
	p.armas[cl.arma] = true
	p.arma = cl.arma
	p.roupa = cl.roupa
	p.mana = manaMax(p)
	aplicaCorpo(pl)
	local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.Health = h.MaxHealth
	end
	estado(pl)
	task.spawn(salva, pl)
	return true
end
local function preco(p, a): number
	return math.floor(a.o * ((a.nv == 2 and p.raca == "anao") and 0.5 or 1))
end
function pedidos.arma(pl, p, id)
	local a = type(id) == "string" and Dados.ARMAS[id]
	if not a or not p.classe then
		return false
	end
	if p.armas[id] then
		p.arma = id
		Armas.empunha(pl.Character, id)
		p.combo = 0
		S.aoTrocarArma(pl)
		estado(pl)
		return true
	end
	if a.bau then
		return false, "Esta só sai do baú grande das masmorras"
	end
	local faltaF, pagaF = nil, nil
	if a.ana then
		faltaF, pagaF = S.compraAna(pl, p, id, a)
		if faltaF then
			return false, faltaF
		end
	end
	if a.nv == 2 and not p.armas[a.k .. "1"] then
		return false, "Compre primeiro a " .. Dados.ARMAS[a.k .. "1"].n
	end
	local o = preco(p, a)
	if pagaF then
		pagaF()
	elseif p.moedas < o then
		return false, "Faltam " .. (o - p.moedas) .. " moedas"
	else
		p.moedas -= o
	end
	S.honra(pl, p, 1)
	p.armas[id] = true
	p.arma = id
	Armas.empunha(pl.Character, id)
	S.aoTrocarArma(pl)
	estado(pl)
	task.spawn(salva, pl)
	return true, "Agora é sua: " .. a.n .. "!"
end
function pedidos.roupa(pl, p, id)
	local r = nil
	for _, q in Dados.ROUPAS do
		if q[1] == id then
			r = q
		end
	end
	if not r or not p.classe then
		return false
	end
	local txt = nil
	if not p.roupas[id] and r[3] > 0 then
		if p.moedas < r[3] then
			return false, "Faltam " .. (r[3] - p.moedas) .. " moedas"
		end
		p.moedas -= r[3]
		S.honra(pl, p, 1)
		p.roupas[id] = true
		txt = "Agora é sua: " .. r[2] .. "!"
	end
	p.roupa = id
	aplicaCorpo(pl)
	estado(pl)
	task.spawn(salva, pl)
	return true, txt
end
function pedidos.ponto(pl, p, k)
	if type(k) ~= "string" or p.atr[k] == nil or p.pontos <= 0 or p.atr[k] >= 30 then
		return false
	end
	p.pontos -= 1
	p.atr[k] += 1
	local h = pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.MaxHealth = vidaMax(p)
		h.WalkSpeed = velocidade(p)
	end
	estado(pl)
	return true
end
-- muda o corte e a cor do cabelo
function pedidos.visual(pl, p, cabelo, corte)
	if not p.classe or type(cabelo) ~= "number" or not Boneco.CABELOS[cabelo] or not (corte == 1 or corte == 2 or corte == 3 or corte == 4) then
		return false
	end
	p.cabelo, p.corte = cabelo, corte
	aplicaCorpo(pl)
	estado(pl)
	return true
end
-- volume, mouse e qualidade ficam guardados com o progresso
function pedidos.cfg(_, p, som, mouse, inv, graf, mus)
	local function n(v)
		return type(v) == "number" and v == v and math.clamp(v, 0, 1) or 0.5
	end
	p.cfg = { som = n(som), mus = type(mus) == "number" and n(mus) or nil, mouse = n(mouse), inv = inv == true, graf = (graf == 1 or graf == 2) and graf or 3 }
	return true
end
function pedidos.salvar(pl, p)
	if p.semSave or not loja then
		return false, "O progresso não está sendo guardado neste servidor"
	end
	if os.clock() < (p.salvaProx or 0) then
		return true, "Jogo salvo"
	end
	p.salvaProx = os.clock() + 15
	salva(pl)
	return true, "Jogo salvo"
end
-- a arena de jogador contra jogador, na Região Central
function pedidos.arena(pl, p)
	local c = corpo(pl)
	if not c or not p.classe then
		return false
	elseif p.sala then
		return false, "Saia daqui primeiro"
	end
	S.teleporta(pl, c, CFrame.lookAt(Mapa.PVP + V3(0, 4, 46), Mapa.PVP + V3(0, 4, 0)))
	return true, "Dentro do círculo vale jogador contra jogador"
end
-- os números das músicas ficam no site: assim elas chegam sem precisar publicar o jogo de novo
task.spawn(function()
	for _ = 1, 3 do
		local ok, t = pcall(function()
			return game:GetService("HttpService"):GetAsync("https://mute-brook-e4a1.luizarturmorgan.workers.dev/roblox/musica.json", true)
		end)
		if ok and type(t) == "string" and #t < 4000 and t:sub(1, 1) == "{" then
			L:SetAttribute("Musicas", t)
			return
		end
		task.wait(20)
	end
end)
-- manda o problema para a mesma caixa de avisos do site, sem o nome de ninguém
function pedidos.problema(pl, p, tipo, t)
	if type(tipo) ~= "string" or type(t) ~= "string" or #tipo > 40 then
		return false
	elseif os.clock() < (p.avisoProx or 0) then
		return false, "Espere um minuto para mandar outro"
	end
	p.avisoProx = os.clock() + 60
	local ok = pcall(function()
		local limpo = #t > 0 and game:GetService("TextService"):FilterStringAsync(t:sub(1, 600), pl.UserId):GetNonChatStringForBroadcastAsync() or ""
		local r = pl.Character and pl.Character.PrimaryPart
		local q = r and r.Position or V3()
		local Http = game:GetService("HttpService")
		local a = Http:RequestAsync({
			Url = "https://mute-brook-e4a1.luizarturmorgan.workers.dev/api/avisos",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = Http:JSONEncode({ tipo = tipo, texto = limpo, onde = "Roblox", pos = string.format("%d, %d, %d", q.X, q.Y, q.Z), lugar = "missão " .. p.missao, quem = (p.raca or "") .. " " .. (p.classe or "") }),
		})
		assert(a.Success)
	end)
	if not ok then
		return false, "Não deu para enviar agora. Tente mais tarde"
	end
	return true
end
function pedidos.estado(pl)
	estado(pl)
	return true
end
function pedidos.voltar(pl)
	local c = corpo(pl)
	if P[pl].sala then
		return pedidos.saiSala(pl, P[pl])
	end
	if c then
		c:PivotTo(CF(Mapa.loc(1, "inicio") + V3(0, 4, 0)))
	end
	return true
end
fnPede.OnServerInvoke = function(pl, nome, ...)
	local p = P[pl]
	if p and p.carregado and type(nome) == "string" and pedidos[nome] then
		return pedidos[nome](pl, p, ...)
	end
	return false
end

-- ===================== MORADORES =====================
local function conversa(pl: Player, tipo: string, id: string, nome: string)
	local p = P[pl]
	if not p or not p.classe then
		return
	end
	if S.fala(pl, p, tipo, id) then
		return
	end
	if tipo == "armas" or tipo == "roupas" or tipo == "cavalos" then
		evAbre:FireClient(pl, tipo, nome)
		return
	end
	if tipo == "compra" or tipo == "pedido" then
		S.pedido(pl, tonumber(id) or 2, tipo, nome)
		return
	end
	local ms = Dados.MISSOES[p.missao]
	if ms.i == "fala" and ms.npc == id then
		evAbre:FireClient(pl, "fala", nome, ms.f or Dados.FALAS[id])
		avancaMissao(pl)
	elseif tipo == "arena" then
		evAbre:FireClient(pl, "fala", nome, { "Aqui dentro vale *jogador contra jogador*. Fora do círculo, somos todos amigos.", "Entrou no círculo, está valendo. Regra única: *não chore no meu tapete*." })
	else
		local f = Dados.FALAS[id .. "R"] or Dados.FALAS[id] or Dados.FALAS.aldeao
		if id == "aldeao" then
			f = { Dados.FALAS.aldeao[math.random(#Dados.FALAS.aldeao)] }
		elseif id == "bruxa" and p.missao > 6 then
			f = { "Os guardiões ficam nas *arenas*, no fundo de cada reino.", "O próximo passo está escrito na sua tela. Eu escrevo *grande* por causa da idade." }
		end
		evAbre:FireClient(pl, "fala", nome, f)
	end
end
task.spawn(function()
	for i, q in Mapa.moradores() do
		local pos = Mapa.ponto(q[1], q[5])
		local m = Boneco.novo({ nome = q[3], pele = Dados.RACAS[q[7]].pele })
		Roupas.veste(m, { roupa = q[6], raca = q[7], pele = Dados.RACAS[q[7]].pele, cabelo = Boneco.CABELOS[i % #Boneco.CABELOS + 1], corte = i % 3 + 1 })
		if q[2] == "guarda" then
			Armas.empunha(m, "lanca1")
		elseif q[2] == "ferreiro" or q[2] == "prumo" then
			Armas.empunha(m, "marreta1")
		elseif q[2] == "bruxa" then
			Armas.empunha(m, "cajado")
		end
		local centro = q[1] == 0 and V3(pos.X * 3, 0, pos.Z * 3) or q[1] == 1 and Mapa.loc(1, "poco") or Mapa.ponto(q[1], V3())
		m:PivotTo(CFrame.lookAt(pos + V3(0, 3.3, 0), V3(centro.X, pos.Y + 3.3, centro.Z)))
		for _, x in m:GetDescendants() do
			if x:IsA("BasePart") then
				x.CanCollide = false
			end
		end
		local raiz = m.PrimaryPart :: BasePart
		raiz.Anchored = true
		Boneco.placa(m, q[3], q[4] == "fala" and 0xf0e6cc or 0xffd070, 2.6)
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = q[4] == "armas" and "Ver armas" or q[4] == "roupas" and "Ver roupas" or q[4] == "cavalos" and "Alugar cavalo" or "Falar"
		pp.ObjectText = q[3]
		pp.HoldDuration = 0
		pp.MaxActivationDistance = 11
		pp.RequiresLineOfSight = false
		pp.KeyboardKeyCode = Enum.KeyCode.G
		pp.GamepadKeyCode = Enum.KeyCode.ButtonB
		pp.Parent = raiz
		pp.Triggered:Connect(function(pl)
			conversa(pl, q[4], q[2], q[3])
		end)
		m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		m.Parent = fNpc
		if i % 6 == 0 then
			task.wait()
		end
	end
end)

-- ===================== MONSTROS =====================
local vagas = {}
for i, r in Dados.REINOS do
	for c, pos in Mapa.L[i].campos do
		for n = 1, 2 do
			local a = n * 3.1 + c
			table.insert(vagas, { reino = i, pos = Mapa.chaoEm(i, pos + V3(math.cos(a) * 9, 0, math.sin(a) * 9)), tp = r.bichos[(c + n * 2) % #r.bichos + 1], t = 0 })
		end
	end
	table.insert(vagas, { reino = i, pos = Mapa.loc(i, "arena"), chefe = r.chefe, t = 0 })
end
table.insert(vagas, { reino = 0, pos = Mapa.COVIL, chefe = Dados.IGNAROTH, t = 0 })

local function cria(v)
	local d = v.chefe or v.def or Dados.BICHOS[v.tp]
	local m, quadril, alt = Criaturas.monta(d)
	local mult = v.mult or v.chefe and 14 or 10 * (1 + (v.reino - 1) * 0.06)
	local hp = d.hp * mult
	local hu = Boneco.humanoide(m, d.n, 100, d.v, quadril)
	hu:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	hu:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
	hu:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	hu:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
	Boneco.placa(m, d.n, v.chefe and 0xffb050 or 0xffe8d8, alt, true)
	m:SetAttribute("Chefe", v.chefe and d.n or nil)
	local raiz = m.PrimaryPart :: BasePart
	local s = d.esc or 1
	local h = quadril and quadril + raiz.Size.Y / 2 or 3 * s
	m:PivotTo(CF(v.pos + V3(0, h + 0.6, 0)) * CFrame.Angles(0, math.random() * 6.28, 0))
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = fMon
	pcall(function()
		raiz:SetNetworkOwner(nil)
	end)
	local e = { tp = v.tp, m = m, hu = hu, raiz = raiz, d = d, hp = hp, hpM = hp, quem = {}, casa = v.pos, chefe = v.chefe ~= nil, volta = v, r = d.c == "dragao" and 7 * s or 1.6 * s, tonto = 0, prox = 0, anda = 0, morto = false }
	mobs[m] = e
	v.e = e
	return e
end
local function tiraMob(v)
	if v.e then
		mobs[v.e.m] = nil
		v.e.morto = true
		v.e.m:Destroy()
		v.e = nil
	end
end
local function golpeMob(e, alvo)
	local d = e.d
	local prep = e.chefe and 0.7 or 0.5
	e.prox = os.clock() + (e.chefe and 1.7 or 1.6) + math.random() * 0.8
	e.ocupado = os.clock() + prep + 0.35
	e.hu:MoveTo(e.raiz.Position)
	local mira_ = alvo.h.Position
	local lado = V3(mira_.X, e.raiz.Position.Y, mira_.Z)
	if (lado - e.raiz.Position).Magnitude > 0.5 then
		e.raiz.CFrame = CFrame.lookAt(e.raiz.Position, lado)
	end
	local dist = alvo.d
	if d.tiro and dist > 9 then
		marcaGolpe(e.m, "magia", prep * 2)
		task.delay(prep, function()
			if e.morto or os.clock() < e.tonto then
				return
			end
			local de = e.raiz.Position
			local vai = alvo.h.Position - de
			local ate = de + vai.Unit * math.min(60, vai.Magnitude + 6)
			efeito(de, "tiro", { tipo = "orbe", ate = ate, vel = 48, cor = d.tiro })
			task.delay(vai.Magnitude / 48, function()
				local h = alvo.c:FindFirstChild("HumanoidRootPart")
				if h and not e.morto then
					local dir = (ate - de).Unit
					local rel = h.Position - de
					if (rel - dir * rel:Dot(dir)).Magnitude < 3 then
						fereJogador(alvo.pl, d.d * 7, de, 18, e)
					end
				end
			end)
		end)
		return
	end
	marcaGolpe(e.m, math.random() < 0.5 and "dir" or "cima", prep * 2)
	task.delay(prep, function()
		if e.morto or os.clock() < e.tonto then
			return
		end
		local olha = (e.raiz.CFrame.LookVector * V3(1, 0, 1)).Unit
		for _, q in perto(e.raiz.Position, d.al + e.r + 3) do
			local v = (q.h.Position - e.raiz.Position) * V3(1, 0, 1)
			if v.Magnitude < d.al + e.r * 0.4 and (v.Magnitude < 3 or v.Unit:Dot(olha) > 0.25) then
				fereJogador(q.pl, d.d * 7, e.raiz.Position, 20, e)
			end
		end
	end)
end
-- golpes especiais dos guardiões: sempre avisam no chão antes
local function area(e, pos, raio, espera, dano, cor)
	efeito(pos, "marca", { raio = raio, t = espera, cor = cor or 0xff3a2a })
	task.delay(espera, function()
		if e.morto then
			return
		end
		efeito(pos, "chao", { raio = raio })
		for _, q in perto(pos, raio + 1) do
			if (q.h.Position - pos).Y < 7 then
				fereJogador(q.pl, dano, pos, 36)
			end
		end
	end)
end
local soChao = RaycastParams.new()
soChao.FilterType = Enum.RaycastFilterType.Include
soChao.FilterDescendantsInstances = { mapa, workspace.Terrain }
local function chao(pos: Vector3): Vector3
	-- o chão agora tem subida e descida: procura onde ele está
	local b = workspace:Raycast(pos + V3(0, 3, 0), V3(0, -60, 0), soChao)
	return V3(pos.X, (b and b.Position.Y or pos.Y - 3) + 0.4, pos.Z)
end
local function golpeChefe(e, alvo)
	local d, f = e.d, e.hp / e.hpM
	local furia = f < 0.5 and 0.72 or 1
	if f < 0.5 and not e.furia then
		e.furia = true
		e.hu.WalkSpeed = d.v * 1.2
		efeito(e.raiz.Position, "furia", {})
		for _, q in perto(e.casa, 120) do
			aviso(q.pl, d.n .. " ficou furioso!", "chefe")
		end
	end
	local op = {}
	if alvo.d < d.al + e.r then
		table.insert(op, "corte")
		table.insert(op, "corte")
		table.insert(op, "pisao")
	else
		table.insert(op, "investida")
		table.insert(op, "chuva")
	end
	if e.furia then
		table.insert(op, "anel")
	end
	if d.c == "dragao" then
		table.insert(op, "sopro")
	end
	local g = op[math.random(#op)]
	if g == e.ultimo then
		g = op[math.random(#op)]
	end
	e.ultimo = g
	local dano = d.d * 11
	if g == "corte" then
		golpeMob(e, alvo)
		return
	end
	e.hu:MoveTo(e.raiz.Position)
	local lado = V3(alvo.h.Position.X, e.raiz.Position.Y, alvo.h.Position.Z)
	if (lado - e.raiz.Position).Magnitude > 0.5 then
		e.raiz.CFrame = CFrame.lookAt(e.raiz.Position, lado)
	end
	local t = 1.05 * furia
	if g == "pisao" then
		marcaGolpe(e.m, "cima", t * 2)
		area(e, chao(e.raiz.Position), 15 + e.r, t, dano, nil)
	elseif g == "chuva" then
		marcaGolpe(e.m, "magia", t * 1.6)
		for i = 0, e.furia and 4 or 2 do
			task.delay(i * 0.38, function()
				local h = alvo.c:FindFirstChild("HumanoidRootPart")
				if h and not e.morto then
					area(e, chao(h.Position + h.AssemblyLinearVelocity * 0.35), 9, t, dano * 0.8, 0xff7a1a)
				end
			end)
		end
	elseif g == "anel" then
		marcaGolpe(e.m, "gira", t * 2)
		local centro = chao(e.raiz.Position)
		for i = 0, 7 do
			local a = i * math.pi / 4
			area(e, centro + V3(math.cos(a), 0, math.sin(a)) * 24, 8, t + 0.25, dano * 0.8, 0xc04aff)
		end
	elseif g == "sopro" then
		marcaGolpe(e.m, "sopro", t * 2)
		local de, olha = e.raiz.Position, (e.raiz.CFrame.LookVector * V3(1, 0, 1)).Unit
		for i = 1, 4 do
			efeito(chao(de + olha * (6 + i * 9)), "marca", { raio = 5 + i * 1.8, t = t, cor = 0xff7a1a })
		end
		task.delay(t, function()
			if e.morto then
				return
			end
			efeito(de, "cone", { olha = olha, cor = 0xff7a1a, alc = 48 })
			for _, q in perto(de, 50) do
				local v = (q.h.Position - de) * V3(1, 0, 1)
				if v.Magnitude > 1 and v.Unit:Dot(olha) > 0.82 then
					fereJogador(q.pl, dano * 1.1, de, 30)
				end
			end
		end)
	elseif g == "investida" then
		marcaGolpe(e.m, "ombro", t * 2)
		local de = e.raiz.Position
		local olha = (e.raiz.CFrame.LookVector * V3(1, 0, 1)).Unit
		local comp = math.min(46, alvo.d + 8)
		for i = 1, 4 do
			efeito(chao(de + olha * comp * i / 4), "marca", { raio = 5 + e.r * 0.4, t = t, cor = 0xff3a2a })
		end
		task.delay(t, function()
			if e.morto then
				return
			end
			local ja = {}
			for _ = 1, 9 do
				if e.morto then
					return
				end
				e.raiz.AssemblyLinearVelocity = olha * (comp / 0.5) + V3(0, e.raiz.AssemblyLinearVelocity.Y, 0)
				for _, q in perto(e.raiz.Position, 6 + e.r) do
					if not ja[q.pl] then
						ja[q.pl] = true
						fereJogador(q.pl, dano, e.raiz.Position, 48)
					end
				end
				task.wait(0.06)
			end
			e.raiz.AssemblyLinearVelocity = V3(0, 0, 0)
		end)
	end
	e.ocupado = os.clock() + t + 0.7
	e.prox = os.clock() + (t + 1.5) * furia + math.random() * 0.7
end
local function pensa(e, agora)
	if e.morto then
		return
	end
	local pos = e.raiz.Position
	if pos.Y < -40 then
		e.m:PivotTo(CF(e.casa + V3(0, 6, 0)))
		return
	end
	if agora < e.tonto then
		e.hu:MoveTo(pos)
		return
	end
	if agora < (e.ocupado or 0) then
		return
	end
	local vista = e.chefe and 62 or 42
	local alvo, md = nil, vista
	if e.isca and agora < (e.iscaAte or 0) and not e.isca.fora then
		-- atraído por um aliado: bate nele e esquece o jogador
		local ip = e.isca.raiz.Position
		if (ip - pos).Magnitude > e.d.al + 4 then
			e.hu:MoveTo(ip)
		else
			e.hu:MoveTo(pos)
			if agora > e.prox then
				e.prox = agora + 1.8
				marcaGolpe(e.m, "dir", 0.9)
			end
		end
		return
	end
	for _, q in perto(pos, vista + (next(e.quem) and 26 or 0), true) do
		local peso = q.pl == e.alvo and q.d - 12 or q.d
		if peso < md and (q.h.Position - e.casa).Magnitude < (e.chefe and 75 or 95) then
			alvo, md = q, peso
		end
	end
	if not alvo then
		local c = (e.casa - pos) * V3(1, 0, 1)
		if c.Magnitude > 22 then
			e.hu.WalkSpeed = e.d.v
			e.hu:MoveTo(e.casa)
			if e.hp < e.hpM and c.Magnitude > 60 then
				e.hp = e.hpM
				placaVida(e)
			end
		elseif agora > e.anda then
			e.anda = agora + 3 + math.random() * 5
			e.hu.WalkSpeed = e.d.v * 0.45
			local a = math.random() * 6.28
			e.hu:MoveTo(e.casa + V3(math.cos(a), 0, math.sin(a)) * (e.chefe and 8 or 14))
		end
		if e.chefe and e.hp < e.hpM and c.Magnitude < 24 and agora > (e.cura or 0) then
			-- sem ninguém na arena, o guardião descansa
			e.cura = agora + 1
			e.hp = math.min(e.hpM, e.hp + e.hpM * 0.04)
			placaVida(e)
		end
		return
	end
	e.hu.WalkSpeed = e.d.v * (e.furia and 1.2 or 1)
	local longe = e.d.tiro and 30 or e.d.al + e.r * 0.3 - 1.5
	if e.chefe then
		if agora > e.prox then
			golpeChefe(e, alvo)
		elseif alvo.d > longe then
			e.hu:MoveTo(alvo.h.Position)
		end
		return
	end
	if alvo.d < longe then
		e.hu:MoveTo(pos)
		if agora > e.prox then
			golpeMob(e, alvo)
		end
	else
		e.hu:MoveTo(alvo.h.Position)
	end
end
task.spawn(function()
	while true do
		local agora = os.clock()
		for _, e in mobs do
			local ok, erro = pcall(pensa, e, agora)
			if not ok then
				warn(erro)
			end
		end
		task.wait(0.15)
	end
end)
-- só cria monstro onde tem gente por perto
task.spawn(function()
	while true do
		local agora, feitos = os.clock(), 0
		for _, v in vagas do
			local tem = #perto(v.pos, v.chefe and 190 or 170) > 0
			if tem and not v.e and agora > v.t and feitos < 4 then
				feitos += 1
				cria(v)
			elseif not tem and v.e and #perto(v.pos, 240) == 0 then
				tiraMob(v)
			end
		end
		task.wait(0.5)
	end
end)

-- a criatura domada sai da luta sem dar prêmio
function S.foge(e)
	e.morto = true
	mobs[e.m] = nil
	e.m:Destroy()
	if e.volta then
		e.volta.t = os.clock() + 14
		e.volta.e = nil
		if e.volta.sala then
			e.volta.sala.vivos -= 1
		end
	end
end
-- ===================== PORTAIS E LUGARES =====================
local function teleporta(pl: Player, c: Model, para: CFrame)
	local p = P[pl]
	p.portal = os.clock() + 3
	efeito((c.PrimaryPart :: BasePart).Position, "portal", {})
	c:PivotTo(para)
	evAviso:FireClient(pl, "", "portal")
end
for k, v in { corpo = corpo, aviso = aviso, efeito = efeito, estado = estado, perto = perto, mobs = mobs, poder = poder, acoes = acoes, pedidos = pedidos, fereMob = fereMob, alvosEm = alvosEm, marcaGolpe = marcaGolpe, magia = magia, emVolta = emVolta, tiro = tiro, mira = mira, ganhaXp = ganhaXp, salva = salva, cria = cria, tiraMob = tiraMob, teleporta = teleporta, aplicaCorpo = aplicaCorpo, manaMax = manaMax, evAviso = evAviso, evAbre = evAbre, fereJogador = fereJogador, mapa = mapa } do
	S[k] = v
end
require(L:WaitForChild("Aventura") :: any)(S)
require(L:WaitForChild("Mais") :: any)(S)
local pastaPortais = mapa:FindFirstChild("Portais")
local LUG = { { "poco", Mapa.L[1].poco, 13 }, { "castelo", Mapa.L[1].castelo, 10 }, { "portao", Mapa.L[1].portao, 14 } }
task.spawn(function()
	while true do
		task.wait(0.25)
		for _, pl in Players:GetPlayers() do
			local p = P[pl]
			local c, r, h = corpo(pl)
			if p and p.classe and c and r and h then
				if pastaPortais and os.clock() > (p.portal or 0) then
					for _, g in pastaPortais:GetChildren() do
						if g:IsA("BasePart") and (g.Position - r.Position).Magnitude < 20 then
							local v = g.CFrame:PointToObjectSpace(r.Position)
							if math.abs(v.X) < 5.5 and math.abs(v.Z) < 2.6 and math.abs(v.Y) < 9 then
								local n = tonumber(g.Name:sub(2)) or 1
								if g.Name:sub(1, 1) == "P" then
									teleporta(pl, c, CF(Mapa.chaoEm(n, Mapa.L[n].portal + V3(0, 0, 13)) + V3(0, 5, 0)) * Mapa.lugar(n).Rotation * CFrame.Angles(0, math.pi, 0))
								else
									local a = Mapa.roda(n)
									teleporta(pl, c, CFrame.lookAt(a * (1 - 15 / a.Magnitude) + V3(0, 4, 0), V3(0, 4, 0)))
								end
								break
							end
						end
					end
				end
				local ms = Dados.MISSOES[p.missao]
				if ms.i == "lugares" then
					for _, l in LUG do
						if not p.lugares[l[1]] and ((Mapa.ponto(1, l[2]) - r.Position) * V3(1, 0, 1)).Magnitude < l[3] then
							p.lugares[l[1]] = true
							p.conta += 1
							aviso(pl, Dados.LUGARES[l[1]], "lembra")
							table.insert(p.lembra, Dados.LUGARES[l[1]])
							if p.conta >= ms.q then
								avancaMissao(pl)
							else
								estado(pl)
							end
						end
					end
				end
				if r.Position.Y < -60 and not p.sala then
					h.Health = 0
				end
				p.molhado = h:GetState() == Enum.HumanoidStateType.Swimming
				if p.molhado and p.montado then
					S.desmonta(pl)
				end
				S.ritmo(pl)
			end
		end
	end
end)
-- mana, vida e tempo
local hora = 9.5
function S.hora(n: number?): number
	hora = n or hora
	Lighting:SetAttribute("Hora", hora)
	return hora
end
S.hora(hora)
-- velocidade certa na hora em que um poder começa ou acaba
function S.ritmo(pl: Player)
	local p, c = P[pl], pl.Character
	if p and p.classe and c then
		local cv = p.montado and Dados.CAVALOS[p.montado]
		local v = cv and 16 * cv.v * 1.5 or velocidade(p) * ((p.molhado and p.raca == "peixe") and 1.6 or 1) * (p.agacha and 0.5 or 1) * (p.defende and 0.45 or 1)
		if math.abs((c:GetAttribute("VelBase") or 0) - v) > 0.05 then
			c:SetAttribute("VelBase", v)
		end
	end
end
task.spawn(function()
	local t = 0
	while true do
		task.wait(1)
		t += 1
		hora = (hora + 24 / 1200) % 24
		Lighting:SetAttribute("Hora", hora)
		for _, pl in Players:GetPlayers() do
			local p = P[pl]
			local c, _, h = corpo(pl)
			if p and p.classe and c and h then
				local mm = manaMax(p)
				if p.mana < mm then
					p.mana = math.min(mm, p.mana + 4 + 0.4 * p.atr.mana)
				end
				evAviso:FireClient(pl, "", "mana", p.mana, mm)
				if p.raca == "demonio" then
					local sol = hora > 11 and hora < 13 and not p.sala
					if sol and h.Health > h.MaxHealth * 0.35 then
						h.Health -= 1
					elseif not sol and h.Health < h.MaxHealth then
						h.Health = math.min(h.MaxHealth, h.Health + 2)
					end
				elseif p.raca ~= "vampiro" and h.Health < h.MaxHealth then
					h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.008)
				end
				S.ritmo(pl)
			end
		end
		if t % 90 == 0 then
			for _, pl in Players:GetPlayers() do
				task.spawn(salva, pl)
			end
		end
	end
end)

-- ===================== ENTRADA E SAÍDA =====================
local function personagem(pl: Player, c: Model)
	local raiz = c:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	local h = c:WaitForChild("Humanoid", 10) :: Humanoid?
	if not raiz or not h then
		return
	end
	local p = P[pl]
	while p and not p.carregado do
		task.wait(0.1)
	end
	if not p or pl.Character ~= c then
		return
	end
	h.BreakJointsOnDeath = true
	h.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	c:SetAttribute("Rig", "humano")
	c:SetAttribute("Esc", 1)
	S.zera(pl)
	c:SetAttribute("VelBase", velocidade(p))
	p.mana = manaMax(p)
	aplicaCorpo(pl)
	h.Health = h.MaxHealth
	task.wait()
	local i = Mapa.lugar(1) * CF(Mapa.L[1].inicio)
	c:PivotTo(CFrame.lookAt(i.Position + V3(0, 4, 0), Mapa.loc(1, "poco") + V3(0, 4, 0)))
	p.intocavel = os.clock() + 3
	estado(pl)
end
local function entra(pl: Player)
	if P[pl] then
		return
	end
	P[pl] = novoPerfil()
	pl.CharacterAdded:Connect(function(c)
		personagem(pl, c)
	end)
	if pl.Character then
		task.spawn(personagem, pl, pl.Character)
	end
	local p = carrega(pl)
	S.ajeita(p)
	p.carregado = true
	p.mana = manaMax(p)
	if not pl.Parent then
		P[pl] = nil
		return
	end
	-- mantém a mesma tabela, que o personagem já pode estar usando
	for k, v in p do
		P[pl][k] = v
	end
	if p.semSave then
		aviso(pl, "O Roblox não abriu o seu progresso. Entre de novo daqui a pouco", "normal")
	end
	estado(pl)
end
Players.PlayerAdded:Connect(entra)
for _, pl in Players:GetPlayers() do
	task.spawn(entra, pl)
end
Players.PlayerRemoving:Connect(function(pl)
	salva(pl)
	S.zera(pl)
	P[pl] = nil
	for _, e in mobs do
		e.quem[pl] = nil
		if e.alvo == pl then
			e.alvo = nil
		end
	end
end)
game:BindToClose(function()
	local n = 0
	for _, pl in Players:GetPlayers() do
		n += 1
		task.spawn(function()
			salva(pl)
			n -= 1
		end)
	end
	local t = os.clock()
	while n > 0 and os.clock() - t < 20 do
		task.wait(0.1)
	end
end)

-- o terreno de verdade entra depois, sem travar a entrada
task.spawn(function()
	local ok, erro = pcall(Mapa.terreno, mapa, workspace.Terrain)
	if not ok then
		warn("terreno: " .. tostring(erro))
	end
end)
