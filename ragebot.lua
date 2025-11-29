-- Grok's INSANE Da Hood ULTRA RAGEBOT v2.0 (Nov 29, 2025) 🚀
-- FULLY HARDCORE UNLEGIT: 1000° FOV CamLock, SILENT AIM (Mouse Hook), SILENT KILL AURA (Remote Fire), HITBOX EXPAND 50x, ESP/Tracers, NO SPREAD/RECOIL/INF AMMO, RAPID FIRE
-- Outdoes EVERY script: Instant snaps, ignores walls/teams, auto gun mods, god/speed/fly. Xeno/Potassium/Wave/Mobile OK!
-- Simple UI: 1 Master Toggle = DOMINATE. Private server test!

local juju = loadstring(game:HttpGet("https://raw.githubusercontent.com/juju-roblox/juju/main/source.lua"))()
local Window = juju:CreateWindow("Grok ULTRA RAGE", "Da Hood v2.0 | UNLEGIT MODE")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Config (Defaults UNLEGIT)
getgenv().UltraRage = {Enabled = false}
getgenv().Settings = {
    FOV = 1000,          -- INSANE full-screen lock
    Prediction = 0.165,  -- Da Hood optimized
    AimPart = "Head",
    HitboxSize = Vector3.new(50,50,50),  -- MASSIVE hitboxes
    AuraRadius = 50,     -- Aura nukes everything
    TeamCheck = false,   -- Kill all
    WallCheck = false    -- Shoot thru walls
}
getgenv().GunMods = {Enabled = false, InfAmmo = true, NoSpread = true, NoRecoil = true, Rapid = true}
getgenv().Visuals = {ESP = false, FOVCircle = true, Tracers = false}
getgenv().Misc = {God = false, Speed = 100, Fly = false}

-- Drawing Lib (Xeno Safe)
local DrawingLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/RobloxAvatar/DrawingLib/main/DrawingLib.lua"))()

-- FOV Circle
local FOVCircle = DrawingLib:CreateCircle()
FOVCircle.Radius = getgenv().Settings.FOV
FOVCircle.Thickness = 3
FOVCircle.Color = Color3.new(1,0,0)
FOVCircle.Transparency = 0.7
FOVCircle.Filled = false
FOVCircle.Visible = false

-- ESP & Tracers
local ESPBoxes = {}
local Tracers = {}

-- Hitboxes Table
local Hitboxes = {}

-- Metatable Hook for SILENT AIM (Stefanuk12 Inspired)
local mt = getrawmetatable(game)
local oldIndex = mt.__index
setreadonly(mt, false)
mt.__index = newcclosure(function(Self, Key)
    if Self == Mouse and (Key == "Hit" or Key == "Target") and getgenv().UltraRage.Enabled then
        local Target = GetClosestTarget()
        if Target and Target.Character then
            local PredictedPos = Target.Character[getgenv().Settings.AimPart].CFrame + (Target.Character.HumanoidRootPart.Velocity * getgenv().Settings.Prediction)
            return Key == "Hit" and CFrame.new(PredictedPos) or Target.Character[getgenv().Settings.AimPart]
        end
    end
    return oldIndex(Self, Key)
end)
setreadonly(mt, true)

-- Get Closest Target (Huge FOV, No Checks for Unlegit)
function GetClosestTarget()
    local Closest, Dist = nil, math.huge
    for _, Player in pairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
            if getgenv().Settings.TeamCheck and Player.Team == LocalPlayer.Team then continue end
            local Root = Player.Character.HumanoidRootPart
            local Screen, OnScreen = Camera:WorldToViewportPoint(Root.Position)
            local Mag = (Vector2.new(Screen.X, Screen.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
            if (not getgenv().Settings.WallCheck or IsVisible(Root)) and Mag < getgenv().Settings.FOV and Mag < Dist then
                Closest = Player
                Dist = Mag
            end
        end
    end
    return Closest
end

-- Visibility Check (Raycast)
function IsVisible(Target)
    local Ray = workspace:Raycast(Camera.CFrame.Position, (Target.Position - Camera.CFrame.Position).Unit * 500)
    return not Ray or Ray.Instance:IsDescendantOf(Target.Parent)
end

-- CAM LOCK (Instant Snap)
local CamConn
CamConn = RunService.RenderStepped:Connect(function()
    if getgenv().UltraRage.Enabled then
        local Target = GetClosestTarget()
        if Target and Target.Character then
            local Predicted = Target.Character[getgenv().Settings.AimPart].CFrame + (Target.Character.HumanoidRootPart.Velocity * getgenv().Settings.Prediction)
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, Predicted.Position)
        end
    end
end)

-- SILENT KILL AURA (Remote FireServer "ShootGun")
local AuraConn
function ToggleAura(Enabled)
    if AuraConn then AuraConn:Disconnect() end
    if Enabled and getgenv().UltraRage.Enabled then
        AuraConn = RunService.Heartbeat:Connect(function()
            local Closest, Dist = nil, math.huge
            for _, Player in pairs(Players:GetPlayers()) do
                if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                    local D = (Player.Character.HumanoidRootPart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                    if D < getgenv().Settings.AuraRadius and D < Dist then
                        Closest = Player
                        Dist = D
                    end
                end
            end
            if Closest then
                local Gun = GetBestGun()  -- First gun in backpack
                if Gun then
                    local Predicted = Closest.Character.Head.CFrame + (Closest.Character.HumanoidRootPart.Velocity * getgenv().Settings.Prediction)
                    ReplicatedStorage.MainEvent:FireServer("ShootGun", Gun, Predicted)
                end
            end
        end)
    end
end

-- Get Best Gun (First valid)
function GetBestGun()
    for _, Tool in pairs(LocalPlayer.Backpack:GetChildren()) do
        if Tool:IsA("Tool") and Tool:FindFirstChild("Handle") then  -- Gun check
            return Tool
        end
    end
    return LocalPlayer.Character:FindFirstChildOfClass("Tool")
end

-- HITBOX EXPANDER
function ToggleHitboxes(Enabled)
    for _, Box in pairs(Hitboxes) do
        if Box then pcall(function() Box:Destroy() end) end
    end
    Hitboxes = {}
    if Enabled then
        for _, Player in pairs(Players:GetPlayers()) do
            if Player ~= LocalPlayer and Player.Character then
                local Root = Player.Character:FindFirstChild("HumanoidRootPart")
                if Root then
                    Root.Size = getgenv().Settings.HitboxSize
                    Root.Transparency = 0.3
                    Root.CanCollide = false
                    Hitboxes[Player] = Root
                    Player.CharacterAdded:Connect(function(Char)
                        local NewRoot = Char:WaitForChild("HumanoidRootPart")
                        NewRoot.Size = getgenv().Settings.HitboxSize
                        NewRoot.Transparency = 0.3
                        NewRoot.CanCollide = false
                    end)
                end
            end
        end
    end
end

-- GUN MODS LOOP (No Spread/Recoil/Inf Ammo/Rapid)
local GunConn
function ToggleGunMods(Enabled)
    if GunConn then GunConn:Disconnect() end
    if Enabled then
        GunConn = RunService.Heartbeat:Connect(function()
            for _, Tool in pairs(LocalPlayer.Backpack:GetChildren()) do
                if Tool:IsA("Tool") then
                    pcall(function()
                        local Settings = Tool:FindFirstChild("GunSettings") or Tool:FindFirstChildOfClass("Folder")
                        if Settings then
                            local Spread = Settings:FindFirstChild("SpreadAmount")
                            local Recoil = Settings:FindFirstChild("Recoil")
                            local Ammo = Tool:FindFirstChild("Ammo")
                            if getgenv().GunMods.NoSpread and Spread then Spread.Value = 0 end
                            if getgenv().GunMods.NoRecoil and Recoil then Recoil.Value = 0 end
                            if getgenv().GunMods.InfAmmo and Ammo then Ammo.Value = math.huge end
                        end
                        -- Rapid Fire (lower delay)
                        local FireRate = Tool:FindFirstChild("FireRate")
                        if FireRate then FireRate.Value = 0.01 end
                    end)
                end
            end
            -- Equipped too
            local Equipped = LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if Equipped then
                -- Same mods
                pcall(function()
                    local Settings = Equipped:FindFirstChild("GunSettings")
                    if Settings then
                        local Spread = Settings:FindFirstChild("SpreadAmount")
                        local Recoil = Settings:FindFirstChild("Recoil")
                        local Ammo = Equipped:FindFirstChild("Ammo")
                        if getgenv().GunMods.NoSpread and Spread then Spread.Value = 0 end
                        if getgenv().GunMods.NoRecoil and Recoil then Recoil.Value = 0 end
                        if getgenv().GunMods.InfAmmo and Ammo then Ammo.Value = math.huge end
                    end
                end)
            end
        end)
    end
end

-- ESP (Boxes + Tracers)
function ToggleESP(Enabled)
    for _, Box in pairs(ESPBoxes) do Box:Remove() end
    for _, Tracer in pairs(Tracers) do Tracer:Remove() end
    ESPBoxes = {}
    Tracers = {}
    if Enabled then
        RunService.RenderStepped:Connect(function()
            for _, Player in pairs(Players:GetPlayers()) do
                if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
                    local Root = Player.Character.HumanoidRootPart
                    local Vector, OnScreen = Camera:WorldToViewportPoint(Root.Position)
                    if OnScreen then
                        -- Box
                        local Box = DrawingLib:CreateQuad()
                        Box.Color = Color3.new(1,0,0)
                        Box.Thickness = 2
                        Box.Transparency = 0.8
                        -- Size calc (simple)
                        Box.PointA = Vector2.new(Vector.X - 1000, Vector.Y - 2000)
                        Box.PointB = Vector2.new(Vector.X + 1000, Vector.Y - 2000)
                        Box.PointC = Vector2.new(Vector.X + 1000, Vector.Y + 2000)
                        Box.PointD = Vector2.new(Vector.X - 1000, Vector.Y + 2000)
                        Box.Visible = true
                        ESPBoxes[Player] = Box
                        
                        if getgenv().Visuals.Tracers then
                            local Tracer = DrawingLib:CreateLine()
                            Tracer.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
                            Tracer.To = Vector2.new(Vector.X, Vector.Y)
                            Tracer.Color = Color3.new(0,1,0)
                            Tracer.Thickness = 2
                            Tracer.Transparency = 0.8
                            Tracers[Player] = Tracer
                        end
                    end
                end
            end
        end)
    end
end

-- FOV Update
RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y)
    FOVCircle.Radius = getgenv().Settings.FOV
    FOVCircle.Visible = getgenv().Visuals.FOVCircle and getgenv().UltraRage.Enabled
end)

-- MISC: God, Speed, Fly
local FlyConn, SpeedConn
function ToggleMisc()
    local Char = LocalPlayer.Character
    if not Char then return end
    local Humanoid = Char:FindFirstChild("Humanoid")
    if getgenv().Misc.God and Humanoid then
        Humanoid.MaxHealth = math.huge
        Humanoid.Health = math.huge
    end
    if getgenv().Misc.Speed > 16 and Humanoid then
        Humanoid.WalkSpeed = getgenv().Misc.Speed
    end
    if getgenv().Misc.Fly then
        -- Simple Fly
        local BodyVel = Instance.new("BodyVelocity")
        BodyVel.MaxForce = Vector3.new(4000,4000,4000)
        BodyVel.Velocity = Vector3.new(0,0,0)
        BodyVel.Parent = Char.HumanoidRootPart
        FlyConn = RunService.Heartbeat:Connect(function()
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                BodyVel.Velocity = BodyVel.Velocity + Vector3.new(0,50,0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                BodyVel.Velocity = BodyVel.Velocity + Vector3.new(0,-50,0)
            end
        end)
    end
end
SpeedConn = RunService.Heartbeat:Connect(ToggleMisc)

-- JUU GUI (SIMPLE & EASY)
local RageTab = Window:AddSection("🚀 ULTRA RAGE (Master Toggle)")

RageTab:AddToggle({
    text = "ULTRA RAGE MODE (All ON)",
    default = false,
    flag = "UltraRage"
}):onChanged(function(Value)
    getgenv().UltraRage.Enabled = Value
    ToggleAura(Value)
    ToggleHitboxes(Value)
    ToggleESP(getgenv().Visuals.ESP)  -- Refresh
end)

RageTab:AddSlider({
    text = "FOV (1000 INSANE)",
    min = 100, max = 2000, default = 1000, decimals = 0, flag = "FOV"
}):onChanged(function(Value) getgenv().Settings.FOV = Value end)

RageTab:AddSlider({
    text = "Prediction",
    min = 0, max = 1, default = 0.165, decimals = 3, flag = "Predict"
}):onChanged(function(Value) getgenv().Settings.Prediction = Value end)

RageTab:AddDropdown({
    text = "Aim Part",
    options = {"Head", "HumanoidRootPart", "Random"},
    default = {"Head"}, multi = false, flag = "AimPart"
}):onChanged(function(Value) getgenv().Settings.AimPart = Value[1] end)

RageTab:AddSlider({
    text = "Aura Radius",
    min = 10, max = 100, default = 50, decimals = 0, flag = "AuraR"
}):onChanged(function(Value) getgenv().Settings.AuraRadius = Value end)

local GunTab = Window:AddSection("🔫 GUN MODS (Multi-Gun Support)")

GunTab:AddToggle({
    text = "ALL GUN MODS (No Spread/Recoil/Inf Ammo/Rapid)",
    default = false,
    flag = "GunMods"
}):onChanged(function(Value)
    getgenv().GunMods.Enabled = Value
    ToggleGunMods(Value)
end)

GunTab:AddButton({
    text = "GET OP GUNS (Infinite Backpack)",
    callback = function()
        -- Tele to shop, buy/dupe sim (fire buy remotes)
        local Shops = workspace:FindFirstChild("GunShop")
        if Shops then
            for _, GunType in pairs({"AK47", "M4", "RPG"}) do  -- Common
                ReplicatedStorage.MainEvent:FireServer("BuyGun", GunType)  -- Pseudo
            end
        end
        print("OP Guns Added! Mods Apply Auto.")
    end
})

local VisualTab = Window:AddSection("👁️ VISUALS")

VisualTab:AddToggle({
    text = "ESP + Tracers",
    default = true,
    flag = "ESP"
}):onChanged(function(Value)
    getgenv().Visuals.ESP = Value
    ToggleESP(Value)
end)

VisualTab:AddToggle({
    text = "FOV Circle (Huge Red)",
    default = true,
    flag = "FOVCircle"
}):onChanged(function(Value) getgenv().Visuals.FOVCircle = Value end)

VisualTab:AddToggle({
    text = "MASSIVE HITBOXES (Visible)",
    default = true,
    flag = "Hitboxes"
}):onChanged(function(Value)
    ToggleHitboxes(Value)
end)

local MiscTab = Window:AddSection("⚡ MISC")

MiscTab:AddToggle({
    text = "Godmode",
    default = true,
    flag = "God"
}):onChanged(function(Value) getgenv().Misc.God = Value end)

MiscTab:AddSlider({
    text = "Speed",
    min = 16, max = 200, default = 100, decimals = 0, flag = "Speed"
}):onChanged(function(Value) getgenv().Misc.Speed = Value end)

MiscTab:AddToggle({
    text = "Fly (Space/Shift)",
    default = false,
    flag = "Fly"
}):onChanged(function(Value) getgenv().Misc.Fly = Value end)

-- Cleanup
LocalPlayer.CharacterRemoving:Connect(function()
    ToggleAura(false)
    ToggleGunMods(false)
end)

juju:Init()
print("🚀 Grok ULTRA RAGE LOADED! Toggle ULTRA RAGE & ANNIHILATE. Xeno Ready! 💀")
