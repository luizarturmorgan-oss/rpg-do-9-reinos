-- Telas novas: técnicas, armadura, mapa, ajuda, torres, cavalos e o painel do dono
local Players = game:GetService("Players")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local U2, UO = UDim2.new, UDim2.fromOffset
local J: any = {}
local CREME = 0xf4ead0

function J.monta(U: any)
	local novo, quadro, texto, botao = U.novo, U.quadro, U.texto, U.botao
	local meio = { TextXAlignment = Enum.TextXAlignment.Center }
	local forte = { Font = Enum.Font.GothamBold }
	local function rola(corpo, y: number?)
		local r = novo("ScrollingFrame", corpo, { Position = UO(0, y or 0), Size = U2(1, 0, 1, -(y or 0)), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIListLayout", r, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		local n = 0
		return r, function(h, cor: number?)
			n += 1
			local q = quadro(r, UO(0, 0), U2(1, -8, 0, h), cor or 0x2a2432, 0, 10)
			q.LayoutOrder = n
			return q
		end, function(t)
			n += 1
			local o = texto(r, t, UO(0, 0), U2(1, -8, 0, 24), 15, 0xffd890, forte)
			o.LayoutOrder = n
		end
	end

	-- ========== técnicas e caminhos ==========
	function J.tecnicas(corpo, jan)
		local _, linha, tit = rola(corpo)
		local e = U.estado()
		tit("Suas técnicas")
		local dom = {}
		for i, id in Dados.tecnicas(e.classe, e.esp) do
			local h = Dados.HAB[id]
			local q = linha(52)
			texto(q, h.ic, UO(4, 0), UO(44, 52), 24, CREME, meio)
			texto(q, h.n .. (U.pc and "   [" .. U.TEC[i] .. "]" or ""), UO(52, 5), U2(1, -150, 0, 18), 14, 0xffe2a0, forte)
			texto(q, h.d or "", UO(52, 22), U2(1, -150, 0, 28), 11, 0xd8ccd8, { TextYAlignment = Enum.TextYAlignment.Top })
			dom[id] = texto(q, "", U2(1, -96, 0, 0), UO(88, 52), 11, 0x9ad8ff, { TextXAlignment = Enum.TextXAlignment.Right })
		end
		tit("Poderes da raça")
		for i, id in Dados.HAB_RACA[e.raca] do
			local h = Dados.HAB[id]
			local q = linha(48)
			texto(q, h.ic, UO(4, 0), UO(44, 48), 24, CREME, meio)
			texto(q, h.n .. (U.pc and "   [" .. (i == 1 and "Z" or "X") .. "]" or ""), UO(52, 5), U2(1, -60, 0, 18), 14, 0xffe2a0, forte)
			texto(q, h.d or "", UO(52, 22), U2(1, -60, 0, 24), 11, 0xd8ccd8, { TextYAlignment = Enum.TextYAlignment.Top })
		end
		local mx = Dados.MAXIMA[e.raca]
		local qm = linha(48, 0x3a2a18)
		texto(qm, mx.ic, UO(4, 0), UO(44, 48), 24, CREME, meio)
		texto(qm, mx.n .. (U.pc and "   [O]" or "") .. (e.maestria < Dados.MAX_MAESTRIA and "   🔒 Maestria " .. Dados.MAX_MAESTRIA or ""), UO(52, 5), U2(1, -60, 0, 18), 14, 0xffc860, forte)
		texto(qm, mx.d, UO(52, 22), U2(1, -60, 0, 24), 11, 0xe8dcc8, { TextYAlignment = Enum.TextYAlignment.Top })
		tit(e.maestria < Dados.ESPEC_MAESTRIA and "Caminhos: abrem na Maestria " .. Dados.ESPEC_MAESTRIA or e.esp and "Caminhos: trocar custa " .. Dados.ESPEC_TROCA .. " moedas" or "Escolha o seu caminho")
		for _, s in Dados.ESPEC[e.classe] do
			local q = linha(58, e.esp == s.id and 0x35502f or nil)
			texto(q, s.ic, UO(4, 0), UO(44, 58), 26, CREME, meio)
			local L = {}
			for _, h in s.hab do
				table.insert(L, Dados.HAB[h].ic .. " " .. Dados.HAB[h].n)
			end
			texto(q, s.n, UO(52, 4), U2(1, -160, 0, 18), 15, 0xffe2a0, forte)
			texto(q, s.b .. ".\n" .. table.concat(L, "  "), UO(52, 22), U2(1, -160, 0, 32), 11, 0xd8ccd8, { TextYAlignment = Enum.TextYAlignment.Top })
			botao(q, e.esp == s.id and "Atual" or "Seguir", U2(1, -98, 0, 11), UO(90, 36), 13, function()
				if U.estado().esp ~= s.id and U.pede("espec", s.id) then
					U.abre("tecnicas")
				end
			end, e.maestria >= Dados.ESPEC_MAESTRIA and 0x9a6a1e or 0x4a4048)
		end
		function jan.atualiza()
			local v = U.estado()
			for id, t in dom do
				t.Text = "Domínio\n" .. math.floor(v.dom[id] or 0) .. "%"
			end
		end
	end

	-- ========== armadura feita pelo ferreiro ==========
	function J.armadura(corpo, jan)
		local tMat = texto(corpo, "", UO(4, 0), U2(1, -8, 0, 22), 13, 0xffd890, forte)
		local _, linha, tit = rola(corpo, 26)
		local L = {}
		local function custo(c, o)
			local s = {}
			for _, k in Dados.ORDEM_MAT do
				if c[k] then
					table.insert(s, Dados.MAT[k][1] .. c[k])
				end
			end
			return table.concat(s, " ") .. " 🪙" .. math.floor(o * (U.estado().raca == "anao" and 0.5 or 1))
		end
		for m, mt in Dados.METAIS do
			tit("Armadura " .. mt.n)
			for i, t in Dados.PECAS do
				local q = linha(44)
				texto(q, t[2], UO(4, 0), UO(40, 44), 22, CREME, meio)
				texto(q, t[3] .. " " .. mt.n, UO(48, 4), U2(1, -250, 0, 18), 14, CREME, forte)
				local d = texto(q, "", UO(48, 22), U2(1, -250, 0, 18), 11, 0xc8bcc8)
				local b1 = botao(q, "", U2(1, -196, 0, 5), UO(104, 34), 11, function()
					U.pede("peca", i, m)
				end, 0x9a6a1e)
				local b2 = botao(q, "🔨 Consertar", U2(1, -88, 0, 5), UO(82, 34), 11, function()
					U.pede("peca", i, m, "conserta")
				end, 0x3a5a7a)
				table.insert(L, function(e)
					local v = e.pecas[t[1] .. m]
					d.Text = "Defesa +" .. mt.def[i] .. "%" .. (v and (v > 0 and "   Resistência " .. v .. "/" .. mt.d or "   💥 Quebrada") or "")
					b1.Text = not v and "Forjar\n" .. custo(mt.c[i], mt.o[i]) or e.uso[t[1]] == m and "Tirar" or "Vestir"
					b1.BackgroundColor3 = Dados.hx(not v and 0x9a6a1e or e.uso[t[1]] == m and 0x35502f or 0x3a5a7a)
					b2.Visible = v ~= nil and v < mt.d
				end)
			end
		end
		tit("Espadas anãs")
		for _, id in { "anaF", "anaA", "anaM" } do
			local a = Dados.ARMAS[id]
			local q = linha(44)
			texto(q, "⚒️", UO(4, 0), UO(40, 44), 22, CREME, meio)
			texto(q, a.n, UO(48, 4), U2(1, -250, 0, 18), 14, CREME, forte)
			local d = texto(q, "", UO(48, 22), U2(1, -250, 0, 18), 11, 0xc8bcc8)
			local b1 = botao(q, "", U2(1, -196, 0, 5), UO(104, 34), 11, function()
				U.pede("arma", id)
			end, 0x9a6a1e)
			local b2 = botao(q, "🔨 Consertar", U2(1, -88, 0, 5), UO(82, 34), 11, function()
				U.pede("afia", id)
			end, 0x3a5a7a)
			table.insert(L, function(e)
				local tem, g = e.armas[id], e.gasta[id] or 0
				d.Text = "Força " .. string.format("%.1f", a.f):gsub("%.", ",") .. (tem and (g < a.dur and "   Resistência " .. a.dur - g .. "/" .. a.dur or "   💥 Quebrada") or "")
				b1.Text = not tem and "Forjar\n" .. custo(a.c, a.o) or e.arma == id and "Em uso" or "Usar"
				b2.Visible = tem == true and g > 0
			end)
		end
		function jan.atualiza()
			local e = U.estado()
			local s = {}
			for _, k in Dados.ORDEM_MAT do
				table.insert(s, Dados.MAT[k][1] .. " " .. (e.mats[k] or 0))
			end
			tMat.Text = "🪙 " .. e.moedas .. "    " .. table.concat(s, "    ")
			for _, f in L do
				f(e)
			end
		end
	end

	-- ========== mapa ==========
	-- desenha o continente num quadro de largura t (a altura é 3/4 disso)
	J.ALTO = Mapa.CONT.NZ / Mapa.CONT.NX
	function J.mundo(pai, t: number, nomes: boolean)
		local C = Mapa.CONT
		local u = t / C.NX
		local k = u / C.LADO
		local function px(p: Vector3)
			return UO((p.X - C.X0) * k, (p.Z - C.Z0) * k)
		end
		Mapa.chao(function(l, i, j, w, h)
			local x, y = math.floor(i * u), math.floor(j * u)
			novo("Frame", pai, { Position = UO(x, y), Size = UO(math.ceil((i + w) * u) - x, math.ceil((j + h) * u) - y), BackgroundColor3 = Dados.hx(Mapa.SOLO[l][2]), BorderSizePixel = 0, ZIndex = 1 })
		end)
		local function linha(l, c, larg)
			local v = {}
			for q in l:gmatch("[%-%d]+") do
				table.insert(v, tonumber(q))
			end
			for i = 1, #v - 3, 2 do
				local a, b = Vector3.new(v[i], 0, v[i + 1]), Vector3.new(v[i + 2], 0, v[i + 3])
				local d = b - a
				local e = quadro(pai, px((a + b) / 2), UO(d.Magnitude * k + larg / 2, larg), c, 0, nil)
				e.AnchorPoint = Vector2.new(0.5, 0.5)
				e.Rotation = math.deg(math.atan2(d.Z, d.X))
				e.ZIndex = 2
			end
		end
		for _, l in C.RIO do
			linha(l, 0x4aa8d0, math.max(2, 24 * k))
		end
		for _, l in C.ESTRADA do
			linha(l, 0xe8d8a8, math.max(1, 10 * k))
		end
		local function disco(p, r, c, z)
			local d = quadro(pai, px(p), UO(r * 2 * k, r * 2 * k), c, 0, 500)
			d.AnchorPoint = Vector2.new(0.5, 0.5)
			d.ZIndex = z
			return d
		end
		for q in C.LAGO:gmatch("%S+") do
			local x, z, r = q:match("([%-%d]+),([%-%d]+),([%-%d]+)")
			disco(Vector3.new(tonumber(x), 0, tonumber(z)), tonumber(r), 0x4aa8d0, 2)
		end
		local n = 0
		for q in C.PICO:gmatch("%S+") do
			local tp, x, z, r = q:match("(%d),([%-%d]+),([%-%d]+),(%d+)")
			n += 1
			if nomes or n % 2 == 0 then
				local w = math.max(9, tonumber(r) * 2.6 * k)
				local c = ({ ["0"] = 0x8a583e, ["1"] = 0xb8bcc8, ["2"] = 0xc8a860, ["3"] = 0x3c3644 })[tp]
				texto(pai, "▲", px(Vector3.new(tonumber(x), 0, tonumber(z))) - UO(w, w), UO(w * 2, w * 2), w, c, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, TextStrokeTransparency = 0.55 })
			end
		end
		disco(Vector3.zero, 130, 0x8a7ab0, 3)
		disco(Mapa.COVIL, 80, 0x8a2a1c, 3)
		for i, r in Dados.REINOS do
			local d = disco(Mapa.lugar(i).Position, nomes and 60 or 90, r.cor, 3)
			U.borda(d, 0x1a1410, 1.5, 0.1)
			if nomes then
				texto(pai, r.ic .. "\n" .. r.n, px(Mapa.lugar(i).Position) - UO(45, 17), UO(90, 34), 11, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, TextStrokeTransparency = 0.2, Font = Enum.Font.GothamBold })
			end
		end
		if nomes then
			texto(pai, "Região Central", px(Vector3.zero) + UO(-52, 12), UO(90, 16), 10, 0xe8d8ff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, TextStrokeTransparency = 0.2, Font = Enum.Font.GothamBold })
		end
		return px, k
	end
	function J.mapa(corpo, jan)
		local g = U.tela()
		local t = math.floor(math.max(200, math.min((math.min(560, g.Y - 16) - 58) / J.ALTO, (math.min(860, g.X - 20) - 20) * 0.62)))
		local f = quadro(corpo, UO(0, 0), UO(t, math.floor(t * J.ALTO)), 0x2a6a80, 0, 12)
		f.ClipsDescendants = true
		local px = J.mundo(f, t, true)
		local pt = {}
		local function ponto(n, p, txt, c)
			local o = pt[n]
			if not o then
				o = texto(f, "", UO(0, 0), UO(90, 26), 11, c, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9, TextStrokeTransparency = 0, Font = Enum.Font.GothamBold, AnchorPoint = Vector2.new(0.5, 0.5) })
				pt[n] = o
			end
			o.Text = txt
			o.Position = px(p)
			return o
		end
		local e = U.estado()
		for k in Dados.TORRES do
			if (e.torres["t" .. k] or 0) >= Dados.ANDARES then
				ponto("torre" .. k, Mapa.TORRE(k).Position, "🌟", 0xffe08a)
			end
		end
		local dir = novo("Frame", corpo, { Position = UO(t + 10, 0), Size = U2(1, -t - 10, 1, 0), BackgroundTransparency = 1 })
		local _, linha, tit = rola(dir)
		tit("Amigos no servidor")
		local n = 0
		for _, pl in Players:GetPlayers() do
			if pl ~= Players.LocalPlayer then
				n += 1
				local q = linha(40)
				texto(q, pl.DisplayName, UO(10, 0), U2(1, -110, 1, 0), 13, CREME, forte)
				botao(q, "Ir junto", U2(1, -96, 0, 5), UO(88, 30), 12, function()
					if U.pede("junto", pl.Name) then
						U.fecha()
					end
				end, 0x3a5a7a)
			end
		end
		if n == 0 then
			texto(linha(44), "Ninguém ainda. Chame os amigos para o mesmo servidor!", UO(10, 0), U2(1, -20, 1, 0), 12, 0xc8bcc8)
		end
		tit("Torres")
		for k = 1, 9 do
			local tt = Dados.TORRES[k]
			local v = e.torres["t" .. k] or 0
			texto(linha(30), (v >= 15 and "🌟 " or "🗼 ") .. tt.n .. ": " .. v .. "/15", UO(10, 0), U2(1, -20, 1, 0), 12, v >= 15 and 0xffe08a or CREME)
		end
		texto(linha(30), "🌀 Portal das Dez Fases: " .. e.fases .. "/10", UO(10, 0), U2(1, -20, 1, 0), 12, CREME)
		function jan.passo()
			local r, d = U.raiz(), U.destino()
			if r then
				local eu = ponto("eu", r.Position, "▲", 0xffffff)
				local o = r.CFrame.LookVector
				eu.TextSize = 18
				eu.Rotation = math.deg(math.atan2(o.X, -o.Z))
			end
			if d then
				ponto("alvo", d, "◆", 0xffd060)
			end
			for _, pl in Players:GetPlayers() do
				local q = pl ~= Players.LocalPlayer and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
				if q then
					ponto(pl.Name, (q :: BasePart).Position, "● " .. pl.DisplayName, 0x9affc0)
				end
			end
		end
		jan.atualiza = function() end
	end

	-- ========== ajuda ==========
	local TECLAS = {
		{ "W A S D", "Andar" }, { "Espaço", "Pular" }, { "Shift", "Toque rápido: travar a mira. Segurar: correr" }, { "Botão esquerdo ou J", "Atacar (segure para continuar)" },
		{ "Botão direito ou K", "Com escudo: defender. Sem escudo: segure e solte o golpe forte" }, { "1 a 9 ou roda do mouse", "Trocar de arma" }, { "Ctrl + roda", "Aproximar e afastar" },
		{ "R Y U V B N M L", "Técnicas" }, { "Z X", "Poderes da raça" }, { "O", "Habilidade máxima da raça" }, { "F", "Pegar ou guardar o escudo" }, { "G", "Falar, entrar e usar" }, { "H", "Montar e desmontar" },
		{ "E", "Inventário" }, { "P", "Atributos" }, { "T", "Técnicas" }, { "Tab", "Mapa" }, { "I", "Ir junto do amigo" }, { "Q e C", "Girar a câmera" }, { "Alt esquerdo", "Esquivar" }, { "' (tecla do acento)", "Agachar" }, { "Enter", "Continuar a conversa" }, { "Backspace", "Sair do portal ou da torre" }, { "F1", "Ajuda" },
	}
	local CONTROLE = { { "Analógico esquerdo", "Andar. Apertar: correr" }, { "Analógico direito", "Olhar. Apertar: travar a mira" }, { "A", "Pular" }, { "X ou RT", "Atacar" }, { "LT", "Defender ou golpe forte" }, { "B", "Falar" }, { "Y", "Próxima arma" }, { "LB + A B X Y", "Técnicas 1 a 4" }, { "RB + A B X Y", "Técnicas 5 a 8" }, { "Setas ↑ → ↓", "Poderes da raça e a máxima" }, { "Seta ←", "Cavalo" }, { "Select", "Mapa" } }
	local TOQUE = { { "⚔️", "Atacar. Segure para continuar" }, { "🛡️", "Com escudo: defender. Sem escudo: segure e solte o golpe forte" }, { "💨", "Esquivar" }, { "🏃", "Correr" }, { "🎯", "Travar a mira no inimigo" }, { "🐴", "Montar e desmontar" }, { "🧎", "Agachar: os monstros enxergam menos" }, { "🔄", "Próxima arma" }, { "✋", "Pegar ou guardar o escudo" }, { "🎒", "Inventário" }, { "🗺️", "Mapa e amigos" }, { "🏠", "Voltar para casa" } }
	function J.ajuda(corpo, jan)
		local _, linha, tit = rola(corpo)
		local function lista(L)
			for _, a in L do
				local q = linha(30)
				texto(q, a[1], UO(10, 0), U2(0.34, -14, 1, 0), 13, 0xffd060, forte)
				texto(q, a[2], U2(0.34, 0, 0, 0), U2(0.66, -8, 1, 0), 12, CREME)
			end
		end
		if U.pc then
			tit("Teclado e mouse")
			lista(TECLAS)
		else
			tit("Botões da tela")
			lista(TOQUE)
		end
		tit("Controle de videogame")
		lista(CONTROLE)
		jan.atualiza = function() end
	end

	-- ========== torres e Portal das Dez Fases ==========
	function J.torre(corpo, jan, L)
		local k = L[1]
		local T = Dados.TORRES[k]
		local e = U.estado()
		local feito = T and (e.torres["t" .. k] or 0) or e.fases
		texto(corpo, T and "Quinze andares. No topo espera o guardião. Quem estiver perto entra junto." or "Dez fases, uma depois da outra. Quem estiver perto entra junto.", UO(4, 0), U2(1, -8, 0, 22), 13, 0xffd890)
		local r = novo("ScrollingFrame", corpo, { Position = UO(0, 26), Size = U2(1, 0, 1, -26), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIGridLayout", r, { CellSize = U2(0.333, -8, 0, 48), CellPadding = UO(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		for i = 1, T and Dados.ANDARES or 10 do
			local f = T and Dados.andar(k, i) or Dados.FASES[i]
			local ab = i <= feito + 1
			local b = botao(r, (ab and (i <= feito and "✓ " or "▶ ") or "🔒 ") .. (T and "Andar " .. i or i .. ". " .. f.n) .. (T and "\n" .. f.n or "") .. ((f.b or f.guarda) and "  👑" or ""), UO(0, 0), UO(0, 0), 12, function()
				if ab and U.pede("entra", k, i) then
					U.fecha()
				end
			end, i <= feito and 0x35502f or ab and 0x9a6a1e or 0x241f2a)
			b.LayoutOrder = i
		end
		jan.atualiza = function() end
	end
	function J.venceu(corpo, jan, L)
		texto(corpo, "Vitória!", U2(0, 0, 0.14, 0), U2(1, 0, 0, 44), 36, 0xffe08a, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Merriweather })
		texto(corpo, "+" .. L[3] .. " moedas", U2(0, 0, 0.14, 50), U2(1, 0, 0, 26), 18, 0xffd860, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
		if L[4] == 1 then
			botao(corpo, L[1] == 0 and "Próxima fase" or "Próximo andar", U2(0.5, -200, 0.62, 0), UO(190, 48), 16, function()
				if U.pede("entra", L[1], L[2] + 1) then
					U.fecha()
				end
			end, 0x9a6a1e)
		end
		botao(corpo, "Sair", U2(0.5, L[4] == 1 and 10 or -95, 0.62, 0), UO(190, 48), 16, function()
			U.pede("saiSala")
			U.fecha()
		end, 0x3a5a7a)
		jan.atualiza = function() end
	end

	-- ========== estábulo ==========
	function J.cavalos(corpo, jan)
		local _, linha, tit = rola(corpo)
		tit("Cavalos de aluguel: 5 minutos")
		for i, c in Dados.CAVALOS do
			local q = linha(56)
			local cor = quadro(q, UO(10, 10), UO(36, 36), c.c, 0, 18)
			U.borda(cor, c.j, 2, 0)
			texto(q, c.n, UO(58, 6), U2(1, -190, 0, 20), 15, CREME, forte)
			texto(q, "Velocidade x" .. tostring(c.v):gsub("%.", ","), UO(58, 28), U2(1, -190, 0, 18), 12, 0xc8bcc8)
			botao(q, "Alugar 🪙" .. c.o, U2(1, -124, 0, 9), UO(116, 38), 13, function()
				if U.pede("cavalo", i) then
					U.fecha()
				end
			end, 0x9a6a1e)
		end
		jan.atualiza = function() end
	end

	-- ========== painel do dono do jogo ==========
	function J.dono(corpo, jan)
		local r = novo("ScrollingFrame", corpo, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIGridLayout", r, { CellSize = U2(0.25, -8, 0, 40), CellPadding = UO(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		local n = 0
		local function b(t, c, ...)
			local a = table.pack(...)
			n += 1
			botao(r, t, UO(0, 0), UO(0, 0), 12, function()
				if U.pede("dono", a[1], a[2]) then
					U.avisa("Feito: " .. t)
					if a[1] == "ir" or a[1] == "chefe" then
						U.fecha()
					end
				end
			end, c).LayoutOrder = n
		end
		b("🪙 +1000 moedas", 0x9a6a1e, "moedas")
		b("⭐ +1 Maestria", 0x9a6a1e, "maestria")
		b("⛓️ +20 materiais", 0x9a6a1e, "mats")
		b("❤️ Vida e poderes", 0x9a6a1e, "vida")
		b("🗼 Abrir torres", 0x9a6a1e, "torres")
		b("🌗 +6 horas", 0x9a6a1e, "hora")
		for i, q in Dados.REINOS do
			b(q.ic .. " " .. q.n, 0x3a5a7a, "ir", i)
		end
		for i, q in Dados.REINOS do
			b("👑 Chefe de " .. q.n, 0x7a2a24, "chefe", i)
		end
		for id, q in Dados.RACAS do
			b(q.ic .. " " .. q.n, 0x35502f, "raca", id)
		end
		for id, q in Dados.CLASSES do
			b(q.ic .. " " .. q.n, 0x4a3a6a, "classe", id)
		end
		jan.atualiza = function() end
	end
	return J
end
return J
