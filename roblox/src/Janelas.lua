-- Telas novas: técnicas, armadura, mapa, ajuda, torres, cavalos e o painel do dono
local Players = game:GetService("Players")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local E = require(script.Parent.Estilo)
local hx = Dados.hx
local U2, UO = UDim2.new, UDim2.fromOffset
local J: any = {}
local CREME = 0xf4ead0

function J.monta(U: any)
	local novo, quadro, texto, botao = U.novo, U.quadro, U.texto, U.botao
	local meio = { TextXAlignment = Enum.TextXAlignment.Center }
	local forte = E.forte
	local rola = E.rola

	-- ========== perfil: estatísticas, mochila e o personagem ==========
	local FILTRO = "TODOS"
	function J.perfil(corpo, jan)
		local g = U.tela()
		local baixo = g.Y < 480
		local e0 = U.estado()
		-- estatísticas
		local A = E.anil(corpo, UO(0, 0), U2(0.3, -8, 1, 0))
		texto(A, "ESTATÍSTICAS", UO(12, 6), U2(1, -110, 0, 24), baixo and 14 or 17, 0xe8c070, forte)
		local tP = texto(A, "", U2(1, -104, 0, 6), UO(92, 24), 12, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Right })
		local da = novo("Frame", A, { Position = UO(8, 34), Size = U2(1, -12, 1, -42), BackgroundTransparency = 1 })
		local _, linA = rola(da, 0, 0x111731)
		local R = Dados.RACAS[e0.raca]
		local fr = linA(26, 0xc8661a)
		fr.BackgroundTransparency = 0
		texto(fr, R.ic .. " RAÇA: " .. E.alta(R.n), UO(0, 0), UDim2.fromScale(1, 1), 12, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		local IC = { forca = "🥊", vida = "🛡️", mana = "⚡", poder = "✨", vel = "🗡️" }
		local val = {}
		for _, a in Dados.ATRIBUTOS do
			local q = linA(baixo and 46 or 54)
			q.BackgroundTransparency = 1
			local c = quadro(q, UO(2, 4), UO(36, 36), 0x1a1020, 0, 18)
			U.borda(c, 0xe08428, 2, 0)
			texto(c, IC[a[1]], UO(0, 0), UDim2.fromScale(1, 1), 17, nil, meio)
			texto(q, a[2], UO(46, 2), U2(1, -124, 0, 17), baixo and 11 or 13, 0xffffff, { FontFace = E.SERB, TextWrapped = false })
			local v = texto(q, "", U2(1, -84, 0, 2), UO(46, 17), 12, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Right })
			local b = quadro(q, UO(46, 21), U2(1, -84, 0, 6), 0x24305f, 0, 2)
			local ch = quadro(b, UO(0, 0), UDim2.fromScale(0, 1), 0xe08428, 0, 2)
			texto(q, a[3], UO(46, 29), U2(1, -84, 0, 15), 10, 0xb8bcd8, { TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
			local bt = botao(q, "+", U2(1, -32, 0, 6), UO(30, 30), 19, function()
				U.pede("ponto", a[1])
			end, 0x1f5a3e)
			val[a[1]] = function(e)
				local n = e.atr[a[1]]
				v.Text = n .. "/30"
				ch.Size = UDim2.fromScale(math.clamp(n / 30, 0, 1), 1)
				bt.Visible = e.pontos > 0 and n < 30
			end
		end
		local tT = texto(linA(40), "", UO(8, 0), U2(1, -16, 1, 0), 11, 0xb8bcd8)
		-- mochila
		local B = E.anil(corpo, UDim2.fromScale(0.3, 0), U2(0.44, -8, 1, 0))
		local bf = {}
		local desenha
		for i, n in { "TODOS", "ARMAS", "ROUPAS", "MATERIAIS" } do
			local b = botao(B, n, U2((i - 1) / 4, 6, 0, 6), U2(1 / 4, -8, 0, 26), baixo and 10 or 12, function()
				FILTRO = n
				desenha()
			end)
			b.TextWrapped = false
			bf[n] = b
		end
		local hS, hD = baixo and 58 or 84, baixo and 60 or 78
		local gr = novo("ScrollingFrame", B, { Position = UO(8, 38), Size = U2(1, -12, 1, -46 - hS - hD), BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = hx(E.OURO), CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIGridLayout", gr, { CellSize = U2(0.2, -7, 0, baixo and 50 or 70), CellPadding = UO(5, 5), SortOrder = Enum.SortOrder.LayoutOrder })
		-- lugares do equipamento
		local eq = {}
		for i, q in { { "ARMA", "ARMAS" }, { "MÃO SEC.", nil }, { "ARMADURA", "forja" }, { "ROUPA", "ROUPAS" } } do
			local b = botao(B, "", U2((i - 1) / 4, 10, 1, -hS - hD), U2(1 / 4, -16, 0, hS - 20), baixo and 18 or 26, function()
				if q[2] == "forja" then
					U.abre("armadura")
				elseif q[2] then
					FILTRO = q[2]
					desenha()
				else
					U.acao("trocaMao")
				end
			end, 0x1a2348)
			b:FindFirstChildOfClass("UIStroke").Color = hx(0xe08428)
			texto(B, q[1], U2((i - 1) / 4, 0, 1, -hD - 19), U2(1 / 4, 0, 0, 14), 10, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
			eq[i] = b
		end
		local pe = quadro(B, U2(0, 8, 1, -hD + 2), U2(1, -16, 0, hD - 10), 0x0c1024, 0.1, 5)
		local tN = texto(pe, "", UO(10, 3), U2(1, -130, 0, 18), 13, 0xffe2a0, forte)
		local tD = texto(pe, "", UO(10, 21), U2(1, -130, 1, -22), 11, 0xd0d4e8, { TextYAlignment = Enum.TextYAlignment.Top })
		local sel: any = { t = "arma", id = e0.arma }
		local faz = botao(pe, "", U2(1, -116, 0.5, -18), UO(108, 36), 12, function()
			if sel.t == "mat" then
				return
			end
			local ok, msg = U.pede(sel.t, sel.id)
			if msg then
				U.avisa(msg)
			end
			if ok then
				desenha()
			end
		end)
		-- o personagem, ao vivo, à direita
		local vit = U.vitrine(corpo, U2(0.74, 0, 0, 0), U2(0.26, 0, 1, 0))
		vit.v.BackgroundTransparency = 1
		jan.vit = vit
		local cl = Dados.CLASSES[e0.classe]
		local cs = quadro(corpo, U2(0.87, -58, 0, 4), UO(116, 26), 0x2c3c80, 0, 3)
		U.borda(cs, 0x8a9ae0, 1, 0.2)
		texto(cs, E.alta(cl.n), UO(0, 0), UDim2.fromScale(1, 1), 13, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		texto(corpo, Players.LocalPlayer.DisplayName, U2(0.74, 0, 0, 32), U2(0.26, 0, 0, 24), 17, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4, TextTruncate = Enum.TextTruncate.AtEnd })
		local tL = texto(corpo, "", U2(0.74, 0, 0, 56), U2(0.26, 0, 0, 18), 12, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.4 })
		botao(corpo, "✂️ Mudar visual", U2(0.87, -70, 1, -40), UO(140, 34), 13, function()
			U.abre("perso")
		end, 0x2a1d3e)
		local function preco(it)
			return math.floor(it.o * ((it.nv == 2 and U.estado().raca == "anao") and 0.5 or 1))
		end
		local visto = ""
		function desenha()
			local e = U.estado()
			gr.CanvasPosition = Vector2.new()
			for _, o in gr:GetChildren() do
				if o:IsA("TextButton") then
					o:Destroy()
				end
			end
			for n, b in bf do
				b.BackgroundColor3 = hx(n == FILTRO and 0xd9781a or 0x1a2348)
			end
			local L = {}
			local todos = FILTRO == "TODOS"
			if todos or FILTRO == "ARMAS" then
				for _, id in Dados.ORDEM_ARMAS do
					local a = Dados.ARMAS[id]
					local meu = e.armas[id] or a.o == 0
					if meu or not todos and not a.bau then
						table.insert(L, { t = "arma", id = id, n = a.n, ic = a.ic, o = a.o, nv = a.nv, meu = meu, uso = e.arma == id, d = a.x .. (a.F and " Golpe carregado: " .. a.F .. "." or "") .. " Força " .. string.format("%.1f", a.f):gsub("%.", ",") .. "." })
					end
				end
				for id, a in Dados.ARMAS do
					if e.armas[id] and not table.find(Dados.ORDEM_ARMAS, id) then
						table.insert(L, { t = "arma", id = id, n = a.n, ic = a.ic or "⚒️", o = 0, meu = true, uso = e.arma == id, d = "Forjada pelos anões. Força " .. string.format("%.1f", a.f):gsub("%.", ",") .. "." })
					end
				end
			end
			if todos or FILTRO == "ROUPAS" then
				for _, r in Dados.ROUPAS do
					local meu = e.roupas[r[1]] or r[3] == 0
					if meu or not todos then
						table.insert(L, { t = "roupa", id = r[1], n = r[2], ic = "👕", o = r[3], meu = meu, uso = e.roupa == r[1], d = r[4] })
					end
				end
			end
			if todos or FILTRO == "MATERIAIS" then
				for _, k in Dados.ORDEM_MAT do
					if not todos or (e.mats[k] or 0) > 0 then
						table.insert(L, { t = "mat", id = k, n = Dados.MAT[k][2], ic = Dados.MAT[k][1], q = e.mats[k] or 0, meu = true, d = "O ferreiro usa para forjar armaduras e espadas." })
					end
				end
				for i, q in Dados.PEDIDOS do
					if (e.mats[q.m] or 0) > 0 then
						table.insert(L, { t = "mat", id = q.m, n = q.n, ic = q.ic, q = e.mats[q.m], meu = true, d = q.compra .. " compra, em " .. Dados.REINOS[i].n .. "." })
					end
				end
			end
			local achou = nil
			for i, it in L do
				local on = it.t == sel.t and it.id == sel.id
				if on then
					achou = it
				end
				local b = botao(gr, it.ic, UO(0, 0), UO(0, 0), baixo and 20 or 26, function()
					sel = it
					desenha()
				end, it.uso and 0x2c5a48 or it.meu and 0x1a2348 or 0x10142a)
				b.LayoutOrder = i
				b.Name = it.n
				b.TextTransparency = it.meu and 0 or 0.45
				local bo = b:FindFirstChildOfClass("UIStroke")
				bo.Color, bo.Thickness, bo.Transparency = hx(on and 0xffd060 or 0x3a4a8a), on and 2.5 or 1, 0
				texto(b, it.q and "x" .. it.q or it.meu and (it.uso and "✓" or "") or "🪙" .. preco(it), U2(0, 3, 1, -15), U2(1, -6, 0, 14), 10, it.meu and 0xffffff or 0xffd860, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false })
			end
			if #L < 20 then
				for i = #L + 1, 20 do
					local b = botao(gr, "", UO(0, 0), UO(0, 0), 10, nil, 0x141b3c)
					b.LayoutOrder = i
					b.Active = false
					b:FindFirstChildOfClass("UIStroke").Color = hx(0x3a4a8a)
				end
			end
			local it = achou or L[1]
			if it then
				tN.Text, tD.Text = it.n, it.d
				faz.Visible = it.t ~= "mat"
				if faz.Visible then
					sel = it
					faz.Text = it.uso and "Em uso" or it.meu and "Usar" or "Comprar 🪙" .. preco(it)
					faz.BackgroundColor3 = hx(it.uso and 0x1f5a3e or it.meu and 0xd9781a or e.moedas >= preco(it) and 0xb8600f or 0x5a2a28)
				end
			end
			local a = Dados.ARMAS[e.arma]
			eq[1].Text = a and a.ic or "⚔️"
			eq[2].Text = e.escudo and "🛡️" or ""
			local n = 0
			for _ in e.uso do
				n += 1
			end
			eq[3].Text = n > 0 and "🪖 " .. n .. "/5" or "🔨"
			eq[4].Text = "👕"
			local ro = sel.t == "roupa" and sel.id or e.roupa
			local ar = sel.t == "arma" and sel.id or e.arma
			local ch = ro .. ar .. e.cabelo .. e.corte .. e.raca
			if ch ~= visto then
				visto = ch
				vit.mostra({ raca = e.raca, roupa = ro, arma = ar, cabelo = e.cabelo, corte = e.corte })
			end
		end
		local antes = ""
		function jan.atualiza()
			local e = U.estado()
			tP.Text = e.pontos .. (e.pontos == 1 and " ponto" or " pontos")
			for _, f in val do
				f(e)
			end
			tT.Text = "Maestria " .. e.maestria .. " · treino " .. math.floor(e.xp) .. "/" .. e.falta .. ". Cada estatística vai até 30."
			tL.Text = "🪙 " .. e.moedas .. " · 🎖️ " .. e.honra .. " · 🔷 " .. math.floor(e.manaMax or 0)
			local n = 0
			for _ in e.armas do
				n += 1
			end
			for _ in e.roupas do
				n += 1
			end
			for _, v in e.mats do
				n += v
			end
			local ch = n .. e.arma .. e.roupa .. tostring(e.escudo) .. e.moedas
			if ch ~= antes then
				antes = ch
				desenha()
			end
		end
	end

	-- ========== árvore de habilidades ==========
	function J.tecnicas(corpo, jan, sub)
		local e = U.estado()
		sub = sub or "tec"
		for i, q in { { "tec", "🥋 Técnicas" }, { "raca", Dados.RACAS[e.raca].ic .. " " .. Dados.RACAS[e.raca].n }, { "cam", "🧭 Caminhos" } } do
			local on = q[1] == sub
			E.torto(corpo, q[2], UO(6 + (i - 1) * 144, 0), 138, 30, 13, function()
				U.abre("tecnicas", nil, nil, q[1])
			end, on and 0xd8403a or 0x24305f, on and 0xa8242a or 0x161e40, on and 0xff9a8a or 0x4a5a9a)
		end
		local d = novo("Frame", corpo, { AnchorPoint = Vector2.new(0.5, 0), Position = U2(0.5, 0, 0, 38), Size = U2(1, 0, 1, -38), BackgroundTransparency = 1 })
		novo("UISizeConstraint", d, { MaxSize = Vector2.new(980, 2000) })
		local C = Dados.CLASSES[e.classe]
		local cab = sub == "raca" and Dados.RACAS[e.raca] or C
		texto(d, cab.ic .. " " .. cab.n, UO(4, 0), U2(1, -8, 0, 24), 19, 0xffffff, forte)
		texto(d, sub == "cam" and (e.maestria < Dados.ESPEC_MAESTRIA and "Os caminhos abrem na Maestria " .. Dados.ESPEC_MAESTRIA .. "." or e.esp and "Trocar de caminho custa " .. Dados.ESPEC_TROCA .. " moedas." or "Escolha o seu caminho.") or cab.d, UO(4, 24), U2(1, -8, 0, 18), 12, 0xe8dcd8, { TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
		local r = novo("ScrollingFrame", d, { Position = UO(0, 48), Size = U2(1, 0, 1, -48), BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = hx(E.OURO), CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		local col = U.tela().X < 720 and 2 or 3
		novo("UIGridLayout", r, { CellSize = U2(1 / col, -8, 0, 96), CellPadding = UO(7, 7), SortOrder = Enum.SortOrder.LayoutOrder })
		local n = 0
		local function carta(ic, nome, desc, pe, cor, viva)
			n += 1
			local q = quadro(r, UO(0, 0), UO(0, 0), viva and 0x1a1426 or 0x120e1a, 0.1, 6)
			q.LayoutOrder = n
			U.borda(q, viva and 0xc8504a or 0x6a4040, 1, viva and 0.1 or 0.4)
			local i = texto(q, ic, UO(6, 6), UO(40, 40), 25, nil, meio)
			i.TextTransparency = viva and 0 or 0.4
			texto(q, nome, UO(52, 7), U2(1, -58, 0, 18), 14, 0xffffff, { FontFace = E.SERB, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
			texto(q, desc, UO(52, 26), U2(1, -58, 0, 46), 11, 0xc8c0cc, { TextYAlignment = Enum.TextYAlignment.Top })
			local p = texto(q, pe, UO(52, 74), U2(1, -58, 0, 16), 11, cor, forte)
			return p, q
		end
		local dom = {}
		if sub == "tec" then
			for i, id in Dados.tecnicas(e.classe, e.esp, e.evo) do
				local h = Dados.HAB[id]
				local p = carta(h.ic, h.n, h.d or "", "", 0xf0b850, true)
				dom[id] = { p, U.pc and "Tecla " .. U.TEC[i] .. " · " or "" }
			end
			texto(r, "🥋 Use a técnica para treinar. Lutando, o domínio cresce.", UO(0, 0), UO(0, 0), 12, 0xe8dcd8, { LayoutOrder = 99 })
		elseif sub == "raca" then
			for i, id in Dados.HAB_RACA[e.raca] do
				local h = Dados.HAB[id]
				carta(h.ic, h.n, h.d or "", U.pc and "Tecla " .. (i == 1 and "Z" or "X") or "Poder da raça", 0xf0b850, true)
			end
			local mx = Dados.MAXIMA[e.raca]
			local pode = e.maestria >= Dados.MAX_MAESTRIA
			carta(mx.ic, mx.n, mx.d, pode and (U.pc and "Tecla O" or "Habilidade máxima") or "🔒 Maestria " .. Dados.MAX_MAESTRIA, 0xffcf60, pode)
		else
			for _, s in Dados.ESPEC[e.classe] do
				local L = {}
				for _, h in s.hab do
					table.insert(L, Dados.HAB[h].ic .. " " .. Dados.HAB[h].n)
				end
				local pode = e.maestria >= Dados.ESPEC_MAESTRIA
				local p, q = carta(s.ic, s.n, s.b .. ". " .. table.concat(L, ", "), "", 0xffcf60, pode)
				p:Destroy()
				botao(q, e.esp == s.id and "Atual" or pode and "Seguir" or "🔒", U2(1, -92, 1, -29), UO(84, 24), 12, function()
					if U.estado().esp ~= s.id and U.pede("espec", s.id) then
						U.abre("tecnicas", nil, nil, "cam")
					end
				end, e.esp == s.id and 0x1f5a3e or pode and 0xd9781a or 0x4a4038)
			end
		end
		-- a evolução do Berserker, com o que falta para chegar lá
		if sub == "cam" and e.classe == "guerreiro" then
			local f = {}
			for i, q in Dados.reqPaladino(e) do
				f[i] = (q[2] and "✔ " or "✘ ") .. q[1]
			end
			local tem = Dados.ehPaladino(e)
			carta("⚜️", "Paladino", tem and Dados.PALADINO.b or "Evolução do Berserker. " .. table.concat(f, " · "), tem and "Você é Paladino" or "Fale com o Mestre do Escudo, em Brumaforte", 0xffcf60, tem)
		end
		function jan.atualiza()
			local v = U.estado()
			for id, q in dom do
				q[1].Text = q[2] .. "Domínio " .. math.floor(v.dom[id] or 0) .. "%"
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
				end, 0xb8600f)
				local b2 = botao(q, "🔨 Consertar", U2(1, -88, 0, 5), UO(82, 34), 11, function()
					U.pede("peca", i, m, "conserta")
				end, 0x24305f)
				table.insert(L, function(e)
					local v = e.pecas[t[1] .. m]
					d.Text = "Defesa +" .. mt.def[i] .. "%" .. (v and (v > 0 and "   Resistência " .. v .. "/" .. mt.d or "   💥 Quebrada") or "")
					b1.Text = not v and "Forjar\n" .. custo(mt.c[i], mt.o[i]) or e.uso[t[1]] == m and "Tirar" or "Vestir"
					b1.BackgroundColor3 = Dados.hx(not v and 0xb8600f or e.uso[t[1]] == m and 0x1f5a3e or 0x24305f)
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
			end, 0xb8600f)
			local b2 = botao(q, "🔨 Consertar", U2(1, -88, 0, 5), UO(82, 34), 11, function()
				U.pede("afia", id)
			end, 0x24305f)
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
				texto(pai, r.ic .. "\n" .. r.n, px(Mapa.lugar(i).Position) - UO(45, 17), UO(90, 34), 11, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, TextStrokeTransparency = 0.2, FontFace = E.SERB })
			end
		end
		if nomes then
			texto(pai, "Região Central", px(Vector3.zero) + UO(-52, 12), UO(90, 16), 10, 0xe8d8ff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6, TextStrokeTransparency = 0.2, FontFace = E.SERB })
		end
		return px, k
	end
	-- ========== a Bruxa: mudar de raça e de classe ==========
	local function grade(corpo, dica: string)
		texto(corpo, dica, UO(4, 0), U2(1, -8, 0, 34), 13, 0xffd890)
		local r = novo("ScrollingFrame", corpo, { Position = UO(0, 38), Size = U2(1, 0, 1, -38), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIGridLayout", r, { CellSize = U2(U.tela().X < 640 and 0.5 or 0.333, -8, 0, 96), CellPadding = UO(7, 7), SortOrder = Enum.SortOrder.LayoutOrder })
		return function(i, nome, desc, bt, cor, fn)
			local q = quadro(r, UO(0, 0), UO(0, 0), 0x1a1220, 0.15, 8)
			q.LayoutOrder = i
			U.borda(q, 0xc8a050, 1, 0.4)
			texto(q, nome, UO(10, 5), U2(1, -20, 0, 20), 15, CREME, forte)
			texto(q, desc, UO(10, 26), U2(1, -20, 0, 34), 11, 0xc8bcc8, { TextYAlignment = Enum.TextYAlignment.Top })
			botao(q, bt, U2(0, 10, 1, -33), U2(1, -20, 0, 27), 12, fn, cor)
		end
	end
	function J.racas(corpo, jan)
		local e = U.estado()
		local bota = grade(corpo, "Cada raça pede os dois itens que o guardião do topo da torre do reino solta. Voltar a ser Humano é de graça.")
		local de = {}
		for k, q in Dados.RELQ do
			de[q.r] = k
		end
		for i, id in { "humano", "fera", "elfo", "anao", "anjo", "dragao", "demonio", "vampiro", "peixe" } do
			local R, k = Dados.RACAS[id], de[id]
			local n, s = 0, {}
			if k then
				for a, it in Dados.RELQ[k].it do
					local tem = e.itr[k .. "_" .. a]
					n += tem and 1 or 0
					table.insert(s, (tem and "✔ " or "✘ ") .. it[1] .. " " .. it[2])
				end
			end
			local eu, pode = e.raca == id, not k or n == 2
			bota(i, R.ic .. " " .. R.n, k and table.concat(s, "\n") or "De graça", eu and "Você é assim" or pode and "Beber a poção" or "🗼 Torre de " .. Dados.REINOS[k].n, eu and 0x1f5a3e or pode and 0xd9781a or 0x4a4038, function()
				if not eu and U.pede("trocaRaca", id) then
					U.fecha()
				end
			end)
		end
		jan.atualiza = function() end
	end
	function J.classes(corpo, jan)
		local e = U.estado()
		local bota = grade(corpo, "Trocar de classe é de graça. O seu treino, as armas e o caminho de cada classe ficam guardados.")
		local i = 0
		for _, id in Dados.ORDEM_CLASSES do
			local C = Dados.CLASSES[id]
			i += 1
			local eu = e.classe == id
			bota(i, C.ic .. " " .. C.n, C.d, eu and "Você é assim" or "Trocar", eu and 0x1f5a3e or 0xd9781a, function()
				if not eu and U.pede("trocaClasse", id) then
					U.fecha()
				end
			end)
		end
		jan.atualiza = function() end
	end

	function J.mapa(corpo, jan, zoom)
		local g = U.tela()
		local baixo = g.Y < 480
		local alt = math.min(620, g.Y - (baixo and 56 or 76))
		local t = math.floor(math.max(180, math.min((alt - 50) / J.ALTO, (math.min(1040, g.X - 16) - 60) * 0.7)))
		local lar = math.min(g.X - 16, t + 40 + (baixo and 200 or 230))
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UO(lar, alt), "MAPA DOS NOVE REINOS")
		p.AnchorPoint = Vector2.new(0.5, 0)
		botao(p, "Mapa geral", U2(1, -132, 0, 6), UO(120, 26), 12, function()
			U.abre("mapa")
		end, zoom and 0x24305f or 0xd9781a)
		local f = quadro(p, UO(14, 40), UO(t, math.floor(t * J.ALTO)), 0x2a6a80, 0, 6)
		f.ClipsDescendants = true
		local px
		if zoom then
			local mu = novo("Frame", f, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
			local pz = J.mundo(mu, t * 6, false)
			local c = pz(Mapa.lugar(zoom).Position)
			local o = UO(math.floor(t / 2) - c.X.Offset, math.floor(t * J.ALTO / 2) - c.Y.Offset)
			mu.Position = o
			px = function(v)
				return pz(v) + o
			end
		else
			px = J.mundo(f, t, true)
		end
		local pt = {}
		local function ponto(n, q, txt, c)
			local o = pt[n]
			if not o then
				o = texto(f, "", UO(0, 0), UO(110, 26), 11, c, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9, TextStrokeTransparency = 0, FontFace = E.SERB, AnchorPoint = Vector2.new(0.5, 0.5) })
				pt[n] = o
			end
			o.Text = txt
			o.Position = px(q)
			return o
		end
		if zoom then
			ponto("arena", Mapa.loc(zoom, "arena"), "👑 Arena do chefe", 0xffb080)
			ponto("portal", Mapa.loc(zoom, "portal"), "🌀 Portal", 0xd8b8ff)
			if zoom < 10 then
				ponto("tor", Mapa.TORRE(zoom).Position, "🗼 Torre", 0xffe08a)
			end
			for n, v in Mapa.L[zoom].npc do
				if n == "chefe" or n == "ferreiro" or n == "costureira" or n == "cavalos" then
					ponto(n, Mapa.ponto(zoom, v), ({ chefe = "🏠 Chefe da Aldeia", ferreiro = "🔨 Ferreiro", costureira = "🧵 Ateliê", cavalos = "🐴 Estábulo" })[n], 0xffffff)
				end
			end
			local P = Mapa.L[zoom].npc
			if P.prumo then
				ponto("prumo", Mapa.ponto(zoom, P.prumo), "🔨 Mestre Prumo", 0xffffff)
			end
			if P.escudo then
				ponto("escudo", Mapa.ponto(zoom, P.escudo), "🛡️ Mestre do Escudo", 0xffffff)
			end
			for i, v in Mapa.L[zoom].campos or {} do
				ponto("campo" .. i, Mapa.ponto(zoom, v), "⚔️", 0xff8a7a)
			end
		end
		local e = U.estado()
		for _, q in Dados.MASM do
			if not zoom or q.k == zoom then
				ponto("masm" .. q.id, Mapa.ponto(q.k, Mapa.L[q.k].masm[q.id]), "🌀" .. (e.mas[q.id] and "✓" or "") .. (zoom and " " .. q.n or ""), e.mas[q.id] and 0xa8f0a0 or 0xd8b8ff)
			end
		end
		-- depois do fim da história: toca no mapa e aparece lá
		local oni = Dados.MISSOES[e.missao].i == "fim"
		if oni then
			novo("TextButton", f, { Name = "Aparece", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 20 }).InputBegan:Connect(function(i)
				if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseButton1 then
					return
				end
				local a, b = px(Vector3.zero), px(Vector3.new(1000, 0, 1000))
				local v = Vector2.new(i.Position.X, i.Position.Y) - f.AbsolutePosition
				local x = (v.X - a.X.Offset) / (b.X.Offset - a.X.Offset) * 1000
				local z = (v.Y - a.Y.Offset) / (b.Y.Offset - a.Y.Offset) * 1000
				if U.pede("aparece", x, z) then
					U.fecha()
				end
			end)
		end
		for k in Dados.TORRES do
			if (e.torres["t" .. k] or 0) >= Dados.ANDARES then
				ponto("torre" .. k, Mapa.TORRE(k).Position, "🌟", 0xffe08a)
			end
		end
		local dir = novo("Frame", p, { Position = UO(t + 26, 40), Size = U2(1, -t - 38, 1, -50), BackgroundTransparency = 1 })
		local _, linha, tit = rola(dir)
		tit("Reinos")
		for i, q in Dados.REINOS do
			local b = botao(linha(30), q.ic .. " " .. q.n, UO(0, 0), U2(1, 0, 1, 0), 13, function()
				U.abre("mapa", nil, nil, i)
			end, i == zoom and 0xd9781a or 0x4e3214)
			b.TextTruncate = Enum.TextTruncate.AtEnd
		end
		texto(linha(52), "▲ você · ◆ missão · ● amigos · 🗼 torre. 🌀 Portais pequenos são masmorras com baús. ✓ é a que você já venceu.", UO(6, 0), U2(1, -12, 1, 0), 11, 0xd8c8a8)
		if oni then
			texto(linha(34), "🌌 Toque no mapa para aparecer lá", UO(6, 0), U2(1, -12, 1, 0), 13, 0xd8b8ff, forte)
		end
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
		{ "0", "Menu de pausa" }, { "E ou P", "Perfil: atributos, armas e roupas" }, { "T", "Árvore de habilidades" }, { "Tab", "Mapa" }, { "I", "Ir junto do amigo" }, { "Q e C", "Girar a câmera" }, { "Alt esquerdo", "Esquivar" }, { "' (tecla do acento)", "Agachar" }, { "Enter", "Continuar a conversa" }, { "Backspace", "Sair do portal ou da torre" }, { "F1", "Guia" }, { "F2", "Tela limpa, para fotos" },
	}
	local CONTROLE = { { "Analógico esquerdo", "Andar. Apertar: correr" }, { "Analógico direito", "Olhar. Apertar: travar a mira" }, { "A", "Pular" }, { "X ou RT", "Atacar" }, { "LT", "Defender ou golpe forte" }, { "B", "Falar" }, { "Y", "Próxima arma" }, { "LB + A B X Y", "Técnicas 1 a 4" }, { "RB + A B X Y", "Técnicas 5 a 8" }, { "Setas ↑ → ↓", "Poderes da raça e a máxima" }, { "Seta ←", "Cavalo" }, { "Select", "Mapa" } }
	local TOQUE = { { "⚔️", "Atacar. Segure para continuar" }, { "🛡️", "Com escudo: defender. Sem escudo: segure e solte o golpe forte" }, { "💨", "Esquivar" }, { "🏃", "Correr" }, { "🎯", "Travar a mira no inimigo" }, { "🐴", "Montar e desmontar" }, { "🧎", "Agachar: os monstros enxergam menos" }, { "🔄", "Próxima arma" }, { "✋", "Pegar ou guardar o escudo" }, { "🗺️", "Mapa" }, { "🌳", "Árvore de habilidades" }, { "🎒", "Perfil: atributos, armas e roupas" }, { "☰", "Pausa, amigos, missões e voltar para casa" } }
	function J.comandos()
		return U.pc and TECLAS or TOQUE
	end
	function J.ajuda(corpo0, jan)
		local p = E.painel(corpo0, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), "GUIA")
		p.AnchorPoint = Vector2.new(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = Vector2.new(780, 2000) })
		local corpo = novo("Frame", p, { Position = UO(14, 36), Size = U2(1, -20, 1, -44), BackgroundTransparency = 1 })
		local _, linha, tit = rola(corpo)
		local function lista(L)
			for _, a in L do
				local q = linha(30)
				texto(q, a[1], UO(10, 0), U2(0.34, -14, 1, 0), 13, 0xffd060, forte)
				texto(q, a[2], U2(0.34, 0, 0, 0), U2(0.66, -8, 1, 0), 12, CREME)
			end
		end
		local q0 = linha(44)
		botao(q0, "🎓 Treinar os botões", UO(4, 4), U2(0.5, -8, 0, 36), 14, function()
			U.treina()
		end, 0xb8600f)
		if Dados.MISSOES[U.estado().missao].i == "fim" then
			botao(q0, "🎬 Rever o final", U2(0.5, 4, 0, 4), U2(0.5, -8, 0, 36), 14, function()
				U.verFinal()
			end, 0x4a2a7a)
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
			end, i <= feito and 0x1f5a3e or ab and 0xb8600f or 0x3a2510)
			b.LayoutOrder = i
		end
		jan.atualiza = function() end
	end
	function J.venceu(corpo, jan, L)
		texto(corpo, "Vitória!", U2(0, 0, 0.14, 0), U2(1, 0, 0, 44), 36, 0xffe08a, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB })
		texto(corpo, "+" .. L[3] .. " moedas", U2(0, 0, 0.14, 50), U2(1, 0, 0, 26), 18, 0xffd860, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB })
		if L[4] == 1 then
			botao(corpo, L[1] == 0 and "Próxima fase" or "Próximo andar", U2(0.5, -200, 0.62, 0), UO(190, 48), 16, function()
				if U.pede("entra", L[1], L[2] + 1) then
					U.fecha()
				end
			end, 0xb8600f)
		end
		botao(corpo, "Sair", U2(0.5, L[4] == 1 and 10 or -95, 0.62, 0), UO(190, 48), 16, function()
			U.pede("saiSala")
			U.fecha()
		end, 0x24305f)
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
			end, 0xb8600f)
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
		b("🪙 +1000 moedas", 0xb8600f, "moedas")
		b("⭐ +1 Maestria", 0xb8600f, "maestria")
		b("⛓️ +20 materiais", 0xb8600f, "mats")
		b("❤️ Vida e poderes", 0xb8600f, "vida")
		b("🗼 Abrir torres", 0xb8600f, "torres")
		b("🌗 +6 horas", 0xb8600f, "hora")
		for i, q in Dados.REINOS do
			b(q.ic .. " " .. q.n, 0x24305f, "ir", i)
		end
		for i, q in Dados.REINOS do
			b("👑 Chefe de " .. q.n, 0xa8242a, "chefe", i)
		end
		for id, q in Dados.RACAS do
			b(q.ic .. " " .. q.n, 0x1f5a3e, "raca", id)
		end
		for id, q in Dados.CLASSES do
			b(q.ic .. " " .. q.n, 0x4a3a6a, "classe", id)
		end
		jan.atualiza = function() end
	end
	return J
end
return J
