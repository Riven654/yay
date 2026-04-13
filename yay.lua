local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Survive the Apocalypse",
   Icon = 0,
   LoadingTitle = "RivenHub",
   LoadingSubtitle = "by Riven654",
   ShowText = "Rayfield",
   Theme = "Default",
   ToggleUIKeybind = "K",
   DisableRayfieldPrompts = true,   -- Important for stability
   DisableBuildWarnings = true,
   ConfigurationSaving = {
      Enabled = false,   -- Disable saving to reduce load
      FolderName = nil,
      FileName = nil
   },
   Discord = { Enabled = false },
   KeySystem = false,
})

-- ================== Settings ==================
local ATTACK_RADIUS = 12
local ATTACK_DAMAGE = 25
local ATTACK_COOLDOWN = 0.15
local MULTI_AURA = true

local auraEnabled = false
local auraConnection = nil
local lastAttack = 0

-- ================== Optimized Zombie Finder ==================
local function getZombies()
    local zombies = {}
    local player = game.Players.LocalPlayer
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return zombies end

    local rootPos = char.HumanoidRootPart.Position

    -- Only check likely folders (fast)
    local possibleFolders = {workspace}
    for _, name in ipairs({"Zombies", "Enemies", "Mobs", "NPCs", "Zombie", "Mob"}) do
        local folder = workspace:FindFirstChild(name) or workspace:FindFirstChild(name.."s")
        if folder then table.insert(possibleFolders, folder) end
    end

    for _, folder in ipairs(possibleFolders) do
        for _, obj in ipairs(folder:GetChildren()) do
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Head")
                if root and (root.Position - rootPos).Magnitude <= ATTACK_RADIUS then
                    table.insert(zombies, obj)
                end
            end
        end
    end
    return zombies
end

local function startAura()
    if auraConnection then return end
    auraConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if not auraEnabled then return end
        if tick() - lastAttack < ATTACK_COOLDOWN then return end
        lastAttack = tick()

        local zombies = getZombies()
        if #zombies == 0 then return end

        if MULTI_AURA then
            for _, z in ipairs(zombies) do
                local h = z:FindFirstChildOfClass("Humanoid")
                if h then h:TakeDamage(ATTACK_DAMAGE) end
            end
        else
            -- Nearest
            table.sort(zombies, function(a,b)
                local ra = a:FindFirstChild("HumanoidRootPart") or a:FindFirstChild("Head")
                local rb = b:FindFirstChild("HumanoidRootPart") or b:FindFirstChild("Head")
                return (ra.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude <
                       (rb.Position - game.Players.LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
            end)
            local h = zombies[1]:FindFirstChildOfClass("Humanoid")
            if h then h:TakeDamage(ATTACK_DAMAGE) end
        end
    end)
end

local function stopAura()
    if auraConnection then
        auraConnection:Disconnect()
        auraConnection = nil
    end
end

-- ================== UI (Minimal) ==================
local Tab = Window:CreateTab("Main")

Tab:CreateSection("Aura Settings")

Tab:CreateToggle({
   Name = "Enable Zombie Aura",
   CurrentValue = false,
   Callback = function(v)
      auraEnabled = v
      if v then startAura() else stopAura() end
   end,
})

Tab:CreateSlider({Name = "Radius", Range = {5, 30}, Increment = 1, CurrentValue = ATTACK_RADIUS, Callback = function(v) ATTACK_RADIUS = v end})
Tab:CreateSlider({Name = "Damage", Range = {10, 100}, Increment = 5, CurrentValue = ATTACK_DAMAGE, Callback = function(v) ATTACK_DAMAGE = v end})
Tab:CreateSlider({Name = "Cooldown", Range = {0.05, 0.5}, Increment = 0.05, CurrentValue = ATTACK_COOLDOWN, Callback = function(v) ATTACK_COOLDOWN = v end})

Tab:CreateToggle({Name = "Hit All Zombies (Multi Aura)", CurrentValue = MULTI_AURA, Callback = function(v) MULTI_AURA = v end})

Rayfield:Notify({Title = "Loaded!", Content = "Aura script ready. Press K to open.", Duration = 5})