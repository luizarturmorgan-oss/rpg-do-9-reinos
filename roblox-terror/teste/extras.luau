-- o que o simulador do RPG não tinha: raio que bate nas peças, caminhos pela casa, física de grupos
local PhysicalProperties = { new = function(...) return setmetatable({ a = { ... } }, { __t = "PhysicalProperties" }) end }
RaycastParams = { new = function() return {} end }
local lpAnt = CFm.__index
CFm.__index = function(s, k)
	if k == "ToOrientation" then return function(a) return 0, math.atan2(a[6], a[12]), 0 end end
	return lpAnt(s, k)
end
API.c.PhysicsService[3] = API.c.PhysicsService[3]
function M.RegisterCollisionGroup() end
function M.CollisionGroupSetCollidable() end
local function dentro(p, L) while p do if table.find(L, p) then return true end p = rawget(p, "_par") end return false end
local ESTAT
local function pecasQ()
	if not ESTAT then ESTAT = {} for _, d in desc(workspace.Casa, {}) do if d._i.anc.BasePart then local i = inv(d._v.CFrame) ESTAT[#ESTAT + 1] = { d = d, cf = d._v.CFrame, i = i, r = d.Size.Magnitude / 2 } end end end
	return ESTAT
end
NRAIOS = 0
function M.Raycast(_, a, b, pr)
	NRAIOS += 1
	local L = pr.FilterDescendantsInstances or {}
	local melhor, mt = nil, 1
	local len = b.Magnitude
	local u = b / len
	for _, q in pecasQ() do
		local d = q.d
		if d.CanQuery and d.CanQuery ~= nil then
			if q.cf ~= d._v.CFrame then q.cf = d._v.CFrame q.i = inv(q.cf) end
			local dx, dy, dz = q.cf[1] - a.X, q.cf[2] - a.Y, q.cf[3] - a.Z
			local s = math.clamp(dx * u.X + dy * u.Y + dz * u.Z, 0, len)
			local ex, ey, ez = dx - u.X * s, dy - u.Y * s, dz - u.Z * s
			if ex * ex + ey * ey + ez * ez < q.r * q.r then
				local o, e = q.i * a, q.i * (a + b)
				local t0, t1, ok = 0, mt, true
				local S = d.Size
				local function eixo(p0, p1, h)
					local v = p1 - p0
					if math.abs(v) < 1e-9 then if math.abs(p0) > h then ok = false end return end
					local x, y = (-h - p0) / v, (h - p0) / v
					if x > y then x, y = y, x end
					t0, t1 = math.max(t0, x), math.min(t1, y)
				end
				eixo(o.X, e.X, S.X / 2) eixo(o.Y, e.Y, S.Y / 2) eixo(o.Z, e.Z, S.Z / 2)
				if ok and d._c == "WedgePart" then -- abaixo do plano inclinado
					local f = function(p) return p.Y / S.Y - p.Z / S.Z end
					local x, y = f(o), f(e)
					if x > 0 and y > 0 then ok = false elseif x > 0 then t0 = math.max(t0, x / (x - y)) elseif y > 0 then t1 = math.min(t1, x / (x - y)) end
				end
				if ok and t0 <= t1 and t0 < mt and t0 > 0 then
					local den = dentro(d, L)
					if pr.FilterType == Enum.RaycastFilterType.Include then den = not den end
					if not den then melhor, mt = d, t0 end
				end
			end
		end
	end
	return melhor and { Instance = melhor, Position = a + b * mt, Distance = len * mt } or nil
end
function M.GetPartBoundsInRadius(_, p, r) local o = {} for _, d in desc(workspace, {}) do if d._i.anc.BasePart and (d.CFrame.Position - p).Magnitude < r then o[#o + 1] = d end end return o end
function M.ApplyImpulse() end
-- grade de 1 em 1 (raio 2) nos dois andares, mais a escada
local GR
local function grade()
	if GR then return GR end
	GR = {}
	for a = 0, 1 do
		local y, g = a * 15, {}
		for x = -43, 43 do g[x] = {} for z = -33, 33 do g[x][z] = not (a == 1 and x > 2 and x < 14 and z > -18 and z < 14) end end
		for _, q in pecasQ() do local d = q.d
			if d.CanCollide and d.Anchored and d.Name ~= "Rampa" and d.Name ~= "Folha" then
				local c, s = d.CFrame, d.Size
				local hx = math.abs(c[4]) * s.X / 2 + math.abs(c[5]) * s.Y / 2 + math.abs(c[6]) * s.Z / 2
				local hy = math.abs(c[7]) * s.X / 2 + math.abs(c[8]) * s.Y / 2 + math.abs(c[9]) * s.Z / 2
				local hz = math.abs(c[10]) * s.X / 2 + math.abs(c[11]) * s.Y / 2 + math.abs(c[12]) * s.Z / 2
				if c[2] + hy > y + 1 and c[2] - hy < y + 6 then
					for x = math.max(-43, math.ceil(c[1] - hx - 1.9)), math.min(43, math.floor(c[1] + hx + 1.9)) do for z = math.max(-33, math.ceil(c[3] - hz - 1.9)), math.min(33, math.floor(c[3] + hz + 1.9)) do g[x][z] = false end end
				end
			end
		end
		GR[a] = g
	end
	-- embaixo da escada não passa; a escada em si liga os andares
	for x = 4, 12 do for z = -17, 11 do GR[0][x][z] = false end end
	return GR
end
local function livre(a, x, z)
	local g = grade()[a]
	for r = 0, 7 do for i = -r, r do for j = -r, r do if math.max(math.abs(i), math.abs(j)) == r and g[x + i] and g[x + i][z + j] then return x + i, z + j end end end end
	return nil
end
SEMCAMINHO = {}
local function caminho(p, q)
	local G = grade()
	-- em cima da escada: anda até a ponta dela
	local pre
	local function no(v)
		if v.X > 5 and v.X < 12 and v.Z > -16 and v.Z < 12 and v.Y > 1 and v.Y < 14.2 then return nil end
		local a = v.Y > 12 and 1 or 0
		local x, z = livre(a, math.round(v.X), math.round(v.Z))
		return x and { a, x, z } or nil
	end
	local s, e = no(p), no(q)
	if not s then pre = q.Y > 12 and V3(8, 15, -19) or V3(8, 0, 17) s = no(pre) end
	if not e then e = no(p.Y > 12 and V3(8, 15, -19) or V3(8, 0, 17)) end
	if not s or not e then return nil end
	local function k(a, x, z) return a * 100000 + (x + 50) * 200 + z + 50 end
	local de, fila, i = { [k(s[1], s[2], s[3])] = 0 }, { s }, 1
	local fim
	while fila[i] do local c = fila[i]
		if c[1] == e[1] and c[2] == e[2] and c[3] == e[3] then fim = i break end
		local function va(a, x, z) if G[a][x] and G[a][x][z] and not de[k(a, x, z)] then de[k(a, x, z)] = i fila[#fila + 1] = { a, x, z } end end
		va(c[1], c[2] + 1, c[3]) va(c[1], c[2] - 1, c[3]) va(c[1], c[2], c[3] + 1) va(c[1], c[2], c[3] - 1)
		if c[2] == 8 and c[1] == 0 and c[3] == 17 then va(1, 8, -19) elseif c[2] == 8 and c[1] == 1 and c[3] == -19 then va(0, 8, 17) end
		i += 1
	end
	if not fim then return nil end
	local r = {}
	local j = fim
	while j > 0 do local c = fila[j] table.insert(r, 1, { Position = V3(c[2], c[1] * 15, c[3]), a = c[1] }) j = de[k(c[1], c[2], c[3])] end
	local o = { { Position = p } }
	if pre then o[#o + 1] = { Position = pre } end
	for n, w in r do local nx = r[n + 1] if n % 4 == 0 or not nx or nx.a ~= w.a or (r[n - 1] and r[n - 1].a ~= w.a) then o[#o + 1] = { Position = w.Position } end end
	return o
end
API.c.PathfindingService[3] = { "CreatePath" }
INFO.PathfindingService = nil
function M.CreatePath() return { Status = Enum.PathStatus.NoPath, ComputeAsync = function(s, a, b) s.w = caminho(a, b) s.Status = s.w and Enum.PathStatus.Success or Enum.PathStatus.NoPath if not s.w then SEMCAMINHO[#SEMCAMINHO + 1] = tostring(a) .. " -> " .. tostring(b) end end, GetWaypoints = function(s) return s.w end } end
-- personagem
function M.LoadCharacter(pl)
	if pl._v.Character then M.Destroy(pl._v.Character) end
	local c = require(pastaL.Bonecos).baba() c.Name = pl.Name
	pl._v.Character = c poePai(c, workspace) if pl._s.CharacterAdded then pl._s.CharacterAdded:fire(c) end
end
API.c.Player[3][#API.c.Player[3] + 1] = "LoadCharacter" INFO.Player = nil
API.c.Player[2].UserId = "wnumber"
function M.Kick() end
-- remoto só manda para quem é o jogador do teste
local chaoFiltro = { FilterType = Enum.RaycastFilterType.Include }
local function pisa(r, alt)
	chaoFiltro.FilterDescendantsInstances = { workspace.Casa }
	local h = M.Raycast(nil, r.Position, V3(0, -25, 0), chaoFiltro)
	return h and h.Position.Y + alt or r.Position.Y
end
local function moveAte(r, h, alvo, vel, dt)
	local d = (alvo - r.Position) * V3(1, 0, 1)
	local nv = V3()
	if d.Magnitude > 0.3 and not r.Anchored then
		local s = math.min(d.Magnitude, vel * dt)
		local n = r.Position + d.Unit * s
		-- parede de verdade segura o boneco
		local p = { FilterType = Enum.RaycastFilterType.Include, FilterDescendantsInstances = { workspace.Casa } }
		local b = M.Raycast(nil, r.Position, d.Unit * (s + 1), p)
		if not b or not b.Instance.CanCollide or b.Instance.Name == "Solto" then
			r.CFrame = look(V3(n.X, r.Position.Y, n.Z), V3(n.X, r.Position.Y, n.Z) + d.Unit)
			nv = d.Unit * vel
		end
	end
	r._v.AssemblyLinearVelocity = nv
	local y = pisa(r, h.HipHeight + 1)
	r.CFrame = r.CFrame + V3(0, y - r.Position.Y, 0)
end
TEMPOS = {}
function quadro(dt)
	agoraV += dt
	rodaFila()
	local cs = M.FindFirstChild(workspace, "Criaturas")
	if cs then for _, m in cs._ch do local h, r = M.FindFirstChildOfClass(m, "Humanoid"), m._v.PrimaryPart if h._vai and not r.Anchored then moveAte(r, h, h._vai, h.WalkSpeed, dt) end end end
	Run.Stepped:fire(agoraV, dt)
	Run.RenderStepped:fire(dt)
	rodaFila()
end
local log = {}
local function diz(...) local t = { ... } for i = 1, select("#", ...) do t[i] = tostring(t[i]) end table.insert(log, table.concat(t, " ")) end
local function anda(t) for _ = 1, math.ceil(t * 15) do quadro(1 / 15) end end
-- monta o mundo como no arquivo
local function monta()
	local e = novaI("Folder") e.Name = "Estado" poePai(e, pastaL)
	for _, n in { "Acao", "Efeito" } do local q = novaI("RemoteEvent") q.Name = n poePai(q, pastaL) end
	require(pastaL.Casa).construir(workspace)
	local c = novaI("ColorCorrectionEffect") c.Name = "Cor" poePai(c, M.GetService(nil, "Lighting"))
	return e
end
local function jogador(n, id) local p = novaI("Player") p._v.Name = n p._v.DisplayName = n p._v.UserId = id local g = novaI("PlayerGui") g.Name = "PlayerGui" poePai(g, p) return p end
