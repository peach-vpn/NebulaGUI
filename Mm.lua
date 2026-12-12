-- file: fust_full.lua
-- runtime: Roblox Luau (Executor: Delta, Fluxus, Krnl, Synapse)
-- target: Fust Survival [CHRISTMAS EVENT]
-- features: Aimbot, ESP, Hitbox, Fly, Noclip, Speed/Jump, FOV, PC Keybinds, Mobile UI

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- /////////// CONFIG ///////////
local Config = {
    Aimbot = false,
    AimbotKey = Enum.KeyCode.E,
    AimbotSmooth = 0.25,
    AimbotFOV = 120,
    AimPart = "Head",
    
    ESP = false,
    ESPKey = Enum.KeyCode.Q,
    
    Hitbox = false,
    HitboxKey = Enum.KeyCode.H,
    HitboxSize = 15,
    
    Fly = false,
    FlyKey = Enum.KeyCode.F,
    FlySpeed = 80,
    
    Noclip = false,
    NoclipKey = Enum.KeyCode.N,
    
    Speed = false,
    SpeedKey = Enum.KeyCode.G,
    WalkSpeed = 60,
    JumpPower = 100,
}

-- /////////// FOV CIRCLE (PC/Mobile) ///////////
local fovGui = Instance.new("ScreenGui")
fovGui.Name = "FOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.Parent = PlayerGui

local fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(Config.AimbotFOV * 2, Config.AimbotFOV * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Parent = fovGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(0, 170, 255)
fovStroke.Thickness = 2
fovStroke.Transparency = 0.2
fovStroke.Parent = fovCircle

RunService.RenderStepped:Connect(function()
    local vp = Camera.ViewportSize
    fovCircle.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
    fovCircle.Size = UDim2.fromOffset(Config.AimbotFOV * 2, Config.AimbotFOV * 2)
    fovStroke.Color = Config.Aimbot and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(0, 170, 255)
end)

-- /////////// ESP (Drawing API) ///////////
local espData = {}
local function createESP(plr)
    if plr == LocalPlayer then return end
    local box = Drawing.new("Square")
    box.Thickness = 1.5; box.Color = Color3.fromRGB(255, 40, 40); box.Filled = false; box.Visible = false
    
    local nm = Drawing.new("Text")
    nm.Size = 14; nm.Center = true; nm.Outline = true; nm.Color = Color3.fromRGB(255,255,255); nm.Visible = false
    
    local hp = Drawing.new("Square")
    hp.Thickness = 1; hp.Filled = true; hp.Color = Color3.fromRGB(0,255,0); hp.Visible = false
    
    espData[plr] = {box=box, name=nm, hp=hp}

    RunService.RenderStepped:Connect(function()
        local c = plr.Character
        if not Config.ESP or not c or not c:FindFirstChild("HumanoidRootPart") or not c:FindFirstChild("Humanoid") then
            box.Visible=false; nm.Visible=false; hp.Visible=false; return
        end
        local hum = c.Humanoid
        if hum.Health <= 0 then box.Visible=false; nm.Visible=false; hp.Visible=false; return end
        
        local hrp = c.HumanoidRootPart
        local pos, on = Camera:WorldToViewportPoint(hrp.Position)
        if not on then box.Visible=false; nm.Visible=false; hp.Visible=false; return end
        
        local head = c:FindFirstChild("Head")
        if not head then return end
        
        local hpPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,1,0))
        local fpPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0,3,0))
        local h = math.abs(hpPos.Y - fpPos.Y)
        local w = h / 2
        
        -- Box
        box.Size = Vector2.new(w, h)
        box.Position = Vector2.new(pos.X - w/2, hpPos.Y)
        box.Visible = true
        
        -- Name
        nm.Text = plr.Name
        nm.Position = Vector2.new(pos.X, hpPos.Y - 18)
        nm.Visible = true
        
        -- Health
        local pct = hum.Health / hum.MaxHealth
        hp.Size = Vector2.new(3, h * pct)
        hp.Position = Vector2.new(pos.X - w/2 - 6, hpPos.Y + h * (1 - pct))
        hp.Color = Color3.fromRGB(255*(1-pct), 255*pct, 0)
        hp.Visible = true
    end)
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)

-- /////////// AIMBOT ///////////
local aiming = false
RunService.RenderStepped:Connect(function()
    if not Config.Aimbot or not aiming then return end
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    local closest, minD = nil, Config.AimbotFOV
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") then
            if p.Character.Humanoid.Health > 0 then
                local part = p.Character:FindFirstChild(Config.AimPart) or p.Character.HumanoidRootPart
                local s, on = Camera:WorldToViewportPoint(part.Position)
                if on then
                    local d = (Vector2.new(s.X, s.Y) - center).Magnitude
                    if d < minD then 
                        minD = d
                        closest = part 
                    end
                end
            end
        end
    end
    
    if closest then
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, closest.Position), Config.AimbotSmooth)
    end
end)

-- /////////// PLAYER MODS (FLY, NOCLIP, SPEED, HITBOX) ///////////
local flyBV, flyConn
local function updateFly()
    local c = LocalPlayer.Character
    if not c or not c:FindFirstChild("HumanoidRootPart") then return end
    local hrp = c.HumanoidRootPart
    
    if Config.Fly then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity", hrp)
            flyBV.MaxForce = Vector3.new(1e5,1e5,1e5)
            flyBV.Velocity = Vector3.zero
        end
        if not flyConn then
            flyConn = RunService.RenderStepped:Connect(function()
                if not Config.Fly then return end
                local dir = Vector3.zero
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0,1,0) end
                flyBV.Velocity = dir.Magnitude > 0 and (dir.Unit * Config.FlySpeed) or Vector3.zero
            end)
        end
    else
        if flyConn then flyConn:Disconnect(); flyConn = nil end
        if flyBV then flyBV:Destroy(); flyBV = nil end
    end
end

RunService.Stepped:Connect(function()
    local c = LocalPlayer.Character
    if not c then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if Config.Speed then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
        hum.UseJumpPower = true
    end

    if Config.Noclip then
        for _, v in ipairs(c:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = p.Character.HumanoidRootPart
            if Config.Hitbox then
                hrp.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
                hrp.Transparency = 0.5
                hrp.CanCollide = false
            else
                if hrp.Size.X > 5 then
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                    hrp.CanCollide = true
                end
            end
        end
    end
end)

-- /////////// UI & KEYBINDS ///////////
local uiGui = Instance.new("ScreenGui")
uiGui.Name = "FustToggles"
uiGui.ResetOnSpawn = false
uiGui.Parent = PlayerGui

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 140, 0, 260)
panel.Position = UDim2.new(0, 10, 0.5, -130)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
panel.BackgroundTransparency = 0.15
panel.BorderSizePixel = 0
panel.Active = true
panel.Draggable = true
panel.Parent = uiGui
local pc = Instance.new("UICorner", panel); pc.CornerRadius = UDim.new(0, 8)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, 0, 0, 28)
titleLbl.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
titleLbl.BorderSizePixel = 0
titleLbl.Text = "FUST CHEAT"
titleLbl.TextColor3 = Color3.fromRGB(255,255,255)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.Parent = panel
local tc = Instance.new("UICorner", titleLbl); tc.CornerRadius = UDim.new(0, 8)

local toggleButtons = {}

local function refreshUI()
    for k, v in pairs(toggleButtons) do
        v.btn.Text = v.name .. ": " .. (Config[k] and "ON" or "OFF")
        v.btn.BackgroundColor3 = Config[k] and Color3.fromRGB(0, 160, 80) or Color3.fromRGB(40, 40, 48)
    end
end

local function makeBtn(name, key, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 32)
    btn.Position = UDim2.new(0, 8, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.Text = name .. ": " .. (Config[key] and "ON" or "OFF")
    btn.Parent = panel
    local c = Instance.new("UICorner", btn); c.CornerRadius = UDim.new(0, 6)
    toggleButtons[key] = {btn=btn, name=name}

    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        if key == "Fly" then updateFly() end
        refreshUI()
    end)
end

makeBtn("AIMBOT (E)", "Aimbot", 32)
makeBtn("ESP (Q)", "ESP", 68)
makeBtn("HITBOX (H)", "Hitbox", 104)
makeBtn("FLY (F)", "Fly", 140)
makeBtn("NOCLIP (N)", "Noclip", 176)
makeBtn("SPEED (G)", "Speed", 212)

refreshUI()

UserInputService.InputBegan:Connect(function(inp, gp)
    if gp then return end
    if inp.KeyCode == Config.AimbotKey then aiming = true end
    if inp.KeyCode == Config.ESPKey then Config.ESP = not Config.ESP; refreshUI() end
    if inp.KeyCode == Config.HitboxKey then Config.Hitbox = not Config.Hitbox; refreshUI() end
    if inp.KeyCode == Config.FlyKey then Config.Fly = not Config.Fly; updateFly(); refreshUI() end
    if inp.KeyCode == Config.NoclipKey then Config.Noclip = not Config.Noclip; refreshUI() end
    if inp.KeyCode == Config.SpeedKey then Config.Speed = not Config.Speed; refreshUI() end
end)

UserInputService.InputEnded:Connect(function(inp)
    if inp.KeyCode == Config.AimbotKey then aiming = false end
end)
