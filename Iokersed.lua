local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local ESPEnabled = false
local SelectedRarity = "All"
local ESPCache = {}

local RarityColors = {
    All       = Color3.fromRGB(255, 255, 255),
    Common    = Color3.fromRGB(180, 180, 180),
    Uncommon  = Color3.fromRGB(80, 200, 80),
    Rare      = Color3.fromRGB(80, 140, 255),
    Epic      = Color3.fromRGB(180, 50, 255),
    Legendary = Color3.fromRGB(255, 190, 0),
}

local RarityRU = {
    All       = "Все",
    Common    = "Обычный",
    Uncommon  = "Необычный",
    Rare      = "Редкий",
    Epic      = "Эпический",
    Legendary = "Легендарный",
}

local SHOP_ITEMS = {}
local RARITIES = {}

pcall(function()
    local cfg = require(RS:FindFirstChild("ClothingConfig"))
    if type(cfg.RARITIES) == "table" then
        for k, v in pairs(cfg.RARITIES) do RARITIES[k] = v end
    end
    if type(cfg.SHOP_ITEMS) == "table" then
        for _, items in pairs(cfg.SHOP_ITEMS) do
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if type(item) == "table" then
                        local name = item.Name or item.name or item.ItemName
                        local rarity = item.Rarity or item.rarity or item.Type or "Common"
                        if name then SHOP_ITEMS[tostring(name)] = tostring(rarity) end
                    elseif type(item) == "string" then
                        SHOP_ITEMS[item] = "Common"
                    end
                end
            end
        end
    end
end)

pcall(function()
    local cfg = require(RS:FindFirstChild("TokyoClothingConfig"))
    if type(cfg.POOLS) == "table" then
        for _, items in pairs(cfg.POOLS) do
            if type(items) == "table" then
                for _, item in pairs(items) do
                    if type(item) == "table" then
                        local name = item.Name or item.name or item.ItemName
                        local rarity = item.Rarity or item.rarity or item.Type or "Common"
                        if name then SHOP_ITEMS[tostring(name)] = tostring(rarity) end
                    end
                end
            end
        end
    end
end)

local totalItems = 0
for _ in pairs(SHOP_ITEMS) do totalItems += 1 end
print("[ESP] Товаров: " .. totalItems)

local function getRarity(name)
    if SHOP_ITEMS[name] then return SHOP_ITEMS[name] end
    local nl = name:lower()
    for k, v in pairs(SHOP_ITEMS) do
        if k:lower() == nl then return v end
    end
    if nl:find("legendary") then return "Legendary"
    elseif nl:find("epic") then return "Epic"
    elseif nl:find("rare") then return "Rare"
    elseif nl:find("uncommon") then return "Uncommon"
    end
    return "Common"
end

local function getRarityColor(rarity)
    return RarityColors[rarity] or RarityColors.Common
end

local function getPart(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
    end
end

local function findItemName(obj)
    for k, v in pairs(obj:GetAttributes()) do
        local vStr = tostring(v)
        if SHOP_ITEMS[vStr] then return vStr end
        local kl = k:lower()
        if (kl:find("item") or kl:find("cloth") or kl:find("name") or kl:find("product")) and vStr ~= "" then
            return vStr
        end
    end
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("StringValue") then
            if SHOP_ITEMS[child.Value] then return child.Value end
            local nl = child.Name:lower()
            if (nl:find("item") or nl:find("cloth") or nl:find("name") or nl:find("product")) and child.Value ~= "" then
                return child.Value
            end
        end
    end
    if SHOP_ITEMS[obj.Name] then return obj.Name end
    return nil
end

local charSet = {}
local function rebuildCharCache()
    charSet = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then charSet[p.Character] = true end
    end
end
rebuildCharCache()

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(c) charSet[c] = true end)
end)
Players.PlayerRemoving:Connect(function(p)
    if p.Character then charSet[p.Character] = nil end
end)

local function isPlayerChar(obj)
    for char in pairs(charSet) do
        if obj:IsDescendantOf(char) then return true end
    end
    return false
end

local function makeLabel(part, rarityRU, itemName, color)
    local BB = Instance.new("BillboardGui")
    BB.Adornee = part
    BB.Size = UDim2.new(0, 180, 0, 60)
    BB.StudsOffset = Vector3.new(0, 5, 0)
    BB.AlwaysOnTop = true
    BB.MaxDistance = 9999
    BB.Parent = part

    local BG = Instance.new("Frame")
    BG.Size = UDim2.new(1, 0, 1, 0)
    BG.BackgroundColor3 = Color3.fromRGB(6, 6, 16)
    BG.BackgroundTransparency = 0.3
    BG.BorderSizePixel = 0
    BG.Parent = BB
    Instance.new("UICorner", BG).CornerRadius = UDim.new(0, 8)

    local Stroke = Instance.new("UIStroke", BG)
    Stroke.Color = color
    Stroke.Thickness = 2

    local RarityLbl = Instance.new("TextLabel")
    RarityLbl.Size = UDim2.new(1, -8, 0, 26)
    RarityLbl.Position = UDim2.new(0, 4, 0, 2)
    RarityLbl.BackgroundTransparency = 1
    RarityLbl.Text = rarityRU
    RarityLbl.TextColor3 = color
    RarityLbl.Font = Enum.Font.GothamBold
    RarityLbl.TextSize = 13
    RarityLbl.TextStrokeTransparency = 0.2
    RarityLbl.TextXAlignment = Enum.TextXAlignment.Center
    RarityLbl.ZIndex = 2
    RarityLbl.Parent = BG

    local NameLbl = Instance.new("TextLabel")
    NameLbl.Size = UDim2.new(1, -8, 0, 26)
    NameLbl.Position = UDim2.new(0, 4, 0, 30)
    NameLbl.BackgroundTransparency = 1
    NameLbl.Text = itemName
    NameLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    NameLbl.Font = Enum.Font.Gotham
    NameLbl.TextSize = 11
    NameLbl.TextStrokeTransparency = 0.3
    NameLbl.TextXAlignment = Enum.TextXAlignment.Center
    NameLbl.TextScaled = true
    NameLbl.ZIndex = 2
    NameLbl.Parent = BG

    return BB
end

local function makeHL(part, color)
    local HL = Instance.new("SelectionBox")
    HL.Adornee = part
    HL.Color3 = color
    HL.LineThickness = 0.05
    HL.SurfaceTransparency = 0.85
    HL.SurfaceColor3 = color
    HL.Parent = workspace
    return HL
end

local function clearAllESP()
    for _, data in pairs(ESPCache) do
        pcall(function() if data.bb then data.bb:Destroy() end end)
        pcall(function() if data.hl then data.hl:Destroy() end end)
    end
    ESPCache = {}
end

local function updateESP()
    if not ESPEnabled then
        for _, data in pairs(ESPCache) do
            pcall(function() if data.bb then data.bb.Enabled = false end end)
            pcall(function() if data.hl then data.hl.Visible = false end end)
        end
        return
    end

    rebuildCharCache()
    local found = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
        if isPlayerChar(obj) then continue end
        local itemName = findItemName(obj)
        if not itemName then continue end
        local rarity = getRarity(itemName)
        if SelectedRarity ~= "All" and rarity ~= SelectedRarity then continue end
        local part = getPart(obj)
        if not part then continue end
        found[obj] = { name = itemName, rarity = rarity, part = part }
    end

    if totalItems == 0 then
        local skip = {"продавец","барыга","цум","выход","вход","грузчик","сейф","battle pass","коробк","взять"}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if isPlayerChar(obj) then continue end
            if not (obj:IsA("Model") or obj:IsA("BasePart")) then continue end
            if found[obj] then continue end
            for _, sg in ipairs(obj:GetDescendants()) do
                if sg:IsA("SurfaceGui") or sg:IsA("BillboardGui") then
                    for _, tc in ipairs(sg:GetDescendants()) do
                        if tc:IsA("TextLabel") and tc.Text ~= "" and #tc.Text > 2 and not tonumber(tc.Text) then
                            local txt = tc.Text:lower()
                            local isSkip = false
                            for _, s in ipairs(skip) do
                                if txt:find(s) then isSkip = true break end
                            end
                            if not isSkip then
                                local part = getPart(obj)
                                if part then
                                    found[obj] = { name = tc.Text, rarity = getRarity(tc.Text), part = part }
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    for obj, data in pairs(ESPCache) do
        if not found[obj] then
            pcall(function() if data.bb then data.bb:Destroy() end end)
            pcall(function() if data.hl then data.hl:Destroy() end end)
            ESPCache[obj] = nil
        end
    end

    for obj, info in pairs(found) do
        local color = getRarityColor(info.rarity)
        local rarityRU = RarityRU[info.rarity] or info.rarity
        if ESPCache[obj] then
            pcall(function()
                local data = ESPCache[obj]
                if data.bb then data.bb.Enabled = true end
                if data.hl then data.hl.Visible = true end
            end)
        else
            local ok, bb = pcall(makeLabel, info.part, rarityRU, info.name, color)
            local ok2, hl = pcall(makeHL, info.part, color)
            if ok and ok2 then
                ESPCache[obj] = { bb = bb, hl = hl }
                obj.AncestryChanged:Connect(function()
                    if not obj:IsDescendantOf(game) then
                        pcall(function() bb:Destroy() end)
                        pcall(function() hl:Destroy() end)
                        ESPCache[obj] = nil
                    end
                end)
            end
        end
    end
end

-- =====================
-- GUI
-- =====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TsumESP"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ok = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not ok or not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

print("[ESP] GUI Parent: " .. tostring(ScreenGui.Parent))

-- Кнопка открыть
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 90, 0, 38)
OpenBtn.Position = UDim2.new(0, 10, 0, 150)
OpenBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 45)
OpenBtn.BackgroundTransparency = 0
OpenBtn.TextColor3 = Color3.fromRGB(200, 200, 255)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 14
OpenBtn.Text = "☰ ESP"
OpenBtn.AutoButtonColor = false
OpenBtn.ZIndex = 99
OpenBtn.Parent = ScreenGui
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 8)
local OBStroke = Instance.new("UIStroke", OpenBtn)
OBStroke.Color = Color3.fromRGB(80, 80, 160)
OBStroke.Thickness = 1.5

-- Главный фрейм
local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 250, 0, 430)
Frame.Position = UDim2.new(0, 110, 0, 100)
Frame.BackgroundColor3 = Color3.fromRGB(10, 10, 22)
Frame.BackgroundTransparency = 0.1
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.ZIndex = 50
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 14)
local FStroke = Instance.new("UIStroke", Frame)
FStroke.Color = Color3.fromRGB(70, 70, 140)
FStroke.Thickness = 2

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(22, 22, 46)
TitleBar.BorderSizePixel = 0
TitleBar.ZIndex = 51
TitleBar.Parent = Frame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 14)
local TBFix = Instance.new("Frame")
TBFix.Size = UDim2.new(1, 0, 0.5, 0)
TBFix.Position = UDim2.new(0, 0, 0.5, 0)
TBFix.BackgroundColor3 = Color3.fromRGB(22, 22, 46)
TBFix.BorderSizePixel = 0
TBFix.ZIndex = 51
TBFix.Parent = TitleBar

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -44, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "✦ Tsum ESP"
TitleLbl.TextColor3 = Color3.fromRGB(200, 200, 255)
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 15
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 52
TitleLbl.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 53
CloseBtn.Parent = TitleBar
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)

-- Статус
local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -20, 0, 22)
StatusLbl.Position = UDim2.new(0, 10, 0, 48)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Text = "📦 Товаров в конфиге: " .. totalItems
StatusLbl.TextColor3 = totalItems > 0 and Color3.fromRGB(80, 220, 80) or Color3.fromRGB(255, 100, 100)
StatusLbl.Font = Enum.Font.Gotham
StatusLbl.TextSize = 10
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.ZIndex = 51
StatusLbl.Parent = Frame

-- Разделитель
local Div = Instance.new("Frame")
Div.Size = UDim2.new(1, -20, 0, 1)
Div.Position = UDim2.new(0, 10, 0, 74)
Div.BackgroundColor3 = Color3.fromRGB(60, 60, 110)
Div.BorderSizePixel = 0
Div.ZIndex = 51
Div.Parent = Frame

-- ESP строка
local ESPRow = Instance.new("Frame")
ESPRow.Size = UDim2.new(1, -20, 0, 42)
ESPRow.Position = UDim2.new(0, 10, 0, 82)
ESPRow.BackgroundColor3 = Color3.fromRGB(20, 20, 40)
ESPRow.BackgroundTransparency = 0.2
ESPRow.BorderSizePixel = 0
ESPRow.ZIndex = 51
ESPRow.Parent = Frame
Instance.new("UICorner", ESPRow).CornerRadius = UDim.new(0, 10)

local ESPLbl = Instance.new("TextLabel")
ESPLbl.Size = UDim2.new(1, -50, 1, 0)
ESPLbl.Position = UDim2.new(0, 12, 0, 0)
ESPLbl.BackgroundTransparency = 1
ESPLbl.Text = "🔍 ESP"
ESPLbl.TextColor3 = Color3.fromRGB(210, 210, 255)
ESPLbl.Font = Enum.Font.GothamSemibold
ESPLbl.TextSize = 14
ESPLbl.TextXAlignment = Enum.TextXAlignment.Left
ESPLbl.ZIndex = 52
ESPLbl.Parent = ESPRow

local ESPDot = Instance.new("Frame")
ESPDot.Size = UDim2.new(0, 16, 0, 16)
ESPDot.Position = UDim2.new(1, -28, 0.5, -8)
ESPDot.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
ESPDot.BorderSizePixel = 0
ESPDot.ZIndex = 52
ESPDot.Parent = ESPRow
Instance.new("UICorner", ESPDot).CornerRadius = UDim.new(1, 0)

-- Кнопка поверх ESPRow
local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(1, 0, 1, 0)
ESPBtn.BackgroundTransparency = 1
ESPBtn.Text = ""
ESPBtn.ZIndex = 53
ESPBtn.Parent = ESPRow

-- Заголовок фильтра
local FilterLbl = Instance.new("TextLabel")
FilterLbl.Size = UDim2.new(1, -20, 0, 20)
FilterLbl.Position = UDim2.new(0, 10, 0, 134)
FilterLbl.BackgroundTransparency = 1
FilterLbl.Text = "ФИЛЬТР РЕДКОСТИ"
FilterLbl.TextColor3 = Color3.fromRGB(100, 100, 160)
FilterLbl.Font = Enum.Font.GothamBold
FilterLbl.TextSize = 10
FilterLbl.TextXAlignment = Enum.TextXAlignment.Left
FilterLbl.ZIndex = 51
FilterLbl.Parent = Frame

-- Кнопки редкостей
local rarityOrder = {"All","Common","Uncommon","Rare","Epic","Legendary"}
local rarityIcons = {All="⬡", Common="◈", Uncommon="◈", Rare="◈", Epic="◈", Legendary="★"}
local rarityBtns = {}

for i, r in ipairs(rarityOrder) do
    local col = RarityColors[r]
    local isActive = (r == "All")

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, -20, 0, 34)
    Btn.Position = UDim2.new(0, 10, 0, 156 + (i-1)*40)
    Btn.BackgroundColor3 = Color3.fromRGB(18, 18, 36)
    Btn.BackgroundTransparency = isActive and 0.1 or 0.5
    Btn.Text = ""
    Btn.AutoButtonColor = false
    Btn.ZIndex = 51
    Btn.Parent = Frame
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 9)

    local BS = Instance.new("UIStroke", Btn)
    BS.Color = col
    BS.Thickness = isActive and 2 or 1

    local BL = Instance.new("TextLabel")
    BL.Size = UDim2.new(1, -36, 1, 0)
    BL.Position = UDim2.new(0, 10, 0, 0)
    BL.BackgroundTransparency = 1
    BL.Text = rarityIcons[r] .. "  " .. (RarityRU[r] or r)
    BL.TextColor3 = col
    BL.Font = Enum.Font.GothamSemibold
    BL.TextSize = 12
    BL.TextXAlignment = Enum.TextXAlignment.Left
    BL.ZIndex = 52
    BL.Parent = Btn

    local BD = Instance.new("Frame")
    BD.Size = UDim2.new(0, 10, 0, 10)
    BD.Position = UDim2.new(1, -20, 0.5, -5)
    BD.BackgroundColor3 = isActive and Color3.fromRGB(50, 220, 90) or Color3.fromRGB(45, 45, 65)
    BD.BorderSizePixel = 0
    BD.ZIndex = 52
    BD.Parent = Btn
    Instance.new("UICorner", BD).CornerRadius = UDim.new(1, 0)

    rarityBtns[r] = { btn = Btn, stroke = BS, dot = BD }
end

-- =====================
-- ПЕРЕТАСКИВАНИЕ
-- =====================
local dragging, dragStart, frameStart = false, nil, nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStart = Frame.Position
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement or
        input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
        )
    end
end)

-- =====================
-- КНОПКИ
-- =====================
ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    local c = ESPEnabled and Color3.fromRGB(50, 220, 90) or Color3.fromRGB(200, 50, 50)
    ESPDot.BackgroundColor3 = c
    if ESPEnabled then
        updateESP()
    else
        for _, data in pairs(ESPCache) do
            pcall(function() if data.bb then data.bb.Enabled = false end end)
            pcall(function() if data.hl then data.hl.Visible = false end end)
        end
    end
end)

local function selectRarity(r)
    SelectedRarity = r
    for name, data in pairs(rarityBtns) do
        local active = (name == r)
        data.btn.BackgroundTransparency = active and 0.1 or 0.5
        data.stroke.Thickness = active and 2 or 1
        data.dot.BackgroundColor3 = active and Color3.fromRGB(50, 220, 90) or Color3.fromRGB(45, 45, 65)
    end
    if ESPEnabled then
        clearAllESP()
        updateESP()
    end
end

for r, data in pairs(rarityBtns) do
    data.btn.MouseButton1Click:Connect(function() selectRarity(r) end)
end

OpenBtn.MouseButton1Click:Connect(function()
    Frame.Visible = not Frame.Visible
    print("[ESP] Меню: " .. tostring(Frame.Visible))
end)

CloseBtn.MouseButton1Click:Connect(function()
    Frame.Visible = false
end)

-- =====================
-- ОБНОВЛЕНИЕ
-- =====================
local ticker = 0
RunService.Heartbeat:Connect(function(dt)
    ticker += dt
    if ticker >= 8 then
        ticker = 0
        if ESPEnabled then updateESP() end
    end
end)

print("[ESP] ✅ Готово! Кнопка слева на экране.")
