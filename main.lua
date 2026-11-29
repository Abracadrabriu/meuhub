-- language: Lua (Roblox Luau), file: main.lua
-- *Script unificado do Brainrot Hub com AutoSteal, AutoSell, AutoCollect, Speed, Server Hop e Anti-AFK.*

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer

-- ============================================
-- 1. INTERFACE GRÁFICA (UI)
-- ============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrainrotHub"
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
Title.Text = "🧠 BRAINROT HUB"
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

-- ============================================
-- 2. SISTEMA DE NOTIFICAÇÃO E BOTÃO
-- ============================================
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
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = notif
    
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
    
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ============================================
-- 3. LÓGICA: AUTO STEAL
-- ============================================
local AutoSteal = false
local StealRange = 15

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

local function GetDistance(obj)
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return math.huge end
    local pos = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChild("HumanoidRootPart"))
    if not pos then return math.huge end
    return (char.HumanoidRootPart.Position - pos.Position).Magnitude
end

task.spawn(function()
    while task.wait(0.2) do
        if AutoSteal then
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then continue end
            
            local nearest, nearestDist = nil, StealRange
            for _, obj in ipairs(GetBrainrots()) do
                local d = GetDistance(obj)
                if d < nearestDist then
                    nearest, nearestDist = obj, d
                end
            end
            
            if nearest then
                local root = nearest:IsA("Model") and nearest.PrimaryPart or nearest
                if root then
                    char.HumanoidRootPart.CFrame = root.CFrame
                    local prompt = nearest:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt then pcall(function() fireproximityprompt(prompt) end) end
                end
            end
        end
    end
end)

CreateButton("🔄 Auto Steal (Roubar)", function()
    AutoSteal = not AutoSteal
    Notify("Auto Steal: " .. (AutoSteal and "ON" or "OFF"))
end)

-- ============================================
-- 4. LÓGICA: AUTO SELL
-- ============================================
local AutoSell = false

local function FindSellPrompt()
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local n = string.lower(obj.ActionText .. " " .. obj.ObjectText)
            if n:find("sell") or n:find("vender") then
                return obj
            end
        end
    end
    return nil
end

task.spawn(function()
    while task.wait(1) do
        if AutoSell then
            local prompt = FindSellPrompt()
            if prompt then
                local parent = prompt.Parent
                if parent:IsA("Model") and parent.PrimaryPart then
                    local char = LocalPlayer.Character
                    if char and char:FindFirstChild("HumanoidRootPart") then
                        char.HumanoidRootPart.CFrame = parent.PrimaryPart.CFrame * CFrame.new(0, 0, 3)
                        pcall(function() fireproximityprompt(prompt) end)
                    end
                end
            end
        end
    end
end)

CreateButton("🏷️ Auto Sell (Vender)", function()
    AutoSell = not AutoSell
    Notify("Auto Sell: " .. (AutoSell and "ON" or "OFF"))
end)

-- ============================================
-- 5. LÓGICA: AUTO COLLECT (Drops no chão)
-- ============================================
local AutoCollect = false

task.spawn(function()
    while task.wait(0.5) do
        if AutoCollect then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local parent = obj.Parent
                    if parent and parent:IsA("BasePart") then
                        local char = LocalPlayer.Character
                        if char and char:FindFirstChild("HumanoidRootPart") then
                            local dist = (char.HumanoidRootPart.Position - parent.Position).Magnitude
                            if dist < 30 then
                                pcall(function() fireproximityprompt(obj) end)
                            end
                        end
                    end
                end
            end
        end
    end
end)

CreateButton("💰 Auto Collect", function()
    AutoCollect = not AutoCollect
    Notify("Auto Collect: " .. (AutoCollect and "ON" or "OFF"))
end)

-- ============================================
-- 6. LÓGICA: SPEED E JUMP
-- ============================================
local SpeedValue = 50
local JumpValue = 100

local function ApplySpeed()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = SpeedValue
        hum.UseJumpPower = true
        hum.JumpPower = JumpValue
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    ApplySpeed()
end)

CreateButton("⚡ Aplicar Speed (50)", function()
    SpeedValue = (SpeedValue == 50 and 100) or (SpeedValue == 100 and 150) or 50
    ApplySpeed()
    Notify("Speed alterado para: " .. SpeedValue)
end)

-- ============================================
-- 7. LÓGICA: SERVER HOP
-- ============================================
local function HopServer()
    Notify("Procurando servidor...")
    
    local function request(url)
        local ok, res = pcall(function()
            if syn and syn.request then return syn.request({Url = url, Method = "GET"}).Body end
            if request then return request({Url = url, Method = "GET"}).Body end
            return game:HttpGet(url)
        end)
        return ok and res or nil
    end

    local api = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
    local body = request(api)
    
    if not body then
        Notify("Erro na API. Rejoin padrão.")
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
        return
    end

    local success, response = pcall(function() return HttpService:JSONDecode(body) end)
    if not success or not response.data then
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
        return
    end
    
    local servers = {}
    for _, srv in ipairs(response.data) do
        if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
            table.insert(servers, srv.id)
        end
    end
    
    if #servers > 0 then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[1], LocalPlayer)
    else
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end
end

CreateButton("🌐 Trocar de Servidor", HopServer)

CreateButton("🔁 Rejoin", function()
    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

-- ============================================
-- 8. ANTI-AFK
-- ============================================
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

Notify("Hub Carregado com Sucesso!")
print("[Brainrot Hub] Script unificado carregado.")