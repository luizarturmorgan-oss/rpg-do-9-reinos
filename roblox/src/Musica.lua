-- As mesmas músicas do site: calmas no passeio, pesadas quando a luta começa.
-- Os números de cada música chegam do servidor (atributo "Musicas"); sem eles, fica em silêncio.
local Http = game:GetService("HttpService")
local TS = game:GetService("TweenService")
local SS = game:GetService("SoundService")
local Dados = require(script.Parent.Dados)
local Mapa = require(script.Parent.Mapa)
local Musica: any = { volume = 0.7, luta = 0 }
local ID: any = {}
local LUTA = { aco = true, furia = true, chefe = true }
local atual: Sound? = nil
local nome, modo, vezes, prox = "", "", 0, 0
local ultLuta = ""
local V3 = Vector3.new

-- só entra na lista o que já foi enviado para o Roblox
function Musica.recebe(t: any)
	local ok, v = pcall(function()
		return Http:JSONDecode(t)
	end)
	ID = {}
	if ok and type(v) == "table" then
		for k, n in v do
			if type(k) == "string" and type(n) == "number" and n > 0 then
				ID[k] = n
			end
		end
	end
end
function Musica.tem(): boolean
	return next(ID) ~= nil
end
local function alvo(): number
	return Musica.volume * Musica.volume * (LUTA[nome] and 0.75 or 0.95)
end
local function para(t: number)
	local s = atual
	atual, nome = nil, ""
	if s then
		TS:Create(s, TweenInfo.new(t), { Volume = 0 }):Play()
		task.delay(t + 0.1, s.Destroy, s)
	end
end
local function toca(n: string, t: number)
	para(t * 0.6)
	nome = n
	local s = Instance.new("Sound")
	s.Name = "Musica"
	s.SoundId = "rbxassetid://" .. string.format("%d", ID[n])
	s.Looped = LUTA[n] == true
	s.Volume = 0
	s.Parent = SS
	atual = s
	s.Ended:Connect(function()
		if atual == s then
			vezes += 1
			prox = os.clock() + 8 + math.random() * 14
			para(0)
		end
	end)
	s:Play()
	TS:Create(s, TweenInfo.new(t), { Volume = alvo() }):Play()
end
function Musica.poeVolume(v: number)
	Musica.volume = v
	local s = atual
	if s then
		s.Volume = alvo()
	end
end
-- a mesma escolha do site: cada reino e cada hora do dia têm as suas
local function calmas(reino: number, sala: boolean, titulo: boolean, pos: Vector3?): { string }
	if titulo then
		return { "manha" }
	end
	if pos and not sala then
		if reino == 8 and (pos - Mapa.ponto(8, Mapa.VILAN)).Magnitude < 75 then
			return { "vila" }
		elseif reino == 3 and (pos - Mapa.ponto(3, Mapa.VALE)).Magnitude < 58 then
			return { "vale" }
		elseif reino == 4 and (pos - Mapa.ponto(4, Mapa.FORJA)).Magnitude < 52 then
			return { "forja" }
		end
	end
	local h = game:GetService("Lighting").ClockTime
	if sala or reino == 7 or reino == 8 then
		return { "sombra", "vagalumes" }
	elseif reino == 9 then
		return { "neblina", "vagalumes" }
	elseif reino == 5 then
		return { "neblina", "manha", "estrada" }
	elseif reino == 6 then
		return { "sombra", "estrada" }
	end
	return (h < 5.5 or h >= 18.5) and { "vagalumes", "neblina" } or { "manha", "estrada", "neblina" }
end
local function tem(L: { string }): { string }
	local o = {}
	for _, n in L do
		if ID[n] then
			table.insert(o, n)
		end
	end
	return o
end
local perto = 0
-- chamado algumas vezes por segundo. fMon: pasta dos monstros
function Musica.passo(dt: number, q: any)
	if not Musica.tem() then
		return
	end
	local ag = os.clock()
	local pos = q.pos
	perto -= dt
	if pos and perto <= 0 then
		perto = 0.5
		for _, m in q.fMon:GetChildren() do
			local r = not m:GetAttribute("Morto") and m:FindFirstChild("HumanoidRootPart") :: BasePart?
			if r and (r.Position - pos).Magnitude < (m:GetAttribute("Chefe") and 90 or 32) then
				Musica.luta = math.max(Musica.luta, 3)
				break
			end
		end
	end
	Musica.luta = math.max(0, Musica.luta - dt)
	local novo = q.titulo and "titulo" or Musica.luta > 0 and (q.chefe and "chefe" or "luta") or "calma"
	if novo ~= modo then
		local era = modo
		modo = novo
		vezes = 0
		if novo == "chefe" or novo == "luta" then
			local L = tem(novo == "chefe" and { "chefe" } or { "aco", "furia" })
			if #L > 1 then
				local i = table.find(L, ultLuta)
				if i then
					table.remove(L, i)
				end
			end
			if L[1] then
				ultLuta = L[math.random(#L)]
				toca(ultLuta, 0.35)
			end
			return
		end
		para(1.6)
		prox = ag + ((era == "luta" or era == "chefe") and 4.5 or 1)
	end
	if (modo == "calma" or modo == "titulo") and not atual and ag > prox then
		local L = tem(calmas(q.reino, q.sala, q.titulo, pos))
		if #L > 1 and Musica.ultima then
			local i = table.find(L, Musica.ultima)
			if i then
				table.remove(L, i)
			end
		end
		if L[1] then
			Musica.ultima = L[math.random(#L)]
			toca(Musica.ultima, 2)
		else
			prox = ag + 5
		end
	end
end
function Musica.agora(): (string, string)
	return nome, modo
end
return Musica
