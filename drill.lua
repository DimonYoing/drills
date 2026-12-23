-- SWILL // Drill to Earth Core - v12 (save/teleport points)

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

if _G.SWILL_RUNNING then
    pcall(function() _G.SWILL_RUNNING = false end)
    task.wait(0.3)
end
_G.SWILL_RUNNING = true
local RUNNING = true

local LocalPlayer = Players.LocalPlayer
local waited = 0
while not LocalPlayer and waited < 30 do
    task.wait(0.5)
    waited = waited + 0.5
    LocalPlayer = Players.LocalPlayer
end
if not LocalPlayer then
    warn("[SWILL] LocalPlayer not found, abort")
    _G.SWILL_RUNNING = false
    return
end

local PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
waited = 0
while not PlayerGui and waited < 30 do
    task.wait(0.5)
    waited = waited + 0.5
    PlayerGui = LocalPlayer:FindFirstChild("PlayerGui")
end
if not PlayerGui then
    warn("[SWILL] PlayerGui not found, abort")
    _G.SWILL_RUNNING = false
    return
end

for _, g in ipairs(PlayerGui:GetChildren()) do
    if g.Name:find("SWILL") then
        pcall(function() g:Destroy() end)
    end
end
task.wait(0.2)

local CONFIG = {
    autoClick = false,
    clickDelay = 0.1,
    autoSell = false,
    sellInterval = 5,
    teleportToOre = false,
    oreScanRadius = 500,
    espOre = false,
    autoCollectLoot = false,
    collectRadius = 150,
    autoUpgrade = false,
    autoRebirth = false,
    antiAfk = true,
    speedEnabled = false,
    speedValue = 16,
    flyEnabled = false,
    flySpeed = 50,
    noclip = false,
}

-- Сохранённые точки
local SAVED_POINTS = {}
local POINTS_FILE = "swill_points.txt"

local function savePointsToFile()
    local lines = {}
    for i, p in ipairs(SAVED_POINTS) do
        table.insert(lines, string.format("%d|%s|%.2f|%.2f|%.2f", i, p.name, p.pos.X, p.pos.Y, p.pos.Z))
    end
    pcall(function()
        writefile(POINTS_FILE, table.concat(lines, "\n"))
    end)
end

local function loadPointsFromFile()
    pcall(function()
        if isfile and isfile(POINTS_FILE) then
            local content = readfile(POINTS_FILE)
            for line in content:gmatch("[^\n]+") do
                local idx, name, x, y, z = line:match("(%d+)|([^|]+)|([%-%d%.]+)|([%-%d%.]+)|([%-%d%.]+)")
                if name and x and y and z then
                    table.insert(SAVED_POINTS, {
                        name = name,
                        pos = Vector3.new(tonumber(x), tonumber(y), tonumber(z)),
                    })
                end
            end
        end
    end)
end

loadPointsFromFile()

local ScreenGui
local ok, err = pcall(function()
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "SWILL_DrillMenu"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = PlayerGui
end)
if not ok or not ScreenGui then
    warn("[SWILL] GUI create failed:", err)
    _G.SWILL_RUNNING = false
    return
end

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 460, 0, 520)
Main.Position = UDim2.new(0.5, -230, 0.5, -260)
Main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
local MC = Instance.new("UICorner") MC.CornerRadius = UDim.new(0, 14) MC.Parent = Main
local MS = Instance.new("UIStroke") MS.Color = Color3.fromRGB(45, 45, 70) MS.Thickness = 1.5 MS.Parent = Main

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
Header.BorderSizePixel = 0
Header.Parent = Main
local HC = Instance.new("UICorner") HC.CornerRadius = UDim.new(0, 14) HC.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 1, 0)
Title.Position = UDim2.new(0, 18, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SWILL // Drill to Earth Core"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -70, 0, 8)
MinBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
MinBtn.BorderSizePixel = 0
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = Header
local MinC = Instance.new("UICorner") MinC.CornerRadius = UDim.new(0, 7) MinC.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -36, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 30)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header
local CloseC = Instance.new("UICorner") CloseC.CornerRadius = UDim.new(0, 7) CloseC.Parent = CloseBtn

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 120, 1, -62)
Sidebar.Position = UDim2.new(0, 12, 0, 54)
Sidebar.BackgroundTransparency = 1
Sidebar.Parent = Main
local SideList = Instance.new("UIListLayout")
SideList.Padding = UDim.new(0, 6)
SideList.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -156, 1, -62)
Content.Position = UDim2.new(0, 144, 0, 54)
Content.BackgroundTransparency = 1
Content.Parent = Main

local pages = {}
local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 110)
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = Content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local function selectTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for _, b in ipairs(Sidebar:GetChildren()) do
        if b:IsA("TextButton") then
            local active = (b.Text == name)
            b.BackgroundColor3 = active and Color3.fromRGB(55, 90, 150) or Color3.fromRGB(25, 25, 35)
            b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 180, 200)
        end
    end
end

local function createTabButton(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(180, 180, 200)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = Sidebar
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
    return btn
end

local function toggle(parent, text, key, default)
    CONFIG[key] = default or false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 36)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = parent
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(225, 225, 240)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 44, 0, 22)
    sw.Position = UDim2.new(1, -56, 0.5, -11)
    sw.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    sw.BorderSizePixel = 0
    sw.Parent = btn
    local swc = Instance.new("UICorner") swc.CornerRadius = UDim.new(1, 0) swc.Parent = sw

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
    dot.BorderSizePixel = 0
    dot.Parent = sw
    local dotc = Instance.new("UICorner") dotc.CornerRadius = UDim.new(1, 0) dotc.Parent = dot

    local function refresh()
        if CONFIG[key] then
            sw.BackgroundColor3 = Color3.fromRGB(65, 130, 210)
            dot.Position = UDim2.new(1, -19, 0.5, -8)
            dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        else
            sw.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
            dot.Position = UDim2.new(0, 3, 0.5, -8)
            dot.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
        end
    end
    refresh()
    btn.MouseButton1Click:Connect(function() CONFIG[key] = not CONFIG[key] refresh() end)
end

local function slider(parent, text, key, min, max, default, suffix)
    CONFIG[key] = default
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 58)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 36)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(0, 9) fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 22)
    lbl.Position = UDim2.new(0, 14, 0, 5)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default) .. (suffix or "")
    lbl.TextColor3 = Color3.fromRGB(225, 225, 240)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -28, 0, 6)
    bar.Position = UDim2.new(0, 14, 0, 38)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local bc = Instance.new("UICorner") bc.CornerRadius = UDim.new(1, 0) bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(65, 130, 210)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fillc = Instance.new("UICorner") fillc.CornerRadius = UDim.new(1, 0) fillc.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(fill.Size.X.Scale, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    local kc = Instance.new("UICorner") kc.CornerRadius = UDim.new(1, 0) kc.Parent = knob

    local dragging = false
    local function setFromX(x)
        local abs = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        local t = math.clamp((x - abs) / w, 0, 1)
        local val = math.floor(min + (max - min) * t)
        CONFIG[key] = val
        fill.Size = UDim2.new(t, 0, 1, 0)
        knob.Position = UDim2.new(t, -7, 0.5, -7)
        lbl.Text = text .. ": " .. tostring(val) .. (suffix or "")
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true setFromX(input.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
end

local function button(parent, text, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = color or Color3.fromRGB(40, 70, 120)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.Parent = parent
    local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 9) c.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local pDig = createPage("Копание")
local pLoot = createPage("Лут")
local pChar = createPage("Персонаж")
local pPoints = createPage("Точки")
local pMisc = createPage("Разное")

createTabButton("Копание")
createTabButton("Лут")
createTabButton("Персонаж")
createTabButton("Точки")
createTabButton("Разное")

toggle(pDig, "Auto Click (копать)", "autoClick", false)
toggle(pDig, "Teleport to Ore", "teleportToOre", false)
slider(pDig, "Scan Radius", "oreScanRadius", 50, 2000, 500, " studs")
toggle(pDig, "ESP Ore", "espOre", false)

toggle(pLoot, "Auto Collect Loot", "autoCollectLoot", false)
slider(pLoot, "Collect Radius", "collectRadius", 10, 2000, 150, " studs")
toggle(pLoot, "Auto Sell", "autoSell", false)
slider(pLoot, "Sell Interval", "sellInterval", 1, 30, 5, " сек")
toggle(pLoot, "Auto Upgrade", "autoUpgrade", false)
toggle(pLoot, "Auto Rebirth", "autoRebirth", false)

toggle(pChar, "Anti AFK", "antiAfk", true)
toggle(pChar, "Speed Hack", "speedEnabled", false)
slider(pChar, "Speed Value", "speedValue", 16, 300, 16, "")
toggle(pChar, "Fly", "flyEnabled", false)
slider(pChar, "Fly Speed", "flySpeed", 10, 300, 50, "")
toggle(pChar, "Noclip", "noclip", false)

-- ===== ТОЧКИ =====
local pointsContainer = Instance.new("Frame")
pointsContainer.Size = UDim2.new(1, 0, 0, 0)
pointsContainer.BackgroundTransparency = 1
pointsContainer.AutomaticSize = Enum.AutomaticSize.Y
pointsContainer.Parent = pPoints
local pointsLayout = Instance.new("UIListLayout")
pointsLayout.Padding = UDim.new(0, 6)
pointsLayout.SortOrder = Enum.SortOrder.LayoutOrder
pointsLayout.Parent = pointsContainer

local function refreshPointsList()
    for _, c in ipairs(pointsContainer:GetChildren()) do
        if c:IsA("TextButton") or c:IsA("Frame") then
            c:Destroy()
        end
    end
    if #SAVED_POINTS == 0 then
        local empty = Instance.new("TextLabel")
        empty.Size = UDim2.new(1, 0, 0, 30)
        empty.BackgroundTransparency = 1
        empty.Text = "Нет сохранённых точек"
        empty.TextColor3 = Color3.fromRGB(130, 130, 150)
        empty.Font = Enum.Font.Gotham
        empty.TextSize = 12
        empty.Parent = pointsContainer
        return
    end
    for i, p in ipairs(SAVED_POINTS) do
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 38)
        row.BackgroundColor3 = Color3.fromRGB(25, 25, 36)
        row.BorderSizePixel = 0
        row.Parent = pointsContainer
        local rc = Instance.new("UICorner") rc.CornerRadius = UDim.new(0, 8) rc.Parent = row

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, -110, 1, 0)
        nameLbl.Position = UDim2.new(0, 12, 0, 0)
        nameLbl.BackgroundTransparency = 1
        nameLbl.Text = p.name
        nameLbl.TextColor3 = Color3.fromRGB(220, 220, 240)
        nameLbl.Font = Enum.Font.Gotham
        nameLbl.TextSize = 12
        nameLbl.TextXAlignment = Enum.TextXAlignment.Left
        nameLbl.Parent = row

        local tpBtn = Instance.new("TextButton")
        tpBtn.Size = UDim2.new(0, 40, 0, 26)
        tpBtn.Position = UDim2.new(1, -92, 0.5, -13)
        tpBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 60)
        tpBtn.BorderSizePixel = 0
        tpBtn.Text = "TP"
        tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        tpBtn.Font = Enum.Font.GothamBold
        tpBtn.TextSize = 11
        tpBtn.Parent = row
        local tpc = Instance.new("UICorner") tpc.CornerRadius = UDim.new(0, 6) tpc.Parent = tpBtn
        tpBtn.MouseButton1Click:Connect(function()
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = CFrame.new(p.pos)
            end
        end)

        local delBtn = Instance.new("TextButton")
        delBtn.Size = UDim2.new(0, 40, 0, 26)
        delBtn.Position = UDim2.new(1, -46, 0.5, -13)
        delBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 40)
        delBtn.BorderSizePixel = 0
        delBtn.Text = "X"
        delBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
        delBtn.Font = Enum.Font.GothamBold
        delBtn.TextSize = 11
        delBtn.Parent = row
        local delc = Instance.new("UICorner") delc.CornerRadius = UDim.new(0, 6) delc.Parent = delBtn
        delBtn.MouseButton1Click:Connect(function()
            table.remove(SAVED_POINTS, i)
            savePointsToFile()
            refreshPointsList()
        end)
    end
end

local saveRow = Instance.new("Frame")
saveRow.Size = UDim2.new(1, 0, 0, 40)
saveRow.BackgroundColor3 = Color3.fromRGB(25, 25, 36)
saveRow.BorderSizePixel = 0
saveRow.Parent = pPoints
local src = Instance.new("UICorner") src.CornerRadius = UDim.new(0, 9) src.Parent = saveRow

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(1, -90, 1, -8)
nameBox.Position = UDim2.new(0, 10, 0, 4)
nameBox.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
nameBox.BorderSizePixel = 0
nameBox.Text = "Точка"
nameBox.TextColor3 = Color3.fromRGB(220, 220, 240)
nameBox.Font = Enum.Font.Gotham
nameBox.TextSize = 12
nameBox.PlaceholderText = "Название точки"
nameBox.Parent = saveRow
local nbc = Instance.new("UICorner") nbc.CornerRadius = UDim.new(0, 6) nbc.Parent = nameBox

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(0, 70, 0, 32)
saveBtn.Position = UDim2.new(1, -76, 0.5, -16)
saveBtn.BackgroundColor3 = Color3.fromRGB(40, 90, 60)
saveBtn.BorderSizePixel = 0
saveBtn.Text = "СОХР."
saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 11
saveBtn.Parent = saveRow
local sbc = Instance.new("UICorner") sbc.CornerRadius = UDim.new(0, 6) sbc.Parent = saveBtn

saveBtn.MouseButton1Click:Connect(function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local nm = nameBox.Text
    if not nm or nm == "" then nm = "Точка " .. (#SAVED_POINTS + 1) end
    table.insert(SAVED_POINTS, { name = nm, pos = hrp.Position })
    savePointsToFile()
    refreshPointsList()
end)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, 0, 0, 22)
hint.BackgroundTransparency = 1
hint.Text = "Введи название, нажми СОХР. — точка запишется на текущей позиции"
hint.TextColor3 = Color3.fromRGB(120, 120, 140)
hint.Font = Enum.Font.Gotham
hint.TextSize = 10
hint.TextWrapped = true
hint.Parent = pPoints

refreshPointsList()
-- Переставляем порядок: сохранение сверху, список ниже
saveRow.LayoutOrder = 0
hint.LayoutOrder = 1
pointsContainer.LayoutOrder = 2

-- ===== РАЗНОЕ =====
button(pMisc, "TP к буру", function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local best, bestDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("drill") or obj.Name:lower():find("bore") or obj.Name:lower():find("machine")) then
            local d = (obj.Position - hrp.Position).Magnitude
            if d < bestDist then bestDist = d best = obj end
        end
    end
    if best then hrp.CFrame = CFrame.new(best.Position + Vector3.new(0, 4, 0)) end
end)
button(pMisc, "TP вверх на 50", function()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.CFrame = hrp.CFrame + Vector3.new(0, 50, 0) end
end)
button(pMisc, "Респавн", function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end
end)

selectTab("Копание")

local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.new(0, 56, 0, 56)
FloatBtn.Position = UDim2.new(0.5, -28, 0.5, -28)
FloatBtn.BackgroundColor3 = Color3.fromRGB(65, 130, 210)
FloatBtn.BorderSizePixel = 0
FloatBtn.Text = "S"
FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 22
FloatBtn.Visible = false
FloatBtn.Active = true
FloatBtn.Parent = ScreenGui
local FBC = Instance.new("UICorner") FBC.CornerRadius = UDim.new(1, 0) FBC.Parent = FloatBtn

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(FloatBtn, FloatBtn)

MinBtn.MouseButton1Click:Connect(function() Main.Visible = false FloatBtn.Visible = true end)
FloatBtn.MouseButton1Click:Connect(function() Main.Visible = true FloatBtn.Visible = false end)

CloseBtn.MouseButton1Click:Connect(function()
    RUNNING = false
    _G.SWILL_RUNNING = false
    for k in pairs(CONFIG) do
        if type(CONFIG[k]) == "boolean" then CONFIG[k] = false end
    end
    CONFIG.antiAfk = false
    if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
end)

-- ===== ЛОГИКА =====
local function findNearest(patterns, radius)
    local nearest, nearestDist = nil, math.huge
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local rootPos = char.HumanoidRootPart.Position
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            local match = false
            for _, p in ipairs(patterns) do
                if n:find(p) then match = true break end
            end
            if match then
                local dist = (obj.Position - rootPos).Magnitude
                if dist < nearestDist and dist <= radius then
                    nearestDist = dist nearest = obj
                end
            end
        end
    end
    return nearest
end

local function isDrillOrMachine(name)
    local n = name:lower()
    return n:find("drill") or n:find("bore") or n:find("machine")
        or n:find("rig") or n:find("cutter") or n:find("excavator")
        or n:find("tower") or n:find("platform")
end

local function isLootName(name)
    local n = name:lower()
    return n:find("loot") or n:find("pickup")
        or n:find("coin") or n:find("gem") or n:find("cash")
        or n:find("money") or n:find("diamond") or n:find("gold")
        or n:find("silver") or n:find("reward")
        or n:find("resource") or n:find("bag") or n:find("chest")
end

local function isCollectRemoteName(name)
    local n = name:lower()
    if n:find("drop") or n:find("take") or n:find("claim") or n:find("discard") or n:find("throw") then
        return false
    end
    return n:find("collect") or n:find("pickup") or n:find("grab")
        or n:find("loot") or n:find("harvest") or n:find("obtain")
        or n:find("additem") or n:find("giveitem") or n:find("pick")
end

local function getAllRemotes()
    local list = {}
    local roots = {
        game:GetService("ReplicatedStorage"),
        game:GetService("ReplicatedFirst"),
        LocalPlayer:FindFirstChild("PlayerScripts"),
        LocalPlayer:FindFirstChild("PlayerGui"),
    }
    for _, root in ipairs(roots) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
                    table.insert(list, d)
                end
            end
        end
    end
    return list
end

local ALL_REMOTES = getAllRemotes()
print("[SWILL] Remotes found:", #ALL_REMOTES)
for _, r in ipairs(ALL_REMOTES) do
    print("  -", r:GetFullName(), r.ClassName)
end

local COLLECT_REMOTES = {}
for _, r in ipairs(ALL_REMOTES) do
    if isCollectRemoteName(r.Name) then
        table.insert(COLLECT_REMOTES, r)
    end
end
print("[SWILL] Collect remotes:", #COLLECT_REMOTES)
for _, r in ipairs(COLLECT_REMOTES) do
    print("  +", r:GetFullName(), r.ClassName)
end

local function tryCollect(obj)
    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
        or (obj:FindFirstAncestorOfClass("Model") and obj:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("ProximityPrompt"))
    if prompt then
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end)
    end

    local cd = obj:FindFirstChildOfClass("ClickDetector")
        or (obj:FindFirstAncestorOfClass("Model") and obj:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("ClickDetector"))
    if cd then
        pcall(function() fireclickdetector(cd) end)
    end

    if obj:IsA("Tool") then
        pcall(function() obj.Parent = LocalPlayer.Character end)
    end

    for _, r in ipairs(COLLECT_REMOTES) do
        if r:IsA("RemoteEvent") then
            pcall(function() r:FireServer(obj) end)
            pcall(function() r:FireServer(obj.Name) end)
        elseif r:IsA("RemoteFunction") then
            pcall(function() r:InvokeServer(obj) end)
            pcall(function() r:InvokeServer(obj.Name) end)
        end
    end
end

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.autoCollectLoot then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local rootPos = hrp.Position
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        if not isDrillOrMachine(obj.Name) and not isDrillOrMachine(obj.Parent and obj.Parent.Name or "") then
                            if isLootName(obj.Name) then
                                local dist = (obj.Position - rootPos).Magnitude
                                if dist <= CONFIG.collectRadius then
                                    tryCollect(obj)
                                end
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.3)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.autoClick then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end
        task.wait(CONFIG.clickDelay)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.teleportToOre then
            local ore = findNearest({"ore", "rock", "crystal"}, CONFIG.oreScanRadius)
            local char = LocalPlayer.Character
            if ore and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(ore.Position + Vector3.new(0, 3, 0))
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.autoSell then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.ActionText:lower():find("sell") then
                    obj:InputHoldBegin() task.wait(0.1) obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and obj.Text:lower():find("sell") then
                    obj:Activate()
                end
            end
        end
        task.wait(CONFIG.sellInterval)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.autoUpgrade then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and (obj.ActionText:lower():find("upgrade") or obj.ActionText:lower():find("buy")) then
                    obj:InputHoldBegin() task.wait(0.1) obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and (obj.Text:lower():find("upgrade") or obj.Text:lower():find("buy")) then
                    obj:Activate()
                end
            end
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.autoRebirth then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.ActionText:lower():find("rebirth") then
                    obj:InputHoldBegin() task.wait(0.1) obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and obj.Text:lower():find("rebirth") then
                    obj:Activate()
                end
            end
        end
        task.wait(2)
    end
end)

local highlights = {}
task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.espOre then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and (obj.Name:lower():find("ore") or obj.Name:lower():find("rock") or obj.Name:lower():find("crystal")) then
                    if not highlights[obj] then
                        local hl = Instance.new("Highlight")
                        hl.FillColor = Color3.fromRGB(255, 200, 0)
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.FillTransparency = 0.5
                        hl.Parent = obj
                        highlights[obj] = hl
                    end
                end
            end
        else
            for obj, hl in pairs(highlights) do
                if hl and hl.Parent then hl:Destroy() end
                highlights[obj] = nil
            end
        end
        task.wait(1)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.antiAfk then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end
        task.wait(60)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if CONFIG.speedEnabled then
                hum.WalkSpeed = CONFIG.speedValue
            else
                if hum.WalkSpeed ~= 16 then hum.WalkSpeed = 16 end
            end
        end
        task.wait(0.2)
    end
end)

task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        if CONFIG.noclip then
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end
        task.wait(0.2)
    end
end)

local flyBV, flyBG, flyConn
local function stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    if flyConn then flyConn:Disconnect() flyConn = nil end
end
task.spawn(function()
    while RUNNING and ScreenGui and ScreenGui.Parent do
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if CONFIG.flyEnabled and hrp and not flyBV then
            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBV.Velocity = Vector3.zero
            flyBV.Parent = hrp
            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyBG.P = 1e4
            flyBG.Parent = hrp
            flyConn = RunService.Heartbeat:Connect(function()
                local cam = workspace.CurrentCamera
                local move = Vector3.zero
                if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
                if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
                if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
                if flyBV and flyBV.Parent then flyBV.Velocity = move * CONFIG.flySpeed end
                if flyBG and flyBG.Parent then flyBG.CFrame = cam.CFrame end
            end)
        elseif not CONFIG.flyEnabled and flyBV then
            stopFly()
        end
        task.wait(0.2)
    end
end)

print("[SWILL] v12 loaded. Points:", #SAVED_POINTS)
