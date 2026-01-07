--// SCRIPT MODDED BY SANCHEz
--// SIMPLE AIMBOT + ESP (RESPAWN SAFE)

---------------------------------------------------
-- SERVIÇOS
---------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

---------------------------------------------------
-- GUI
---------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "SANCHEZ_ULTRA"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

---------------------------------------------------
-- BOTÃO FLUTUANTE
---------------------------------------------------
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.new(0,52,0,52)
openBtn.Position = UDim2.new(0,12,0.5,-26)
openBtn.Text = "🎯"
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 18
openBtn.BackgroundColor3 = Color3.fromRGB(120,0,255)
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.BorderSizePixel = 0
openBtn.ZIndex = 100
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1,0)

local openStroke = Instance.new("UIStroke", openBtn)
openStroke.Thickness = 2

---------------------------------------------------
-- MENU
---------------------------------------------------
local menu = Instance.new("Frame", gui)
menu.Size = UDim2.new(0,260,0,190)
menu.AnchorPoint = Vector2.new(0.5,0.5)
menu.Position = UDim2.new(0.5,0,0.5,0)
menu.BackgroundColor3 = Color3.fromRGB(20,10,35)
menu.Visible = false
menu.BorderSizePixel = 0
menu.Active = true
menu.Draggable = true
menu.ZIndex = 99
Instance.new("UICorner", menu).CornerRadius = UDim.new(0,18)

local stroke = Instance.new("UIStroke", menu)
stroke.Thickness = 2

---------------------------------------------------
-- RGB NEON
---------------------------------------------------
task.spawn(function()
	local h = 0
	while task.wait(0.03) do
		h = (h + 1) % 360
		local c = Color3.fromHSV(h/360,1,1)
		stroke.Color = c
		openStroke.Color = c
	end
end)

---------------------------------------------------
-- TÍTULO
---------------------------------------------------
local title = Instance.new("TextLabel", menu)
title.Size = UDim2.new(1,0,0,34)
title.BackgroundTransparency = 1
title.Text = "SANCHEZ • ULTRA"
title.Font = Enum.Font.GothamBlack
title.TextSize = 15
title.TextColor3 = Color3.fromRGB(230,200,255)

---------------------------------------------------
-- FUNÇÃO BOTÃO
---------------------------------------------------
local function btn(text, y)
	local b = Instance.new("TextButton", menu)
	b.Size = UDim2.new(0.88,0,0,36)
	b.Position = UDim2.new(0.06,0,0,y)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.BackgroundColor3 = Color3.fromRGB(140,80,255)
	b.TextColor3 = Color3.new(1,1,1)
	b.BorderSizePixel = 0
	Instance.new("UICorner", b).CornerRadius = UDim.new(0,14)

	local s = Instance.new("UIStroke", b)
	s.Thickness = 1.5

	return b
end

---------------------------------------------------
-- BOTÕES
---------------------------------------------------
local aimbotBtn = btn("AIMBOT: OFF", 44)
local espBtn    = btn("ESP: OFF", 88)
local closeBtn  = btn("FECHAR", 132)

---------------------------------------------------
-- ABRIR / FECHAR
---------------------------------------------------
openBtn.MouseButton1Click:Connect(function()
	menu.Visible = not menu.Visible
	if menu.Visible then
		menu.Size = UDim2.new(0,0,0,0)
		TweenService:Create(menu,TweenInfo.new(0.3,Enum.EasingStyle.Back),{
			Size = UDim2.new(0,260,0,190)
		}):Play()
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	menu.Visible = false
end)

---------------------------------------------------
-- CONFIG
---------------------------------------------------
local aimbotEnabled = false
local espEnabled = false

local AIM_STRENGTH = 0.99
local FOV_RADIUS = 120

---------------------------------------------------
-- FOV CIRCLE (VISUAL)
---------------------------------------------------
local fovCircle = Drawing.new("Circle")
fovCircle.Radius = FOV_RADIUS
fovCircle.Thickness = 2
fovCircle.NumSides = 64
fovCircle.Filled = false
fovCircle.Color = Color3.fromRGB(180,120,255)
fovCircle.Transparency = 1
fovCircle.Visible = false

-- RGB NO FOV
task.spawn(function()
	local h = 0
	while task.wait(0.03) do
		h = (h + 1) % 360
		fovCircle.Color = Color3.fromHSV(h/360,1,1)
	end
end)

---------------------------------------------------
-- ESP (RESPAWN SAFE)
---------------------------------------------------
local espCache = {}

local function applyESP(char)
	if espCache[char] then return end
	local h = Instance.new("Highlight")
	h.FillColor = Color3.fromRGB(240,230,255)
	h.OutlineColor = Color3.fromRGB(180,120,255)
	h.FillTransparency = 0.35
	h.OutlineTransparency = 0
	h.Parent = char
	espCache[char] = h
end

local function refreshESP()
	for char,hl in pairs(espCache) do
		if not char or not char.Parent then
			if hl then hl:Destroy() end
			espCache[char] = nil
		end
	end
	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			applyESP(p.Character)
		end
	end
end

local function clearESP()
	for _,hl in pairs(espCache) do
		hl:Destroy()
	end
	espCache = {}
end

---------------------------------------------------
-- BOTÕES
---------------------------------------------------
espBtn.MouseButton1Click:Connect(function()
	espEnabled = not espEnabled
	espBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
	if espEnabled then refreshESP() else clearESP() end
end)

aimbotBtn.MouseButton1Click:Connect(function()
	aimbotEnabled = not aimbotEnabled
	aimbotBtn.Text = aimbotEnabled and "AIMBOT: ON" or "AIMBOT: OFF"
end)

---------------------------------------------------
-- RESPAWN SAFE
---------------------------------------------------
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function()
		task.wait(0.5)
		if espEnabled then refreshESP() end
	end)
end)

for _,p in ipairs(Players:GetPlayers()) do
	p.CharacterAdded:Connect(function()
		task.wait(0.5)
		if espEnabled then refreshESP() end
	end)
end

---------------------------------------------------
-- LOOP PRINCIPAL
---------------------------------------------------
RunService.RenderStepped:Connect(function()
	-- FOV UPDATE
	fovCircle.Position = Vector2.new(
		camera.ViewportSize.X / 2,
		camera.ViewportSize.Y / 2
	)
	fovCircle.Visible = aimbotEnabled

	if espEnabled then refreshESP() end
	if not aimbotEnabled then return end

	local center = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)
	local closest, dist = nil, math.huge

	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character and p.Character:FindFirstChild("Head") then
			local head = p.Character.Head
			local pos, onScreen = camera:WorldToViewportPoint(head.Position)
			if onScreen then
				local d = (Vector2.new(pos.X,pos.Y) - center).Magnitude
				if d < dist and d <= FOV_RADIUS then
					dist = d
					closest = head
				end
			end
		end
	end

	if closest then
		local camCF = camera.CFrame
		local aimCF = CFrame.new(camCF.Position, closest.Position)
		camera.CFrame = camCF:Lerp(aimCF, AIM_STRENGTH)
	end
end)