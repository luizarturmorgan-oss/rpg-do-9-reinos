-- O visual do jogo: letras, botões, painéis e barras com a cara do site
local Dados = require(script.Parent.Dados)
local hx = Dados.hx
local U2, UO = UDim2.new, UDim2.fromOffset
local E: any = {}
E.OURO, E.CREME, E.FUNDO = 0xd8a850, 0xf6ecd2, 0x17131c
E.LARANJA, E.MARROM, E.VERM, E.VERDE, E.ANIL, E.ROXO = 0xd9781a, 0x4e3214, 0xa8242a, 0x1f5a3e, 0x24305f, 0x2a1d3e
local FAM = "rbxasset://fonts/families/Merriweather.json"
E.SER = Font.new(FAM, Enum.FontWeight.Regular)
E.SERB = Font.new(FAM, Enum.FontWeight.Bold)
E.SERI = Font.new(FAM, Enum.FontWeight.Bold, Enum.FontStyle.Italic)
local MEIO = Enum.TextXAlignment.Center

function E.novo(classe: string, pai: Instance, props): any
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
local novo = E.novo
function E.canto(o, r)
	novo("UICorner", o, { CornerRadius = UDim.new(0, r) })
	return o
end
function E.borda(o, c, g: number?, t: number?)
	return novo("UIStroke", o, { Color = hx(c), Thickness = g or 1.5, Transparency = t or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
function E.quadro(pai, pos, tam, c, transp: number?, r: number?)
	local f = novo("Frame", pai, { Position = pos, Size = tam, BackgroundColor3 = hx(c), BackgroundTransparency = transp or 0 })
	if r then
		E.canto(f, r)
	end
	return f
end
function E.texto(pai, t, pos, tam, px, c: number?, extra): any
	local o = novo("TextLabel", pai, { Text = t, Position = pos, Size = tam, TextSize = px, TextColor3 = hx(c or E.CREME), BackgroundTransparency = 1, FontFace = E.SER, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true })
	for k, v in extra or {} do
		o[k] = v
	end
	return o
end
-- botão de moldura dourada, como os da pausa do site
function E.botao(pai, t, pos, tam, px, fn, c: number?): any
	local b = novo("TextButton", pai, { Text = t, Position = pos, Size = tam, TextSize = px, TextColor3 = hx(E.CREME), BackgroundColor3 = hx(c or E.MARROM), FontFace = E.SERB, AutoButtonColor = true, TextWrapped = true })
	E.canto(b, 5)
	E.borda(b, E.OURO, 1, 0.25)
	novo("UIGradient", b, { Rotation = 90, Color = ColorSequence.new(hx(0xffffff), hx(0xb8b0a8)) })
	if fn then
		b.Activated:Connect(fn)
	end
	return b
end
-- painel marrom de borda dourada
function E.painel(pai, pos, tam, titulo: string?): any
	local f = E.quadro(pai, pos, tam, 0x38230f, 0.03, 8)
	E.borda(f, E.OURO, 1.6, 0)
	novo("UIGradient", f, { Rotation = 90, Color = ColorSequence.new(hx(0xffffff), hx(0x6a625c)) })
	if titulo then
		E.texto(f, titulo, UO(14, 8), U2(1, -28, 0, 22), 17, 0xe8b85a, { FontFace = E.SERB })
	end
	return f
end
-- painel azul-marinho do Perfil
function E.anil(pai, pos, tam): any
	local f = E.quadro(pai, pos, tam, 0x111731, 0.08, 6)
	E.borda(f, 0x3a4a8a, 1, 0.2)
	return f
end
-- corta um retângulo na diagonal: vira uma faixa inclinada, como os botões da tela inicial
local function corta(f, w: number, h: number, c1: number, c2: number)
	local a = math.rad(5)
	local L = w * math.cos(a) + h * math.sin(a)
	local e = h * math.sin(a) / L
	local p = math.min(0.004, e * 0.4)
	novo("UIGradient", f, {
		Rotation = 5,
		Color = ColorSequence.new(hx(c1), hx(c2)),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(e - p, 1), NumberSequenceKeypoint.new(e, 0), NumberSequenceKeypoint.new(1 - e, 0), NumberSequenceKeypoint.new(1 - e + p, 1), NumberSequenceKeypoint.new(1, 1) }),
	})
end
function E.faixa(pai, pos, w: number, h: number, c1: number, c2: number, cb: number?, transp: number?)
	local g = novo("Frame", pai, { Position = pos, Size = UO(w, h), BackgroundTransparency = 1 })
	if cb then
		local b = E.quadro(g, UO(-2, -1), UO(w + 4, h + 2), 0xffffff, 0)
		corta(b, w + 4, h + 2, cb, cb)
	end
	local m = E.quadro(g, UO(0, 0), UO(w, h), 0xffffff, transp or 0)
	corta(m, w, h, c1, c2)
	return g, m
end
function E.torto(pai, t: string, pos, w: number, h: number, px: number, fn, c1: number, c2: number, cb: number, transp: number?): any
	local g = E.faixa(pai, pos, w, h, c1, c2, cb, transp)
	local b = novo("TextButton", g, { Text = t, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, TextSize = px, TextColor3 = hx(E.CREME), FontFace = E.SERI, TextStrokeTransparency = 0.7, AutoButtonColor = false, ZIndex = 3 })
	b.MouseEnter:Connect(function()
		b.TextColor3 = hx(0xffd878)
	end)
	b.MouseLeave:Connect(function()
		b.TextColor3 = hx(E.CREME)
	end)
	b.Activated:Connect(fn)
	return b, g
end
-- barra com bolinha para arrastar (0 a 1)
function E.desliza(pai, nome: string, pos, larg: UDim2, v0: number, rot: (number) -> string, fn: (number) -> ())
	local f = novo("Frame", pai, { Position = pos, Size = larg, BackgroundTransparency = 1 })
	E.texto(f, nome, UO(0, 0), UO(104, 30), 14, nil, { FontFace = E.SERB })
	local tV = E.texto(f, rot(v0), U2(1, -52, 0, 0), UO(52, 30), 14, nil, { FontFace = E.SERB, TextXAlignment = Enum.TextXAlignment.Right })
	local z = novo("TextButton", f, { Name = nome, Text = "", Position = UO(108, 0), Size = U2(1, -172, 1, 0), BackgroundTransparency = 1 })
	local tr = E.quadro(z, U2(0, 0, 0.5, -3), U2(1, 0, 0, 6), 0x3a3a44, 0, 3)
	local ch = E.quadro(tr, UO(0, 0), UDim2.fromScale(v0, 1), 0xe0a030, 0, 3)
	local bo = E.quadro(tr, UDim2.fromScale(v0, 0.5), UO(16, 16), 0xe8a838, 0, 8)
	bo.AnchorPoint = Vector2.new(0.5, 0.5)
	local function poe(x: number)
		local v = math.clamp((x - z.AbsolutePosition.X) / math.max(1, z.AbsoluteSize.X), 0, 1)
		ch.Size = UDim2.fromScale(v, 1)
		bo.Position = UDim2.fromScale(v, 0.5)
		tV.Text = rot(v)
		fn(v)
	end
	local segura = false
	z.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			segura = true
			poe(i.Position.X)
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					segura = false
				end
			end)
		end
	end)
	z.InputChanged:Connect(function(i)
		if segura and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			poe(i.Position.X)
		end
	end)
	return f
end
-- lista que rola: devolve a função de pôr uma linha e a de pôr um título
function E.rola(corpo, y: number?, cor: number?)
	local r = novo("ScrollingFrame", corpo, { Position = UO(0, y or 0), Size = U2(1, 0, 1, -(y or 0)), BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = hx(E.OURO), CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
	novo("UIListLayout", r, { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
	local n = 0
	return r, function(h, c: number?)
		n += 1
		local q = E.quadro(r, UO(0, 0), U2(1, -8, 0, h), c or cor or 0x241609, 0.25, 6)
		q.LayoutOrder = n
		return q
	end, function(t)
		n += 1
		E.texto(r, t, UO(0, 0), U2(1, -8, 0, 24), 15, 0xe8b85a, { FontFace = E.SERB, LayoutOrder = n })
	end
end
-- maiúsculas com acento
local ALTAS = { ["ã"] = "Ã", ["á"] = "Á", ["é"] = "É", ["ê"] = "Ê", ["í"] = "Í", ["ó"] = "Ó", ["ô"] = "Ô", ["õ"] = "Õ", ["ç"] = "Ç" }
function E.alta(t: string): string
	return (t:upper():gsub("[\195][\128-\191]", ALTAS))
end
E.meio = { TextXAlignment = MEIO }
E.forte = { FontFace = E.SERB }
-- capítulos do modo história, iguais aos do site
E.CAP = { "A QUEDA", "A TORRE", "GARRA E FOLHA", "ROCHA E CÉU", "FOGO E SANGUE", "MAR E CINZAS", "O PORTAL", "O DRAGÃO", "O TRONO" }
local QUAL = { 1, 1, 1, 1, 1, 2, 3, 3, 4, 4, 5, 5, 5, 6, 6, 8, 9 }
function E.capitulo(missao: number): number
	return QUAL[missao] or 9
end
function E.titulo(s: string): string
	-- "A QUEDA" vira "A queda" (sem mexer nos acentos do meio)
	return ({ "A queda", "A torre", "Garra e folha", "Rocha e céu", "Fogo e sangue", "Mar e cinzas", "O portal", "O dragão", "O trono" })[table.find(E.CAP, s) or 1]
end
return E
