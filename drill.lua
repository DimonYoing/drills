-- SWILL // Drill to Earth Core - GUI Menu (fixed)

-- Защита от двойного запуска
if _G.SWILL_DRILL_GUI then
    pcall(function() _G.SWILL_DRILL_GUI:Destroy() end)
end
_G.SWILL_DRILL_GUI = nil

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    autoClick = false,
    clickDelay = 0.1,
    autoSell = false,
    sellInterval = 5,
    teleportToOre = false,
    oreScanRadius = 500,
    espOre = false,
}

-- ===== GUI =====
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SWILL_DrillMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = game:GetService("CoreGui") end
_G.SWILL_DRILL_GUI = ScreenGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 260, 0, 340)
Frame.Position = UDim2.new(0.5, -130, 0.5, -170)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
Title.BorderSizePixel = 0
Title.Text = "SWILL // Drill Menu"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.Parent = Frame

local function makeToggle(text, y, key)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0.9, 0, 0, 34)
    Btn.Position = UDim2.new(0.05, 0, 0, y)
    Btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    Btn.BorderSizePixel = 0
    Btn.Text = text .. ": OFF"
    Btn.TextColor3 = Color3.fromRGB(220, 220, 220)
    Btn.Font = Enum.Font.Gotham
    Btn.TextSize = 13
    Btn.Parent = Frame
    Btn.MouseButton1Click:Connect(function()
        CONFIG[key] = not CONFIG[key]
        Btn.Text = text .. ": " .. (CONFIG[key] and "ON" or "OFF")
        Btn.BackgroundColor3 = CONFIG[key] and Color3.fromRGB(60, 130, 80) or Color3.fromRGB(45, 45, 55)
    end)
end

makeToggle("Auto Click", 45, "autoClick")
makeToggle("Teleport to Ore", 85, "teleportToOre")
makeToggle("Auto Sell", 125, "autoSell")
makeToggle("ESP Ore", 165, "espOre")

local RadiusLabel = Instance.new("TextLabel")
RadiusLabel.Size = UDim2.new(0.9, 0, 0, 22)
RadiusLabel.Position = UDim2.new(0.05, 0, 0, 210)
RadiusLabel.BackgroundTransparency = 1
RadiusLabel.Text = "Scan Radius: 500"
RadiusLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
RadiusLabel.Font = Enum.Font.Gotham
RadiusLabel.TextSize = 12
RadiusLabel.Parent = Frame

local RadiusSlider = Instance.new("TextBox")
RadiusSlider.Size = UDim2.new(0.9, 0, 0, 26)
RadiusSlider.Position = UDim2.new(0.05, 0, 0, 234)
RadiusSlider.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
RadiusSlider.BorderSizePixel = 0
RadiusSlider.Text = "500"
RadiusSlider.TextColor3 = Color3.fromRGB(220, 220, 220)
RadiusSlider.Font = Enum.Font.Gotham
RadiusSlider.TextSize = 13
RadiusSlider.Parent = Frame
RadiusSlider.FocusLost:Connect(function()
    local n = tonumber(RadiusSlider.Text)
    if n and n > 0 then
        CONFIG.oreScanRadius = n
        RadiusLabel.Text = "Scan Radius: " .. n
    end
end)

local Close = Instance.new("TextButton")
Close.Size = UDim2.new(0, 30, 0, 30)
Close.Position = UDim2.new(1, -34, 0, 3)
Close.BackgroundTransparency = 1
Close.Text = "X"
Close.TextColor3 = Color3.fromRGB(255, 80, 80)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 16
Close.Parent = Frame
Close.MouseButton1Click:Connect(function()
    CONFIG.autoClick = false
    CONFIG.teleportToOre = false
    CONFIG.autoSell = false
    CONFIG.espOre = false
    if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    _G.SWILL_DRILL_GUI = nil
end)

-- ===== ФУНКЦИИ =====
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

task.spawn(function()
    while _G.SWILL_DRILL_GUI and _G.SWILL_DRILL_GUI.Parent do
        if CONFIG.autoClick then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
        end
        task.wait(CONFIG.clickDelay)
    end
end)

task.spawn(function()
    while _G.SWILL_DRILL_GUI and _G.SWILL_DRILL_GUI.Parent do
        if CONFIG.teleportToOre == true then
            local ore = findNearestOre()
            local char = LocalPlayer.Character
            if ore and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(ore.Position + Vector3.new(0, 3, 0))
            end
        end
        task.wait(0.5)
    end
end)

task.spawn(function()
    while _G.SWILL_DRILL_GUI and _G.SWILL_DRILL_GUI.Parent do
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

local highlights = {}
task.spawn(function()
    while _G.SWILL_DRILL_GUI and _G.SWILL_DRILL_GUI.Parent do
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

print("[SWILL] GUI menu loaded. Teleport OFF by default.")
