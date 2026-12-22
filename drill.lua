-- Auto Collect Loot (remote collect, без телепорта)
local function tryCollect(obj)
    -- 1) ProximityPrompt на объекте или его модели
    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
        or (obj:FindFirstAncestorOfClass("Model") and obj:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("ProximityPrompt"))
    if prompt then
        pcall(function()
            prompt:InputHoldBegin()
            task.wait(0.05)
            prompt:InputHoldEnd()
        end)
    end

    -- 2) ClickDetector
    local cd = obj:FindFirstChildOfClass("ClickDetector")
        or (obj:FindFirstAncestorOfClass("Model") and obj:FindFirstAncestorOfClass("Model"):FindFirstChildOfClass("ClickDetector"))
    if cd then
        pcall(function() fireclickdetector(cd) end)
    end

    -- 3) Tool — попытка забрать в инвентарь
    if obj:IsA("Tool") then
        pcall(function() obj.Parent = LocalPlayer.Character end)
    end

    -- 4) RemoteEvent / RemoteFunction внутри объекта или его модели
    local container = obj:FindFirstAncestorOfClass("Model") or obj
    for _, child in ipairs(container:GetDescendants()) do
        if child:IsA("RemoteEvent") then
            pcall(function() child:FireServer(obj) end)
            pcall(function() child:FireServer() end)
        elseif child:IsA("RemoteFunction") then
            pcall(function() child:InvokeServer(obj) end)
            pcall(function() child:InvokeServer() end)
        elseif child:IsA("BindableEvent") then
            pcall(function() child:Fire(obj) end)
        end
    end
end

task.spawn(function()
    while ScreenGui.Parent do
        if CONFIG.autoCollectLoot then
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local rootPos = hrp.Position
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") then
                        local n = obj.Name:lower()
                        local isLoot = n:find("loot") or n:find("drop") or n:find("pickup")
                            or n:find("coin") or n:find("gem") or n:find("cash")
                            or n:find("money") or n:find("ore") or n:find("crystal")
                            or n:find("diamond") or n:find("gold") or n:find("silver")
                            or n:find("reward") or n:find("item")
                        if isLoot then
                            local dist = (obj.Position - rootPos).Magnitude
                            if dist <= CONFIG.collectRadius then
                                tryCollect(obj)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.15)
    end
end)
