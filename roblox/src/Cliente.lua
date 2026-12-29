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

for _, t in { Enum.CoreGuiType.Health, Enum.CoreGuiType.Backpack, Enum.CoreGuiType.EmotesMenu } do
	pcall(function()
		StarterGui:SetCoreGuiEnabled(t, false)
	end)
end

-- ===================== LUZ E CÉU =====================
Lighting.Brightness = 2.4
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.7
Lighting.OutdoorAmbient = Color3.fromRGB(122, 124, 138)
Lighting.GlobalShadows = true
local function posluz(classe, props)
	local e = Instance.new(classe)
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = Lighting
	return e
end
local atm = posluz("Atmosphere", { Density = 0.28, Offset = 0.1, Haze = 1.2, Glare = 0.2, Color = Color3.fromRGB(200, 215, 235), Decay = Color3.fromRGB(120, 130, 160) }) :: Atmosphere
posluz("BloomEffect", { Intensity = 0.5, Size = 20, Threshold = 1.6 })
posluz("SunRaysEffect", { Intensity = 0.05, Spread = 0.8 })
local tom = posluz("ColorCorrectionEffect", { Saturation = 0.1, Contrast = 0.07 }) :: ColorCorrectionEffect

-- ===================== FERRAMENTAS DE TELA =====================
local OURO, CREME, FUNDO = 0xd8b060, 0xf4ead0, 0x17131c
local gui = Instance.new("ScreenGui")
gui.Name = "Legends"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 5
gui.Parent = eu:WaitForChild("PlayerGui")
local function novo(classe: string, pai: Instance, props): any
	local o = Instance.new(classe) :: any
	if o:IsA("GuiObject") then
		o.BorderSizePixel = 0
	end
	for k, v in props do
		o[k] = v
	end
	o.Parent = pai
	return o
end
local function canto(o, r)
	novo("UICorner", o, { CornerRadius = UDim.new(0, r) })
	return o
end
local function borda(o, c, g: number?, t: number?)
	return novo("UIStroke", o, { Color = hx(c), Thickness = g or 1.5, Transparency = t or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function quadro(pai, pos, tam, c, transp: number?, r: number?)
	local f = novo("Frame", pai, { Position = pos, Size = tam, BackgroundColor3 = hx(c), BackgroundTransparency = transp or 0 })
	if r then
		canto(f, r)
	end
	return f
end
local function texto(pai, t, pos, tam, px, c: number?, extra): any
	local o = novo("TextLabel", pai, { Text = t, Position = pos, Size = tam, TextSize = px, TextColor3 = hx(c or CREME), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
	for k, v in extra or {} do
		o[k] = v
	end
	return o
end
local function botao(pai, t, pos, tam, px, fn, c: number?): any
	local b = novo("TextButton", pai, { Text = t, Position = pos, Size = tam, TextSize = px, TextColor3 = hx(CREME), BackgroundColor3 = hx(c or 0x3a2f28), Font = Enum.Font.GothamBold, AutoButtonColor = true, TextWrapped = true })
	canto(b, 10)
	borda(b, OURO, 1.2, 0.35)
	if fn then
		b.Activated:Connect(fn)
	end
	return b
end
-- *palavra* vira destaque dourado
local function destaca(t: string): string
	return (t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub("%*(.-)%*", '<font color="#ffd060"><b>%1</b></font>'))
end

-- ===================== PAINEL DE CIMA =====================
local hud = novo("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Name = "Painel" })
local card = quadro(hud, UO(10, 8), UO(206, 62), FUNDO, 0.35, 12)
local rosto = texto(card, "👤", UO(6, 6), UO(36, 36), 26, CREME, { TextXAlignment = Enum.TextXAlignment.Center })
local tMaestria = texto(card, "Maestria 1", UO(3, 42), UO(60, 14), 10, 0xffd890)
local function barra(y, h, c)
	local f = quadro(card, UO(48, y), UO(150, h), 0x0c0a10, 0.2, 5)
	local d = quadro(f, UO(0, 0), UDim2.fromScale(1, 1), c, 0, 5)
	local t = texto(f, "", UO(0, 0), UDim2.fromScale(1, 1), 10, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 3, TextStrokeTransparency = 0.5 })
	return d, t
end
local bVida, tVida = barra(8, 15, 0xc8362e)
local bMana, tMana = barra(26, 10, 0x3a78d8)
tMana.TextSize = 9
local tMoeda = texto(card, "🪙 0", UO(66, 40), UO(62, 16), 12, 0xffd860, { Font = Enum.Font.GothamBold })
local tHonra = texto(card, "🎖️ 0", UO(130, 40), UO(66, 16), 12, 0xe8e0f0, { Font = Enum.Font.GothamBold })
local bXp = quadro(card, U2(0, 8, 1, -4), U2(0, 0, 0, 2), 0xffd060, 0, 2)
local cardM = quadro(hud, UO(10, 74), UO(206, 32), FUNDO, 0.45, 10)
local tMissao = texto(cardM, "", UO(9, 0), U2(1, -14, 1, 0), 12, CREME, { RichText = true })
-- chefe
local cxChefe = novo("Frame", hud, { AnchorPoint = V2(0.5, 0), Position = U2(0.5, 0, 0, 8), Size = U2(0.36, 0, 0, 34), BackgroundTransparency = 1, Visible = false })
novo("UISizeConstraint", cxChefe, { MaxSize = V2(460, 34) })
local tChefe = texto(cxChefe, "", UO(0, 0), U2(1, 0, 0, 18), 15, 0xffc070, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Merriweather, TextStrokeTransparency = 0.4 })
local fChefe = quadro(cxChefe, UO(0, 20), U2(1, 0, 0, 10), 0x120c0c, 0.15, 5)
borda(fChefe, OURO, 1.2, 0.3)
local bChefe = quadro(fChefe, UO(0, 0), UDim2.fromScale(1, 1), 0xd8402a, 0, 5)
-- título do reino e avisos
local tReino = texto(hud, "", U2(0, 0, 0.2, 0), U2(1, 0, 0, 46), 36, 0xffe2a0, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Merriweather, TextTransparency = 1, TextStrokeTransparency = 1 })
local tPovo = texto(hud, "", U2(0, 0, 0.2, 44), U2(1, 0, 0, 20), 15, CREME, { TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, TextStrokeTransparency = 1 })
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
	local o = novo("TextLabel", avisos, { Text = t, LayoutOrder = ordem, AutomaticSize = Enum.AutomaticSize.XY, Size = UO(0, 24), TextSize = 14, Font = Enum.Font.GothamBold, TextColor3 = hx(CORAV[tipo or "normal"] or CREME), BackgroundColor3 = hx(FUNDO), BackgroundTransparency = 0.35, TextWrapped = true })
	canto(o, 9)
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
	local v = novo("ViewportFrame", pai, { Position = pos, Size = tam, BackgroundColor3 = hx(0x2a2432), BackgroundTransparency = 0.2, Ambient = Color3.fromRGB(170, 165, 175), LightColor = Color3.fromRGB(255, 244, 225), LightDirection = V3(-0.6, -1, 0.9) })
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
local function abreCriacao()
	if criacao then
		return
	end
	local baixo = telaCheia()
	local esc = { raca = "humano", classe = "guerreiro", cabelo = 1, corte = 1 }
	local f = quadro(gui, UO(0, -80), U2(1, 0, 1, 80), 0x120e18, 0)
	f.ZIndex = 20
	criacao = f
	novo("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(hx(0x9a8ab0), hx(0xffffff)) })
	local d = novo("Frame", f, { Position = UO(0, 80), Size = U2(1, 0, 1, -80), BackgroundTransparency = 1 })
	texto(d, "LEGENDS OF ETERNIA", UO(0, 2), U2(1, 0, 0, baixo and 26 or 44), baixo and 22 or 36, 0xffe2a0, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.Merriweather })
	local y0 = baixo and 32 or 56
	local vit = vitrine(d, U2(0, 12, 0, y0), U2(0.34, -16, 1, -y0 - 12))
	table.insert(vitrines, vit)
	local lado = novo("ScrollingFrame", d, { Position = U2(0.34, 6, 0, y0), Size = U2(0.66, -18, 1, -y0 - (baixo and 54 or 66)), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y })
	novo("UIListLayout", lado, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local atual: any = {}
	local descR, descC
	local function atualiza()
		for k, bs in atual do
			for id, b in bs do
				local on = esc[k] == id
				b.BackgroundColor3 = hx(on and 0x8a5a1e or 0x2e2734)
			end
		end
		descR.Text = Dados.RACAS[esc.raca].d
		descC.Text = Dados.CLASSES[esc.classe].d
		local cl = Dados.CLASSES[esc.classe]
		vit.mostra({ raca = esc.raca, roupa = cl.roupa, arma = cl.arma, cabelo = esc.cabelo, corte = esc.corte })
	end
	local n = 0
	local function grupo(titulo, k, ids, rot, larg, desc)
		n += 1
		texto(lado, titulo, UO(0, 0), U2(1, 0, 0, 18), 14, 0xffd890, { LayoutOrder = n * 10, Font = Enum.Font.GothamBold })
		local g = novo("Frame", lado, { Size = U2(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = n * 10 + 1 })
		novo("UIGridLayout", g, { CellSize = UO(larg, 34), CellPadding = UO(6, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		atual[k] = {}
		for i, id in ids do
			local b = botao(g, rot(id), UO(0, 0), UO(0, 0), 13, function()
				esc[k] = id
				atualiza()
			end)
			b.LayoutOrder = i
			atual[k][id] = b
		end
		if desc then
			return texto(lado, "", UO(0, 0), U2(1, -8, 0, 32), 12, 0xd8ccd8, { LayoutOrder = n * 10 + 2 })
		end
		return nil
	end
	descR = grupo("Raça", "raca", Dados.ORDEM_RACAS, function(id)
		return Dados.RACAS[id].ic .. " " .. Dados.RACAS[id].n
	end, 126, true)
	descC = grupo("Classe", "classe", Dados.ORDEM_CLASSES, function(id)
		return Dados.CLASSES[id].ic .. " " .. Dados.CLASSES[id].n
	end, 126, true)
	grupo("Corte de cabelo", "corte", { 1, 2, 3, 4 }, function(i)
		return ({ "Curto", "Comprido", "Coque", "Careca" })[i]
	end, 92, false)
	grupo("Cor do cabelo", "cabelo", { 1, 2, 3, 4, 5, 6 }, function(i)
		return ({ "Castanho", "Preto", "Mel", "Loiro", "Ruivo", "Grisalho" })[i]
	end, 92, false)
	local ir
	ir = botao(d, "COMEÇAR A AVENTURA", U2(0.34, 6, 1, baixo and -48 or -58), U2(0.66, -18, 0, baixo and 40 or 46), 17, function()
		ir.Text = "Entrando…"
		if fnPede:InvokeServer("nasce", esc.raca, esc.classe, esc.cabelo, esc.corte) then
			ir.Text = "Pronto!"
		else
			ir.Text = "COMEÇAR A AVENTURA"
		end
	end, 0x9a6a1e)
	atualiza()
end

-- ===================== CONVERSA =====================
local cxFala = quadro(gui, U2(0.5, 0, 1, -128), U2(0.62, 0, 0, 104), FUNDO, 0.08, 14)
cxFala.AnchorPoint = V2(0.5, 0)
cxFala.Visible = false
cxFala.ZIndex = 12
novo("UISizeConstraint", cxFala, { MaxSize = V2(620, 104), MinSize = V2(290, 104) })
borda(cxFala, OURO, 1.5, 0.2)
local tQuem = texto(cxFala, "", UO(16, 8), U2(1, -32, 0, 20), 16, 0xffd060, { Font = Enum.Font.Merriweather })
local tFala = texto(cxFala, "", UO(16, 30), U2(1, -32, 0, 50), 15, CREME, { RichText = true, TextYAlignment = Enum.TextYAlignment.Top })
texto(cxFala, "Toque para continuar", U2(0, 16, 1, -20), U2(1, -32, 0, 14), 11, 0xb8a890, { TextXAlignment = Enum.TextXAlignment.Right })
local bFala = novo("TextButton", cxFala, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", ZIndex = 14 })
local falas, iFala, ctl = {}, 0, nil :: any
local function proxFala()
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
end
bFala.Activated:Connect(proxFala)
local function falar(nome, L_)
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
		hud.Visible = true
		if ctl then
			ctl.Visible = true
		end
	end
end
local ABAS = { { "armas", "⚔️ Armas" }, { "roupas", "👕 Roupas" }, { "atributos", "💪 Atributos" }, { "lembra", "📜 Lembranças" } }
local function abre(aba: string, titulo: string?, loja: boolean?)
	if not estado or not estado.classe then
		return
	end
	fecha()
	if ctl then
		ctl.Visible = false
	end
	local baixo = telaCheia()
	local f = quadro(gui, U2(0.5, 0, 0.5, 0), U2(1, -20, 1, -16), FUNDO, 0.04, 14)
	f.AnchorPoint = V2(0.5, 0.5)
	f.ZIndex = 10
	f.Active = true
	novo("UISizeConstraint", f, { MaxSize = V2(860, 560) })
	borda(f, OURO, 1.6, 0.2)
	hud.Visible = false
	jan = { f = f, aba = aba, loja = loja, titulo = titulo }
	local alt = baixo and 36 or 44
	if loja then
		texto(f, titulo or "Loja", UO(16, 0), U2(1, -190, 0, alt), 18, 0xffe2a0, { Font = Enum.Font.Merriweather })
	else
		for i, a in ABAS do
			local b = botao(f, a[2], U2((i - 1) * 0.2, 8, 0, 5), U2(0.2, -6, 0, alt - 9), 12, function()
				abre(a[1], nil, false)
			end, a[1] == aba and 0x8a5a1e or 0x2e2734)
			b.TextScaled = false
		end
	end
	local tM = texto(f, "🪙 " .. estado.moedas, U2(1, -140, 0, 0), UO(88, alt), 15, 0xffd860, { TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold })
	botao(f, "✕", U2(1, -44, 0, 5), UO(36, alt - 9), 16, fecha, 0x7a2a24)
	local corpo = novo("Frame", f, { Position = UO(10, alt + 2), Size = U2(1, -20, 1, -alt - 12), BackgroundTransparency = 1 })
	if aba == "atributos" then
		local tP = texto(corpo, "", UO(4, 0), U2(1, -8, 0, 22), 15, 0xffd890, { Font = Enum.Font.GothamBold })
		local rol = novo("ScrollingFrame", corpo, { Position = UO(0, 26), Size = U2(1, 0, 1, -26), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIListLayout", rol, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		local val = {}
		for i, a in Dados.ATRIBUTOS do
			local q = quadro(rol, UO(0, 0), U2(1, -8, 0, 46), 0x2a2432, 0, 10)
			q.LayoutOrder = i
			texto(q, a[2], UO(12, 5), U2(1, -140, 0, 19), 15, CREME, { Font = Enum.Font.GothamBold })
			texto(q, a[3], UO(12, 24), U2(1, -140, 0, 17), 12, 0xc8bcc8)
			val[a[1]] = texto(q, "0", U2(1, -112, 0, 0), UO(44, 46), 20, 0xffd860, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold })
			botao(q, "+", U2(1, -58, 0, 6), UO(48, 34), 22, function()
				if fnPede:InvokeServer("ponto", a[1]) then
					Efeitos.som("bom", nil, 0.3, 1.3)
				end
			end, 0x3a6a3a)
		end
		function jan.atualiza()
			tP.Text = "Pontos para usar: " .. estado.pontos .. "   (Maestria " .. estado.maestria .. ", treino " .. math.floor(estado.xp) .. "/" .. estado.falta .. ")"
			for k, t in val do
				t.Text = tostring(estado.atr[k])
			end
		end
		jan.atualiza()
		return
	elseif aba == "lembra" then
		local rol = novo("ScrollingFrame", corpo, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 4, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
		novo("UIListLayout", rol, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
		for i, t in (#estado.lembra > 0 and estado.lembra or { "Você ainda não lembra de nada. Comece falando com o Chefe da Aldeia." }) do
			local q = quadro(rol, UO(0, 0), U2(1, -8, 0, 40), 0x2a2432, 0, 10)
			q.LayoutOrder = i
			texto(q, t, UO(12, 0), U2(1, -24, 1, 0), 14, 0xe8d8ff)
		end
		if estado.semSave then
			texto(rol, "O progresso não está sendo guardado neste servidor.", UO(0, 0), U2(1, 0, 0, 20), 12, 0xff9a8a, { LayoutOrder = 99 })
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
	local pe = quadro(dir, U2(0, 0, 1, -rod + 6), U2(1, -6, 0, rod - 6), 0x2a2432, 0, 10)
	local tN = texto(pe, "", UO(10, 4), U2(1, -150, 0, 20), 15, 0xffe2a0, { Font = Enum.Font.GothamBold })
	local tD = texto(pe, "", UO(10, 24), U2(1, -150, 1, -28), 12, 0xd8ccd8, { TextYAlignment = Enum.TextYAlignment.Top })
	local armas = aba == "armas"
	local sel = armas and estado.arma or estado.roupa
	local itens = {}
	if armas then
		for _, id in Dados.ORDEM_ARMAS do
			local a = Dados.ARMAS[id]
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
				b.BackgroundColor3 = hx(it.id == sel and 0x8a5a1e or uso and 0x35502f or meu and 0x3a3142 or 0x241f2a)
				b.TextColor3 = hx(meu and CREME or 0xb8acb8)
			end
			if it.id == sel then
				tN.Text = it.n
				local f_ = it.a and (" Força " .. string.format("%.1f", it.a.f):gsub("%.", ",") .. ".") or ""
				tD.Text = it.d .. f_
				acao.Text = uso and "Em uso" or meu and "Usar" or (loja and "Comprar\n🪙 " or "Comprar 🪙") .. preco(it)
				acao.BackgroundColor3 = hx(uso and 0x35502f or meu and 0x3a5a7a or estado.moedas >= preco(it) and 0x9a6a1e or 0x5a2a28)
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
	return jan ~= nil or criacao ~= nil or cxFala.Visible
end
-- vira para o inimigo mais perto e devolve a direção do golpe
local function mira(): Vector3?
	local c, r = corpo()
	if not c or not r or not estado then
		return nil
	end
	local a = Dados.ARMAS[estado.arma]
	local alc = a.tiro and math.min(a.al, 85) or a.al + 8
	local olha = workspace.CurrentCamera.CFrame.LookVector * V3(1, 0, 1)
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
	local para = mel and (mel :: BasePart).Position or r.Position + olha * 20
	local p2 = V3(para.X, r.Position.Y, para.Z)
	if (p2 - r.Position).Magnitude > 0.5 and (mel or a.tiro) then
		r.CFrame = CFrame.lookAt(r.Position, p2)
	end
	if mel then
		return (para - (r.Position + V3(0, 0.6, 0))).Unit
	end
	return a.tiro and olha or r.CFrame.LookVector
end
local segura: number? = nil
local prox = 0
local avisouCarga = false
local function atacaIni()
	if ocupada() or not corpo() then
		return
	end
	segura = os.clock()
	avisouCarga = false
end
local function atacaFim()
	local s = segura
	segura = nil
	local c = eu.Character
	if c then
		c:SetAttribute("Segurando", nil)
	end
	if not s or ocupada() or not estado then
		return
	end
	local d = os.clock() - s
	local dir = mira()
	local _, r = corpo()
	if not r then
		return
	end
	if d > 0.28 then
		evAcao:FireServer("forte", dir, math.clamp(d / 0.8, 0, 1))
		Efeitos.som("corte", r.Position, 0.6, 0.75)
	elseif os.clock() > prox then
		local a = Dados.ARMAS[estado.arma]
		prox = os.clock() + a.d * 0.9
		evAcao:FireServer("atacar", dir)
		if not a.tiro then
			Efeitos.som("corte", r.Position, 0.45, a.dm and 0.8 or 1.1)
		end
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
	local _, r, h = corpo()
	if not r or not h or ocupada() or os.clock() < proxEsq then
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
local function poder(n: number)
	if ocupada() then
		return
	end
	evAcao:FireServer("poder", mira(), n)
end
local corre = false
local bCorre: any
local function alternaCorre(v: boolean?)
	corre = if v == nil then not corre else v
	if bCorre then
		bCorre.BackgroundColor3 = hx(corre and 0x8a5a1e or 0x241f2a)
	end
end

ctl = novo("Frame", gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = true })
local bots: any = {}
local function redondo(ic, d, x, y, t: string?): any
	local b = novo("TextButton", ctl, { Text = ic, TextSize = d * 0.46, AnchorPoint = V2(1, 1), Position = U2(1, -x, 1, -y), Size = UO(d, d), BackgroundColor3 = hx(0x241f2a), BackgroundTransparency = 0.25, TextColor3 = hx(CREME), Font = Enum.Font.GothamBold, AutoButtonColor = true })
	canto(b, 200)
	borda(b, OURO, 1.8, 0.25)
	if t then
		texto(b, t, U2(0, -10, 1, -4), U2(1, 20, 0, 13), 10, CREME, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, TextWrapped = false })
	end
	return b
end
local tecla = UIS.KeyboardEnabled and not UIS.TouchEnabled
local function montaBotoes()
	for _, o in ctl:GetChildren() do
		o:Destroy()
	end
	bots = {}
	local toque = UIS.TouchEnabled
	-- o botão de pular do próprio Roblox fica no canto; os nossos ficam em volta dele
	local peq = math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) <= 500
	local k = peq and 1 or 1.45
	if toque then
		local at = redondo("⚔️", 78 * k, 108 * k, 16 * k)
		at.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				atacaIni()
				evAcao:FireServer("segura")
				i.Changed:Connect(function()
					if i.UserInputState == Enum.UserInputState.End or i.UserInputState == Enum.UserInputState.Cancel then
						atacaFim()
					end
				end)
			end
		end)
		bots.atacar = at
		redondo("💨", 52 * k, 194 * k, 14 * k, "Esquiva").Activated:Connect(esquiva)
		bCorre = redondo("🏃", 44 * k, 254 * k, 14 * k, "Correr")
		bCorre.Activated:Connect(function()
			alternaCorre()
		end)
	end
	for i = 1, 4 do
		local id = estado and estado.classe and (i == 4 and Dados.HAB_RACA[estado.raca] or Dados.CLASSES[estado.classe].hab[i])
		if id then
			local h = Dados.HAB[id]
			local b
			if toque then
				b = redondo(h.ic, 52 * k, (14 + (i - 1) * 60) * k, 104 * k, h.n)
			else
				b = redondo(h.ic, 54, 14 + (4 - i) * 66, 30, i .. ". " .. h.n)
				b.Position = U2(0.5, -170 + i * 78, 1, -26)
			end
			b.Activated:Connect(function()
				poder(i)
			end)
			local s = novo("Frame", b, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = hx(0x000000), BackgroundTransparency = 0.4, Visible = false, ZIndex = 3 })
			canto(s, 200)
			local t = texto(s, "", UO(0, 0), UDim2.fromScale(1, 1), 17, 0xffffff, { TextXAlignment = Enum.TextXAlignment.Center, Font = Enum.Font.GothamBold, ZIndex = 4 })
			bots[i] = { s = s, t = t, ate = 0 }
		end
	end
	local mo = novo("TextButton", ctl, { Text = "🎒", TextSize = 22, AnchorPoint = V2(1, 0), Position = U2(1, -10, 0, 8), Size = UO(44, 44), BackgroundColor3 = hx(0x241f2a), BackgroundTransparency = 0.25, TextColor3 = hx(CREME) })
	canto(mo, 12)
	borda(mo, OURO, 1.6, 0.3)
	mo.Activated:Connect(function()
		abre("armas")
	end)
	local vo = novo("TextButton", ctl, { Text = "🏠", TextSize = 20, AnchorPoint = V2(1, 0), Position = U2(1, -60, 0, 8), Size = UO(44, 44), BackgroundColor3 = hx(0x241f2a), BackgroundTransparency = 0.25, TextColor3 = hx(CREME) })
	canto(vo, 12)
	borda(vo, OURO, 1.6, 0.3)
	vo.Activated:Connect(function()
		fnPede:InvokeServer("voltar")
	end)
	if tecla then
		texto(ctl, "Clique: atacar (segure: golpe forte) · Q: esquiva · Shift: correr · 1 a 4: poderes · E: falar · B: mochila", U2(0, 12, 1, -20), U2(1, -24, 0, 14), 11, 0xd8ccd8, { TextStrokeTransparency = 0.6 })
	end
	ctl.Visible = estado ~= nil and estado.classe ~= nil and not ocupada()
end

UIS.InputBegan:Connect(function(i, usado)
	if usado then
		return
	end
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		atacaIni()
		evAcao:FireServer("segura")
		return
	end
	local t = i.KeyCode
	if t == Enum.KeyCode.Q or t == Enum.KeyCode.ButtonB then
		esquiva()
	elseif t == Enum.KeyCode.LeftShift or t == Enum.KeyCode.ButtonL3 then
		alternaCorre(true)
	elseif t == Enum.KeyCode.One then
		poder(1)
	elseif t == Enum.KeyCode.Two then
		poder(2)
	elseif t == Enum.KeyCode.Three then
		poder(3)
	elseif t == Enum.KeyCode.Four then
		poder(4)
	elseif t == Enum.KeyCode.ButtonR2 then
		atacaIni()
		evAcao:FireServer("segura")
	elseif t == Enum.KeyCode.B then
		if jan then
			fecha()
		elseif not ocupada() then
			abre("armas")
		end
	elseif t == Enum.KeyCode.Return and cxFala.Visible then
		proxFala()
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.KeyCode == Enum.KeyCode.ButtonR2 then
		atacaFim()
	elseif i.KeyCode == Enum.KeyCode.LeftShift then
		alternaCorre(false)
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
evAbre.OnClientEvent:Connect(function(tipo, nome, L_)
	if tipo == "fala" then
		fecha()
		falar(nome, L_)
	else
		abre(tipo, nome, true)
	end
end)
evEstado.OnClientEvent:Connect(function(e)
	local antes = estado
	estado = e
	if not e.classe then
		abreCriacao()
		return
	end
	if criacao then
		criacao:Destroy()
		criacao = nil
		vitrines = {}
	end
	hud.Visible = jan == nil
	if not antes or antes.classe ~= e.classe or antes.raca ~= e.raca then
		montaBotoes()
	end
	rosto.Text = Dados.RACAS[e.raca].ic
	tMaestria.Text = "Maestria " .. e.maestria
	tMoeda.Text = "🪙 " .. e.moedas
	tHonra.Text = "🎖️ " .. e.honra
	manaA, manaM = e.mana or manaA, e.manaMax or manaM
	bXp.Size = U2(math.clamp(e.xp / e.falta, 0, 1) * 0.92, 0, 0, 2)
	local m = Dados.MISSOES[e.missao]
	tMissao.Text = '<font color="#ffd060">◆</font> ' .. m.t .. (e.alvo and " (" .. e.conta .. "/" .. e.alvo .. ")" or "")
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
				pulos = 0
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
local guiaT = texto(guiaG, "", UO(0, 0), UDim2.fromScale(1, 1), 13, 0xffe08a, { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, Font = Enum.Font.GothamBold })
local function ondeEstou(p: Vector3): number
	for i = 1, #Dados.REINOS do
		if ((Mapa.lugar(i).Position - p) * V3(1, 0, 1)).Magnitude < 330 then
			return i
		end
	end
	return 0
end
local LUG: any = { poco = V3(0, 0, -50), castelo = V3(0, 0, 44), portao = V3(0, 0, -126) }
local function destino(p: Vector3): Vector3?
	if not estado or not estado.classe then
		return nil
	end
	local m = Dados.MISSOES[estado.missao]
	local reino, pos = 1, nil
	if m.i == "fala" then
		if m.npc == "bruxa" then
			reino, pos = 0, V3(0, 0, -48)
		else
			pos = Mapa.ponto(1, V3(-14, 0, -34))
		end
	elseif m.i == "lugares" then
		for k, v in LUG do
			if not estado.lugares[k] and (not pos or (Mapa.ponto(1, v) - p).Magnitude < (pos - p).Magnitude) then
				pos = Mapa.ponto(1, v)
			end
		end
	elseif m.i == "monstros" then
		pos = Mapa.ponto(1, Mapa.CAMPOS[3])
	elseif m.i == "chefe" then
		if m.k == "ignaroth" then
			reino, pos = 0, Mapa.COVIL
		else
			for i, r in Dados.REINOS do
				if r.chefe and r.chefe.id == m.k then
					reino, pos = i, Mapa.ponto(i, Mapa.ARENA)
				end
			end
		end
	end
	if not pos then
		return nil
	end
	local aqui = ondeEstou(p)
	if aqui == reino then
		return pos
	elseif aqui == 0 then
		local g = math.pi / 2 + (reino - 1) * 2 * math.pi / #Dados.REINOS
		return V3(math.cos(g) * 118, 0, math.sin(g) * 118)
	end
	return Mapa.ponto(aqui, Mapa.PORTAL)
end
local reinoAtual = -1
local ultLento = 0
Run.RenderStepped:Connect(function(dt)
	local agora = os.clock()
	for _, v in vitrines do
		v.passo(dt)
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
			local v = base * (corre and 1.5 or 1) * (segura and agora - segura > 0.28 and 0.55 or 1)
			if math.abs(h.WalkSpeed - v) > 0.05 then
				h.WalkSpeed = v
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
		tVida.Text = math.ceil(h.Health) .. "/" .. math.floor(h.MaxHealth)
		bVida.Size = UDim2.fromScale(math.clamp(h.Health / math.max(1, h.MaxHealth), 0, 1), 1)
	else
		bVida.Size = UDim2.fromScale(0, 1)
		tVida.Text = "0"
	end
	tMana.Text = math.floor(manaA) .. "/" .. math.floor(manaM)
	bMana.Size = UDim2.fromScale(math.clamp(manaA / math.max(1, manaM), 0, 1), 1)
	for i = 1, 4 do
		local q = bots[i]
		if q then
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
		if d then
			guiaP.CFrame = CF(d + V3(0, 9 + math.min(20, dist * 0.04), 0))
			guiaT.Text = "◆\n" .. math.floor(dist / 3) .. " m"
		end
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
		if rn ~= reinoAtual then
			reinoAtual = rn
			local q = Dados.REINOS[rn]
			local covil = rn == 0 and (r.Position - Mapa.COVIL).Magnitude < 180
			if hud.Visible then
				if q then
					banner(q.n, q.r, q.cor)
				else
					banner(covil and "Covil do Dragão" or "Região Central", "O encontro dos reinos", 0xe0c8ff)
				end
			end
			local cr = q and hx(q.ceu) or Color3.fromRGB(196, 206, 236)
			TS:Create(atm, TweenInfo.new(3), { Color = cr, Decay = cr:Lerp(Color3.new(0.25, 0.25, 0.4), 0.55), Density = q and (q.id == "nethrak" or q.id == "nocthar") and 0.38 or 0.28 }):Play()
			TS:Create(tom, TweenInfo.new(3), { TintColor = Color3.new(1, 1, 1):Lerp(cr, 0.16) }):Play()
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
