--[[
    NEXUS HUB - VERSIÓN 0.2 (BASE TIGY)
    Código base copiado de Tigy para su posterior refactorización.
    ---

    NOTA: Este es el código monolítico original. Nuestro objetivo es descomponerlo.
--]]

-- Carga de la librería de UI (Rayfield)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/H7-Red/Rayfield/main/source"))()

-- Variables y Servicios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Variables de Estado (Flags)
local Aimbot = false
local AimbotKey = Enum.UserInputType.MouseButton2
local AimbotPart = "Head"
local AimbotSmoothness = 0.15
local AimbotFOV = 50
local ESP = false
local ESP_Boxes = true
local ESP_Names = true
local ESP_Distance = true
local ESP_Color = Color3.fromRGB(255, 0, 0)
local TriggerBot = false
local TriggerBotKey = Enum.UserInputType.MouseButton1
local TriggerBotDelay = 0.1
local NoClip = false
local InfiniteJump = false

-- Funciones de Utilidad
local function GetClosestPlayerToCursor()
    local ClosestPlayer = nil
    local ShortestDistance = AimbotFOV
    
    for _, Player in pairs(Players:GetPlayers()) do
        if Player ~= LocalPlayer and Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character:FindFirstChild(AimbotPart) and Player.Character.Humanoid.Health > 0 then
            local OnScreen, Pos = Camera:WorldToScreenPoint(Player.Character[AimbotPart].Position)
            if OnScreen then
                local Distance = (Vector2.new(Pos.X, Pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                if Distance < ShortestDistance then
                    ShortestDistance = Distance
                    ClosestPlayer = Player
                end
            end
        end
    end
    return ClosestPlayer
end

local function CreateESP(Player)
    if not Player.Character then return end
    
    local Box = Drawing.new("Square")
    Box.Color = ESP_Color
    Box.Thickness = 1
    Box.Transparency = 1
    Box.Visible = false

    local NameLabel = Drawing.new("Text")
    NameLabel.Color = ESP_Color
    NameLabel.Size = 14
    NameLabel.Center = true
    NameLabel.Outline = true
    NameLabel.Visible = false
    
    local DistanceLabel = Drawing.new("Text")
    DistanceLabel.Color = ESP_Color
    DistanceLabel.Size = 12
    DistanceLabel.Center = true
    DistanceLabel.Outline = true
    DistanceLabel.Visible = false

    local Connection
    Connection = game:GetService("RunService").RenderStepped:Connect(function()
        if Player.Character and Player.Character:FindFirstChild("Humanoid") and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character.Humanoid.Health > 0 and ESP then
            local RootPart = Player.Character.HumanoidRootPart
            local Position, OnScreen = Camera:WorldToViewportPoint(RootPart.Position)
            
            if OnScreen then
                local Size = (Camera:WorldToViewportPoint(RootPart.Position - Vector3.new(0, 3, 0)).Y - Position.Y) * 2
                local Offset = Size / 2
                
                -- Box
                Box.Size = Vector2.new(Size, Size * 1.8)
                Box.Position = Vector2.new(Position.X - Offset, Position.Y - Offset * 1.8)
                Box.Visible = ESP_Boxes
                
                -- Name
                NameLabel.Position = Vector2.new(Position.X, Position.Y - Offset * 1.8 - 15)
                NameLabel.Text = Player.Name
                NameLabel.Visible = ESP_Names
                
                -- Distance
                DistanceLabel.Position = Vector2.new(Position.X, Position.Y + Offset * 1.8 + 15)
                DistanceLabel.Text = string.format("%.0f st", (LocalPlayer.Character.HumanoidRootPart.Position - RootPart.Position).Magnitude)
                DistanceLabel.Visible = ESP_Distance
            else
                Box.Visible = false
                NameLabel.Visible = false
                DistanceLabel.Visible = false
            end
        else
            -- Limpiar si el jugador muere o se desactiva el ESP
            Box.Visible = false
            NameLabel.Visible = false
            DistanceLabel.Visible = false
            if not Player.Character or not Player.Character:FindFirstChild("Humanoid") or Player.Character.Humanoid.Health <= 0 then
                Connection:Disconnect()
                Box:Remove()
                NameLabel:Remove()
                DistanceLabel:Remove()
            end
        end
    end)
end

-- Bucle Principal (Heartbeat)
RunService.Heartbeat:Connect(function()
    -- NoClip
    if NoClip and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CanCollide = false
    end
end)

-- Bucle Principal (RenderStepped para precisión)
RunService.RenderStepped:Connect(function()
    -- Aimbot
    if Aimbot and UserInputService:IsMouseButtonPressed(AimbotKey) then
        local Target = GetClosestPlayerToCursor()
        if Target and Target.Character and Target.Character:FindFirstChild(AimbotPart) then
            local TargetPos = Target.Character[AimbotPart].Position
            local CurrentPos = Camera.CFrame.Position
            local NewCFrame = CFrame.new(CurrentPos, TargetPos)
            Camera.CFrame = Camera.CFrame:Lerp(NewCFrame, AimbotSmoothness)
        end
    end
end)

-- Conexión de Eventos
UserInputService.JumpRequest:Connect(function()
    if InfiniteJump then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Enumerated.HumanoidStateType.Jumping")
    end
end)

Mouse.Button1Down:Connect(function()
    if TriggerBot then
        local Target = Mouse.Target
        if Target and Target.Parent:FindFirstChildOfClass("Humanoid") then
            wait(TriggerBotDelay)
            Mouse1Press()
            wait()
            Mouse1Release()
        end
    end
end)

-- Creación de la Interfaz de Usuario (UI) con Rayfield
local Window = Rayfield:CreateWindow({
    -- CAMBIO: Nombre de la ventana
    Name = "Nexus Hub",
    -- CAMBIO: Título de carga
    LoadingTitle = "Nexus Hub",
    -- CAMBIO: Subtítulo de carga
    LoadingSubtitle = "Refactored by Venice",
    ConfigurationSaving = {
        Enabled = true,
        -- CAMBIO: Nombre de la carpeta de configuración para evitar conflictos
        FolderName = "NexusHub",
        FileName = "Config"
    }
})

-- Pestaña de Combate
local CombatTab = Window:CreateTab("Combat", 4483362458)
local AimbotSection = CombatTab:CreateSection("Aimbot")

AimbotSection:CreateToggle({
    Name = "Enabled",
    CurrentValue = false,
    Flag = "AimbotToggle",
    Callback = function(Value)
        Aimbot = Value
    end
})

AimbotSection:CreateDropdown({
    Name = "Aim Part",
    Options = {"Head", "HumanoidRootPart", "Torso"},
    CurrentOption = "Head",
    Flag = "AimbotPartDropdown",
    Callback = function(Option)
        AimbotPart = Option
    end
})

AimbotSection:CreateSlider({
    Name = "Smoothness",
    Range = {0, 1},
    Increment = 0.01,
    CurrentValue = 0.15,
    Flag = "AimbotSmoothnessSlider",
    Callback = function(Value)
        AimbotSmoothness = Value
    end
})

AimbotSection:CreateSlider({
    Name = "FOV",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Flag = "AimbotFOVSlider",
    Callback = function(Value)
        AimbotFOV = Value
    end
})

local TriggerBotSection = CombatTab:CreateSection("TriggerBot")

TriggerBotSection:CreateToggle({
    Name = "Enabled",
    CurrentValue = false,
    Flag = "TriggerBotToggle",
    Callback = function(Value)
        TriggerBot = Value
    end
})

TriggerBotSection:CreateSlider({
    Name = "
