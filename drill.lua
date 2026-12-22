-- SWILL // Drill to Earth Core - Full GUI v2

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

for _, old in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
    if old.Name == "SWILL_DrillMenu" then old:Destroy() end
end

local CONFIG = {
    autoClick = false,
    clickDelay = 0.1,
    autoSell = false,
    sellInterval = 5,
    teleportToOre = false,
    oreScanRadius = 500,
    espOre = false,
    autoCollectLoot = false,
    collectRadius = 100,
    autoUpgrade = false,
    autoRebirth = false,
    antiAfk = true,
    speedEnabled = false,
    speedValue = 16,
    flyEnabled = false,
    flySpeed = 50,
}

-- ===== GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SWILL_DrillMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Главное окно
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 420, 0, 560)
Main.Position = UDim2.new(0.5, -210, 0.5, -280)
Main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

-- Заголовок
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "SWILL // Drill to Earth Core"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 32, 0, 32)
MinimizeBtn.Position = UDim2.new(1, -72, 0, 8)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
MinimizeBtn.BorderSizePixel = 0
MinimizeBtn.Text = "—"
MinimizeBtn.TextColor3 = Color3.fromRGB(200, 200, 220)
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.TextSize = 16
MinimizeBtn.Parent = Header
local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinimizeBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -36, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(70, 35, 35)
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.Parent = Header
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseBtn

-- Скролл-контейнер
local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -24, 1, -72)
Scroll.Position = UDim2.new(0, 12, 0, 60)
Scroll.BackgroundTransparency = 1
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 110)
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = Main

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 8)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Parent = Scroll

-- ===== ЭЛЕМЕНТЫ =====
local function section(text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 26)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(130, 130, 170)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = Scroll
end

local function toggle(text, key, default)
    CONFIG[key] = default or false
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = Scroll
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(220, 220, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 44, 0, 22)
    sw.Position = UDim2.new(1, -56, 0.5, -11)
    sw.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    sw.BorderSizePixel = 0
    sw.Parent = btn
    local swc = Instance.new("UICorner")
    swc.CornerRadius = UDim.new(1, 0)
    swc.Parent = sw

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 16, 0, 16)
    dot.Position = UDim2.new(0, 3, 0.5, -8)
    dot.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
    dot.BorderSizePixel = 0
    dot.Parent = sw
    local dotc = Instance.new("UICorner")
    dotc.CornerRadius = UDim.new(1, 0)
    dotc.Parent = dot

    local function refresh()
        if CONFIG[key] then
            sw.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
            dot.Position = UDim2.new(1, -19, 0.5, -8)
            dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        else
            sw.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
            dot.Position = UDim2.new(0, 3, 0.5, -8)
            dot.BackgroundColor3 = Color3.fromRGB(200, 200, 220)
        end
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        CONFIG[key] = not CONFIG[key]
        refresh()
    end)
end

local function slider(text, key, min, max, default, suffix)
    CONFIG[key] = default
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 56)
    frame.BackgroundColor3 = Color3.fromRGB(30, 30, 42)
    frame.BorderSizePixel = 0
    frame.Parent = Scroll
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 8)
    fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default) .. (suffix or "")
    lbl.TextColor3 = Color3.fromRGB(220, 220, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 38)
    bar.BackgroundColor3 = Color3.fromRGB(55, 55, 75)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(1, 0)
    bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local fillc = Instance.new("UICorner")
    fillc.CornerRadius = UDim.new(1, 0)
    fillc.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(fill.Size.X.Scale, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = bar
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(1, 0)
    kc.Parent = knob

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
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
end

-- ===== СЕКЦИИ =====
section("КОПАНИЕ")
toggle("Auto Click (копать)", "autoClick", false)
toggle("Teleport to Ore", "teleportToOre", false)
slider("Scan Radius", "oreScanRadius", 50, 2000, 500, " studs")
toggle("ESP Ore (подсветка)", "espOre", false)

section("ЛУТ И ПРОДАЖА")
toggle("Auto Collect Loot", "autoCollectLoot", false)
slider("Collect Radius", "collectRadius", 10, 500, 100, " studs")
toggle("Auto Sell", "autoSell", false)
slider("Sell Interval", "sellInterval", 1, 30, 5, " сек")

section("ПРОКАЧКА")
toggle("Auto Upgrade", "autoUpgrade", false)
toggle("Auto Rebirth", "autoRebirth", false)

section("ПЕРСОНАЖ")
toggle("Anti AFK", "antiAfk", true)
toggle("Speed Hack", "speedEnabled", false)
slider("Speed Value", "speedValue", 16, 200, 16, "")
toggle("Fly", "flyEnabled", false)
slider("Fly Speed", "flySpeed", 10, 200, 50, "")

-- ===== СВОРАЧИВАНИЕ =====
local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.new(0, 56, 0, 56)
FloatBtn.Position = UDim2.new(0.5, -28, 0.5, -28)
FloatBtn.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
FloatBtn.BorderSizePixel = 0
FloatBtn.Text = "S"
FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 22
FloatBtn.Visible = false
FloatBtn.Active = true
FloatBtn.Parent = ScreenGui
local FBCorner = Instance.new("UICorner")
FBCorner.CornerRadius = UDim.new(1, 0)
FBCorner.Parent = FloatBtn

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(FloatBtn, FloatBtn)

MinimizeBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    FloatBtn.Visible = true
end)

FloatBtn.MouseButton1Click:Connect(function()
    Main.Visible = true
    FloatBtn.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
    for k in pairs(CONFIG) do
        if type(CONFIG[k]) == "boolean" then CONFIG[k] = false end
    end
    CONFIG.antiAfk = false
    ScreenGui:Destroy()
end)

-- ===== ЛОГИКА =====
local function findNearestOre()
    local nearest, nearestDist = nil, math.huge
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local rootPos = char.HumanoidRootPart.Position
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("ore") or obj.Name:lower():find("rock") or obj.Name:lower():find("crystal")) then
            local dist = (obj.Position - rootPos).Magnitude
            if dist < nearestDist and dist <= CONFIG.oreScanRadius then
                nearestDist = dist
                nearest = obj
            end
        end
    end
    return nearest
end

local function findNearestLoot()
    local nearest, nearestDist = nil, math.huge
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local rootPos = char.HumanoidRootPart.Position
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("loot") or obj.Name:lower():find("drop") or obj.Name:lower():find("pickup") or obj.Name:lower():find("coin") or obj.Name:lower():find("gem")) then
            local dist = (obj.Position - rootPos).Magnitude
            if dist < nearestDist and dist <= CONFIG.collectRadius then
                nearestDist = dist
                nearest = obj
            end
        end
    end
    return nearest
end

-- Auto Click
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoClick then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end
        task.wait(CONFIG.clickDelay)
    end
end)

-- Teleport to Ore
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.teleportToOre then
            local ore = findNearestOre()
            local char = LocalPlayer.Character
            if ore and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(ore.Position + Vector3.new(0, 3, 0))
            end
        end
        task.wait(0.5)
    end
end)

-- Auto Collect Loot
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoCollectLoot then
            local loot = findNearestLoot()
            local char = LocalPlayer.Character
            if loot and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(loot.Position + Vector3.new(0, 3, 0))
            end
        end
        task.wait(0.3)
    end
end)

-- Auto Sell
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoSell then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.ActionText:lower():find("sell") then
                    obj:InputHoldBegin()
                    task.wait(0.1)
                    obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and obj.Text:lower():find("sell") then
                    obj:Activate()
                end
            end
        end
        task.wait(CONFIG.sellInterval)
    end
end)

-- Auto Upgrade
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoUpgrade then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and (obj.ActionText:lower():find("upgrade") or obj.ActionText:lower():find("buy")) then
                    obj:InputHoldBegin()
                    task.wait(0.1)
                    obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and (obj.Text:lower():find("upgrade") or obj.Text:lower():find("buy")) then
                    obj:Activate()
                end
            end
        end
        task.wait(1)
    end
end)

-- Auto Rebirth
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoRebirth then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.ActionText:lower():find("rebirth") then
                    obj:InputHoldBegin()
                    task.wait(0.1)
                    obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and obj.Text:lower():find("rebirth") then
                    obj:Activate()
                end
            end
        end
        task.wait(2)
    end
end)

-- ESP Ore
local highlights = {}
task.spawn(function()
    while ScreenGui.Parent do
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

-- Anti AFK
task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.antiAfk then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
        end
        task.wait(60)
    end
end)

-- Speed Hack
task.spawn(function()
    while ScreenGui.Parent do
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

-- Fly
local flyBV, flyBG, flyConnection
local function stopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    if flyConnection then flyConnection:Disconnect() flyConnection = nil end
end
task.spawn(function()
    while ScreenGui.Parent do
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
            flyConnection = game:GetService("RunService").Heartbeat:Connect(function()
                local cam = workspace.CurrentCamera
                local move = Vector3.zero
                local uis = game:GetService("UserInputService")
                if uis:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
                if uis:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
                if uis:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
                if uis:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
                if uis:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
                if uis:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
                if flyBV and flyBV.Parent then
                    flyBV.Velocity = move * CONFIG.flySpeed
                end
                if flyBG and flyBG.Parent then
                    flyBG.CFrame = cam.CFrame
                end
            end)
        elseif not CONFIG.flyEnabled and flyBV then
            stopFly()
        end
        task.wait(0.2)
    end
end)

print("[SWILL] Full GUI v2 loaded.")
