local ScreenGui = Instance.new("ScreenGui")
local ToggleButton = Instance.new("TextButton")
local UICorner = Instance.new("UICorner")

ScreenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

ToggleButton.Name = "GlitchPerfectUI"
ToggleButton.Parent = ScreenGui
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleButton.Position = UDim2.new(0.05, 0, 0.4, 0)
ToggleButton.Size = UDim2.new(0, 140, 0, 50)
ToggleButton.Font = Enum.Font.SourceSansBold
ToggleButton.Text = "Start"
ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 150)
ToggleButton.TextSize = 22.0
ToggleButton.Active = true
ToggleButton.Draggable = true

UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = ToggleButton

local player = game.Players.LocalPlayer
local runService = game:GetService("RunService")
local workspace = game:GetService("Workspace")
local camera = workspace.CurrentCamera

local isRunning = false
local loopConnection = nil
local originalCamCFrame = nil
local startHRPPosition = nil
local hologramCache = {}
local maxHolograms = 3

local glitchAnimID = "rbxassetid://180436334" 
local currentTrack = nil

local function clearHolograms()
    for _, item in pairs(hologramCache) do
        if item and item.Parent then item:Destroy() end
    end
    hologramCache = {}
end

local function makeGhost(char)
    if #hologramCache >= maxHolograms then
        local oldest = table.remove(hologramCache, 1)
        if oldest and oldest.Parent then
            oldest:Destroy()
        end
    end

    local ghostModel = Instance.new("Model")
    ghostModel.Name = "Hologram"
    ghostModel.Parent = workspace
    table.insert(hologramCache, ghostModel)
    
    for _, part in pairs(char:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            local ghost = Instance.new("Part")
            ghost.Size = part.Size
            ghost.CFrame = part.CFrame
            ghost.Color = Color3.fromRGB(0, 255, 255)
            ghost.Transparency = 0.6
            ghost.Anchored = true
            ghost.CanCollide = false
            ghost.Parent = ghostModel
        end
    end
end

local function startEffect()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChildOfClass("Humanoid") then return end
    local hrp = char.HumanoidRootPart
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    
    local anim = Instance.new("Animation")
    anim.AnimationId = glitchAnimID
    currentTrack = humanoid:LoadAnimation(anim)
    currentTrack.Priority = Enum.AnimationPriority.Action
    currentTrack:Play()
    currentTrack:AdjustSpeed(8.0)

    startHRPPosition = hrp.CFrame * CFrame.new(0, 8, 0)
    originalCamCFrame = camera.CFrame
    camera.CameraType = Enum.CameraType.Scriptable

    loopConnection = runService.RenderStepped:Connect(function()
        if not char or not hrp.Parent then return end
        
        camera.CFrame = originalCamCFrame
        
        local rx = math.random(-15, 15)
        local rz = math.random(-15, 15)
        local ry = math.random(-2, 2)
        
        local rotX = math.rad(math.random(-180, 180))
        local rotY = math.rad(math.random(-180, 180))
        local rotZ = math.rad(math.random(-180, 180))
        
        hrp.CFrame = startHRPPosition * CFrame.new(rx, ry, rz) * CFrame.Angles(rotX, rotY, rotZ)
        
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        
        makeGhost(char)
    end)
end

local function stopEffect()
    if loopConnection then
        loopConnection:Disconnect()
        loopConnection = nil
    end
    
    if currentTrack then
        currentTrack:Stop()
        currentTrack:Destroy()
        currentTrack = nil
    end
    
    camera.CameraType = Enum.CameraType.Custom
    clearHolograms()
    
    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") and startHRPPosition then
        local hrp = char.HumanoidRootPart
        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        
        local groundPos = startHRPPosition * CFrame.new(0, -8, 0)
        hrp.CFrame = groundPos
        
        task.spawn(function()
            local t = 0
            while t < 0.5 do
                hrp.CFrame = groundPos
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                t = t + runService.Heartbeat:Wait()
            end
        end)
    end
end

ToggleButton.MouseButton1Click:Connect(function()
    isRunning = not isRunning
    if isRunning then
        ToggleButton.Text = "Stop"
        ToggleButton.TextColor3 = Color3.fromRGB(255, 50, 50)
        startEffect()
    else
        ToggleButton.Text = "Start"
        ToggleButton.TextColor3 = Color3.fromRGB(0, 255, 150)
        stopEffect()
    end
end)
