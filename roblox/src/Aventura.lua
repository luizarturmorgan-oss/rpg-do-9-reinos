-- Sistemas do jogo grande: técnicas, aliados, cavalo, escudo, forja, torres, portal, pedidos e o painel do dono.
-- Roda só no servidor. O script Servidor entrega as ferramentas dele na tabela S.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Dados = require(script.Parent.Dados)
local Boneco = require(script.Parent.Boneco)
local Roupas = require(script.Parent.Roupas)
local Armas = require(script.Parent.Armas)
local Criaturas = require(script.Parent.Criaturas)
local Mapa = require(script.Parent.Mapa)
local V3, CF = Vector3.new, CFrame.new
local hx = Dados.hx

return function(S: any)
	local P, mobs, poder, acoes, pedidos = S.P, S.mobs, S.poder, S.acoes, S.pedidos
	local corpo, aviso, efeito, estado, fereMob, alvosEm, marcaGolpe, magia, emVolta, tiro, mira = S.corpo, S.aviso, S.efeito, S.estado, S.fereMob, S.alvosEm, S.marcaGolpe, S.magia, S.emVolta, S.tiro, S.mira
	local agora = os.clock
	local function pasta(n)
		local f = Instance.new("Folder")
		f.Name = n
		f.Parent = workspace
		return f
	end
	local fAli, fSala, fCoisa = pasta("Aliados"), pasta("Salas"), pasta("Coisas")
	local function peca(pai, t: Vector3, cf: CFrame, c, mat: string?, forma: string?, livre: boolean?)
		local p = Instance.new("Part")
		if forma == "c" then
			p.Shape = Enum.PartType.Cylinder
			t = V3(t.Y, t.X, t.Z)
			cf = cf * CFrame.Angles(0, 0, math.rad(90))
		elseif forma == "e" then
			p.Shape = Enum.PartType.Ball
		end
		p.Size = t
		p.CFrame = cf
		p.Color = hx(c)
		p.Material = (Enum.Material :: any)[mat or "Slate"]
		p.Anchored = true
		p.CanCollide = not livre
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = pai
		return p
	end
	local function ativo(p, k: string): boolean
		return (p[k] or 0) > agora()
	end
	S.ativo = ativo
	local function max(p): string?
		return ativo(p, "maxAte") and p.raca or nil
	end

	-- ===================== CONTAS: tudo que muda força, vida, defesa e velocidade =====================
	function S.mulVida(p): number
		local m = p.esp == "guardiao" and 1.35 or 1
		return max(p) == "humano" and m * 1.5 or m
	end
	function S.mulVel(p): number
		local m = p.esp == "guardiao" and 0.9 or p.esp == "ninja" and 1.08 or 1
		local r = max(p)
		if r == "humano" then
			m *= 1.5
		elseif r == "vampiro" then
			m *= 1.35
		elseif r == "fera" then
			m *= 1.25
		end
		if ativo(p, "instinto") then
			m *= 1.25
		end
		if ativo(p, "vento") then
			m *= 1.5
		end
		if ativo(p, "forma") then
			m *= 1.12
		end
		return m
	end
	function S.mulDano(p, a, id: string?): number
		local m = 1
		local r = max(p)
		if r == "humano" then
			m *= 1.5
		elseif r == "vampiro" then
			m *= 1.45
		elseif r == "fera" or r == "anao" then
			m *= 1.8
		elseif r == "dragao" then
			m *= 2
		end
		if ativo(p, "instinto") then
			m *= 1.25
		end
		if ativo(p, "forma") then
			m *= 1.25
		end
		if a and p.esp == "berserker" and a.g == "perto" then
			m *= 1.25
		end
		if a and p.esp == "monge" and math.random() < 0.15 then
			m *= 2
		end
		if a and a.dur and (p.gasta[id or ""] or 0) >= a.dur then
			m *= 0.4 -- espada quebrada: precisa de conserto
		end
		if id and p.dom[id] then
			m *= 1 + 0.004 * p.dom[id]
		end
		return m
	end
	local function defPecas(p): number
		local s = 0
		for i, q in Dados.PECAS do
			local u = p.uso[q[1]]
			if u and (p.pecas[q[1] .. u] or 0) > 0 then
				s += Dados.METAIS[u].def[i]
			end
		end
		return s
	end
	-- devolve quanto do dano passa; 0 é defesa completa
	function S.recebe(pl, p, dano: number, de: Vector3?, quem: any): number
		local c, r = corpo(pl)
		if not c or not r then
			return dano
		end
		if ativo(p, "guarda") then
			p.guarda = 0
			p.intocavel = agora() + 0.6
			marcaGolpe(c, "gira", 0.4)
			emVolta(pl, r.Position, 11, magia(p, 5, "leve"), 30, 1)
			aviso(pl, "Contra-Ataque!", "golpe")
			return 0
		end
		if p.defende and de then
			local v = (de - r.Position) * V3(1, 0, 1)
			if v.Magnitude < 1 or v.Unit:Dot((r.CFrame.LookVector * V3(1, 0, 1)).Unit) > 0.2 then
				p.intocavel = agora() + 0.35
				efeito(r.Position + r.CFrame.LookVector * 2, "escudo", {})
				aviso(pl, "Defendeu!", "golpe")
				return 0
			end
		end
		local f = 1
		local m = max(p)
		f *= m == "humano" and 0.67 or m == "fera" and 0.6 or m == "anao" and 0.15 or m == "dragao" and 0.4 or 1
		if p.esp == "guardiao" then
			f *= 0.8
		end
		if ativo(p, "protege") or ativo(p, "pele") then
			f *= 0.5
		end
		if ativo(p, "instinto") or ativo(p, "forma") then
			f *= 0.8
		end
		if quem and p.duelo == quem and ativo(p, "dueloAte") then
			f *= 0.6
		end
		local d = defPecas(p)
		if d > 0 then
			f *= 1 - d / 100
			if agora() > (p.gastou or 0) then
				p.gastou = agora() + 0.35
				for _, q in Dados.PECAS do
					local u = p.uso[q[1]]
					local k = q[1] .. (u or "")
					if u and (p.pecas[k] or 0) > 0 and math.random() > 0.4 then
						p.pecas[k] -= 1
						if p.pecas[k] == 0 then
							aviso(pl, "💥 " .. q[3] .. ": quebrou! O ferreiro conserta", "normal")
							S.vestePecas(pl)
						end
					end
				end
			end
		end
		p.oculto = 0
		return dano * f
	end
	-- dano que o monstro recebe
	function S.aoFerir(e, dano: number, pl): number
		if (e.maldito or 0) > agora() or (e.rastro or 0) > agora() then
			dano *= 1.2
		end
		local p = pl and P[pl]
		if p then
			p.oculto = 0
			if p.duelo == e and ativo(p, "dueloAte") then
				dano *= 1.4
			end
			if ativo(p, "veneno") and agora() > (e.venProx or 0) then
				e.venProx = agora() + 0.4
				S.envenena(e, pl)
			end
			if max(p) == "vampiro" then
				local _, _, h = corpo(pl)
				if h then
					h.Health = math.min(h.MaxHealth, h.Health + dano * 0.18)
				end
			end
			if p.esp == "atirador" and Dados.ARMAS[p.arma].g == "arco" then
				local _, r = corpo(pl)
				if r then
					dano *= 1 + 0.3 * math.clamp(((e.raiz.Position - r.Position).Magnitude - 20) / 70, 0, 1)
				end
			end
			local a = Dados.ARMAS[p.arma]
			if a.dur then
				p.gasta[p.arma] = (p.gasta[p.arma] or 0) + 1
				if p.gasta[p.arma] == a.dur then
					aviso(pl, "💥 " .. a.n .. " quebrou! O ferreiro conserta", "normal")
				end
			end
		end
		return dano
	end
	function S.envenena(e, pl)
		e.ven = math.min(3, (e.ven or 0) + 1)
		if e.venOn then
			e.venN = 6
			return
		end
		e.venOn, e.venN = true, 6
		task.spawn(function()
			while e.venN > 0 and not e.morto do
				task.wait(0.8)
				e.venN -= 1
				if not e.morto and P[pl] then
					e.venProx = agora() + 0.5
					fereMob(e, magia(P[pl], 0.5, "leve") * e.ven, pl, nil, nil, 0x9aff4a)
				end
			end
			e.venOn, e.ven = false, 0
		end)
	end
	function S.aoMorrer(e)
		local v = e.volta
		for pl, dano in e.quem do
			local p = P[pl]
			if p and dano > 0 then
				local m = Dados.LARGA[e.tp or ""] or (e.d.duro or e.d.c == "aranha") and "ferro" or nil
				if m then
					local n = (e.d.hp or 1) > 18 and 2 or 1
					if math.random() < 0.75 then
						p.mats[m] = (p.mats[m] or 0) + n
						aviso(pl, "+" .. n .. " " .. Dados.MAT[m][1] .. " " .. Dados.MAT[m][2], "moeda")
					end
				end
				if p.duelo == e then
					p.duelo = nil
					local _, _, h = corpo(pl)
					if h and ativo(p, "dueloAte") then
						h.Health = math.min(h.MaxHealth, h.Health + 20)
					end
				end
				for k, q in Dados.PEDIDOS do
					local id = "r" .. k
					if q.b == e.tp and p.ped[id] and p.ped[id] >= 0 and p.ped[id] < q.q then
						p.ped[id] += 1
						aviso(pl, q.qn .. ": " .. p.ped[id] .. "/" .. q.q, p.ped[id] == q.q and "bom" or "normal")
						if p.ped[id] == q.q then
							aviso(pl, "Volte e fale com " .. q.npc, "bom")
						end
					end
				end
			end
		end
		if v and v.sala then
			v.sala.vivos -= 1
		end
	end

	-- ===================== ALIADOS =====================
	local ali = {}
	local function tiraAli(a)
		if a.fora then
			return
		end
		a.fora = true
		local i = table.find(ali, a)
		if i then
			table.remove(ali, i)
		end
		if a.m.Parent then
			efeito(a.raiz.Position, "fumaca", { cor = a.cor or 0xc8d8ff })
			a.m:Destroy()
		end
	end
	local function chama(pl, tag: string, d, o)
		local _, r = corpo(pl)
		if not r then
			return nil
		end
		local m, quadril, alt = Criaturas.monta(d)
		local hu = Boneco.humanoide(m, o.n or d.n, 100, d.v or 14, quadril)
		Boneco.placa(m, o.n or d.n, 0x9affc0, alt)
		for _, x in m:GetDescendants() do
			if x:IsA("BasePart") then
				if o.vidro and x.Transparency < 1 then
					x.Material = Enum.Material.ForceField
					x.Color = hx(o.vidro)
				end
				if x ~= m.PrimaryPart then
					x.CanCollide = false
				end
			end
		end
		local raiz = m.PrimaryPart :: BasePart
		local s = d.esc or 1
		local lado = o.lado or 0
		m:PivotTo(r.CFrame * CF(lado, (quadril and quadril + raiz.Size.Y / 2 or 3 * s) - 2.6, o.frente and -6 or 2))
		m.Parent = fAli
		pcall(function()
			raiz:SetNetworkOwner(nil)
		end)
		local a = { m = m, hu = hu, raiz = raiz, d = d, pl = pl, tag = tag, ate = agora() + o.t, dano = o.dano, al = (d.al or 6) + 2 * s, isca = o.isca, cor = o.vidro, prox = 0, lado = lado, fixo = o.fixo, area = o.area }
		if a.fixo then
			raiz.Anchored = true
		end
		table.insert(ali, a)
		efeito(raiz.Position, "portal", {})
		return a
	end
	local function soltaAli(pl, tag: string)
		for i = #ali, 1, -1 do
			if ali[i].pl == pl and ali[i].tag == tag then
				tiraAli(ali[i])
			end
		end
	end
	local function moveAli(a, t)
		local _, dono = corpo(a.pl)
		if not dono or t > a.ate or a.m.Parent == nil then
			tiraAli(a)
			return
		end
		local pos = a.raiz.Position
		if not a.fixo and ((dono.Position - pos).Magnitude > 85 or pos.Y < dono.Position.Y - 40) then
			a.m:PivotTo(dono.CFrame * CF(a.lado, 1, 4))
			return
		end
		local mel, md = nil, a.fixo and 40 or 46
		for _, e in mobs do
			local d = (e.raiz.Position - pos).Magnitude - e.r
			if d < md then
				mel, md = e, d
			end
			if a.isca and d < 34 and not e.chefe then
				e.isca, e.iscaAte = a, t + 1
			end
		end
		if not mel then
			if not a.fixo and (dono.Position - pos).Magnitude > 9 then
				a.hu.WalkSpeed = math.max(a.d.v or 14, 24)
				a.hu:MoveTo(dono.Position + dono.CFrame.RightVector * a.lado)
			end
			return
		end
		local q = mel.raiz.Position
		if md < a.al then
			a.hu:MoveTo(pos)
			if t > a.prox then
				a.prox = t + 1.05
				if not a.fixo then
					local l = V3(q.X, pos.Y, q.Z)
					if (l - pos).Magnitude > 0.5 then
						a.raiz.CFrame = CFrame.lookAt(pos, l)
					end
				end
				marcaGolpe(a.m, math.random() < 0.5 and "dir" or "cima", 0.7)
				task.delay(0.28, function()
					if a.fora then
						return
					end
					if a.area then
						for _, e in alvosEm(q, V3(0, 0, -1), a.area, -2) do
							fereMob(e, a.dano, a.pl, pos, 16)
						end
						efeito(V3(q.X, q.Y - 2, q.Z), "chao", { raio = a.area })
					elseif not mel.morto then
						fereMob(mel, a.dano, a.pl, pos, 10)
					end
				end)
			end
		elseif not a.fixo then
			a.hu.WalkSpeed = (a.d.v or 14) * 1.25
			a.hu:MoveTo(q)
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.2)
			for _, a in table.clone(ali) do
				local ok, erro = pcall(moveAli, a, agora())
				if not ok then
					warn(erro)
				end
			end
		end
	end)

	-- ===================== TÉCNICAS =====================
	local function bicho(tp, o)
		local d = table.clone(Dados.BICHOS[tp])
		for k, v in o or {} do
			d[k] = v
		end
		return d
	end
	local function marca(c, cor)
		efeito(c.PrimaryPart.Position, "aura", { cor = cor })
	end
	local evAvanca
	function poder.guardiao(pl, p, _, c)
		marcaGolpe(c, "cima", 0.7)
		soltaAli(pl, "guardiao")
		chama(pl, "guardiao", bicho("golemP", { esc = 1.35, v = 13 }), { n = "Guardião da Montanha", t = 12, dano = magia(p, 2.8, "perto"), isca = true, area = 9, frente = true })
		p.protege = math.max(p.protege or 0, agora() + 4)
	end
	function poder.falcao(pl, p, _, c)
		marcaGolpe(c, "magia", 0.5)
		soltaAli(pl, "falcao")
		chama(pl, "falcao", bicho("morc", { esc = 1.1, cor = 0x8a5a30, v = 26 }), { n = "Falcão", t = 12, dano = magia(p, 1.7, "arco"), lado = 3 })
	end
	function poder.proteger(pl, p, _, c, r)
		p.protege = agora() + 6
		marca(c, 0xffe08a)
		for _, e in alvosEm(r.Position, V3(0, 0, -1), 34, -2) do
			e.alvo = pl
			e.quem[pl] = e.quem[pl] or 0
		end
	end
	function poder.golpePesado(pl, p, _, c, r)
		marcaGolpe(c, "cima", 0.9)
		task.delay(0.42, function()
			local pos = (r.CFrame * CF(0, 0, -7)).Position
			emVolta(pl, pos, 11, magia(p, 6, "perto"), 34, 1.2)
			efeito(pos - V3(0, 2.7, 0), "chao", { raio = 11 })
		end)
	end
	function poder.punhoCarregado(pl, p, _, c, r)
		marcaGolpe(c, "fura", 0.9)
		task.delay(0.36, function()
			evAvanca(pl, r, 60)
			local o = (r.CFrame.LookVector * V3(1, 0, 1)).Unit
			for _, e in alvosEm(r.Position, o, 26, 0, 4) do
				fereMob(e, magia(p, 5.6, "perto"), pl, r.Position, 46, 0xffd060)
			end
			efeito(r.Position, "linha", { ate = r.Position + o * 26 })
		end)
	end
	evAvanca = function(pl, r, v)
		S.evAviso:FireClient(pl, "", "avanca", r.CFrame.LookVector, v)
	end
	function poder.carga(pl, p, _, c, r)
		local m = p.montado and 1.5 or 1
		marcaGolpe(c, "fura", 0.8)
		p.intocavel = agora() + 0.6
		evAvanca(pl, r, 105 * m)
		local ja = {}
		for i = 1, 6 do
			task.delay(i * 0.07, function()
				local _, r2 = corpo(pl)
				if r2 then
					for _, e in alvosEm(r2.Position, r2.CFrame.LookVector, 8, -0.3) do
						if not ja[e] then
							ja[e] = true
							fereMob(e, magia(p, 3.8 * m, "perto"), pl, r2.Position, 46)
						end
					end
				end
			end)
		end
	end
	function poder.chamaCavalo(pl, p)
		if p.montado then
			S.desmonta(pl)
		else
			return S.monta(pl, 2)
		end
		return true
	end
	function poder.invocaLobo(pl, p, _, c)
		marcaGolpe(c, "magia", 0.7)
		soltaAli(pl, "lobo")
		for _, l in { -4, 4 } do
			chama(pl, "lobo", bicho("lobo", { esc = 1.1 }), { n = "Lobo Espiritual", t = 16, dano = magia(p, 1.25, "magia"), lado = l, vidro = 0x7ac8ff })
		end
	end
	function poder.invocaGolem(pl, p, _, c)
		marcaGolpe(c, "magia", 0.8)
		soltaAli(pl, "golem")
		chama(pl, "golem", bicho("golemP", { esc = 1.3, cor = 0x5a5a88, luz = 0xb07aff }), { n = "Golem Arcano", t = 14, dano = magia(p, 2.4, "magia"), isca = true, area = 9, frente = true })
	end
	function poder.labareda(pl, p, _, c, r)
		marcaGolpe(c, "magia", 0.6)
		local o = (r.CFrame.LookVector * V3(1, 0, 1)).Unit
		efeito(r.Position, "cone", { olha = o, cor = 0xff7a1a, alc = 22 })
		for _, e in alvosEm(r.Position, o, 22, 0.45) do
			fereMob(e, magia(p, 3.4, "magia"), pl, r.Position, 14, 0xffa040)
		end
	end
	function poder.mare(pl, p, _, c, r)
		marcaGolpe(c, "gira", 0.6)
		emVolta(pl, r.Position, 19, magia(p, 1.9, "magia"), 46)
		efeito(r.Position - V3(0, 2, 0), "onda", { raio = 19, cor = 0x4ab8ff })
		local h = c:FindFirstChildOfClass("Humanoid")
		if h and p.raca ~= "vampiro" then
			h.Health = math.min(h.MaxHealth, h.Health + 20)
		end
	end
	function poder.peleDePedra(_, p, _, c)
		p.pele = agora() + 6
		marca(c, 0xa88a60)
	end
	function poder.vendaval(pl, p, _, c, r)
		p.vento = agora() + 5
		emVolta(pl, r.Position, 13, magia(p, 0.6, "magia"), 60)
		efeito(r.Position - V3(0, 2, 0), "onda", { raio = 13, cor = 0xd8fff0 })
		S.ritmo(pl)
	end
	function poder.cura(_, p, _, c, r)
		marcaGolpe(c, "magia", 0.6)
		for _, q in S.perto(r.Position, 18) do
			if P[q.pl].raca ~= "vampiro" then
				q.hu.Health = math.min(q.hu.MaxHealth, q.hu.Health + (q.c == c and 60 or 40))
			end
		end
		efeito(r.Position, "cura", {})
	end
	local function osPerto(pos, raio, n)
		local L = alvosEm(pos, V3(0, 0, -1), raio, -2)
		table.sort(L, function(a, b)
			return (a.raiz.Position - pos).Magnitude < (b.raiz.Position - pos).Magnitude
		end)
		while #L > n do
			table.remove(L)
		end
		return L
	end
	function poder.maldicao(pl, p, _, c, r)
		marcaGolpe(c, "magia", 0.6)
		local L = osPerto(r.Position, 40, 5)
		if #L == 0 then
			aviso(pl, "Nenhum inimigo por perto")
			return false
		end
		for _, e in L do
			e.maldito = agora() + 6
			efeito(e.raiz.Position, "aura", { cor = 0x9a3aff })
			for i = 1, 6 do
				task.delay(i, function()
					if not e.morto and P[pl] then
						fereMob(e, magia(p, 0.7, "magia"), pl, nil, nil, 0xc07aff)
					end
				end)
			end
		end
		return true
	end
	function poder.dreno(pl, p, _, c, r)
		local L = osPerto(r.Position, 36, 3)
		if #L == 0 then
			aviso(pl, "Nenhum inimigo por perto")
			return false
		end
		marcaGolpe(c, "magia", 0.8)
		local h = c:FindFirstChildOfClass("Humanoid")
		for _, e in L do
			efeito(e.raiz.Position, "raio", { ate = r.Position, cor = 0xff3a4a })
			fereMob(e, magia(p, 2.1, "magia"), pl, nil, nil, 0xff4a5a)
			if h then
				h.Health = math.min(h.MaxHealth, h.Health + 14)
			end
		end
		return true
	end
	local function some(pl, p, c, r, t)
		p.oculto = agora() + t
		p.emboscada = agora() + t + 2
		efeito(r.Position, "fumaca", { cor = 0x2a1c3a })
		for _, e in mobs do
			if e.alvo == pl then
				e.alvo = nil
			end
		end
		c:SetAttribute("Oculto", true)
		task.delay(t, function()
			if not ativo(p, "oculto") then
				c:SetAttribute("Oculto", nil)
			end
		end)
	end
	function poder.fumaca(pl, p, _, c, r)
		some(pl, p, c, r, 3)
	end
	function poder.esconde(pl, p, _, c, r)
		some(pl, p, c, r, 5)
	end
	function poder.clone(pl, p, _, c)
		marcaGolpe(c, "magia", 0.4)
		soltaAli(pl, "clone")
		for _, l in { -3, 3 } do
			chama(pl, "clone", { n = "Sombra", c = "humano", r = "humano", pele = 0x1c1428, v = 22, al = 6, arma = p.arma }, { t = 8, dano = magia(p, 1.3, "leve"), lado = l, vidro = 0x5a3a9a })
		end
	end
	function poder.desafio(pl, p, _, c, r)
		local e = osPerto(r.Position, 50, 1)[1]
		if not e then
			aviso(pl, "Nenhum inimigo para desafiar")
			return false
		end
		p.duelo, p.dueloAte = e, agora() + 10
		efeito(e.raiz.Position, "aura", { cor = 0xff4a3a })
		aviso(pl, "“Eu te desafio.” " .. e.d.n, "golpe")
		return true
	end
	function poder.contraAtaque(_, p, _, c)
		p.guarda = agora() + 1.2
		marca(c, 0xf0f8ff)
	end
	function poder.laminaVeneno(_, p, _, c)
		p.veneno = agora() + 10
		marca(c, 0x8aff4a)
	end
	function poder.nuvemVeneno(pl, p, _, c, r)
		marcaGolpe(c, "cima", 0.6)
		local e = osPerto(r.Position, 45, 1)[1]
		local pos = e and e.raiz.Position or (r.CFrame * CF(0, 0, -16)).Position
		efeito(pos, "nuvem", { raio = 13, t = 6, cor = 0x7ad83a })
		for i = 0, 5 do
			task.delay(0.4 + i, function()
				for _, q in alvosEm(pos, V3(0, 0, -1), 13, -2) do
					S.envenena(q, pl)
				end
			end)
		end
	end
	function poder.tiroPreciso(pl, p, dir, c, r)
		marcaGolpe(c, "arco", 1)
		local o = mira(r, dir)
		task.delay(0.42, function()
			tiro(pl, "flecha", o, 220, 240, magia(p, 6, "arco"), nil, true, 0xffe08a)
		end)
	end
	function poder.rajada(pl, p, dir, c, r)
		marcaGolpe(c, "arco", 1.2)
		local o = mira(r, dir)
		for i = 0, 6 do
			task.delay(0.12 + i * 0.12, function()
				tiro(pl, "flecha", (CFrame.Angles(0, (math.random() - 0.5) * 0.06, 0) * CF(o)).Position, 110, 170, magia(p, 1.15, "arco"), nil, false, 0xf4e8c8)
			end)
		end
	end
	function poder.rastrear(pl, p, _, c, r)
		for _, e in mobs do
			if (e.raiz.Position - r.Position).Magnitude < 150 then
				e.rastro = agora() + 14
			end
		end
		c:SetAttribute("Ve", workspace:GetServerTimeNow() + 14)
		marca(c, 0xffb040)
	end
	function poder.armadilha(pl, p, _, _, r)
		p.arms = p.arms or {}
		if #p.arms >= 3 then
			table.remove(p.arms, 1).p:Destroy()
		end
		local pos = (r.CFrame * CF(0, -2.8, -4)).Position
		local q = peca(fCoisa, V3(4, 0.3, 4), CF(pos), 0x5a5a62, "Metal", "c", true)
		local a = { p = q }
		table.insert(p.arms, a)
		task.spawn(function()
			local fim = agora() + 60
			while q.Parent and agora() < fim do
				task.wait(0.2)
				local L = alvosEm(pos + V3(0, 3, 0), V3(0, 0, -1), 3.4, -2)
				if #L > 0 then
					for _, e in L do
						fereMob(e, magia(p, 3, "arco"), pl)
						e.tonto = math.max(e.tonto, agora() + (e.chefe and 0.8 or 3))
					end
					efeito(pos, "chao", { raio = 4 })
					break
				end
			end
			local i = table.find(p.arms, a)
			if i then
				table.remove(p.arms, i)
			end
			q:Destroy()
		end)
	end
	local function reinoEm(pos): number
		for i = 1, #Dados.REINOS do
			if ((Mapa.lugar(i).Position - pos) * V3(1, 0, 1)).Magnitude < 330 then
				return i
			end
		end
		return 0
	end
	function poder.chamaFera(pl, p, _, c, r)
		marcaGolpe(c, "magia", 0.6)
		local L = Dados.REINOS[math.max(1, reinoEm(r.Position))].bichos
		local tp = p.fera or L[#L]
		soltaAli(pl, "fera")
		chama(pl, "fera", bicho(tp), { t = 20, dano = magia(p, 2, "arco"), lado = 4 })
	end
	function poder.domar(pl, p, _, c, r)
		for _, e in osPerto(r.Position, 24, 8) do
			if e.tp and not e.chefe and e.hp <= e.hpM * 0.5 then
				p.fera = e.tp
				soltaAli(pl, "fera")
				chama(pl, "fera", bicho(e.tp), { n = e.d.n .. " amigo", t = 45, dano = magia(p, 2, "arco"), lado = 4 })
				aviso(pl, e.d.n .. " agora é seu amigo!", "bom")
				S.foge(e)
				return true
			end
		end
		aviso(pl, "Chegue perto de uma criatura com metade da vida ou menos")
		return false
	end
	function poder.flechasGuiadas(pl, p, _, c, r)
		marcaGolpe(c, "arco", 0.7)
		local L = osPerto(r.Position, 90, 5)
		if #L == 0 then
			aviso(pl, "Nenhum inimigo por perto")
			return false
		end
		for i = 1, 5 do
			local e = L[(i - 1) % #L + 1]
			task.delay(0.2 + i * 0.1, function()
				local _, r2 = corpo(pl)
				if r2 and not e.morto then
					local v = e.raiz.Position - r2.Position
					efeito(r2.Position + V3(0, 1, 0), "tiro", { tipo = "vento", ate = e.raiz.Position, vel = 110, cor = 0xa0b8ff })
					task.delay(v.Magnitude / 110, function()
						if not e.morto then
							fereMob(e, magia(p, 1.7, "arco"), pl, r2.Position, 10, 0xb8c8ff)
						end
					end)
				end
			end)
		end
		return true
	end
	function poder.flechaElemental(pl, p, dir, c, r)
		marcaGolpe(c, "arco", 0.7)
		p.elem = (p.elem or 0) % 3 + 1
		local o = mira(r, dir)
		if p.elem == 1 then
			tiro(pl, "fogo", o, 120, 130, magia(p, 3.8, "arco"), 11, false, 0xff7a1a)
		elseif p.elem == 2 then
			tiro(pl, "vento", o, 120, 140, magia(p, 3, "arco"), 7, false, 0x9ae4ff)
			for _, e in alvosEm(r.Position, (o * V3(1, 0, 1)).Unit, 70, 0, 5) do
				if not e.chefe then
					e.tonto = math.max(e.tonto, agora() + 2.4)
				end
			end
		else
			local de = r.Position
			for _, e in osPerto(de, 70, 4) do
				efeito(de, "raio", { ate = e.raiz.Position })
				de = e.raiz.Position
				fereMob(e, magia(p, 2.8, "arco"), pl, r.Position, 8, 0xffe860)
			end
		end
	end
	-- poderes de raça
	function poder.purifica(_, p, _, c, r)
		local h = c:FindFirstChildOfClass("Humanoid")
		h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.12)
		p.lento = 0
		efeito(r.Position, "cura", {})
	end
	function poder.instinto(pl, p, _, c)
		p.instinto = agora() + 8
		c:SetAttribute("Ve", workspace:GetServerTimeNow() + 8)
		marca(c, 0xff9a3a)
		S.ritmo(pl)
	end
	function poder.formaDragao(pl, p, _, c)
		p.forma = agora() + 20
		marca(c, 0xff5a1a)
		S.ritmo(pl)
	end
	function poder.sangue(pl, p, _, c, r)
		local e = osPerto(r.Position, 9, 1)[1]
		if not e then
			aviso(pl, "Chegue perto de um inimigo para beber")
			return false
		end
		local h = c:FindFirstChildOfClass("Humanoid")
		h.Health = math.min(h.MaxHealth, h.Health + h.MaxHealth * 0.25)
		fereMob(e, magia(p, 1.6, "leve"), pl, r.Position, 4, 0xff3040)
		efeito(e.raiz.Position, "sangue", {})
		return true
	end

	-- ===================== HABILIDADE MÁXIMA DA RAÇA =====================
	function acoes.maxima(pl, p)
		local c, r, h = corpo(pl)
		if not c or not r or not h or not p.classe then
			return
		end
		local d = Dados.MAXIMA[p.raca]
		if p.maestria < Dados.MAX_MAESTRIA then
			aviso(pl, d.n .. ": abre na Maestria " .. Dados.MAX_MAESTRIA)
			return
		end
		if agora() < (p.maxProx or 0) then
			aviso(pl, "Ainda recarregando: " .. math.ceil(p.maxProx - agora()) .. " s")
			return
		end
		if p.montado then
			S.desmonta(pl)
		end
		p.maxAte = agora() + d.dur
		p.maxProx = agora() + d.dur + Dados.MAX_ESPERA
		S.evAviso:FireClient(pl, "", "espera", "max", d.dur + Dados.MAX_ESPERA)
		aviso(pl, d.ic .. " " .. d.n .. "!", "chefe")
		efeito(r.Position, "furia", {})
		c:SetAttribute("Max", p.raca)
		local id = p.raca
		if id == "humano" then
			S.aplicaCorpo(pl)
			h.Health = h.MaxHealth
		elseif id == "fera" then
			S.aplicaCorpo(pl)
			h.JumpPower = 90
		elseif id == "elfo" then
			chama(pl, "max", bicho("ent", { esc = 1.7 }), { n = "Guardião da Floresta", t = d.dur, dano = magia(p, 4, "arco") * 1.2, isca = true, area = 13, frente = true })
		elseif id == "demonio" then
			for i = 1, 5 do
				chama(pl, "max", bicho("diab"), { t = d.dur, dano = 14 + magia(p, 0.8, "perto"), lado = (i - 3) * 3.4 })
			end
			chama(pl, "max", bicho("cao", { esc = 1.3 }), { t = d.dur, dano = 20 + magia(p, 1.3, "perto"), frente = true })
		elseif id == "anjo" or id == "peixe" then
			local passo = id == "anjo" and 0.5 or 1
			for i = 1, math.floor(d.dur / passo) do
				task.delay(i * passo, function()
					local _, r2 = corpo(pl)
					if r2 and P[pl] == p then
						for _, e in osPerto(r2.Position, 46, id == "anjo" and 3 or 5) do
							efeito(e.raiz.Position - V3(0, 2.6, 0), id == "anjo" and "pilar" or "tentaculo", {})
							fereMob(e, magia(p, id == "anjo" and 2 or 2.6, id == "anjo" and "magia" or "perto") * 1.2, pl, nil, nil, id == "anjo" and 0xfff0b0 or 0x5ac8ff)
						end
					end
				end)
			end
			if id == "anjo" then
				p.intocavel = agora() + d.dur
			end
		end
		S.ritmo(pl)
		task.delay(d.dur, function()
			if P[pl] == p and p.raca == id then
				p.maxAte = 0
				if c.Parent then
					c:SetAttribute("Max", nil)
					if h.Health > 0 then
						h.JumpPower = 50
						if id == "humano" or id == "fera" then
							S.aplicaCorpo(pl)
						end
						S.ritmo(pl)
					end
				end
				aviso(pl, d.n .. " acabou")
			end
		end)
	end
	-- dragão na forma máxima: o golpe comum cospe fogo
	function S.golpeEspecial(pl, p, c, r): boolean
		local m = max(p)
		if m == "dragao" then
			local o = (r.CFrame.LookVector * V3(1, 0, 1)).Unit
			p.prox = agora() + 0.5
			marcaGolpe(c, "sopro", 0.5)
			efeito(r.Position, "cone", { olha = o, cor = 0xff6a1a, alc = 30 })
			for _, e in alvosEm(r.Position, o, 30, 0.5) do
				fereMob(e, magia(p, 1.6, "magia") * 2, pl, r.Position, 14, 0xffa040)
			end
			return true
		elseif m == "anao" then
			task.delay(0.25, function()
				local q = (r.CFrame * CF(0, -2.7, -6)).Position
				emVolta(pl, q + V3(0, 2.7, 0), 10, magia(p, 1.8, "perto"), 24)
				efeito(q, "chao", { raio = 10 })
			end)
		end
		return false
	end

	-- ===================== DEFENDER, AGACHAR E ESCUDO =====================
	function acoes.defende(pl, p, on)
		local c = corpo(pl)
		p.defende = on == true and p.escudo and c ~= nil and not p.montado
		if c then
			c:SetAttribute("Defende", p.defende or nil)
		end
	end
	local function podeEscudo(p): boolean
		local a = Dados.ARMAS[p.arma]
		return not a.tiro and not a.dm and a.k ~= "garras" and a.k ~= "lanca"
	end
	function S.escudo(pl)
		local p, c = P[pl], pl.Character
		if not c then
			return
		end
		local v = c:FindFirstChild("Escudo")
		if v then
			v:Destroy()
		end
		local b = c:FindFirstChild("Left Arm") :: any
		if not p.escudo or not b then
			return
		end
		local f = Instance.new("Folder")
		f.Name = "Escudo"
		f.Parent = c
		local function q(x, y, z, px, py, pz, cor, mat, forma)
			Boneco.peca(b, V3(x, y, z), CF(px, py, pz), cor, mat, forma, 1, f)
		end
		q(0.28, 2.5, 2.1, -0.72, -0.35, 0, 0x7a4e2a, "WoodPlanks")
		q(0.34, 2.7, 0.24, -0.72, -0.35, 1.05, 0xb8c0cc, "Metal")
		q(0.34, 2.7, 0.24, -0.72, -0.35, -1.05, 0xb8c0cc, "Metal")
		q(0.34, 0.24, 2.3, -0.72, 0.9, 0, 0xb8c0cc, "Metal")
		q(0.34, 0.24, 2.3, -0.72, -1.6, 0, 0xb8c0cc, "Metal")
		q(0.5, 0.8, 0.8, -0.8, -0.35, 0, 0xd8a83a, "Metal", "e")
	end
	function acoes.trocaMao(pl, p)
		if not podeEscudo(p) and not p.escudo then
			aviso(pl, "Esta arma usa as duas mãos")
			return
		end
		p.escudo = not p.escudo
		p.defende = false
		S.escudo(pl)
		aviso(pl, p.escudo and "🛡️ Escudo na mão: o botão direito defende" or "Escudo guardado: o botão direito dá o golpe forte")
		estado(pl)
	end
	function S.aoTrocarArma(pl)
		local p = P[pl]
		if p.escudo and not podeEscudo(p) then
			p.escudo = false
			S.escudo(pl)
		end
	end
	function acoes.agacha(pl, p, on)
		local c = corpo(pl)
		p.agacha = on == true
		if c then
			c:SetAttribute("Agacha", p.agacha or nil)
		end
	end

	-- ===================== CAVALO =====================
	local function fazCavalo(c: Model, cv)
		local r = c.PrimaryPart :: BasePart
		local f = Instance.new("Folder")
		f.Name = "Cavalo"
		f.Parent = c
		local function osso(nome, a, x, y, z)
			local o = Instance.new("Part")
			o.Name = nome
			o.Size = V3(0.2, 0.2, 0.2)
			o.Transparency = 1
			o.CanCollide, o.CanTouch, o.CanQuery, o.Massless = false, false, false, true
			o.CFrame = a.CFrame * CF(x, y, z)
			local j = Instance.new("Motor6D")
			j.Name = nome
			j.Part0, j.Part1 = a, o
			j.C0 = CF(x, y, z)
			j.Parent = o
			o.Parent = f
			return o
		end
		local function q(a, x, y, z, px, py, pz, cor, mat: string?, forma: string?, rx: number?)
			Boneco.peca(a, V3(x, y, z), CF(px, py, pz) * CFrame.Angles(math.rad(rx or 0), 0, 0), cor, mat or "Fabric", forma, 1, f)
		end
		local b = osso("CavCorpo", r, 0, -2.3, 0.3)
		q(b, 1.9, 2, 4.4, 0, 0, 0, cv.c)
		q(b, 2.05, 1.8, 1.5, 0, 0.05, -1.5, cv.c)
		q(b, 2.05, 1.9, 1.5, 0, 0.05, 1.5, cv.c)
		q(b, 2.1, 0.3, 2, 0, 1.02, 0, 0x7a2030)
		q(b, 1.3, 0.45, 1.5, 0, 1.2, 0.1, 0x5a3418, "Leather")
		local n = osso("CavPescoco", b, 0, 0.7, -2)
		q(n, 0.95, 2.5, 1.2, 0, 0.9, -0.55, cv.c, nil, nil, -28)
		q(n, 0.3, 2.6, 0.6, 0, 1.15, 0.05, cv.j, nil, nil, -28)
		q(n, 0.85, 0.95, 1.1, 0, 2.15, -1.25, cv.c)
		q(n, 0.66, 0.7, 1, 0, 1.92, -2.05, cv.c, nil, nil, 10)
		q(n, 0.5, 0.3, 0.2, 0, 1.8, -2.55, cv.j)
		for _, l in { -1, 1 } do
			q(n, 0.2, 0.5, 0.2, l * 0.28, 2.8, -1, cv.c)
			q(n, 0.1, 0.2, 0.2, l * 0.44, 2.3, -1.5, 0x101010, "SmoothPlastic")
		end
		local rb = osso("CavRabo", b, 0, 0.6, 2.25)
		q(rb, 0.5, 2.1, 0.5, 0, -0.95, 0.25, cv.j)
		for i, t in { { 0.65, -1.7 }, { -0.65, -1.7 }, { 0.65, 1.7 }, { -0.65, 1.7 } } do
			local pt = osso("CavPata" .. i, b, t[1], -0.7, t[2])
			q(pt, 0.62, 1.5, 0.7, 0, -0.6, 0, cv.c)
			q(pt, 0.5, 1.2, 0.52, 0, -1.8, 0, cv.c)
			q(pt, 0.6, 0.4, 0.66, 0, -2.5, -0.04, 0x1c1612, "SmoothPlastic")
		end
	end
	function S.monta(pl, qual: number): boolean
		local p = P[pl]
		local c, r, h = corpo(pl)
		if not c or not h or p.sala or p.molhado then
			aviso(pl, "O cavalo não consegue vir aqui")
			return false
		end
		p.montado = qual
		acoes.defende(pl, p, false)
		fazCavalo(c, Dados.CAVALOS[qual])
		h.HipHeight = 2.4
		c:SetAttribute("Montado", true)
		S.ritmo(pl)
		return true
	end
	function S.desmonta(pl)
		local p = P[pl]
		p.montado = nil
		local c = pl.Character
		local f = c and c:FindFirstChild("Cavalo")
		if f then
			f:Destroy()
		end
		if c then
			c:SetAttribute("Montado", nil)
			local h = c:FindFirstChildOfClass("Humanoid")
			if h then
				h.HipHeight = 0
			end
		end
		S.ritmo(pl)
	end
	function acoes.montar(pl, p)
		if not p.classe then
			return
		end
		if p.montado then
			S.desmonta(pl)
		elseif p.esp == "cavaleiro" then
			S.monta(pl, 2)
		elseif p.aluguel and p.aluguelAte > agora() then
			S.monta(pl, p.aluguel)
		else
			aviso(pl, "Alugue um cavalo no estábulo, na frente do portão de Barrovelho ou na Região Central")
		end
	end
	function pedidos.cavalo(pl, p, n)
		local cv = type(n) == "number" and Dados.CAVALOS[n]
		if not cv then
			return false
		end
		if p.moedas < cv.o then
			return false, "Faltam " .. (cv.o - p.moedas) .. " moedas"
		end
		p.moedas -= cv.o
		p.aluguel, p.aluguelAte = n, agora() + Dados.ALUGUEL
		if p.montado then
			S.desmonta(pl)
		end
		S.monta(pl, n)
		task.delay(Dados.ALUGUEL, function()
			if P[pl] == p and p.aluguel and agora() >= p.aluguelAte - 0.1 then
				p.aluguel = nil
				if p.montado and p.esp ~= "cavaleiro" then
					S.desmonta(pl)
				end
				aviso(pl, "O aluguel do cavalo acabou")
			end
		end)
		estado(pl)
		return true, cv.n .. " é seu por 5 minutos. H monta e desmonta"
	end

	-- ===================== ESPECIALIZAÇÃO =====================
	function pedidos.espec(pl, p, id)
		if not p.classe or not Dados.espec(p.classe, id) or p.esp == id then
			return false
		end
		if p.maestria < Dados.ESPEC_MAESTRIA then
			return false, "Os caminhos abrem na Maestria " .. Dados.ESPEC_MAESTRIA
		end
		if p.esp then
			if p.moedas < Dados.ESPEC_TROCA then
				return false, "Trocar de caminho custa " .. Dados.ESPEC_TROCA .. " moedas"
			end
			p.moedas -= Dados.ESPEC_TROCA
		end
		if p.montado then
			S.desmonta(pl)
		end
		p.esp = id
		S.aplicaCorpo(pl)
		estado(pl)
		task.spawn(S.salva, pl)
		return true, "Seu caminho agora é " .. Dados.espec(p.classe, id).n .. "!"
	end

	-- ===================== FORJA =====================
	function S.vestePecas(pl)
		local p, c = P[pl], pl.Character
		if not c or not c:FindFirstChild("Torso") then
			return
		end
		c:SetAttribute("Esp", p.esp)
		c:SetAttribute("Classe", p.classe)
		local v = c:FindFirstChild("Pecas")
		if v then
			v:Destroy()
		end
		local f = Instance.new("Folder")
		f.Name = "Pecas"
		f.Parent = c
		local function q(parte, x, y, z, px, py, pz, cor)
			local a = c:FindFirstChild(parte) :: any
			if a then
				Boneco.peca(a, V3(x, y, z), CF(px, py, pz), cor, "Metal", nil, 1, f)
			end
		end
		for _, t in Dados.PECAS do
			local u = p.uso[t[1]]
			if u and (p.pecas[t[1] .. u] or 0) > 0 then
				local cor = Dados.METAIS[u].cor
				local k = t[1]
				if k == "elmo" then
					q("Head", 1.5, 0.45, 1.5, 0, 0.55, 0, cor)
					q("Head", 1.5, 0.9, 0.2, 0, 0.2, 0.7, cor)
					q("Head", 0.2, 0.5, 0.2, 0, 0.3, -0.75, cor)
				elseif k == "peito" then
					q("Torso", 2.16, 1.3, 1.24, 0, 0.36, 0, cor)
					q("Torso", 0.3, 1.1, 1.34, 0, 0.36, 0, 0xd8a83a)
				elseif k == "braco" then
					q("Right Arm", 1.2, 0.8, 1.2, 0, -0.35, 0, cor)
					q("Left Arm", 1.2, 0.8, 1.2, 0, -0.35, 0, cor)
				elseif k == "perna" then
					q("Right Leg", 1.14, 0.9, 1.2, 0, 0.2, 0, cor)
					q("Left Leg", 1.14, 0.9, 1.2, 0, 0.2, 0, cor)
				else
					q("Right Leg", 1.2, 0.6, 1.36, 0, -0.72, -0.08, cor)
					q("Left Leg", 1.2, 0.6, 1.36, 0, -0.72, -0.08, cor)
				end
			end
		end
	end
	local function precoForja(p, o): number
		return math.floor(o * (p.raca == "anao" and 0.5 or 1))
	end
	-- a forja só funciona perto de um ferreiro; o anão leva a oficina com ele
	local fornos = {}
	for _, q in Mapa.moradores() do
		if q[2] == "ferreiro" then
			table.insert(fornos, Mapa.ponto(q[1], q[5]))
		end
	end
	local function semForja(pl, p): string?
		if p.raca == "anao" then
			return nil
		end
		local _, r = corpo(pl)
		for _, f in fornos do
			if r and (f - r.Position).Magnitude < 34 then
				return nil
			end
		end
		return "Vá até um ferreiro para forjar e consertar"
	end
	local function falta(p, custo, o): string?
		local L = {}
		for k, n in custo do
			if (p.mats[k] or 0) < n then
				table.insert(L, (n - (p.mats[k] or 0)) .. " " .. Dados.MAT[k][2])
			end
		end
		if p.moedas < o then
			table.insert(L, (o - p.moedas) .. " moedas")
		end
		return #L > 0 and "Falta " .. table.concat(L, ", ") or nil
	end
	local function paga(p, custo, o)
		for k, n in custo do
			p.mats[k] -= n
		end
		p.moedas -= o
	end
	-- peça de armadura: forja, veste, tira ou conserta
	function pedidos.peca(pl, p, i, m, faz)
		local t, mt = type(i) == "number" and Dados.PECAS[i], type(m) == "number" and Dados.METAIS[m]
		if not t or not mt or not p.classe then
			return false
		end
		local k = t[1] .. m
		local o = precoForja(p, mt.o[i])
		if faz == "conserta" and p.pecas[k] and p.pecas[k] < mt.d then
			local v = math.max(2, math.floor(o * 0.4 * (1 - p.pecas[k] / mt.d) + 0.5))
			local lon = semForja(pl, p)
			if lon or p.moedas < v then
				return false, lon or "Faltam " .. (v - p.moedas) .. " moedas"
			end
			p.moedas -= v
			p.pecas[k] = mt.d
		elseif not p.pecas[k] then
			local f = semForja(pl, p) or falta(p, mt.c[i], o)
			if f then
				return false, f
			end
			paga(p, mt.c[i], o)
			p.pecas[k] = mt.d
			p.uso[t[1]] = m
			S.honra(pl, p, 1)
		elseif p.uso[t[1]] == m then
			p.uso[t[1]] = nil
		else
			p.uso[t[1]] = m
		end
		S.vestePecas(pl)
		estado(pl)
		task.spawn(S.salva, pl)
		return true
	end
	function S.compraAna(pl, p, id, a)
		if p.armas[id] then
			return nil
		end
		return semForja(pl, p) or falta(p, a.c, precoForja(p, a.o)), function()
			paga(p, a.c, precoForja(p, a.o))
		end
	end
	function pedidos.afia(pl, p, id)
		local a = type(id) == "string" and Dados.ARMAS[id]
		if not a or not a.dur or not p.armas[id] then
			return false
		end
		local v = math.max(2, math.floor(precoForja(p, a.o) * 0.4 * math.min(1, (p.gasta[id] or 0) / a.dur)))
		local lon = semForja(pl, p)
		if lon or p.moedas < v then
			return false, lon or "Faltam " .. (v - p.moedas) .. " moedas"
		end
		p.moedas -= v
		p.gasta[id] = 0
		estado(pl)
		return true, a.n .. ": como nova!"
	end

	-- ===================== PORTAL DAS DEZ FASES E TORRES =====================
	local vagasSala = {}
	local function constroi(sl)
		local f = Instance.new("Folder")
		f.Name = "Sala" .. sl.n
		local t = sl.f.t
		if type(t) == "number" then
			t = Dados.TEMAS[t]
		end
		local o = sl.pos
		peca(f, V3(104, 6, 104), CF(o + V3(0, -3, 0)), t[1], t[4], "c")
		peca(f, V3(30, 0.4, 30), CF(o + V3(0, 0.05, 0)), t[2], t[4], "c", true)
		for i = 0, 23 do
			local a = i * math.pi / 12
			local cf = CF(o + V3(math.cos(a) * 51, 0, math.sin(a) * 51)) * CFrame.Angles(0, -a + math.pi / 2, 0)
			peca(f, V3(14, 34, 4), cf * CF(0, 14, 0), t[2], t[4])
			if i % 3 == 0 then
				peca(f, V3(3.4, 26, 3.4), cf * CF(0, 12, -5), t[1], t[4], "c")
				local l = peca(f, V3(1.6, 2.2, 1.6), cf * CF(0, 11, -7.4), t[3], "Neon", nil, true)
				local g = Instance.new("PointLight")
				g.Color = hx(t[3])
				g.Range = 44
				g.Brightness = 2.2
				g.Parent = l
			end
		end
		for i = 0, 7 do
			local a = i * math.pi / 4 + 0.39
			peca(f, V3(1, 0.5, 60), CF(o + V3(0, 33, 0)) * CFrame.Angles(0, a, 0) * CF(0, 0, 24), t[2], t[4])
		end
		-- enfeites: entulho, estandartes, caixotes e braseiros
		for i = 0, 7 do
			local a = i * math.pi / 4 + 0.2
			local cf = CF(o + V3(math.cos(a) * 45, 0, math.sin(a) * 45)) * CFrame.Angles(0, -a + math.pi / 2, 0)
			if i % 2 == 0 then
				peca(f, V3(5, 3.4, 4), cf * CF(0, 1, 0) * CFrame.Angles(0.2, i, 0.15), t[2], t[4])
				peca(f, V3(2.6, 2.2, 3), cf * CF(4, 0.8, -1) * CFrame.Angles(0.1, i * 2, -0.3), t[1], t[4])
			else
				peca(f, V3(3, 3, 3), cf * CF(2, 1.5, 1) * CFrame.Angles(0, 0.4, 0), 0x6a4628, "WoodPlanks")
				peca(f, V3(3, 0.8, 3), cf * CF(-3, 2, 0), 0x3a3a40, "Metal", "c")
				local b = peca(f, V3(1.6, 1.8, 1.6), cf * CF(-3, 3, 0), t[3], "Neon", nil, true)
				local fo = Instance.new("Fire")
				fo.Size = 4
				fo.Heat = 6
				fo.Parent = b
			end
			peca(f, V3(5, 12, 0.3), cf * CF(0, 19, 3.6), i % 2 == 0 and t[3] or 0x5a1a24, "Fabric", nil, true)
		end
		peca(f, V3(108, 2, 108), CF(o + V3(0, 36, 0)), t[1], t[4], "c")
		f.Parent = fSala
		return f
	end
	S.constroi, S.peca, S.vagasSala, S.fSala, S.fCoisa = constroi, peca, vagasSala, fSala, fCoisa
	local function dentro(sl)
		local L = {}
		for pl in sl.gente do
			local p = P[pl]
			local c, r = corpo(pl)
			if p and p.sala == sl and c and r then
				table.insert(L, pl)
			end
		end
		return L
	end
	local function volta(pl)
		local p = P[pl]
		local sl = p and p.sala
		if not sl then
			return
		end
		p.sala = nil
		sl.gente[pl] = nil
		local c = corpo(pl)
		if c then
			c:SetAttribute("Sala", nil)
			S.teleporta(pl, c, sl.saida)
		end
	end
	local function desmancha(sl)
		sl.fim = true
		for pl in table.clone(sl.gente) do
			volta(pl)
		end
		for _, v in sl.mobs do
			S.tiraMob(v)
		end
		sl.pasta:Destroy()
		vagasSala[sl.n] = nil
	end
	S.dentro, S.volta, S.desmancha = dentro, volta, desmancha
	local function solta(sl, L)
		local n = 0
		local tot = 0
		for _, q in L do
			tot += q[2]
		end
		for _, q in L do
			for _ = 1, q[2] do
				n += 1
				local a = n / tot * 6.28 + 0.4
				local tp = Dados.ABREV[q[1]]
				local d = table.clone(Dados.BICHOS[tp])
				d.d *= sl.forca
				d.m = math.floor(d.m * 0.6)
				local v = { reino = 1, pos = sl.pos + V3(math.cos(a) * 30, 0, math.sin(a) * 30), tp = tp, def = d, mult = 10 * sl.vida, t = 0, sala = sl }
				table.insert(sl.mobs, v)
				sl.vivos += 1
				S.cria(v)
			end
		end
	end
	local function corre(sl)
		task.wait(2)
		local f = sl.f
		for i, onda in f.o do
			if sl.fim then
				return
			end
			for _, pl in dentro(sl) do
				aviso(pl, "Onda " .. i .. " de " .. (#f.o + ((f.b or f.guarda) and 1 or 0)), "chefe")
			end
			solta(sl, onda)
			while sl.vivos > 0 and not sl.fim do
				task.wait(0.3)
			end
			task.wait(1.2)
		end
		if sl.fim then
			return
		end
		if f.b or f.guarda then
			local d
			if f.guarda and not Dados.TORRES[f.guarda].top then
				d = table.clone(Dados.REINOS[f.guarda].chefe)
				d.hp *= 1.15
			else
				d = table.clone(Dados.CHEFES[f.b or Dados.TORRES[f.guarda].top])
				d.hp = f.hp or 460
			end
			d.id = nil
			d.xp, d.m = math.floor(d.hp * 1.6), math.floor(d.hp * 0.4)
			local v = { reino = 1, pos = sl.pos + V3(0, 0, -22), chefe = d, mult = 14, t = 0, sala = sl }
			table.insert(sl.mobs, v)
			sl.vivos += 1
			S.cria(v)
			for _, pl in dentro(sl) do
				aviso(pl, d.n, "chefe")
			end
			while sl.vivos > 0 and not sl.fim do
				task.wait(0.3)
			end
		end
		if sl.fim then
			return
		end
		sl.venceu = true
		for _, pl in dentro(sl) do
			local p = P[pl]
			local novo
			local premio
			if sl.torre then
				local k = "t" .. sl.torre
				novo = (p.torres[k] or 0) < sl.i
				p.torres[k] = math.max(p.torres[k] or 0, sl.i)
				S.aoVencerTorre(pl, p, sl.torre, sl.i)
				premio = 12 + sl.i * 5 + Dados.TORRES[sl.torre].nv * 2
				if sl.i == Dados.ANDARES and novo then
					premio += 400
					S.honra(pl, p, 20)
					aviso(pl, "🌟 " .. Dados.TORRES[sl.torre].n .. " vencida! Um feixe de luz subiu até a Bruxa", "lembra")
				end
			else
				novo = p.fases < sl.i
				p.fases = math.max(p.fases, sl.i)
				premio = 20 + sl.i * 15
			end
			premio = novo and premio or math.floor(premio * 0.3)
			p.moedas += premio
			S.ganhaXp(pl, 20 + sl.i * 12)
			estado(pl)
			task.spawn(S.salva, pl)
			S.evAbre:FireClient(pl, "venceu", sl.nome, { sl.torre or 0, sl.i, premio, sl.i < (sl.torre and Dados.ANDARES or 10) and 1 or 0 })
		end
		local lim = agora() + 90
		while not sl.fim and agora() < lim and #dentro(sl) > 0 do
			task.wait(0.5)
		end
		if not sl.fim then
			desmancha(sl)
		end
	end
	-- torre = número do reino, ou 0 para o Portal das Dez Fases
	function pedidos.entra(pl, p, torre, i)
		if type(torre) ~= "number" or type(i) ~= "number" or i ~= math.floor(i) or i < 1 or not p.classe then
			return false
		end
		local c, r = corpo(pl)
		if not c or not r then
			return false
		end
		local T = torre ~= 0 and Dados.TORRES[torre] or nil
		if torre ~= 0 and not T or i > (T and Dados.ANDARES or 10) then
			return false
		end
		if i > (T and (p.torres["t" .. torre] or 0) or p.fases) + 1 then
			return false, "Vença a anterior primeiro"
		end
		if T and S.torreFechada(p, torre) then
			return false, "A torre está em ruínas. Fale com o Mestre Prumo"
		end
		local antes = p.sala
		if antes and not antes.venceu then
			return false
		end
		local porta = T and Mapa.TORRE(torre) or CF(Mapa.DEZ)
		if not antes and ((porta.Position - r.Position) * V3(1, 0, 1)).Magnitude > 34 then
			return false, "Chegue perto da entrada"
		end
		local n = 1
		while vagasSala[n] do
			n += 1
		end
		if n > 10 then
			return false, "Todas as salas estão cheias. Tente daqui a pouco"
		end
		local f = T and Dados.andar(torre, i) or Dados.FASES[i]
		local nv = T and f.nv or i * 2.4
		local sl: any = { n = n, f = f, i = i, torre = T and torre or nil, nome = T and (T.n .. ", andar " .. i) or f.n, pos = V3(4200 + n * 260, 700, 0), gente = {}, mobs = {}, vivos = 0, vida = 1 + nv * 0.1, forca = 1 + nv * 0.035, saida = porta * CF(0, 4, T and -15 or 14) }
		vagasSala[n] = sl
		sl.pasta = constroi(sl)
		-- quem está perto entra junto
		local grupo = {}
		if antes then
			for q in antes.gente do
				table.insert(grupo, q)
			end
		else
			for _, q in S.perto(r.Position, 26) do
				if not P[q.pl].sala then
					table.insert(grupo, q.pl)
				end
			end
		end
		for k, q in grupo do
			local pq = P[q]
			local cq = corpo(q)
			if cq then
				if pq.montado then
					S.desmonta(q)
				end
				pq.sala = sl
				sl.gente[q] = true
				S.teleporta(q, cq, CF(sl.pos + V3((k - 1) * 4 - 4, 4, 34)))
				cq:SetAttribute("Sala", type(f.t) == "number" and f.t or 1)
				aviso(q, sl.nome, "chefe")
			end
		end
		if antes then
			antes.gente = {}
			desmancha(antes)
		end
		task.spawn(corre, sl)
		return true
	end
	function pedidos.saiSala(pl, p)
		if not p.sala then
			return false
		end
		volta(pl)
		return true
	end
	acoes.sai = function(pl, p)
		volta(pl)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			for _, sl in table.clone(vagasSala) do
				if not sl.fim then
					for pl in table.clone(sl.gente) do
						local _, r = corpo(pl)
						if not P[pl] then
							sl.gente[pl] = nil
						elseif not r then
							P[pl].sala = nil
							sl.gente[pl] = nil
						elseif (r.Position - sl.pos).Magnitude > (sl.raio or 120) then
							S.teleporta(pl, pl.Character, sl.volta or CF(sl.pos + V3(0, 4, 34)))
						end
					end
					if next(sl.gente) == nil then
						desmancha(sl)
					end
				end
			end
		end
	end)
	-- portas
	local function porta(cf: CFrame, titulo, acao, fn)
		local q = peca(fCoisa, V3(2, 2, 2), cf, 0xffffff, "Neon", nil, true)
		q.Transparency = 1
		local pp = Instance.new("ProximityPrompt")
		pp.ActionText = acao
		pp.ObjectText = titulo
		pp.MaxActivationDistance = 14
		pp.RequiresLineOfSight = false
		pp.KeyboardKeyCode = Enum.KeyCode.G
		pp.GamepadKeyCode = Enum.KeyCode.ButtonB
		pp.Parent = q
		pp.Triggered:Connect(fn)
	end
	S.porta = porta
	for k, t in Dados.TORRES do
		porta(Mapa.TORRE(k) * CF(0, 5, -13), t.n, "Subir", function(pl)
			if P[pl] and P[pl].classe and S.torreFechada(P[pl], k) then
				aviso(pl, "A torre está em ruínas. Fale com o Mestre Prumo")
				return
			end
			S.evAbre:FireClient(pl, "torre", t.n, { k })
		end)
	end
	porta(CF(Mapa.DEZ + V3(0, 5, 0)), "Portal das Dez Fases", "Entrar", function(pl)
		S.evAbre:FireClient(pl, "torre", "Portal das Dez Fases", { 0 })
	end)

	-- ===================== COISAS NO CHÃO E PEDIDOS =====================
	local achados = {}
	for k, q in Dados.PEDIDOS do
		for i = 1, 9 do
			local pos = Mapa.ponto(k, Mapa.L[k].solto[i])
			local g = peca(fCoisa, V3(1.5, 1.5, 1.5), CF(pos) * CFrame.Angles(0.8, i, 0.6), q.cor, "Neon", nil, true)
			g.Name = "Achado"
			table.insert(achados, { p = g, k = k, pos = pos, t = 0 })
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.35)
			local t = agora()
			for _, pl in Players:GetPlayers() do
				local p = P[pl]
				local _, r = corpo(pl)
				if p and p.classe and r then
					for _, a in achados do
						if t > a.t and (a.pos - r.Position).Magnitude < 7 then
							a.t = t + 150
							a.p.Transparency = 1
							task.delay(150, function()
								a.p.Transparency = 0
							end)
							local q = Dados.PEDIDOS[a.k]
							p.mats[q.m] = (p.mats[q.m] or 0) + 1
							aviso(pl, "+1 " .. q.ic .. " " .. q.n, "moeda")
							efeito(a.pos, "pega", { cor = q.cor })
						end
					end
				end
			end
		end
	end)
	function S.pedido(pl, k: number, papel: string, nome: string)
		local p, q = P[pl], Dados.PEDIDOS[k]
		if papel == "compra" then
			local n = p.mats[q.m] or 0
			if n == 0 then
				S.evAbre:FireClient(pl, "fala", nome, q.h)
			else
				p.mats[q.m] = 0
				p.moedas += n * q.pr
				estado(pl)
				S.evAbre:FireClient(pl, "fala", nome, { q.ic .. " " .. q.n .. "! Você trouxe *" .. n .. "*. Tome *" .. n * q.pr .. " moedas*.", q.s })
			end
			return
		end
		local id = "r" .. k
		local e = p.ped[id]
		if e == nil then
			p.ped[id] = 0
			S.evAbre:FireClient(pl, "fala", nome, q.qh)
			aviso(pl, q.qn .. ": derrote " .. q.q, "normal")
		elseif e == -1 then
			S.evAbre:FireClient(pl, "fala", nome, q.qz)
		elseif e >= q.q then
			p.ped[id] = -1
			p.moedas += q.mo
			S.honra(pl, p, 5)
			S.ganhaXp(pl, q.xp)
			S.evAbre:FireClient(pl, "fala", nome, q.qf)
			aviso(pl, "Pedido completo! +" .. q.mo .. " moedas", "bom")
			task.spawn(S.salva, pl)
		else
			S.evAbre:FireClient(pl, "fala", nome, { q.qd[1], "Faltam *" .. (q.q - e) .. "*." })
		end
		estado(pl)
	end

	-- ===================== AMIGOS E DONO DO JOGO =====================
	function pedidos.junto(pl, p, quem)
		local c = corpo(pl)
		if not c or p.sala then
			return false, "Saia daqui primeiro"
		end
		local L = {}
		for _, o in Players:GetPlayers() do
			if o ~= pl and P[o] and P[o].classe and not P[o].sala and corpo(o) and (type(quem) ~= "string" or o.Name == quem) then
				table.insert(L, o)
			end
		end
		if #L == 0 then
			return false, "Nenhum amigo para ir junto agora"
		end
		p.juntoN = (p.juntoN or 0) % #L + 1
		local _, r = corpo(L[p.juntoN])
		S.teleporta(pl, c, r.CFrame * CF(4, 1, 3))
		return true, "Você foi junto com " .. L[p.juntoN].DisplayName
	end
	local function dono(pl): boolean
		local ok, r = pcall(function()
			return game.CreatorId == pl.UserId and game.CreatorId > 0 or game:GetService("RunService"):IsStudio()
		end)
		return ok and r == true
	end
	S.dono = dono
	function pedidos.dono(pl, p, faz, v)
		if not dono(pl) or not p.classe then
			return false
		end
		local c, r, h = corpo(pl)
		if not c or not r or not h then
			return false
		end
		if faz == "moedas" then
			p.moedas += 1000
		elseif faz == "maestria" then
			S.ganhaXp(pl, Dados.treino(p.maestria) - p.xp)
		elseif faz == "mats" then
			for _, k in Dados.ORDEM_MAT do
				p.mats[k] = (p.mats[k] or 0) + 20
			end
		elseif faz == "vida" then
			h.Health, p.mana = h.MaxHealth, S.manaMax(p)
			p.cd, p.maxProx = {}, 0
			S.evAviso:FireClient(pl, "", "zera")
		elseif faz == "torres" then
			p.fases = 9
			for k in Dados.TORRES do
				p.torres["t" .. k] = 14
			end
		elseif faz == "hora" then
			S.hora((S.hora() + 6) % 24)
		elseif faz == "ir" and type(v) == "number" and Dados.REINOS[v] then
			S.teleporta(pl, c, CF(Mapa.chaoEm(v, Mapa.L[v].portal + V3(0, 0, 13)) + V3(0, 5, 0)))
		elseif faz == "chefe" and type(v) == "number" and Dados.REINOS[v] then
			S.teleporta(pl, c, CF(Mapa.loc(v, "arena") + V3(0, 5, 24)))
		elseif faz == "raca" and Dados.RACAS[v] then
			p.raca, p.maxAte = v, 0
			S.aplicaCorpo(pl)
		elseif faz == "classe" and Dados.CLASSES[v] then
			p.classe, p.esp = v, nil
			p.armas[Dados.CLASSES[v].arma] = true
			p.arma = Dados.CLASSES[v].arma
			S.aplicaCorpo(pl)
		else
			return false
		end
		estado(pl)
		return true
	end
	-- limpa tudo quando alguém morre ou sai
	function S.zera(pl)
		local p = P[pl]
		if p then
			p.montado, p.defende, p.agacha, p.maxAte, p.oculto, p.forma, p.instinto, p.lamina = nil, false, false, 0, 0, 0, 0, 0
			if p.sala then
				p.sala.gente[pl] = nil
				p.sala = nil
			end
		end
		for i = #ali, 1, -1 do
			if ali[i].pl == pl then
				tiraAli(ali[i])
			end
		end
	end
end
