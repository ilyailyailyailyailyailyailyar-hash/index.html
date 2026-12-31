local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

local COVER_IMAGE = "" -- Сюда можно вставить прямую ссылку на картинку или rbxassetid://

local DEFAULT_SPEED = 16
local DEFAULT_JUMP = 50
local DEFAULT_FLY_SPEED = 60
local DEFAULT_FLING_POWER = 15000

local DEFAULT_MENU_WIDTH = 480
local DEFAULT_MENU_HEIGHT = 365

local selectedSpeed = DEFAULT_SPEED
local selectedJump = DEFAULT_JUMP
local appliedSpeed = DEFAULT_SPEED
local appliedJump = 
DEFAULT_JUMP
local flySpeed = DEFAULT_FLY_SPEED
local flingPower = DEFAULT_FLING_POWER

local menuWidth = DEFAULT_MENU_WIDTH
local menuHeight = DEFAULT_MENU_HEIGHT

local confirmReset = false
local clickTpEnabled = false
local noclipEnabled = false
local flyEnabled = false
local flyGuiV3Loaded = false
local touchFlingEnabled = false
local antiFlingEnabled = false
local isMinimized = false
local isAnimating = false

-- Настройки 4 вкладки (ESP и Aimbot)
local espPlayersEnabled = false
local espBotsEnabled = false
local aimbotEnabled = false
local aimAlwaysOn = false
local aimFov = 180
local aimPartName = "Head"
local currentAimTarget = nil
local playerEspColor = Color3.fromRGB(255, 45, 45)
local botEspColor = Color3.fromRGB(45, 225, 85)
local espHighlights = {}

-- Размеры: маленький квадратик
local MINI_SIZE = UDim2.new(0, 46, 0, 46)

-- Красная цветовая схема
local COL_BG = Color3.fromRGB(38, 12, 16)
local COL_TOP = Color3.fromRGB(135, 20, 30)
local COL_ACCENT = Color3.fromRGB(225, 35, 50)
local COL_BTN_DARK = Color3.fromRGB(70, 22, 28)
local COL_ACTIVE = Color3.fromRGB(45, 175, 85)

local playerGui = 
player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("ControlMenuGui") then
	playerGui.ControlMenuGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ControlMenuGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, menuWidth, 0, menuHeight)
mainFrame.Position = UDim2.new(0.5, -menuWidth / 2, 0.5, -menuHeight / 2)
mainFrame.BackgroundColor3 = COL_BG
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = COL_ACCENT
mainStroke.Thickness = 2
mainStroke.Parent = mainFrame

-- Обложка
local bgImage = Instance.new("ImageLabel")
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.BackgroundTransparency = 1
bgImage.ScaleType = Enum.ScaleType.Crop
bgImage.ZIndex = 1
bgImage.Parent = mainFrame

local overlay = Instance.new("Frame")
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.BackgroundColor3 = Color3.fromRGB(25, 8, 10)
overlay.BackgroundTransparency = 0.45
overlay.BorderSizePixel = 0
overlay.ZIndex = 2
overlay.Visible = false
overlay.Parent = mainFrame

if COVER_IMAGE ~= "" then
	overlay.Visible = true
	if string.find(COVER_IMAGE, "http") then
		task.spawn(function()
			local ok, data = pcall(function() 
return game:HttpGet(COVER_IMAGE) end)
			if ok and writefile and getcustomasset then
				writefile("menu_cover.png", data)
				bgImage.Image = getcustomasset("menu_cover.png")
			end
		end)
	else
		bgImage.Image = COVER_IMAGE
	end
end

-- Верхняя полоска для перетаскивания
local topBar = 
Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 42)
topBar.BackgroundColor3 = COL_TOP
topBar.BorderSizePixel = 0
topBar.Active = true
topBar.ZIndex = 3
topBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -54, 1, 0)
titleLabel.Position = UDim2.new(0, 14, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "имбовый гай"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.ZIndex = 4
titleLabel.Parent = topBar

-- Кнопка сворачивания в квадратик
local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 34, 0, 34)
minBtn.Position = UDim2.new(1, -40, 0, 4)
minBtn.BackgroundColor3 = COL_BG
minBtn.Text = "▢"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 18
minBtn.ZIndex = 5
minBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minBtn

-- Перетаскивание окна
do
	local dragging = false
	local dragStart, startPos
	topBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = mainFrame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == 
Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, 0, 1, -42)
contentFrame.Position = UDim2.new(0, 0, 0, 42)
contentFrame.BackgroundTransparency = 1
contentFrame.ZIndex = 3
contentFrame.Parent = mainFrame

-- Плавная анимация сворачивания и разворачивания в квадратик
local tweenInfo = TweenInfo.new(0.28, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

minBtn.MouseButton1Click:Connect(function()
	if isAnimating then return end
	isAnimating = true
	isMinimized = not isMinimized

	if isMinimized then
		contentFrame.Visible = false
		titleLabel.Visible = false
		minBtn.Text = "+"

		TweenService:Create(topBar, tweenInfo, {Size = UDim2.new(1, 0, 1, 0)}):Play()
		TweenService:Create(minBtn, tweenInfo, {
			Size = UDim2.new(1, -8, 1, -8),
			Position = UDim2.new(0, 4, 0, 4),
			BackgroundColor3 = COL_ACCENT
		}):Play()

		local frameTween = 
TweenService:Create(mainFrame, tweenInfo, {Size = MINI_SIZE})
		frameTween:Play()
		frameTween.Completed:Connect(function()
			isAnimating = false
		end)
	else
		minBtn.Text = "▢"
		TweenService:Create(topBar, tweenInfo, {Size = UDim2.new(1, 0, 0, 42)}):Play()
		TweenService:Create(minBtn, tweenInfo, {
			Size = UDim2.new(0, 34, 0, 
34),
			Position = UDim2.new(1, -40, 0, 4),
			BackgroundColor3 = COL_BG
		}):Play()

		local frameTween = TweenService:Create(mainFrame, tweenInfo, {Size = UDim2.new(0, menuWidth, 0, menuHeight)})
		frameTween:Play()
		frameTween.Completed:Connect(function()
			contentFrame.Visible = true
			titleLabel.Visible = 
true
			isAnimating = false
		end)
	end
end)

-- Вкладки страниц (5 вкладок с картинками)
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -28, 0, 34)
tabBar.Position = UDim2.new(0, 14, 0, 8)
tabBar.BackgroundColor3 = COL_BTN_DARK
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 3
tabBar.Parent = 
contentFrame

local tabBarCorner = Instance.new("UICorner")
tabBarCorner.CornerRadius = UDim.new(0, 8)
tabBarCorner.Parent = tabBar

local function createTabBtn(text, iconId, index)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.2, -3, 1, -4)
	btn.Position = UDim2.new(0.2 * (index - 1), 2, 0, 2)
	btn.BackgroundColor3 = (index == 1) and COL_ACCENT or 
COL_BTN_DARK
	btn.Text = ""
	btn.ZIndex = 4
	btn.Parent = tabBar

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = btn

	local icon = Instance.new("ImageLabel")
	icon.Name = "TabIcon"
	icon.Size = UDim2.new(0, 16, 0, 16)
	icon.Position = UDim2.new(0, 5, 0.5, -8)
	
icon.BackgroundTransparency = 1
	icon.Image = iconId
	icon.ImageColor3 = (index == 1) and Color3.new(1, 1, 1) or Color3.fromRGB(220, 180, 185)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.ZIndex = 5
	icon.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Name = "TabText"
	lbl.Size = UDim2.new(1, -23, 1, 0)
	lbl.Position = UDim2.new(0, 22, 0, 0)
	lbl.BackgroundTransparency = 
1
	lbl.Text = text
	lbl.TextColor3 = (index == 1) and Color3.new(1, 1, 1) or Color3.fromRGB(220, 180, 185)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 5
	lbl.Parent = btn

	return btn, lbl, icon
end

local tab1Btn, tab1Lbl, tab1Icon = 
createTabBtn("1. Основное", "rbxassetid://6034287594", 1)
local tab2Btn, tab2Lbl, tab2Icon = createTabBtn("2. Полёт", "rbxassetid://6034328955", 2)
local tab3Btn, tab3Lbl, tab3Icon = createTabBtn("3. Тролль", "rbxassetid://6031071053", 3)
local tab4Btn, tab4Lbl, tab4Icon = createTabBtn("4. ESP/Aim", "rbxassetid://6034973115", 4)
local tab5Btn, tab5Lbl, tab5Icon = createTabBtn("5. Меню", "rbxassetid://6031280882", 5)

local function createPage(visible)
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, 0, 1, 
-48)
	page.Position = UDim2.new(0, 0, 0, 48)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 3
	page.ScrollBarImageColor3 = COL_ACCENT
	page.CanvasSize = UDim2.new(0, 0, 0, 230)
	page.Visible = visible
	page.ZIndex = 3
	page.Parent = contentFrame
	return page
end

local page1 = createPage(true)
local page2 = 
createPage(false)
local page3 = createPage(false)
local page4 = createPage(false)
local page5 = createPage(false)

local pages = {page1, page2, page3, page4, page5}
local tabBtns = {tab1Btn, tab2Btn, tab3Btn, tab4Btn, tab5Btn}
local tabLbls = {tab1Lbl, tab2Lbl, tab3Lbl, tab4Lbl, tab5Lbl}
local tabIcons = {tab1Icon, tab2Icon, tab3Icon, tab4Icon, tab5Icon}
local function switchTab(activeIndex)
for i = 1, 5 do
local isActive = (i == activeIndex)
local col = isActive and 
Color3.new(1, 1, 1) or Color3.fromRGB(220, 180, 185)
pages[i].Visible = isActive
tabBtns[i].BackgroundColor3 = isActive and COL_ACCENT or COL_BTN_DARK
tabLbls[i].TextColor3 = col
tabIcons[i].ImageColor3 = col
end
end
for i = 1, 5 do
tabBtns[i].MouseButton1Click:Connect(function() switchTab(i) end)
end
-- Функция создания ползунка
local function createSlider(parentFrame, name, minVal, maxVal, defaultVal, posY, 
onChange)
local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -28, 0, 20)
label.Position = UDim2.new(0, 14, 0, posY)
label.BackgroundTransparency = 1
label.Text = name .. ": " .. defaultVal
label.TextColor3 = Color3.new(1, 1, 1)
label.Font = Enum.Font.GothamBold
label.TextSize = 13
label.TextXAlignment = Enum.TextXAlignment.Left
label.ZIndex = 4
label.Parent = parentFrame
local bar = 
Instance.new("TextButton")
bar.Size = UDim2.new(1, -28, 0, 16)
bar.Position = UDim2.new(0, 14, 0, posY + 21)
bar.BackgroundColor3 = COL_BTN_DARK
bar.Text = ""
bar.AutoButtonColor = false
bar.ZIndex = 4
bar.Parent = parentFrame
local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0, 8)
barCorner.Parent = bar
local fill = Instance.new("Frame")
fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
fill.BackgroundColor3 = 
COL_ACCENT
fill.BorderSizePixel = 0
fill.ZIndex = 5
fill.Parent = bar
local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 8)
fillCorner.Parent = fill
local dragging = false
local function setValue(val)
local clamped = math.clamp(val, minVal, maxVal)
fill.Size = UDim2.new((clamped - minVal) / (maxVal - minVal), 0, 1, 0)
label.Text = name .. ": " .. clamped
onChange(clamped)
end
local function 
updateInput(input)
local ratio = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
setValue(math.floor(minVal + (maxVal - minVal) * ratio))
end
bar.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
updateInput(input)
end
end)
UserInputService.InputChanged:Connect(function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
updateInput(input)
end
end)
UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end)
return setValue
end
-- ==========================================
-- СТРАНИЦА 1: Скорость, прыжок, сброс, Click TP и Noclip
-- ==========================================
local setSpeedSlider = createSlider(page1, "Скорость", 16, 250, DEFAULT_SPEED, 4, function(val)
selectedSpeed = val
end)
local setJumpSlider = createSlider(page1, "Прыжок", 
50, 300, DEFAULT_JUMP, 54, function(val)
selectedJump = val
end)
local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(0.5, -18, 0, 38)
applyBtn.Position = UDim2.new(0, 14, 0, 112)
applyBtn.BackgroundColor3 = COL_ACCENT
applyBtn.Text = "Применить"
applyBtn.TextColor3 = Color3.new(1, 1, 1)
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 14
applyBtn.ZIndex = 
4
applyBtn.Parent = page1
local applyCorner = Instance.new("UICorner")
applyCorner.CornerRadius = UDim.new(0, 8)
applyCorner.Parent = applyBtn
local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(0.5, -18, 0, 38)
resetBtn.Position = UDim2.new(0.5, 4, 0, 112)
resetBtn.BackgroundColor3 = COL_BTN_DARK
resetBtn.Text = "Сброс (база)"
resetBtn.TextColor3 = Color3.new(1, 1, 1)
resetBtn.Font = 
Enum.Font.GothamBold
resetBtn.TextSize = 14
resetBtn.ZIndex = 4
resetBtn.Parent = page1
local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 8)
resetCorner.Parent = resetBtn
local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(0.5, -18, 0, 42)
tpBtn.Position = UDim2.new(0, 14, 0, 162)
tpBtn.BackgroundColor3 = COL_BTN_DARK
tpBtn.Text = "Click TP: ВЫКЛ"
tpBtn.TextColor3 = Color3.new(1, 
1, 1)
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 14
tpBtn.ZIndex = 4
tpBtn.Parent = page1
local tpCorner = Instance.new("UICorner")
tpCorner.CornerRadius = UDim.new(0, 8)
tpCorner.Parent = tpBtn
local noclipBtn = Instance.new("TextButton")
noclipBtn.Size = UDim2.new(0.5, -18, 0, 42)
noclipBtn.Position = UDim2.new(0.5, 4, 0, 162)
noclipBtn.BackgroundColor3 = 
COL_BTN_DARK
noclipBtn.Text = "Noclip: ВЫКЛ"
noclipBtn.TextColor3 = Color3.new(1, 1, 1)
noclipBtn.Font = Enum.Font.GothamBold
noclipBtn.TextSize = 14
noclipBtn.ZIndex = 4
noclipBtn.Parent = page1
local noclipCorner = Instance.new("UICorner")
noclipCorner.CornerRadius = UDim.new(0, 8)
noclipCorner.Parent = noclipBtn
applyBtn.MouseButton1Click:Connect(function()
appliedSpeed = selectedSpeed
appliedJump = selectedJump
applyBtn.Text = 
"Применено!"
applyBtn.BackgroundColor3 = COL_ACTIVE
task.wait(0.8)
applyBtn.Text = "Применить"
applyBtn.BackgroundColor3 = COL_ACCENT
end)
resetBtn.MouseButton1Click:Connect(function()
if not confirmReset then
confirmReset = true
resetBtn.Text = "Подтвердить?"
resetBtn.BackgroundColor3 = Color3.fromRGB(220, 130, 30)
task.delay(3, function()
if confirmReset then
confirmReset = false
resetBtn.Text = "Сброс 
(база)"
resetBtn.BackgroundColor3 = COL_BTN_DARK
end
end)
else
confirmReset = false
selectedSpeed = DEFAULT_SPEED
selectedJump = DEFAULT_JUMP
appliedSpeed = DEFAULT_SPEED
appliedJump = DEFAULT_JUMP
setSpeedSlider(DEFAULT_SPEED)
setJumpSlider(DEFAULT_JUMP)
resetBtn.Text = "Сброшено!"
resetBtn.BackgroundColor3 = COL_ACTIVE
task.wait(0.8)
resetBtn.Text = "Сброс (база)"
resetBtn.BackgroundColor3 = 
COL_BTN_DARK
end
end)
tpBtn.MouseButton1Click:Connect(function()
clickTpEnabled = not clickTpEnabled
tpBtn.Text = clickTpEnabled and "Click TP: ВКЛ" or "Click TP: ВЫКЛ"
tpBtn.BackgroundColor3 = clickTpEnabled and COL_ACTIVE or COL_BTN_DARK
end)
noclipBtn.MouseButton1Click:Connect(function()
noclipEnabled = not noclipEnabled
noclipBtn.Text = noclipEnabled and "Noclip: ВКЛ" or "Noclip: ВЫКЛ"
noclipBtn.BackgroundColor3 = 
noclipEnabled and COL_ACTIVE or COL_BTN_DARK
if not noclipEnabled and player.Character then
for _, part in ipairs(player.Character:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide = true
end
end
end
end)
-- ==========================================
-- СТРАНИЦА 2: Встроенный Fly, скорость полёта, Fly GUI V3
-- 
==========================================
local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(1, -28, 0, 44)
flyBtn.Position = UDim2.new(0, 14, 0, 8)
flyBtn.BackgroundColor3 = COL_ACCENT
flyBtn.Text = "Встроенный Fly: ВЫКЛ"
flyBtn.TextColor3 = Color3.new(1, 1, 1)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 15
flyBtn.ZIndex = 4
flyBtn.Parent = 
page2
local flyCorner = Instance.new("UICorner")
flyCorner.CornerRadius = UDim.new(0, 8)
flyCorner.Parent = flyBtn
createSlider(page2, "Скорость полёта", 10, 300, DEFAULT_FLY_SPEED, 66, function(val)
flySpeed = val
end)
local flyV3Btn = Instance.new("TextButton")
flyV3Btn.Size = UDim2.new(1, -28, 0, 44)
flyV3Btn.Position = UDim2.new(0, 14, 0, 134)
flyV3Btn.BackgroundColor3 = 
COL_BTN_DARK
flyV3Btn.Text = "Открыть Fly GUI V3"
flyV3Btn.TextColor3 = Color3.new(1, 1, 1)
flyV3Btn.Font = Enum.Font.GothamBold
flyV3Btn.TextSize = 15
flyV3Btn.ZIndex = 4
flyV3Btn.Parent = page2
local flyV3Corner = Instance.new("UICorner")
flyV3Corner.CornerRadius = UDim.new(0, 8)
flyV3Corner.Parent = flyV3Btn
flyV3Btn.MouseButton1Click:Connect(function()
if flyGuiV3Loaded then
flyV3Btn.Text = "Fly GUI V3 уже 
запущен!"
task.wait(1)
flyV3Btn.Text = "Fly GUI V3 (Активен)"
return
end
flyGuiV3Loaded = true
flyV3Btn.Text = "Загрузка..."
flyV3Btn.BackgroundColor3 = COL_ACTIVE
local ok = pcall(function()
loadstring(game:HttpGet("githubusercontent.com"))()
end)
if ok then
flyV3Btn.Text = "Fly GUI V3 (Активен)"
else
flyGuiV3Loaded = 
false
flyV3Btn.Text = "Ошибка загрузки"
flyV3Btn.BackgroundColor3 = COL_BTN_DARK
end
end)
-- ==========================================
-- СТРАНИЦА 3: Тролль (Touch Fling, Анти-флинг и сила флинга)
-- ==========================================
local flingBtn = Instance.new("TextButton")
flingBtn.Size = UDim2.new(0.5, -18, 0, 
44)
flingBtn.Position = UDim2.new(0, 14, 0, 8)
flingBtn.BackgroundColor3 = COL_BTN_DARK
flingBtn.Text = "Touch Fling: ВЫКЛ"
flingBtn.TextColor3 = Color3.new(1, 1, 1)
flingBtn.Font = Enum.Font.GothamBold
flingBtn.TextSize = 13
flingBtn.ZIndex = 4
flingBtn.Parent = page3
local flingCorner = Instance.new("UICorner")
flingCorner.CornerRadius = UDim.new(0, 8)
flingCorner.Parent = flingBtn
local antiFlingBtn = 
Instance.new("TextButton")
antiFlingBtn.Size = UDim2.new(0.5, -18, 0, 44)
antiFlingBtn.Position = UDim2.new(0.5, 4, 0, 8)
antiFlingBtn.BackgroundColor3 = COL_BTN_DARK
antiFlingBtn.Text = "Анти-флинг: ВЫКЛ"
antiFlingBtn.TextColor3 = Color3.new(1, 1, 1)
antiFlingBtn.Font = Enum.Font.GothamBold
antiFlingBtn.TextSize = 13
antiFlingBtn.ZIndex = 4
antiFlingBtn.Parent = page3
local antiFlingCorner = Instance.new("UICorner")
antiFlingCorner.CornerRadius = 
UDim.new(0, 8)
antiFlingCorner.Parent = antiFlingBtn
createSlider(page3, "Сила флинга", 1000, 100000, DEFAULT_FLING_POWER, 66, function(val)
flingPower = val
end)
local flingNote = Instance.new("TextLabel")
flingNote.Size = UDim2.new(1, -28, 0, 44)
flingNote.Position = UDim2.new(0, 14, 0, 126)
flingNote.BackgroundTransparency = 1
flingNote.Text = "Touch Fling отбрасывает игроков при 
касании.\nАнти-флинг отключает столкновения с другими игроками и защищает от отброса."
flingNote.TextColor3 = Color3.fromRGB(220, 180, 185)
flingNote.Font = Enum.Font.Gotham
flingNote.TextSize = 12
flingNote.TextWrapped = true
flingNote.TextXAlignment = Enum.TextXAlignment.Left
flingNote.ZIndex = 4
flingNote.Parent = page3
flingBtn.MouseButton1Click:Connect(function()
touchFlingEnabled = not touchFlingEnabled
flingBtn.Text = touchFlingEnabled and "Touch Fling: ВКЛ" or "Touch 
Fling: ВЫКЛ"
flingBtn.BackgroundColor3 = touchFlingEnabled and COL_ACTIVE or COL_BTN_DARK
end)
antiFlingBtn.MouseButton1Click:Connect(function()
antiFlingEnabled = not antiFlingEnabled
antiFlingBtn.Text = antiFlingEnabled and "Анти-флинг: ВКЛ" or "Анти-флинг: ВЫКЛ"
antiFlingBtn.BackgroundColor3 = antiFlingEnabled and COL_ACTIVE or COL_BTN_DARK
end)
-- 
==========================================
-- СТРАНИЦА 4: ESP (Игроки / Боты / Цвета) и Aimbot
-- ==========================================
local espPlayerBtn = Instance.new("TextButton")
espPlayerBtn.Size = UDim2.new(0.5, -18, 0, 34)
espPlayerBtn.Position = UDim2.new(0, 14, 0, 4)
espPlayerBtn.BackgroundColor3 = COL_BTN_DARK
espPlayerBtn.Text = "ESP Игроки: ВЫКЛ"
espPlayerBtn.TextColor3 = Color3.new(1, 1, 
1)
espPlayerBtn.Font = Enum.Font.GothamBold
espPlayerBtn.TextSize = 12
espPlayerBtn.ZIndex = 4
espPlayerBtn.Parent = page4
local espPlayerCorner = Instance.new("UICorner")
espPlayerCorner.CornerRadius = UDim.new(0, 8)
espPlayerCorner.Parent = espPlayerBtn
local espBotBtn = Instance.new("TextButton")
espBotBtn.Size = UDim2.new(0.5, -18, 0, 34)
espBotBtn.Position = UDim2.new(0.5, 4, 0, 4)
espBotBtn.BackgroundColor3 = 
COL_BTN_DARK
espBotBtn.Text = "ESP Боты: ВЫКЛ"
espBotBtn.TextColor3 = Color3.new(1, 1, 1)
espBotBtn.Font = Enum.Font.GothamBold
espBotBtn.TextSize = 12
espBotBtn.ZIndex = 4
espBotBtn.Parent = page4
local espBotCorner = Instance.new("UICorner")
espBotCorner.CornerRadius = UDim.new(0, 8)
espBotCorner.Parent = espBotBtn
local colorPresets = {
{name = "Красный", col = Color3.fromRGB(255, 45, 45)},
{name = "Зелёный", col = Color3.fromRGB(45, 225, 
85)},
{name = "Синий",   col = Color3.fromRGB(50, 145, 255)},
{name = "Жёлтый",  col = Color3.fromRGB(255, 215, 40)},
{name = "Фиолет.", col = Color3.fromRGB(185, 65, 255)},
{name = "Белый",   col = Color3.fromRGB(245, 245, 245)}
}
local playerColIndex = 1
local botColIndex = 2
local playerColorBtn = Instance.new("TextButton")
playerColorBtn.Size = UDim2.new(0.5, -18, 0, 30)
playerColorBtn.Position = UDim2.new(0, 14, 0, 44)
playerColorBtn.BackgroundColor3 = COL_BTN_DARK
playerColorBtn.Text = "Цвет игроков: Красный"
playerColorBtn.TextColor3 = playerEspColor
playerColorBtn.Font = Enum.Font.GothamBold
playerColorBtn.TextSize = 11
playerColorBtn.ZIndex = 4
playerColorBtn.Parent = page4
local pColCorner = Instance.new("UICorner")
pColCorner.CornerRadius = UDim.new(0, 7)
pColCorner.Parent = playerColorBtn
local botColorBtn = 
Instance.new("TextButton")
botColorBtn.Size = UDim2.new(0.5, -18, 0, 30)
botColorBtn.Position = UDim2.new(0.5, 4, 0, 44)
botColorBtn.BackgroundColor3 = COL_BTN_DARK
botColorBtn.Text = "Цвет ботов: Зелёный"
botColorBtn.TextColor3 = botEspColor
botColorBtn.Font = Enum.Font.GothamBold
botColorBtn.TextSize = 11
botColorBtn.ZIndex = 4
botColorBtn.Parent = page4
local bColCorner = Instance.new("UICorner")
bColCorner.CornerRadius = 
UDim.new(0, 7)
bColCorner.Parent = botColorBtn
local aimbotBtn = Instance.new("TextButton")
aimbotBtn.Size = UDim2.new(0.38, -12, 0, 36)
aimbotBtn.Position = UDim2.new(0, 14, 0, 84)
aimbotBtn.BackgroundColor3 = COL_BTN_DARK
aimbotBtn.Text = "Aimbot: ВЫКЛ"
aimbotBtn.TextColor3 = Color3.new(1, 1, 1)
aimbotBtn.Font = Enum.Font.GothamBold
aimbotBtn.TextSize = 12
aimbotBtn.ZIndex = 4
aimbotBtn.Parent = page4
local aimCorner = Instance.new("UICorner")
aimCorner.CornerRadius = UDim.new(0, 8)
aimCorner.Parent = aimbotBtn
local aimModeBtn = Instance.new("TextButton")
aimModeBtn.Size = UDim2.new(0.31, -8, 0, 36)
aimModeBtn.Position = UDim2.new(0.38, 6, 0, 84)
aimModeBtn.BackgroundColor3 = COL_BTN_DARK
aimModeBtn.Text = "Режим: Зажим"
aimModeBtn.TextColor3 = Color3.new(1, 1, 1)
aimModeBtn.Font = Enum.Font.GothamBold
aimModeBtn.TextSize = 11
aimModeBtn.ZIndex = 4
aimModeBtn.Parent = page4
local aimModeCorner = Instance.new("UICorner")
aimModeCorner.CornerRadius = UDim.new(0, 8)
aimModeCorner.Parent = aimModeBtn
local aimPartBtn = Instance.new("TextButton")
aimPartBtn.Size = UDim2.new(0.31, -12, 0, 36)
aimPartBtn.Position = UDim2.new(0.69, 2, 0, 84)
aimPartBtn.BackgroundColor3 = COL_BTN_DARK
aimPartBtn.Text = "Цель: Голова"
aimPartBtn.TextColor3 = 
Color3.new(1, 1, 1)
aimPartBtn.Font = Enum.Font.GothamBold
aimPartBtn.TextSize = 11
aimPartBtn.ZIndex = 4
aimPartBtn.Parent = page4
local aimPartCorner = Instance.new("UICorner")
aimPartCorner.CornerRadius = UDim.new(0, 8)
aimPartCorner.Parent = aimPartBtn
createSlider(page4, "Радиус Aimbot (FOV)", 40, 600, aimFov, 128, function(val)
aimFov = val
end)
local aimNote = Instance.new("TextLabel")
aimNote.Size = UDim2.new(1, -28, 0, 30)
aimNote.Position = UDim2.new(0, 14, 0, 174)
aimNote.BackgroundTransparency = 1
aimNote.Text = "Режим 'Зажим': держите ПКМ или палец. Режим 'Авто': наводится сам без зажатия.\nПоддерживает и камеру, и стрельбу по курсору."
aimNote.TextColor3 = Color3.fromRGB(220, 180, 185)
aimNote.Font = Enum.Font.Gotham
aimNote.TextSize = 11
aimNote.TextWrapped = true
aimNote.TextXAlignment = Enum.TextXAlignment.Left
aimNote.ZIndex = 4
aimNote.Parent = page4
espPlayerBtn.MouseButton1Click:Connect(function()
espPlayersEnabled = not espPlayersEnabled
espPlayerBtn.Text = espPlayersEnabled and "ESP Игроки: ВКЛ" or "ESP Игроки: ВЫКЛ"
espPlayerBtn.BackgroundColor3 = espPlayersEnabled and COL_ACTIVE or COL_BTN_DARK
end)
espBotBtn.MouseButton1Click:Connect(function()
espBotsEnabled = not espBotsEnabled
espBotBtn.Text = espBotsEnabled and "ESP Боты: ВКЛ" or "ESP Боты: ВЫКЛ"
espBotBtn.BackgroundColor3 = espBotsEnabled and COL_ACTIVE or COL_BTN_DARK
end)
playerColorBtn.MouseButton1Click:Connect(function()
playerColIndex = (playerColIndex % #colorPresets) + 1
local preset = colorPresets[playerColIndex]
playerEspColor = preset.col
playerColorBtn.Text = "Цвет игроков: " .. preset.name
playerColorBtn.TextColor3 = preset.col
end)
botColorBtn.MouseButton1Click:Connect(function()
botColIndex = (botColIndex % #colorPresets) + 1
local preset = colorPresets[botColIndex]
botEspColor = preset.col
botColorBtn.Text = "Цвет ботов: " .. preset.name
botColorBtn.TextColor3 = preset.col
end)
aimbotBtn.MouseButton1Click:Connect(function()
aimbotEnabled = not aimbotEnabled
aimbotBtn.Text = aimbotEnabled and "Aimbot: ВКЛ" or "Aimbot: 
ВЫКЛ"
aimbotBtn.BackgroundColor3 = aimbotEnabled and COL_ACTIVE or COL_BTN_DARK
if not aimbotEnabled then
currentAimTarget = nil
end
end)
aimModeBtn.MouseButton1Click:Connect(function()
aimAlwaysOn = not aimAlwaysOn
aimModeBtn.Text = aimAlwaysOn and "Режим: Авто" or "Режим: Зажим"
aimModeBtn.BackgroundColor3 = aimAlwaysOn and COL_ACCENT or COL_BTN_DARK
end)
aimPartBtn.MouseButton1Click:Connect(function()
if aimPartName == "Head" then
aimPartName = "HumanoidRootPart"
aimPartBtn.Text = "Цель: Тело"
else
aimPartName = "Head"
aimPartBtn.Text = "Цель: Голова"
end
end)
-- ==========================================
-- СТРАНИЦА 5: Настройка размера меню (Ширина и Длина отдельно)
-- ==========================================
local function applyMenuSize()
if not isMinimized then
mainFrame.Size = UDim2.new(0, menuWidth, 0, menuHeight)
end
end
local widthTitle = Instance.new("TextLabel")
widthTitle.Size = UDim2.new(1, -28, 0, 20)
widthTitle.Position = UDim2.new(0, 14, 0, 6)
widthTitle.BackgroundTransparency = 1
widthTitle.Text = "Ширина меню: " .. menuWidth .. " px"
widthTitle.TextColor3 = 
Color3.new(1, 1, 1)
widthTitle.Font = Enum.Font.GothamBold
widthTitle.TextSize = 13
widthTitle.TextXAlignment = Enum.TextXAlignment.Left
widthTitle.ZIndex = 4
widthTitle.Parent = page5
local widthMinusBtn = Instance.new("TextButton")
widthMinusBtn.Size = UDim2.new(0.5, -18, 0, 36)
widthMinusBtn.Position = UDim2.new(0, 14, 0, 28)
widthMinusBtn.BackgroundColor3 = COL_BTN_DARK
widthMinusBtn.Text = "Ширина - (Уменьшить)"
widthMinusBtn.TextColor3 = Color3.new(1, 1, 1)
widthMinusBtn.Font = Enum.Font.GothamBold
widthMinusBtn.TextSize = 12
widthMinusBtn.ZIndex = 4
widthMinusBtn.Parent = page5
local wMinCorner = Instance.new("UICorner")
wMinCorner.CornerRadius = UDim.new(0, 8)
wMinCorner.Parent = widthMinusBtn
local widthPlusBtn = Instance.new("TextButton")
widthPlusBtn.Size = UDim2.new(0.5, -18, 0, 36)
widthPlusBtn.Position = 
UDim2.new(0.5, 4, 0, 28)
widthPlusBtn.BackgroundColor3 = COL_ACCENT
widthPlusBtn.Text = "Ширина + (Увеличить)"
widthPlusBtn.TextColor3 = Color3.new(1, 1, 1)
widthPlusBtn.Font = Enum.Font.GothamBold
widthPlusBtn.TextSize = 12
widthPlusBtn.ZIndex = 4
widthPlusBtn.Parent = page5
local wPlusCorner = Instance.new("UICorner")
wPlusCorner.CornerRadius = UDim.new(0, 8)
wPlusCorner.Parent = widthPlusBtn
local heightTitle = 
Instance.new("TextLabel")
heightTitle.Size = UDim2.new(1, -28, 0, 20)
heightTitle.Position = UDim2.new(0, 14, 0, 76)
heightTitle.BackgroundTransparency = 1
heightTitle.Text = "Длина (высота) меню: " .. menuHeight .. " px"
heightTitle.TextColor3 = Color3.new(1, 1, 1)
heightTitle.Font = Enum.Font.GothamBold
heightTitle.TextSize = 13
heightTitle.TextXAlignment = Enum.TextXAlignment.Left
heightTitle.ZIndex = 4
heightTitle.Parent = page5
local heightMinusBtn = Instance.new("TextButton")
heightMinusBtn.Size = UDim2.new(0.5, -18, 0, 36)
heightMinusBtn.Position = UDim2.new(0, 14, 0, 98)
heightMinusBtn.BackgroundColor3 = COL_BTN_DARK
heightMinusBtn.Text = "Длина - (Уменьшить)"
heightMinusBtn.TextColor3 = Color3.new(1, 1, 1)
heightMinusBtn.Font = Enum.Font.GothamBold
heightMinusBtn.TextSize = 12
heightMinusBtn.ZIndex = 4
heightMinusBtn.Parent = page5
local hMinCorner = Instance.new("UICorner")
hMinCorner.CornerRadius = UDim.new(0, 8)
hMinCorner.Parent = heightMinusBtn
local heightPlusBtn = Instance.new("TextButton")
heightPlusBtn.Size = UDim2.new(0.5, -18, 0, 36)
heightPlusBtn.Position = UDim2.new(0.5, 4, 0, 98)
heightPlusBtn.BackgroundColor3 = COL_ACCENT
heightPlusBtn.Text = "Длина + (Увеличить)"
heightPlusBtn.TextColor3 = Color3.new(1, 1, 1)
heightPlusBtn.Font = Enum.Font.GothamBold
heightPlusBtn.TextSize = 12
heightPlusBtn.ZIndex = 4
heightPlusBtn.Parent = page5
local hPlusCorner = Instance.new("UICorner")
hPlusCorner.CornerRadius = UDim.new(0, 8)
hPlusCorner.Parent = heightPlusBtn
local resetSizeBtn = Instance.new("TextButton")
resetSizeBtn.Size = UDim2.new(1, -28, 0, 36)
resetSizeBtn.Position = UDim2.new(0, 14, 0, 150)
resetSizeBtn.BackgroundColor3 = COL_BTN_DARK
resetSizeBtn.Text = "Сбросить размер по умолчанию"
resetSizeBtn.TextColor3 = Color3.new(1, 1, 1)
resetSizeBtn.Font = Enum.Font.GothamBold
resetSizeBtn.TextSize = 13
resetSizeBtn.ZIndex = 4
resetSizeBtn.Parent = page5
local rSizeCorner = Instance.new("UICorner")
rSizeCorner.CornerRadius = UDim.new(0, 8)
rSizeCorner.Parent = resetSizeBtn
widthMinusBtn.MouseButton1Click:Connect(function()
menuWidth = math.max(360, menuWidth - 30)
widthTitle.Text = "Ширина меню: " .. menuWidth .. " px"
applyMenuSize()
end)
widthPlusBtn.MouseButton1Click:Connect(function()
menuWidth = math.min(800, menuWidth + 30)
widthTitle.Text = "Ширина меню: " .. menuWidth .. " px"
applyMenuSize()
end)
heightMinusBtn.MouseButton1Click:Connect(function()
menuHeight = math.max(250, menuHeight - 25)
heightTitle.Text = "Длина (высота) меню: " .. menuHeight .. " px"
applyMenuSize()
end)
heightPlusBtn.MouseButton1Click:Connect(function()
menuHeight = math.min(650, menuHeight + 25)
heightTitle.Text = "Длина (высота) меню: " .. menuHeight .. " px"
applyMenuSize()
end)
resetSizeBtn.MouseButton1Click:Connect(function()
menuWidth = DEFAULT_MENU_WIDTH
menuHeight = DEFAULT_MENU_HEIGHT
widthTitle.Text = "Ширина меню: " .. menuWidth .. " px"
heightTitle.Text = "Длина (высота) меню: " .. menuHeight .. " px"
applyMenuSize()
end)
-- ==========================================
-- ЛОГИКА РАБОТЫ ВСЕХ ФУНКЦИЙ
-- ==========================================
-- 1. Встроенный Fly
local bodyVelocity, bodyGyro
local function stopFly()
flyEnabled = false
flyBtn.Text = "Встроенный Fly: ВЫКЛ"
flyBtn.BackgroundColor3 = COL_ACCENT
if bodyVelocity then bodyVelocity:Destroy() bodyVelocity = nil end
if bodyGyro then bodyGyro:Destroy() bodyGyro = nil end
local char = player.Character
if char and char:FindFirstChildOfClass("Humanoid") then
char:FindFirstChildOfClass("Humanoid").PlatformStand = false
end
end
local function startFly()
local char = player.Character
local root = char and char:FindFirst
Child("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not root or not hum then return end
flyEnabled = true
flyBtn.Text = "Встроенный Fly: ВКЛ"
flyBtn.BackgroundColor3 = COL_ACTIVE
hum.PlatformStand = true
bodyGyro = Instance.new("BodyGyro")
bodyGyro.P = 9e4
bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
bodyGyro.CFrame = root.CFrame
bodyGyro.Parent = root
bodyVelocity = Instance.new("BodyVelocity")
bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
bodyVelocity.Velocity = Vector3.zero
bodyVelocity.Parent = root
end
flyBtn.MouseButton1Click:Connect(function()
if flyEnabled then stopFly() else startFly() end
end)
player.CharacterAdded:Connect(function()
if flyEnabled then stopFly() end
end)
-- 2. Click TP
UserInputService.InputBeg
an:Connect(function(input, gameProcessed)
if gameProcessed then return end
if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and clickTpEnabled and mouse.Target then
local char = player.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
if root then
root.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
end
end
end)
-- 3. ESP (Игроки и Боты)
local function clearAllEsp()
for model, hl in pairs(espHighlights) do
if hl then hl:Destroy() end
espHighlights[model] = nil
end
end
task.spawn(function()
while task.wait(0.4) do
if not screenGui or not screenGui.Parent then
clearAllEsp()
break
end
if not espPlayersEnabled and not espBotsEnabled then
clearAllEsp()
continue
end
local activeModels = {}
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("Humanoid") and obj.Health > 0 then
local model = obj.Parent
if model and model:IsA("Model") and model ~= player.Character then
local plr = Players:GetPlayerFromCharacter(model)
if plr and espPlayersEnabled then
activeModels[model] = playerEspColor
elseif not plr and espBotsEnabled 
then
activeModels[model] = botEspColor
end
end
end
end
for model, hl in pairs(espHighlights) do
if not activeModels[model] or not model.Parent then
if hl then hl:Destroy() end
espHighlights[model] = nil
end
end
for model, color in pairs(activeModels) do
local hl = espHighlights[model]
if not hl or not hl.Parent then
hl = Instance.new("Highlight")
hl.FillTransparency = 0.55
hl.OutlineTransparency = 0
hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
hl.Parent = model
espHighlights[model] = hl
end
hl.FillColor = color
hl.OutlineColor = color
end
end
end)
-- 4. Aimbot (Камера + Подмена Mouse.Hit / Mouse.Target)
local isAimHolding = false
UserInputService.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
isAimHolding = true
end
end)
UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
isAimHolding = false
end
end)
local function getClosestAimTarget()
local cam = workspace.CurrentCamera
if not cam then return nil end
local bestPart = nil
local shortestDist = aimFov
local center = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
local myChar = player.Character
for _, obj in ipairs(workspace:GetDescendants()) do
if obj:IsA("Humanoid") and obj.Health > 0 then
local model = obj.Parent
if model and model:IsA("Model") and model ~= myChar then
local rootPart = model:FindFirstChil
d("HumanoidRootPart")
local targetPart = model:FindFirstChild(aimPartName) or rootPart
if rootPart and targetPart then
local dist3D = (targetPart.Position - cam.CFrame.Position).Magnitude
if dist3D <= 1000 then
local screenPos, onScreen = cam:WorldToViewportPoint(targetPart.Position)
if onScreen and screenPos.Z > 0 then
local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
if dist2D <= shortestDist then
shortestDist = dist2D
bestPart = targetPart
end
end
end
end
end
end
end
return bestPart
end
-- Подмена Mouse.Hit и Mouse.Target для игр, где пули летят в курсор
pcall(function()
if hookmetamethod and getnamecallmethod then
local oldIndex
oldIndex = hookmetamethod(game, 
"__index", function(self, key)
if self == mouse and aimbotEnabled and currentAimTarget and (isAimHolding or aimAlwaysOn) then
if key == "Hit" then
return currentAimTarget.CFrame
elseif key == "Target" then
return currentAimTarget
end
end
return oldIndex(self, key)
end)
end
end)
-- 5. Основной цикл: Noclip, Анти-флинг, Скорость/Прыжок, Fly и Aimbot
RunService.Stepped:Connect(function()
local char = player.Character
if noclipEnabled and char then
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") and part.CanCollide then
part.CanCollide = false
end
end
end
if antiFlingEnabled then
for _, plr in ipairs(Players:GetPlayers()) do
if plr ~= player and plr.Character then
for _, part in ipairs(plr.Ch
aracter:GetDescendants()) do
if part:IsA("BasePart") then
part.CanCollide = false
end
end
end
end
end
end)
pcall(function()
RunService:UnbindFromRenderStep("CustomAimbotStep")
end)
RunService:BindToRenderStep("CustomAimbotStep", Enum.RenderPriority.Last.Value + 100, function()
if not screenGui or not screenGui.Parent then
pcall(function()
RunService:UnbindFromRenderStep("CustomAimbotStep")
end)
return
end
if aimbotEnabled and (isAimHolding or aimAlwaysOn) then
local target = getClosestAimTarget()
currentAimTarget = target
local cam = workspace.CurrentCamera
if target and cam then
cam.CFrame = CFrame.lookAt(cam.CFrame.Position, 
target.Position)
end
else
currentAimTarget = nil
end
end)
RunService.Heartbeat:Connect(function()
local char = player.Character
if not char then return end
local hum = char:FindFirstChildOfClass("Humanoid")
local root = char:FindFirstChild("HumanoidRootPart")
if hum then
hum.WalkSpeed = appliedSpeed
hum.UseJumpPower = true
hum.JumpPower = appliedJump
end
if flyEnabled and root and hum and bodyVelocity and bodyGyro then
local moveDir = hum.MoveDirection
local camCF = camera.CFrame
local moveVec = Vector3.zero
if moveDir.Magnitude > 0 then
local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
local flatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit end
if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit end
moveVec = (camCF.LookVector * moveDir:Dot(flatLook)) + (camCF.RightVector * moveDir:Dot(flatRight))
end
bodyVelocity.Velocity = moveVec * flySpeed
bodyGyro.CFrame = camCF
end
if touchFlingEnabled and root and not flyEnabled then
local oldVel = root.AssemblyLinearVelocity
root.AssemblyLinearVelocity = oldVel * 10000 + Vector3.new(0, flingPower, 0)
RunService.RenderStepped:Wait()
if root and root.Parent then
root.AssemblyLinearVelocity = oldVel
end
end
end)
