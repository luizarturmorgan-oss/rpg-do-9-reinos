-- Câmera do computador (igual à do site) e a mira travada em qualquer aparelho
local UIS = game:GetService("UserInputService")
local Camera: any = { alvo = nil, giro = 0, alt = -0.28, dist = 16, zoom = false, sens = 1, inverte = false, cena = nil }
local V3 = Vector3.new
local iniciou = false
local par = RaycastParams.new()
par.FilterType = Enum.RaycastFilterType.Exclude
local distA = 16
local naCena = false

function Camera.vivo(m: any): BasePart?
	if not m or not m.Parent or m:GetAttribute("Morto") then
		return nil
	end
	return m:FindFirstChild("HumanoidRootPart")
end
-- alterna a trava no inimigo mais perto do meio da tela
function Camera.trava(r: BasePart, pasta: Instance): boolean
	if Camera.alvo then
		Camera.alvo = nil
		return false
	end
	local cam = workspace.CurrentCamera
	local mel, mp = nil, math.huge
	for _, m in pasta:GetChildren() do
		local q = Camera.vivo(m)
		if q then
			local d = q.Position - r.Position
			if d.Magnitude < 90 then
				local p = d.Magnitude * (2 - math.max(0, d.Unit:Dot(cam.CFrame.LookVector)))
				if p < mp then
					mel, mp = m, p
				end
			end
		end
	end
	Camera.alvo = mel
	return mel ~= nil
end
function Camera.gira(v: number)
	Camera.giro += v
end
function Camera.aproxima(v: number)
	Camera.dist = math.clamp(Camera.dist - v * 2.4, 6, 36)
end
function Camera.passo(dt: number, c: Model?, r: BasePart?, pc: boolean, livre: boolean)
	local cam = workspace.CurrentCamera
	if not cam then
		return
	end
	-- tela inicial e chegada: a cena manda na câmera
	if Camera.cena then
		local cf, fov = Camera.cena(c, r)
		if cf then
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = cf
			cam.Focus = cf * CFrame.new(0, 0, -10)
			cam.FieldOfView = fov or 70
			naCena = true
		end
		if pc or UIS.MouseEnabled then
			UIS.MouseBehavior = Enum.MouseBehavior.Default
			UIS.MouseIconEnabled = true
		end
		return
	elseif naCena then
		naCena = false
		cam.CameraType = Enum.CameraType.Custom
		iniciou = false
	end
	cam.FieldOfView += ((Camera.zoom and 24 or 70) - cam.FieldOfView) * math.min(1, dt * 10)
	local q = Camera.vivo(Camera.alvo)
	if q and r and (q.Position - r.Position).Magnitude > 110 or not q then
		Camera.alvo, q = nil, nil
	end
	if not c or not r or not (pc or q) then
		if cam.CameraType == Enum.CameraType.Scriptable then
			cam.CameraType = Enum.CameraType.Custom
		end
		if pc then
			UIS.MouseBehavior = Enum.MouseBehavior.Default
		end
		return
	end
	if cam.CameraType ~= Enum.CameraType.Scriptable then
		cam.CameraType = Enum.CameraType.Scriptable
		local o = iniciou and cam.CFrame.LookVector or r.CFrame.LookVector
		Camera.giro = math.atan2(-o.X, -o.Z)
		iniciou = true
	end
	if pc then
		-- o ponteiro fica solto quando uma janela está aberta
		UIS.MouseBehavior = livre and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
		UIS.MouseIconEnabled = livre
		if not livre then
			local d = UIS:GetMouseDelta()
			local s = (Camera.zoom and 0.0014 or 0.0036) * Camera.sens
			Camera.giro -= d.X * s
			Camera.alt = math.clamp(Camera.alt - d.Y * s * (Camera.inverte and -1 or 1), -1.35, 0.75)
		end
	end
	local foco = r.Position + V3(0, c:GetAttribute("Montado") and 3.4 or c:GetAttribute("Agacha") and 1 or 2.1, 0)
	if q then
		local d = q.Position - foco
		local quer = math.atan2(-d.X, -d.Z)
		local dif = (quer - Camera.giro + math.pi) % (2 * math.pi) - math.pi
		Camera.giro += dif * math.min(1, dt * 9)
		local a = math.clamp(math.atan2(d.Y, (d * V3(1, 0, 1)).Magnitude) * 0.5 - 0.2, -0.7, 0.4)
		Camera.alt += (a - Camera.alt) * math.min(1, dt * 5)
	end
	local rot = CFrame.fromEulerAnglesYXZ(Camera.alt, Camera.giro, 0)
	local para = rot * V3(1.2, 0, Camera.dist)
	local ig = { c }
	for _, n in { "Monstros", "Moradores", "Efeitos", "Aliados", "Coisas" } do
		local f = workspace:FindFirstChild(n)
		if f then
			table.insert(ig, f)
		end
	end
	par.FilterDescendantsInstances = ig
	local bate = workspace:Raycast(foco, para, par)
	local quer = bate and math.max(2.5, bate.Distance - 0.7) or para.Magnitude
	-- encosta na parede na hora e volta devagar
	distA = quer < distA and quer or distA + (quer - distA) * math.min(1, dt * 6)
	cam.CFrame = rot + (foco + para.Unit * distA)
	cam.Focus = CFrame.new(foco)
end
return Camera
