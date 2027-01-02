-- Movimento de todos os bonecos, calculado na hora. A graça está nas molas:
-- cabeça, braços e tronco ficam para trás quando o corpo acelera, freia ou vira.
local Bonecos = require(script.Parent:WaitForChild("Bonecos"))
local Anim = {}
local A, V3 = CFrame.Angles, Vector3.new
local sin, cos = math.sin, math.cos
local fichas = setmetatable({}, { __mode = "k" })

local function ficha(m)
	local f = fichas[m]
	if f and f.ok then
		return f
	end
	local J, n = {}, 0
	for _, d in m:GetDescendants() do
		if d:IsA("Motor6D") and table.find(Bonecos.JUNTAS, d.Name) then
			J[d.Name] = d
			n += 1
		end
	end
	f = { J = J, fase = math.random() * 6, mola = V3(0, 0, 0), vm = V3(0, 0, 0), vel = V3(0, 0, 0), pos = nil, golpe = 0, tg = 9, ok = n == #Bonecos.JUNTAS }
	fichas[m] = f
	return f
end

local function boneco(m, t, dt)
	local r = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")
	if not r then
		return
	end
	local f = ficha(m)
	local J = f.J
	if not f.ok or m:GetAttribute("Mole") then
		return
	end
	-- velocidade medida pela posição: serve também para o bebê e para quem está sendo carregado
	local pos = r.Position
	local v = f.pos and (pos - f.pos) / dt or V3(0, 0, 0)
	if v.Magnitude > 120 then
		v = V3(0, 0, 0)
	end
	f.pos = pos
	local novo = f.vel:Lerp(v, math.min(1, dt * 14))
	local ac = r.CFrame:VectorToObjectSpace((novo - f.vel) / dt)
	f.vel = novo
	local puxa = ac * -2.5 - f.mola * 62 - f.vm * 3.6
	f.vm = f.vm + puxa * dt
	f.mola = f.mola + f.vm * dt
	if f.mola.Magnitude > 1.5 then
		f.mola = f.mola.Unit * 1.5
	end
	local k = f.mola
	local chao = V3(novo.X, 0, novo.Z).Magnitude
	local a = math.clamp(chao / 16, 0, 1.25)
	local pose = m:GetAttribute("Pose")
	local cria = m.Name == "Mordomo" or m.Name == "Bailarina" or m.Name == "Coelhao"
	if m:GetAttribute("Congelada") then
		return
	end
	f.fase += dt * (3 + chao * (cria and 0.5 or 0.72))
	local p = f.fase
	local s, c = sin(p), cos(p)
	local resp = sin(t * 2 + f.fase * 0.02) * 0.04

	local raizT, cab = A(-a * 0.22 + k.Z * 0.5, 0, s * 0.16 * a - k.X * 0.6), A(a * 0.15 - k.Z * 1.1 + resp + sin(p * 2) * 0.16 * a, 0, k.X * 1.1 + c * 0.24 * a)
	local qd, qe = s * 1.05 * a + a * 0.2, -s * 1.05 * a + a * 0.2
	local jd, je = -(0.12 + math.max(0, -c) * 1.5 * a), -(0.12 + math.max(0, c) * 1.5 * a)
	local od, oe = A(-s * 1.1 * a - k.Z * 1.3 + resp, 0, 0.12 + math.abs(k.X) * 0.8 + a * 0.15), A(s * 1.1 * a - k.Z * 1.3 - resp, 0, -0.12 - math.abs(k.X) * 0.8 - a * 0.15)
	local cd, ce = 0.25 + a * 0.9 + k.Z * 0.8, 0.25 + a * 0.9 + k.Z * 0.8
	local dy = math.abs(c) * 0.16 * a

	if m.Name == "Bebe" then
		if pose == "chao" then
			qd, qe, jd, je = 1.45, 1.45, -0.2, -0.2
			od, oe = A(0.5 + sin(t * 3) * 0.3, 0, 0.3), A(0.5 - sin(t * 3) * 0.3, 0, -0.3)
			dy = 0.05
		else
			qd, qe = 0.9 + k.Z + sin(t * 4) * 0.12, 0.9 + k.Z - sin(t * 4) * 0.12
			jd, je = -0.7 + k.Y, -0.7 - k.Y
			od, oe = A(1 - k.Z, 0, 0.3), A(1 - k.Z, 0, -0.3)
		end
		if m:GetAttribute("Chorando") then
			cab = A(0.35 + sin(t * 16) * 0.08, 0, sin(t * 7) * 0.15)
			od, oe = A(2.5 + sin(t * 13) * 0.4, 0, 0.3), A(2.5 - sin(t * 13) * 0.4, 0, -0.3)
		end
	elseif pose == "pega" then
		od, oe = A(1.5 + sin(t * 22) * 0.06, 0, -0.1), A(1.5 - sin(t * 22) * 0.06, 0, 0.1)
		cd, ce = 0.15, 0.15
		cab = A(0.2, 0, sin(t * 26) * 0.14)
	elseif pose == "leva" then
		od, oe = A(0.9, 0, -0.35), A(0.9, 0, 0.35)
		cd, ce = 1, 1
	elseif pose == "bate" then
		local b = (sin(t * 15) + 1) * 0.5
		od, oe = A(2.7 - b * 1.6, 0, -0.1), A(2.7 - (1 - b) * 1.6, 0, 0.1)
	elseif pose == "tonto" then
		raizT = A(-0.35 + sin(t * 3) * 0.12, 0, cos(t * 3.3) * 0.25)
		cab = A(-0.4, 0, sin(t * 4) * 0.5)
		od, oe = A(-0.2, 0, 0.35), A(-0.2, 0, -0.35)
	elseif pose == "carga" then
		raizT, cab = A(-0.55 + sin(t * 40) * 0.02, 0, 0), A(0.5, 0, 0)
		qd, jd = 0.6 + sin(t * 14) * 0.5, -1.2
		od, oe = A(-0.7, 0, 0.3), A(-0.7, 0, -0.3)
	elseif cria and chao > 11 then
		-- perseguindo: braços esticados para a frente, tremendo
		od, oe = A(1.35 + s * 0.3, 0, -0.1), A(1.35 - s * 0.3, 0, 0.1)
		cd, ce = 0.25, 0.25
	elseif m.Name == "Bailarina" then
		od, oe = A(0.4, 0, 1.1), A(0.4, 0, -1.1)
		cd, ce = 1.1, 1.1
	end
	if pose == "voadora" then
		-- deitado no ar com o pé na frente
		raizT, cab = A(1.25, 0, 0), A(-0.7, 0, 0)
		qd, qe, jd, je = 0.3, 1.1, -0.05, -1.9
		od, oe = A(-0.5 + sin(t * 25) * 0.3, 0, 1.2), A(-0.5 - sin(t * 25) * 0.3, 0, -1.2)
		cd, ce = 0.3, 0.3
	end
	if m:GetAttribute("Preso") then
		raizT, cab = A(0, 0, sin(t * 9) * 0.3), A(0.3, 0, sin(t * 19) * 0.4)
		qd, qe = sin(t * 18) * 1, -sin(t * 18) * 1
		od, oe = A(2.4 + sin(t * 21) * 0.5, 0, 0.5), A(2.4 - sin(t * 21) * 0.5, 0, -0.5)
	end
	local agacha = m:GetAttribute("Agachado")
	f.ag = (f.ag or 0) + ((agacha and 1 or 0) - (f.ag or 0)) * math.min(1, dt * 12)
	if f.ag > 0.01 then
		local g = f.ag
		raizT = raizT * A(-0.45 * g, 0, 0)
		cab = cab * A(0.4 * g, 0, 0)
		qd, qe, jd, je = qd + 1.45 * g, qe + 1.45 * g, jd - 1.9 * g, je - 1.9 * g
		dy -= 0.95 * g
	end
	-- bebê no colo: braço esquerdo abraça
	if f.colo then
		oe, ce = A(0.95 - k.Z * 0.5, 0, 0.45), 1.3
	end
	-- golpe de panela ou empurrão
	local g = m:GetAttribute("Golpe") or 0
	if g ~= f.golpe then
		f.golpe, f.tg = g, 0
	end
	f.tg += dt
	if f.tg < 0.4 then
		local q = f.tg / 0.4
		od = A(2.9 - q * 2.6, 0, -0.5 * sin(q * 3.1))
		cd = 0.3
		raizT = raizT * A(0, 0.7 - q * 1.3, 0)
	end
	J.RootJoint.Transform = CFrame.new(0, dy, 0) * raizT
	J.Neck.Transform = cab
	J.OmbroD.Transform, J.OmbroE.Transform = od, oe
	J.CotoveloD.Transform, J.CotoveloE.Transform = A(math.clamp(cd, 0, 2.2), 0, 0), A(math.clamp(ce, 0, 2.2), 0, 0)
	J.QuadrilD.Transform, J.QuadrilE.Transform = A(qd, 0, 0), A(qe, 0, 0)
	J.JoelhoD.Transform, J.JoelhoE.Transform = A(math.min(jd, 0), 0, 0), A(math.min(je, 0), 0, 0)
end

function Anim.passo(t, dt)
	dt = math.clamp(dt, 1 / 240, 1 / 20)
	for _, pl in game:GetService("Players"):GetPlayers() do
		local m = pl.Character
		if m then
			ficha(m).colo = pl:GetAttribute("Bebe")
			boneco(m, t, dt)
		end
	end
	local cs = workspace:FindFirstChild("Criaturas")
	if cs then
		for _, m in cs:GetChildren() do
			boneco(m, t, dt)
		end
	end
	local b = workspace:FindFirstChild("Bebe")
	if b then
		boneco(b, t, dt)
	end
end
return Anim
