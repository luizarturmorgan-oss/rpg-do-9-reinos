local API = API_
local MOUSE, TECLAB, ESTUDIO = nil, {}, true
local rtype = typeof
local MT = {}
local function typeof(v)
	if type(v) == "table" then
		local m = getmetatable(v)
		if type(m) == "table" and m.__t then return m.__t end
	end
	return rtype(v)
end
local agoraV = 1000
local os = setmetatable({ clock = function() return agoraV end }, { __index = os })
local avisosW = {}
local function warn(...) local t = { ... } for i = 1, #t do t[i] = tostring(t[i]) end table.insert(avisosW, table.concat(t, " ")) end
-- ---------- matemática ----------
local V3m = { __t = "Vector3" }
local function V3(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3m) end
local function num(v, q) if type(v) ~= "number" then error("esperava numero em " .. q .. ", veio " .. typeof(v), 3) end return v end
V3m.__index = function(s, k)
	if k == "Magnitude" then return math.sqrt(s.X * s.X + s.Y * s.Y + s.Z * s.Z) end
	if k == "Unit" then local m = s.Magnitude return V3(s.X / m, s.Y / m, s.Z / m) end
	if k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end end
	if k == "Cross" then return function(a, b) return V3(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X) end end
	if k == "Lerp" then return function(a, b, t) return a + (b - a) * t end end
	error("Vector3 nao tem " .. tostring(k), 2)
end
V3m.__newindex = function() error("Vector3 e so leitura", 2) end
V3m.__add = function(a, b) return V3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3m.__sub = function(a, b) return V3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3m.__unm = function(a) return V3(-a.X, -a.Y, -a.Z) end
V3m.__mul = function(a, b)
	if type(a) == "number" then return V3(a * b.X, a * b.Y, a * b.Z) end
	if type(b) == "number" then return V3(a.X * b, a.Y * b, a.Z * b) end
	if typeof(b) ~= "Vector3" then error("Vector3 * " .. typeof(b), 2) end
	return V3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V3m.__div = function(a, b) if type(b) == "number" then return V3(a.X / b, a.Y / b, a.Z / b) end return V3(a.X / b.X, a.Y / b.Y, a.Z / b.Z) end
V3m.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3m.__tostring = function(a) return a.X .. ", " .. a.Y .. ", " .. a.Z end
local Vector3 = { new = function(x, y, z) for _, q in { x, y, z } do num(q, "Vector3.new") end return V3(x, y, z) end }
local V2m = { __t = "Vector2" }
local function V2(x, y) return setmetatable({ X = x or 0, Y = y or 0 }, V2m) end
V2m.__index = function(s, k) if k == "Magnitude" then return math.sqrt(s.X ^ 2 + s.Y ^ 2) end error("Vector2." .. tostring(k), 2) end
V2m.__mul = function(a, b) return V2(a.X * b, a.Y * b) end
local Vector2 = { new = V2 }
local CFm = { __t = "CFrame" }
local function cf(t) return setmetatable(t, CFm) end
local function cfn(x, y, z, a, b, c, d, e, f, g, h, i) return cf({ x, y, z, a, b, c, d, e, f, g, h, i }) end
local function look(p, q, up)
	local z = (p - q)
	if z.Magnitude < 1e-9 then return cfn(p.X, p.Y, p.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1) end
	z = z.Unit
	up = up or V3(0, 1, 0)
	local x = up:Cross(z)
	if x.Magnitude < 1e-5 then x = V3(1, 0, 0) end
	x = x.Unit
	local y = z:Cross(x)
	return cfn(p.X, p.Y, p.Z, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z)
end
local CFrame = {}
CFrame.new = function(x, y, z, ...)
	if x == nil then return cfn(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1) end
	if typeof(x) == "Vector3" then if y then error("CFrame.new(v,v) antigo") end return cfn(x.X, x.Y, x.Z, 1, 0, 0, 0, 1, 0, 0, 0, 1) end
	num(x, "CFrame.new") num(y, "CFrame.new") num(z, "CFrame.new")
	if select("#", ...) > 0 then assert(select("#", ...) == 9, "CFrame.new pede 12") return cfn(x, y, z, ...) end
	return cfn(x, y, z, 1, 0, 0, 0, 1, 0, 0, 0, 1)
end
CFrame.lookAt = function(a, b, u) return look(a, b, u) end
CFrame.fromMatrix = function(p, x, y, z) assert((x:Cross(y) - z).Magnitude < 1e-4, "matriz torta") return cfn(p.X, p.Y, p.Z, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z) end
CFrame.Angles = function(x, y, z)
	num(x, "Angles") num(y, "Angles") num(z, "Angles")
	local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
	return cfn(0, 0, 0, cy * cz, -cy * sz, sy, cx * sz + sx * sy * cz, cx * cz - sx * sy * sz, -sx * cy, sx * sz - cx * sy * cz, sx * cz + cx * sy * sz, cx * cy)
end
CFm.__mul = function(a, b)
	if typeof(b) == "Vector3" then
		return V3(a[1] + a[4] * b.X + a[5] * b.Y + a[6] * b.Z, a[2] + a[7] * b.X + a[8] * b.Y + a[9] * b.Z, a[3] + a[10] * b.X + a[11] * b.Y + a[12] * b.Z)
	end
	if typeof(b) ~= "CFrame" then error("CFrame * " .. typeof(b), 2) end
	local p = a * V3(b[1], b[2], b[3])
	local r = { p.X, p.Y, p.Z }
	for i = 0, 2 do for j = 0, 2 do r[4 + i * 3 + j] = a[4 + i * 3] * b[4 + j] + a[5 + i * 3] * b[7 + j] + a[6 + i * 3] * b[10 + j] end end
	return cf(r)
end
CFm.__add = function(a, b) return cfn(a[1] + b.X, a[2] + b.Y, a[3] + b.Z, a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]) end
CFm.__sub = function(a, b) return a + -b end
local function inv(a)
	local r = cfn(0, 0, 0, a[4], a[7], a[10], a[5], a[8], a[11], a[6], a[9], a[12])
	local p = r * V3(-a[1], -a[2], -a[3])
	return r + p
end
CFm.__index = function(s, k)
	if k == "Position" then return V3(rawget(s, 1), rawget(s, 2), rawget(s, 3)) end
	if k == "X" then return s[1] elseif k == "Y" then return s[2] elseif k == "Z" then return s[3] end
	if k == "LookVector" then return V3(-s[6], -s[9], -s[12]) end
	if k == "RightVector" then return V3(s[4], s[7], s[10]) end
	if k == "UpVector" then return V3(s[5], s[8], s[11]) end
	if k == "Inverse" then return inv end
	if k == "PointToObjectSpace" then return function(a, p) return inv(a) * p end end
	if k == "VectorToObjectSpace" then return function(a, p) return inv(a - a.Position) * p end end
	if k == "Lerp" then return function(a, b, t)
		local r = {}
		for i = 1, 12 do r[i] = a[i] + (b[i] - a[i]) * t end
		-- reortonormaliza
		local x, y = V3(r[4], r[7], r[10]).Unit, V3(r[5], r[8], r[11])
		y = (y - x * x:Dot(y)).Unit
		local z = x:Cross(y)
		return cfn(r[1], r[2], r[3], x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z)
	end end
	error("CFrame nao tem " .. tostring(k), 2)
end
local C3m = { __t = "Color3" }
local function C3(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3m) end
C3m.__index = function(s, k) if k == "Lerp" then return function(a, b, t) return C3(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t) end end error("Color3." .. tostring(k), 2) end
local Color3 = { new = C3, fromRGB = function(r, g, b) for _, q in { r, g, b } do if q < 0 or q > 255 then error("cor fora: " .. q, 2) end end return C3(r / 255, g / 255, b / 255) end }
local UDm = { __t = "UDim" } UDm.__index = function(_, k) error("UDim." .. tostring(k), 2) end
local UDim = { new = function(s, o) return setmetatable({ Scale = s, Offset = o }, UDm) end }
local U2m = { __t = "UDim2" } U2m.__index = function(_, k) error("UDim2." .. tostring(k), 2) end
local UDim2 = { new = function(a, b, c, d) num(a, "UDim2") num(b, "UDim2") num(c, "UDim2") num(d, "UDim2") return setmetatable({ X = UDim.new(a, b), Y = UDim.new(c, d) }, U2m) end }
UDim2.fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end
UDim2.fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end
CFrame.fromEulerAnglesYXZ = function(x, y, z) return CFrame.Angles(0, y, 0) * CFrame.Angles(x, 0, 0) * CFrame.Angles(0, 0, z) end
Vector3.zero = V3(0, 0, 0)
local Random = { new = function(s) return { NextNumber = function() return math.random() end } end }
U2m.__add = function(a, b) return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end
U2m.__sub = function(a, b) return UDim2.new(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset) end
local function simples(n) local m = { __t = n } return { new = function(...) return setmetatable({ a = { ... } }, m) end } end
local ColorSequenceKeypoint = simples("ColorSequenceKeypoint")
local Font = { new = function(f, p, e) assert(type(f) == "string" and p.EnumType == "FontWeight" and (e == nil or e.EnumType == "FontStyle")) return setmetatable({ Peso = p.Name, Estilo = e and e.Name or "Normal" }, { __t = "Font" }) end }
local NumberRange, NumberSequenceKeypoint = simples("NumberRange"), simples("NumberSequenceKeypoint")
local ColorSequence, NumberSequence, TweenInfo = simples("ColorSequence"), simples("NumberSequence"), simples("TweenInfo")
local RaycastParams = { new = function() return setmetatable({}, { __t = "RaycastParams" }) end }
local Enum = {}
for n, its in API.e do
	local E = setmetatable({}, { __t = "Enum", __index = function(_, k) error("Enum." .. n .. " nao tem " .. tostring(k), 2) end })
	for k, v in its do rawset(E, k, setmetatable({ Name = k, Value = v, EnumType = n }, { __t = "EnumItem", __tostring = function() return "Enum." .. n .. "." .. k end })) end
	Enum[n] = E
end
setmetatable(Enum, { __index = function(_, k) error("Enum nao tem " .. tostring(k), 2) end })
-- ---------- agenda ----------
local fila, erros, idF = {}, {}, 0
local co_atual = nil
local function roda(co, ...)
	local ok, e = coroutine.resume(co, ...)
	if not ok then table.insert(erros, tostring(e) .. "\n" .. debug.traceback(co)) end
end
local function agenda(t, co, ...) idF += 1 table.insert(fila, { t = t, i = idF, co = co, a = { ... }, n = select("#", ...) }) end
local task = {}
local function comoCo(f) return type(f) == "thread" and f or coroutine.create(f) end
task.spawn = function(f, ...) local co = comoCo(f) roda(co, ...) return co end
task.defer = function(f, ...) local co = comoCo(f) agenda(agoraV, co, ...) return co end
task.delay = function(t, f, ...) num(t, "task.delay") if t ~= t then error("NaN em delay") end local co = comoCo(f) agenda(agoraV + math.max(t, 0), co, ...) return co end
task.wait = function(t) local ini = agoraV agenda(agoraV + math.max(t or 0, 1 / 60), coroutine.running()) coroutine.yield() return agoraV - ini end
local function rodaFila()
	local n = 0
	while true do
		local pega = {}
		local fica = {}
		for _, q in fila do if q.t <= agoraV then table.insert(pega, q) else table.insert(fica, q) end end
		if #pega == 0 then break end
		fila = fica
		table.sort(pega, function(a, b) return a.t < b.t or (a.t == b.t and a.i < b.i) end)
		for _, q in pega do roda(q.co, table.unpack(q.a, 1, q.n)) end
		n += 1
		if n > 50 then break end
	end
end
-- ---------- sinais ----------
local function sinal()
	local s = { L = {} }
	function s:Connect(f)
		assert(type(f) == "function", "Connect sem funcao")
		local c = { f = f, Connected = true }
		function c:Disconnect() c.Connected = false local i = table.find(s.L, c) if i then table.remove(s.L, i) end end
		table.insert(s.L, c)
		return c
	end
	function s:Once(f) local c c = s:Connect(function(...) c:Disconnect() f(...) end) return c end
	function s:Wait() local co = coroutine.running() s:Once(function(...) task.defer(co, ...) end) return coroutine.yield() end
	function s:fire(...) for _, c in table.clone(s.L) do if c.Connected then task.spawn(c.f, ...) end end end
	return setmetatable(s, { __t = "RBXScriptSignal" })
end
-- ---------- instâncias ----------
local Im = { __t = "Instance" }
local INFO = {}
local function info(c)
	if INFO[c] then return INFO[c] end
	local q = API.c[c]
	if not q then return nil end
	local r = { p = {}, m = {}, anc = { [c] = true } }
	local b = q[1] ~= "" and info(q[1]) or nil
	if b then for k, v in b.p do r.p[k] = v end for k, v in b.m do r.m[k] = v end for k in b.anc do r.anc[k] = true end end
	for k, v in q[2] do r.p[k] = v end
	for _, k in q[3] do r.m[k] = true end
	INFO[c] = r
	return r
end
local PADRAO = {
	Size = function(o) return o._i.anc.BasePart and V3(4, 1.2, 2) or nil end,
}
local FIX = { Transparency = 0, Archivable = true, CanCollide = true, CanTouch = true, CanQuery = true, CastShadow = true, Visible = true, Enabled = true, MaxHealth = 100, Health = 100, WalkSpeed = 16, ClockTime = 14, TextTransparency = 0, BackgroundTransparency = 0, ZIndex = 1, HipHeight = 0, KeyboardEnabled = false, MouseEnabled = false, FieldOfView = 70, LocalTransparencyModifier = 0, PlaybackSpeed = 1, JumpPower = 50, TouchEnabled = false }
local M = {}
local contagem = 0
local function desc(o, r) for _, c in o._ch do table.insert(r, c) desc(c, r) end return r end
local function tira(o)
	local p = o._par
	if p then local i = table.find(p._ch, o) if i then table.remove(p._ch, i) end
		o._par = nil
	end
end
local function sobe(p, nome, o) while p do if p._s[nome] and #p._s[nome].L > 0 then p._s[nome]:fire(o) end p = p._par end end
local function poePai(o, p)
	if o._morto then error("Parent travado (destruida): " .. o._v.Name, 3) end
	if o._par == p then return end
	local velho = o._par
	if velho then
		sobe(velho, "DescendantRemoving", o)
		for _, d in desc(o, {}) do sobe(velho, "DescendantRemoving", d) end
	end
	tira(o)
	if velho and velho._s.ChildRemoved then velho._s.ChildRemoved:fire(o) end
	if p then
		if typeof(p) ~= "Instance" then error("Parent nao e instancia", 3) end
		o._par = p
		table.insert(p._ch, o)
		if p._s.ChildAdded then p._s.ChildAdded:fire(o) end
		sobe(p, "DescendantAdded", o)
		for _, d in desc(o, {}) do sobe(p, "DescendantAdded", d) end
	end
end
local function tipoOk(t, v)
	t = t:sub(2)
	local tv = typeof(v)
	if t:find("undefined") and v == nil then return true end
	t = t:gsub(" | undefined", "")
	if t == "ContentId" then t = "string" end
	if t == "number" or t == "string" or t == "boolean" or t == "CFrame" or t:match("^Vector") or t == "Color3" or t:match("^UDim") or t == "NumberRange" or t == "ColorSequence" or t == "NumberSequence" or t == "Font" then
		if tv == "number" and v ~= v then return false end
		return tv == t
	end
	local e = t:match("^Enum%.(%w+)")
	if e then return tv == "EnumItem" and v.EnumType == e end
	if API.c[t] then return tv == "Instance" and v._i.anc[t] == true or v == nil end
	return true
end
local function novaI(c, forca)
	local i = info(c)
	if not i then error("classe nao existe: " .. tostring(c), 3) end
	contagem += 1
	local o = setmetatable({ _c = c, _i = i, _v = { Name = c }, _ch = {}, _at = {}, _s = {}, _par = false, _n = contagem }, Im)
	o._par = nil
	if i.anc.BasePart then o._v.CFrame = CFrame.new() o._v.AssemblyLinearVelocity = V3() end
	return o
end
Im.__index = function(o, k)
	if type(k) == "string" and k:sub(1, 1) == "_" then return rawget(o, k) end
	local v = rawget(o, "_v")[k]
	if v ~= nil then return v end
	if k == "Parent" then return rawget(o, "_par") end
	if k == "ClassName" then return o._c end
	if k == "Changed" then local s = o._s[k] if not s then s = sinal() o._s[k] = s end return s end
	local i = rawget(o, "_i")
	local p = i.p[k]
	if p then
		if p:find("RBXScriptSignal") then local s = o._s[k] if not s then s = sinal() o._s[k] = s end return s end
		if k == "Position" and i.anc.BasePart then return o._v.CFrame.Position end
		if k == "Character" or p:find("undefined") then return nil end
		if k == "WorldPosition" then return o._v.WorldPosition end
		if k == "ViewportSize" then return V2(TELA.X, TELA.Y + 58) end
		if k == "AbsoluteSize" then return V2(TELA.X, TELA.Y) end
		if PADRAO[k] then local d = PADRAO[k](o) if d then return d end end
		if FIX[k] ~= nil then return FIX[k] end
		local t = p:sub(2)
		if t == "number" then return 0 elseif t == "boolean" then return false elseif t == "string" or t == "ContentId" then return "" elseif t == "Vector3" then return V3() elseif t == "UDim2" then return UDim2.new(0, 0, 0, 0) elseif t == "CFrame" then return CFrame.new() elseif t == "Color3" then return C3(0.64, 0.64, 0.64) end
		local e = t:match("^Enum%.(%w+)")
		if e then for _, it in API.e[e] do break end return Enum[e][next(API.e[e])] end
		return nil
	end
	if M[k] and (i.m[k] or k == "IsA" or k == "GetPropertyChangedSignal" or k == "Destroy" or k == "Clone" or (k == "GetService" and o._c == "DataModel") or k == "FindFirstChildWhichIsA" or k == "BindToClose") then return M[k] end
	if i.m[k] then error("simulador sem o metodo " .. o._c .. ":" .. k, 2) end
	for _, c in o._ch do if c._v.Name == k then return c end end
	error(tostring(k) .. " nao existe em " .. o._c .. " (" .. o._v.Name .. ")", 2)
end
local LIVRE = {}
Im.__newindex = function(o, k, v)
	if k == "_par" or k:sub(1, 1) == "_" then rawset(o, k, v) return end
	if k == "Parent" then poePai(o, v) return end
	local p = o._i.p[k]
	if not p then error("propriedade " .. tostring(k) .. " nao existe em " .. o._c, 2) end
	if p:sub(1, 1) == "r" and not LIVRE.on then error("propriedade so leitura " .. k .. " em " .. o._c, 2) end
	if not tipoOk(p, v) then error("tipo errado em " .. o._c .. "." .. k .. ": esperava " .. p:sub(2) .. ", veio " .. typeof(v), 2) end
	if k == "Position" and o._i.anc.BasePart then o._v.CFrame = (o._v.CFrame - o._v.CFrame.Position) + v return end
	if k == "Size" and o._i.anc.BasePart and (v.X <= 0 or v.Y <= 0 or v.Z <= 0 or v.X > 2048 or v.Y > 2048 or v.Z > 2048) then error("tamanho invalido " .. tostring(v), 2) end
	if k == "CFrame" and o._v.Name == "HumanoidRootPart" and o._par and o._par._c == "Model" then
		local d = v * inv(o._v.CFrame)
		for _, x in desc(o._par, {}) do if x._i.anc.BasePart and x ~= o then x._v.CFrame = d * x._v.CFrame end end
	end
	if k == "Health" and o._c == "Humanoid" then v = math.clamp(v, 0, o.MaxHealth) end
	o._v[k] = v
	if o._s["~" .. k] then o._s["~" .. k]:fire() end
	if k == "Health" and v <= 0 and not o._mor then o._mor = true if o._s.Died then o._s.Died:fire() end end
end
Im.__tostring = function(o) return o._v.Name end
local Instance = { new = function(c, p) if p then error("Instance.new com pai") end return novaI(c) end }
function M.IsA(o, c) if not API.c[c] then error("IsA " .. c) end return o._i.anc[c] == true end
function M.FindFirstChild(o, n, r) if type(n) ~= "string" then error("FindFirstChild com " .. typeof(n), 2) end for _, c in o._ch do if c._v.Name == n then return c end end if r then for _, c in desc(o, {}) do if c._v.Name == n then return c end end end return nil end
function M.FindFirstChildOfClass(o, n) for _, c in o._ch do if c._c == n then return c end end return nil end
function M.ClearAllChildren(o) for _, c in table.clone(o._ch) do M.Destroy(c) end end
function M.GetChildren(o) return table.clone(o._ch) end
function M.GetDescendants(o) return desc(o, {}) end
function M.WaitForChild(o, n, t) local lim = agoraV + (t or 8) while true do local c = M.FindFirstChild(o, n) if c then return c end if agoraV > lim then if not t then error("WaitForChild sem fim: " .. o._v.Name .. "." .. n) end return nil end task.wait() end end
function M.SetAttribute(o, k, v) local t = typeof(v) if not (t == "nil" or t == "number" or t == "string" or t == "boolean" or t == "Vector3" or t == "Color3") then error("atributo invalido " .. t, 2) end o._at[k] = v if o._s and o._s["@" .. k] then o._s["@" .. k]:fire() end end
function M.JSONDecode(_, t) local r = {} for k, v in t:gmatch("\"(%w+)\":(%d+)") do r[k] = tonumber(v) end return r end
function M.GetAttribute(o, k) return o._at[k] end
function M.GetAttributeChangedSignal(o, k) k = "@" .. k if not o._s[k] then o._s[k] = sinal() end return o._s[k] end
function M.Destroy(o) if o._morto then return end poePai(o, nil) o._morto = true for _, c in table.clone(o._ch) do M.Destroy(c) end end
function M.GetPropertyChangedSignal(o, k) if not o._i.p[k] then error("sem prop " .. k) end k = "~" .. k if not o._s[k] then o._s[k] = sinal() end return o._s[k] end
function M.PivotTo(o, c)
	assert(typeof(c) == "CFrame")
	local r = o._v.PrimaryPart or M.FindFirstChild(o, "HumanoidRootPart")
	if r then r.CFrame = c end
end
function M.SetNetworkOwner(o) if not M.noMundo(o) then error("SetNetworkOwner fora do mundo") end end
function M.noMundo(o) local p = o while p do if p._c == "Workspace" then return true end p = p._par end return false end
-- humanoide
function M.MoveTo(o, p) assert(typeof(p) == "Vector3") o._vai = p end
function M.TakeDamage(o, d) assert(d == d, "dano NaN") o.Health = o.Health - d end
function M.SetStateEnabled() end
function M.Emit(o, n) assert(o._c == "ParticleEmitter" and type(n) == "number" and n > 0) end
function M.GetMouseDelta() local d = MOUSE or V2(0, 0) return d end
function M.IsKeyDown(_, k) assert(k.EnumType == "KeyCode") return TECLAB ~= nil and TECLAB[k.Name] == true end
function M.GetServerTimeNow() return agoraV + 5000 end
function M.IsStudio() return ESTUDIO == true end
function M.GetState(o) return o._st or Enum.HumanoidStateType.Running end
function M.ChangeState(o, s) assert(typeof(s) == "EnumItem") o._st = s end
-- terreno
local terr = {}
REG3 = {}
function M.WriteVoxels(_, r, n, ms, os_) assert(n == 4 and #ms == 16 and #os_ == 16 and #ms[1] == r.ny and #ms[1][1] == 16 and ms[16][1][16].EnumType == "Material") for a = 1, 16, 5 do for y = 1, r.ny do for b = 1, 16, 5 do local o = os_[a][y][b] assert(o >= 0 and o <= 1 and typeof(ms[a][y][b]) == "EnumItem") end end end terr.vox = (terr.vox or 0) + 1 if VOX then VOX(r, ms, os_) end end
Region3 = { new = function(a, b) local s = b - a assert(s.X == 64 and s.Z == 64 and s.Y % 4 == 0 and a.X % 4 == 0 and a.Y % 4 == 0) return { a = a, ny = s.Y / 4 } end }
function M.FillBlock(_, c, t, m) assert(typeof(c) == "CFrame" and typeof(t) == "Vector3" and m.EnumType == "Material") terr["b" .. m.Name] = (terr["b" .. m.Name] or 0) + 1 end
function M.FillCylinder(_, c, h, r, m) assert(typeof(c) == "CFrame" and h > 0 and r > 0 and m.EnumType == "Material") terr["c" .. m.Name] = (terr["c" .. m.Name] or 0) + 1 end
function M.FillWedge(_, c, t, m) assert(typeof(c) == "CFrame" and typeof(t) == "Vector3" and m.EnumType == "Material") terr["w" .. m.Name] = (terr["w" .. m.Name] or 0) + 1 end
function M.FillBall(_, c, r, m) assert(typeof(c) == "Vector3" and r > 0 and m.EnumType == "Material") terr["e" .. m.Name] = (terr["e" .. m.Name] or 0) + 1 end
function M.SetMaterialColor(_, m, c) assert(m.EnumType == "Material" and typeof(c) == "Color3") local OK = { Asphalt = 1, Basalt = 1, Brick = 1, Cobblestone = 1, Concrete = 1, CrackedLava = 1, Glacier = 1, Grass = 1, Ground = 1, Ice = 1, LeafyGrass = 1, Limestone = 1, Mud = 1, Pavement = 1, Rock = 1, Salt = 1, Sand = 1, Sandstone = 1, Slate = 1, Snow = 1, WoodPlanks = 1 } assert(OK[m.Name], "terreno sem cor para " .. m.Name) end
function M.Raycast(_, a, b, p) assert(typeof(a) == "Vector3" and typeof(b) == "Vector3" and typeof(p) == "RaycastParams") if CHAOR and a.Y > 0 and a.Y + b.Y < 0 then return { Instance = TERR_, Material = Enum.Material.Grass, Normal = V3(0, 1, 0), Position = V3(a.X, 0, a.Z) } end return nil end
function M.Clone(o) local de = {} local function c(x) local n = novaI(x._c) for k, v in x._v do n._v[k] = v end for k, v in x._at do n._at[k] = v end de[x] = n for _, f in x._ch do poePai(c(f), n) end return n end local r = c(o) for _, n in de do for k, v in n._v do if de[v] then n._v[k] = de[v] end end end return r end
function M.Play(o) o._toca = true
	if o._tw then local t = o._tw task.delay(t.t, function() if not t.o._morto then for k, v in t.p do t.o[k] = v end end end) end end
-- remotos
local LP
local function copia(v, f) f = f or 0 if f > 8 then error("remoto fundo") end
	if type(v) == "table" and typeof(v) == "table" then local r, ns, nn = {}, 0, 0 for k, x in v do if type(k) == "number" then nn += 1 elseif type(k) == "string" then ns += 1 else error("chave invalida em remoto") end r[k] = copia(x, f + 1) end if ns > 0 and nn > 0 then error("remoto com tabela mista") end if nn > 0 and nn ~= #v then error("remoto com buracos") end return r end
	if type(v) == "function" then error("funcao em remoto") end return v end
local function cop(...) local t = { ... } local n = select("#", ...) for i = 1, n do t[i] = copia(t[i]) end return table.unpack(t, 1, n) end
local remN = {}
function M.FireServer(o, ...) remN[o._v.Name] = (remN[o._v.Name] or 0) + 1 local a, n = { cop(...) }, select("#", ...) task.defer(function() o.OnServerEvent:fire(LP, table.unpack(a, 1, n)) end) end
function M.FireClient(o, pl, ...) assert(typeof(pl) == "Instance" and pl._c == "Player") remN[o._v.Name] = (remN[o._v.Name] or 0) + 1 local a, n = { cop(...) }, select("#", ...) if pl == LP then task.defer(function() o.OnClientEvent:fire(table.unpack(a, 1, n)) end) end end
function M.FireAllClients(o, ...) M.FireClient(o, LP, ...) end
function M.InvokeServer(o, ...) task.wait(0.03) return copia((o._v.OnServerInvoke(LP, cop(...)))), select(2, o._v.OnServerInvoke_ and nil or nil) end
M.InvokeServer = function(o, ...) task.wait(0.03) local r = { rawget(o, "_v").OnServerInvoke(LP, cop(...)) } return r[1], r[2] end
API.c.RemoteFunction[2].OnServerInvoke = "wany"
-- serviços
local game = novaI("DataModel")
local workspace = novaI("Workspace") workspace._v.Name = "Workspace"
poePai(workspace, game)
workspace._v.Gravity = 196.2 TERR_ = M.FindFirstChildOfClass(workspace, "Terrain") or novaI("Terrain")
local terrI = novaI("Terrain") poePai(terrI, workspace) workspace._v.Terrain = terrI
local cam = novaI("Camera") poePai(cam, workspace) workspace._v.CurrentCamera = cam
cam._v.CFrame = CFrame.new(0, 10, 20)
local serv = { Workspace = workspace }
local dados = {}
local falhaDS = false
function M.GetService(_, n)
	if serv[n] then return serv[n] end
	if not API.c[n] then error("servico " .. n) end
	local s = novaI(n) poePai(s, game) serv[n] = s
	return s
end
function M.GetDataStore(_, n) return { GetAsync = function(_, k) task.wait(0.05) if falhaDS then error("DS fora") end return dados[k] and copia(dados[k]) end, SetAsync = function(_, k, v) task.wait(0.05) if falhaDS then error("DS fora") end dados[k] = copia(v) end } end
function M.AddItem(_, o, t) assert(typeof(o) == "Instance" and type(t) == "number") task.delay(t, function() if o._c ~= "" then M.Destroy(o) end end) end
function M.GetPlayers(o) local r = {} for _, c in o._ch do if c._c == "Player" then table.insert(r, c) end end return r end
function M.BindToClose(_, f) end
function M.SetCoreGuiEnabled(_, t, v) assert(t.EnumType == "CoreGuiType") end
function M.Create(_, o, ti, p)
	assert(typeof(o) == "Instance" and typeof(ti) == "TweenInfo")
	for k, v in p do local q = o._i.p[k] if not q then error("tween sem prop " .. k .. " em " .. o._c, 2) end if not tipoOk(q, v) then error("tween tipo " .. k, 2) end end
	local t = novaI("Tween") t._tw = { o = o, p = p, t = ti.a[1] or 1 } return t
end
local Run, UIS, Plrs = M.GetService(nil, "RunService"), M.GetService(nil, "UserInputService"), M.GetService(nil, "Players")
M.GetService(nil, "Lighting") M.GetService(nil, "StarterGui") M.GetService(nil, "SoundService")
local RS = M.GetService(nil, "ReplicatedStorage")
UIS._v.MouseEnabled = not TOQUE UIS._v.KeyboardEnabled = not TOQUE UIS._v.TouchEnabled = TOQUE
-- módulos
local MOD, feito = {}, {}
local function require(s) if typeof(s) ~= "Instance" or s._c ~= "ModuleScript" then error("require errado", 2) end local n = s._v.Name if feito[n] == nil then feito[n] = MOD[n](s) end return feito[n] end
local pastaL = novaI("Folder") pastaL.Name = "Legends"
-- resolve posições a partir das juntas
local function resolve(m)
	local L = {}
	for _, d in desc(m, {}) do if d._i.anc.JointInstance then table.insert(L, d) end end
	local r = m._v.PrimaryPart or M.FindFirstChild(m, "HumanoidRootPart")
	local ok = { [r] = true }
	local muda = true
	while muda do muda = false
		for _, j in L do local a, b = j._v.Part0, j._v.Part1
			if ok[a] and not ok[b] then b._v.CFrame = a._v.CFrame * (j._v.C0 or CFrame.new()) * (j._v.Transform or CFrame.new()) * inv(j._v.C1 or CFrame.new()) ok[b] = true muda = true end
		end
	end
	local n = 0
	for _, d in desc(m, {}) do if d._i.anc.BasePart and not ok[d] then n += 1 end end
	return n
end
local function passo(dt)
	agoraV += dt
	rodaFila()
	-- anda os humanoides do servidor
	for _, f in { "Monstros", "Aliados" } do local p = M.FindFirstChild(workspace, f) if p then for _, m in p._ch do
		local h, r = M.FindFirstChildOfClass(m, "Humanoid"), m._v.PrimaryPart
		if h and h._vai and r then local d = (h._vai - r.Position) * V3(1, 0, 1) if d.Magnitude > 0.5 then local s = math.min(d.Magnitude, h.WalkSpeed * dt) local n = r.Position + d.Unit * s r.CFrame = look(n, n + d) r._v.AssemblyLinearVelocity = d.Unit * h.WalkSpeed else r._v.AssemblyLinearVelocity = V3() end end
	end end end
	Run.Stepped:fire(agoraV, dt)
	Run.RenderStepped:fire(dt)
	rodaFila()
end
local function js(v)
	local t = type(v)
	if t == "string" then return '"' .. v:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"' end
	if t == "number" then return string.format("%.5g", v) end
	if t ~= "table" then return tostring(v) end
	if #v > 0 or next(v) == nil then local r = {} for i, x in v do r[i] = js(x) end return "[" .. table.concat(r, ",") .. "]" end
	local r = {} for k, x in v do table.insert(r, js(tostring(k)) .. ":" .. js(x)) end return "{" .. table.concat(r, ",") .. "}"
end
local function pecas(raiz)
	local o = {}
	for _, d in desc(raiz, {}) do if d._i.anc.BasePart and d._c ~= "Terrain" and d.Transparency < 1 then
		local c, s, q = d.CFrame, d.Size, d.Color
		local f = d._c == "WedgePart" and "w" or (d._v.Shape and (d._v.Shape.Name == "Ball" and "S" or d._v.Shape.Name:sub(1, 1)) or "B")
		local ms = M.FindFirstChildOfClass(d, "SpecialMesh")
		if ms then f = ms._v.MeshType.Name == "Head" and "H" or "S" end
		table.insert(o, { f = f, s = { s.X, s.Y, s.Z }, c = { c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8], c[9], c[10], c[11], c[12] }, k = { q.R, q.G, q.B }, m = d._v.Material and d.Material.Name or "Plastic", t = d.Transparency, n = d._v.Name, d = M.FindFirstChildOfClass(d, "Decal") ~= nil })
	end end
	return o
end
