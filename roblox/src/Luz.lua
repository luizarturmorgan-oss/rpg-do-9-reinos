-- Luz, céu e clima. Segue a hora do dia e o reino onde o jogador está
local Lighting = game:GetService("Lighting")
local Dados = require(script.Parent.Dados)
local Luz = {}
local C3, V3 = Color3.fromRGB, Vector3.new

local function pega(classe: string, pai: Instance, props): any
	local e = pai:FindFirstChildOfClass(classe) or Instance.new(classe)
	for k, v in props do
		(e :: any)[k] = v
	end
	e.Parent = pai
	return e
end
local atm = pega("Atmosphere", Lighting, { Density = 0.3, Offset = 0.15, Haze = 1.4, Glare = 0.3 })
local bloom = pega("BloomEffect", Lighting, { Intensity = 0.28, Size = 22, Threshold = 2.2 })
local raios = pega("SunRaysEffect", Lighting, { Intensity = 0.09, Spread = 0.9 })
local tom = pega("ColorCorrectionEffect", Lighting, { Saturation = 0.12, Contrast = 0.1 })
local foco = pega("DepthOfFieldEffect", Lighting, { FarIntensity = 0.1, NearIntensity = 0, FocusDistance = 40, InFocusRadius = 170 })
local nuvens = pega("Clouds", workspace.Terrain, { Cover = 0.56, Density = 0.62, Color = C3(255, 255, 255) })
Lighting.GlobalShadows = true
Lighting.EnvironmentDiffuseScale = 0.5
Lighting.EnvironmentSpecularScale = 0.7
Lighting.ShadowSoftness = 0.25
Lighting.GeographicLatitude = 38

-- hora, brilho, exposição, luz do sol, sombra, claridade de fora, névoa, fundo da névoa, tinta, nuvem
local DIA = {
	{ 0, 1.5, 0.12, C3(128, 160, 255), C3(28, 34, 62), C3(74, 88, 134), C3(70, 90, 150), C3(24, 30, 62), C3(214, 226, 255), C3(70, 82, 120) },
	{ 4.8, 1.5, 0.12, C3(128, 160, 255), C3(30, 34, 62), C3(76, 88, 134), C3(84, 96, 150), C3(34, 36, 70), C3(218, 226, 255), C3(84, 90, 126) },
	{ 6.2, 2.1, 0.08, C3(255, 172, 112), C3(58, 48, 66), C3(134, 114, 128), C3(255, 194, 158), C3(150, 104, 122), C3(255, 238, 224), C3(255, 206, 180) },
	{ 8, 2.8, 0.02, C3(255, 226, 184), C3(62, 62, 74), C3(134, 136, 148), C3(212, 224, 240), C3(132, 150, 184), C3(255, 249, 240), C3(255, 246, 236) },
	{ 12, 3.1, 0, C3(255, 246, 226), C3(66, 68, 78), C3(138, 144, 156), C3(200, 220, 244), C3(118, 150, 196), C3(255, 252, 246), C3(255, 255, 255) },
	{ 16, 2.9, 0.02, C3(255, 226, 176), C3(64, 62, 72), C3(138, 134, 142), C3(222, 220, 222), C3(150, 148, 172), C3(255, 247, 234), C3(255, 244, 228) },
	{ 17.9, 2.3, 0.08, C3(255, 158, 88), C3(60, 46, 64), C3(138, 108, 120), C3(255, 178, 126), C3(168, 92, 108), C3(255, 232, 212), C3(255, 186, 148) },
	{ 19.2, 1.6, 0.12, C3(150, 156, 236), C3(36, 36, 64), C3(88, 90, 134), C3(116, 104, 156), C3(52, 44, 84), C3(226, 226, 252), C3(116, 104, 148) },
	{ 24, 1.5, 0.12, C3(128, 160, 255), C3(28, 34, 62), C3(74, 88, 134), C3(70, 90, 150), C3(24, 30, 62), C3(214, 226, 255), C3(70, 82, 120) },
}
-- cada reino: névoa a mais, densidade, saturação
local CLIMA: any = { sylvaris = { 0.6, 0.03, 0.05 }, drakmor = { 1.4, 0.06, 0 }, nethrak = { 2.6, 0.13, 0.04 }, nocthar = { 2, 0.12, -0.12 }, thalassia = { 0.5, 0.02, 0.08 }, nivalgard = { 1.6, 0.08, -0.05 }, aurelion = { 0.2, 0, 0.06 } }
-- o que flutua no ar: cor, quantos por segundo, tamanho, sobe ou cai, vida, brilho
local AR: any = {
	dia = { C3(255, 246, 204), 9, 0.16, 0.3, 7, 0.5 }, noite = { C3(196, 255, 120), 11, 0.3, 0.4, 5, 1 }, brasa = { C3(255, 128, 40), 34, 0.34, 5, 5, 1 }, neve = { C3(255, 255, 255), 130, 0.34, -7, 7, 0.1 },
	ouro = { C3(255, 224, 130), 18, 0.26, 0.8, 6, 1 }, petala = { C3(190, 30, 60), 14, 0.34, -2.6, 8, 0.2 }, bolha = { C3(150, 240, 255), 14, 0.3, 1.8, 6, 0.8 }, cinza = { C3(170, 160, 160), 20, 0.26, -1.6, 7, 0 }, nada = { C3(255, 255, 255), 0, 0.1, 0, 1, 0 },
}
local caixa = Instance.new("Part")
caixa.Name = "Ar"
caixa.Size = V3(130, 44, 130)
caixa.Transparency = 1
caixa.Anchored = true
caixa.CanCollide, caixa.CanTouch, caixa.CanQuery, caixa.CastShadow = false, false, false, false
caixa.Parent = workspace
local po = Instance.new("ParticleEmitter")
po.Texture = "rbxasset://textures/particles/sparkles_main.dds"
po.Shape = Enum.ParticleEmitterShape.Box
po.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
po.Rate = 0
po.Parent = caixa
local arAgora = ""
local function poeAr(n: string)
	if n == arAgora then
		return
	end
	arAgora = n
	local a = AR[n]
	po.Color = ColorSequence.new(a[1])
	po.Rate = a[2]
	po.Size = NumberSequence.new(a[3])
	po.Speed = NumberRange.new(math.abs(a[4]) * 0.6, math.abs(a[4]) + 0.3)
	po.EmissionDirection = a[4] < 0 and Enum.NormalId.Bottom or Enum.NormalId.Top
	po.SpreadAngle = Vector2.new(38, 38)
	po.Lifetime = NumberRange.new(a[5] * 0.6, a[5])
	po.LightEmission = a[6]
	po.LightInfluence = 1 - a[6]
	po.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.15), NumberSequenceKeypoint.new(0.8, 0.25), NumberSequenceKeypoint.new(1, 1) })
end

-- reinos com céu próprio, igual ao do site (não seguem a hora do dia): hora, luz, sombra, claridade, névoa, fundo, neblina, densidade
local FIXO: any = {
	[0] = { 0, C3(196, 176, 255), C3(84, 68, 118), C3(146, 124, 192), C3(84, 54, 128), C3(40, 24, 72), 1.8, 0.33 },
	[4] = { 12, C3(255, 214, 160), C3(116, 101, 88), C3(132, 117, 103), C3(40, 34, 30), C3(20, 16, 14), 0.8, 0.24 },
	[5] = { 8.6, C3(255, 238, 200), C3(78, 74, 72), C3(160, 152, 140), C3(255, 236, 204), C3(244, 206, 150), 1.2, 0.26 },
	[7] = { 18.4, C3(255, 140, 80), C3(92, 58, 50), C3(158, 100, 84), C3(152, 52, 26), C3(92, 22, 12), 2.6, 0.38 },
	[8] = { 0.5, C3(150, 166, 240), C3(44, 46, 74), C3(100, 108, 150), C3(54, 54, 96), C3(22, 22, 48), 2, 0.36 },
	[9] = { 11, C3(190, 244, 255), C3(56, 92, 106), C3(112, 172, 188), C3(38, 146, 176), C3(12, 88, 118), 2, 0.4 },
}
local hora, at = nil :: number?, nil :: any
Luz.noite = false
-- 1 leve, 2 médio, 3 alto: em aparelho fraco, tira o que pesa mais
function Luz.nivel(n: number)
	Lighting.GlobalShadows = n > 1
	foco.Enabled = n > 2
	raios.Enabled = n > 1
	bloom.Enabled = n > 1
	nuvens.Enabled = n > 1
	po.Enabled = n > 1
end
function Luz.passo(dt: number, reino: number, covil: boolean, sala: number?, noiteEterna: boolean?)
	local quer = (Lighting:GetAttribute("Hora") or 9.5) :: number
	-- na estrada entre os reinos vale o dia; a Região Central tem a noite roxa do site
	local cp = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or V3()
	local fx = not covil and not sala and (reino > 0 or cp.X * cp.X + cp.Z * cp.Z < 88000) and FIXO[reino] or nil
	if noiteEterna then
		quer = 0
	elseif fx then
		quer = fx[1]
	end
	if not hora then
		hora = quer
	end
	-- anda pelo caminho mais curto do relógio, sem pulo
	local d = (quer - (hora :: number) + 12) % 24 - 12
	hora = ((hora :: number) + d * math.min(1, dt * 1.6)) % 24
	local h = hora :: number
	Lighting.ClockTime = h
	local i = 1
	while DIA[i + 1][1] < h do
		i += 1
	end
	local a, b = DIA[i], DIA[i + 1]
	local k = (h - a[1]) / (b[1] - a[1])
	local function m(n)
		local x, y = a[n] :: any, b[n] :: any
		return typeof(x) == "Color3" and x:Lerp(y, k) or x + (y - x) * k
	end
	local r = Dados.REINOS[reino]
	local cl = r and CLIMA[r.id] or covil and CLIMA.nethrak or { 0, 0, 0 }
	local ceu = r and Dados.hx(r.ceu) or covil and C3(120, 50, 40) or m(7)
	local noite = h < 5.4 or h > 18.9
	Luz.noite = noite
	local alvo: any = { br = m(2), ex = m(3), sol = m(4), am = m(5), fora = m(6), nev = m(7):Lerp(ceu, noite and 0.25 or 0.42), fundo = m(8):Lerp(ceu, 0.2), tinta = m(9):Lerp(ceu, 0.07), nuv = m(10), haze = 1.3 + cl[1], dens = 0.29 + cl[2], sat = 0.13 + cl[3] }
	if fx then
		alvo.sol, alvo.am, alvo.fora, alvo.nev, alvo.fundo, alvo.haze, alvo.dens = fx[2], fx[3], fx[4], fx[5], fx[6], fx[7], fx[8]
	end
	if sala then
		-- dentro das torres e do portal só valem as tochas
		local t = Dados.hx(Dados.temaDe(sala)[3])
		alvo = { br = 0.4, ex = 0.25, sol = t, am = C3(88, 82, 96):Lerp(t, 0.16), fora = C3(98, 92, 108):Lerp(t, 0.16), nev = C3(30, 26, 36):Lerp(t, 0.12), fundo = C3(12, 10, 16), tinta = C3(255, 246, 236), nuv = m(10), haze = 1, dens = 0.2, sat = 0.14 }
	end
	if not at then
		at = alvo
	end
	local f = 1 - math.exp(-dt * 1.4)
	for n, v in alvo do
		at[n] = typeof(v) == "Color3" and at[n]:Lerp(v, f) or at[n] + (v - at[n]) * f
	end
	-- o Roblox soma estas luzes: valores baixos para o chão claro não estourar
	local preto = Color3.new()
	Lighting.Brightness, Lighting.ExposureCompensation = at.br * 0.66, at.ex - 0.22
	Lighting.ColorShift_Top = preto:Lerp(at.sol, 0.1)
	Lighting.Ambient, Lighting.OutdoorAmbient = preto:Lerp(at.am, 0.8), preto:Lerp(at.fora, 0.72)
	atm.Color, atm.Decay, atm.Haze, atm.Density = at.nev, at.fundo, at.haze, at.dens
	tom.TintColor, tom.Saturation = at.tinta, at.sat
	nuvens.Color = at.nuv
	raios.Intensity = noite and 0.02 or 0.09
	bloom.Intensity = noite and 0.5 or 0.28
	local id = r and r.id or ""
	poeAr(sala and "nada" or (covil or id == "nethrak") and "brasa" or id == "drakmor" and "cinza" or id == "nivalgard" and "neve" or id == "aurelion" and "ouro" or id == "nocthar" and "petala" or id == "thalassia" and "bolha" or noite and "noite" or "dia")
	local cam = workspace.CurrentCamera
	if cam then
		local p = cam.CFrame.Position + cam.CFrame.LookVector * V3(1, 0, 1) * 34
		caixa.CFrame = CFrame.new(p + V3(0, arAgora == "neve" and 14 or 2, 0))
	end
end
return Luz
