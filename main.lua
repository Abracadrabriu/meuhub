-- language: Lua, file: main.lua
-- *Tenta evadir o anti-cheat do servidor (BAC-15110) simulando ações humanas.*

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- ============================================
-- 1. ANTI-KICK (BYPASS LOCAL)
-- ============================================
-- Isso só funciona se o executor tiver a função 'hookfunction' (Synapse, Krnl, etc.)
pcall(function()
    local oldKick
    oldKick = hookfunction(LocalPlayer.Kick, function(self, reason)
        -- Ignora o kick e printa no console
        print("[Lunar] Kick bloqueado: " .. tostring(reason))
        return
    end)
end)

-- ============================================
-- 2. UI (Painel)
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrainrotHubEvasion"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 450)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -225)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
Title.Text = "🧠 BRAINROT HUB (EVASION)"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -20, 1, -60)
Scroll.Position = UDim2.new(0, 10, 0, 50)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 6
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.Parent = Scroll

local function Notify(text)
    local notif = Instance.new("TextLabel")
    notif.Size = UDim2.new(0, 250, 0, 40)
    notif.Position = UDim2.new(0.5, -125, 1, -50)
    notif.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    notif.Text = "✓ " .. text
    notif.TextColor3 = Color3.fromRGB(100, 255, 100)
    notif.Font = Enum.Font.GothamSemibold
    notif.TextSize = 13
    notif.Parent = ScreenGui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = notif
    task.delay(2, function() notif:Destroy() end)
end

local function CreateButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = Scroll
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ============================================
-- 3. AUTO STEAL SUAVE (Sem Teleporte Instantâneo)
-- ============================================
local AutoSteal = false
local StealRange = 30

local function GetBrainrots()
    local list = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if (obj:IsA("Model") or obj:IsA("Part")) then
            local n = string.lower(obj.Name)
            if n:find("brainrot") or n:find("pet") or obj:GetAttribute("Rarity") then
                table.insert(list, obj)
            end
        end
    end
    return list
end

-- Função que simula o jogador andando até o item
local function WalkTo(targetPos)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local root = char.HumanoidRootPart
    local distance = (root.Position - targetPos).Magnitude
    
    -- Se for longe, desliza em vez de teleportar
    if distance > 5 then
        local tweenInfo = TweenInfo.new(distance / 50, Enum.EasingStyle.Linear) -- Velocidade de caminhada
        local goal = {CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))}
        local tween = TweenService:Create(root, tweenInfo, goal)
        tween:Play()
        tween.Completed:Wait()
    else
        root.CFrame = CFrame.new(targetPos + Vector3.new(0, 3, 0))
    end
end

task.spawn(function()
    while task.wait(0.5) do -- Delay para não floodar o servidor
        if AutoSteal then
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            
            local nearest, nearestDist = nil, StealRange
            for _, obj in ipairs(GetBrainrots()) do
                local root = obj:IsA("Model") and obj.PrimaryPart or obj
                if root then
                    local d = (char.HumanoidRootPart.Position - root.Position).Magnitude
                    if d < nearestDist then
                        nearest, nearestDist = obj, d
                    end
                end
            end
            
            if nearest then
                local targetRoot = nearest:IsA("Model") and nearest.PrimaryPart or nearest
                if targetRoot then
                    -- 1. Vai até o item devagar
                    WalkTo(targetRoot.Position)
                    
                    -- 2. Espera um tempo humano (0.2 a 0.5 segundos)
                    task.wait(math.random(2, 5) / 10)
                    
                    -- 3. Dispara o prompt
                    local prompt = nearest:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then 
                        pcall(function() fireproximityprompt(prompt) end) 
                    end
                end
            end
        end
    end
end)

CreateButton("🔄 Auto Steal (Evasion)", function()
    AutoSteal = not AutoSteal
    Notify("Auto Steal: " .. (AutoSteal and "ON" or "OFF"))
end)

-- ============================================
-- 4. SPEED (OFUSCADO)
-- ============================================
local SpeedActive = false
task.spawn(function()
    while task.wait(0.1) do
        if SpeedActive then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                -- Fica alternando entre 45 e 50 para não cravar um valor fixo
                hum.WalkSpeed = math.random(45, 50)
            end
        else
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.WalkSpeed == 45 or hum.WalkSpeed == 50 then
                hum.WalkSpeed = 16 -- Volta ao normal
            end
        end
    end
end)

CreateButton("⚡ Speed (Stealth 45-50)", function()
    SpeedActive = not SpeedActive
    Notify("Speed: " .. (SpeedActive and "ON" or "OFF"))
end)

-- ============================================
-- 5. SERVER HOP & ANTI-AFK
-- ============================================
CreateButton("🌐 Trocar de Servidor", function()
    Notify("Procurando servidor...")
    local api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
    local body = game:HttpGet(api)
    local response = HttpService:JSONDecode(body)
    for _, srv in ipairs(response.data) do
        if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, LocalPlayer)
            break
        end
    end
end)

LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

Notify("Evasion Hub Carregado!")
print("[Lunar] Evasion Hub rodando.")
