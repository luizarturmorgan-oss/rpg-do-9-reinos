-- Tela, botões e controles de cada jogador
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local eu = Players.LocalPlayer
local L = RS:WaitForChild("Legends")
local Dados = require(L:WaitForChild("Dados"))
local Boneco = require(L:WaitForChild("Boneco"))
local Roupas = require(L:WaitForChild("Roupas"))
local Armas = require(L:WaitForChild("Armas"))
local Mapa = require(L:WaitForChild("Mapa"))
local Animacao = require(L:WaitForChild("Animacao"))
local Efeitos = require(L:WaitForChild("Efeitos"))
local Luz = require(L:WaitForChild("Luz"))
local Camera = require(L:WaitForChild("Camera"))
local Janelas = require(L:WaitForChild("Janelas"))
local E = require(L:WaitForChild("Estilo"))
local Menu = require(L:WaitForChild("Menu"))
local Musica = require(L:WaitForChild("Musica") :: any)
L:GetAttributeChangedSignal("Musicas"):Connect(function()
	Musica.recebe(L:GetAttribute("Musicas"))
end)
if L:GetAttribute("Musicas") then
	Musica.recebe(L:GetAttribute("Musicas"))
end
local evAcao = L:WaitForChild("Acao") :: RemoteEvent
local evAviso = L:WaitForChild("Aviso") :: RemoteEvent
local evEfeito = L:WaitForChild("Efeito") :: RemoteEvent
local evEstado = L:WaitForChild("Estado") :: RemoteEvent
local evAbre = L:WaitForChild("Abre") :: RemoteEvent
local fnPede = L:WaitForChild("Pede") :: RemoteFunction
local V3, V2, CF = Vector3.new, Vector2.new, CFrame.new
local U2, UO = UDim2.new, UDim2.fromOffset
local hx = Dados.hx
local fMon, fNpc = workspace:WaitForChild("Monstros"), workspace:WaitForChild("Moradores")
local estado: any = nil

for _, t in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu, Enum.CoreGuiType.PlayerList } do
	pcall(function()
		StarterGui:SetCoreGuiEnabled(t, false)
	end)
end

-- computador: teclado e mouse. Celular e tablet: botões na tela
local pc = UIS.KeyboardEnabled and UIS.MouseEnabled
local TEC = { "R", "Y", "U", "V", "B", "N", "M", "L" }

-- ===================== FERRAMENTAS DE TELA =====================
local OURO, CREME, FUNDO = E.OURO, E.CREME, E.FUNDO
local gui = Instance.new("ScreenGui")
gui.Name = "Legends"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = eu:WaitForChild("PlayerGui")
local novo, canto, borda, quadro, texto, botao = E.novo, E.canto, E.borda, E.quadro, E.texto, E.botao
-- *palavra* vira destaque dourado
local function destaca(t: string): string
	return (t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("%*(.-)%*", '<font color="#ffd060"><b>%1</b></font>'))
end

-- ===================== PAINEL DE CIMA =====================
local hud = novo("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Name = "Painel" })
-- espera a tela ter tamanho, para saber se é celular
for _ = 1, 200 do
	local c = workspace.CurrentCamera
	if c and c.ViewportSize.Y > 10 then
		break
	end
	task.wait()
end
local mini0 = workspace.CurrentCamera.ViewportSize.Y < 540
-- cartão de cima: classe, moedas e a missão, com a linha dourada do site
local card = quadro(hud, UO(8, 8), UO(mini0 and 226 or 270, 56), 0x14100e, 0.35, 3)
quadro(card, UO(0, 0), U2(0, 3, 1, 0), 0xe0a840)
local tMaestria = texto(card, "", UO(12, 4), U2(1, -16, 0, 16), mini0 and 11 or 12, CREME, { RichText = true, FontFace = E.SERB, TextWrapped = false })
local cBus = quadro(card, UO(11, 27), UO(20, 20), 0x000000, 0.6, 10)
borda(cBus, 0xe0a840, 1.4, 0)
local bussola = texto(cBus, "▲", UO(0, 0), UDim2.fromScale(1, 1), 11, 0xffd878, { TextXAlignment = Enum.TextXAlignment.Center })
local tMissao = texto(card, "", UO(38, 20), U2(1, -42, 0, 17), mini0 and 11 or 12, 0xffd878, { FontFace = E.SERB, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
local tOnde = texto(card, "", UO(38, 36), U2(1, -42, 0, 14), 10, CREME)
local bXp = quadro(card, U2(0, 0, 1, -2), U2(0, 0, 0, 2), 0xffd060)
-- vida e mana: faixas inclinadas embaixo, no meio
local larV = mini0 and 176 or 250
local yV = mini0 and -72 or -96
local function barra(y, w, h, c1, c2, cb)
	local g = novo("Frame", hud, { AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 1, y), Size = UO(w, h), BackgroundTransparency = 1 })
	E.faixa(g, UO(0, 0), w, h, 0x160a0a, 0x160a0a, cb, 0.35)
	local d = novo("Frame", g, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 2 })
	E.faixa(d, UO(0, 0), w, h, c1, c2, nil, 0.05)
	local t = texto(g, "", UO(0, 0), UDim2.fromScale(1, 1), 12, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB, ZIndex = 3, TextStrokeTransparency = 0.4 })
	return d, t
end
local bVida, tVida = barra(yV, larV, 15, 0xd8403a, 0x9a1c1c, 0xe08a7a)
local bMana, tMana = barra(yV + 18, larV - 30, 9, 0x4a8af0, 0x2448a8, 0x6a8ac8)
tMana.TextSize = 9
local limpa, entrou = false, false
local comeca, capitulo
-- chefe
local cxChefe = novo("Frame", hud, { AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 8), Size = U2(0.36, 0, 0, 34), BackgroundTransparency = 1, Visible = false })
novo("UISizeConstraint", cxChefe, { MaxSize = V2(460, 34) })
local tChefe = texto(cxChefe, "", UO(0, 0), U2(1, 0, 0, 18), 15, 0xffc070, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB, TextStrokeTransparency = 0.4 })
local fChefe = quadro(cxChefe, UO(0, 20), U2(1, 0, 0, 10), 0x120c0c, 0.15, 5)
borda(fChefe, OURO, 1.2, 0.3)
local bChefe = quadro(fChefe, UO(0, 0), UDim2.fromScale(1, 1), 0xd8402a, 0, 5)
-- título do reino e avisos
local tReino = texto(hud, "", U2(0, 0, 0.29, 0), U2(1, 0, 0, 46), mini0 and 30 or 42, 0xffe2a0, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB, TextTransparency = 1, TextStrokeTransparency = 1 })
local tPovo = texto(hud, "", U2(0, 0, 0.29, -20), U2(1, 0, 0, 20), 15, CREME, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, TextStrokeTransparency = 1 })
local avisos = novo("Frame", gui, { AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 50), Size = UO(330, 150), BackgroundTransparency = 1 })
novo("UIListLayout", avisos, { Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder })
local ordem = 0
local CORAV: any = { normal = CREME, bom = 0x9aff9a, moeda = 0xffd860, chefe = 0xffa050, lembra = 0xd8b8ff, golpe = 0xffe08a }
local function mostra(t: string, tipo: string?)
	local fs = {}
	for _, o in avisos:GetChildren() do
		if o:IsA("TextLabel") then
			table.insert(fs, o)
		end
	end
	if #fs > 3 then
		table.sort(fs, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		fs[1]:Destroy()
	end
	ordem += 1
	local o = novo("TextLabel", avisos, { Text = t, LayoutOrder = ordem, AutomaticSize = Enum.AutomaticSize.XY, Size = UO(0, 24), TextSize = 14, FontFace = E.SERB, TextColor3 = hx(CORAV[tipo or "normal"] or CREME), BackgroundColor3 = hx(FUNDO), BackgroundTransparency = 0.35, TextWrapped = true })
	canto(o, 14)
	novo("UIPadding", o, { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) })
	novo("UISizeConstraint", o, { MaxSize = V2(330, 90) })
	task.delay(tipo == "lembra" and 5.5 or tipo == "moeda" and 1.4 or 2.6, function()
		if o.Parent then
			TS:Create(o, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			task.wait(0.4)
			o:Destroy()
		end
	end)
end
local function banner(a: string, b: string, c: number)
	tReino.Text, tPovo.Text, tReino.TextColor3 = a, b, hx(c)
	for _, t in { tReino, tPovo } do
		TS:Create(t, TweenInfo.new(0.6), { TextTransparency = 0, TextStrokeTransparency = 0.5 }):Play()
	end
	local meu = a
	task.delay(3, function()
		if tReino.Text == meu then
			for _, t in { tReino, tPovo } do
				TS:Create(t, TweenInfo.new(0.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
			end
		end
	end)
end
local verm = novo("Frame", gui, { Size = U2(1, 0, 1, 80), Position = UO(0, -70), BackgroundColor3 = hx(0xc01818), BackgroundTransparency = 1, ZIndex = 0 })

-- ===================== BONECO DE MOSTRA =====================
local function vitrine(pai, pos, tam)
	local v = novo("ViewportFrame", pai, { Position = pos, Size = tam, BackgroundColor3 = hx(0x2a1a0c), BackgroundTransparency = 0.2, Ambient = Color3.fromRGB(170, 165, 175), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = V3(-0.6, -1, 0.9) })
	canto(v, 12)
	local cam = novo("Camera", v, { FieldOfView = 34 })
	v.CurrentCamera = cam
	local o: any = { v = v, cam = cam, giro = 0.35, m = nil }
	function o.mostra(q)
		if o.m then
			o.m:Destroy()
		end
		local m = Boneco.novo({ pele = Dados.RACAS[q.raca].pele })
		Roupas.veste(m, { roupa = q.roupa, raca = q.raca, pele = Dados.RACAS[q.raca].pele, cabelo = Boneco.CABELOS[q.cabelo or 1], corte = q.corte })
		if q.arma then
			Armas.empunha(m, q.arma)
		end
		m.Parent = v
		o.m = m
	end
	function o.passo(dt)
		o.giro += dt * 0.5
		local d = o.dist or 13.5
		cam.CFrame = CFrame.lookAt(V3(math.sin(o.giro) * d, 4.6, -math.cos(o.giro) * d), V3(0, 3.1, 0))
	end
	o.passo(0)
	return o
end

-- ===================== CRIAÇÃO DO PERSONAGEM =====================
local criacao: any = nil
local vitrines: { any } = {}
local function telaCheia()
	local t = gui.AbsoluteSize
	return t.Y < 480, t
end
local function fundoCriacao()
	local f = quadro(gui, UO(0, -80), U2(1, 0, 1, 80), 0x120e18, 0)
	f.ZIndex = 20
	if criacao then
		criacao:Destroy()
	end
	criacao = f
	novo("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(hx(0x9a8ab0), hx(0xffffff)) })
	return novo("Frame", f, { Position = UO(0, 80), Size = U2(1, 0, 1, -80), BackgroundTransparency = 1 })
end
-- segunda parte: a tela Personagem do site, com a raça que a roleta deu
local vitrineDe = function(...)
	local v = vitrine(...)
	table.insert(vitrines, v)
	return v
end
local function escolheClasse(raca: string)
	local esc = { raca = raca, classe = "guerreiro", cabelo = 1, corte = 1 }
	local d = fundoCriacao()
	Menu.personagem(d, esc, true, function(b)
		b.Text = "Entrando…"
		if not fnPede:InvokeServer("nasce", esc.classe, esc.cabelo, esc.corte) then
			b.Text = "COMEÇAR A AVENTURA"
		end
	end)
end
-- primeira parte: a roleta de raças, igual à do site
local function abreCriacao()
	if criacao then
		return
	end
	local raca, giros = estado.raca, estado.giros
	local baixo, tela = telaCheia()
	local d = fundoCriacao()
	texto(d, "ROLETA DE RAÇAS", UO(0, 4), U2(1, 0, 0, baixo and 26 or 44), baixo and 22 or 34, 0xffe2a0, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB })
	local t = math.floor(math.min(tela.Y - (baixo and 74 or 140), tela.X * 0.42))
	local y0 = baixo and 52 or 90
	local roda = quadro(d, U2(0.25, 0, 0, y0 + t / 2), UO(t, t), 0x2a2050, 0, 600)
	roda.AnchorPoint = V2(0.5, 0.5)
	borda(roda, OURO, 4, 0)
	-- cada raça ocupa um pedaço do tamanho da chance dela
	local tot, ini, meio = 0, 0, {}
	for _, id in Dados.ORDEM_RACAS do
		tot += Dados.CHANCE(id)
	end
	local pinos = {}
	for _, id in Dados.ORDEM_RACAS do
		local larg = Dados.CHANCE(id) / tot * 360
		local function em(g, raio)
			return U2(0.5, math.sin(math.rad(g)) * raio, 0.5, -math.cos(math.rad(g)) * raio)
		end
		local risco = quadro(roda, em(ini, t * 0.25), UO(2, t * 0.5), OURO, 0.45)
		risco.AnchorPoint = V2(0.5, 0.5)
		risco.Rotation = ini
		meio[id] = ini + larg / 2
		local p = quadro(roda, em(meio[id], t * 0.37), UO(t * 0.17, t * 0.17), Dados.RACAS[id].pele, 0.25, 200)
		p.AnchorPoint = V2(0.5, 0.5)
		p.Rotation = meio[id]
		texto(p, Dados.RACAS[id].ic, UO(0, 0), UDim2.fromScale(1, 1), t * 0.1, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center })
		pinos[id] = p
		ini += larg
	end
	local eixo = quadro(roda, UDim2.fromScale(0.5, 0.5), UO(t * 0.16, t * 0.16), OURO, 0, 200)
	eixo.AnchorPoint = V2(0.5, 0.5)
	eixo.ZIndex = 3
	texto(d, "▼", U2(0.25, -20, 0, y0 - 22), UO(40, 30), 30, 0xff5a3a, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, ZIndex = 5 })
	local lado = novo("Frame", d, { Position = U2(0.5, 10, 0, y0), Size = U2(0.5, -28, 0, t), BackgroundTransparency = 1 })
	local tN = texto(lado, "", U2(0, 0, 0.04, 0), U2(1, 0, 0, 34), baixo and 22 or 28, 0xffe08a, { FontFace = E.SERB })
	local tD = texto(lado, "", U2(0, 0, 0.04, 40), U2(1, 0, 0.5, -30), baixo and 13 or 15, CREME, { TextYAlignment = Enum.TextYAlignment.Top })
	local girando = false
	local bG, bC
	local function mostraRaca()
		local R = raca and Dados.RACAS[raca]
		bG.Text = "🎲 GIRAR (" .. giros .. ")"
		bG.BackgroundColor3 = hx((girando or giros < 1) and 0x3a3440 or 0xb8600f)
		bC.Visible = R ~= nil and not girando
		if girando then
			tN.Text, tD.Text = "Girando…", ""
		elseif not R then
			tN.Text = "Qual será a sua raça?"
			tD.Text = "A roleta decide, e é só agora, na criação do personagem. Você tem " .. giros .. " giros e fica com a última que sair.\n\nCada raça tem 12% de chance. O Dragão tem 4%: ele é lendário."
		else
			tN.Text = R.ic .. " " .. R.n .. (raca == "dragao" and " · lendária" or "")
			local L_ = {}
			for i, n in { "Vida", "Dano", "Velocidade", "Defesa", "Mana" } do
				table.insert(L_, n .. " " .. R.a[i])
			end
			tD.Text = table.concat(L_, "  ·  ") .. "\n\n" .. R.d .. "\n\n" .. (giros > 0 and "Se girar de novo, você perde esta." or "Acabaram os giros. Esta é a sua raça!")
		end
	end
	bG = botao(lado, "", U2(0, 0, 1, -48), U2(0.5, -5, 0, 46), 16, function()
		if girando or giros < 1 then
			return
		end
		girando = true
		mostraRaca()
		local id, resta = fnPede:InvokeServer("gira")
		if not id then
			girando = false
			mostraRaca()
			return
		end
		local larg = Dados.CHANCE(id) / tot * 360
		local alvo = -(meio[id] + (math.random() - 0.5) * larg * 0.7)
		roda.Rotation = roda.Rotation % 360
		local fim = roda.Rotation + 360 * 6 + (alvo - roda.Rotation) % 360
		TS:Create(roda, TweenInfo.new(3.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Rotation = fim }):Play()
		task.wait(3.7)
		if not roda.Parent then
			return
		end
		raca, giros, girando = id, resta, false
		for k, p in pinos do
			p.BackgroundTransparency = k == id and 0 or 0.55
		end
		Efeitos.som("bom", nil, 0.6, 0.8)
		mostraRaca()
	end)
	bC = botao(lado, "Continuar ›", U2(0.5, 5, 1, -48), U2(0.5, -5, 0, 46), 16, function()
		if raca and not girando then
			escolheClasse(raca)
		end
	end, 0x1f5a3e)
	mostraRaca()
end

-- ===================== CONVERSA =====================
local cxFala = quadro(gui, U2(0.5, 0, 1, -128), U2(0.62, 0, 0, 104), FUNDO, 0.08, 14)
cxFala.AnchorPoint = V2(0.5, 0)
cxFala.Visible = false
cxFala.ZIndex = 12
novo("UISizeConstraint", cxFala, { MaxSize = V2(620, 104), MinSize = V2(290, 104) })
borda(cxFala, OURO, 1.5, 0.2)
local tQuem = texto(cxFala, "", UO(16, 8), U2(1, -32, 0, 20), 16, 0xffd060, { FontFace = E.SERB })
local tFala = texto(cxFala, "", UO(16, 30), U2(1, -32, 0, 50), 15, CREME, { RichText = true, TextYAlignment = Enum.TextYAlignment.Top })
local tToque = texto(cxFala, "Toque para continuar", U2(0, 16, 1, -20), U2(1, -32, 0, 14), 11, 0xb8a890, { TextXAlignment = Enum.TextXAlignment.Right })
local bFala = novo("TextButton", cxFala, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14 })
local falas, iFala, ctl = {}, 0, nil :: any
-- respostas que o jogador pode escolher no fim da conversa
local opcoes, cxOp = nil :: any, nil :: any
local function tiraOp()
	opcoes = nil
	if cxOp then
		cxOp:Destroy()
		cxOp = nil
	end
end
local function mostraOp()
	local O = opcoes
	local alt = #O.o * 46 + (O.n and 40 or 0)
	local f = novo("Frame", gui, { Name = "Escolhas", AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -134), Size = U2(0.62, 0, 0, alt), BackgroundTransparency = 1, ZIndex = 13 })
	novo("UISizeConstraint", f, { MaxSize = V2(620, 400), MinSize = V2(290, 0) })
	cxOp = f
	if O.n then
		local q = quadro(f, UO(0, 0), U2(1, 0, 0, 36), 0x100c18, 0.15, 8)
		texto(q, O.n, UO(10, 0), U2(1, -20, 1, 0), 12, 0xe8dcc0, { TextXAlignment = Enum.TextXAlignment.Center })
	end
	for i, t in O.o do
		botao(f, t, U2(0, 0, 0, (O.n and 40 or 0) + (i - 1) * 46), U2(1, 0, 0, 40), 15, function()
			tiraOp()
			cxFala.Visible = false
			if ctl then
				ctl.Visible = true
			end
			fnPede:InvokeServer("escolhe", i)
		end, i == 1 and 0xb8600f or 0x4e3214)
	end
end
local function proxFala()
	if cxOp then
		return
	end
	iFala += 1
	if iFala > #falas then
		cxFala.Visible = false
		if ctl then
			ctl.Visible = true
		end
		return
	end
	tFala.Text = destaca(falas[iFala])
	tFala.MaxVisibleGraphemes = 0
	TS:Create(tFala, TweenInfo.new(math.min(1, #falas[iFala] / 70), Enum.EasingStyle.Linear), { MaxVisibleGraphemes = 200 }):Play()
	local fim = opcoes ~= nil and iFala == #falas
	tToque.Text = fim and "Escolha uma resposta" or "Toque para continuar"
	if fim then
		mostraOp()
	end
end
bFala.Activated:Connect(proxFala)
local function falar(nome, L_, op)
	tiraOp()
	opcoes = op
	falas, iFala = L_, 0
	tQuem.Text = nome
	cxFala.Visible = true
	if ctl then
		ctl.Visible = false
	end
	proxFala()
end

-- ===================== JANELA (mochila, ferreiro, costureira) =====================
local jan: any = nil
local function fecha()
	if jan then
		for i, v in vitrines do
			if v == jan.vit then
				table.remove(vitrines, i)
				break
			end
		end
		jan.f:Destroy()
		jan = nil
		hud.Visible = not limpa and Camera.cena == nil
		if ctl then
			ctl.Visible = hud.Visible
		end
	end
end
local ABAS = { { "perfil", "PERFIL" }, { "tecnicas", "ÁRVORE DE HABILIDADES" }, { "amigos", "AMIGOS" }, { "config", "CONFIGURAÇÕES" }, { "missoes", "MISSÕES" }, { "honra", "HONRA" }, { "mapa", "MAPA" }, { "ajuda", "GUIA" }, { "dono", "DONO" } }
-- fundo de cada tela: cor e quanto o mundo aparece atrás
local FUNDO_DE: any = { tecnicas = { 0x1c060a, 0.03 }, mapa = { 0x0a1020, 0.05 }, perfil = { 0x000000, 0.75 }, armadura = { 0x000000, 0.35 }, dono = { 0x0a0806, 0.2 } }
local NOVO: any = { armas = "perfil", roupas = "perfil", atributos = "perfil", lembra = "missoes" }
local telas: any = nil
local Cena: any = nil
local abre
abre = function(aba: string, titulo: string?, loja: boolean?, dados: any)
	if not estado or not estado.classe then
		return
	end
	fecha()
	if ctl then
		ctl.Visible = false
	end
	hud.Visible = false
	if not loja then
		aba = NOVO[aba] or aba
	end
	if aba == "pausa" then
		jan = { aba = aba }
		jan.f = Menu.pausa()
		return
	end
	local baixo = telaCheia()
	local fu = FUNDO_DE[aba] or { 0x000000, 0.45 }
	local f = quadro(gui, UO(0, -80), U2(1, 0, 1, 80), fu[1], fu[2])
	f.ZIndex = 10
	f.Active = true
	jan = { f = f, aba = aba, loja = loja, titulo = titulo }
	if aba == "tecnicas" then
		novo("UIGradient", quadro(f, UO(0, 0), UDim2.fromScale(0.5, 1), 0x8a1a1c, 0), { Transparency = NumberSequence.new(0.35, 1) })
	end
	if aba == "perso" then
		local d = novo("Frame", f, { Position = UO(0, 80), Size = U2(1, 0, 1, -80), BackgroundTransparency = 1 })
		local esc = { raca = estado.raca, classe = estado.classe, cabelo = estado.cabelo, corte = estado.corte, roupa = estado.roupa, arma = estado.arma }
		jan.vit = Menu.personagem(d, esc, false, function()
			if fnPede:InvokeServer("visual", esc.cabelo, esc.corte) then
				mostra("Visual novo!", "bom")
				fecha()
			end
		end)
		return
	end
	local alt = baixo and 38 or 52
	local bar = quadro(f, UO(0, 0), U2(1, 0, 0, alt + 80), 0x2e1c0a, 0)
	novo("UIGradient", bar, { Rotation = 90, Color = ColorSequence.new(hx(0x8a8078), hx(0xffffff)) })
	quadro(f, UO(0, alt + 79), U2(1, 0, 0, 2), 0xe0a840)
	local topo = novo("Frame", f, { Position = UO(0, 80), Size = U2(1, 0, 0, alt), BackgroundTransparency = 1 })
	local px = baixo and 11 or 14
	if loja and (aba == "armas" or aba == "armadura") then
		-- o ferreiro vende armas prontas e forja armaduras
		for i, a in { { "armas", "⚔️ " .. (titulo or "Ferreiro") }, { "armadura", "🛡️ Forjar armadura e espadas" } } do
			botao(topo, a[2], UO(8 + (i - 1) * (baixo and 210 or 290), 5), UO(baixo and 202 or 280, alt - 11), px, function()
				abre(a[1], titulo, true)
			end, a[1] == aba and 0xd9781a or 0x4e3214)
		end
	elseif loja then
		texto(topo, titulo or "Loja", UO(16, 0), U2(1, -230, 1, 0), baixo and 16 or 20, 0xf0c870, { FontFace = E.SERB })
	else
		local rol = novo("ScrollingFrame", topo, { Position = UO(8, 0), Size = U2(1, baixo and -112 or -136, 1, 0), BackgroundTransparency = 1, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X })
		local x = 0
		for i = 1, estado.dono and #ABAS or #ABAS - 1 do
			local a = ABAS[i]
			local on = a[1] == aba or a[1] == "perfil" and aba == "armadura"
			local w = math.floor(utf8.len(a[2]) :: number * px * 0.78 + (baixo and 16 or 22))
			local b = botao(rol, a[2], UO(x, 6), UO(w, alt - 13), px, function()
				abre(a[1])
			end, 0xd9781a)
			b.TextWrapped = false
			b.BackgroundTransparency = on and 0 or 1
			b:FindFirstChildOfClass("UIStroke").Enabled = on
			b.Name = on and "AbaAtual" or "Aba"
			x += w + 2
			if on and x > gui.AbsoluteSize.X - 120 then
				rol.CanvasPosition = V2(x, 0)
			end
		end
	end
	local tM = texto(topo, loja and "🪙 " .. estado.moedas or "", U2(1, -220, 0, 0), UO(90, alt), 14, 0xffd860, { TextXAlignment = Enum.TextXAlignment.Right, FontFace = E.SERB })
	botao(topo, "VOLTAR ✕", U2(1, baixo and -98 or -122, 0, 6), UO(baixo and 90 or 112, alt - 13), px, fecha, 0xb8262c)
	local corpo = novo("Frame", f, { Position = UO(8, alt + 88), Size = U2(1, -16, 1, -alt - 94), BackgroundTransparency = 1 })
	if loja or aba == "armadura" or aba == "dono" or aba == "torre" or aba == "venceu" or aba == "cavalos" then
		local p = E.painel(corpo, UDim2.fromScale(0.5, 0), UDim2.fromScale(1, 1))
		p.AnchorPoint = V2(0.5, 0)
		novo("UISizeConstraint", p, { MaxSize = V2(900, 600) })
		corpo = novo("Frame", p, { Position = UO(12, 10), Size = U2(1, -24, 1, -20), BackgroundTransparency = 1 })
	end
	if telas[aba] then
		telas[aba](corpo, jan, dados)
		if jan and jan.atualiza then
			jan.atualiza()
		end
		return
	end
	-- vitrine à esquerda, lista à direita
	local vit = vitrine(corpo, UO(0, 0), U2(0.36, -8, 1, 0))
	jan.vit = vit
	table.insert(vitrines, vit)
	local dir = novo("Frame", corpo, { Position = UDim2.fromScale(0.36, 0), Size = UDim2.fromScale(0.64, 1), BackgroundTransparency = 1 })
	local rod = baixo and 74 or 92
	local rol = novo("ScrollingFrame", dir, { Size = U2(1, 0, 1, -rod), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
	novo("UIGridLayout", rol, { CellSize = U2(0.5, -9, 0, 40), CellPadding = UO(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local pe = quadro(dir, U2(0, 0, 1, -rod + 6), U2(1, -6, 0, rod - 6), 0x2a1a0c, 0, 10)
	local tN = texto(pe, "", UO(10, 4), U2(1, -150, 0, 20), 15, 0xffe2a0, { FontFace = E.SERB })
	local tD = texto(pe, "", UO(10, 24), U2(1, -150, 1, -28), 12, 0xd8ccd8, { TextYAlignment = Enum.TextYAlignment.Top })
	local armas = aba == "armas"
	local sel = armas and estado.arma or estado.roupa
	local itens = {}
	if armas then
		for _, id in Dados.ORDEM_ARMAS do
			local a = Dados.ARMAS[id]
			if (a.bau or id == "maos") and not estado.armas[id] then
				continue
			end
			table.insert(itens, { id = id, n = a.n, ic = a.ic, o = a.o, d = a.x .. (a.F and " Golpe carregado: " .. a.F .. "." or ""), a = a })
		end
	else
		for _, r in Dados.ROUPAS do
			table.insert(itens, { id = r[1], n = r[2], ic = "👕", o = r[3], d = r[4] })
		end
	end
	local tem = armas and "armas" or "roupas"
	local function preco(it)
		return math.floor(it.o * ((it.a and it.a.nv == 2 and estado.raca == "anao") and 0.5 or 1))
	end
	local acao
	acao = botao(pe, "", U2(1, -134, 0.5, -20), UO(124, 40), 14, function()
		local ok, msg = fnPede:InvokeServer(armas and "arma" or "roupa", sel)
		if msg then
			mostra(msg, ok and "bom" or "normal")
		end
		if ok then
			Efeitos.som("saca", nil, 0.5)
		end
	end)
	local bot = {}
	function jan.atualiza()
		tM.Text = "🪙 " .. estado.moedas
		for _, it in itens do
			local b = bot[it.id]
			local meu = estado[tem][it.id] or it.o == 0
			local uso = (armas and estado.arma or estado.roupa) == it.id
			if b then
				b.Text = it.ic .. " " .. it.n .. (uso and "  ✓" or meu and "" or "  🪙" .. preco(it))
				b.BackgroundColor3 = hx(it.id == sel and 0xd9781a or uso and 0x1f5a3e or meu and 0x4e3214 or 0x3a2510)
				b.TextColor3 = hx(meu and CREME or 0xb8acb8)
			end
			if it.id == sel then
				tN.Text = it.n
				local f_ = it.a and (" Força " .. string.format("%.1f", it.a.f):gsub("%.", ",") .. ".") or ""
				tD.Text = it.d .. f_
				acao.Text = uso and "Em uso" or meu and "Usar" or (loja and "Comprar\n🪙 " or "Comprar 🪙") .. preco(it)
				acao.BackgroundColor3 = hx(uso and 0x1f5a3e or meu and 0x24305f or estado.moedas >= preco(it) and 0xb8600f or 0x5a2a28)
			end
		end
		vit.mostra({ raca = estado.raca, roupa = armas and estado.roupa or sel, arma = armas and sel or estado.arma, cabelo = estado.cabelo, corte = estado.corte })
	end
	for i, it in itens do
		local b = botao(rol, "", UO(0, 0), UO(0, 0), 12, function()
			sel = it.id
			jan.atualiza()
		end)
		b.LayoutOrder = i
		bot[it.id] = b
	end
	jan.atualiza()
end

-- ===================== CONTROLES =====================
local function corpo()
	local c = eu.Character
	local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 then
		return c :: Model, r, h
	end
	return nil
end
local ocupada = function()
	return jan ~= nil or criacao ~= nil or cxFala.Visible or Camera.cena ~= nil
end
-- vira para o inimigo travado (ou o mais perto) e devolve a direção do golpe
local function mira(): Vector3?
	local c, r = corpo()
	if not c or not r or not estado then
		return nil
	end
	local a = Dados.ARMAS[estado.arma]
	local alc = a.tiro and math.min(a.al, 85) or a.al + 8
	local cam = workspace.CurrentCamera.CFrame.LookVector
	local olha = cam * V3(1, 0, 1)
	olha = olha.Magnitude > 0.05 and olha.Unit or r.CFrame.LookVector
	local mel, mp = nil, math.huge
	local function ve(m: Model)
		local q = m:FindFirstChild("HumanoidRootPart") :: BasePart?
		if q and not m:GetAttribute("Morto") then
			local d = (q.Position - r.Position) * V3(1, 0, 1)
			local e = (m:GetAttribute("Esc") or 1) * 2
			if d.Magnitude - e < alc then
				local peso = d.Magnitude * (1.6 - 0.8 * (d.Magnitude > 1 and d.Unit:Dot(olha) or 1))
				if peso < mp then
					mel, mp = q, peso
				end
			end
		end
	end
	local preso = Camera.vivo(Camera.alvo)
	if preso and (preso.Position - r.Position).Magnitude < alc + 10 then
		mel = preso
	else
		for _, m in fMon:GetChildren() do
			ve(m :: Model)
		end
		local ar = V3(Mapa.PVP.X, r.Position.Y, Mapa.PVP.Z)
		if (r.Position - ar).Magnitude < 37 then
			for _, pl in Players:GetPlayers() do
				if pl ~= eu and pl.Character then
					ve(pl.Character)
				end
			end
		end
	end
	local para = mel and (mel :: BasePart).Position or r.Position + olha * 20
	local p2 = V3(para.X, r.Position.Y, para.Z)
	if (p2 - r.Position).Magnitude > 0.5 and (mel or a.tiro or pc) and not c:GetAttribute("Montado") then
		r.CFrame = CFrame.lookAt(r.Position, p2)
	end
	if mel then
		return (para - (r.Position + V3(0, 0.6, 0))).Unit
	end
	return a.tiro and olha or r.CFrame.LookVector
end
local segura: number? = nil
local atacando = false
local prox = 0
local avisouCarga = false
local function golpe()
	local dir = mira()
	local _, r = corpo()
	if not r or not estado then
		return
	end
	local a = Dados.ARMAS[estado.arma]
	prox = os.clock() + a.d * 0.9
	evAcao:FireServer("atacar", dir)
	Cena.fez("atacar")
	if not a.tiro then
		Efeitos.som("corte", r.Position, 0.45, a.dm and 0.8 or 1.1)
	end
end
-- atacar: segurar o botão continua a sequência de golpes
local function atacaIni()
	if ocupada() or not corpo() or not estado then
		return
	end
	atacando = true
	if os.clock() > prox then
		golpe()
	end
end
local function atacaFim()
	atacando = false
end
-- defender: com escudo levanta o escudo; sem escudo carrega o golpe forte
local function defendeIni()
	if ocupada() or not corpo() or not estado then
		return
	end
	Cena.fez("defender")
	if estado.escudo then
		mira()
		evAcao:FireServer("defende", true)
	else
		segura = os.clock()
		avisouCarga = false
		evAcao:FireServer("segura")
	end
end
local function defendeFim()
	local s = segura
	segura = nil
	local c = eu.Character
	if c then
		c:SetAttribute("Segurando", nil)
	end
	if estado and estado.escudo then
		evAcao:FireServer("defende", false)
	end
	if not s or ocupada() or not estado then
		return
	end
	local dir = mira()
	local _, r = corpo()
	if r then
		evAcao:FireServer("forte", dir, math.clamp((os.clock() - s) / 0.8, 0, 1))
		Efeitos.som("corte", r.Position, 0.6, 0.75)
	end
end
local proxEsq = 0
local function empurra(dir: Vector3, vel: number, t: number)
	local _, r = corpo()
	if not r then
		return
	end
	local a = Instance.new("Attachment")
	a.Parent = r
	local lv = Instance.new("LinearVelocity")
	lv.Attachment0 = a
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	lv.PrimaryTangentAxis = V3(1, 0, 0)
	lv.SecondaryTangentAxis = V3(0, 0, 1)
	lv.MaxForce = 1e6
	lv.PlaneVelocity = V2(dir.X, dir.Z) * vel
	lv.Parent = r
	task.delay(t, function()
		lv:Destroy()
		a:Destroy()
	end)
end
local function esquiva()
	local c, r, h = corpo()
	if not c or not r or not h or ocupada() or c:GetAttribute("Montado") or os.clock() < proxEsq then
		return
	end
	proxEsq = os.clock() + 0.9
	local d = h.MoveDirection
	d = d.Magnitude > 0.1 and d.Unit or r.CFrame.LookVector * V3(1, 0, 1)
	r.CFrame = CFrame.lookAt(r.Position, r.Position + d)
	evAcao:FireServer("esquiva")
	empurra(d, 52, 0.32)
	Efeitos.som("tiro", r.Position, 0.4, 1.3)
end
local function poder(n: any)
	if ocupada() or not estado or not estado.classe then
		return
	end
	if n == "max" then
		evAcao:FireServer("maxima")
		return
	end
	local id = (n == "r1" or n == "r2") and Dados.HAB_RACA[estado.raca][n == "r1" and 1 or 2]
	if id == "visao" then
		Camera.zoom = not Camera.zoom
		return
	elseif id == "oficina" then
		abre("armadura")
		return
	end
	evAcao:FireServer("poder", mira(), n)
end
local corre = false
local bCorre: any
local function alternaCorre(v: boolean?)
	corre = if v == nil then not corre else v
	if bCorre then
		bCorre.BackgroundColor3 = hx(corre and 0xd9781a or 0x3a2510)
	end
end
local agachado = false
local function agacha()
	agachado = not agachado
	evAcao:FireServer("agacha", agachado)
end
local function trava()
	local _, r = corpo()
	if r and not Camera.trava(r, fMon) then
		mostra("Mira solta", "moeda")
	end
end
-- armas que o jogador tem, na ordem dos números
local function minhasArmas()
	local L_ = {}
	for _, id in Dados.ORDEM_ARMAS do
		if #L_ < 9 and (estado.armas[id] or Dados.ARMAS[id].o == 0) then
			table.insert(L_, id)
		end
	end
	return L_
end
local function usaArma(id: string?)
	if id and id ~= estado.arma then
		if fnPede:InvokeServer("arma", id) then
			Efeitos.som("saca", nil, 0.4)
		end
	end
end
local function giraArma(d: number)
	local L_ = minhasArmas()
	local i = table.find(L_, estado.arma) or 1
	usaArma(L_[(i - 1 + d) % #L_ + 1])
end
local function pede(...): boolean
	local ok, msg = fnPede:InvokeServer(...)
	if msg then
		mostra(msg, ok and "bom" or "normal")
	end
	return ok == true
end

ctl = novo("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true })
local bots: any = {}
-- botão redondo de contorno branco, como os do site no celular
local function redondo(ic, d, x, y, t: string?)
	local b = novo("TextButton", ctl, { Text = ic, TextSize = d * 0.44, AnchorPoint = V2(1, 1), Position = U2(1, -x, 1, -y), Size = UO(d, d), BackgroundColor3 = hx(0x101018), BackgroundTransparency = 0.5, TextColor3 = hx(0xffffff), FontFace = E.SERB, AutoButtonColor = true })
	canto(b, 200)
	borda(b, 0xffffff, 1.8, 0.15)
	if t then
		texto(b, t, U2(0, -14, 1, -4), U2(1, 28, 0, 13), 10, CREME, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, TextWrapped = false, FontFace = E.SERB })
	end
	return b
end
-- botão que fica apertado enquanto o dedo está nele
local function seguravel(b, ini, fim)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			ini()
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
					fim()
				end
			end)
		end
	end)
end
local function recarga(b, id)
	local s = novo("Frame", b, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = hx(0x000000), BackgroundTransparency = 0.4, Visible = false, ZIndex = 3 })
	canto(s, 200)
	local t = texto(s, "", UO(0, 0), UDim2.fromScale(1, 1), 17, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, FontFace = E.SERB, ZIndex = 4 })
	local a = bots[id]
	bots[id] = { s = s, t = t, ate = a and a.ate or 0 }
end
local barraArmas: any = nil
local function poeArmas()
	if barraArmas then
		barraArmas:Destroy()
		barraArmas = nil
	end
	if not estado or not estado.classe then
		return
	end
	-- espaços marrons no meio, embaixo: a arma em uso tem borda branca
	local L_ = minhasArmas()
	local tam = mini0 and 32 or 44
	local cabe = mini0 and 5 or 8
	local n = math.max(#L_, mini0 and 5 or 6)
	local v = math.min(n, cabe)
	barraArmas = novo("ScrollingFrame", ctl, { AnchorPoint = V2(0.5, 1), Position = U2(0.5, 0, 1, -4), Size = UO(v * (tam + 5) + 3, tam + 6), BackgroundTransparency = 1, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UO(n * (tam + 5) + 3, 0) })
	for i = 1, n do
		local id = L_[i]
		local uso = id ~= nil and id == estado.arma
		local b = novo("TextButton", barraArmas, { Text = id and Dados.ARMAS[id].ic or "", TextSize = tam * 0.48, Position = UO((i - 1) * (tam + 5) + 4, 3), Size = UO(tam, tam), BackgroundColor3 = hx(uso and 0x9a6a38 or 0x6a4a2a), BackgroundTransparency = id and 0.2 or 0.55, TextColor3 = hx(CREME), FontFace = E.SERB })
		canto(b, 6)
		borda(b, uso and 0xffffff or 0xb08a58, uso and 2.6 or 1.2, uso and 0 or 0.4)
		if id then
			if pc then
				texto(b, tostring(i), UO(4, 1), UO(12, 11), 10, 0xffe0a8, { TextStrokeTransparency = 0.4 })
			end
			b.Activated:Connect(function()
				usaArma(id)
			end)
			if uso and i > cabe then
				barraArmas.CanvasPosition = V2((i - cabe) * (tam + 5), 0)
			end
		end
	end
end
local function icone(ic, x, y, d, fn)
	local b = novo("TextButton", ctl, { Text = ic, TextSize = d * 0.48, AnchorPoint = V2(1, 0), Position = U2(1, -x, 0, y), Size = UO(d, d), BackgroundColor3 = hx(0x14100e), BackgroundTransparency = 0.3, TextColor3 = hx(CREME), FontFace = E.SERB })
	canto(b, 7)
	borda(b, 0x8a7a5a, 1, 0.4)
	b.Activated:Connect(fn)
	return b
end
local function sair()
	pede("saiSala")
end
local bSair: any = nil
local function montaBotoes()
	for _, o in ctl:GetChildren() do
		o:Destroy()
	end
	barraArmas, bCorre = nil, nil
	if not estado or not estado.classe then
		return
	end
	local toque = not pc
	-- o botão de pular do próprio Roblox fica no canto; os nossos ficam em volta dele
	local peq = math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) <= 500
	local k = peq and 1 or 1.45
	if toque then
		seguravel(redondo("⚔️", 76 * k, 104 * k, 10 * k), atacaIni, atacaFim)
		seguravel(redondo("🛡️", 50 * k, 188 * k, 12 * k, "Defender"), defendeIni, defendeFim)
		redondo("💨", 44 * k, 246 * k, 12 * k, "Esquiva").Activated:Connect(esquiva)
		bCorre = redondo("🏃", 42 * k, 246 * k, 70 * k, "Correr")
		bCorre.Activated:Connect(function()
			alternaCorre()
		end)
	end
	local L_ = Dados.tecnicas(estado.classe, estado.esp, estado.evo)
	local lin = math.ceil(#L_ / 4)
	local function tecla(b, t)
		texto(b, t, UO(-2, -4), UO(18, 16), 12, 0xffd060, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.2, ZIndex = 5 })
	end
	for i, id in L_ do
		local h = Dados.HAB[id]
		local c, l = (i - 1) % 4, math.floor((i - 1) / 4)
		local b
		if toque then
			b = redondo(h.ic, 46 * k, (12 + c * 57) * k, (95 + l * 56) * k, h.n:match("^%S+"))
		else
			local n = math.min(4, #L_ - l * 4)
			b = redondo(h.ic, 48, 16 + (n - 1 - c) * 62, 22 + (lin - 1 - l) * 66, h.n:match("^%S+"))
			tecla(b, TEC[i])
		end
		b.Activated:Connect(function()
			poder(i)
		end)
		recarga(b, id)
	end
	-- raça: poderes e a habilidade máxima
	local R = {}
	for i, id in Dados.HAB_RACA[estado.raca] do
		table.insert(R, { "r" .. i, id, Dados.HAB[id].ic, i == 1 and "Z" or "X" })
	end
	table.insert(R, { "max", "max", Dados.MAXIMA[estado.raca].ic, "O" })
	for i, q in R do
		local b
		if toque then
			b = redondo(q[3], 40 * k, (298 + (i - 1) * 46) * k, 97 * k)
			if peq then
				b.Position = U2(1, -(12 + (i - 1) * 46) - (lin > 1 and 236 or 0), 1, lin > 1 and -153 or -151)
			end
		else
			b = redondo(q[3], 42, 16 + (#R - i) * 54, 22 + lin * 66)
			tecla(b, q[4])
		end
		if q[1] == "max" and estado.maestria < Dados.MAX_MAESTRIA then
			b.TextTransparency = 0.6
		end
		b.Activated:Connect(function()
			poder(q[1])
		end)
		recarga(b, q[2])
	end
	-- cantinho de cima, na ordem do site
	local d = mini0 and 34 or 40
	local L2 = { { "☰", "pausa" }, { "🎒", "perfil" }, { "⭐", "honra" }, { "🌳", "tecnicas" }, { "🗺️", "mapa" } }
	if estado.dono then
		table.insert(L2, { "👑", "dono" })
	end
	for i, q in L2 do
		icone(q[1], 8 + (i - 1) * (d + 6), 8, d, function()
			abre(q[2])
		end)
	end
	if toque then
		local x0 = (mini0 and 96 or 132) + 20
		for i, q in { { "🎯", trava }, { "🐴", function()
			evAcao:FireServer("montar")
		end }, { "🧎", agacha }, { "🔄", function()
			giraArma(1)
		end }, { "✋", function()
			evAcao:FireServer("trocaMao")
		end } } do
			icone(q[1], x0 + (i - 1) * (d + 4), 14 + d, d - 2, q[2])
		end
	end
	bSair = botao(ctl, "🚪 Sair", U2(0.5, -60, 0, 60), UO(120, 34), 14, sair, 0xa8242a)
	bSair.Visible = false
	poeArmas()
	ctl.Visible = not ocupada() and not limpa
end

local K = Enum.KeyCode
local function aba(n)
	if jan then
		local era = jan.aba
		fecha()
		if era == n then
			return
		end
	end
	if not ocupada() then
		abre(n)
	end
end
local shiftEm = 0
local gira = 0
local FAZ: any = {
	[K.G] = function()
		if cxFala.Visible then
			proxFala()
		end
	end,
	[K.H] = function()
		evAcao:FireServer("montar")
	end,
	[K.F] = function()
		evAcao:FireServer("trocaMao")
	end,
	[K.Z] = function()
		poder("r1")
	end,
	[K.X] = function()
		poder("r2")
	end,
	[K.O] = function()
		poder("max")
	end,
	[K.E] = function()
		aba("perfil")
	end,
	[K.P] = function()
		aba("perfil")
	end,
	[K.Zero] = function()
		aba("pausa")
	end,
	[K.F2] = function()
		limpa = not limpa
		hud.Visible, ctl.Visible = not limpa and not ocupada(), not limpa and not ocupada()
		avisos.Visible = not limpa
	end,
	[K.T] = function()
		aba("tecnicas")
	end,
	[K.Tab] = function()
		aba("mapa")
	end,
	[K.F1] = function()
		aba("ajuda")
	end,
	[K.I] = function()
		pede("junto")
	end,
	[K.J] = atacaIni,
	[K.K] = defendeIni,
	[K.LeftAlt] = esquiva,
	[K.Q] = function()
		gira = 1
	end,
	[K.C] = function()
		gira = -1
	end,
	[K.Backquote] = agacha,
	[K.Quote] = agacha,
	[K.Backspace] = sair,
	[K.Return] = function()
		if cxFala.Visible then
			proxFala()
		end
	end,
	[K.LeftShift] = function()
		shiftEm = os.clock()
		alternaCorre(true)
	end,
}
FAZ[K.RightShift] = FAZ[K.LeftShift]
for i, n in TEC do
	FAZ[(K :: any)[n]] = function()
		poder(i)
	end
end
for i, n in { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" } do
	FAZ[(K :: any)[n]] = function()
		if not ocupada() then
			usaArma(minhasArmas()[i])
		end
	end
end
-- controle de videogame: LB e RB escolhem as técnicas
local LB, RB = false, false
local FACE: any = { [K.ButtonA] = 1, [K.ButtonB] = 2, [K.ButtonX] = 3, [K.ButtonY] = 4 }
FAZ[K.ButtonL3] = function()
	alternaCorre()
end
FAZ[K.ButtonR3] = trava
FAZ[K.ButtonX] = atacaIni
FAZ[K.ButtonR2] = atacaIni
FAZ[K.ButtonL2] = defendeIni
FAZ[K.ButtonY] = function()
	giraArma(1)
end
FAZ[K.DPadUp] = FAZ[K.Z]
FAZ[K.DPadRight] = FAZ[K.X]
FAZ[K.DPadDown] = FAZ[K.O]
FAZ[K.DPadLeft] = FAZ[K.H]
FAZ[K.ButtonSelect] = FAZ[K.Tab]
local SOLTA: any = { [K.J] = atacaFim, [K.ButtonX] = atacaFim, [K.ButtonR2] = atacaFim, [K.K] = defendeFim, [K.ButtonL2] = defendeFim }
SOLTA[K.Q] = function()
	gira = 0
end
SOLTA[K.C] = SOLTA[K.Q]
SOLTA[K.LeftShift] = function()
	alternaCorre(false)
	-- toque rápido trava a mira
	if os.clock() - shiftEm < 0.22 and not ocupada() then
		trava()
	end
end
SOLTA[K.RightShift] = SOLTA[K.LeftShift]
UIS.InputBegan:Connect(function(i, usado)
	if usado or not estado or not estado.classe then
		return
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		atacaIni()
		return
	elseif i.UserInputType == Enum.UserInputType.MouseButton2 then
		defendeIni()
		return
	end
	local t = i.KeyCode
	if t == K.ButtonL1 then
		LB = true
	elseif t == K.ButtonR1 then
		RB = true
	elseif FACE[t] and (LB or RB) then
		poder(FACE[t] + (RB and 4 or 0))
	elseif FAZ[t] then
		FAZ[t]()
	end
end)
UIS.InputEnded:Connect(function(i)
	local t = i.KeyCode
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		atacaFim()
	elseif i.UserInputType == Enum.UserInputType.MouseButton2 then
		defendeFim()
	elseif t == K.ButtonL1 then
		LB = false
	elseif t == K.ButtonR1 then
		RB = false
	elseif SOLTA[t] then
		SOLTA[t]()
	end
end)
local proxRoda = 0
UIS.InputChanged:Connect(function(i, usado)
	if i.UserInputType == Enum.UserInputType.MouseWheel and pc and not usado and estado and estado.classe and not ocupada() then
		if UIS:IsKeyDown(K.LeftControl) or UIS:IsKeyDown(K.RightControl) then
			Camera.aproxima(i.Position.Z)
		elseif os.clock() > proxRoda then
			proxRoda = os.clock() + 0.12
			giraArma(i.Position.Z > 0 and -1 or 1)
		end
	end
end)
-- asas do Anjo: pula de novo no ar
local pulos, ultPulo = 0, 0
UIS.JumpRequest:Connect(function()
	local c, r, h = corpo()
	if c and r and h and estado and estado.raca == "anjo" and pulos < 2 and os.clock() - ultPulo > 0.28 then
		if h:GetState() == Enum.HumanoidStateType.Freefall then
			pulos += 1
			ultPulo = os.clock()
			h:ChangeState(Enum.HumanoidStateType.Jumping)
			Efeitos.som("tiro", r.Position, 0.3, 1.5)
		elseif h.FloorMaterial ~= Enum.Material.Air then
			ultPulo = os.clock()
		end
	end
end)

-- ===================== RECADOS DO SERVIDOR =====================
local manaA, manaM = 1, 1
evAviso.OnClientEvent:Connect(function(t, tipo, a, b)
	if tipo == "mana" then
		manaA, manaM = a, b
	elseif tipo == "espera" then
		local q = bots[a]
		if q then
			q.ate = os.clock() + b
		end
	elseif tipo == "zera" then
		for _, q in bots do
			q.ate = 0
		end
	elseif tipo == "ferido" then
		verm.BackgroundTransparency = 0.6
		TS:Create(verm, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		local _, r = corpo()
		if r and a and b then
			local d = (r.Position - a) * V3(1, 0, 1)
			if d.Magnitude > 0.1 then
				empurra(d.Unit, b, 0.14)
			end
			Efeitos.som("boom", r.Position, 0.5, 1.2)
			Efeitos.treme(r.Position, b / 60)
		end
	elseif tipo == "avanca" then
		empurra(a * V3(1, 0, 1), b, 0.24)
	elseif tipo == "pula" then
		local _, r = corpo()
		if r then
			r.AssemblyLinearVelocity = V3(r.AssemblyLinearVelocity.X, b, r.AssemblyLinearVelocity.Z)
		end
	elseif tipo == "portal" then
		if jan then
			fecha()
		end
		local f = novo("Frame", gui, { Position = UO(0, -80), Size = U2(1, 0, 1, 90), BackgroundColor3 = hx(0xe0ccff), ZIndex = 30 })
		TS:Create(f, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
		task.delay(0.9, f.Destroy, f)
	else
		mostra(t, tipo)
	end
end)
evEfeito.OnClientEvent:Connect(function(tipo, pos, d)
	local cam = workspace.CurrentCamera
	if cam and (cam.CFrame.Position - pos).Magnitude < 260 then
		Efeitos.faz(tipo, pos, d)
	end
end)
local oFinal, tesouro
do
	-- o baú abriu: mostra o que saiu, uma linha de cada vez, sem parar o jogo
	tesouro = function(nome, L_)
		local f = quadro(gui, U2(0.5, 0, 0.2, 0), UO(300, 50 + #L_ * 26), 0x1c1208, 0.1, 12)
		f.Name = "Tesouro"
		f.AnchorPoint = V2(0.5, 0)
		f.ZIndex = 11
		borda(f, 0xffd45a, 2, 0)
		texto(f, nome, UO(10, 8), U2(1, -20, 0, 26), 18, 0xffd45a, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Center })
		for i, t in L_ do
			local x = texto(f, t, UO(14, 14 + i * 26), U2(1, -28, 0, 24), 15, CREME, { TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, RichText = true })
			TS:Create(x, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, i * 0.3), { TextTransparency = 0 }):Play()
		end
		Efeitos.som("bom", nil, 0.8, 0.8)
		task.delay(4.4 + #L_ * 0.3, f.Destroy, f)
	end
end
evAbre.OnClientEvent:Connect(function(tipo, nome, L_)
	if tipo == "fala" then
		fecha()
		falar(nome, L_)
	elseif tipo == "escolha" then
		fecha()
		falar(nome, L_.f, L_)
	elseif tipo == "tesouro" then
		tesouro(nome, L_)
	elseif tipo == "final" then
		fecha()
		oFinal()
	else
		if tipo == "venceu" then
			task.wait(1)
			if #falas > 0 and cxFala.Visible then
				cxFala.Visible = false
			end
		end
		abre(tipo, nome, true, L_)
	end
end)
local feixes: any = {}
local treina
evEstado.OnClientEvent:Connect(function(e)
	local antes = estado
	estado = e
	if not entrou then
		-- primeiro a tela inicial, igual ao site
		if not Menu.aberto then
			Menu.recebeCfg(e.cfg)
			Menu.titulo(comeca)
		end
		return
	end
	if not e.classe then
		abreCriacao()
		return
	end
	if criacao then
		criacao:Destroy()
		criacao = nil
		vitrines = {}
	end
	hud.Visible = jan == nil and Camera.cena == nil and not limpa
	Menu.recebeCfg(e.cfg)
	if not antes or antes.classe ~= e.classe or antes.raca ~= e.raca or antes.esp ~= e.esp or Dados.ehPaladino(antes) ~= Dados.ehPaladino(e) or antes.dono ~= e.dono or (antes.maestria < Dados.MAX_MAESTRIA) ~= (e.maestria < Dados.MAX_MAESTRIA) then
		montaBotoes()
	else
		local function conta(x)
			local n = 0
			for _ in x.armas do
				n += 1
			end
			return n
		end
		if antes.arma ~= e.arma or conta(antes) ~= conta(e) then
			poeArmas()
		end
	end
	if antes and not antes.classe then
		-- primeira vez: cai do céu, vê o título e depois os comandos
		hud.Visible, ctl.Visible = false, false
		Menu.chega(function()
			hud.Visible, ctl.Visible = true, true
			banner("LEGENDS OF ETERNIA", "A sua história começa aqui", 0xffd070)
			task.wait(3.4)
			capitulo()
			task.wait(2.6)
			while ocupada() do
				task.wait(0.3)
			end
			treina()
		end)
	elseif antes and E.capitulo(antes.missao) ~= E.capitulo(e.missao) then
		task.delay(1.2, capitulo)
	end
	for k in Dados.TORRES do
		if (e.torres["t" .. k] or 0) >= Dados.ANDARES and not feixes[k] then
			local p = novo("Part", workspace, { Name = "Feixe", Shape = Enum.PartType.Cylinder, Size = V3(900, 7, 7), CFrame = Mapa.TORRE(k) * CF(0, 560, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = hx(Dados.REINOS[k].cor), Material = Enum.Material.Neon, Transparency = 0.45, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
			feixes[k] = p
		end
	end
	tMaestria.Text = Dados.RACAS[e.raca].ic .. " Maestria " .. e.maestria .. " · " .. Dados.CLASSES[e.classe].n .. '   <font color="#ffd860">🪙 ' .. e.moedas .. "</font>   🎖️ " .. e.honra
	manaA, manaM = e.mana or manaA, e.manaMax or manaM
	bXp.Size = U2(math.clamp(e.xp / e.falta, 0, 1) , 0, 0, 2)
	local m = Dados.MISSOES[e.missao]
	tMissao.Text = m.t .. (e.alvo and " (" .. e.conta .. "/" .. e.alvo .. ")" or "")
	if jan and jan.atualiza then
		jan.atualiza()
	end
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if estado and estado.classe then
		montaBotoes()
	end
end)

-- ===================== ANIMAÇÃO DOS BONECOS =====================
local function olhaPasta(p: Instance)
	for _, m in p:GetChildren() do
		if m:IsA("Model") then
			task.defer(Animacao.liga, m)
		end
	end
	p.ChildAdded:Connect(function(m)
		if m:IsA("Model") then
			task.defer(Animacao.liga, m)
		end
	end)
	p.ChildRemoved:Connect(function(m)
		Animacao.desliga(m :: any)
	end)
end
olhaPasta(fMon)
olhaPasta(fNpc)
local function doJogador(pl: Player)
	local function c(m)
		task.spawn(function()
			m:WaitForChild("HumanoidRootPart", 10)
			m:WaitForChild("Torso", 10)
			Animacao.liga(m)
			if pl == eu then
				pulos, agachado, atacando, segura = 0, false, false, nil
				local h = m:FindFirstChildOfClass("Humanoid")
				if h then
					h.StateChanged:Connect(function(_, n)
						if n == Enum.HumanoidStateType.Landed then
							pulos = 0
						end
					end)
				end
			end
		end)
	end
	pl.CharacterAdded:Connect(c)
	pl.CharacterRemoving:Connect(function(m)
		Animacao.desliga(m)
	end)
	if pl.Character then
		c(pl.Character)
	end
end
for _, pl in Players:GetPlayers() do
	doJogador(pl)
end
Players.PlayerAdded:Connect(doJogador)
Run.Stepped:Connect(function(_, dt)
	local c = workspace.CurrentCamera
	Animacao.passo(dt, c and c.CFrame.Position or V3())
end)

-- ===================== GUIA DA MISSÃO =====================
local guiaP = novo("Part", workspace, { Name = "Guia", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V3(1, 1, 1) })
local guiaG = novo("BillboardGui", guiaP, { Size = UO(120, 40), AlwaysOnTop = true, LightInfluence = 0, Enabled = false })
local guiaT = texto(guiaG, "", UO(0, 0), UDim2.fromScale(1, 1), 13, 0xffe08a, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, FontFace = E.SERB })
local paleta, pintou = nil :: number?, false
local function ondeEstou(p: Vector3): number
	for i = 1, #Dados.REINOS do
		if ((Mapa.lugar(i).Position - p) * V3(1, 0, 1)).Magnitude < 330 then
			return i
		end
	end
	return 0
end
local LUG: any = { poco = Mapa.L[1].poco, castelo = Mapa.L[1].castelo, portao = Mapa.L[1].portao }
local function destino(p: Vector3): Vector3?
	if not estado or not estado.classe then
		return nil
	end
	local m = Dados.MISSOES[estado.missao]
	local reino, pos = 1, nil
	if m.i == "fala" then
		if m.npc == "bruxa" then
			reino, pos = 0, Mapa.L[0].npc.bruxa
		else
			pos = Mapa.ponto(1, Mapa.L[1].npc.chefe)
		end
	elseif m.i == "lugares" then
		for k, v in LUG do
			if not estado.lugares[k] and (not pos or (Mapa.ponto(1, v) - p).Magnitude < (pos - p).Magnitude) then
				pos = Mapa.ponto(1, v)
			end
		end
	elseif m.i == "monstros" then
		pos = Mapa.ponto(1, Mapa.L[1].campos[4])
	elseif m.i == "chefe" then
		if m.k == "ignaroth" then
			reino, pos = 0, Mapa.COVIL
		else
			for i, r in Dados.REINOS do
				if r.chefe and r.chefe.id == m.k then
					reino, pos = i, Mapa.loc(i, "arena")
				end
			end
		end
	end
	if not pos and Cena then
		local a, b = Cena.destinoObra(estado, p)
		reino, pos = a or 1, b
	end
	if not pos then
		return nil
	end
	local aqui = ondeEstou(p)
	if aqui == reino then
		return pos
	elseif aqui == 0 then
		return Mapa.roda(reino)
	end
	return Mapa.loc(aqui, "portal")
end
-- minimapa redondo, embaixo dos botões de cima
local miniF, miniM, miniK, miniS, miniPt = nil :: any, nil :: any, 0, 0, {}
local miniR = mini0 and 46 or 64
do
	miniF = quadro(hud, U2(1, -miniR * 2 - 10, 0, mini0 and 50 or 58), UO(miniR * 2, miniR * 2), 0x1e5a7a, 0.1, miniR)
	miniF.ClipsDescendants = true
	borda(miniF, 0xe0b860, 2, 0.05)
	miniS = 1700
	miniM = novo("CanvasGroup", miniF, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	canto(miniM, miniR)
	local mundo = novo("Frame", miniM, { Size = UO(miniS, miniS), BackgroundTransparency = 1 })
	local px_, k_ = Janelas.monta({ novo = novo, quadro = quadro, texto = texto, botao = botao, borda = borda }).mundo(mundo, miniS, false)
	miniK = k_
	miniPt.mundo, miniPt.px = mundo, px_
	miniPt.eu = texto(miniF, "▲", U2(0.5, -9, 0.5, -9), UO(18, 18), 16, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9, TextStrokeTransparency = 0.2 })
	texto(miniF, "N", U2(0.5, -8, 0, 1), UO(16, 14), 11, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 9, FontFace = E.SERB, TextStrokeTransparency = 0.2 })
end
local function miniPasso(r: BasePart, d: Vector3?)
	if not miniF then
		return
	end
	local p = r.Position
	miniPt.mundo.Position = UO(miniR, miniR) - miniPt.px(p)
	local o = r.CFrame.LookVector
	miniPt.eu.Rotation = math.deg(math.atan2(o.X, -o.Z))
	local n = 0
	local function ponto(q: Vector3, c: number, t: number, prende: boolean?)
		local v = (q - p) * miniK
		local m = math.sqrt(v.X * v.X + v.Z * v.Z)
		if m > miniR - 8 then
			if not prende then
				return
			end
			v = v * ((miniR - 8) / m)
		end
		n += 1
		local b = miniPt[n]
		if not b then
			b = quadro(miniF, UO(0, 0), UO(5, 5), c, 0, 9)
			b.AnchorPoint = V2(0.5, 0.5)
			b.ZIndex = 8
			miniPt[n] = b
		end
		b.Visible = true
		b.Size = UO(t, t)
		b.BackgroundColor3 = hx(c)
		b.Position = UO(miniR + v.X, miniR + v.Z)
	end
	for _, m in fMon:GetChildren() do
		local q = m:FindFirstChild("HumanoidRootPart") :: BasePart?
		if q and n < 40 then
			ponto(q.Position, 0xff5a4a, m:GetAttribute("Chefe") and 8 or 5)
		end
	end
	for _, pl in Players:GetPlayers() do
		local q = pl ~= eu and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
		if q then
			ponto((q :: BasePart).Position, 0x7affa8, 7, true)
		end
	end
	if d then
		ponto(d, 0xffd060, 9, true)
	end
	for i = n + 1, #miniPt do
		miniPt[i].Visible = false
	end
end
capitulo = function()
	local n = E.capitulo(estado.missao)
	banner(E.CAP[n], "CAPÍTULO " .. n, 0xffc850)
end
local function vaiArena()
	local ok, msg = fnPede:InvokeServer("arena")
	if msg then
		mostra(msg, ok and "bom" or "normal")
	end
end
local function voltaTitulo()
	entrou = false
	hud.Visible = false
	if ctl then
		ctl.Visible = false
	end
	Menu.titulo(comeca)
end
local U_: any = { novo = novo, quadro = quadro, texto = texto, botao = botao, borda = borda, abre = abre, fecha = fecha, vitrine = vitrineDe, gui = gui, titulo = voltaTitulo, arena = vaiArena, casa = function()
	fnPede:InvokeServer("voltar")
end, salvar = function()
	local ok, msg = fnPede:InvokeServer("salvar")
	mostra(msg or "Não deu para salvar agora", ok and "bom" or "normal")
end, acao = function(n)
	evAcao:FireServer(n)
end, pede = function(...)
	return fnPede:InvokeServer(...)
end, avisa = function(t)
	mostra(t, "bom")
end, pc = pc, TEC = TEC, tela = function()
	return gui.AbsoluteSize
end, estado = function()
	return estado
end, raiz = function()
	local _, r = corpo()
	return r
end, destino = function()
	local _, r = corpo()
	return r and destino(r.Position)
end }
telas = Janelas.monta(U_)
U_.telas = telas
Menu.monta(U_)
U_.ocupada, U_.destaca, U_.falar = ocupada, destaca, falar
U_.bichos = function()
	return ({ 2, 5, 9 })[estado and estado.cfg and estado.cfg.graf or 2] or 5
end
Cena = require(L:WaitForChild("Cenas") :: any)(U_)
treina = function()
	fecha()
	Cena.treino(function(pulou)
		banner(pulou and "BOA JORNADA!" or "MUITO BEM!", "Agora siga a seta da missão", 0xffd070)
	end)
end
oFinal = function()
	hud.Visible, ctl.Visible = false, false
	Cena.fim(function()
		hud.Visible, ctl.Visible = not limpa, not limpa
		banner("🌌 VOCÊ É ONIPRESENTE!", "Abra o mapa e toque em qualquer lugar", 0xd8b8ff)
	end)
end
U_.treina, U_.verFinal = treina, function()
	fecha()
	oFinal()
end
-- apertou Jogar (ou outro botão) na tela inicial
comeca = function(depois: string?)
	entrou = true
	if not estado.classe then
		abreCriacao()
		return
	end
	hud.Visible = true
	montaBotoes()
	if depois == "arena" then
		vaiArena()
	elseif depois then
		abre(depois)
	else
		task.delay(0.8, capitulo)
	end
end
-- quem está escondido fica transparente; quem rastreia vê os inimigos brilhando
local somem: any = {}
local function aparencias(c: Model)
	for _, pl in Players:GetPlayers() do
		local m = pl.Character
		local q = m and m:GetAttribute("Oculto") == true
		if m and somem[m] ~= (q or nil) then
			somem[m] = q or nil
			for _, x in m:GetDescendants() do
				if x:IsA("BasePart") then
					x.LocalTransparencyModifier = q and (pl == eu and 0.65 or 0.92) or 0
				end
			end
		end
	end
	local ve = (c:GetAttribute("Ve") or 0) > workspace:GetServerTimeNow()
	local n = 0
	for _, m in fMon:GetChildren() do
		local b = m:FindFirstChild("Brilho")
		local preso = m == Camera.alvo
		local q = m:FindFirstChild("HumanoidRootPart") :: BasePart?
		local quer = preso or ve and n < 20 and q and (q.Position - (c.PrimaryPart :: BasePart).Position).Magnitude < 130
		if quer then
			n += 1
			if not b then
				b = novo("Highlight", m, { Name = "Brilho", FillTransparency = 0.8, OutlineTransparency = 0.1 })
			end
			b.FillColor = hx(preso and 0xffd060 or 0xff5a3a)
			b.OutlineColor = b.FillColor
		elseif b then
			b:Destroy()
		end
	end
end
local reinoAtual, covilAqui = -1, false
local ultLento = 0
Run.RenderStepped:Connect(function(dt)
	local agora = os.clock()
	for _, v in vitrines do
		v.passo(dt)
	end
	do
		local c, r = corpo()
		if gira ~= 0 then
			Camera.gira(gira * dt * 2.4)
		end
		Camera.passo(dt, c, r, pc and estado ~= nil and estado.classe ~= nil, ocupada())
		local s = c and c:GetAttribute("Sala")
		Luz.passo(dt, math.max(0, reinoAtual), covilAqui, s, c ~= nil and c:GetAttribute("Max") == "vampiro")
		if jan and jan.passo then
			jan.passo()
		end
	end
	Cena.passo(dt, math.max(0, reinoAtual))
	do
		local c, r = corpo()
		Musica.passo(dt, { pos = r and entrou and r.Position or nil, fMon = fMon, titulo = not entrou, chefe = cxChefe.Visible, reino = math.max(0, reinoAtual), sala = c ~= nil and c:GetAttribute("Sala") ~= nil })
	end
	local cam = workspace.CurrentCamera
	if Efeitos.forca > 0.01 and cam then
		local f = Efeitos.forca
		cam.CFrame *= CFrame.Angles((math.random() - 0.5) * 0.05 * f, (math.random() - 0.5) * 0.05 * f, 0)
		Efeitos.forca = f * math.exp(-dt * 7)
	end
	local c, r, h = corpo()
	if c and r and h then
		local base = c:GetAttribute("VelBase")
		if base then
			local v = base * (corre and not c:GetAttribute("Defende") and not c:GetAttribute("Agacha") and 1.5 or 1) * (segura and agora - segura > 0.28 and 0.55 or 1)
			if math.abs(h.WalkSpeed - v) > 0.05 then
				h.WalkSpeed = v
			end
		end
		if atacando then
			if ocupada() then
				atacando = false
			elseif agora > prox then
				golpe()
			end
		end
		if segura and agora - segura > 0.2 then
			if not c:GetAttribute("Segurando") then
				c:SetAttribute("Segurando", true)
			end
			if agora - segura > 0.8 and not avisouCarga then
				avisouCarga = true
				Efeitos.som("saca", r.Position, 0.5, 1.4)
				Efeitos.faz("giro", r.Position - V3(0, 2, 0), { raio = 3 })
			end
		end
		tVida.Text = math.ceil(h.Health) .. " / " .. math.floor(h.MaxHealth)
		bVida.Size = UDim2.fromScale(math.clamp(h.Health / math.max(1, h.MaxHealth), 0, 1), 1)
	else
		bVida.Size = UDim2.fromScale(0, 1)
		tVida.Text = "0"
	end
	tMana.Text = math.floor(manaA) .. "/" .. math.floor(manaM)
	bMana.Size = UDim2.fromScale(math.clamp(manaA / math.max(1, manaM), 0, 1), 1)
	for _, q in bots do
		if q.s.Parent then
			local f = q.ate - agora
			q.s.Visible = f > 0
			if f > 0 then
				q.t.Text = f > 1 and tostring(math.ceil(f)) or string.format("%.1f", f):gsub("%.", ",")
			end
		end
	end
	if agora - ultLento > 0.25 and r then
		ultLento = agora
		-- guia da missão
		local d = destino(r.Position)
		local dist = d and ((d - r.Position) * V3(1, 0, 1)).Magnitude or 0
		guiaG.Enabled = d ~= nil and dist > 14 and not ocupada()
		-- bússola do cartão da missão: aponta para o destino, vista da câmera
		if d and cam then
			local v = cam.CFrame:VectorToObjectSpace((d - r.Position) * V3(1, 0, 1))
			bussola.Rotation = math.deg(math.atan2(v.X, -v.Z))
		end
		tOnde.Text = "Cap. " .. E.capitulo(estado and estado.missao or 1) .. (d and " · " .. math.floor(dist / 3) .. " m" or "")
		if d then
			guiaP.CFrame = CF(d + V3(0, 9 + math.min(20, dist * 0.04), 0))
			guiaT.Text = "◆\n" .. math.floor(dist / 3) .. " m"
		end
		miniPasso(r, d)
		aparencias(c :: Model)
		if bSair then
			bSair.Visible = (c :: Model):GetAttribute("Sala") ~= nil
		end
		covilAqui = (r.Position - Mapa.COVIL).Magnitude < 210
		-- barra do chefe
		local mel, md = nil, 90
		for _, m in fMon:GetChildren() do
			if m:GetAttribute("Chefe") and not m:GetAttribute("Morto") then
				local q = m:FindFirstChild("HumanoidRootPart") :: BasePart?
				if q and (q.Position - r.Position).Magnitude < md then
					mel, md = m, (q.Position - r.Position).Magnitude
				end
			end
		end
		cxChefe.Visible = mel ~= nil
		avisos.Position = U2(0.5, 0, 0, mel and 50 or 10)
		if mel then
			tChefe.Text = (mel :: Instance):GetAttribute("Chefe") :: string
			local b = (mel :: Instance):FindFirstChild("Placa")
			local f = b and b:FindFirstChild("Barra")
			local ch = f and f:FindFirstChild("Cheio") :: Frame?
			if ch then
				bChefe.Size = UDim2.fromScale(ch.Size.X.Scale, 1)
			end
		end
		-- nome e céu do reino
		local rn = ondeEstou(r.Position)
		-- o chão ganha as cores do reino em que você está
		local pal = rn > 0 and rn or (r.Position * V3(1, 0, 1)).Magnitude < 300 and 0 or nil
		if pal ~= paleta or not pintou then
			pintou, paleta = true, pal
			Mapa.pinta(workspace.Terrain, pal)
		end
		if (c :: Model):GetAttribute("Sala") then
			reinoAtual = -1
		elseif rn ~= reinoAtual then
			reinoAtual = rn
			local q = Dados.REINOS[rn]
			local covil = rn == 0 and (r.Position - Mapa.COVIL).Magnitude < 180
			if hud.Visible then
				if q then
					mostra(q.n .. ": " .. q.r, "normal")
				else
					mostra(covil and "Covil do Dragão" or "Região Central: o encontro dos reinos", "normal")
				end
			end
		end
	end
end)
fnPede:InvokeServer("estado")
task.spawn(function()
	while not estado do
		task.wait(1)
		fnPede:InvokeServer("estado")
	end
end)
