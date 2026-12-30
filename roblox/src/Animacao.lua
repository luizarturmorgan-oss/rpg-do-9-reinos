-- Animação dos bonecos e dos bichos, calculada na tela de cada jogador
local Animacao = {}
local CF, A = CFrame.new, CFrame.Angles
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp
local vivos: { [Model]: any } = {}

local function liga(m: Model)
	if vivos[m] then
		return
	end
	local e = { j = {}, asa = {}, capa = {}, t = math.random() * 6, passo = 0, golpe = m:GetAttribute("Golpe") or 0, ini = -9, dur = 0.5, mov = "dir", pose = {}, fer = m:GetAttribute("Ferido") or 0, ferT = -9, morto = nil }
	local function ve(x)
		if x:IsA("Trail") and x.Name == "Rastro" then
			e.rastro = x
		end
		if x:IsA("Motor6D") then
			e.j[x.Name == "Punho" and (x.Parent and x.Parent.Name or "Cabo") or x.Name] = x
		elseif x:IsA("Weld") and x.Parent then
			if x.Parent.Name == "Capa" then
				table.insert(e.capa, { w = x, c = x.C0 })
			elseif x.Parent.Name == "AsaD" or x.Parent.Name == "AsaE" then
				table.insert(e.asa, { w = x, c = x.C0, l = x.Parent.Name == "AsaD" and 1 or -1 })
			end
		end
	end
	for _, x in m:GetDescendants() do
		ve(x)
	end
	e.c1 = m.DescendantAdded:Connect(function(x)
		-- o nome da peça pode chegar um instante depois
		task.defer(ve, x)
	end)
	e.c2 = m.DescendantRemoving:Connect(function(x)
		if e.rastro == x then
			e.rastro = nil
		end
		for k, j in e.j do
			if j == x then
				e.j[k] = nil
			end
		end
		for _, L in { e.capa, e.asa } do
			for i = #L, 1, -1 do
				if L[i].w == x then
					table.remove(L, i)
				end
			end
		end
	end)
	vivos[m] = e
end
local function desliga(m: Model)
	local e = vivos[m]
	if e then
		e.c1:Disconnect()
		e.c2:Disconnect()
		vivos[m] = nil
	end
end
Animacao.liga, Animacao.desliga = liga, desliga

-- curva do golpe: prepara, estoura e volta
local function curva(t)
	if t < 0.38 then
		local k = t / 0.38
		return -(1 - (1 - k) ^ 2), 0
	elseif t < 0.58 then
		local k = (t - 0.38) / 0.2
		return -1 + 2 * (1 - (1 - k) ^ 3), 1
	end
	local k = (t - 0.58) / 0.42
	return 1 - k * k * (3 - 2 * k), 0
end

-- devolve as juntas de um golpe. Braço: X positivo levanta para a frente
local GOLPE: any = {}
GOLPE.dir = function(t)
	local c = curva(t)
	-- braço estendido varre da direita para a esquerda
	return { corpo = A(0, rad(38 * c), 0), bd = A(0, rad(62 * c), 0) * A(rad(84), 0, 0), be = A(rad(16), 0, rad(-26)), punho = A(rad(-74), 0, rad(10 * c)) }
end
GOLPE.esq = function(t)
	local c = curva(t)
	return { corpo = A(0, rad(-38 * c), 0), bd = A(0, rad(-58 * c), 0) * A(rad(84), 0, 0), be = A(rad(10), 0, rad(-20)), punho = A(rad(-74), 0, rad(-10 * c)) }
end
GOLPE.cima = function(t)
	local c = curva(t)
	return { corpo = A(rad(-16 * c), 0, 0), bd = A(rad(c < 0 and 70 - c * 105 or 70 - c * 40), 0, rad(-8)), be = A(rad(c < 0 and 60 - c * 95 or 60 - c * 40), 0, rad(16)), punho = A(rad(c < 0 and -c * 34 or -c * 26), 0, 0), agacha = c > 0 and 0.35 * c or 0 }
end
GOLPE.fura = function(t)
	local c = curva(t)
	return { corpo = A(rad(-6 * c), rad(c < 0 and 32 * c or 30 * c), 0), bd = A(rad(c < 0 and 42 or 42 + 48 * c), 0, 0), be = A(rad(24), 0, rad(-18)), punho = A(rad(c < 0 and -42 or -42 - 48 * c), 0, 0), frente = c > 0 and 0.5 * c or 0.15 * c }
end
GOLPE.gira = function(t)
	local k = clamp((t - 0.15) / 0.65, 0, 1)
	return { corpo = A(0, rad(360 * k * k * (3 - 2 * k)), 0), bd = A(rad(12), 0, rad(82)), be = A(rad(6), 0, rad(-70)), punho = A(0, 0, 0), agacha = 0.25 * sin(k * math.pi) }
end
GOLPE.moinho = function(t)
	return { corpo = A(0, rad(18 * sin(t * 6.28)), 0), bd = A(rad(78), 0, rad(-10)), be = A(rad(40), 0, rad(-10)), punho = A(rad(-720 * t), 0, 0) }
end
GOLPE.cruz = function(t)
	local c = curva(t)
	return { corpo = A(rad(-10 * c), 0, 0), bd = A(0, rad(48 * c), 0) * A(rad(92), 0, 0), be = A(0, rad(-48 * c), 0) * A(rad(92), 0, 0) }
end
GOLPE.magia = function(t)
	local c = curva(t)
	return { corpo = A(rad(-8 * c), 0, 0), bd = A(rad(c < 0 and 60 - c * 70 or 60 + c * 34), 0, 0), be = A(rad(c < 0 and 40 - c * 60 or 40 + c * 50), 0, rad(10)), punho = A(rad(c < 0 and 10 + 55 * c or 10 - 34 * c), 0, 0) }
end
GOLPE.arco = function(t)
	local k = t < 0.36 and t / 0.36 or math.max(0, 1 - (t - 0.36) / 0.12)
	return { corpo = A(0, rad(-46), 0), be = A(0, rad(46), 0) * A(rad(90), 0, 0), bd = A(0, rad(46 - 34 * k), 0) * A(rad(92), 0, 0), punho = A(0, 0, 0) }
end
GOLPE.ombro = function(t)
	local k = sin(clamp(t, 0, 1) * math.pi)
	return { corpo = A(rad(-28 * k), rad(-40 * k), 0), bd = A(rad(-30 * k), 0, rad(14)), be = A(rad(80 * k), 0, rad(-10)) }
end
GOLPE.sopro = function(t)
	local c = curva(t)
	return { corpo = A(rad(-14 * c), 0, 0), cab = A(rad(c < 0 and -c * 24 or -10), 0, 0), bd = A(rad(-24), 0, rad(24)), be = A(rad(-24), 0, rad(-24)) }
end
GOLPE.rola = function(t)
	return { corpo = A(rad(-360 * clamp(t * 1.15, 0, 1)), 0, 0), bd = A(rad(110), 0, 0), be = A(rad(110), 0, 0), pd = A(rad(80), 0, 0), pe = A(rad(80), 0, 0), agacha = -1.9 * sin(clamp(t * 1.1, 0, 1) * math.pi) }
end
-- mãos: direto, cruzado, gancho e chute
GOLPE.soco = function(t)
	local c = curva(t)
	return { corpo = A(rad(-5 * c), rad(26 * c), 0), bd = A(rad(c < 0 and 60 + 20 * c or 60 + 32 * c), 0, rad(-4)), be = A(rad(72), 0, rad(16)), frente = c > 0 and 0.35 * c or 0, agacha = 0.12 }
end
GOLPE.cruzado = function(t)
	local c = curva(t)
	return { corpo = A(rad(-5 * c), rad(-34 * c), 0), be = A(0, rad(c < 0 and 40 * -c or -44 * c), 0) * A(rad(88), 0, 0), bd = A(rad(72), 0, rad(-16)), frente = c > 0 and 0.3 * c or 0, agacha = 0.15 }
end
GOLPE.gancho = function(t)
	local c = curva(t)
	return { corpo = A(rad(c < 0 and 10 * c or 12 * c), rad(20 * c), 0), bd = A(rad(c < 0 and 60 + 80 * c or 60 + 88 * c), 0, rad(-14)), be = A(rad(66), 0, rad(18)), agacha = c < 0 and -0.5 * c or -0.25 * c }
end
GOLPE.chute = function(t)
	local c = curva(t)
	return { corpo = A(rad(14 * math.max(0, c)), rad(-18 * c), 0), bd = A(rad(40), 0, rad(24)), be = A(rad(62), 0, rad(-26)), pd = A(rad(c < 0 and 34 * c or 96 * c), 0, 0), pe = A(rad(-8 * math.max(0, c)), 0, 0) }
end
Animacao.GOLPE = GOLPE
-- como cada arma é carregada quando ninguém está brigando
local PORTE: any = { lanca = 80, alabarda = 76, foice = 76, machadao = 118, marreta = 118, colossal = 122, cajado = 84, gemeas = 30, garras = -90, katana = -12 }
local function porte(id: string): number
	local k = id:gsub("%d$", "")
	return PORTE[k] or 10
end

local function humano(m, e, agora, dt, vel, noAr, nada)
	local s = m:GetAttribute("Esc") or 1
	local arma = m:GetAttribute("Arma") or ""
	local anda = clamp(vel / (14 * s), 0, 1.4)
	e.passo += dt * (vel / s) * 0.62
	local p, b = sin(e.passo), sin(agora * 1.8 + e.t)
	local amp = 46 * math.min(anda, 1.15)
	local corre = clamp((vel / s - 17) / 9, 0, 1)
	local R: any = {
		corpo = A(rad(-5 * math.min(anda, 1) - 9 * corre), rad(p * 5 * anda), 0),
		cab = A(rad(b * 1.4 + 4 * math.min(anda, 1)), rad(-p * 4 * anda), 0),
		bd = A(rad(-p * amp * 0.85 + b * 2.4 + 6), 0, rad(3 + b * 1.4)),
		be = A(rad(p * amp * 0.85 + b * 2.4), 0, rad(-3 - b * 1.4)),
		pd = A(rad(p * amp), 0, 0),
		pe = A(rad(-p * amp), 0, 0),
		punho = A(rad(porte(arma)), 0, 0),
		agacha = -math.abs(cos(e.passo)) * 0.14 * anda + (anda < 0.05 and 0.02 * b or 0),
		frente = 0,
	}
	if noAr then
		R.bd, R.be = A(rad(150), 0, rad(16)), A(rad(150), 0, rad(-16))
		R.pd, R.pe = A(rad(26), 0, 0), A(rad(-16), 0, 0)
	elseif nada then
		local n = agora * 5
		R.corpo = A(rad(-62), 0, 0)
		R.cab = A(rad(44), 0, 0)
		R.bd, R.be = A(rad(120 + sin(n) * 60), 0, rad(12)), A(rad(120 - sin(n) * 60), 0, rad(-12))
		R.pd, R.pe = A(rad(sin(n * 1.6) * 26), 0, 0), A(rad(-sin(n * 1.6) * 26), 0, 0)
	end
	-- jeito de correr de cada caminho
	local esp, cl = m:GetAttribute("Esp"), m:GetAttribute("Classe")
	if corre > 0.05 and not noAr and not nada then
		if esp == "ninja" or cl == "assassino" then
			local k = esp == "ninja" and 1 or 0.6
			R.corpo = A(rad(-24 * corre * k), rad(p * 3), 0)
			R.cab = A(rad(20 * corre * k), 0, 0)
			R.bd = A(rad(-58 * corre * k), 0, rad(14))
			R.be = A(rad(-58 * corre * k), 0, rad(-14))
		elseif cl == "mago" then
			R.bd = A(rad(24 - p * 18), 0, rad(10))
		elseif cl == "guerreiro" then
			R.corpo *= A(0, 0, rad(p * 3 * corre))
		end
	end
	if m:GetAttribute("Max") == "fera" then
		R.corpo *= A(rad(-16), 0, 0)
		R.bd *= A(rad(22), 0, rad(14))
		R.be *= A(rad(22), 0, rad(-14))
	end
	if m:GetAttribute("Agacha") and not noAr then
		R.corpo *= A(rad(-26), 0, 0)
		R.cab *= A(rad(22), 0, 0)
		R.pd *= A(rad(48), 0, 0)
		R.pe *= A(rad(-30), 0, 0)
		R.agacha += 0.8
	end
	if m:GetAttribute("Montado") then
		R.corpo, R.cab = A(rad(-6 - 6 * math.min(anda, 1)), 0, 0), A(rad(4), 0, 0)
		R.pd, R.pe = A(rad(64), 0, rad(26)), A(rad(64), 0, rad(-26))
		R.bd, R.be = A(rad(48 + p * 6 * anda), 0, rad(-12)), A(rad(48 - p * 6 * anda), 0, rad(12))
		R.agacha = -math.abs(sin(e.passo)) * 0.3 * math.min(anda, 1)
		local gal = math.min(vel / 24, 1.2)
		local j = e.j
		local function pata(n, cf)
			if j[n] then
				j[n].Transform = cf
			end
		end
		pata("CavCorpo", CF(0, math.abs(sin(e.passo)) * 0.3 * gal, 0) * A(rad(sin(e.passo) * 5 * gal), 0, 0))
		pata("CavPescoco", A(rad(sin(e.passo + 0.6) * 9 * gal + b * 3), 0, 0))
		pata("CavRabo", A(rad(14 + 34 * gal), 0, rad(b * 12)))
		for i = 1, 4 do
			pata("CavPata" .. i, A(rad(sin(e.passo + ({ 0, 0.7, 3.1, 3.8 })[i]) * 46 * gal), 0, 0))
		end
	end
	local t = (agora - e.ini) / e.dur
	local mistura = 1
	local r0 = e.rastro
	if r0 then
		r0.Enabled = t > 0.3 and t < 0.75 and e.mov ~= "magia" and e.mov ~= "arco" and e.mov ~= "rola"
	end
	if t >= 0 and t < 1 and GOLPE[e.mov] then
		local g = GOLPE[e.mov](t)
		mistura = clamp((1 - t) / 0.22, 0, 1)
		if t < 0.08 then
			mistura = t / 0.08
		end
		if e.mov == "gira" or e.mov == "rola" then
			mistura = 1
		end
		for k, v in g do
			if typeof(v) == "number" then
				R[k] = (R[k] or 0) * (1 - mistura) + v * mistura
			else
				R[k] = R[k] and R[k]:Lerp(v, mistura) or v
			end
		end
		-- corpo que gira não leva as pernas junto quando está andando
	elseif m:GetAttribute("Defende") then
		R.corpo = A(rad(-8), rad(-28), 0)
		R.cab = A(0, rad(28), 0)
		R.be = A(0, rad(42), 0) * A(rad(86), 0, 0)
		R.bd = A(rad(-18), 0, rad(16))
		R.agacha += 0.25
	elseif m:GetAttribute("Segurando") then
		R.bd, R.punho = A(rad(150), 0, rad(-10)), A(rad(40), 0, 0)
		R.corpo = A(rad(6), rad(-16), 0)
	end
	if arma:sub(1, 6) == "garras" then
		R.punho = A(rad(-90), 0, 0)
	end
	local ft = agora - e.ferT
	if ft < 0.25 then
		R.corpo *= A(rad(14 * sin(ft / 0.25 * math.pi)), 0, 0)
	end
	if e.morto then
		local k = clamp((agora - e.morto) / 0.5, 0, 1)
		R.corpo = A(rad(86 * k * k), 0, 0)
		R.agacha = 2.3 * k * k
		R.bd, R.be = A(rad(60), 0, rad(40 * k)), A(rad(60), 0, rad(-40 * k))
	end
	local j, ps = e.j, e.pose
	-- suaviza a troca de uma pose para outra
	local f = 1 - math.exp(-dt * ((t >= 0 and t < 1) and 34 or 15))
	local function poe(nome, alvo)
		local q = j[nome]
		if q and alvo then
			local v = ps[nome] and ps[nome]:Lerp(alvo, f) or alvo
			if nome == "RootJoint" and (e.mov == "gira" or e.mov == "rola") and t >= 0 and t < 1 then
				v = alvo
			end
			ps[nome] = v
			q.Transform = v
		end
	end
	local baixa = CF(0, -(R.agacha or 0) * s, -(R.frente or 0) * s)
	-- gira em volta do quadril e as pernas compensam a inclinação
	poe("RootJoint", baixa * CF(0, -s, 0) * R.corpo * CF(0, s, 0))
	poe("Neck", R.cab)
	poe("Right Shoulder", R.bd)
	poe("Left Shoulder", R.be)
	poe("Right Hip", R.pd)
	poe("Left Hip", R.pe)
	poe("Cabo", R.punho)
	poe("Cabo2", A(rad(porte(arma)), 0, 0))
	for _, c in e.capa do
		c.w.C0 = CF(0, 0.95 * s, 0.6 * s) * A(rad(4 + b * 2 + 20 * anda + (noAr and 26 or 0) + p * 3 * anda), 0, 0) * CF(0, -0.95 * s, -0.6 * s) * c.c
	end
	for _, c in e.asa do
		c.w.C0 = CF(0, 0.5 * s, 0.6 * s) * A(0, rad(-c.l * ((noAr and sin(agora * 14) * 30 or b * 7) + 4)), 0) * CF(0, -0.5 * s, -0.6 * s) * c.c
	end
end

local function bicho(m, e, agora, dt, vel)
	local r, s, j = m:GetAttribute("Rig"), m:GetAttribute("Esc") or 1, e.j
	local anda = clamp(vel / 10, 0, 1.3)
	e.passo += dt * (vel / s) * 0.8
	local p, b = sin(e.passo), sin(agora * 2 + e.t)
	local t = (agora - e.ini) / e.dur
	local c = 0
	if t >= 0 and t < 1 then
		c = curva(t)
	end
	local function poe(n, cf)
		if j[n] then
			j[n].Transform = cf
		end
	end
	local fr = -c * 0.9 * s
	local tomba = CF()
	if e.morto then
		local k = clamp((agora - e.morto) / 0.6, 0, 1)
		tomba = CF(0, -0.7 * s * k, 0) * A(0, 0, rad(88 * k * k))
	end
	if r == "slime" or r == "cogu" then
		local q = math.abs(sin(e.passo * 0.8)) * anda
		poe("Corpo", tomba * CF(0, (q * 1.1 + (c > 0 and c * 1.4 or 0)) * s, fr) * A(rad(-10 * c), 0, rad(b * 3)))
	elseif r == "quad" then
		poe("Corpo", tomba * CF(0, (b * 0.04 + math.abs(p) * 0.14 * anda) * s, fr) * A(rad(c * -12), 0, 0))
		poe("Cabeca", A(rad(-c * 30 + b * 3), rad(sin(agora * 0.7 + e.t) * 14 * (1 - math.min(anda, 1))), 0))
		poe("Rabo", A(rad(10), rad(sin(agora * 5) * 20), 0))
		for i = 1, 4 do
			local f = (i == 1 or i == 4) and p or -p
			poe("Pata" .. i, A(rad(f * 36 * anda + (i < 3 and c < 0 and -c * 30 or 0)), 0, 0))
		end
		poe("AsaD", A(0, 0, rad(18 + sin(agora * 4) * 22)))
		poe("AsaE", A(0, 0, rad(-18 - sin(agora * 4) * 22)))
	elseif r == "aranha" then
		poe("Corpo", tomba * CF(0, (b * 0.06 + math.max(0, -c) * 0.4) * s, fr) * A(rad(-c * 14), 0, 0))
		for i = 1, 8 do
			local f = sin(e.passo * 1.6 + i * 2.2)
			poe("Pata" .. i, A(0, rad(f * 20 * anda), rad((i < 5 and 1 or -1) * math.max(0, cos(e.passo * 1.6 + i * 2.2)) * 14 * anda)))
		end
		poe("GarraD", A(0, rad(-c * 34), 0))
		poe("GarraE", A(0, rad(c * 34), 0))
	elseif r == "cobra" then
		for i = 1, 6 do
			poe("Seg" .. i, A(0, rad(sin(agora * 3.4 - i * 0.9) * (14 + 10 * anda)), 0))
		end
		poe("Corpo", tomba * CF(0, 0, fr) * A(rad(-c * 34 + b * 3), rad(b * 6), 0))
		poe("Cabeca", A(rad(c * 18), 0, 0))
	elseif r == "golem" or r == "ent" then
		poe("Corpo", tomba * CF(0, (b * 0.05 + math.abs(p) * 0.12 * anda) * s, fr * 0.4) * A(rad(-c * 16), rad(p * 6 * anda), 0))
		poe("BracoD", A(rad(c ~= 0 and (c < 0 and 50 - c * 110 or 50 + c * 20) or -p * 30 * anda + b * 4), 0, 0))
		poe("BracoE", A(rad(c ~= 0 and e.mov == "cima" and (c < 0 and 50 - c * 110 or 50 + c * 20) or p * 30 * anda - b * 4), 0, 0))
		poe("Pata1", A(rad(p * 30 * anda), 0, 0))
		poe("Pata2", A(rad(-p * 30 * anda), 0, 0))
	elseif r == "mimico" then
		poe("Corpo", tomba * CF(0, math.abs(sin(e.passo)) * 0.9 * s, fr) * A(0, rad(p * 10 * anda), 0))
		poe("Cabeca", A(rad(c < 0 and -c * 62 or 6 + math.abs(p) * 34 * anda), 0, 0))
	elseif r == "elem" then
		poe("Corpo", tomba * CF(0, b * 0.3 * s, fr) * A(0, (agora * 4) % 6.283, 0))
	elseif r == "morcego" or r == "medusa" then
		poe("Corpo", tomba * CF(0, b * 0.5 * s, fr) * A(rad(-c * 24 - 10 * anda), 0, 0))
		poe("AsaD", A(0, 0, rad(sin(agora * 17) * 46)))
		poe("AsaE", A(0, 0, rad(-sin(agora * 17) * 46)))
		if r == "medusa" then
			for i = 1, 6 do
				poe("Pata" .. i, A(rad(sin(agora * 3 + i) * 16), 0, rad(cos(agora * 2.6 + i) * 16)))
			end
		end
	elseif r == "dragao" then
		poe("Corpo", tomba * CF(0, (b * 0.12 + math.abs(p) * 0.2 * anda + math.max(0, -c) * 0.9) * s, fr * 0.6) * A(rad(math.max(0, -c) * 13), 0, 0))
		local so = e.mov == "sopro" and t >= 0 and t < 1
		poe("Pescoco", A(rad(so and -26 or -c * 30 + b * 4), rad(sin(agora * 0.8) * 10), 0))
		poe("Cabeca", A(rad(so and -8 or c * 12), 0, 0))
		poe("Queixo", A(rad(so and -34 or -math.abs(c) * 24 - 4), 0, 0))
		local bt = sin(agora * (c ~= 0 and 8 or 2.4)) * (c ~= 0 and 34 or 16)
		poe("AsaD", A(0, 0, rad(24 + bt)))
		poe("AsaE", A(0, 0, rad(-24 - bt)))
		for i = 1, 5 do
			poe("Seg" .. i, A(rad(-2), rad(sin(agora * 1.8 - i * 0.7) * 13), 0))
		end
		for i = 1, 4 do
			poe("Pata" .. i, A(rad(((i == 1 or i == 4) and p or -p) * 28 * anda), 0, 0))
		end
	end
end

-- chamada a cada quadro, antes da física
function Animacao.passo(dt: number, olho: Vector3)
	local agora = os.clock()
	for m, e in vivos do
		local raiz = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart") :: BasePart?
		if raiz and raiz.Parent then
			local g = m:GetAttribute("Golpe") or 0
			if g ~= e.golpe then
				e.golpe, e.ini = g, agora
				e.mov, e.dur = m:GetAttribute("Mov") or "dir", math.max(0.2, m:GetAttribute("Dur") or 0.5)
			end
			local f = m:GetAttribute("Ferido") or 0
			if f ~= e.fer then
				e.fer, e.ferT = f, agora
			end
			if m:GetAttribute("Morto") and not e.morto then
				e.morto = agora
			end
			local d = (raiz.Position - olho).Magnitude
			-- quem está longe mexe menos vezes, para o celular não esquentar
			e.sobra = (e.sobra or 0) + dt
			if d < 90 or (d < 220 and e.sobra > 0.066) or e.sobra > 0.5 then
				local v = raiz.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
				local h = m:FindFirstChildOfClass("Humanoid")
				if m:GetAttribute("Rig") == "humano" then
					local st = h and h:GetState()
					humano(m, e, agora, e.sobra, v.Magnitude, st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping, st == Enum.HumanoidStateType.Swimming)
				else
					bicho(m, e, agora, e.sobra, v.Magnitude)
				end
				e.sobra = 0
			end
		end
	end
end
Animacao.vivos = vivos
return Animacao
