-- SWILL // Drill to Earth Core - loadstring version

local Players = game:GetService("Players")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    autoClick = true,
    clickDelay = 0.1,
    autoSell = true,
    sellInterval = 5,
    teleportToOre = true,
    oreScanRadius = 500,
}

local function startAutoClick()
    task.spawn(function()
        while CONFIG.autoClick do
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(0, 0))
            task.wait(CONFIG.clickDelay)
        end
    end)
end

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

local function teleportToOre()
    task.spawn(function()
        while CONFIG.teleportToOre do
            local ore = findNearestOre()
            local char = LocalPlayer.Character
            if ore and char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = CFrame.new(ore.Position + Vector3.new(0, 3, 0))
            end
            task.wait(0.5)
        end
    end)
end

local function autoSell()
    task.spawn(function()
        while CONFIG.autoSell do
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.ActionText:lower():find("sell") then
                    obj:InputHoldBegin()
                    task.wait(0.1)
                    obj:InputHoldEnd()
                elseif obj:IsA("TextButton") and obj.Text:lower():find("sell") then
                    obj:Activate()
                end
            end
            task.wait(CONFIG.sellInterval)
        end
    end)
end

startAutoClick()
teleportToOre()
autoSell()

print("[SWILL] Drill to Earth Core loaded via loadstring.")