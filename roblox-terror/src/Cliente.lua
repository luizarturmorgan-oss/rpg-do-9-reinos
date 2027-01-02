-- Câmera, controles (teclado e mouse, ou toque no celular), lanterna e telas
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local pasta = RS:WaitForChild("Turno")
local Acao, Efeito, Estado = pasta:WaitForChild("Acao"), pasta:WaitForChild("Efeito"), pasta:WaitForChild("Estado")
local Anim = require(pasta:WaitForChild("Anim"))
local Bonecos = require(pasta:WaitForChild("Bonecos"))
local eu = Players.LocalPlayer
local cam = workspace.CurrentCamera
local V3, CF, C3 = Vector3.new, CFrame.new, Color3.fromRGB
local ANDA, CORRE, AGACHA = 11, 20, 6

-- ---------- telas ----------
local gui = Instance.new("ScreenGui")
gui.Name = "Turno"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = eu:WaitForChild("PlayerGui")
local TOQUE = UIS.TouchEnabled and not UIS.KeyboardEnabled
-- em tela pequena tudo encolhe junto
local ESCALA = math.clamp(cam.ViewportSize.Y / 660, 0.5, 1)
local function encolhe(o)
	local u = Instance.new("UIScale")
	u.Scale = ESCALA
	u.Parent = o
end
local function novo(classe, pai, pr)
	local o = Instance.new(classe)
	for k, v in pr do
		o[k] = v
	end
	o.Parent = pai
	return o
end
local function canto(o, r)
	novo("UICorner", o, { CornerRadius = UDim.new(0, r) })
end
local TITULO, TEXTO = Enum.Font.FredokaOne, Enum.Font.GothamBold
local function texto(pai, t, tam, pos, size, pr)
	local o = novo("TextLabel", pai, { Text = t, TextSize = tam, Position = pos, Size = size, BackgroundTransparency = 1, Font = TEXTO, TextColor3 = C3(245, 240, 228), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
	for k, v in pr or {} do
		o[k] = v
	end
	return o
end
local hud = novo("Frame", gui, { Name = "Hud", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local cartao = novo("Frame", hud, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, TOQUE and 40 or 64), Size = UDim2.fromOffset(360, 92), BackgroundColor3 = C3(18, 20, 34), BackgroundTransparency = 0.25, BorderSizePixel = 0 })
canto(cartao, 12)
local relogio = texto(cartao, "00:00", 30, UDim2.fromOffset(16, 8), UDim2.fromOffset(120, 34), { Font = TITULO, TextColor3 = C3(255, 214, 120) })
local tarefaT = texto(cartao, "", 16, UDim2.fromOffset(16, 42), UDim2.new(1, -32, 0, 42), { TextYAlignment = Enum.TextYAlignment.Top })
encolhe(cartao)
-- no celular o canto de baixo é do direcional, então vida e fôlego sobem
local coracoes = texto(hud, "", 30, TOQUE and UDim2.fromOffset(24, 62) or UDim2.new(0, 24, 1, -112), UDim2.fromOffset(200, 34), { TextColor3 = C3(240, 74, 84) })
encolhe(coracoes)
local function barra(y, nome, cor)
	local b = novo("Frame", hud, { Position = TOQUE and UDim2.fromOffset(24, 92) or UDim2.new(0, 24, 1, y), Size = UDim2.fromOffset(200, 16), BackgroundColor3 = C3(18, 20, 34), BackgroundTransparency = 0.25, BorderSizePixel = 0 })
	canto(b, 8)
	encolhe(b)
	local f = novo("Frame", b, { Name = "Cheio", Size = UDim2.fromScale(1, 1), BackgroundColor3 = cor, BorderSizePixel = 0 })
	canto(f, 8)
	local t = texto(b, nome, 12, UDim2.fromOffset(10, 0), UDim2.new(1, -20, 1, 0))
	return f, t
end
local folego = barra(-70, "Fôlego", C3(96, 190, 120))
-- cartão do bebê, à direita
local cb = novo("Frame", hud, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, TOQUE and 40 or 64), Size = UDim2.fromOffset(230, 92), BackgroundColor3 = C3(18, 20, 34), BackgroundTransparency = 0.25, BorderSizePixel = 0 })
canto(cb, 12)
encolhe(cb)
local bebeT = texto(cb, "Bebê", 16, UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 20))
local function barrinha(y, nome, cor)
	texto(cb, nome, 12, UDim2.fromOffset(14, y), UDim2.fromOffset(50, 14))
	local b = novo("Frame", cb, { Position = UDim2.fromOffset(66, y + 2), Size = UDim2.fromOffset(150, 10), BackgroundColor3 = C3(50, 54, 74), BorderSizePixel = 0 })
	canto(b, 5)
	local f = novo("Frame", b, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = cor, BorderSizePixel = 0 })
	canto(f, 5)
	return f
end
local fomeB, choroB = barrinha(38, "Fome", C3(240, 170, 70)), barrinha(62, "Choro", C3(110, 170, 250))
local itens = texto(hud, "", 16, UDim2.new(0.5, 0, 1, -40), UDim2.fromOffset(500, 44), { AnchorPoint = Vector2.new(0.5, 1), TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.5 })
local avisoT = texto(hud, "", 24, UDim2.new(0.5, 0, 0, TOQUE and 104 or 176), UDim2.fromOffset(700, 60), { AnchorPoint = Vector2.new(0.5, 0), Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3, TextTransparency = 1 })
encolhe(itens)
encolhe(avisoT)
local mira = novo("Frame", hud, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = C3(255, 255, 255), BackgroundTransparency = 0.4, BorderSizePixel = 0 })
canto(mira, 3)
local perigo = novo("Frame", gui, { Name = "Perigo", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(120, 0, 10), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 0 })
-- marcador que aponta para o bebê
local marca = novo("BillboardGui", eu.PlayerGui, { Name = "MarcaBebe", ResetOnSpawn = false, Size = UDim2.fromOffset(120, 40), AlwaysOnTop = true, StudsOffset = V3(0, 2.6, 0), Enabled = false, LightInfluence = 0 })
local marcaT = texto(marca, "Bebê", 15, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), { TextXAlignment = Enum.TextXAlignment.Center, TextStrokeTransparency = 0.3 })

-- tela inicial e tela de fim
local inicio = novo("Frame", gui, { Name = "Inicio", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(10, 12, 24), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 5 })
local caixa = novo("Frame", inicio, { Name = "Caixa", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(940, 460), BackgroundTransparency = 1, ZIndex = 5 })
encolhe(caixa)
texto(caixa, "Turno da Meia-Noite", 64, UDim2.new(0.5, -450, 0.5, -210), UDim2.fromOffset(900, 76), { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = C3(255, 214, 120), ZIndex = 6 })
texto(caixa, "Você e seus amigos são babás. Cuidem do bebê até as 6h e não deixem as criaturas levarem ele.", 19, UDim2.new(0.5, -330, 0.5, -128), UDim2.fromOffset(660, 50), { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 6 })
local TECLAS = {
	{ "W A S D", "Andar" }, { "Mouse", "Olhar (M solta o mouse)" }, { "Shift", "Correr (faz barulho)" }, { "C", "Agachar" }, { "E", "Usar, pegar, abrir" },
	{ "Clique", "Bater / empurrar" }, { "Q", "Colocar o bebê no chão" }, { "V", "Voadora" }, { "T", "TACAR o bebê" }, { "F", "Lanterna" }, { "R", "Cair mole" },
}
if TOQUE then
	TECLAS = {
		{ "Esquerda", "Arraste para andar" }, { "Direita", "Arraste para olhar" }, { "Correr", "Faz barulho" }, { "Agachar", "Anda sem barulho" }, { "Bater", "Empurra ou usa a frigideira" },
		{ "Chão", "Coloca o bebê no chão" }, { "Voadora", "Pé na cara do bicho" }, { "Tacar", "Arremessa o bebê" }, { "Cair", "Cai mole" },
	}
end
for i, q in TECLAS do
	local x, y = (i - 1) % 2, math.floor((i - 1) / 2)
	local p = UDim2.new(0.5, -330 + x * 340, 0.5, -66 + y * 29)
	texto(caixa, q[1], 16, p, UDim2.fromOffset(90, 24), { TextColor3 = C3(255, 214, 120), ZIndex = 6 })
	texto(caixa, q[2], 16, p + UDim2.fromOffset(96, 0), UDim2.fromOffset(230, 24), { ZIndex = 6 })
end
local jogar = novo("TextButton", caixa, { Name = "Jogar", Text = "Jogar", Font = TITULO, TextSize = 30, TextColor3 = C3(30, 20, 10), BackgroundColor3 = C3(255, 196, 84), Position = UDim2.new(0.5, -120, 0.5, 116), Size = UDim2.fromOffset(240, 60), ZIndex = 6, BorderSizePixel = 0 })
canto(jogar, 14)
texto(caixa, "Falar no chat também faz barulho. Fiquem quietos...", 15, UDim2.new(0.5, -300, 0.5, 188), UDim2.fromOffset(600, 24), { TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 0.25, ZIndex = 6 })
local meio = novo("Frame", gui, { Name = "Meio", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0, Visible = false, ZIndex = 3 })
local caixaM = novo("Frame", meio, { Name = "Caixa", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(940, 300), BackgroundTransparency = 1, ZIndex = 3 })
encolhe(caixaM)
local meioT = texto(caixaM, "", 60, UDim2.new(0.5, -450, 0.5, -70), UDim2.fromOffset(900, 76), { Font = TITULO, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
local meioS = texto(caixaM, "", 22, UDim2.new(0.5, -400, 0.5, 14), UDim2.fromOffset(800, 60), { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })

local solto = true -- mouse solto (menu)
jogar.Activated:Connect(function()
	inicio.Visible = false
	solto = false
end)

-- ---------- sons ----------
-- só sons que já vêm com o Roblox, mudando a velocidade para dar medo
local S = {
	porta = { "unsheath.wav", 0.45, 0.5 }, pancada = { "collide.wav", 0.5, 1.6 }, tombo = { "collide.wav", 0.8, 0.8 }, tapa = { "swordlunge.wav", 0.7, 0.8 },
	panela = { "electronicpingshort.wav", 0.55, 1.2 }, grito = { "uuhhh.mp3", 0.45, 1.8 }, viu = { "uuhhh.mp3", 0.3, 1.2 }, carga = { "uuhhh.mp3", 0.22, 1.8 },
	tarefa = { "electronicpingshort.wav", 1.5, 0.7 }, toc = { "collide.wav", 1.3, 1.5 }, sino = { "electronicpingshort.wav", 0.3, 1.2 },
	voadora = { "swordlunge.wav", 0.55, 1 }, chute = { "collide.wav", 0.35, 2 }, taca = { "swoosh.wav", 1.2, 1 }, risada = { "uuhhh.mp3", 2.6, 0.8 }, despenca = { "uuhhh.mp3", 1.25, 1 },
	apagao = { "swoosh.wav", 0.3, 1.2 }, liga = { "electronicpingshort.wav", 0.9, 0.7 }, agua = { "swoosh.wav", 0.6, 0.8 }, choro = { "uuhhh.mp3", 2.1, 0.7 },
}
local function som(nome, pos)
	local q = S[nome]
	if not q then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = "rbxasset://sounds/" .. q[1]
	s.PlaybackSpeed = q[2]
	s.Volume = q[3]
	s.RollOffMaxDistance = 110
	local pai: Instance = gui
	if pos then
		local a = Instance.new("Attachment")
		a.Position = pos
		a.Parent = workspace.Terrain
		pai = a
		Debris:AddItem(a, 6)
	end
	s.Parent = pai
	s:Play()
	Debris:AddItem(s, 6)
end

-- ---------- efeitos ----------
local cor = Lighting:WaitForChild("Cor")
local cinzaAte, treme = 0, 0
local CORES = { normal = C3(245, 240, 228), bom = C3(150, 230, 150), ruim = C3(255, 110, 100) }
local nAviso = 0
local function aviso(t, tipo)
	nAviso += 1
	local n = nAviso
	avisoT.Text, avisoT.TextColor3, avisoT.TextTransparency = t, CORES[tipo] or CORES.normal, 0
	task.delay(4, function()
		if n == nAviso then
			Tween:Create(avisoT, TweenInfo.new(0.6), { TextTransparency = 1 }):Play()
		end
	end)
end
local yaw, pitch, zoom = 0, -0.12, 7.5
local function corpo()
	local c = eu.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return c, r, c and c:FindFirstChildOfClass("Humanoid")
end
Efeito.OnClientEvent:Connect(function(tipo, a, b)
	-- a e b mudam conforme o tipo
	local c, r, h = corpo()
	if tipo == "aviso" then
		aviso(a, b)
	elseif tipo == "som" then
		if a == "toc" then
			for i = 0, 2 do
				task.delay(i * 0.32, som, a, b)
			end
		else
			som(a, b)
		end
	elseif tipo == "treme" then
		if (cam.CFrame.Position - a).Magnitude < 45 then
			treme = math.max(treme, 0.5)
		end
	elseif tipo == "pego" then
		-- igual filme antigo: tudo fica preto e branco
		if a == eu or (cam.CFrame.Position - b).Magnitude < 55 then
			cinzaAte = os.clock() + 2.6
			treme = 0.9
		end
	elseif tipo == "voa" and r then
		-- quem manda na física do meu boneco é o meu PC, então o arremesso acontece aqui
		local ini = os.clock()
		while r.Anchored and os.clock() - ini < 1 do
			task.wait()
		end
		h.PlatformStand = true
		if b then
			-- passa por cima do corrimão
			r.CFrame = r.CFrame + V3(0, b, 0)
		end
		-- sem empurrão: cai com o embalo que já tinha
		r.AssemblyLinearVelocity = a or r.AssemblyLinearVelocity * 1.15 + V3(0, 9, 0)
		r.AssemblyAngularVelocity = V3(math.random() * 16 - 8, math.random() * 10 - 5, math.random() * 16 - 8)
		som("tombo", r.Position)
	elseif tipo == "voadora" and r then
		r.CFrame = CFrame.lookAt(r.Position + V3(0, 0.6, 0), r.Position + V3(0, 0.6, 0) + a)
		h.PlatformStand = true
		r.AssemblyLinearVelocity = a * 54 + V3(0, 26, 0)
		r.AssemblyAngularVelocity = V3(0, 0, 0)
	elseif tipo == "levanta" and r then
		local _, y = r.CFrame:ToOrientation()
		r.CFrame = CF(r.Position + V3(0, 1.6, 0)) * CFrame.Angles(0, y, 0)
		r.AssemblyLinearVelocity = V3(0, 0, 0)
		r.AssemblyAngularVelocity = V3(0, 0, 0)
		h.PlatformStand = false
		h:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end)

-- falar no chat faz barulho de verdade
pcall(function()
	game:GetService("TextChatService").SendingMessage:Connect(function()
		Acao:FireServer("falou")
	end)
end)

-- ---------- teclado e mouse ----------
local correndo, agachado = false, false
local stamina, cansado = 1, false
local assiste = 0
UIS.InputBegan:Connect(function(i, usado)
	if usado or inicio.Visible then
		return
	end
	local k = i.KeyCode
	if i.UserInputType == Enum.UserInputType.MouseButton1 then
		if eu:GetAttribute("Caido") then
			assiste += 1
		elseif not solto then
			-- clique no ar vira voadora
			local _, _, h = corpo()
			local noAr = h and h:GetState() == Enum.HumanoidStateType.Freefall
			Acao:FireServer(noAr and not eu:GetAttribute("Bebe") and "voadora" or "bater")
		end
	elseif k == Enum.KeyCode.LeftShift then
		correndo = true
	elseif k == Enum.KeyCode.C or k == Enum.KeyCode.LeftControl then
		agachado = not agachado
	elseif k == Enum.KeyCode.F then
		Acao:FireServer("lanterna")
	elseif k == Enum.KeyCode.Q then
		Acao:FireServer("soltar")
	elseif k == Enum.KeyCode.V then
		Acao:FireServer("voadora")
	elseif k == Enum.KeyCode.T then
		Acao:FireServer("tacar")
	elseif k == Enum.KeyCode.R then
		Acao:FireServer("mole")
	elseif k == Enum.KeyCode.M then
		solto = not solto
	end
end)
UIS.InputEnded:Connect(function(i)
	if i.KeyCode == Enum.KeyCode.LeftShift then
		correndo = false
	end
end)
UIS.InputChanged:Connect(function(i, usado)
	if not usado and i.UserInputType == Enum.UserInputType.MouseWheel then
		zoom = math.clamp(zoom - i.Position.Z * 1.2, 4, 13)
	end
end)

-- ---------- toque ----------
local botoes = {}
if TOQUE then
	-- arrastar o dedo do lado direito vira a câmera (só dedos que não começaram em botão ou direcional)
	local dedos = {}
	UIS.TouchStarted:Connect(function(i, usado)
		if not usado and i.Position.X > cam.ViewportSize.X * 0.42 then
			dedos[i] = i.Position
		end
	end)
	UIS.TouchMoved:Connect(function(i)
		local antes = dedos[i]
		if antes and not inicio.Visible then
			yaw -= (i.Position.X - antes.X) * 0.0075
			pitch = math.clamp(pitch - (i.Position.Y - antes.Y) * 0.006, -1.25, 1.1)
			dedos[i] = i.Position
		end
	end)
	UIS.TouchEnded:Connect(function(i)
		dedos[i] = nil
	end)
	-- x e y contados do canto de baixo à direita, em volta do botão de pular do Roblox
	local function bt(nome, x, y, tam, cor, f)
		local b = novo("TextButton", hud, { Name = "Toque" .. nome, Text = nome, Font = TEXTO, TextSize = 15, TextColor3 = C3(245, 240, 228), BackgroundColor3 = cor, BackgroundTransparency = 0.3, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -x, 1, -y), Size = UDim2.fromOffset(tam, tam), BorderSizePixel = 0, ZIndex = 2 })
		canto(b, tam)
		b.Activated:Connect(function()
			f()
		end)
		botoes[nome] = b
	end
	local ESC = C3(28, 32, 54)
	bt("Bater", 196, 62, 78, C3(170, 50, 50), function()
		if eu:GetAttribute("Caido") then
			assiste += 1
		else
			Acao:FireServer("bater")
		end
	end)
	bt("Correr", 158, 136, 66, ESC, function()
		correndo = not correndo
	end)
	bt("Agachar", 76, 160, 62, ESC, function()
		agachado = not agachado
	end)
	bt("Luz", 272, 44, 50, ESC, function()
		Acao:FireServer("lanterna")
	end)
	bt("Cair", 256, 104, 50, ESC, function()
		Acao:FireServer("mole")
	end)
	bt("Voadora", 150, 208, 66, C3(190, 110, 30), function()
		Acao:FireServer("voadora")
	end)
	bt("Tacar", 292, 156, 58, C3(190, 110, 30), function()
		Acao:FireServer("tacar")
	end)
	bt("Chão", 226, 160, 50, ESC, function()
		Acao:FireServer("soltar")
	end)
end

-- ---------- lanternas de todo mundo ----------
local lanternas = {}
local function lanterna(pl)
	local L = lanternas[pl]
	if not L then
		local p = Instance.new("Part")
		p.Name = "Lanterna"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.Transparency = 1
		p.Size = V3(0.2, 0.2, 0.2)
		local s = Instance.new("SpotLight")
		s.Face, s.Angle, s.Range, s.Brightness = Enum.NormalId.Front, 64, 58, 3
		s.Color = C3(255, 232, 196)
		s.Shadows = pl == eu
		s.Parent = p
		p.Parent = workspace
		L = { p = p, s = s, d = V3(0, 0, -1) }
		lanternas[pl] = L
	end
	return L
end
Players.PlayerRemoving:Connect(function(pl)
	if lanternas[pl] then
		lanternas[pl].p:Destroy()
		lanternas[pl] = nil
	end
end)

-- panela na mão de quem tem uma
local function panelas()
	for _, pl in Players:GetPlayers() do
		local c = pl.Character
		local mao = c and c:FindFirstChild("AntebracoD")
		if mao then
			local tem = mao:FindFirstChild("Panela")
			if pl:GetAttribute("Panela") and not tem then
				local cabo = Bonecos.enfeite(mao, V3(0.2, 1, 0.2), CF(0, -0.95, 0), 0x3d2218, "Wood", "Panela")
				Bonecos.enfeite(cabo, V3(1.4, 1.4, 0.25), CF(0, -1.1, 0), 0x202026, "Metal")
			elseif tem and not pl:GetAttribute("Panela") then
				tem:Destroy()
			end
		end
	end
end

-- ---------- a cada quadro ----------
local filtro = RaycastParams.new()
filtro.FilterType = Enum.RaycastFilterType.Exclude
local envia, batida, lento, choroSom = 0, 0, 0, 0
local quedaAntes, velAntes, proxTombo = 0, V3(0, 0, 0), 0
Run.Stepped:Connect(function(t, dt)
	Anim.passo(t, dt)
end)
local function quemVejo()
	if not eu:GetAttribute("Caido") then
		return eu
	end
	local L = { eu }
	for _, pl in Players:GetPlayers() do
		if pl ~= eu and not pl:GetAttribute("Caido") and pl.Character then
			table.insert(L, pl)
		end
	end
	return L[assiste % #L + 1]
end
Run.RenderStepped:Connect(function(dt)
	local agora = os.clock()
	local c, r, h = corpo()
	local noite = Estado:GetAttribute("Fase") == "noite"
	if not TOQUE then
		UIS.MouseBehavior = solto and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
		UIS.MouseIconEnabled = solto
	end
	if not solto and not TOQUE then
		local d = UIS:GetMouseDelta()
		yaw -= d.X * 0.0042
		pitch = math.clamp(pitch - d.Y * 0.0036, -1.25, 1.1)
	end
	-- câmera por cima do ombro
	cam.CameraType = Enum.CameraType.Scriptable
	local alvo = quemVejo()
	local ac = alvo.Character
	local foco = ac and (ac:GetAttribute("Mole") and ac:FindFirstChild("Torso") or ac:FindFirstChild("HumanoidRootPart"))
	local giro = CFrame.fromEulerAnglesYXZ(pitch, yaw, 0)
	local fora = { workspace:FindFirstChild("Criaturas") }
	for _, pl in Players:GetPlayers() do
		if pl.Character then
			table.insert(fora, pl.Character)
		end
	end
	local nenem = workspace:FindFirstChild("Bebe")
	if nenem then
		table.insert(fora, nenem)
	end
	filtro.FilterDescendantsInstances = fora
	if inicio.Visible then
		-- passeio devagar na frente da casa enquanto o menu está aberto
		local a = agora * 0.05
		cam.CFrame = CFrame.lookAt(V3(math.sin(a) * 30, 9, 78), V3(0, 13, 30))
	elseif foco then
		local pivo = foco.Position + V3(0, ac:GetAttribute("Agachado") and 1.2 or 2.1, 0)
		local quer = giro * V3(1.5, 0.35, zoom)
		if alvo:GetAttribute("Escondido") then
			-- espiando de fora do armário
			pivo = pivo + foco.CFrame.LookVector * 3.2
		end
		local hit = workspace:Raycast(pivo, quer, filtro)
		local pos = pivo + quer
		if hit then
			pos = pivo + quer.Unit * math.max(0.6, (hit.Position - pivo).Magnitude - 0.4)
		end
		treme = math.max(0, treme - dt * 1.1)
		local q = treme * treme * 0.5
		cam.CFrame = CF(pos) * giro * CFrame.Angles((math.random() - 0.5) * q, (math.random() - 0.5) * q, (math.random() - 0.5) * q)
	end
	-- lanternas
	for _, pl in Players:GetPlayers() do
		local pc = pl.Character
		local cb_ = pc and pc:FindFirstChild("Head")
		local L = lanterna(pl)
		L.s.Enabled = cb_ ~= nil and pc:GetAttribute("Lanterna") == true and not pl:GetAttribute("Caido") and not pl:GetAttribute("Escondido")
		if cb_ then
			local d = pl == eu and giro.LookVector or pc:GetAttribute("Olhar") or V3(0, 0, -1)
			L.d = L.d:Lerp(d, math.min(1, dt * (pl == eu and 18 or 9)))
			local o = pl == eu and giro.RightVector * 0.8 or V3(0, 0, 0)
			L.p.CFrame = CFrame.lookAt(cb_.Position + o + L.d * 0.9, cb_.Position + o + L.d * 10)
		end
	end
	-- correr, cansar e agachar
	local mexe = h ~= nil and h.MoveDirection.Magnitude > 0.1
	local corre = correndo and mexe and not agachado and not cansado
	stamina = math.clamp(stamina + (corre and -dt / 6.5 or dt / 8), 0, 1)
	if stamina <= 0 then
		cansado = true
	elseif stamina > 0.3 then
		cansado = false
	end
	if h then
		h.WalkSpeed = (agachado and AGACHA or corre and CORRE or ANDA) - (eu:GetAttribute("Bebe") and 2 or 0)
		h.JumpPower = 38
		h.UseJumpPower = true
		-- caiu de muito alto: desmonta no chão
		local vy = r.AssemblyLinearVelocity.Y
		if quedaAntes < -50 and vy > -12 and not c:GetAttribute("Mole") then
			Acao:FireServer("mole")
			treme = 0.5
		end
		quedaAntes = vy
		-- correndo de verdade: corrimão derruba por cima, parede derruba para trás
		local plano = r.AssemblyLinearVelocity * V3(1, 0, 1)
		if corre and not c:GetAttribute("Mole") and agora > proxTombo then
			local md = h.MoveDirection
			local q = r.Position
			if plano.Magnitude > 13 or velAntes.Magnitude > 13 then
				local noCorredor = q.X < 4.8 and q.X > 1.6 and md.X > 0.6 and q.Z > -15.5 and q.Z < 12.5
				local naPonta = q.Z > 12.3 and q.Z < 15.5 and md.Z < -0.6 and q.X > 5 and q.X < 12
				if q.Y > 16 and q.Y < 22 and (noCorredor or naPonta) then
					proxTombo = agora + 2
					Acao:FireServer("corrimao", noCorredor and V3(1, 0, 0) or V3(0, 0, -1))
				elseif velAntes.Magnitude > 17 and plano.Magnitude < 6 then
					local u = velAntes.Unit
					local bate = workspace:Raycast(q, u * 3, filtro)
					if bate and bate.Instance.CanCollide and bate.Instance.Anchored then
						proxTombo = agora + 3
						treme = 0.6
						Acao:FireServer("parede", u)
					end
				end
			end
		end
		velAntes = plano
	end
	envia += dt
	if envia > 0.12 and c then
		envia = 0
		Acao:FireServer("olhar", giro.LookVector, agachado)
	end
	-- perigo perto: coração bate, tela avermelha
	local perto = 99
	local cs = workspace:FindFirstChild("Criaturas")
	if cs and r then
		for _, m in cs:GetChildren() do
			if m.PrimaryPart then
				perto = math.min(perto, (m.PrimaryPart.Position - r.Position).Magnitude)
			end
		end
	end
	local medo = noite and math.clamp(1 - perto / 42, 0, 1) or 0
	batida += dt
	if medo > 0 and batida > 1.15 - medo * 0.75 then
		batida = 0
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed = "rbxasset://sounds/collide.wav", medo * 0.7, 0.28
		s.Parent = gui
		s:Play()
		Debris:AddItem(s, 2)
	end
	perigo.BackgroundTransparency = 1 - medo * 0.14 * (0.6 + 0.4 * math.sin(agora * 7))
	local cinza = agora < cinzaAte
	cor.Saturation = cinza and -1 or 0.12 - medo * 0.4
	cor.Contrast = cinza and 0.35 or 0.12
	cam.FieldOfView += ((cinza and 58 or corre and 78 or 70) - cam.FieldOfView) * math.min(1, dt * 7)

	-- textos, dez vezes por segundo
	lento += dt
	if lento < 0.1 then
		return
	end
	lento = 0
	panelas()
	local f = Estado:GetAttribute("Fase")
	hud.Visible = f == "noite" and not inicio.Visible
	local hora = Estado:GetAttribute("Hora") or 0
	relogio.Text = string.format("%02d:%02d", math.floor(hora), math.floor(hora % 1 * 6) * 10)
	tarefaT.Text = Estado:GetAttribute("Tarefa") or ""
	local k = eu:GetAttribute("Coracoes") or 0
	coracoes.Text = string.rep("♥", k) .. string.rep("♡", math.max(0, 3 - k))
	folego.Size = UDim2.fromScale(stamina, 1)
	folego.BackgroundColor3 = cansado and C3(210, 90, 80) or C3(96, 190, 120)
	local choro = Estado:GetAttribute("Choro") or 0
	fomeB.Size = UDim2.fromScale((Estado:GetAttribute("Fome") or 0) / 100, 1)
	choroB.Size = UDim2.fromScale(choro / 100, 1)
	local leva = Estado:GetAttribute("Levando")
	bebeT.Text = leva and "SENDO LEVADO!" or choro >= 70 and "Chorando! Atrai criaturas" or eu:GetAttribute("Bebe") and "No seu colo" or "Bebê"
	bebeT.TextColor3 = (leva or choro >= 70) and CORES.ruim or CORES.normal
	if TOQUE then
		botoes["Chão"].Visible = eu:GetAttribute("Bebe") == true
		botoes.Tacar.Visible = eu:GetAttribute("Bebe") == true
		botoes.Correr.BackgroundColor3 = correndo and C3(60, 140, 90) or C3(28, 32, 54)
		botoes.Agachar.BackgroundColor3 = agachado and C3(60, 140, 90) or C3(28, 32, 54)
	end
	local I = {}
	if eu:GetAttribute("Caido") then
		table.insert(I, "Você desmaiou. Um amigo pode te acordar. " .. (TOQUE and "Toque em Bater" or "Clique") .. " para ver os outros.")
	elseif eu:GetAttribute("Escondido") then
		table.insert(I, TOQUE and "Escondido. Toque no botão do armário para sair." or "Escondido. Aperte E para sair.")
	else
		if eu:GetAttribute("Panela") then
			table.insert(I, "Frigideira x" .. eu:GetAttribute("Panela"))
		end
		if eu:GetAttribute("Mamadeira") then
			table.insert(I, "Mamadeira")
		end
		if eu:GetAttribute("Brinquedo") then
			table.insert(I, "Ursinho")
		end
		if eu:GetAttribute("Bebe") and not TOQUE then
			table.insert(I, "T: tacar o bebê   |   Q: pôr no chão")
		end
	end
	itens.Text = table.concat(I, "   |   ")
	marca.Enabled = f == "noite" and nenem ~= nil and not eu:GetAttribute("Bebe")
	marca.Adornee = nenem and nenem.PrimaryPart
	marcaT.Text = leva and "BEBÊ!" or "bebê"
	marcaT.TextColor3 = bebeT.TextColor3
	-- o botão "E" do bebê some para quem já está com ele
	local pb = nenem and nenem.PrimaryPart and nenem.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
	if pb then
		pb.Enabled = not eu:GetAttribute("Bebe") and not leva
	end
	if choro >= 70 and nenem and agora > choroSom then
		choroSom = agora + 1.1
		som("choro", nenem.PrimaryPart.Position)
	end
	meio.Visible = f ~= "noite" and not inicio.Visible
	if f == "espera" then
		meioT.Text, meioT.TextColor3 = tostring(Estado:GetAttribute("Conta") or ""), CORES.normal
		meioS.Text = "A noite vai começar. Peguem o bebê no andar de cima!"
	elseif f == "vitoria" then
		meioT.Text, meioT.TextColor3 = "6h da manhã!", CORES.bom
		meioS.Text = Estado:GetAttribute("Texto") or ""
	elseif f == "derrota" then
		meioT.Text, meioT.TextColor3 = "Fim do turno", CORES.ruim
		meioS.Text = (Estado:GetAttribute("Texto") or "") .. ". A próxima noite já começa."
	end
end)
