-- // SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- // VARIABLES
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

-- // CONFIG
local Settings = {
    Aim = true,
    Part = "Head",
    Smooth = 0.30,
    FOV = 200,
    TeamCheck = false,
    WallCheck = false,
    ShowFOV = true,
    Predict = true,
    Strength = 1.5,
    
    ESP = true,
    Box = true,
    HP = true,
    Dist = true,
    Line = true,
    
    FlySpeed = 70,
    RunSpeed = 60,
    JumpPower = 150,
    Through = false,
    Gun = false,
}

local Fly = false
local GunMode = false
local Speed = false
local Jump = false

-- // DRAWINGS
local Circle = Drawing.new("Circle")
Circle.Visible = Settings.ShowFOV
Circle.Color = Color3.new(1, 0.4, 0)
Circle.Radius = Settings.FOV
Circle.Thickness = 1
Circle.Position = Camera.ViewportSize / 2

local Objects = {}

-- // FUNCTIONS
local function GetNearest()
    local Last = math.huge
    local Target = nil
    local Char = nil
    local Root = nil

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer then
            if not Settings.TeamCheck or v.Team ~= LocalPlayer.Team then
                local Model = v.Character
                if Model then
                    local Hum = Model:FindFirstChildOfClass("Humanoid")
                    local Head = Model:FindFirstChild("Head")
                    local HRP = Model:FindFirstChild("HumanoidRootPart")
                    if Hum and Head and HRP and Hum.Health > 0 then
                        local Dist = (HRP.Position - Camera.CFrame.Position).Magnitude
                        if Dist < Last and Dist <= 2000 then
                            Last = Dist
                            Target = Head
                            Char = Model
                            Root = HRP
                        end
                    end
                end
            end
        end
    end
    return Target, Char, Root
end

-- // ESP
local function MakeESP(Player)
    if Objects[Player] then return end
    
    local Box = Drawing.new("Square")
    Box.Color = Color3.new(1,1,1)
    Box.Thickness = 1
    Box.Filled = false
    Box.Visible = false
    
    local Info = Drawing.new("Text")
    Info.Color = Color3.new(1,1,1)
    Info.Size = 14
    Info.Center = true
    Info.Visible = false
    
    local Health = Drawing.new("Square")
    Health.Color = Color3.new(0,1,0)
    Health.Filled = true
    Health.Thickness = 1
    Health.Visible = false
    
    local Tracer = Drawing.new("Line")
    Tracer.Color = Color3.new(1,1,1)
    Tracer.Thickness = 1
    Tracer.Visible = false
    
    Objects[Player] = {
        Box = Box,
        Info = Info,
        HP = Health,
        Line = Tracer
    }
end

local function Update()
    for Player, Obj in pairs(Objects) do
        local Char = Player.Character
        if Char and Settings.ESP then
            local Hum = Char:FindFirstChildOfClass("Humanoid")
            local HRP = Char:FindFirstChild("HumanoidRootPart")
            if Hum and HRP then
                local Vec, OnScreen = Camera:WorldToViewportPoint(HRP.Position)
                if OnScreen then
                    local Height = (Camera:WorldToViewportPoint(HRP.Position - Vector3.new(0,3,0)).Y - Camera:WorldToViewportPoint(HRP.Position + Vector3.new(0,3,0)).Y)
                    local Width = Height / 1.5
                    
                    Obj.Box.Size = Vector2.new(Width, Height)
                    Obj.Box.Position = Vector2.new(Vec.X - Width / 2, Vec.Y - Height / 2)
                    Obj.Box.Visible = Settings.Box
                    
                    local Distance = math.floor((HRP.Position - Camera.CFrame.Position).Magnitude)
                    Obj.Info.Text = Distance .. "m"
                    Obj.Info.Position = Vector2.new(Vec.X, Vec.Y - Height / 2 - 15)
                    Obj.Info.Visible = Settings.Dist
                    
                    Obj.HP.Size = Vector2.new(2, Height * (Hum.Health / Hum.MaxHealth))
                    Obj.HP.Position = Vector2.new(Vec.X - Width / 2 - 5, Vec.Y - Height / 2)
                    Obj.HP.Color = Color3.new(1 - (Hum.Health / Hum.MaxHealth), (Hum.Health / Hum.MaxHealth), 0)
                    Obj.HP.Visible = Settings.HP
                    
                    Obj.Line.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    Obj.Line.To = Vector2.new(Vec.X, Vec.Y)
                    Obj.Line.Visible = Settings.Line
                else
                    Obj.Box.Visible = false
                    Obj.Info.Visible = false
                    Obj.HP.Visible = false
                    Obj.Line.Visible = false
                end
            end
        end
    end
end

-- // INIT
for _, v in pairs(Players:GetPlayers()) do
    if v ~= LocalPlayer then MakeESP(v) end
end
Players.PlayerAdded:Connect(function(v) MakeESP(v) end)

-- // MAIN
RunService.RenderStepped:Connect(function()
    Circle.Radius = Settings.FOV
    Circle.Visible = Settings.ShowFOV
    
    -- AIM
    if Settings.Aim then
        local Target, Char, Root = GetNearest()
        if Target and Root then
            local Current = Camera.CFrame
            local Pos = Target.Position
            if Settings.Predict and Root.Velocity.Magnitude > 1 then
                Pos = Pos + (Root.Velocity * Settings.Strength)
            end
            local NewCF = CFrame.new(Current.Position, Pos)
            Camera.CFrame = Current:Lerp(NewCF, Settings.Smooth)
        end
    end
    
    Update()
    
    -- FLY
    if Fly and HumanoidRootPart then
        local Move = Vector3.new()
        local CamCF = Camera.CFrame
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then Move += CamCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then Move -= CamCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then Move -= CamCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then Move += CamCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then Move += Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then Move -= Vector3.new(0,1,0) end
        
        HumanoidRootPart.Velocity = Move * Settings.FlySpeed
    end
    
    -- SPEED
    if Speed and Humanoid then
        Humanoid.WalkSpeed = Settings.RunSpeed
    else
        Humanoid.WalkSpeed = 16
    end
    
    -- JUMP
    if Jump and Humanoid then
        Humanoid.JumpPower = Settings.JumpPower
    else
        Humanoid.JumpPower = 50
    end
    
    -- NOCLIP
    if Character then
        for _, Part in pairs(Character:GetChildren()) do
            if Part:IsA("BasePart") then
                Part.CanCollide = not Settings.Through
            end
        end
    end
end)

-- // GUN
local function Fire()
    local Bullet = Instance.new("Part")
    Bullet.Size = Vector3.new(0.2,0.2,0.2)
    Bullet.Shape = Enum.PartType.Ball
    Bullet.Position = Camera.CFrame.Position
    Bullet.Anchored = false
    Bullet.CanCollide = false
    Bullet.Material = Enum.Material.Neon
    Bullet.Color = Color3.new(1,1,0)
    Bullet.Parent = Workspace
    
    local Vel = Instance.new("BodyVelocity")
    Vel.Velocity = Camera.CFrame.LookVector * 1200
    Vel.MaxForce = Vector3.new(1e4,1e4,1e4)
    Vel.Parent = Bullet
    
    game.Debris:AddItem(Bullet, 2)
end

UserInputService.InputChanged:Connect(function(Input)
    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
        if GunMode then Fire() end
    end
end)

-- // TELEPORT FUNCTION
local function TP()
    local Target, Char, Root = GetNearest()
    if Root then
        HumanoidRootPart.CFrame = Root.CFrame * CFrame.new(0,0,-5)
    end
end

-- =============================================
--          RC HUB STYLE UI - SMALL BOX
-- =============================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "UI"
GUI.Parent = game:GetService("CoreGui")
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Global

-- // MAIN WINDOW (SMALL SIZE LIKE RC HUB)
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 200, 0, 350)
Main.Position = UDim2.new(0.02, 0, 0.2, 0)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
Main.BorderSizePixel = 1
Main.BorderColor3 = Color3.fromRGB(255, 140, 0)
Main.Active = true
Main.Draggable = true
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 6)
Corner.Parent = Main

-- // TOP BAR
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 28)
Top.Position = UDim2.new(0,0,0,0)
Top.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Top.BorderSizePixel = 0
Top.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,1,0)
Title.BackgroundTransparency = 1
Title.Text = "RC HUB"
Title.TextColor3 = Color3.new(1, 0.6, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Top

-- // BUTTONS
local function Btn(Text, Pos, Func)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.9, 0, 0, 36)
    Button.Position = Pos
    Button.BackgroundColor3 = Color3.fromRGB(25,25,25)
    Button.BorderSizePixel = 1
    Button.BorderColor3 = Color3.fromRGB(255,140,0)
    Button.Text = Text
    Button.TextColor3 = Color3.new(1,1,1)
    Button.Font = Enum.Font.GothamBold
    Button.TextSize = 13
    Button.Parent = Main
    
    local Corn = Instance.new("UICorner")
    Corn.CornerRadius = UDim.new(0,4)
    Corn.Parent = Button
    
    Button.MouseButton1Click:Connect(Func)
    return Button
end

-- // ADD BUTTONS
Btn("🛸 FLY", UDim2.new(0.05,0,0.10,0), function()
    Fly = not Fly
    if Fly then
        Humanoid.PlatformStand = true
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
    else
        Humanoid.PlatformStand = false
        Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
    end
end)

Btn("🔫 GUN", UDim2.new(0.05,0,0.22,0), function()
    GunMode = not GunMode
end)

Btn("💨 SPEED", UDim2.new(0.05,0,0.34,0), function()
    Speed = not Speed
end)

Btn("🦘 JUMP", UDim2.new(0.05,0,0.46,0), function()
    Jump = not Jump
end)

Btn("👻 WALL", UDim2.new(0.05,0,0.58,0), function()
    Settings.Through = not Settings.Through
end)

Btn("🎯 AIM", UDim2.new(0.05,0,0.70,0), function()
    Settings.Aim = not Settings.Aim
end)

Btn("🚀 TP", UDim2.new(0.05,0,0.82,0), function()
    TP()
end)
