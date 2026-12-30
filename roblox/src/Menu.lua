-- Tela inicial, pausa, personagem, configurações, missões, honra, amigos, aviso de problema e a chegada
local Players = game:GetService("Players")
local TS = game:GetService("TweenService")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local Efeitos = require(script.Parent.Efeitos)
local Camera = require(script.Parent.Camera)
local Luz = require(script.Parent.Luz)
local Musica = require(script.Parent.Musica)
local E = require(script.Parent.Estilo)
local Boneco = require(script.Parent.Boneco)
local hx = Dados.hx
local V3, V2, U2, UO = Vector3.new, Vector2.new, UDim2.new, UDim2.fromOffset
local novo, quadro, texto, botao = E.novo, E.quadro, E.texto, E.botao
local M: any = { aberto = nil, cena = nil }
local eu = Players.LocalPlayer
local MEIO = { TextXAlignment = Enum.TextXAlignment.Center }

local NOVID = {
	{ "🌀", "11 masmorras com baús", "Portais pequenos em cada reino. O baú grande guarda armas raras" },
	{ "🔨", "A obra da Torre de Valdoria", "Ela está em ruínas. Ajude o Mestre Prumo a levantar tudo" },
	{ "⚜️", "Evolução: Paladino", "O Berserker que protege a chama ganha três técnicas de luz" },
	{ "🧪", "A Bruxa troca raça e classe", "Traga os itens dos guardiões das torres e beba a poção" },
	{ "🎬", "O fim da história", "Um final novo, e depois dele o mapa inteiro é seu" },
	{ "🐇", "Reinos mais vivos", "Carroças na estrada, bichos no mato, fumaça nos vulcões" },
}

-- escolhe de que lado a câmera olha o personagem: o mais livre
local par = RaycastParams.new()
par.FilterType = Enum.RaycastFilterType.Exclude
local function ladoLivre(c: Model, r: BasePart, longe: number, fundo: Vector3?): number
	par.FilterDescendantsInstances = { c }
	local base = math.atan2(-r.CFrame.LookVector.X, -r.CFrame.LookVector.Z)
	local mel, nota = base, -1e9
	for i = 0, 15 do
		local a = base + i * math.pi / 8
		local d = V3(math.sin(a), 0, math.cos(a))
		local f = workspace:Raycast(r.Position + V3(0, 2, 0), d * longe, par)
		local t = workspace:Raycast(r.Position + V3(0, 3, 0), d * -60, par)
		local n = (f and f.Distance or longe) * 3 + (t and t.Distance or 60) - math.min(i, 16 - i) * 0.4
		if fundo then
			-- de preferência com o vulcão lá atrás
			n -= d:Dot(((fundo - r.Position) * V3(1, 0, 1)).Unit) * 30
		end
		if n > nota then
			mel, nota = a, n
		end
	end
	return mel
end

function M.monta(U: any)
	local gui = U.gui
	local J = U.telas

	-- ========== tela inicial ==========
	function M.titulo(fnJogar)
		if M.aberto then
			M.aberto:Destroy()
		end
		local t = gui.AbsoluteSize
		local k = math.clamp(math.min(t.Y / 440, t.X / 1000), 0.6, 1.25)
		local e = U.estado()
		local f = novo("Frame", gui, { Name = "Titulo", Position = UO(0, -80), Size = U2(1, 0, 1, 80), BackgroundTransparency = 1, ZIndex = 25, Active = true })
		M.aberto = f
		local esc = quadro(f, UO(0, 0), UDim2.fromScale(0.62, 1), 0x0c0a1c, 0)
		novo("UIGradient", esc, { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.45, 0.4), NumberSequenceKeypoint.new(1, 1) }) })
		local baixo = quadro(f, UDim2.fromScale(0, 0.72), UDim2.fromScale(1, 0.28), 0x0c0a1c, 0)
		novo("UIGradient", baixo, { Rotation = 90, Transparency = NumberSequence.new(1, 0.25) })
		local m = novo("Frame", f, { AnchorPoint = V2(0, 0.5), Position = U2(0.05, 0, 0.5, 40), Size = UO(330 * k, 345 * k), BackgroundTransparency = 1 })
		texto(m, "L e g e n d s   o f", UO(6 * k, 0), UO(320 * k, 24 * k), 18 * k, 0xf4ead0, { FontFace = E.SERB })
		local gr = texto(m, "Eternia", UO(0, 18 * k), UO(340 * k, 86 * k), 74 * k, 0xffffff, { FontFace = E.SERB, TextWrapped = false })
		novo("UIGradient", gr, { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, hx(0xfff0b8)), ColorSequenceKeypoint.new(0.5, hx(0xf0b850)), ColorSequenceKeypoint.new(1, hx(0xb8681c)) }) })
		local L = 310 * k
		local function some_()
			if M.aberto == f then
				M.aberto = nil
				Camera.cena = nil
			end
			f:Destroy()
		end
		local function jogar(depois: string?)
			return function()
				some_()
				Efeitos.som("bom", nil, 0.4, 0.8)
				fnJogar(depois)
			end
		end
		local cap = E.CAP[E.capitulo(e.missao)]
		local bJ = E.torto(m, "", UO(0, 112 * k), L, 74 * k, 30 * k, jogar(), 0xf09a28, 0xb8560c, 0xffd070)
		bJ.Name = "Jogar"
		texto(bJ, "Jogar", UO(26 * k, 6 * k), UO(200 * k, 40 * k), 31 * k, 0xffffff, { FontFace = E.SERI, TextStrokeTransparency = 0.7, ZIndex = 4 })
		texto(bJ, "Capítulo " .. E.capitulo(e.missao) .. ": " .. E.titulo(cap), UO(26 * k, 46 * k), UO(L - 40 * k, 18 * k), 13 * k, 0xfff0d0, { FontFace = E.SERI, ZIndex = 4 })
		local grupos = {}
		local function grupo()
			local g = novo("Frame", m, { Position = UO(0, 196 * k), Size = UO(L, 230 * k), BackgroundTransparency = 1 })
			table.insert(grupos, g)
			return g
		end
		local function mostra(i)
			for j, g in grupos do
				g.Visible = i == j
			end
		end
		local a = grupo()
		E.torto(a, "⚔️ Arena", UO(0, 0), L, 42 * k, 16 * k, jogar("arena"), 0x7a1c22, 0x4a1016, 0xb87a5a, 0.08)
		E.torto(a, "👥 Jogar com amigos", UO(0, 52 * k), L, 42 * k, 16 * k, jogar("amigos"), 0x1c5a40, 0x0f3826, 0x6aa87a, 0.08)
		local function meio(g, i, l, t_, fn)
			E.torto(g, t_, UO((i - 1) * (L / 2 + 2 * k), l * 48 * k), L / 2 - 2 * k, 40 * k, 14 * k, fn, 0x2c1f42, 0x1a1228, 0x6a5a7a, 0.12)
		end
		meio(a, 1, 2.2, "Personagem", jogar("perso"))
		meio(a, 2, 2.2, "Opções", function()
			mostra(2)
		end)
		local b = grupo()
		meio(b, 1, 0, "Configurações", jogar("config"))
		meio(b, 2, 0, "Progresso", jogar("missoes"))
		meio(b, 1, 1, "Avisar problema", jogar("problema"))
		meio(b, 2, 1, "Guia", jogar("ajuda"))
		E.novo("TextButton", b, { Text = "‹ Voltar", Position = UO(0, 98 * k), Size = UO(L, 34 * k), BackgroundTransparency = 1, TextSize = 15 * k, TextColor3 = hx(E.CREME), FontFace = E.SERI }).Activated:Connect(function()
			mostra(1)
		end)
		mostra(1)
		-- novidades, à direita
		if t.X > 620 then
			local w = 236 * math.max(k, 0.8)
			local px = math.max(11, 12.5 * k)
			local n = t.Y < 480 and 4 or #NOVID
			local h = px * 3.9
			local p = quadro(f, U2(0.95, -w, 0.5, 40), UO(w, 36 * k + 8 + n * h), 0x120e20, 0.22, 2)
			p.AnchorPoint = V2(0, 0.5)
			quadro(p, UO(0, 0), U2(1, 0, 0, 2), 0xe0a840)
			texto(p, "Novidades", UO(12, 8), U2(1, -20, 0, 20), px + 2, 0xf0c060, E.forte)
			for i = 1, n do
				local q = NOVID[i]
				local y = 32 * k + 6 + (i - 1) * h
				texto(p, q[1], UO(8, y), UO(26, 24), px + 6, nil, MEIO)
				texto(p, q[2], UO(40, y), U2(1, -46, 0, px * 1.25), px, nil, { FontFace = E.SERB, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
				texto(p, q[3], UO(40, y + px * 1.3), U2(1, -46, 0, px * 2.4), px - 1.5, 0xd0c4b0, { TextYAlignment = Enum.TextYAlignment.Top })
			end
		end
		texto(f, "Grátis · o seu progresso fica salvo na sua conta do Roblox", U2(0.35, 0, 1, -26), U2(0.6, 0, 0, 18), 11, 0xd8ccb8, { TextXAlignment = Enum.TextXAlignment.Right, TextStrokeTransparency = 0.6 })
		-- a câmera fica na frente do personagem
		local lado: number? = nil
		local t0 = os.clock()
		Camera.cena = function(c, r)
			if not c or not r then
				return nil
			end
			if not lado then
				local v = Mapa.ponto(1, V3(-150, 0, -250))
				lado = ladoLivre(c, r, 13, (v - r.Position).Magnitude < 500 and v or nil)
			end
			local s = lado :: number + math.sin((os.clock() - t0) * 0.22) * 0.09
			local d = V3(math.sin(s), 0, math.cos(s))
			return CFrame.lookAt(r.Position + d * 9.5 + V3(0, 1.6, 0), r.Position + V3(0, 0.7, 0)), 52
		end
	end

	-- ========== pausa ==========
	function M.pausa()
		local t = gui.AbsoluteSize
		local e = U.estado()
		local L = {
			{ "⚔️ Arena", U.arena }, { "👥 Jogar com amigos", "amigos" }, { "👤 Personagem", "perso" }, { "📜 Missões", "missoes" }, { "⚖️ Honra", "honra" }, { "🗺️ Mapa", "mapa" },
			{ "🌳 Habilidades", "tecnicas" }, { "⚙️ Configurações", "config" }, { "⌨️ Controles", "ajuda" }, { "💾 Salvar jogo", U.salvar }, { "🛠️ Avisar problema", "problema" }, { "🏠 Voltar para casa", U.casa },
		}
		if e.dono then
			table.insert(L, { "👑 Painel do dono", "dono" })
		end
		table.insert(L, { "🚪 Sair", U.titulo })
		local lin = math.ceil(#L / 2)
		local baixo = t.Y < 480
		local alt = baixo and math.floor((t.Y - 96) / (lin + 1)) - 5 or 40
		local w = math.min(420, t.X - 20)
		local fu = novo("TextButton", gui, { Text = "", AutoButtonColor = false, Position = UO(0, -80), Size = U2(1, 0, 1, 80), BackgroundColor3 = hx(0x000000), BackgroundTransparency = 0.45, ZIndex = 11 })
		local p = E.painel(fu, U2(0.5, -w / 2, 0.5, 40), UO(w, 52 + (lin + 1) * (alt + 7) + 8))
		p.AnchorPoint = V2(0, 0.5)
		texto(p, "J O G O   P A U S A D O", UO(0, 10), U2(1, 0, 0, 24), 17, 0xf0b850, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		botao(p, "▶ Continuar", UO(16, 44), U2(1, -32, 0, alt), 14, U.fecha)
		for i, q in L do
			local x = (i - 1) % 2
			local y = 44 + (math.floor((i - 1) / 2) + 1) * (alt + 7)
			botao(p, q[1], U2(x * 0.5, x == 0 and 16 or 5, 0, y), U2(0.5, -21, 0, alt), 13, function()
				if type(q[2]) == "string" then
					U.abre(q[2])
				else
					U.fecha();
					(q[2] :: any)()
				end
			end)
		end
		return fu
	end

	-- ========== missões: modo história ==========
	function J.missoes(corpo, jan)
		local e = U.estado()
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), "MISSÕES")
		p.AnchorPoint = V2(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = V2(780, 2000) })
		local d = novo("Frame", p, { Position = UO(14, 36), Size = U2(1, -20, 1, -44), BackgroundTransparency = 1 })
		local _, linha, tit = E.rola(d)
		tit("📖 MODO HISTÓRIA")
		local ms = Dados.MISSOES[e.missao]
		local atual = E.capitulo(e.missao)
		for i, n in E.CAP do
			if i == atual then
				local q = linha(66, 0x5a3410)
				texto(q, "▶ Capítulo " .. i .. ": " .. n, UO(10, 5), U2(1, -20, 0, 20), 15, 0xffcf60, E.forte)
				texto(q, ms.t .. (e.alvo and " (" .. e.conta .. "/" .. e.alvo .. ")" or ""), UO(10, 25), U2(1, -20, 0, 18), 13)
				texto(q, ms.p and "Prêmio: " .. ms.p[1] .. " moedas e " .. ms.p[2] .. " de treino" or "A história continua…", UO(10, 44), U2(1, -20, 0, 16), 12, 0xd8c8a8)
			else
				texto(linha(28), i < atual and "✓ Capítulo " .. i .. ": " .. n or "🔒 Capítulo " .. i .. ": ???", UO(10, 0), U2(1, -20, 1, 0), 13, i < atual and 0xc8e0a8 or 0x9a7a44, E.forte)
			end
		end
		tit("Caminho do " .. Dados.CLASSES[e.classe].n)
		local esp = nil
		for _, s in Dados.ESPEC[e.classe] do
			if s.id == e.esp then
				esp = s
			end
		end
		texto(linha(34), esp and esp.ic .. " Você segue o caminho: " .. esp.n or e.maestria >= Dados.ESPEC_MAESTRIA and "Escolha o seu caminho na Árvore de Habilidades." or "Os caminhos abrem na Maestria " .. Dados.ESPEC_MAESTRIA .. ".", UO(10, 0), U2(1, -20, 1, 0), 13)
		tit("Pedidos dos reinos")
		for k, q in Dados.PEDIDOS do
			local v = e.ped["r" .. k]
			texto(linha(30), (v == -1 and "✓ " or v and "▶ " or "· ") .. q.qn .. " · " .. q.npc .. ", em " .. Dados.REINOS[k].n .. (v and v >= 0 and " (" .. v .. "/" .. q.q .. ")" or ""), UO(10, 0), U2(1, -20, 1, 0), 13, v == -1 and 0xc8e0a8 or nil)
		end
		tit("Torres e portal")
		for k = 1, 9 do
			local v = e.torres["t" .. k] or 0
			texto(linha(28), (v >= 15 and "🌟 " or "🗼 ") .. Dados.TORRES[k].n .. ": " .. v .. "/15", UO(10, 0), U2(1, -20, 1, 0), 13, v >= 15 and 0xffe08a or nil)
		end
		texto(linha(28), "🌀 Portal das Dez Fases: " .. e.fases .. "/10", UO(10, 0), U2(1, -20, 1, 0), 13)
		local ob = Dados.OBRA[e.obra and e.obra.s or 0]
		tit("A Torre de Valdoria")
		texto(linha(30), Dados.obraPronta(e) and "✓ A torre está de pé" or ob and ob.ic .. " " .. ob.t .. " (" .. Dados.obraFeito(e) .. "/" .. ob.q .. ")" or "Fale com o Mestre Prumo, nas ruínas de Valdoria", UO(10, 0), U2(1, -20, 1, 0), 13, Dados.obraPronta(e) and 0xc8e0a8 or nil)
		tit("🌀 Masmorras")
		for _, q in Dados.MASM do
			local v = e.mas[q.id]
			texto(linha(28), (v and "✓ " or "· ") .. q.n .. " · " .. (q.k == 0 and "Região Central" or Dados.REINOS[q.k].n) .. " · Maestria " .. q.rec, UO(10, 0), U2(1, -20, 1, 0), 13, v and 0xc8e0a8 or nil)
		end
		tit("Caçada das Raças")
		for k = 2, 9 do
			local q = Dados.RELQ[k]
			local s = {}
			for a, it in q.it do
				s[a] = (e.itr[k .. "_" .. a] and "✔ " or "✘ ") .. it[2]
			end
			texto(linha(28), Dados.RACAS[q.r].ic .. " " .. Dados.RACAS[q.r].n .. ": " .. table.concat(s, " · "), UO(10, 0), U2(1, -20, 1, 0), 12)
		end
		if e.classe == "guerreiro" then
			tit("⚜️ Evolução: Paladino")
			for _, q in Dados.reqPaladino(e) do
				texto(linha(26), (q[2] and "✔ " or "✘ ") .. q[1] .. (q[2] and "" or " (" .. q[3] .. ")"), UO(10, 0), U2(1, -20, 1, 0), 13, q[2] and 0xc8e0a8 or nil)
			end
		end
		tit("Lembranças")
		if #e.lembra == 0 then
			texto(linha(30), "Você ainda não lembra de nada. Comece falando com o Chefe da Aldeia.", UO(10, 0), U2(1, -20, 1, 0), 13)
		end
		for _, l in e.lembra do
			texto(linha(40), "· " .. l, UO(10, 0), U2(1, -20, 1, 0), 13, 0xe8d8ff)
		end
		jan.atualiza = function() end
	end

	-- ========== honra em cada reino ==========
	local function posto(h: number): string
		return h >= 200 and "Herói" or h >= 120 and "Honrado" or h >= 60 and "Respeitado" or h >= 20 and "Conhecido" or "Desconhecido"
	end
	function J.honra(corpo, jan)
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), "HONRA NOS NOVE REINOS")
		p.AnchorPoint = V2(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = V2(780, 520) })
		local d = novo("Frame", p, { Position = UO(14, 36), Size = U2(1, -20, 1, -44), BackgroundTransparency = 1 })
		local _, linha = E.rola(d)
		local L = {}
		for i, r in Dados.REINOS do
			local q = linha(30)
			texto(q, r.ic, UO(4, 0), UO(30, 30), 17, nil, MEIO)
			local t = texto(q, "", UO(42, 0), U2(0.4, -42, 1, 0), 13)
			local b = quadro(q, U2(0.4, 6, 0.5, -5), U2(0.6, -122, 0, 10), 0x0a0604, 0)
			E.borda(b, 0xc8a878, 1, 0.3)
			local ch = quadro(b, UO(0, 0), UDim2.fromScale(0, 1), 0xe09a28)
			local s = texto(q, "", U2(1, -112, 0, 0), UO(108, 30), 13, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Right })
			L[i] = function(e)
				local h = e.hr and e.hr["r" .. i] or 0
				t.Text = r.n .. " · Honra " .. h
				ch.Size = UDim2.fromScale(math.clamp(h / 200, 0, 1), 1)
				s.Text = posto(h)
			end
		end
		local tT = texto(linha(44), "", UO(8, 0), U2(1, -16, 1, 0), 12, 0xd8c8a8)
		function jan.atualiza()
			local e = U.estado()
			for _, f in L do
				f(e)
			end
			tT.Text = "Honra total: " .. e.honra .. ". Ela cresce com missões, chefes, pedidos e compras, no reino em que você está."
		end
	end

	-- ========== amigos ==========
	function J.amigos(corpo, jan)
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), "JOGAR COM AMIGOS")
		p.AnchorPoint = V2(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = V2(640, 520) })
		local d = novo("Frame", p, { Position = UO(14, 36), Size = U2(1, -20, 1, -44), BackgroundTransparency = 1 })
		local _, linha, tit = E.rola(d)
		tit("Neste servidor")
		local n = 0
		for _, pl in Players:GetPlayers() do
			if pl ~= eu then
				n += 1
				local q = linha(42)
				texto(q, pl.DisplayName, UO(10, 0), U2(1, -120, 1, 0), 14, nil, E.forte)
				botao(q, "Ir junto", U2(1, -104, 0, 5), UO(96, 32), 13, function()
					if U.pede("junto", pl.Name) then
						U.fecha()
					end
				end, E.VERDE)
			end
		end
		if n == 0 then
			texto(linha(40), "Ninguém ainda. Chame os amigos para o mesmo servidor!", UO(10, 0), U2(1, -20, 1, 0), 13)
		end
		tit("Como jogar só com os amigos")
		texto(linha(66), "Na página do jogo, no Roblox, abra Servidores e crie um servidor privado. Mande o link para os amigos: todos entram no mesmo mundo e lutam juntos.", UO(10, 0), U2(1, -20, 1, 0), 13)
		tit("Lutar um contra o outro")
		local q = linha(50)
		texto(q, "Na Arena, na Região Central, vale jogador contra jogador.", UO(10, 0), U2(1, -140, 1, 0), 13)
		botao(q, "⚔️ Ir para a Arena", U2(1, -130, 0, 6), UO(122, 38), 12, function()
			U.fecha()
			U.arena()
		end, E.VERM)
		jan.atualiza = function() end
	end

	-- ========== configurações ==========
	local cfg = { som = 0.8, mus = 0.7, mouse = 0.5, inv = false, graf = 3 }
	local GRAF = { "Leve", "Médio", "Alto" }
	local function aplica()
		Efeitos.volume = cfg.som
		Musica.poeVolume(cfg.mus)
		Camera.sens = 0.3 + cfg.mouse * 1.4
		Camera.inverte = cfg.inv
		Luz.nivel(cfg.graf)
	end
	local sujo = 0
	local function guarda()
		aplica()
		sujo += 1
		local meu = sujo
		task.delay(1.5, function()
			if meu == sujo then
				U.pede("cfg", cfg.som, cfg.mouse, cfg.inv, cfg.graf, cfg.mus)
			end
		end)
	end
	function M.recebeCfg(c)
		if type(c) == "table" and sujo == 0 then
			cfg.som, cfg.mouse, cfg.inv, cfg.graf = c.som or 0.8, c.mouse or 0.5, c.inv == true, c.graf or 3
			cfg.mus = c.mus or 0.7
			aplica()
		end
	end
	function J.config(corpo, jan)
		local baixo = gui.AbsoluteSize.Y < 480
		local a = E.painel(corpo, UDim2.fromScale(0, 0), U2(0.34, -8, 1, 0))
		texto(a, "Jogo pausado", UO(0, 8), U2(1, 0, 0, 22), 16, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		local d = novo("Frame", a, { Position = UO(12, 38), Size = U2(1, -18, 1, -46), BackgroundTransparency = 1 })
		local r = E.rola(d)
		local n = 0
		local function b(t, fn)
			n += 1
			local o = botao(r, t, UO(0, 0), U2(1, -8, 0, baixo and 34 or 38), 13, nil)
			o.LayoutOrder = n
			o.Activated:Connect(function()
				fn(o)
			end)
			return o
		end
		b("💾 Salvar jogo", U.salvar)
		b("Gráficos: " .. GRAF[cfg.graf], function(o)
			cfg.graf = cfg.graf % 3 + 1
			o.Text = "Gráficos: " .. GRAF[cfg.graf]
			guarda()
		end)
		if U.pc then
			b("Olhar para cima e para baixo: " .. (cfg.inv and "invertido" or "normal"), function(o)
				cfg.inv = not cfg.inv
				o.Text = "Olhar para cima e para baixo: " .. (cfg.inv and "invertido" or "normal")
				guarda()
			end)
		end
		b("⌨️ Ver todos os controles", function()
			U.abre("ajuda")
		end)
		b("🏠 Voltar para casa", function()
			U.fecha()
			U.casa()
		end)
		b("🛠️ Avisar problema", function()
			U.abre("problema")
		end)
		b("🚪 Sair", function()
			U.fecha()
			U.titulo()
		end)
		local p = E.painel(corpo, UDim2.fromScale(0.34, 0), UDim2.fromScale(0.66, 1))
		texto(p, "Configurações", UO(0, 8), U2(1, 0, 0, 22), 16, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		local y = 38
		if Musica.tem() then
			E.desliza(p, "🎵 Música", UO(16, y), U2(1, -32, 0, 30), cfg.mus, function(v)
				return math.floor(v * 100 + 0.5) .. "%"
			end, function(v)
				cfg.mus = v
				guarda()
			end)
			y += 34
		end
		E.desliza(p, "🔊 Sons", UO(16, y), U2(1, -32, 0, 30), cfg.som, function(v)
			return math.floor(v * 100 + 0.5) .. "%"
		end, function(v)
			cfg.som = v
			guarda()
		end)
		y += 34
		if U.pc then
			E.desliza(p, "🖱️ Mouse", UO(16, y), U2(1, -32, 0, 30), cfg.mouse, function(v)
				return math.floor((0.3 + v * 1.4) * 100 + 0.5) .. "%"
			end, function(v)
				cfg.mouse = v
				guarda()
			end)
			y += 34
		end
		local q = novo("Frame", p, { Position = UO(14, y + 4), Size = U2(1, -20, 1, -y - 12), BackgroundTransparency = 1 })
		local _, linha = E.rola(q)
		for _, c in J.comandos() do
			local l = linha(30)
			l.BackgroundTransparency = 1
			texto(l, c[2], UO(4, 0), U2(0.64, -8, 1, 0), 12)
			local v = texto(l, c[1], UDim2.fromScale(0.64, 0.06), UDim2.fromScale(0.36, 0.88), 12, nil, { TextXAlignment = Enum.TextXAlignment.Center, BackgroundTransparency = 0, BackgroundColor3 = hx(E.MARROM) })
			E.canto(v, 4)
			E.borda(v, E.OURO, 1, 0.4)
		end
		jan.atualiza = function() end
	end

	-- ========== avisar problema ==========
	local TIPOS = { "Fiquei preso", "Não dá para clicar", "Visual estranho", "O jogo travou", "Outro" }
	function J.problema(corpo, jan)
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1), "🛠️ AVISAR PROBLEMA")
		p.AnchorPoint = V2(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = V2(640, 380) })
		texto(p, "Conte o que aconteceu. O aviso vai direto para quem conserta o jogo. Não escreva o seu nome nem dados pessoais.", UO(16, 34), U2(1, -32, 0, 34), 12, 0xd8c8a8)
		local tipo, bs = 5, {}
		local g = novo("Frame", p, { Position = UO(16, 72), Size = U2(1, -32, 0, 34), BackgroundTransparency = 1 })
		local function pinta()
			for i, b in bs do
				b.BackgroundColor3 = hx(i == tipo and E.LARANJA or E.MARROM)
			end
		end
		for i, t in TIPOS do
			bs[i] = botao(g, t, U2((i - 1) / 5, 0, 0, 0), U2(1 / 5, -6, 1, 0), 11, function()
				tipo = i
				pinta()
			end)
		end
		pinta()
		local cx = novo("TextBox", p, { Name = "Texto", Position = UO(16, 114), Size = U2(1, -32, 1, -172), BackgroundColor3 = hx(0x140c06), BackgroundTransparency = 0.1, Text = "", PlaceholderText = "Escreva aqui…", PlaceholderColor3 = hx(0x9a8a70), TextColor3 = hx(E.CREME), TextSize = 14, FontFace = E.SER, TextWrapped = true, MultiLine = true, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
		novo("UIPadding", cx, { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) })
		E.borda(cx, E.OURO, 1, 0.5)
		local b
		b = botao(p, "Enviar aviso", U2(0, 16, 1, -50), U2(1, -32, 0, 40), 15, function()
			b.Text = "Enviando…"
			local ok, msg = U.pede("problema", TIPOS[tipo], cx.Text)
			b.Text = ok and "✓ Aviso enviado. Obrigado!" or msg or "Não deu para enviar agora"
			if ok then
				cx.Text = ""
			end
		end, E.LARANJA)
		jan.atualiza = function() end
	end

	-- ========== personagem ==========
	-- mesmo desenho do site: abas à esquerda, boneco no meio, escolhas à direita
	local CORTES, CORES = { "Curto", "Comprido", "Coque", "Careca" }, { "Castanho", "Preto", "Mel", "Loiro", "Ruivo", "Grisalho" }
	function M.personagem(f, esc, novoP: boolean, fim)
		local t = gui.AbsoluteSize
		local baixo = t.Y < 480
		local e0 = quadro(f, UO(0, 0), UDim2.fromScale(0.31, 1), 0x120d22, 0.06)
		local e1 = quadro(f, UDim2.fromScale(0.64, 0), UDim2.fromScale(0.36, 1), 0x120d22, 0.06)
		for _, x in { 0.31, 0.64 } do
			local l = quadro(f, U2(x, -1, 0.5, 0), UO(2, t.Y * 1.3), 0xe0a840)
			l.AnchorPoint = V2(0.5, 0.5)
			l.Rotation = 2.2
			l.ZIndex = 4
		end
		texto(e0, "Personagem", UO(18, 8), U2(1, -24, 0, 30), baixo and 19 or 24, 0xf0d080, E.forte)
		local vit = U.vitrine(f, UDim2.fromScale(0.31, 0), UDim2.fromScale(0.33, 1))
		vit.v.BackgroundTransparency = novoP and 0.1 or 1
		vit.v.BackgroundColor3 = hx(0x5a86b0)
		vit.v.ZIndex = 2
		e0.ZIndex, e1.ZIndex = 3, 3
		local function mostraB()
			local cl = Dados.CLASSES[esc.classe]
			vit.mostra({ raca = esc.raca, roupa = novoP and cl.roupa or esc.roupa, arma = novoP and cl.arma or esc.arma, cabelo = esc.cabelo, corte = esc.corte })
		end
		local dir = novo("Frame", e1, { Position = UO(16, 46), Size = U2(1, -30, 1, -110), BackgroundTransparency = 1 })
		local abas, pinta = {}, nil :: any
		local ABAS = { "Raça", "Classe", "Visual" }
		local PONTOS = { "Vida", "Dano", "Velocidade", "Defesa", "Mana" }
		local aba = novoP and 2 or 3
		local function desenha()
			dir:ClearAllChildren()
			for i, b in abas do
				b.BackgroundTransparency = i == aba and 0 or 1
				b.TextColor3 = hx(i == aba and 0xffffff or 0xc8bcae)
			end
			if aba == 1 then
				local R = Dados.RACAS[esc.raca]
				texto(dir, R.ic .. " " .. R.n, UO(0, 0), U2(1, 0, 0, 28), 20, 0xffd060, E.forte)
				texto(dir, R.d, UO(0, 32), U2(1, 0, 0, 44), 13, nil, { TextYAlignment = Enum.TextYAlignment.Top })
				for i, n in PONTOS do
					local y = 84 + (i - 1) * (baixo and 24 or 32)
					texto(dir, n .. "  " .. R.a[i], UO(0, y), U2(0.46, 0, 0, 20), 13, nil, E.forte)
					local b = quadro(dir, U2(0.46, 0, 0, y + 6), U2(0.54, 0, 0, 8), 0x0a0812, 0, 4)
					quadro(b, UO(0, 0), UDim2.fromScale(R.a[i] / 100, 1), 0xe08a28, 0, 4)
				end
				texto(dir, "A raça sai na roleta e não muda.", UO(0, 90 + 5 * (baixo and 24 or 32)), U2(1, 0, 0, 18), 12, 0xb8acb8)
			elseif aba == 2 then
				if novoP then
					local g = novo("ScrollingFrame", dir, { Size = U2(1, 0, 1, -48), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
					novo("UIGridLayout", g, { CellSize = U2(0.5, -7, 0, baixo and 32 or 38), CellPadding = UO(5, 6), SortOrder = Enum.SortOrder.LayoutOrder })
					local dC = texto(dir, Dados.CLASSES[esc.classe].d, U2(0, 0, 1, -44), U2(1, 0, 0, 44), 12, 0xe0d4c0, { TextYAlignment = Enum.TextYAlignment.Top })
					local bs = {}
					local function p()
						for id, b in bs do
							b.BackgroundColor3 = hx(id == esc.classe and E.LARANJA or E.ROXO)
						end
						dC.Text = Dados.CLASSES[esc.classe].d
					end
					for i, id in Dados.ORDEM_CLASSES do
						local b = botao(g, Dados.CLASSES[id].ic .. " " .. Dados.CLASSES[id].n, UO(0, 0), UO(0, 0), 13, function()
							esc.classe = id
							p()
							mostraB()
						end, E.ROXO)
						b.LayoutOrder = i
						bs[id] = b
					end
					p()
				else
					local C = Dados.CLASSES[esc.classe]
					texto(dir, C.ic .. " " .. C.n, UO(0, 0), U2(1, 0, 0, 28), 20, 0xffd060, E.forte)
					texto(dir, C.d, UO(0, 34), U2(1, 0, 0, 90), 13, nil, { TextYAlignment = Enum.TextYAlignment.Top })
				end
			else
				local y = 0
				texto(dir, "Cabelo (estilo)", UO(0, y), U2(1, 0, 0, 20), 13)
				local q = quadro(dir, UO(0, y + 22), U2(1, 0, 0, 36), 0x1c1630, 0.1, 4)
				local tC = texto(q, CORTES[esc.corte], UO(40, 0), U2(1, -80, 1, 0), 14, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
				local function gira(s)
					esc.corte = (esc.corte - 1 + s) % #CORTES + 1
					tC.Text = CORTES[esc.corte]
					mostraB()
				end
				botao(q, "‹", UO(0, 0), UO(38, 36), 20, function()
					gira(-1)
				end, E.ROXO)
				botao(q, "›", U2(1, -38, 0, 0), UO(38, 36), 20, function()
					gira(1)
				end, E.ROXO)
				y += 70
				texto(dir, "Cabelo (cor)", UO(0, y), U2(1, 0, 0, 20), 13)
				local bs = {}
				local function p()
					for i, b in bs do
						b.B.Color = hx(i == esc.cabelo and 0xffe090 or 0x5a4a6a)
						b.B.Thickness = i == esc.cabelo and 3 or 1.5
					end
				end
				for i, n in CORES do
					local b = novo("TextButton", dir, { Name = n, Text = "", Position = UO((i - 1) * 38 + 3, y + 26), Size = UO(28, 28), BackgroundColor3 = hx(Boneco.CABELOS[i]) })
					E.canto(b, 14)
					E.borda(b, 0x5a4a6a, 1.5).Name = "B"
					b.Activated:Connect(function()
						esc.cabelo = i
						p()
						mostraB()
					end)
					bs[i] = b
				end
				p()
				botao(dir, "🎲 Aleatório", UO(0, y + 72), U2(1, 0, 0, 38), 14, function()
					esc.corte, esc.cabelo = math.random(#CORTES), math.random(#CORES)
					desenha()
					mostraB()
				end, E.ROXO)
			end
		end
		for i, n in ABAS do
			local b = botao(e0, n, UO(16, (baixo and 46 or 60) + (i - 1) * (baixo and 40 or 48)), U2(1, -40, 0, baixo and 34 or 40), 16, function()
				aba = i
				desenha()
			end, E.LARANJA)
			b.TextXAlignment = Enum.TextXAlignment.Left
			novo("UIPadding", b, { PaddingLeft = UDim.new(0, 12) })
			b:FindFirstChildOfClass("UIStroke").Transparency = 0.7
			abas[i] = b
		end
		local bF
		bF = botao(e1, novoP and "COMEÇAR A AVENTURA" or "Salvar visual", U2(0, 16, 1, -56), U2(1, -30, 0, 44), 15, function()
			fim(bF)
		end, E.LARANJA)
		if not novoP then
			botao(e1, "Voltar ✕", U2(1, -104, 0, 8), UO(90, 32), 14, U.fecha, E.VERM)
		end
		desenha()
		mostraB()
		return vit
	end

	-- ========== a chegada: cai do céu como uma estrela ==========
	function M.chega(fim)
		local c = eu.Character
		local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not c or not r then
			fim()
			return
		end
		local base = r.Position - V3(0, 3, 0)
		local a = ladoLivre(c, r, 26)
		local cam = base + V3(math.sin(a) * 26, 9, math.cos(a) * 26)
		local ini = base + V3(math.sin(a + 3.6) * 90, 130, math.cos(a + 3.6) * 90)
		local tela = novo("Frame", gui, { Name = "Chegada", Position = UO(0, -80), Size = U2(1, 0, 1, 80), BackgroundTransparency = 1, ZIndex = 24 })
		for _, y in { 0, 0.88 } do
			quadro(tela, UDim2.fromScale(0, y), UDim2.fromScale(1, 0.12), 0x000000)
		end
		local leg = texto(tela, "alguém <font color=\"#ffd060\">CAI DO CÉU</font>", UDim2.fromScale(0, 0.7), U2(1, 0, 0, 44), 32, 0xffffff, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, RichText = true })
		local function some(v)
			for _, x in c:GetDescendants() do
				if x:IsA("BasePart") then
					x.LocalTransparencyModifier = v
				end
			end
		end
		local function bola(d, cor)
			local p = novo("Part", workspace, { Name = "Estrela", Shape = Enum.PartType.Ball, Size = V3(d, d, d), Color = hx(cor), Material = Enum.Material.Neon, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Position = ini })
			return p
		end
		local e = bola(3.4, 0xfff2c0)
		novo("PointLight", e, { Range = 60, Brightness = 6, Color = hx(0xffb060) })
		local a0 = novo("Attachment", e, { Position = V3(0, 1.6, 0) })
		local a1 = novo("Attachment", e, { Position = V3(0, -1.6, 0) })
		novo("Trail", e, { Attachment0 = a0, Attachment1 = a1, Lifetime = 0.7, LightEmission = 1, FaceCamera = true, Color = ColorSequence.new(hx(0xffe8a0), hx(0xff5a18)), Transparency = NumberSequence.new(0.1, 1) })
		novo("ParticleEmitter", e, { Rate = 90, Lifetime = NumberRange.new(0.5, 1), Speed = NumberRange.new(2, 6), SpreadAngle = V2(180, 180), LightEmission = 1, Size = NumberSequence.new(1.6, 0), Color = ColorSequence.new(hx(0xffd070), hx(0xff5a18)) })
		local acabou = false
		local fase, t0, foco = 1, os.clock(), ini
		local cratera = {}
		local function termina()
			if acabou then
				return
			end
			acabou = true
			Camera.cena = nil
			some(0)
			e:Destroy()
			tela:Destroy()
			task.delay(16, function()
				for _, p in cratera do
					p:Destroy()
				end
			end)
			fim()
		end
		botao(tela, "Pular ›", U2(1, -110, 1, -44), UO(96, 34), 14, termina, E.ROXO).ZIndex = 5
		Efeitos.som("tiro", nil, 0.7, 0.5)
		Camera.cena = function(_, rr)
			local t = os.clock() - t0
			if fase == 1 then
				some(1)
				local u = math.min(1, t / 2.1)
				local v = u * u * 0.55 + u * 0.45
				e.Position = ini:Lerp(base + V3(0, 1, 0), v)
				foco = foco:Lerp(e.Position, 0.35)
				if u >= 1 then
					fase, t0 = 2, os.clock()
					e.Transparency = 1
					some(0)
					leg.Text = ""
					Efeitos.treme(base, 3)
					Efeitos.som("boom", base, 1, 0.6)
					Efeitos.faz("explode", base, { raio = 14, c = 0xffa040, cor = 0xffa040 })
					for i = 0, 13 do
						local g = i / 13 * 6.283
						local s = 0.8 + math.random() * 1.1
						table.insert(cratera, i == 0 and novo("Part", workspace, { Name = "Cratera", Shape = Enum.PartType.Cylinder, Size = V3(0.12, 13, 13), CFrame = CFrame.new(base + V3(0, 0.08, 0)) * CFrame.Angles(0, 0, math.pi / 2), Color = hx(0x2a1a12), Material = Enum.Material.CrackedLava, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }) or novo("Part", workspace, { Name = "Cratera", Size = V3(s, s, s), CFrame = CFrame.new(base + V3(math.sin(g) * 6.6, s * 0.3, math.cos(g) * 6.6)) * CFrame.Angles(g, g * 2, 0), Color = hx(0x5a4a40), Material = Enum.Material.Slate, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }))
					end
				end
				return CFrame.lookAt(cam, foco), 60
			end
			if t > 2.4 then
				task.defer(termina)
			end
			local u = math.clamp(t / 1.6, 0, 1)
			local q = u * u * (3 - 2 * u)
			local p = rr and rr.Position or base + V3(0, 3, 0)
			foco = foco:Lerp(p, 0.15)
			return CFrame.lookAt(cam:Lerp(p, 0.42 * q), foco), 60
		end
		-- se algo der errado, o jogo não fica preso na cena
		task.delay(7, termina)
	end
	aplica()
	return M
end
return M
