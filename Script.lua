--[[
	Water Hub ShiftLock Edition v6.0 (ShiftLock + ESP + Custom AutoJump + ClickTP + HitboxExpander + Spin + Time/Weather + Waypoints + Adjustable Brightness + Freecam + Enhanced Shaders)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- Oyunun ve LocalPlayer'ın tam yüklenmesini bekle
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local player = Players.LocalPlayer
while not player do
	task.wait(0.1)
	player = Players.LocalPlayer
end

local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then
	warn("PlayerGui bulunamadı!")
	return
end

-- Eski arayüzü temizle
if playerGui:FindFirstChild("WaterHubShiftLockGui") then
	playerGui.WaterHubShiftLockGui:Destroy()
end

-- Anti-AFK Sistemi
local vu = game:GetService("VirtualUser")
player.Idled:Connect(function()
	vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
	task.wait(1)
	vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

-- Orijinal Lighting Değerlerini Kaydet
local origBrightness = Lighting.Brightness
local origAmbient = Lighting.Ambient
local origOutdoorAmbient = Lighting.OutdoorAmbient
local origShadows = Lighting.GlobalShadows
local origDiff = Lighting.EnvironmentDiffuseScale
local origSpec = Lighting.EnvironmentSpecularScale
local origShadowSoftness = Lighting.ShadowSoftness
local origExposure = Lighting.ExposureCompensation
local origClockTime = Lighting.ClockTime
local origGravity = workspace.Gravity

-- Waypoint Deposu
local waypoints = {}

-- Ana ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WaterHubShiftLockGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Ana Menü (Hub) Kutusu
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 580, 0, 440)
mainFrame.Position = UDim2.new(0.5, -290, 0.5, -220)
mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)

local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Color3.fromRGB(80, 80, 120)
uiStroke.Thickness = 2
uiStroke.Parent = mainFrame

-- Başlık
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Water Hub ShiftLock Edition (v6.0)"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 13
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

-- Rengarenk Başlık Efekti
task.spawn(function()
	while true do
		for i = 0, 1, 0.005 do
			titleLabel.TextColor3 = Color3.fromHSV(i, 1, 1)
			task.wait(0.05)
		end
	end
end)

-- SOL SÜTUN
local leftScroll = Instance.new("ScrollingFrame")
leftScroll.Size = UDim2.new(0.48, 0, 1, -50)
leftScroll.Position = UDim2.new(0, 10, 0, 45)
leftScroll.BackgroundTransparency = 1
leftScroll.CanvasSize = UDim2.new(0, 0, 0, 910)
leftScroll.ScrollBarThickness = 5
leftScroll.Parent = mainFrame

local leftList = Instance.new("UIListLayout")
leftList.SortOrder = Enum.SortOrder.LayoutOrder
leftList.Padding = UDim.new(0, 8)
leftList.Parent = leftScroll

-- SAĞ SÜTUN
local rightScroll = Instance.new("ScrollingFrame")
rightScroll.Size = UDim2.new(0.48, 0, 1, -50)
rightScroll.Position = UDim2.new(0.51, 0, 0, 45)
rightScroll.BackgroundTransparency = 1
rightScroll.CanvasSize = UDim2.new(0, 0, 0, 1250)
rightScroll.ScrollBarThickness = 5
rightScroll.Parent = mainFrame

local rightList = Instance.new("UIListLayout")
rightList.SortOrder = Enum.SortOrder.LayoutOrder
rightList.Padding = UDim.new(0, 8)
rightList.Parent = rightScroll

local function createLeftButton(text, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -5, 0, 35)
	btn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 11
	btn.Font = Enum.Font.GothamMedium
	btn.LayoutOrder = order
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	btn.Parent = leftScroll
	return btn
end

local toggleShowBtn = createLeftButton("Shiftlock Butonu: Kapalı", 1)
local speedBtn = createLeftButton("Hızlı Koş (Speed): Kapalı", 2)
local jumpBtn = createLeftButton("Süper Zıplama: Kapalı", 3)
local infJumpBtn = createLeftButton("Sınırsız Zıplama: Kapalı", 4)
local noclipBtn = createLeftButton("Noclip (Duvarlardan Geç): Kapalı", 5)
local freecamBtn = createLeftButton("Freecam (Serbest Kamera): Kapalı", 6)
local spinBtn = createLeftButton("Dönme (Spin): Kapalı", 7)
local espBtn = createLeftButton("ESP (Oyuncu Görme): Kapalı", 8)
local autoJumpBtn = createLeftButton("Otomatik Zıplama (Auto-Jump): Kapalı", 9)
local clickTpBtn = createLeftButton("Click TP (Ctrl + Tıkla Işınlan): Kapalı", 10)
local hitboxBtn = createLeftButton("Hitbox Expander (Kafaları Büyüt): Kapalı", 11)
local fpsBoostBtn = createLeftButton("FPS Boost (Aktif Et)", 12)
local shadersToggleBtn = createLeftButton("Shaders (Ultra Grafik): Kapalı", 13)
local brightToggleBtn = createLeftButton("Full Bright: Kapalı", 14)
local darkToggleBtn = createLeftButton("Karanlık Mod: Kapalı", 15)
local rejoinBtn = createLeftButton("Sunucuya Yeniden Gir (Rejoin)", 16)
local serverHopBtn = createLeftButton("Farklı Sunucuya Geç (Server Hop)", 17)

-- --- SAĞ SÜTUN AYARLARI ---

-- Spin Hız Ayarı
local spinSpeedTitle = Instance.new("TextLabel")
spinSpeedTitle.Size = UDim2.new(1, -5, 0, 22)
spinSpeedTitle.BackgroundTransparency = 1
spinSpeedTitle.Text = "--- Dönme (Spin) Hızı ---"
spinSpeedTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
spinSpeedTitle.TextSize = 11
spinSpeedTitle.Font = Enum.Font.GothamBold
spinSpeedTitle.LayoutOrder = 1
spinSpeedTitle.Parent = rightScroll

local spinSpeedContainer = Instance.new("Frame")
spinSpeedContainer.Size = UDim2.new(1, -5, 0, 32)
spinSpeedContainer.BackgroundTransparency = 1
spinSpeedContainer.LayoutOrder = 2
spinSpeedContainer.Parent = rightScroll

local spinSpeedInput = Instance.new("TextBox")
spinSpeedInput.Size = UDim2.new(0.68, 0, 1, 0)
spinSpeedInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
spinSpeedInput.Text = "50"
spinSpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
spinSpeedInput.TextSize = 11
spinSpeedInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", spinSpeedInput).CornerRadius = UDim.new(0, 6)
spinSpeedInput.Parent = spinSpeedContainer

local applySpinSpeedBtn = Instance.new("TextButton")
applySpinSpeedBtn.Size = UDim2.new(0.3, 0, 1, 0)
applySpinSpeedBtn.Position = UDim2.new(0.7, 0, 0, 0)
applySpinSpeedBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
applySpinSpeedBtn.Text = "Ayarla"
applySpinSpeedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applySpinSpeedBtn.TextSize = 11
applySpinSpeedBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applySpinSpeedBtn).CornerRadius = UDim.new(0, 6)
applySpinSpeedBtn.Parent = spinSpeedContainer

-- Zaman Kontrolü
local timeTitle = Instance.new("TextLabel")
timeTitle.Size = UDim2.new(1, -5, 0, 22)
timeTitle.BackgroundTransparency = 1
timeTitle.Text = "--- Zaman (ClockTime) Kontrolü ---"
timeTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
timeTitle.TextSize = 11
timeTitle.Font = Enum.Font.GothamBold
timeTitle.LayoutOrder = 3
timeTitle.Parent = rightScroll

local timeContainer = Instance.new("Frame")
timeContainer.Size = UDim2.new(1, -5, 0, 32)
timeContainer.BackgroundTransparency = 1
timeContainer.LayoutOrder = 4
timeContainer.Parent = rightScroll

local timeInput = Instance.new("TextBox")
timeInput.Size = UDim2.new(0.68, 0, 1, 0)
timeInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
timeInput.Text = "14"
timeInput.TextColor3 = Color3.fromRGB(255, 255, 255)
timeInput.TextSize = 11
timeInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", timeInput).CornerRadius = UDim.new(0, 6)
timeInput.Parent = timeContainer

local applyTimeBtn = Instance.new("TextButton")
applyTimeBtn.Size = UDim2.new(0.3, 0, 1, 0)
applyTimeBtn.Position = UDim2.new(0.7, 0, 0, 0)
applyTimeBtn.BackgroundColor3 = Color3.fromRGB(200, 120, 0)
applyTimeBtn.Text = "Sabitle"
applyTimeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyTimeBtn.TextSize = 11
applyTimeBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyTimeBtn).CornerRadius = UDim.new(0, 6)
applyTimeBtn.Parent = timeContainer

-- Auto-Jump Güç Ayarı
local autoJumpPowerTitle = Instance.new("TextLabel")
autoJumpPowerTitle.Size = UDim2.new(1, -5, 0, 22)
autoJumpPowerTitle.BackgroundTransparency = 1
autoJumpPowerTitle.Text = "--- Auto-Jump Zıplama Gücü ---"
autoJumpPowerTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
autoJumpPowerTitle.TextSize = 11
autoJumpPowerTitle.Font = Enum.Font.GothamBold
autoJumpPowerTitle.LayoutOrder = 5
autoJumpPowerTitle.Parent = rightScroll

local autoJumpPowerContainer = Instance.new("Frame")
autoJumpPowerContainer.Size = UDim2.new(1, -5, 0, 32)
autoJumpPowerContainer.BackgroundTransparency = 1
autoJumpPowerContainer.LayoutOrder = 6
autoJumpPowerContainer.Parent = rightScroll

local autoJumpPowerInput = Instance.new("TextBox")
autoJumpPowerInput.Size = UDim2.new(1, 0, 1, 0)
autoJumpPowerInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
autoJumpPowerInput.Text = "100"
autoJumpPowerInput.TextColor3 = Color3.fromRGB(255, 255, 255)
autoJumpPowerInput.TextSize = 11
autoJumpPowerInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", autoJumpPowerInput).CornerRadius = UDim.new(0, 6)
autoJumpPowerInput.Parent = autoJumpPowerContainer

-- Full Bright Parlaklık Ayarı
local fbPowerTitle = Instance.new("TextLabel")
fbPowerTitle.Size = UDim2.new(1, -5, 0, 22)
fbPowerTitle.BackgroundTransparency = 1
fbPowerTitle.Text = "--- Full Bright Parlaklık ---"
fbPowerTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
fbPowerTitle.TextSize = 11
fbPowerTitle.Font = Enum.Font.GothamBold
fbPowerTitle.LayoutOrder = 7
fbPowerTitle.Parent = rightScroll

local fbInputContainer = Instance.new("Frame")
fbInputContainer.Size = UDim2.new(1, -5, 0, 32)
fbInputContainer.BackgroundTransparency = 1
fbInputContainer.LayoutOrder = 8
fbInputContainer.Parent = rightScroll

local fbInput = Instance.new("TextBox")
fbInput.Size = UDim2.new(1, 0, 1, 0)
fbInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
fbInput.Text = "5"
fbInput.TextColor3 = Color3.fromRGB(255, 255, 255)
fbInput.TextSize = 11
fbInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", fbInput).CornerRadius = UDim.new(0, 6)
fbInput.Parent = fbInputContainer

-- Karanlık Mod Parlaklık Ayarı
local dmPowerTitle = Instance.new("TextLabel")
dmPowerTitle.Size = UDim2.new(1, -5, 0, 22)
dmPowerTitle.BackgroundTransparency = 1
dmPowerTitle.Text = "--- Karanlık Mod Parlaklık ---"
dmPowerTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
dmPowerTitle.TextSize = 11
dmPowerTitle.Font = Enum.Font.GothamBold
dmPowerTitle.LayoutOrder = 9
dmPowerTitle.Parent = rightScroll

local dmInputContainer = Instance.new("Frame")
dmInputContainer.Size = UDim2.new(1, -5, 0, 32)
dmInputContainer.BackgroundTransparency = 1
dmInputContainer.LayoutOrder = 10
dmInputContainer.Parent = rightScroll

local dmInput = Instance.new("TextBox")
dmInput.Size = UDim2.new(1, 0, 1, 0)
dmInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
dmInput.Text = "0"
dmInput.TextColor3 = Color3.fromRGB(255, 255, 255)
dmInput.TextSize = 11
dmInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", dmInput).CornerRadius = UDim.new(0, 6)
dmInput.Parent = dmInputContainer

-- Boyut Ayarları
local sizeTitle = Instance.new("TextLabel")
sizeTitle.Size = UDim2.new(1, -5, 0, 22)
sizeTitle.BackgroundTransparency = 1
sizeTitle.Text = "--- Arayüz Boyut Ayarı ---"
sizeTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
sizeTitle.TextSize = 11
sizeTitle.Font = Enum.Font.GothamBold
sizeTitle.LayoutOrder = 11
sizeTitle.Parent = rightScroll

local widthContainer = Instance.new("Frame")
widthContainer.Size = UDim2.new(1, -5, 0, 32)
widthContainer.BackgroundTransparency = 1
widthContainer.LayoutOrder = 12
widthContainer.Parent = rightScroll

local widthLabel = Instance.new("TextLabel")
widthLabel.Size = UDim2.new(0.5, 0, 1, 0)
widthLabel.BackgroundTransparency = 1
widthLabel.Text = "Genişlik:"
widthLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
widthLabel.TextSize = 11
widthLabel.Font = Enum.Font.GothamMedium
widthLabel.TextXAlignment = Enum.TextXAlignment.Left
widthLabel.Parent = widthContainer

local widthInput = Instance.new("TextBox")
widthInput.Size = UDim2.new(0.48, 0, 1, 0)
widthInput.Position = UDim2.new(0.52, 0, 0, 0)
widthInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
widthInput.Text = "580"
widthInput.TextColor3 = Color3.fromRGB(255, 255, 255)
widthInput.TextSize = 11
widthInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", widthInput).CornerRadius = UDim.new(0, 6)
widthInput.Parent = widthContainer

local heightContainer = Instance.new("Frame")
heightContainer.Size = UDim2.new(1, -5, 0, 32)
heightContainer.BackgroundTransparency = 1
heightContainer.LayoutOrder = 13
heightContainer.Parent = rightScroll

local heightLabel = Instance.new("TextLabel")
heightLabel.Size = UDim2.new(0.5, 0, 1, 0)
heightLabel.BackgroundTransparency = 1
heightLabel.Text = "Yükseklik:"
heightLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
heightLabel.TextSize = 11
heightLabel.Font = Enum.Font.GothamMedium
heightLabel.TextXAlignment = Enum.TextXAlignment.Left
heightLabel.Parent = heightContainer

local heightInput = Instance.new("TextBox")
heightInput.Size = UDim2.new(0.48, 0, 1, 0)
heightInput.Position = UDim2.new(0.52, 0, 0, 0)
heightInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
heightInput.Text = "440"
heightInput.TextColor3 = Color3.fromRGB(255, 255, 255)
heightInput.TextSize = 11
heightInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", heightInput).CornerRadius = UDim.new(0, 6)
heightInput.Parent = heightContainer

local applySizeBtn = Instance.new("TextButton")
applySizeBtn.Size = UDim2.new(1, -5, 0, 32)
applySizeBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
applySizeBtn.Text = "Boyutu Uygula"
applySizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applySizeBtn.TextSize = 11
applySizeBtn.Font = Enum.Font.GothamBold
applySizeBtn.LayoutOrder = 14
Instance.new("UICorner", applySizeBtn).CornerRadius = UDim.new(0, 6)
applySizeBtn.Parent = rightScroll

applySizeBtn.MouseButton1Click:Connect(function()
	local w = tonumber(widthInput.Text)
	local h = tonumber(heightInput.Text)
	if w and h then
		mainFrame.Size = UDim2.new(0, math.clamp(w, 350, 1000), 0, math.clamp(h, 200, 700))
	end
end)

-- FOV Ayarı
local fovTitle = Instance.new("TextLabel")
fovTitle.Size = UDim2.new(1, -5, 0, 22)
fovTitle.BackgroundTransparency = 1
fovTitle.Text = "--- Görüş Açısı (FOV) ---"
fovTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
fovTitle.TextSize = 11
fovTitle.Font = Enum.Font.GothamBold
fovTitle.LayoutOrder = 15
fovTitle.Parent = rightScroll

local fovContainer = Instance.new("Frame")
fovContainer.Size = UDim2.new(1, -5, 0, 32)
fovContainer.BackgroundTransparency = 1
fovContainer.LayoutOrder = 16
fovContainer.Parent = rightScroll

local fovInput = Instance.new("TextBox")
fovInput.Size = UDim2.new(0.68, 0, 1, 0)
fovInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
fovInput.Text = "70"
fovInput.TextColor3 = Color3.fromRGB(255, 255, 255)
fovInput.TextSize = 11
fovInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", fovInput).CornerRadius = UDim.new(0, 6)
fovInput.Parent = fovContainer

local applyFovBtn = Instance.new("TextButton")
applyFovBtn.Size = UDim2.new(0.3, 0, 1, 0)
applyFovBtn.Position = UDim2.new(0.7, 0, 0, 0)
applyFovBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
applyFovBtn.Text = "Uygula"
applyFovBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyFovBtn.TextSize = 11
applyFovBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyFovBtn).CornerRadius = UDim.new(0, 6)
applyFovBtn.Parent = fovContainer

applyFovBtn.MouseButton1Click:Connect(function()
	local fovVal = tonumber(fovInput.Text)
	if fovVal then
		workspace.CurrentCamera.FieldOfView = math.clamp(fovVal, 20, 120)
	end
end)

-- Yerçekimi Menüsü Butonu
local openGravityMenuBtn = Instance.new("TextButton")
openGravityMenuBtn.Size = UDim2.new(1, -5, 0, 35)
openGravityMenuBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 150)
openGravityMenuBtn.Text = "Gezegen & Yerçekimi Menüsü"
openGravityMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openGravityMenuBtn.TextSize = 11
openGravityMenuBtn.Font = Enum.Font.GothamBold
openGravityMenuBtn.LayoutOrder = 17
Instance.new("UICorner", openGravityMenuBtn).CornerRadius = UDim.new(0, 6)
openGravityMenuBtn.Parent = rightScroll

-- WAYPOINT (NOKTA KAYDETME) SİSTEMİ
local wpTitle = Instance.new("TextLabel")
wpTitle.Size = UDim2.new(1, -5, 0, 22)
wpTitle.BackgroundTransparency = 1
wpTitle.Text = "--- Waypoint (Nokta Kaydet) ---"
wpTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
wpTitle.TextSize = 11
wpTitle.Font = Enum.Font.GothamBold
wpTitle.LayoutOrder = 18
wpTitle.Parent = rightScroll

local wpInputContainer = Instance.new("Frame")
wpInputContainer.Size = UDim2.new(1, -5, 0, 32)
wpInputContainer.BackgroundTransparency = 1
wpInputContainer.LayoutOrder = 19
wpInputContainer.Parent = rightScroll

local wpInput = Instance.new("TextBox")
wpInput.Size = UDim2.new(0.68, 0, 1, 0)
wpInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
wpInput.PlaceholderText = "Nokta Adı Girin..."
wpInput.Text = ""
wpInput.TextColor3 = Color3.fromRGB(255, 255, 255)
wpInput.TextSize = 11
wpInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", wpInput).CornerRadius = UDim.new(0, 6)
wpInput.Parent = wpInputContainer

local addWpBtn = Instance.new("TextButton")
addWpBtn.Size = UDim2.new(0.3, 0, 1, 0)
addWpBtn.Position = UDim2.new(0.7, 0, 0, 0)
addWpBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
addWpBtn.Text = "Kaydet"
addWpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
addWpBtn.TextSize = 11
addWpBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", addWpBtn).CornerRadius = UDim.new(0, 6)
addWpBtn.Parent = wpInputContainer

local wpListContainer = Instance.new("Frame")
wpListContainer.Size = UDim2.new(1, -5, 0, 120)
wpListContainer.BackgroundTransparency = 1
wpListContainer.LayoutOrder = 20
wpListContainer.Parent = rightScroll

local wpListLayout = Instance.new("UIListLayout")
wpListLayout.Padding = UDim.new(0, 5)
wpListLayout.Parent = wpListContainer

local function updateWaypointList()
	for _, child in pairs(wpListContainer:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	for name, cf in pairs(waypoints) do
		local itemFrame = Instance.new("Frame")
		itemFrame.Size = UDim2.new(1, 0, 0, 30)
		itemFrame.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
		Instance.new("UICorner", itemFrame).CornerRadius = UDim.new(0, 6)
		itemFrame.Parent = wpListContainer

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(0.5, 0, 1, 0)
		nameLbl.Position = UDim2.new(0, 8, 0, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = name
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.TextSize = 11
		nameLbl.Font = Enum.Font.GothamMedium
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Parent = itemFrame

		local tpBtn = Instance.new("TextButton")
		tpBtn.Size = UDim2.new(0.22, 0, 0.8, 0)
		tpBtn.Position = UDim2.new(0.52, 0, 0.1, 0)
		tpBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
		tpBtn.Text = "Işınlan"
		tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		tpBtn.TextSize = 10
		tpBtn.Font = Enum.Font.GothamBold
		Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 4)
		tpBtn.Parent = itemFrame

		tpBtn.MouseButton1Click:Connect(function()
			local char = player.Character
			if char and char:FindFirstChild("HumanoidRootPart") then
				char.HumanoidRootPart.CFrame = cf + Vector3.new(0, 3, 0)
			end
		end)

		local delBtn = Instance.new("TextButton")
		delBtn.Size = UDim2.new(0.22, 0, 0.8, 0)
		delBtn.Position = UDim2.new(0.76, 0, 0.1, 0)
		delBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
		delBtn.Text = "Sil"
		delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		delBtn.TextSize = 10
		delBtn.Font = Enum.Font.GothamBold
		Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 4)
		delBtn.Parent = itemFrame

		delBtn.MouseButton1Click:Connect(function()
			waypoints[name] = nil
			updateWaypointList()
		end)
	end
end

addWpBtn.MouseButton1Click:Connect(function()
	local name = wpInput.Text
	if name and name ~= "" then
		local char = player.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			waypoints[name] = char.HumanoidRootPart.CFrame
			wpInput.Text = ""
			updateWaypointList()
		end
	end
end)

-- Teleport Listesi Başlığı
local tpTitle = Instance.new("TextLabel")
tpTitle.Size = UDim2.new(1, -5, 0, 25)
tpTitle.BackgroundTransparency = 1
tpTitle.Text = "--- Oyuncu Teleport Listesi ---"
tpTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
tpTitle.TextSize = 11
tpTitle.Font = Enum.Font.GothamBold
tpTitle.LayoutOrder = 21
tpTitle.Parent = rightScroll

local tpContainer = Instance.new("Frame")
tpContainer.Size = UDim2.new(1, -5, 0, 130)
tpContainer.BackgroundTransparency = 1
tpContainer.LayoutOrder = 22
tpContainer.Parent = rightScroll

local tpListLayout = Instance.new("UIListLayout")
tpListLayout.Padding = UDim.new(0, 5)
tpListLayout.Parent = tpContainer

-- --- AÇILIR YERÇEKİMİ & GEZEGEN PANELİ ---
local gravityFrame = Instance.new("Frame")
gravityFrame.Name = "GravityFrame"
gravityFrame.Size = UDim2.new(0, 260, 0, 360)
gravityFrame.Position = UDim2.new(0.5, -130, 0.5, -180)
gravityFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
gravityFrame.BorderSizePixel = 0
gravityFrame.Visible = false
gravityFrame.Active = true
gravityFrame.Draggable = true
gravityFrame.Parent = screenGui

Instance.new("UICorner", gravityFrame).CornerRadius = UDim.new(0, 10)
local gravFrameStroke = Instance.new("UIStroke")
gravFrameStroke.Color = Color3.fromRGB(150, 50, 150)
gravFrameStroke.Thickness = 2
gravFrameStroke.Parent = gravityFrame

local gravTitle = Instance.new("TextLabel")
gravTitle.Size = UDim2.new(1, 0, 0, 35)
gravTitle.BackgroundTransparency = 1
gravTitle.Text = "Gezegen & Yerçekimi Ayarları"
gravTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
gravTitle.TextSize = 12
gravTitle.Font = Enum.Font.GothamBold
gravTitle.Parent = gravityFrame

local gravMainList = Instance.new("UIListLayout")
gravMainList.HorizontalAlignment = Enum.HorizontalAlignment.Center
gravMainList.SortOrder = Enum.SortOrder.LayoutOrder
gravMainList.Padding = UDim.new(0, 8)
gravMainList.Parent = gravityFrame

local gravInputContainer = Instance.new("Frame")
gravInputContainer.Size = UDim2.new(1, -20, 0, 32)
gravInputContainer.BackgroundTransparency = 1
gravInputContainer.LayoutOrder = 1
gravInputContainer.Parent = gravityFrame

local gravInput = Instance.new("TextBox")
gravInput.Size = UDim2.new(0.68, 0, 1, 0)
gravInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
gravInput.Text = "196.2"
gravInput.TextColor3 = Color3.fromRGB(255, 255, 255)
gravInput.TextSize = 11
gravInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", gravInput).CornerRadius = UDim.new(0, 6)
gravInput.Parent = gravInputContainer

local applyGravBtn = Instance.new("TextButton")
applyGravBtn.Size = UDim2.new(0.3, 0, 1, 0)
applyGravBtn.Position = UDim2.new(0.7, 0, 0, 0)
applyGravBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 150)
applyGravBtn.Text = "Uygula"
applyGravBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyGravBtn.TextSize = 11
applyGravBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyGravBtn).CornerRadius = UDim.new(0, 6)
applyGravBtn.Parent = gravInputContainer

applyGravBtn.MouseButton1Click:Connect(function()
	local gVal = tonumber(gravInput.Text)
	if gVal then
		workspace.Gravity = math.clamp(gVal, 0, 2000)
	end
end)

local planetScroll = Instance.new("ScrollingFrame")
planetScroll.Size = UDim2.new(1, -20, 0, 225)
planetScroll.BackgroundTransparency = 1
planetScroll.CanvasSize = UDim2.new(0, 0, 0, 380)
planetScroll.ScrollBarThickness = 4
planetScroll.LayoutOrder = 2
planetScroll.Parent = gravityFrame

local planetListLayout = Instance.new("UIListLayout")
planetListLayout.SortOrder = Enum.SortOrder.LayoutOrder
planetListLayout.Padding = UDim.new(0, 5)
planetListLayout.Parent = planetScroll

local function createPlanetButton(name, val, order)
	local pBtn = Instance.new("TextButton")
	pBtn.Size = UDim2.new(1, -5, 0, 28)
	pBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	pBtn.Text = name
	pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	pBtn.TextSize = 11
	pBtn.Font = Enum.Font.GothamMedium
	pBtn.LayoutOrder = order
	Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 5)
	pBtn.Parent = planetScroll

	pBtn.MouseButton1Click:Connect(function()
		workspace.Gravity = val
		gravInput.Text = tostring(val)
	end)
end

createPlanetButton("Dünya (Normal: 196.2)", 196.2, 1)
createPlanetButton("Ay (Moon: 32.4)", 32.4, 2)
createPlanetButton("Merkür (Mercury: 74.2)", 74.2, 3)
createPlanetButton("Venüs (Venus: 177.4)", 177.4, 4)
createPlanetButton("Mars (74.4)", 74.4, 5)
createPlanetButton("Jüpiter (Jupiter: 495.8)", 495.8, 6)
createPlanetButton("Satürn (Saturn: 208.8)", 208.8, 7)
createPlanetButton("Uranüs (Uranus: 173.8)", 173.8, 8)
createPlanetButton("Neptün (Neptune: 223.0)", 223.0, 9)
createPlanetButton("Plüton (Pluto: 12.4)", 12.4, 10)
createPlanetButton("Titan (Satürn'ün Ayı: 27.0)", 27.0, 11)
createPlanetButton("Ganymede (Jüpiter'in Ayı: 28.5)", 28.5, 12)

local closeGravityMenuBtn = Instance.new("TextButton")
closeGravityMenuBtn.Size = UDim2.new(1, -20, 0, 30)
closeGravityMenuBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeGravityMenuBtn.Text = "Paneli Kapat"
closeGravityMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeGravityMenuBtn.TextSize = 11
closeGravityMenuBtn.Font = Enum.Font.GothamBold
closeGravityMenuBtn.LayoutOrder = 3
Instance.new("UICorner", closeGravityMenuBtn).CornerRadius = UDim.new(0, 6)
closeGravityMenuBtn.Parent = gravityFrame

openGravityMenuBtn.MouseButton1Click:Connect(function()
	gravityFrame.Visible = not gravityFrame.Visible
	openGravityMenuBtn.Text = gravityFrame.Visible and "Gezegen & Yerçekimi Menüsü [Açık]" or "Gezegen & Yerçekimi Menüsü"
end)

closeGravityMenuBtn.MouseButton1Click:Connect(function()
	gravityFrame.Visible = false
	openGravityMenuBtn.Text = "Gezegen & Yerçekimi Menüsü"
end)

-- HAREKETLİ TUŞLAR
local toggleHubButton = Instance.new("TextButton")
toggleHubButton.Name = "ToggleHubButton"
toggleHubButton.Size = UDim2.new(0, 85, 0, 85)
toggleHubButton.Position = UDim2.new(1, -310, 0.55, -45)
toggleHubButton.BackgroundColor3 = Color3.fromRGB(90, 40, 160)
toggleHubButton.BackgroundTransparency = 0.3
toggleHubButton.Text = "Menu\n[Açık]"
toggleHubButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleHubButton.TextSize = 11
toggleHubButton.Font = Enum.Font.GothamBold
toggleHubButton.Visible = true
toggleHubButton.Active = true
toggleHubButton.Draggable = true
toggleHubButton.Parent = screenGui
Instance.new("UICorner", toggleHubButton).CornerRadius = UDim.new(1, 0)

local shiftLockButton = Instance.new("TextButton")
shiftLockButton.Name = "ShiftLockButton"
shiftLockButton.Size = UDim2.new(0, 85, 0, 85)
shiftLockButton.Position = UDim2.new(1, -110, 0.55, -45)
shiftLockButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shiftLockButton.BackgroundTransparency = 0.5
shiftLockButton.Text = "Lock\n[Kapalı]"
shiftLockButton.TextColor3 = Color3.fromRGB(255, 255, 255)
shiftLockButton.TextSize = 13
shiftLockButton.Font = Enum.Font.GothamBold
shiftLockButton.Visible = false
shiftLockButton.Active = true
shiftLockButton.Draggable = true
shiftLockButton.Parent = screenGui
Instance.new("UICorner", shiftLockButton).CornerRadius = UDim.new(1, 0)

local shaderMenuButton = Instance.new("TextButton")
shaderMenuButton.Name = "ShaderMenuButton"
shaderMenuButton.Size = UDim2.new(0, 85, 0, 85)
shaderMenuButton.Position = UDim2.new(1, -210, 0.55, -45)
shaderMenuButton.BackgroundColor3 = Color3.fromRGB(30, 80, 150)
shaderMenuButton.BackgroundTransparency = 0.4
shaderMenuButton.Text = "Shader\nMenü [Kapalı]"
shaderMenuButton.TextColor3 = Color3.fromRGB(255, 255, 255)
shaderMenuButton.TextSize = 11
shaderMenuButton.Font = Enum.Font.GothamBold
shaderMenuButton.Visible = false
shaderMenuButton.Active = true
shaderMenuButton.Draggable = true
shaderMenuButton.Parent = screenGui
Instance.new("UICorner", shaderMenuButton).CornerRadius = UDim.new(1, 0)

-- Shader Renk ve Ayar Paneli
local shaderColorFrame = Instance.new("Frame")
shaderColorFrame.Name = "ShaderColorFrame"
shaderColorFrame.Size = UDim2.new(0, 240, 0, 430)
shaderColorFrame.Position = UDim2.new(0.5, -120, 0.5, -215)
shaderColorFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
shaderColorFrame.BorderSizePixel = 0
shaderColorFrame.Visible = false
shaderColorFrame.Active = true
shaderColorFrame.Draggable = true
shaderColorFrame.Parent = screenGui

Instance.new("UICorner", shaderColorFrame).CornerRadius = UDim.new(0, 10)
local colorFrameStroke = Instance.new("UIStroke")
colorFrameStroke.Color = Color3.fromRGB(0, 150, 255)
colorFrameStroke.Thickness = 2
colorFrameStroke.Parent = shaderColorFrame

local colorTitle = Instance.new("TextLabel")
colorTitle.Size = UDim2.new(1, 0, 0, 35)
colorTitle.BackgroundTransparency = 1
colorTitle.Text = "Shader Özelleştirme"
colorTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
colorTitle.TextSize = 12
colorTitle.Font = Enum.Font.GothamBold
colorTitle.Parent = shaderColorFrame

local colorListLayout = Instance.new("UIListLayout")
colorListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
colorListLayout.SortOrder = Enum.SortOrder.LayoutOrder
colorListLayout.Padding = UDim.new(0, 6)
colorListLayout.Parent = shaderColorFrame

local function createColorButton(name, color, order)
	local cBtn = Instance.new("TextButton")
	cBtn.Size = UDim2.new(1, -20, 0, 28)
	cBtn.BackgroundColor3 = color
	cBtn.Text = name
	cBtn.TextColor3 = Color3.fromRGB(20, 20, 20)
	cBtn.TextSize = 11
	cBtn.Font = Enum.Font.GothamBold
	cBtn.LayoutOrder = order
	Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 6)
	cBtn.Parent = shaderColorFrame
	return cBtn
end

local colCinematic = createColorButton("Sinematik Mavi", Color3.fromRGB(200, 225, 255), 1)
local colSunset = createColorButton("Gün Batımı (Sıcak Turuncu)", Color3.fromRGB(255, 160, 90), 2)
local colCyber = createColorButton("Siberpunk Mor", Color3.fromRGB(230, 180, 255), 3)
local colForest = createColorButton("Orman Yeşili", Color3.fromRGB(180, 255, 200), 4)
local colClassic = createColorButton("Klasik Beyaz", Color3.fromRGB(255, 255, 255), 5)

-- Shader Parlaklık Ayarı Elemanları
local shaderBrightTitle = Instance.new("TextLabel")
shaderBrightTitle.Size = UDim2.new(1, -20, 0, 18)
shaderBrightTitle.BackgroundTransparency = 1
shaderBrightTitle.Text = "--- Shader Parlaklığı ---"
shaderBrightTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
shaderBrightTitle.TextSize = 10
shaderBrightTitle.Font = Enum.Font.GothamBold
shaderBrightTitle.LayoutOrder = 6
shaderBrightTitle.Parent = shaderColorFrame

local shaderBrightContainer = Instance.new("Frame")
shaderBrightContainer.Size = UDim2.new(1, -20, 0, 28)
shaderBrightContainer.BackgroundTransparency = 1
shaderBrightContainer.LayoutOrder = 7
shaderBrightContainer.Parent = shaderColorFrame

local shaderBrightInput = Instance.new("TextBox")
shaderBrightInput.Size = UDim2.new(0.65, 0, 1, 0)
shaderBrightInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
shaderBrightInput.Text = "0.05"
shaderBrightInput.TextColor3 = Color3.fromRGB(255, 255, 255)
shaderBrightInput.TextSize = 11
shaderBrightInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", shaderBrightInput).CornerRadius = UDim.new(0, 6)
shaderBrightInput.Parent = shaderBrightContainer

local applyShaderBrightBtn = Instance.new("TextButton")
applyShaderBrightBtn.Size = UDim2.new(0.32, 0, 1, 0)
applyShaderBrightBtn.Position = UDim2.new(0.68, 0, 0, 0)
applyShaderBrightBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
applyShaderBrightBtn.Text = "Uygula"
applyShaderBrightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyShaderBrightBtn.TextSize = 11
applyShaderBrightBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyShaderBrightBtn).CornerRadius = UDim.new(0, 6)
applyShaderBrightBtn.Parent = shaderBrightContainer

-- Gölge Parlaklığı Ayarı Elemanları (Simsiyah & Ayarlanabilir Gölge)
local shadowBrightTitle = Instance.new("TextLabel")
shadowBrightTitle.Size = UDim2.new(1, -20, 0, 18)
shadowBrightTitle.BackgroundTransparency = 1
shadowBrightTitle.Text = "--- Gölge Parlaklığı (0-250) ---"
shadowBrightTitle.TextColor3 = Color3.fromRGB(180, 180, 220)
shadowBrightTitle.TextSize = 10
shadowBrightTitle.Font = Enum.Font.GothamBold
shadowBrightTitle.LayoutOrder = 8
shadowBrightTitle.Parent = shaderColorFrame

local shadowBrightContainer = Instance.new("Frame")
shadowBrightContainer.Size = UDim2.new(1, -20, 0, 28)
shadowBrightContainer.BackgroundTransparency = 1
shadowBrightContainer.LayoutOrder = 9
shadowBrightContainer.Parent = shaderColorFrame

local shadowBrightInput = Instance.new("TextBox")
shadowBrightInput.Size = UDim2.new(0.65, 0, 1, 0)
shadowBrightInput.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
shadowBrightInput.Text = "0" -- Varsayılan zifiri karanlık gölgeler
shadowBrightInput.TextColor3 = Color3.fromRGB(255, 255, 255)
shadowBrightInput.TextSize = 11
shadowBrightInput.Font = Enum.Font.GothamBold
Instance.new("UICorner", shadowBrightInput).CornerRadius = UDim.new(0, 6)
shadowBrightInput.Parent = shadowBrightContainer

local applyShadowBrightBtn = Instance.new("TextButton")
applyShadowBrightBtn.Size = UDim2.new(0.32, 0, 1, 0)
applyShadowBrightBtn.Position = UDim2.new(0.68, 0, 0, 0)
applyShadowBrightBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 100)
applyShadowBrightBtn.Text = "Uygula"
applyShadowBrightBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyShadowBrightBtn.TextSize = 11
applyShadowBrightBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", applyShadowBrightBtn).CornerRadius = UDim.new(0, 6)
applyShadowBrightBtn.Parent = shadowBrightContainer

local closeColorMenuBtn = Instance.new("TextButton")
closeColorMenuBtn.Size = UDim2.new(1, -20, 0, 28)
closeColorMenuBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeColorMenuBtn.Text = "Paneli Kapat"
closeColorMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeColorMenuBtn.TextSize = 11
closeColorMenuBtn.Font = Enum.Font.GothamBold
closeColorMenuBtn.LayoutOrder = 10
Instance.new("UICorner", closeColorMenuBtn).CornerRadius = UDim.new(0, 6)
closeColorMenuBtn.Parent = shaderColorFrame

-- Durum Değişkenleri
local isMainHubOpen = true
local isButtonVisible = false
local isShiftLocked = false
local isSpeedEnabled = false
local isJumpEnabled = false
local isInfJumpEnabled = false
local isNoclipEnabled = false
local isFreecamEnabled = false
local isSpinEnabled = false
local isEspEnabled = false
local isAutoJumpEnabled = false
local isAutoJumpingActive = false
local isClickTpEnabled = false
local isHitboxEnabled = false
local isShadersEnabled = false
local isBrightEnabled = false
local isDarkEnabled = false
local isShaderMenuOpen = false
local isTimeLocked = false

local spinSpeed = 50
local freecamCamCFrame = CFrame.new()
local shaderEffects = {}
local activeTintColor = Color3.fromRGB(255, 160, 90) -- Varsayılan Gün Batımı Turuncusu
local espHighlights = {}
local hitboxOriginalSizes = {}

-- Buton İşlevleri
toggleHubButton.MouseButton1Click:Connect(function()
	isMainHubOpen = not isMainHubOpen
	mainFrame.Visible = isMainHubOpen
	if isMainHubOpen then
		toggleHubButton.Text = "Menu\n[Açık]"
		toggleHubButton.BackgroundColor3 = Color3.fromRGB(90, 40, 160)
	else
		toggleHubButton.Text = "Menu\n[Kapalı]"
		toggleHubButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
		isShaderMenuOpen = false
		shaderColorFrame.Visible = false
		gravityFrame.Visible = false
		openGravityMenuBtn.Text = "Gezegen & Yerçekimi Menüsü"
	end
end)

toggleShowBtn.MouseButton1Click:Connect(function()
	isButtonVisible = not isButtonVisible
	shiftLockButton.Visible = isButtonVisible
	if isButtonVisible then
		toggleShowBtn.Text = "Shiftlock Butonu: Açık"
		toggleShowBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 0)
	else
		toggleShowBtn.Text = "Shiftlock Butonu: Kapalı"
		toggleShowBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
		isShiftLocked = false
		shiftLockButton.Text = "Lock\n[Kapalı]"
		shiftLockButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	end
end)

shiftLockButton.MouseButton1Click:Connect(function()
	if not isButtonVisible then return end
	isShiftLocked = not isShiftLocked
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if isShiftLocked then
		shiftLockButton.Text = "Lock\n[Açık]"
		shiftLockButton.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
		if humanoid then humanoid.AutoRotate = false end
	else
		shiftLockButton.Text = "Lock\n[Kapalı]"
		shiftLockButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		if humanoid then humanoid.AutoRotate = true end
	end
end)

shaderMenuButton.MouseButton1Click:Connect(function()
	if not isShadersEnabled then return end
	isShaderMenuOpen = not isShaderMenuOpen
	shaderColorFrame.Visible = isShaderMenuOpen
	shaderMenuButton.Text = isShaderMenuOpen and "Shader\nMenü [Açık]" or "Shader\nMenü [Kapalı]"
end)

closeColorMenuBtn.MouseButton1Click:Connect(function()
	isShaderMenuOpen = false
	shaderColorFrame.Visible = false
	shaderMenuButton.Text = "Shader\nMenü [Kapalı]"
end)

local function applyShaderColor(col)
	activeTintColor = col
	for _, effect in ipairs(shaderEffects) do
		if effect:IsA("ColorCorrectionEffect") then
			effect.TintColor = col
		end
	end
end

colCinematic.MouseButton1Click:Connect(function() applyShaderColor(Color3.fromRGB(200, 225, 255)) end)
colSunset.MouseButton1Click:Connect(function() applyShaderColor(Color3.fromRGB(255, 160, 90)) end)
colCyber.MouseButton1Click:Connect(function() applyShaderColor(Color3.fromRGB(230, 180, 255)) end)
colForest.MouseButton1Click:Connect(function() applyShaderColor(Color3.fromRGB(180, 255, 200)) end)
colClassic.MouseButton1Click:Connect(function() applyShaderColor(Color3.fromRGB(255, 255, 255)) end)

applyShaderBrightBtn.MouseButton1Click:Connect(function()
	local val = tonumber(shaderBrightInput.Text)
	if val and isShadersEnabled then
		Lighting.ExposureCompensation = math.clamp(val, -3, 3)
	end
end)

applyShadowBrightBtn.MouseButton1Click:Connect(function()
	local val = tonumber(shadowBrightInput.Text)
	if val and isShadersEnabled then
		local clampedVal = math.clamp(val, 0, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(clampedVal, clampedVal, clampedVal)
		Lighting.Ambient = Color3.fromRGB(math.clamp(clampedVal - 10, 0, 255), math.clamp(clampedVal - 10, 0, 255), math.clamp(clampedVal - 10, 0, 255))
		Lighting.EnvironmentDiffuseScale = math.clamp(clampedVal / 100, 0, 1)
	end
end)

speedBtn.MouseButton1Click:Connect(function()
	isSpeedEnabled = not isSpeedEnabled
	speedBtn.Text = isSpeedEnabled and "Hızlı Koş (Speed): Açık" or "Hızlı Koş (Speed): Kapalı"
	speedBtn.BackgroundColor3 = isSpeedEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
	
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.WalkSpeed = isSpeedEnabled and 50 or 16
	end
end)

jumpBtn.MouseButton1Click:Connect(function()
	isJumpEnabled = not isJumpEnabled
	jumpBtn.Text = isJumpEnabled and "Süper Zıplama: Açık" or "Süper Zıplama: Kapalı"
	jumpBtn.BackgroundColor3 = isJumpEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
	
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.JumpPower = isJumpEnabled and 120 or 50
	end
end)

infJumpBtn.MouseButton1Click:Connect(function()
	isInfJumpEnabled = not isInfJumpEnabled
	infJumpBtn.Text = isInfJumpEnabled and "Sınırsız Zıplama: Açık" or "Sınırsız Zıplama: Kapalı"
	infJumpBtn.BackgroundColor3 = isInfJumpEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

UserInputService.JumpRequest:Connect(function()
	if isInfJumpEnabled then
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

noclipBtn.MouseButton1Click:Connect(function()
	isNoclipEnabled = not isNoclipEnabled
	noclipBtn.Text = isNoclipEnabled and "Noclip (Duvarlardan Geç): Açık" or "Noclip (Duvarlardan Geç): Kapalı"
	noclipBtn.BackgroundColor3 = isNoclipEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

-- Freecam (Serbest Kamera) İşlevi
freecamBtn.MouseButton1Click:Connect(function()
	isFreecamEnabled = not isFreecamEnabled
	freecamBtn.Text = isFreecamEnabled and "Freecam (Serbest Kamera): Açık" or "Freecam (Serbest Kamera): Kapalı"
	freecamBtn.BackgroundColor3 = isFreecamEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)

	local cam = workspace.CurrentCamera
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if isFreecamEnabled then
		if cam then
			freecamCamCFrame = cam.CFrame
			cam.CameraType = Enum.CameraType.Scriptable
		end
		if hrp then hrp.Anchored = true end
	else
		if cam and char and char:FindFirstChildOfClass("Humanoid") then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = char:FindFirstChildOfClass("Humanoid")
		end
		if hrp then hrp.Anchored = false end
	end
end)

-- Spin Kontrolü
spinBtn.MouseButton1Click:Connect(function()
	isSpinEnabled = not isSpinEnabled
	spinBtn.Text = isSpinEnabled and "Dönme (Spin): Açık" or "Dönme (Spin): Kapalı"
	spinBtn.BackgroundColor3 = isSpinEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

applySpinSpeedBtn.MouseButton1Click:Connect(function()
	local s = tonumber(spinSpeedInput.Text)
	if s then spinSpeed = math.clamp(s, 1, 500) end
end)

-- ESP Kontrolü
espBtn.MouseButton1Click:Connect(function()
	isEspEnabled = not isEspEnabled
	espBtn.Text = isEspEnabled and "ESP (Oyuncu Görme): Açık" or "ESP (Oyuncu Görme): Kapalı"
	espBtn.BackgroundColor3 = isEspEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)

	if isEspEnabled then
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= player and p.Character then
				local hl = Instance.new("Highlight")
				hl.Name = "WaterHub_ESP"
				hl.FillColor = Color3.fromRGB(255, 50, 50)
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.FillTransparency = 0.5
				hl.Parent = p.Character
				espHighlights[p] = hl
			end
		end
	else
		for _, hl in pairs(espHighlights) do
			if hl then hl:Destroy() end
		end
		espHighlights = {}
	end
end)

Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(char)
		if isEspEnabled then
			task.wait(1)
			local hl = Instance.new("Highlight")
			hl.Name = "WaterHub_ESP"
			hl.FillColor = Color3.fromRGB(255, 50, 50)
			hl.OutlineColor = Color3.fromRGB(255, 255, 255)
			hl.FillTransparency = 0.5
			hl.Parent = char
			espHighlights[p] = hl
		end
	end)
end)

-- Otomatik Zıplama
autoJumpBtn.MouseButton1Click:Connect(function()
	isAutoJumpEnabled = not isAutoJumpEnabled
	autoJumpBtn.Text = isAutoJumpEnabled and "Otomatik Zıplama (Auto-Jump): Açık" or "Otomatik Zıplama (Auto-Jump): Kapalı"
	autoJumpBtn.BackgroundColor3 = isAutoJumpEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

-- Click TP Kontrolü
clickTpBtn.MouseButton1Click:Connect(function()
	isClickTpEnabled = not isClickTpEnabled
	clickTpBtn.Text = isClickTpEnabled and "Click TP (Ctrl + Tıkla Işınlan): Açık" or "Click TP (Ctrl + Tıkla Işınlan): Kapalı"
	clickTpBtn.BackgroundColor3 = isClickTpEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if isClickTpEnabled and input.UserInputType == Enum.UserInputType.MouseButton1 then
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
			local mouse = player:GetMouse()
			local char = player.Character
			if char and char:FindFirstChild("HumanoidRootPart") then
				char.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
			end
		end
	end
end)

-- Hitbox Expander Kontrolü
hitboxBtn.MouseButton1Click:Connect(function()
	isHitboxEnabled = not isHitboxEnabled
	hitboxBtn.Text = isHitboxEnabled and "Hitbox Expander (Kafaları Büyüt): Açık" or "Hitbox Expander (Kafaları Büyüt): Kapalı"
	hitboxBtn.BackgroundColor3 = isHitboxEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)

	if not isHitboxEnabled then
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= player and p.Character then
				local hrp = p.Character:FindFirstChild("HumanoidRootPart")
				if hrp and hitboxOriginalSizes[hrp] then
					hrp.Size = hitboxOriginalSizes[hrp]
					hrp.Transparency = 1
					hrp.CanCollide = false
				end
			end
		end
		hitboxOriginalSizes = {}
	end
end)

-- Zaman Sabitleme
applyTimeBtn.MouseButton1Click:Connect(function()
	local t = tonumber(timeInput.Text)
	if t then
		isTimeLocked = true
		Lighting.ClockTime = math.clamp(t, 0, 24)
		applyTimeBtn.Text = "Sabitlendi!"
	end
end)

fpsBoostBtn.MouseButton1Click:Connect(function()
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	for _, v in pairs(workspace:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Material = Enum.Material.SmoothPlastic
			v.Reflectance = 0
		elseif v:IsA("Decal") or v:IsA("Texture") then
			v.Transparency = 1
		end
	end
	fpsBoostBtn.Text = "FPS Boost (Aktif!)"
	fpsBoostBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 0)
end)

shadersToggleBtn.MouseButton1Click:Connect(function()
	isShadersEnabled = not isShadersEnabled
	shadersToggleBtn.Text = isShadersEnabled and "Shaders (Ultra Grafik): Açık" or "Shaders (Ultra Grafik): Kapalı"
	shadersToggleBtn.BackgroundColor3 = isShadersEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)

	shaderMenuButton.Visible = isShadersEnabled
	if not isShadersEnabled then
		isShaderMenuOpen = false
		shaderColorFrame.Visible = false
		shaderMenuButton.Text = "Shader\nMenü [Kapalı]"
	end

	if isShadersEnabled then
		Lighting.GlobalShadows = true
		Lighting.ShadowSoftness = 0.0
		
		-- Simsiyah Gölge Ayarları
		local shadowVal = tonumber(shadowBrightInput.Text) or 0
		local clampedS = math.clamp(shadowVal, 0, 255)
		Lighting.OutdoorAmbient = Color3.fromRGB(clampedS, clampedS, clampedS)
		Lighting.Ambient = Color3.fromRGB(math.clamp(clampedS - 10, 0, 255), math.clamp(clampedS - 10, 0, 255), math.clamp(clampedS - 10, 0, 255))
		Lighting.EnvironmentDiffuseScale = math.clamp(clampedS / 100, 0, 1)
		Lighting.EnvironmentSpecularScale = 1.0
		
		local brVal = tonumber(shaderBrightInput.Text) or 0.05
		Lighting.ExposureCompensation = brVal

		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "WaterHub_ShaderCC"
		cc.Saturation = 0.25
		cc.Contrast = 0.45
		cc.TintColor = activeTintColor
		cc.Parent = Lighting
		table.insert(shaderEffects, cc)

		local bloom = Instance.new("BloomEffect")
		bloom.Name = "WaterHub_ShaderBloom"
		bloom.Intensity = 0.2
		bloom.Size = 24
		bloom.Threshold = 0.8
		bloom.Parent = Lighting
		table.insert(shaderEffects, bloom)

		local sunRays = Instance.new("SunRaysEffect")
		sunRays.Name = "WaterHub_ShaderSun"
		sunRays.Intensity = 0.35
		sunRays.Spread = 0.5
		sunRays.Parent = Lighting
		table.insert(shaderEffects, sunRays)

		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "WaterHub_ShaderAtmosphere"
		atmosphere.Density = 0.3
		atmosphere.Offset = 0.25
		atmosphere.Color = Color3.fromRGB(190, 205, 225)
		atmosphere.Decay = Color3.fromRGB(70, 80, 100)
		atmosphere.Glare = 0.65
		atmosphere.Haze = 0.8
		atmosphere.Parent = Lighting
		table.insert(shaderEffects, atmosphere)
	else
		Lighting.GlobalShadows = origShadows
		Lighting.ShadowSoftness = origShadowSoftness
		Lighting.EnvironmentDiffuseScale = origDiff
		Lighting.EnvironmentSpecularScale = origSpec
		Lighting.ExposureCompensation = origExposure
		Lighting.OutdoorAmbient = origOutdoorAmbient
		Lighting.Ambient = origAmbient

		for _, effect in ipairs(shaderEffects) do
			if effect and effect.Parent then
				effect:Destroy()
			end
		end
		shaderEffects = {}
	end
end)

brightToggleBtn.MouseButton1Click:Connect(function()
	isBrightEnabled = not isBrightEnabled
	isDarkEnabled = false
	brightToggleBtn.Text = isBrightEnabled and "Full Bright: Açık" or "Full Bright: Kapalı"
	brightToggleBtn.BackgroundColor3 = isBrightEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

darkToggleBtn.MouseButton1Click:Connect(function()
	isDarkEnabled = not isDarkEnabled
	isBrightEnabled = false
	darkToggleBtn.Text = isDarkEnabled and "Karanlık Mod: Açık" or "Karanlık Mod: Kapalı"
	darkToggleBtn.BackgroundColor3 = isDarkEnabled and Color3.fromRGB(0, 160, 0) or Color3.fromRGB(55, 55, 75)
end)

rejoinBtn.MouseButton1Click:Connect(function()
	TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)

serverHopBtn.MouseButton1Click:Connect(function()
	serverHopBtn.Text = "Aranıyor..."
	local servers = {}
	pcall(function()
		local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
		local response = HttpService:JSONDecode(game:HttpGet(url))
		if response and response.data then
			for _, srv in ipairs(response.data) do
				if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
					table.insert(servers, srv.id)
				end
			end
		end
	end)
	if #servers > 0 then
		TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], player)
	else
		TeleportService:Teleport(game.PlaceId, player)
	end
end)

local function updatePlayerList()
	for _, child in pairs(tpContainer:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end

	for _, p in pairs(Players:GetPlayers()) do
		if p ~= player then
			local pBtn = Instance.new("TextButton")
			pBtn.Size = UDim2.new(1, 0, 0, 30)
			pBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 90)
			pBtn.Text = "Işınlan: " .. p.Name
			pBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			pBtn.TextSize = 11
			pBtn.Font = Enum.Font.GothamMedium
			Instance.new("UICorner", pBtn).CornerRadius = UDim.new(0, 6)
			pBtn.Parent = tpContainer

			pBtn.MouseButton1Click:Connect(function()
				local myChar = player.Character
				local targetChar = p.Character
				if myChar and targetChar then
					local myRoot = myChar:FindFirstChild("HumanoidRootPart")
					local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
					if myRoot and targetRoot then
						myRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 3, 0)
					end
				end
			end)
		end
	end
end

Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)
updatePlayerList()

RunService.RenderStepped:Connect(function()
	local character = player.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")

		-- Noclip İşlemi
		if isNoclipEnabled then
			for _, part in pairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = false
				end
			end
		end

		-- Freecam (Serbest Kamera) Kontrolü
		if isFreecamEnabled then
			local cam = workspace.CurrentCamera
			if cam and cam.CameraType == Enum.CameraType.Scriptable then
				local moveDir = Vector3.new()
				local speed = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 2.5 or 0.8

				if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.E) then moveDir = moveDir + Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.Q) then moveDir = moveDir - Vector3.new(0, 1, 0) end

				freecamCamCFrame = freecamCamCFrame + (moveDir * speed)

				-- Sağ Tık Basılı Tutup Sürüklerken Bakış Açısını Döndürme
				if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
					local delta = UserInputService:GetMouseDelta()
					local yaw = -delta.X * 0.004
					local pitch = -delta.Y * 0.004
					local currentRot = freecamCamCFrame - freecamCamCFrame.Position
					local newRot = CFrame.Angles(0, yaw, 0) * currentRot * CFrame.Angles(pitch, 0, 0)
					freecamCamCFrame = CFrame.new(freecamCamCFrame.Position) * newRot
				end

				cam.CFrame = freecamCamCFrame
			end
		end

		-- Spin (Dönme) İşlemi
		if isSpinEnabled and humanoidRootPart then
			humanoidRootPart.CFrame = humanoidRootPart.CFrame * CFrame.Angles(0, math.rad(spinSpeed), 0)
		end

		-- Otomatik Zıplama ve Ayarlanabilir Zıplama Gücü İşlemi
		if isAutoJumpEnabled and humanoidRootPart and humanoid and humanoid.MoveDirection.Magnitude > 0 then
			local rayParams = RaycastParams.new()
			rayParams.FilterDescendantsInstances = {character}
			rayParams.FilterType = Enum.RaycastFilterType.Exclude
			local ray = workspace:Raycast(humanoidRootPart.Position, humanoidRootPart.CFrame.LookVector * 3.5, rayParams)
			
			if ray and not isAutoJumpingActive and humanoid:GetState() == Enum.HumanoidStateType.Running then
				isAutoJumpingActive = true
				
				local customJumpPower = tonumber(autoJumpPowerInput.Text) or 100
				humanoid.JumpPower = customJumpPower
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				
				task.spawn(function()
					task.wait(0.15)
					repeat
						task.wait(0.05)
					until humanoid:GetState() == Enum.HumanoidStateType.Running or humanoid:GetState() == Enum.HumanoidStateType.Landed
					
					humanoid.JumpPower = 50
					task.wait(0.2)
					isAutoJumpingActive = false
				end)
			end
		end

		-- Hitbox Expander İşlemi
		if isHitboxEnabled then
			for _, p in pairs(Players:GetPlayers()) do
				if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
					local hrp = p.Character.HumanoidRootPart
					if not hitboxOriginalSizes[hrp] then
						hitboxOriginalSizes[hrp] = hrp.Size
					end
					hrp.Size = Vector3.new(5, 5, 5)
					hrp.Transparency = 0.6
					hrp.CanCollide = false
				end
			end
		end

		-- Ayarlanabilir Full Bright ve Karanlık Mod İşlemleri
		if isBrightEnabled then
			local fbVal = tonumber(fbInput.Text) or 5
			Lighting.Brightness = fbVal
			Lighting.Ambient = Color3.new(1, 1, 1)
			Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		elseif isDarkEnabled then
			local dmVal = tonumber(dmInput.Text) or 0
			Lighting.Brightness = dmVal
			local ambientVal = math.clamp(dmVal * 0.1, 0, 1)
			Lighting.Ambient = Color3.new(ambientVal, ambientVal, ambientVal)
			Lighting.OutdoorAmbient = Color3.new(ambientVal, ambientVal, ambientVal)
		elseif not isShadersEnabled then
			Lighting.Brightness = origBrightness
			Lighting.Ambient = origAmbient
			Lighting.OutdoorAmbient = origOutdoorAmbient
		end

		if isShiftLocked and isButtonVisible and humanoidRootPart and humanoid and humanoid.Health > 0 then
			local camera = workspace.CurrentCamera
			local lookVector = camera.CFrame.LookVector
			humanoidRootPart.CFrame = CFrame.new(humanoidRootPart.Position, humanoidRootPart.Position + Vector3.new(lookVector.X, 0, lookVector.Z))
		end
	end

	if isTimeLocked then
		local t = tonumber(timeInput.Text)
		if t then Lighting.ClockTime = t end
	end
end)

player.CharacterAdded:Connect(function(newChar)
	isShiftLocked = false
	isSpinEnabled = false
	isSpeedEnabled = false
	isJumpEnabled = false
	isAutoJumpingActive = false
	isFreecamEnabled = false
	
	shiftLockButton.Text = "Lock\n[Kapalı]"
	shiftLockButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	
	spinBtn.Text = "Dönme (Spin): Kapalı"
	spinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	
	speedBtn.Text = "Hızlı Koş (Speed): Kapalı"
	speedBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
	
	jumpBtn.Text = "Süper Zıplama: Kapalı"
	jumpBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)

	freecamBtn.Text = "Freecam (Serbest Kamera): Kapalı"
	freecamBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
end)

