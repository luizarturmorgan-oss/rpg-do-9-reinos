-- Efeitos de luta que cada jogador vê na própria tela
local TS = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Boneco = require(script.Parent.Boneco)
local Efeitos = {}
local V3, CF = Vector3.new, CFrame.new
local cor3 = Boneco.cor3
local pasta = Instance.new("Folder")
pasta.Name = "Efeitos"
pasta.Parent = workspace

local function peca(t: Vector3, cf: CFrame, c, forma: string?, transp: number?, mat: string?)
	local p = Instance.new("Part")
	p.Shape = forma == "e" and Enum.PartType.Ball or forma == "c" and Enum.PartType.Cylinder or Enum.PartType.Block
	p.Size = t
	p.CFrame = forma == "c" and cf * CFrame.Angles(0, 0, math.rad(90)) or cf
	p.Color = cor3(c)
	p.Material = (Enum.Material :: any)[mat or "Neon"]
	p.Transparency = transp or 0
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Parent = pasta
	return p
end
local function some(p: BasePart, t: number, alvo)
	alvo.Transparency = 1
	TS:Create(p, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), alvo):Play()
	Debris:AddItem(p, t + 0.1)
end
local SONS = { corte = "rbxasset://sounds/swordslash.wav", pega = "rbxasset://sounds/swordlunge.wav", boom = "rbxasset://sounds/collide.wav", tiro = "rbxasset://sounds/swoosh.wav", bom = "rbxasset://sounds/electronicpingshort.wav", saca = "rbxasset://sounds/unsheath.wav" }
Efeitos.ligado, Efeitos.volume = true, 0.8
function Efeitos.som(n: string, pos: Vector3?, vol: number?, tom: number?)
	if not Efeitos.ligado or not SONS[n] then
		return
	end
	local s = Instance.new("Sound")
	s.SoundId = SONS[n]
	s.Volume = (vol or 0.5) * Efeitos.volume * 1.25
	s.PlaybackSpeed = (tom or 1) * (0.94 + math.random() * 0.12)
	if pos then
		local a = Instance.new("Attachment")
		a.WorldPosition = pos
		a.Parent = workspace.Terrain
		s.RollOffMaxDistance = 120
		s.Parent = a
		Debris:AddItem(a, 3)
	else
		s.Parent = game:GetService("SoundService")
		Debris:AddItem(s, 3)
	end
	s:Play()
end
local function faiscas(pos, c, n, forca, tam: number?)
	for _ = 1, n do
		local t = (tam or 0.5) * (0.6 + math.random() * 0.8)
		local p = peca(V3(t, t, t), CF(pos) * CFrame.Angles(math.random() * 6, math.random() * 6, 0), c)
		local d = V3(math.random() - 0.5, math.random() * 0.8, math.random() - 0.5) * 2 * forca
		some(p, 0.35 + math.random() * 0.3, { Position = pos + d, Size = V3(0.1, 0.1, 0.1) })
	end
end
-- partículas de verdade: brilho, fumaça e fogo
local TEX = { brilho = "rbxasset://textures/particles/sparkles_main.dds", fumaca = "rbxasset://textures/particles/smoke_main.dds", fogo = "rbxasset://textures/particles/fire_main.dds" }
function Efeitos.jorra(pos: Vector3, c, n: number, tex: string, tam: number, vel: number, vida: number, sobe: number?)
	local a = Instance.new("Attachment")
	a.WorldPosition = pos
	a.Parent = workspace.Terrain
	local e = Instance.new("ParticleEmitter")
	e.Texture = TEX[tex]
	e.Color = ColorSequence.new(cor3(c))
	e.LightEmission = tex == "fumaca" and 0.1 or 0.9
	e.LightInfluence = tex == "fumaca" and 1 or 0
	e.Size = NumberSequence.new(tam, tex == "fumaca" and tam * 2.4 or 0)
	e.Transparency = NumberSequence.new(tex == "fumaca" and 0.45 or 0.05, 1)
	e.Speed = NumberRange.new(vel * 0.4, vel)
	e.Lifetime = NumberRange.new(vida * 0.6, vida)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Rotation = NumberRange.new(0, 360)
	e.Drag = 3
	e.Acceleration = V3(0, sobe or 0, 0)
	e.Rate = 0
	e.Parent = a
	e:Emit(n)
	Debris:AddItem(a, vida + 0.3)
end
local jorra = Efeitos.jorra
local E: any = {}
function E.dano(pos, d)
	local a = Instance.new("Attachment")
	a.WorldPosition = pos + V3(math.random() * 2 - 1, 0, math.random() * 2 - 1)
	a.Parent = workspace.Terrain
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromOffset(90, 34)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.MaxDistance = 130
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.GothamBlack
	t.TextSize = math.clamp(17 + d.n / 14, 17, 30)
	t.TextColor3 = cor3(d.cor)
	t.TextStrokeTransparency = 0.2
	t.Text = tostring(d.n)
	t.Parent = g
	g.Parent = a
	TS:Create(g, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = V3(0, 3, 0) }):Play()
	TS:Create(t, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(a, 0.8)
	faiscas(pos - V3(0, 2, 0), d.cor == 0xffffff and 0xffe0a0 or d.cor, 5, 2.6, 0.35)
	jorra(pos - V3(0, 2, 0), 0xfff0c0, 8, "brilho", 1.1, 14, 0.35)
	Efeitos.som("pega", pos, 0.4)
end
function E.escudo(pos)
	jorra(pos, 0xffe8a0, 22, "brilho", 1, 22, 0.4)
	some(peca(V3(0.2, 2, 2), CF(pos) * CFrame.Angles(0, 1.57, 0), 0xfff0c0, "e", 0.4), 0.25, { Size = V3(5, 5, 5) })
	Efeitos.som("boom", pos, 0.7, 1.8)
	Efeitos.treme(pos, 0.2)
end
function E.aura(pos, d)
	some(peca(V3(0.2, 3, 3), CF(pos - V3(0, 2.6, 0)), d.cor, "c", 0.3), 0.8, { Size = V3(0.2, 13, 13) })
	jorra(pos - V3(0, 2, 0), d.cor, 26, "brilho", 1, 9, 1, 14)
	Efeitos.som("bom", pos, 0.5, 0.8)
end
function E.onda(pos, d)
	for i = 0, 2 do
		task.delay(i * 0.09, function()
			some(peca(V3(0.7 - i * 0.2, 2, 2), CF(pos), d.cor, "c", 0.45 + i * 0.12), 0.55, { Size = V3(0.2, d.raio * 2, d.raio * 2) })
		end)
	end
	jorra(pos, d.cor, 30, "fumaca", 2.4, d.raio * 1.6, 0.7)
	Efeitos.som("tiro", pos, 0.8, 0.5)
end
function E.nuvem(pos, d)
	for i = 0, d.t * 2 - 1 do
		task.delay(i * 0.5, jorra, pos, d.cor, 14, "fumaca", 4, d.raio * 1.4, 2)
	end
	local p = peca(V3(0.2, d.raio * 2, d.raio * 2), CF(pos.X, pos.Y - 2.4, pos.Z), d.cor, "c", 0.75)
	Debris:AddItem(p, d.t)
end
function E.pilar(pos, d)
	some(peca(V3(90, 1, 1), CF(pos + V3(0, 45, 0)), d.cor or 0xfff4c0, "c", 0), 0.7, { Size = V3(90, 9, 9) })
	jorra(pos, d.cor or 0xffe89a, 26, "brilho", 1.8, 26, 0.7)
	Efeitos.som("boom", pos, 0.7, 1.2)
	Efeitos.treme(pos, 0.3)
end
function E.tentaculo(pos)
	for i = 1, 7 do
		local t = 3 - i * 0.32
		local de = CF(pos - V3(0, 6, 0)) * CFrame.Angles(0, i * 0.2, 0)
		local p = peca(V3(t, 2.6, t), de, i % 2 == 0 and 0x2a7a8a or 0x34949f, nil, 0, "SmoothPlastic")
		TS:Create(p, TweenInfo.new(0.22 + i * 0.02), { CFrame = de * CFrame.new(math.sin(i * 0.8) * 1.6, 6 + i * 2.1, 0) }):Play()
		task.delay(0.6, some, p, 0.4, { Position = pos - V3(0, 6, 0) })
	end
	jorra(pos, 0x9ae8ff, 20, "brilho", 1.3, 20, 0.6)
	Efeitos.som("boom", pos, 0.7, 0.7)
	Efeitos.treme(pos, 0.4)
end
function E.pega(pos, d)
	jorra(pos, d.cor, 18, "brilho", 1, 12, 0.6)
	Efeitos.som("bom", pos, 0.5, 1.4)
end
function E.morre(pos, d)
	jorra(pos, d.cor, 16, "fumaca", 1.6 * d.tam, 9, 0.8)
	faiscas(pos, d.cor, 14, 5 * d.tam, 0.9 * d.tam)
	some(peca(V3(2, 2, 2), CF(pos), 0xffffff, "e", 0.4), 0.4, { Size = V3(8, 8, 8) * d.tam })
	Efeitos.som("boom", pos, 0.5, 1.3)
end
function E.tiro(pos, d)
	local c, vel = d.cor or 0xffffff, d.vel
	local v = d.ate - pos
	if v.Magnitude < 0.5 then
		return
	end
	local cf = CFrame.lookAt(pos, d.ate)
	local p
	if d.tipo == "flecha" then
		p = peca(V3(0.16, 0.16, 3), cf, 0x8a6238, nil, 0, "Wood")
	elseif d.tipo == "estrela" then
		p = peca(V3(0.9, 0.15, 0.9), cf, c, nil, 0, "Metal")
	elseif d.tipo == "vento" then
		p = peca(V3(0.8, 0.8, 5), cf, c, nil, 0.3)
	else
		local t = d.tipo == "fogo" and 2.6 or 1.3
		p = peca(V3(t, t, t), cf, c, "e")
	end
	local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
	a0.Position, a1.Position = V3(0, 0.35, 0), V3(0, -0.35, 0)
	a0.Parent, a1.Parent = p, p
	local r = Instance.new("Trail")
	r.Attachment0, r.Attachment1 = a0, a1
	r.Lifetime = 0.22
	r.Color = ColorSequence.new(cor3(c))
	r.Transparency = NumberSequence.new(0.2, 1)
	r.LightEmission = 0.6
	r.Parent = p
	local t = v.Magnitude / vel
	TS:Create(p, TweenInfo.new(t, Enum.EasingStyle.Linear), { Position = d.ate }):Play()
	Debris:AddItem(p, t + 0.02)
	task.delay(t, faiscas, d.ate, c, 5, 2, 0.4)
	Efeitos.som("tiro", pos, 0.35)
end
function E.explode(pos, d)
	some(peca(V3(2, 2, 2), CF(pos), d.cor, "e", 0.2), 0.45, { Size = V3(2, 2, 2) * d.raio })
	some(peca(V3(1, 1, 1), CF(pos), 0xfff0c0, "e", 0), 0.3, { Size = V3(1.2, 1.2, 1.2) * d.raio })
	faiscas(pos, d.cor, 12, d.raio * 0.6, 0.8)
	jorra(pos, d.cor, 26, "fogo", d.raio * 0.3, d.raio * 2, 0.6)
	jorra(pos, 0x3a3430, 12, "fumaca", d.raio * 0.24, d.raio, 1.3, 4)
	Efeitos.som("boom", pos, 0.8, 0.8)
	Efeitos.treme(pos, 0.5)
end
function E.chao(pos, d)
	some(peca(V3(0.3, 2, 2), CF(pos + V3(0, 0.3, 0)), 0xffe0a0, "c", 0.35), 0.4, { Size = V3(0.3, d.raio * 2, d.raio * 2) })
	jorra(pos + V3(0, 0.6, 0), 0xb09a78, 20, "fumaca", 2.2, d.raio * 1.5, 0.9)
	for i = 1, 9 do
		local a = i * 0.7
		local q = pos + V3(math.cos(a), 0, math.sin(a)) * d.raio * 0.65
		local p = peca(V3(1.6, 1.6, 1.6), CF(q) * CFrame.Angles(a, a, 0), 0x7a6a58, nil, 0, "Slate")
		some(p, 0.6, { Position = q + V3(0, 2.5, 0) })
	end
	Efeitos.som("boom", pos, 0.7, 0.7)
	Efeitos.treme(pos, d.raio / 24)
end
function E.giro(pos, d)
	some(peca(V3(0.2, 3, 3), CF(pos), 0xfff0d0, "c", 0.5), 0.3, { Size = V3(0.2, d.raio * 2, d.raio * 2) })
	Efeitos.som("corte", pos, 0.6, 0.8)
end
function E.linha(pos, d)
	local v = d.ate - pos
	some(peca(V3(0.5, 0.5, v.Magnitude), CFrame.lookAt((pos + d.ate) / 2, d.ate), 0xf0f8ff, nil, 0.2), 0.35, { Size = V3(0.05, 0.05, v.Magnitude) })
	Efeitos.som("corte", pos, 0.6, 1.3)
end
function E.raio(pos, d)
	local de, n = pos, 5
	for i = 1, n do
		local ate = pos:Lerp(d.ate, i / n) + (i < n and V3(math.random() * 3 - 1.5, math.random() * 3 - 1.5, math.random() * 3 - 1.5) or V3())
		local v = ate - de
		if v.Magnitude > 0.05 then
			some(peca(V3(0.35, 0.35, v.Magnitude), CFrame.lookAt((de + ate) / 2, ate), 0xfff27a), 0.35, { Size = V3(0.05, 0.05, v.Magnitude) })
		end
		de = ate
	end
	Efeitos.som("pega", d.ate, 0.6, 1.8)
end
function E.cone(pos, d)
	for i = 1, 5 do
		jorra(pos + d.olha * (i * d.alc / 5.5), d.cor, 9, "fogo", 1.2 + i * 0.5, 9, 0.6, 5)
	end
	for i = 1, 16 do
		task.delay(i * 0.03, function()
			local a = (math.random() - 0.5) * 1
			local dir = CFrame.Angles(0, a, 0) * d.olha
			local p = peca(V3(1.4, 1.4, 1.4), CF(pos + dir * 2) * CFrame.Angles(i, i, 0), i % 3 == 0 and 0xffffff or d.cor, nil, 0.2)
			some(p, 0.5, { Position = pos + dir * d.alc * (0.6 + math.random() * 0.4), Size = V3(3.4, 3.4, 3.4) })
		end)
	end
	Efeitos.som("tiro", pos, 0.8, 0.6)
end
function E.marca(pos, d)
	local p = peca(V3(0.16, d.raio * 2, d.raio * 2), CF(pos), d.cor, "c", 0.7)
	local q = peca(V3(0.2, 1, 1), CF(pos + V3(0, 0.06, 0)), d.cor, "c", 0.45)
	TS:Create(q, TweenInfo.new(d.t, Enum.EasingStyle.Linear), { Size = V3(0.2, d.raio * 2, d.raio * 2) }):Play()
	Debris:AddItem(p, d.t)
	Debris:AddItem(q, d.t)
end
function E.chuva(pos, d)
	some(peca(V3(0.2, d.raio * 2, d.raio * 2), CF(pos.X, 0.6, pos.Z), 0xffe08a, "c", 0.7), 2.2, {})
	for i = 1, 40 do
		task.delay(0.3 + i * 0.04, function()
			local a, r = math.random() * 6.28, math.sqrt(math.random()) * d.raio
			local q = V3(pos.X + math.cos(a) * r, 0.6, pos.Z + math.sin(a) * r)
			local p = peca(V3(0.16, 3, 0.16), CF(q + V3(0, 34, 0)), 0x8a6238, nil, 0, "Wood")
			TS:Create(p, TweenInfo.new(0.25, Enum.EasingStyle.Linear), { Position = q + V3(0, 1.4, 0) }):Play()
			Debris:AddItem(p, 0.9)
		end)
	end
	Efeitos.som("tiro", pos, 0.7)
end
function E.cura(pos)
	jorra(pos - V3(0, 2, 0), 0x9affa0, 30, "brilho", 1, 8, 1.1, 12)
	for i = 1, 12 do
		local a = i * 0.52
		local q = pos + V3(math.cos(a) * 3, -2, math.sin(a) * 3)
		some(peca(V3(0.4, 1, 0.4), CF(q), 0x9affa0), 0.9, { Position = q + V3(0, 6, 0) })
	end
	Efeitos.som("bom", pos, 0.5)
end
function E.sobe(pos)
	some(peca(V3(20, 3, 3), CF(pos + V3(0, 7, 0)), 0xffe08a, "c", 0.4), 0.9, { Size = V3(20, 9, 9) })
	faiscas(pos, 0xffd860, 16, 6, 0.6)
	Efeitos.som("bom", pos, 0.8, 0.8)
end
function E.fumaca(pos, d)
	jorra(pos, d.cor, 34, "fumaca", 3, 14, 1.2, 2)
	Efeitos.som("tiro", pos, 0.5, 1.4)
end
function E.sangue(pos)
	faiscas(pos, 0xe02030, 16, 4, 0.7)
end
function E.furia(pos)
	some(peca(V3(4, 4, 4), CF(pos), 0xff3a1a, "e", 0.3), 0.8, { Size = V3(50, 50, 50) })
	Efeitos.som("boom", pos, 1, 0.5)
	Efeitos.treme(pos, 1)
end
-- o martelo do Paladino: cai do céu e racha o chão
function E.martelo(pos, d)
	local t = d.t or 0.65
	local cab = peca(V3(9, 6, 6), CF(pos + V3(0, 48, 0)), 0xffe08a)
	local cabo = peca(V3(1.2, 14, 1.2), CF(pos + V3(0, 58, 0)), 0xfff4d0)
	for p, y in { [cab] = 3, [cabo] = 13 } do
		TS:Create(p, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = pos + V3(0, y, 0) }):Play()
		task.delay(t + 0.25, some, p, 0.5, {})
	end
	task.delay(t, function()
		some(peca(V3(0.4, 3, 3), CF(pos + V3(0, 0.3, 0)), 0xffe08a, "c", 0.2), 0.6, { Size = V3(0.4, 26, 26) })
		jorra(pos + V3(0, 1, 0), 0xffe08a, 50, "brilho", 1.6, 34, 0.8)
		Efeitos.som("boom", pos, 1, 0.7)
		Efeitos.treme(pos, 1)
	end)
end
function E.portal(pos)
	some(peca(V3(2, 2, 2), CF(pos), 0xb07aff, "e", 0.2), 0.6, { Size = V3(14, 14, 14) })
	Efeitos.som("bom", pos, 0.6, 0.6)
end
function E.maos(pos)
	for i = -1, 1 do
		local p = peca(V3(0.7, 3.4, 0.7), CF(pos + V3(i * 1.3, -1, 0)) * CFrame.Angles(0, 0, -i * 0.25), 0x2a1c3a, nil, 0, "SmoothPlastic")
		TS:Create(p, TweenInfo.new(0.2), { Position = pos + V3(i * 1.1, 1.6, 0) }):Play()
		task.delay(1.4, some, p, 0.5, {})
	end
end
Efeitos.forca = 0
function Efeitos.treme(pos: Vector3, f: number)
	local c = workspace.CurrentCamera
	local d = c and (c.CFrame.Position - pos).Magnitude or 999
	Efeitos.forca = math.max(Efeitos.forca, f * math.clamp(1 - (d - 15) / 70, 0, 1))
end
function Efeitos.faz(tipo: string, pos: Vector3, dados)
	if E[tipo] then
		E[tipo](pos, dados or {})
	end
end
Efeitos.E = E
return Efeitos
