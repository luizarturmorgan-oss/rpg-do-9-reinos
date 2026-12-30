-- Sistemas que faltavam para ficar igual ao site: masmorras com baús, a obra da Torre de Valdoria, a Caçada das Raças,
-- a Prova do Veneno, o Paladino com a Vigília da Chama, e o fim do modo história. Roda só no servidor.
local TS = game:GetService("TweenService")
local Players = game:GetService("Players")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local V3, CF, rad = Vector3.new, CFrame.new, math.rad
local hx = Dados.hx

return function(S: any)
	local P, mobs, poder, acoes, pedidos = S.P, S.mobs, S.poder, S.acoes, S.pedidos
	local corpo, aviso, efeito, estado, fereMob, alvosEm, marcaGolpe, magia, emVolta, tiro = S.corpo, S.aviso, S.efeito, S.estado, S.fereMob, S.alvosEm, S.marcaGolpe, S.magia, S.emVolta, S.tiro
	local peca, dentro, volta, desmancha = S.peca, S.dentro, S.volta, S.desmancha
	local agora = os.clock
	local PLANO = V3(1, 0, 1)

	-- conversa com escolhas: o jogador toca numa resposta e o servidor faz o que ela diz
	local function pergunta(pl, nome: string, falas, op, nota: string?)
		local fs, tx = {}, {}
		for i, o in op do
			tx[i], fs[i] = o[1], o[2] or false
		end
		P[pl].perg = fs
		S.evAbre:FireClient(pl, "escolha", nome, { f = falas, o = tx, n = nota })
	end
	function pedidos.escolhe(_, p, i)
		local f = type(i) == "number" and p.perg and p.perg[i]
		p.perg = nil
		if f then
			f()
		end
		return true
	end
	local function diz(pl, nome, falas)
		S.evAbre:FireClient(pl, "fala", nome, falas)
	end
	local function guarda(pl)
		estado(pl)
		task.spawn(S.salva, pl)
	end
	-- arruma o progresso de quem já jogava antes destes sistemas
	function S.ajeita(p)
		p.armas.maos = true
		p.obra = p.obra or { s = 0, n = 0, g = {} }
		p.obra.g = p.obra.g or {}
		p.itr, p.mas, p.evo, p.espDe = p.itr or {}, p.mas or {}, p.evo or {}, p.espDe or {}
		if p.esp == "veneficista" then
			p.ven = true
		end
		p.masT = {}
	end

	-- ===================== CONTAS =====================
	local pal = Dados.ehPaladino
	local vida0, dano0, recebe0, ferir0, morrer0, atacar0 = S.mulVida, S.mulDano, S.recebe, S.aoFerir, S.aoMorrer, acoes.atacar
	function S.mulVida(p): number
		return vida0(p) * (pal(p) and 1.2 or 1)
	end
	function S.maisMana(p): number
		return pal(p) and 40 or 0
	end
	function S.mulDano(p, a, id): number
		return dano0(p, a, id) * ((a and (p.lamina or 0) > agora()) and 1.35 or 1)
	end
	function S.recebe(pl, p, dano, de, quem): number
		return recebe0(pl, p, dano * (pal(p) and 0.88 or 1) * ((p.solo or 0) > agora() and 0.75 or 1), de, quem)
	end
	local function morto_vivo(e): boolean
		local r = e.d.r
		return r == "esquel" or r == "zumbi" or r == "vampiro"
	end
	function S.aoFerir(e, dano, pl): number
		local v = e.volta
		if v and v.sala and v.sala.vig and pl then
			e.prov = agora() + 3.5
		end
		dano = ferir0(e, dano, pl)
		local p = pl and P[pl]
		if p and (p.lamina or 0) > agora() then
			local _, _, h = corpo(pl)
			if h then
				h.Health = math.min(h.MaxHealth, h.Health + dano * 0.06)
			end
		end
		return dano
	end

	-- ===================== PALADINO: três técnicas de luz =====================
	local OUROL = 0xffd860
	function acoes.atacar(pl, p, dir)
		local antes = p.ultimo
		atacar0(pl, p, dir)
		if p.ultimo ~= antes and (p.lamina or 0) > agora() and not Dados.ARMAS[p.arma].tiro then
			local _, r = corpo(pl)
			if r then
				local o = (r.CFrame.LookVector * PLANO).Unit
				task.delay(0.18, function()
					tiro(pl, "vento", o, 44, 90, magia(p, 1.5, "perto"), nil, true, OUROL)
				end)
			end
		end
	end
	function poder.laminaSagrada(_, p, _, c, r)
		p.lamina = agora() + 12
		marcaGolpe(c, "sopro", 0.8)
		efeito(r.Position, "aura", { cor = OUROL })
		efeito(r.Position, "pilar", { cor = OUROL })
		c:SetAttribute("Lamina", (c:GetAttribute("Lamina") or 0) + 1)
	end
	function poder.soloSagrado(pl, p, _, c, r)
		marcaGolpe(c, "cima", 0.8)
		local pos = r.Position
		local ch = pos - V3(0, 2.8, 0)
		efeito(ch, "marca", { raio = 13, t = 8, cor = OUROL })
		efeito(ch, "onda", { raio = 13, cor = OUROL })
		for i = 0, 7 do
			task.delay(i, function()
				for _, q in S.perto(pos, 13.5) do
					P[q.pl].solo = agora() + 1.3
					q.hu.Health = math.min(q.hu.MaxHealth, q.hu.Health + q.hu.MaxHealth * 0.045)
				end
				for _, e in alvosEm(pos, V3(0, 0, -1), 13, -2) do
					fereMob(e, magia(p, 1.1, "perto") * (morto_vivo(e) and 1.25 or 1), pl, nil, nil, OUROL)
				end
			end)
		end
	end
	function poder.marteloLuz(pl, p, _, c, r)
		marcaGolpe(c, "cima", 1)
		local alvo, md = nil, 36
		for _, e in mobs do
			local d = (e.raiz.Position - r.Position).Magnitude
			if d < md then
				alvo, md = e, d
			end
		end
		local pos = alvo and alvo.raiz.Position or (r.CFrame * CF(0, 0, -13)).Position
		local ch = V3(pos.X, r.Position.Y - 2.8, pos.Z)
		efeito(ch, "marca", { raio = 12, t = 0.65, cor = OUROL })
		efeito(ch, "martelo", { t = 0.65 })
		task.delay(0.65, function()
			efeito(ch, "chao", { raio = 12 })
			efeito(ch, "pilar", { cor = OUROL })
			for _, e in alvosEm(ch + V3(0, 2.8, 0), V3(0, 0, -1), 12, -2) do
				fereMob(e, magia(p, 6.4, "perto") * (morto_vivo(e) and 1.25 or 1), pl, ch, 26, OUROL)
				if not e.chefe then
					e.tonto = math.max(e.tonto, agora() + 1.8)
				end
			end
		end)
	end

	-- ===================== SALAS PRÓPRIAS =====================
	local vagasSala = S.vagasSala
	-- q: nome, pos(n), tema, entrada, junto, saida, monta(sala)
	local function abreSala(pl, p, q): (any, string?)
		local _, r = corpo(pl)
		if not r or p.sala then
			return nil, "Agora não dá"
		end
		local n = 1
		while vagasSala[n] do
			n += 1
		end
		if n > 14 then
			return nil, "Todas as salas estão cheias. Tente daqui a pouco"
		end
		local sl: any = { n = n, nome = q.nome, pos = q.pos(n), gente = {}, mobs = {}, vivos = 0, vida = q.vida or 1, forca = q.forca or 1, saida = q.saida, f = { t = q.t }, raio = q.raio, i = 0 }
		vagasSala[n] = sl
		sl.pasta = q.monta(sl)
		local L = { pl }
		if q.junto then
			for _, o in S.perto(r.Position, 26) do
				if o.pl ~= pl and not P[o.pl].sala then
					table.insert(L, o.pl)
				end
			end
		end
		sl.volta = CF(sl.pos + V3(0, 4, q.entrada or 34))
		for k, o in L do
			local c = corpo(o)
			if c then
				if P[o].montado then
					S.desmonta(o)
				end
				P[o].sala = sl
				sl.gente[o] = true
				S.teleporta(o, c, sl.volta * CF((k - 1) * 4 - (#L > 1 and 4 or 0), 0, 0))
				c:SetAttribute("Sala", q.tema)
				aviso(o, q.nome, "chefe")
			end
		end
		return sl
	end
	local function todos(sl, t: string, tipo: string?)
		for _, o in dentro(sl) do
			aviso(o, t, tipo or "chefe")
		end
	end
	local function solta(sl, L, centro: Vector3, raio: number)
		local tot, n = 0, 0
		for _, q in L do
			tot += q[2]
		end
		local a0 = math.random() * 6.28
		for _, q in L do
			for _ = 1, q[2] do
				n += 1
				local a = a0 + n / tot * 6.28
				local d = table.clone(Dados.BICHOS[Dados.ABREV[q[1]]])
				d.d *= sl.forca
				d.m = math.floor(d.m * 0.6)
				local v = { reino = 1, pos = centro + V3(math.cos(a) * raio, 0, math.sin(a) * raio), tp = Dados.ABREV[q[1]], def = d, mult = 10 * sl.vida, t = 0, sala = sl }
				table.insert(sl.mobs, v)
				sl.vivos += 1
				S.cria(v)
			end
		end
	end
	local function aperta(pai, cf: CFrame, titulo: string, acao: string, fn): ProximityPrompt
		local q = peca(pai, V3(1, 1, 1), cf, 0xffffff, "Neon", nil, true)
		q.Transparency = 1
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText, pp.ObjectText = acao, titulo
		pp.MaxActivationDistance = 12
		pp.RequiresLineOfSight = false
		pp.KeyboardKeyCode = Enum.KeyCode.G
		pp.GamepadKeyCode = Enum.KeyCode.ButtonB
		pp.Parent = q
		pp.Triggered:Connect(fn)
		return pp
	end
	local function acende(p, c, alc, f)
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = hx(c), alc, f
		l.Parent = p
		return p
	end

	-- ===================== MASMORRAS =====================
	local ALT = 22
	local function constroiMasm(sl)
		local q = sl.masm
		local f = Instance.new("Folder")
		f.Name = "Masmorra" .. sl.n
		local t = q.t
		local O = CF(sl.pos)
		local ch, pa, lz, mat = t[1], t[2], t[3], t[4]
		local function B(x, y, z, cf, c, m, forma, livre)
			return peca(f, V3(x, y, z), cf, c, m or mat, forma, livre)
		end
		local function tocha(cf)
			B(0.5, 2.6, 0.5, cf * CF(0, 9, 1) * CFrame.Angles(rad(-18), 0, 0), 0x4a3422, "Wood")
			acende(B(1.1, 1.5, 1.1, cf * CF(0, 10.6, 1.4), lz, "Neon", nil, true), lz, 34, 1.9)
		end
		-- parede ao longo de X, com ou sem passagem no meio
		local function parede(cf, meio, abre)
			if not abre then
				B(meio * 2 + 3, ALT, 3, cf * CF(0, ALT / 2, -1.5), pa)
				for s = -1, 1, 2 do
					tocha(cf * CF(s * meio * 0.5, 0, 0))
				end
			else
				local w = meio - 7
				for s = -1, 1, 2 do
					B(w + 1.5, ALT, 3, cf * CF(s * (7 + w / 2 + 0.75), ALT / 2, -1.5), pa)
					B(2, 14, 4.4, cf * CF(s * 7.6, 7, -1.2), ch)
					tocha(cf * CF(s * 11, 0, 0))
				end
				B(17.2, ALT - 13, 3.4, cf * CF(0, 13 + (ALT - 13) / 2, -1.5), pa)
			end
			B(meio * 2, 1.2, 0.8, cf * CF(0, ALT - 3, 0.3), ch, nil, nil, true)
		end
		local ANG = { N = 0, O = 90, S = 180, L = -90 }
		local function sala(c, meio, abre)
			local cc = O * CF(c)
			B(meio * 2 + 3, 4, meio * 2 + 3, cc * CF(0, -2, 0), ch)
			B(meio * 2 + 3, 2, meio * 2 + 3, cc * CF(0, ALT + 1, 0), ch)
			B(meio, 0.3, meio, cc * CF(0, 0.02, 0) * CFrame.Angles(0, rad(45), 0), pa, nil, nil, true)
			for n, g in ANG do
				parede(cc * CFrame.Angles(0, rad(g), 0) * CF(0, 0, -meio), meio, abre[n])
			end
			for sx = -1, 1, 2 do
				for sz = -1, 1, 2 do
					local k = cc * CF(sx * (meio - 4), 0, sz * (meio - 4))
					B(3.6, ALT, 3.6, k * CF(0, ALT / 2, 0), pa, nil, "c")
					B(5, 1.4, 5, k * CF(0, 0.7, 0), ch, nil, "c")
					B(5, 1.4, 5, k * CF(0, ALT - 0.7, 0), ch, nil, "c")
					-- entulho e caixotes nos cantos
					if sx == sz then
						B(3.4, 2.4, 3, k * CF(-sx * 4.4, 1, 1) * CFrame.Angles(0.2, sx, 0.15), pa)
						B(2, 1.6, 2.2, k * CF(-sx * 6.6, 0.6, -1.4) * CFrame.Angles(0.1, 0.8, -0.2), ch)
					else
						B(2.8, 2.8, 2.8, k * CF(-sx * 4.6, 1.4, 0.6) * CFrame.Angles(0, 0.4, 0), 0x6a4628, "WoodPlanks")
						B(2.2, 2.2, 2.2, k * CF(-sx * 4.4, 3.9, 0.5) * CFrame.Angles(0, 1, 0), 0x7a5230, "WoodPlanks")
						B(2.2, 3, 2.2, k * CF(-sx * 7.6, 1.5, -0.6), 0x5a3a22, "Wood", "c")
					end
				end
			end
			for i = -1, 1 do
				B(1.4, 1.6, meio * 2, cc * CF(i * meio * 0.55, ALT - 0.8, 0), 0x4a3422, "Wood", nil, true)
			end
		end
		-- corredor entre duas salas, com espinhos no meio
		local esp = {}
		local function corredor(cf, comp)
			B(17, 4, comp, cf * CF(0, -2, -comp / 2), ch)
			B(17, 2, comp, cf * CF(0, 14, -comp / 2), ch)
			for s = -1, 1, 2 do
				B(2, 14, comp, cf * CF(s * 8, 7, -comp / 2), pa)
			end
			local g = { cf = cf * CF(0, 0, -comp / 2), p = {} }
			B(13, 0.3, 7.6, g.cf * CF(0, 0.05, 0), 0x2a262e, "Metal", nil, true)
			for i = -2, 2 do
				for j = -1, 1 do
					local c0 = g.cf * CF(i * 2.5, -2.6, j * 2.3) * CFrame.Angles(0, rad(45), 0)
					table.insert(g.p, { p = B(0.7, 4, 0.7, c0, 0xaab0bc, "Metal", nil, true), c = c0 })
				end
			end
			table.insert(esp, g)
		end
		-- grade de ferro que sobe e desce
		local function grade(cf, aberta)
			local g = { p = {}, on = not aberta }
			for i = -3, 3 do
				table.insert(g.p, B(0.6, 13.4, 0.6, cf * CF(i * 2.1, 6.7, 0), 0x3a3c46, "Metal"))
			end
			for _, y in { 2.4, 7, 11.4 } do
				table.insert(g.p, B(14, 0.5, 0.8, cf * CF(0, y, 0), 0x4a4c56, "Metal"))
			end
			local m = B(14.4, 13.4, 1, cf * CF(0, 6.7, 0), 0, "Metal")
			m.Transparency = 1
			table.insert(g.p, m)
			g.c = {}
			for i, x in g.p do
				g.c[i] = x.CFrame
				if aberta then
					x.CFrame += V3(0, 13, 0)
				end
			end
			function g.poe(fecha, desce)
				if g.on == fecha then
					return
				end
				g.on = fecha
				for i, x in g.p do
					TS:Create(x, TweenInfo.new(fecha and 0.35 or 1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = g.c[i] + V3(0, fecha and 0 or desce or 13, 0) }):Play()
				end
				efeito(cf.Position, "fumaca", { cor = 0x9a948c })
			end
			return g
		end
		local D2 = ({ [0] = "N", "L", "O" })[q.L]
		local ES = q.L == 1 and "O" or "L"
		local c2 = V3(0, 0, -78)
		local g2 = CFrame.Angles(0, rad(ANG[D2]), 0)
		local c3 = c2 + g2 * V3(0, 0, -85)
		sala(V3(), 27, { N = true })
		sala(c2, 29, { S = true, [D2] = true, [ES] = true })
		local OP = { N = "S", L = "O", O = "L" }
		sala(c3, 34, { [OP[D2]] = true })
		corredor(O * CF(0, 0, -28), 20)
		local s2 = O * CF(c2) * g2
		corredor(s2 * CF(0, 0, -30), 20)
		sl.g1 = grade(O * CF(0, 0, -28.4))
		sl.g2 = grade(s2 * CF(0, 0, -30.4))
		-- passagem escondida: a parede afunda
		local e2 = O * CF(c2) * CFrame.Angles(0, rad(ANG[ES]), 0)
		local tampa = B(16.6, 13.4, 3.2, e2 * CF(0, 6.7, -30.6), pa)
		B(16, 2, 16, e2 * CF(0, -1, -38), ch)
		B(18, 2, 18, e2 * CF(0, 14, -38), ch)
		B(18, 14, 2, e2 * CF(0, 7, -47), pa)
		for s = -1, 1, 2 do
			B(2, 14, 17, e2 * CF(s * 8.6, 7, -39), pa)
		end
		acende(B(1, 1, 1, e2 * CF(0, 11, -40), lz, "Neon", "e", true), lz, 24, 1.6)
		function sl.revela()
			TS:Create(tampa, TweenInfo.new(1.6), { CFrame = tampa.CFrame - V3(0, 13.6, 0) }):Play()
		end
		local function bau(cf, g)
			local w = g and 1.5 or 1
			B(4 * w, 2 * w, 2.6 * w, cf * CF(0, w, 0), 0x6a4426, "WoodPlanks")
			for _, x in { -1.5, 0, 1.5 } do
				B(0.4 * w, 2.08 * w, 2.7 * w, cf * CF(x * w, w, 0), 0xe0a840, "Metal", nil, true)
			end
			local tp = { { B(4.1 * w, 1 * w, 2.7 * w, cf * CF(0, 2.5 * w, 0), 0x7a5230, "WoodPlanks"), 2.5 }, { B(4.2 * w, 0.3 * w, 2.8 * w, cf * CF(0, 2.1 * w, 0), 0xe0a840, "Metal", nil, true), 2.1 } }
			local fe = B(0.8 * w, 0.9 * w, 0.3 * w, cf * CF(0, 2 * w, -1.4 * w), g and 0xff5a3a or 0xffd860, "Neon", nil, true)
			return { cf = cf, fe = fe, abre = function()
				for _, x in tp do
					local dobra = cf * CF(0, 2 * w, 1.3 * w) * CFrame.Angles(rad(-100), 0, 0) * CF(0, (x[2] - 2) * w, -1.3 * w)
					TS:Create(x[1], TweenInfo.new(0.7), { CFrame = dobra }):Play()
				end
				acende(B(3.2 * w, 0.5, 1.8 * w, cf * CF(0, 1.9 * w, 0), 0xffd860, "Neon", nil, true), 0xffd060, 20, 2)
				efeito(cf.Position + V3(0, 3, 0), "pega", { cor = 0xffd860 })
				efeito(cf.Position, "pilar", { cor = 0xffd860 })
			end }
		end
		sl.bauP = bau(e2 * CF(0, 0, -41) * CFrame.Angles(0, math.pi, 0), false)
		local s3 = O * CF(c3) * g2
		sl.bauG = bau(s3 * CF(0, 1, -25) * CFrame.Angles(0, math.pi, 0), true)
		B(12, 1, 8, s3 * CF(0, 0.5, -25), pa)
		for s = -1, 1, 2 do
			B(3, 9, 0.3, s3 * CF(s * 10, 12, -33.6), lz, "Fabric", nil, true)
		end
		sl.c = { sl.pos, sl.pos + c2, sl.pos + c3 }
		sl.s3, sl.s2, sl.esp, sl.B = s3, s2, esp, B
		f.Parent = S.fSala
		return f
	end
	-- quem está numa sala da masmorra (1, 2 ou 3)
	local MEIO = { 27, 29, 34 }
	local function naSala(sl, i): { any }
		local L = {}
		for _, o in dentro(sl) do
			local _, r = corpo(o)
			local d = r and r.Position - sl.c[i]
			if d and math.abs(d.X) < MEIO[i] - 1 and math.abs(d.Z) < MEIO[i] - 1 then
				table.insert(L, o)
			end
		end
		return L
	end
	-- espera alguém chegar na sala e puxa os atrasados, para ninguém ficar atrás da grade
	local function chegam(sl, i, cf)
		while not sl.fim and #naSala(sl, i) == 0 do
			task.wait(0.3)
		end
		if sl.fim then
			return
		end
		task.wait(1)
		local ja = {}
		for _, o in naSala(sl, i) do
			ja[o] = true
		end
		for k, o in dentro(sl) do
			if not ja[o] then
				S.teleporta(o, o.Character, cf * CF((k % 3 - 1) * 4, 4, 0))
			end
		end
	end
	local function limpou(sl)
		while sl.vivos > 0 and not sl.fim do
			task.wait(0.3)
		end
	end
	local function achado(pl, p, q): string?
		local a = Dados.ACHA[p.classe]
		if q.nv >= a[2] and not p.armas[a[1]] then
			p.armas[a[1]] = true
			local w = Dados.ARMAS[a[1]]
			return w.ic .. " " .. w.n
		end
		local m = q.nv <= 3 and 1 or q.nv <= 6 and 2 or 3
		local L = {}
		for _, t in Dados.PECAS do
			if not p.pecas[t[1] .. m] then
				table.insert(L, t)
			end
		end
		if #L == 0 then
			return nil
		end
		local t = L[math.random(#L)]
		p.pecas[t[1] .. m] = Dados.METAIS[m].d
		if not p.uso[t[1]] then
			p.uso[t[1]] = m
			S.vestePecas(pl)
		end
		return t[2] .. " " .. t[3] .. " " .. Dados.METAIS[m].n
	end
	local function premio(pl, p, q, grande)
		local L = {}
		local function mat(k, n)
			p.mats[k] = (p.mats[k] or 0) + n
			table.insert(L, "+" .. n .. " " .. Dados.MAT[k][1] .. " " .. Dados.MAT[k][2])
		end
		local _, _, h = corpo(pl)
		local m, x
		if grande then
			local pri = not p.mas[q.id]
			m = (pri and 30 + 14 * q.nv or 14 + 6 * q.nv) + math.random(0, 8)
			x = pri and 60 + 30 * q.nv or 25 + 12 * q.nv
			local it = (pri or math.random() < 0.35) and achado(pl, p, q) or nil
			if it then
				table.insert(L, it)
			elseif pri then
				m = math.floor(m * 1.6)
			end
			mat("ferro", 2 + math.random(0, 1) + math.floor(q.nv / 3))
			if q.nv >= 3 then
				mat("couro", math.random(1, 2))
			end
			if h then
				h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.5)
			end
			p.mas[q.id] = (p.mas[q.id] or 0) + 1
			if pri then
				S.honra(pl, p, 3)
			end
		else
			m, x = 8 + 4 * q.nv + math.random(0, 5), 10 + 4 * q.nv
			mat("madeira", math.random(2, 4))
			mat("ferro", math.random(1, 2))
			if h then
				h.Health = math.min(h.MaxHealth, h.Health + 30)
			end
		end
		p.moedas += m
		S.ganhaXp(pl, x)
		table.insert(L, 1, "🪙 +" .. m .. " moedas")
		S.evAbre:FireClient(pl, "tesouro", grande and "✨ BAÚ DO TESOURO ✨" or "BAÚ ESCONDIDO", L)
		guarda(pl)
	end
	local function poeBau(sl, b, grande)
		local ja = {}
		local ab = false
		aperta(sl.pasta, b.cf * CF(0, 2, -2.4), grande and "Baú grande" or "Baú escondido", "Abrir", function(pl)
			local p = P[pl]
			if not p or p.sala ~= sl or ja[pl] then
				return
			end
			if grande and not sl.ganhou then
				aviso(pl, "🔒 A chave está com " .. sl.masm.e[2])
				return
			end
			ja[pl] = true
			if not ab then
				ab = true
				b.abre()
			end
			premio(pl, p, sl.masm, grande)
		end)
	end
	local function espinhos(sl)
		while not sl.fim do
			for fase = 1, 3 do
				local y = ({ 0.8, 3.6, 0 })[fase]
				for _, g in sl.esp do
					for _, x in g.p do
						x.p.CFrame = x.c + V3(0, y, 0)
					end
				end
				if fase == 2 then
					local ja = {}
					for _ = 1, 7 do
						for _, o in dentro(sl) do
							local _, r = corpo(o)
							for _, g in sl.esp do
								local d = g.cf:PointToObjectSpace(r.Position)
								if not ja[o] and math.abs(d.X) < 7 and math.abs(d.Z) < 4 and d.Y < 5.4 then
									ja[o] = true
									S.fereJogador(o, 9 * sl.forca, nil, 0)
								end
							end
						end
						task.wait(0.12)
					end
				else
					task.wait(fase == 1 and 0.6 or 1.7)
				end
				if sl.fim then
					return
				end
			end
		end
	end
	local function correMasm(sl)
		local q = sl.masm
		task.wait(1.4)
		if sl.fim then
			return
		end
		solta(sl, q.a, sl.c[1] - V3(0, 0, 8), 11)
		todos(sl, "Vença todos para abrir a grade!")
		limpou(sl)
		if sl.fim then
			return
		end
		sl.g1.poe(false)
		todos(sl, "A grade abriu! Cuidado com os espinhos", "bom")
		chegam(sl, 2, CF(sl.c[2] + V3(0, 0, 20)))
		if sl.fim then
			return
		end
		sl.g1.poe(true)
		todos(sl, "As grades fecharam! Vença todos!")
		solta(sl, q.b, sl.c[2], 15)
		limpou(sl)
		if sl.fim then
			return
		end
		sl.g1.poe(false)
		sl.g2.poe(false)
		sl.revela()
		todos(sl, "Caminho livre! E uma passagem escondida se abriu…", "bom")
		chegam(sl, 3, sl.s3 * CF(0, 0, 26))
		if sl.fim then
			return
		end
		sl.g2.poe(true)
		local d = table.clone(Dados.BICHOS[Dados.ABREV[q.e[1]]])
		d.n, d.esc, d.id = q.e[2], (d.esc or 1) * 1.45, nil
		d.hp = math.max(d.hp * 2.6, 20)
		d.d, d.al = d.d * 1.25 * sl.forca, d.al < 30 and d.al * 1.35 or d.al
		d.xp, d.m = math.floor(40 + 20 * q.nv), math.floor(8 + 4 * q.nv)
		local v: any = { reino = 1, pos = (sl.s3 * CF(0, 0, -8)).Position, chefe = d, tp = Dados.ABREV[q.e[1]], mult = 10 * sl.vida, t = 0, sala = sl }
		table.insert(sl.mobs, v)
		sl.vivos += 1
		local e = S.cria(v)
		todos(sl, q.e[2])
		local chamou = false
		while sl.vivos > 0 and not sl.fim do
			if not chamou and not e.morto and e.hp < e.hpM * 0.5 then
				chamou = true
				todos(sl, q.e[2] .. " chamou ajuda!")
				solta(sl, q.c, sl.c[3], 20)
			end
			task.wait(0.3)
		end
		if sl.fim then
			return
		end
		sl.ganhou = true
		sl.g2.poe(false)
		sl.bauG.fe.Color = hx(0x7aff8a)
		todos(sl, "O baú grande destravou!", "bom")
		for _, o in dentro(sl) do
			P[o].masT[q.id] = agora() + Dados.MASM_DESCANSO
		end
		-- portal de saída
		local s = sl.s3 * CF(16, 0, -14)
		local vt = sl.B(7, 0.4, 7, s * CF(0, 4.4, 0) * CFrame.Angles(rad(90), 0, 0), q.cor, "Neon", "c", true)
		vt.Transparency = 0.3
		acende(vt, q.cor, 24, 2)
		aperta(sl.pasta, s * CF(0, 3, 1), "Portal", "Sair", function(pl)
			if P[pl] and P[pl].sala == sl then
				volta(pl)
			end
		end)
		local lim = agora() + 150
		while not sl.fim and agora() < lim and #dentro(sl) > 0 do
			task.wait(0.5)
		end
		if not sl.fim then
			desmancha(sl)
		end
	end
	local function bocaMasm(q): CFrame
		local w = Mapa.ponto(q.k, Mapa.L[q.k].masm[q.id])
		local fr = q.k == 0 and V3() or Mapa.ponto(q.k, V3())
		return CFrame.lookAt(w, V3(fr.X, w.Y, fr.Z))
	end
	local function entraMasm(pl, p, i)
		local q = Dados.MASM[i]
		local boca = bocaMasm(q)
		local _, r = corpo(pl)
		if not r or (boca.Position - r.Position).Magnitude > 30 then
			return
		end
		local sl, erro = abreSala(pl, p, {
			nome = q.n, t = q.t, tema = 100 + i, junto = true, raio = 260, vida = 1 + 0.22 * (q.rec - 1), forca = 1 + 0.08 * (q.rec - 1), saida = boca * CF(0, 4, -9),
			pos = function(n)
				return V3(-4600 - n * 460, 700, 0)
			end,
			entrada = 19,
			monta = function(sl)
				sl.masm = q
				return constroiMasm(sl)
			end,
		})
		if not sl then
			aviso(pl, erro)
			return
		end
		poeBau(sl, sl.bauP, false)
		poeBau(sl, sl.bauG, true)
		task.spawn(correMasm, sl)
		task.spawn(espinhos, sl)
	end
	for i, q in Dados.MASM do
		S.porta(bocaMasm(q) * CF(0, 4.6, -3), q.n, "Entrar", function(pl)
			local p = P[pl]
			if not p or not p.classe or p.sala then
				return
			end
			local fal = (p.masT[q.id] or 0) - agora()
			local nota = "Nível recomendado: " .. q.rec .. "  ·  3 salas · guarda do baú"
			if fal > 0 then
				pergunta(pl, q.n, { q.f, "O portal descansa. Volte em *" .. math.ceil(fal / 60) .. " min*." }, { { "Está bem" } }, nota)
				return
			end
			pergunta(pl, q.n, { q.f }, {
				{ "Entrar", function()
					entraMasm(pl, p, i)
				end },
				{ "Agora não" },
			}, nota .. (p.mas[q.id] and "\n✓ Você já venceu esta " .. p.mas[q.id] .. "x" or "\n🎁 Primeira vez: um item garantido no baú grande!"))
		end)
	end

	-- ===================== CAÇADA DAS RAÇAS =====================
	function S.aoVencerTorre(pl, p, k: number, i: number)
		local q = Dados.RELQ[k]
		if not q or i < Dados.ANDARES then
			return
		end
		for n, it in q.it do
			local id = k .. "_" .. n
			if not p.itr[id] and math.random() < Dados.RELQ_CH[n] then
				p.itr[id] = true
				aviso(pl, "🌟 ITEM RARO: " .. it[1] .. " " .. it[2] .. "!", "lembra")
			end
		end
	end
	local function pertoDaBruxa(pl): boolean
		local _, r = corpo(pl)
		return r ~= nil and (Mapa.L[0].npc.bruxa - r.Position).Magnitude < 34
	end
	local NB = "Bruxa dos Nove Reinos"
	function pedidos.trocaRaca(pl, p, id)
		if type(id) ~= "string" or not Dados.RACAS[id] or id == p.raca or not pertoDaBruxa(pl) then
			return false
		end
		if id ~= "humano" then
			local k
			for a, q in Dados.RELQ do
				if q.r == id then
					k = a
				end
			end
			if not k or not p.itr[k .. "_1"] or not p.itr[k .. "_2"] then
				return false, "Faltam os dois itens do guardião"
			end
			p.itr[k .. "_1"], p.itr[k .. "_2"] = nil, nil
		end
		aviso(pl, "🧪 Glub… glub… glub…", "lembra")
		local c, r = corpo(pl)
		p.maxAte = 0
		p.raca = id
		efeito(r.Position, "pilar", { cor = Dados.RACAS[id].pele })
		efeito(r.Position, "sobe", {})
		S.aplicaCorpo(pl)
		c.Humanoid.Health = c.Humanoid.MaxHealth
		guarda(pl)
		task.delay(1.6, function()
			if P[pl] == p then
				aviso(pl, "Agora você é " .. Dados.RACAS[id].n .. "!", "bom")
				diz(pl, NB, { Dados.RFALA[id] })
			end
		end)
		return true
	end
	-- trocar de classe é de graça; cada classe lembra o caminho que tinha
	function pedidos.trocaClasse(pl, p, id)
		if type(id) ~= "string" or not Dados.CLASSES[id] or id == p.classe or not pertoDaBruxa(pl) then
			return false
		end
		if p.montado then
			S.desmonta(pl)
		end
		p.espDe[p.classe] = p.esp
		p.classe, p.esp = id, p.espDe[id]
		p.lamina, p.maxAte = 0, 0
		local w = Dados.CLASSES[id].arma
		p.armas[w] = true
		p.arma = w
		p.combo = 0
		S.aplicaCorpo(pl)
		S.aoTrocarArma(pl)
		guarda(pl)
		return true, "Agora você é " .. Dados.CLASSES[id].n .. "!"
	end
	local function bruxa(pl, p)
		local f
		if not p.brx then
			p.brx = true
			f = Dados.BRUXA.ini
		else
			p.brxN = (p.brxN or 0) % #Dados.BRUXA.papo + 1
			f = { Dados.BRUXA.papo[p.brxN] }
		end
		pergunta(pl, NB, f, {
			{ "🧪 Quero mudar de raça", function()
				S.evAbre:FireClient(pl, "racas", NB)
			end },
			{ "🔁 Quero trocar de classe", function()
				S.evAbre:FireClient(pl, "classes", NB)
			end },
			{ "Só passei para dar oi", function()
				diz(pl, NB, { Dados.BRUXA.oi[math.random(2)] })
			end },
		}, "Você é " .. Dados.RACAS[p.raca].ic .. " " .. Dados.RACAS[p.raca].n .. " · " .. Dados.CLASSES[p.classe].n)
	end

	-- ===================== PROVA DO VENENO =====================
	local espec0 = pedidos.espec
	local function correProva(pl, p, sl)
		local V = Dados.PROVA
		task.wait(2)
		todos(sl, "☠️ Envenenado! Pegue as ervas! 🌿")
		local t0, prox, L, dt = agora(), 0, {}, 0.2
		local ok = false
		while not sl.fim and P[pl] == p and p.sala == sl do
			local _, r, h = corpo(pl)
			if not r then
				return
			end
			local t = agora() - t0
			h.Health = math.max(1, h.Health - h.MaxHealth * (0.065 + 0.055 * math.min(1, t / V.t)) * dt)
			if h.Health <= 1.01 then
				break
			elseif t >= V.t then
				ok = true
				break
			end
			if t > prox and #L < 3 then
				prox = t + 1.35
				local a, d = math.random() * 6.28, 11 + math.random() * 11
				local v = (r.Position - sl.pos) * PLANO + V3(math.cos(a) * d, 0, math.sin(a) * d)
				if v.Magnitude > 40 then
					v = v.Unit * (v.Magnitude - 2 * (v.Magnitude - 40))
				end
				local g = peca(sl.pasta, V3(1.6, 1.6, 1.6), CF(sl.pos + v + V3(0, 2, 0)) * CFrame.Angles(0.8, a, 0.6), 0x7aff5a, "Neon", nil, true)
				acende(g, 0x7aff5a, 16, 2)
				peca(sl.pasta, V3(0.5, 1.6, 0.5), CF(sl.pos + v + V3(0, 0.8, 0)), 0x3a7a34, "Grass", nil, true).Parent = g
				table.insert(L, { g = g, pos = sl.pos + v, ate = t + 7.5 })
			end
			for i = #L, 1, -1 do
				local q = L[i]
				if ((r.Position - q.pos) * PLANO).Magnitude < 5 then
					h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.17)
					efeito(q.pos + V3(0, 2, 0), "pega", { cor = 0x7aff5a })
					q.g:Destroy()
					table.remove(L, i)
				elseif t > q.ate then
					q.g:Destroy()
					table.remove(L, i)
				end
			end
			task.wait(dt)
		end
		local durou = math.floor(agora() - t0)
		if sl.fim or P[pl] ~= p then
			return
		end
		if p.sala == sl then
			volta(pl)
		end
		if not sl.fim then
			desmancha(sl)
		end
		local _, _, h = corpo(pl)
		if h then
			h.Health = h.MaxHealth
		end
		task.wait(0.8)
		if P[pl] ~= p then
			return
		end
		if ok then
			p.ven = true
			local fez, msg = espec0(pl, p, "veneficista")
			aviso(pl, fez and "🧪 Prova do Veneno vencida! " .. msg or msg or "", "bom")
			diz(pl, NB, V.bem)
		else
			diz(pl, NB, { "Bem-vindo de volta. Você roncou. O caldeirão ficou *ofendido*.", "Você aguentou *" .. durou .. " segundos*. Faltaram *" .. math.max(1, V.t - durou) .. "*. Não fique parado: as *ervas que brilham* seguram o veneno." })
		end
	end
	function pedidos.espec(pl, p, id)
		if id ~= "veneficista" or p.ven or p.esp == id or p.classe ~= "assassino" or p.maestria < Dados.ESPEC_MAESTRIA or p.esp and p.moedas < Dados.ESPEC_TROCA then
			return espec0(pl, p, id)
		end
		if p.sala then
			return false, "Saia daqui primeiro"
		end
		pergunta(pl, NB, Dados.PROVA.ini, {
			{ "🧪 Beber o veneno", function()
				local _, r = corpo(pl)
				if not r then
					return
				end
				local sl, erro = abreSala(pl, p, { nome = "Prova do Veneno", t = 2, tema = 2, saida = r.CFrame + V3(0, 1, 0), monta = S.constroi, pos = function(n)
					return V3(4200 + n * 260, 700, 0)
				end })
				if not sl then
					aviso(pl, erro)
					return
				end
				task.spawn(correProva, pl, p, sl)
			end },
			{ "Agora não" },
		}, "☠️ 30 segundos de veneno · 🌿 cada erva devolve um pouco de vida")
		return false
	end

	-- ===================== MESTRE DO ESCUDO E A VIGÍLIA DA CHAMA =====================
	local NE = "Mestre do Escudo"
	local mestre
	local function correVig(pl, p, sl)
		local fo, tx = sl.fogo, sl.placa
		local vida, t, i, avisou = 100, 0, 1, -9
		task.wait(2.4)
		todos(sl, "🔥 Proteja a chama por 60 segundos!")
		local ok
		local ult = agora()
		while not sl.fim do
			local dt = math.min(0.5, agora() - ult)
			ult = agora()
			t += dt
			while i <= #Dados.PALADINO.onda and t >= Dados.PALADINO.onda[i][1] do
				local q = Dados.PALADINO.onda[i]
				i += 1
				local n = math.min(q[3], 9 - sl.vivos)
				if n > 0 then
					solta(sl, { { q[2], n } }, sl.pos, 42)
				end
			end
			local colado = false
			for _, v in sl.mobs do
				local e = v.e
				if e and not e.morto then
					local prov = (e.prov or 0) > agora()
					e.isca, e.iscaAte = sl.isca, prov and 0 or agora() + 1
					local d = ((e.raiz.Position - sl.pos) * PLANO).Magnitude
					if d < 12 then
						colado = true
					end
					if not prov and agora() > e.tonto and d < e.d.al + 5 then
						vida -= e.d.d * 1.1 * dt
					end
				end
			end
			if not colado then
				vida = math.min(100, vida + 0.8 * dt)
			end
			local k = math.max(0.1, vida / 100)
			fo.Size, fo.Heat = 5 + 9 * k, 6 + 8 * k
			tx.Text = "🔥 " .. math.max(0, math.ceil(vida)) .. "%  ·  " .. math.max(0, math.ceil(60 - t)) .. " s"
			if vida < 35 and t - avisou > 7 then
				avisou = t
				todos(sl, "🔥 A chama está fraca! Tire os inimigos de perto dela")
			end
			if vida <= 0 then
				ok = false
				break
			elseif t >= 60 then
				ok = true
				break
			end
			task.wait(0.15)
		end
		if ok == nil then
			return
		end
		if ok then
			p.vig = true
			efeito(sl.pos, "pilar", { cor = OUROL })
			efeito(sl.pos, "onda", { raio = 46, cor = OUROL })
			for _, v in sl.mobs do
				S.tiraMob(v)
			end
			todos(sl, "🔥 A chama continua acesa!", "bom")
			guarda(pl)
		else
			fo.Enabled = false
			todos(sl, "A chama se apagou…")
		end
		task.wait(3)
		if not sl.fim then
			desmancha(sl)
		end
		task.wait(1)
		if P[pl] ~= p then
			return
		end
		if ok then
			mestre(pl, p)
		else
			aviso(pl, "O mestre acende outra vez. Tente de novo!")
		end
	end
	local function vigilia(pl, p)
		local _, r = corpo(pl)
		if not r then
			return
		end
		local sl, erro = abreSala(pl, p, {
			nome = "Vigília da Chama", t = Dados.VIGILIA_T, tema = 99, vida = 3, forca = 1.6, saida = r.CFrame + V3(0, 1, 0),
			pos = function(n)
				return V3(4200 + n * 260, 700, 0)
			end,
			monta = function(sl)
				sl.vig = true
				local f = S.constroi(sl)
				local o = CF(sl.pos)
				peca(f, V3(12, 0.8, 12), o * CF(0, 0.4, 0), 0x6a7a8c, "Slate", "c")
				peca(f, V3(9, 0.8, 9), o * CF(0, 1.1, 0), 0x8a9aac, "Slate", "c")
				peca(f, V3(3, 2.4, 3), o * CF(0, 2.6, 0), 0x5a6878, "Slate", "c")
				peca(f, V3(5, 0.8, 5), o * CF(0, 4.2, 0), 0xe0a83a, "Metal", "c")
				local b = peca(f, V3(4, 0.4, 4), o * CF(0, 4.7, 0), 0xff8a1a, "Neon", "c", true)
				acende(b, 0xffb030, 60, 2.4)
				local fo = Instance.new("Fire")
				fo.Size, fo.Heat = 14, 14
				fo.Parent = b
				local g = Instance.new("BillboardGui")
				g.Size = UDim2.fromOffset(190, 34)
				g.StudsOffset = V3(0, 9, 0)
				g.AlwaysOnTop = true
				g.MaxDistance = 200
				local tx = Instance.new("TextLabel")
				tx.Size = UDim2.fromScale(1, 1)
				tx.BackgroundTransparency = 1
				tx.TextColor3 = hx(0xffe2a0)
				tx.TextStrokeTransparency = 0.2
				tx.TextSize = 22
				tx.Font = Enum.Font.Merriweather
				tx.Text = "🔥 100%"
				tx.Parent = g
				g.Parent = b
				sl.fogo, sl.placa, sl.isca = fo, tx, { raiz = b }
				return f
			end,
		})
		if not sl then
			aviso(pl, erro)
			return
		end
		task.spawn(correVig, pl, p, sl)
	end
	mestre = function(pl, p)
		local D_ = Dados.PALADINO
		if pal(p) or p.evo.guerreiro == "paladino" then
			diz(pl, NE, D_.ja)
			return
		end
		if p.classe ~= "guerreiro" or p.esp ~= "berserker" or p.maestria < D_.nv then
			if next(p.evo) == nil and not p.vig then
				diz(pl, NE, D_.cedo)
				return
			end
		end
		local r = Dados.reqPaladino(p)
		local n = {}
		for i, q in r do
			n[i] = (q[2] and "✔ " or "✘ ") .. q[1] .. (q[2] and "" or " (" .. q[3] .. ")")
		end
		local nota = table.concat(n, "  ·  ")
		local pensa = { "Preciso pensar", function()
			diz(pl, NE, { "Pense. Eu também pensei antes de fazer este cachecol. *Deu nisso.*" })
		end }
		if p.classe ~= "guerreiro" or p.esp ~= "berserker" then
			diz(pl, NE, { "A chama lembra de você. Mas quem veste a armadura é o *Berserker*. Volte a ser um e fale comigo." })
		elseif p.vig then
			if p.moedas < D_.preco then
				diz(pl, NE, D_.falta)
				return
			end
			pergunta(pl, NE, D_.pronto, { { "⚜️ Quero ser Paladino!", function()
				if p.moedas < D_.preco or pal(p) then
					return
				end
				p.moedas -= D_.preco
				p.evo.guerreiro = "paladino"
				p.roupas.paladino = true
				p.roupa = "paladino"
				S.aplicaCorpo(pl)
				local c, rr = corpo(pl)
				if c then
					c.Humanoid.Health = c.Humanoid.MaxHealth
					efeito(rr.Position, "pilar", { cor = OUROL })
					efeito(rr.Position, "sobe", {})
				end
				aviso(pl, "⚜️ VOCÊ EVOLUIU: PALADINO!", "lembra")
				guarda(pl)
				diz(pl, NE, D_.lic)
			end }, pensa }, "⚜️ " .. D_.b .. "  ·  🪙 " .. D_.preco)
		else
			pergunta(pl, NE, D_.ini, { { "Quero ser Paladino", function()
				if r[1][2] and r[2][2] and r[3][2] then
					pergunta(pl, NE, D_.fica, { { "🔥 Eu protejo a chama!", function()
						vigilia(pl, p)
					end }, pensa }, "Vigília da Chama: não deixe os inimigos apagarem o fogo por 60 segundos")
					return
				end
				local f = {}
				if not r[2][2] then
					table.insert(f, D_.golpe)
				end
				if not r[3][2] then
					table.insert(f, D_.luz)
				end
				diz(pl, NE, f)
				aviso(pl, nota)
			end }, pensa }, nota)
		end
	end

	-- ===================== A OBRA DA TORRE DE VALDORIA =====================
	local NP = "Mestre Prumo"
	local function prumo(pl, p)
		local o = p.obra
		if Dados.obraPronta(p) then
			diz(pl, NP, { Dados.PRUMO.fim[(p.torres.t1 or 0) >= Dados.ANDARES and 2 or 1] })
			return
		end
		local q = Dados.OBRA[o.s]
		if not q then
			o.s, o.n, o.g = 1, 0, {}
			diz(pl, NP, Dados.PRUMO.ini)
			aviso(pl, "🔨 " .. Dados.OBRA[1].t, "normal")
			guarda(pl)
			return
		end
		local n = Dados.obraFeito(p)
		if n < q.q then
			diz(pl, NP, { q.l, q.ic .. " " .. q.t .. ": *" .. n .. " de " .. q.q .. "*." })
			return
		end
		o.s, o.n, o.g = o.s + 1, 0, {}
		p.moedas += q.p[1]
		S.ganhaXp(pl, q.p[2])
		S.honra(pl, p, 3)
		diz(pl, NP, q.f)
		local x = Dados.OBRA[o.s]
		aviso(pl, "🔨 +" .. q.p[1] .. " moedas · " .. (x and x.t or "A Torre de Valdoria abriu a porta!"), "bom")
		efeito(Mapa.TORRE(1).Position, "fumaca", { cor = 0xc8c0b4 })
		efeito(Mapa.TORRE(1).Position, "pilar", { cor = OUROL })
		guarda(pl)
	end
	function S.torreFechada(p, k): boolean
		return k == 1 and not Dados.obraPronta(p)
	end
	function S.aoMorrer(e)
		morrer0(e)
		local v = e.volta
		if v and v.reino == 1 and not v.sala and not e.chefe then
			for pl, dano in e.quem do
				local p = P[pl]
				if p and dano > 0 and p.obra.s == 1 and p.obra.n < 8 then
					p.obra.n += 1
					aviso(pl, "🔨 Campos de Valdoria: " .. p.obra.n .. "/8", p.obra.n == 8 and "bom" or "normal")
					if p.obra.n == 8 then
						aviso(pl, "Volte e fale com o Mestre Prumo", "bom")
					end
				end
			end
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.35)
			for _, pl in Players:GetPlayers() do
				local p = P[pl]
				local _, r = corpo(pl)
				local q = p and p.classe and r and p.obra and Dados.OBRA[p.obra.s]
				if q and q.k and not p.sala then
					for i = 1, q.q do
						if not p.obra.g[tostring(i)] and (Dados.obraPos(Mapa, q.k, i) - r.Position).Magnitude < 8 then
							p.obra.g[tostring(i)] = true
							p.obra.n += 1
							aviso(pl, q.ic .. " " .. q.n .. ": " .. p.obra.n .. "/" .. q.q, p.obra.n >= q.q and "bom" or "moeda")
							if p.obra.n >= q.q then
								aviso(pl, "Leve tudo para o Mestre Prumo, em Valdoria", "bom")
							end
							efeito(r.Position, "pega", { cor = q.cor })
							guarda(pl)
						end
					end
				end
			end
		end
	end)

	-- ===================== CONVERSAS E FIM DA HISTÓRIA =====================
	function S.fala(pl, p, tipo: string, id: string): boolean
		if tipo == "prumo" then
			prumo(pl, p)
		elseif tipo == "mestre" then
			mestre(pl, p)
		elseif id == "bruxa" then
			local ms = Dados.MISSOES[p.missao]
			if ms.i == "fala" and ms.npc == "bruxa" then
				return false
			end
			bruxa(pl, p)
		else
			return false
		end
		return true
	end
	function S.aoFim(pl)
		task.delay(4, function()
			if P[pl] and not P[pl].sala then
				S.evAbre:FireClient(pl, "final", "")
			end
		end)
	end
	function pedidos.tutorial(pl, p)
		p.tut = true
		guarda(pl)
		return true
	end
	-- depois do final o jogador é onipresente: toca no mapa e aparece lá
	local par = RaycastParams.new()
	par.FilterType = Enum.RaycastFilterType.Include
	par.FilterDescendantsInstances = { S.mapa, workspace.Terrain }
	function pedidos.aparece(pl, p, x, z)
		if Dados.MISSOES[p.missao].i ~= "fim" or type(x) ~= "number" or type(z) ~= "number" or x ~= x or z ~= z or math.abs(x) > 4000 or math.abs(z) > 4000 then
			return false
		end
		local c = corpo(pl)
		if not c then
			return false
		elseif p.sala then
			return false, "Saia daqui primeiro"
		elseif agora() < (p.apareceProx or 0) then
			return false
		end
		local w, k = V3(x, 0, z), 0
		for i = 1, #Dados.REINOS do
			if ((Mapa.lugar(i).Position - w) * PLANO).Magnitude < 300 then
				k = i
			end
		end
		local y
		if k == 4 then
			y = Mapa.chaoEm(4, Mapa.lugar(4):PointToObjectSpace(w)).Y
		else
			local b = workspace:Raycast(V3(x, k == 9 and 30 or 420, z), V3(0, -500, 0), par)
			if not b or b.Material == Enum.Material.Water then
				return false, "Ali só tem mar"
			end
			y = b.Position.Y
		end
		p.apareceProx = agora() + 3
		if p.montado then
			S.desmonta(pl)
		end
		S.teleporta(pl, c, CF(x, y + 4, z))
		return true, "🌌 Você apareceu aqui"
	end
end
