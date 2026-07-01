local Settings = {
    Enabled = true,
    LockKey = Enum.KeyCode.Q,
    TargetPart = "HumanoidRootPart",
    Smoothness = 0.05,
    MaxDistance = 500,
    TeamCheck = false,
    WallCheck = false,
    ShowVisualRing = true
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CurrentTarget = nil
local IsLocked = false
local HighlightBox = nil

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CamLockUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 120, 0, 45)
ToggleButton.Position = UDim2.new(0.85, -60, 0.15, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleButton.BorderSizePixel = 2
ToggleButton.BorderColor3 = Color3.fromRGB(255, 0, 0)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.TextSize = 16
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "CamLock: OFF"
ToggleButton.ClipsDescendants = true
ToggleButton.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = ToggleButton

local function UpdateUI()
    if IsLocked then
        ToggleButton.Text = "CamLock: ON"
        ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 0)
        ToggleButton.BorderColor3 = Color3.fromRGB(0, 255, 0)
    else
        ToggleButton.Text = "CamLock: OFF"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        ToggleButton.BorderColor3 = Color3.fromRGB(255, 0, 0)
    end
end

local function GetClosestPlayer()
    local ClosestDistance = Settings.MaxDistance
    local SelectedPlayer = nil
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local Character = player.Character
            if Character and Character:FindFirstChild("Humanoid") and Character.Humanoid.Health > 0 then
                local Part = Character:FindFirstChild(Settings.TargetPart)
                if Part then
                    local MyPart = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if MyPart then
                        local Distance = (Part.Position - MyPart.Position).Magnitude
                        if Distance < ClosestDistance then
                            if not Settings.TeamCheck or player.Team ~= LocalPlayer.Team then
                                ClosestDistance = Distance
                                SelectedPlayer = player
                            end
                        end
                    end
                end
            end
        end
    end
    return SelectedPlayer
end

local function CreateVisuals(character)
    if not Settings.ShowVisualRing then return end
    
    if not HighlightBox then
        HighlightBox = Instance.new("Highlight")
        HighlightBox.FillColor = Color3.fromRGB(255, 0, 0)
        HighlightBox.FillTransparency = 0.5
        HighlightBox.OutlineColor = Color3.fromRGB(255, 255, 255)
        HighlightBox.OutlineTransparency = 0
    end
    HighlightBox.Adornee = character
    HighlightBox.Parent = character
end

local function ClearVisuals()
    if HighlightBox then
        HighlightBox.Adornee = nil
        HighlightBox.Parent = nil
    end
end

local function ToggleLock()
    if not Settings.Enabled then return end
    
    IsLocked = not IsLocked
    
    if IsLocked then
        CurrentTarget = GetClosestPlayer()
        if CurrentTarget and CurrentTarget.Character then
            CreateVisuals(CurrentTarget.Character)
        else
            IsLocked = false
        end
    else
        CurrentTarget = nil
        ClearVisuals()
    end
    
    UpdateUI()
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Settings.LockKey then
        ToggleLock()
    end
end)

ToggleButton.MouseButton1Click:Connect(function()
    ToggleLock()
end)

RunService.RenderStepped:Connect(function()
    if IsLocked and CurrentTarget and CurrentTarget.Character then
        local TargetPart = CurrentTarget.Character:FindFirstChild(Settings.TargetPart)
        local Humanoid = CurrentTarget.Character:FindFirstChild("Humanoid")
        
        if TargetPart and Humanoid and Humanoid.Health > 0 then
            local TargetPosition = TargetPart.Position
            local CurrentCameraCFrame = Camera.CFrame
            local NewLookAt = CFrame.new(CurrentCameraCFrame.Position, TargetPosition)
            Camera.CFrame = CurrentCameraCFrame:Lerp(NewLookAt, 1 - Settings.Smoothness)
        else
            local NextTarget = GetClosestPlayer()
            if NextTarget then
                CurrentTarget = NextTarget
                CreateVisuals(CurrentTarget.Character)
            else
                IsLocked = false
                CurrentTarget = nil
                ClearVisuals()
                UpdateUI()
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if CurrentTarget == player then
        IsLocked = false
        CurrentTarget = nil
        ClearVisuals()
        UpdateUI()
    end
end)
