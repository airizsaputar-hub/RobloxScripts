-- Roblox GUI Menu Script
-- Fitur: Fly, Infinity Jump, ESP
-- Toggle Menu: M
-- Toggle Fly: Fly Button + Slider untuk speed
-- Toggle Infinite Jump: IJ Button
-- Toggle ESP: ESP Button

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = workspace.CurrentCamera

-- Variables
local flyEnabled = false
local flySpeed = 60
local infJumpEnabled = false
local espEnabled = false
local flying = false
local bv = nil

-- UI
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.Name = "CustomMenu"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0,250,0,200)
Frame.Position = UDim2.new(0,50,0,50)
Frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
Frame.BorderSizePixel = 0
Frame.Visible = true

-- Title
local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "Script Menu"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(40,40,40)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 20

-- Fly Button
local FlyBtn = Instance.new("TextButton", Frame)
FlyBtn.Size = UDim2.new(0,100,0,30)
FlyBtn.Position = UDim2.new(0,10,0,40)
FlyBtn.Text = "Fly: OFF"
FlyBtn.TextColor3 = Color3.new(1,1,1)
FlyBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
FlyBtn.Font = Enum.Font.SourceSans
FlyBtn.TextSize = 18

-- Fly Speed Slider
local FlySlider = Instance.new("TextBox", Frame)
FlySlider.Size = UDim2.new(0,80,0,30)
FlySlider.Position = UDim2.new(0,120,0,40)
FlySlider.Text = tostring(flySpeed)
FlySlider.ClearTextOnFocus = false
FlySlider.TextColor3 = Color3.new(1,1,1)
FlySlider.BackgroundColor3 = Color3.fromRGB(50,50,50)

-- Infinite Jump Button
local IJBtn = Instance.new("TextButton", Frame)
IJBtn.Size = UDim2.new(0,100,0,30)
IJBtn.Position = UDim2.new(0,10,0,80)
IJBtn.Text = "Inf Jump: OFF"
IJBtn.TextColor3 = Color3.new(1,1,1)
IJBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
IJBtn.Font = Enum.Font.SourceSans
IJBtn.TextSize = 18

-- ESP Button
local ESPBtn = Instance.new("TextButton", Frame)
ESPBtn.Size = UDim2.new(0,100,0,30)
ESPBtn.Position = UDim2.new(0,10,0,120)
ESPBtn.Text = "ESP: OFF"
ESPBtn.TextColor3 = Color3.new(1,1,1)
ESPBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
ESPBtn.Font = Enum.Font.SourceSans
ESPBtn.TextSize = 18

-- Toggle Menu
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.M then
        Frame.Visible = not Frame.Visible
    end
end)

-- Fly toggle
FlyBtn.MouseButton1Click:Connect(function()
    flyEnabled = not flyEnabled
    FlyBtn.Text = "Fly: "..(flyEnabled and "ON" or "OFF")
end)

-- Update fly speed
FlySlider.FocusLost:Connect(function(enterPressed)
    local val = tonumber(FlySlider.Text)
    if val then
        flySpeed = val
    else
        FlySlider.Text = tostring(flySpeed)
    end
end)

-- Infinite Jump toggle
IJBtn.MouseButton1Click:Connect(function()
    infJumpEnabled = not infJumpEnabled
    IJBtn.Text = "Inf Jump: "..(infJumpEnabled and "ON" or "OFF")
end)

-- ESP toggle
ESPBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    ESPBtn.Text = "ESP: "..(espEnabled and "ON" or "OFF")
end)

-- Fly logic
local function initFly()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local hrp = LocalPlayer.Character.HumanoidRootPart
    if not bv then
        bv = Instance.new("BodyVelocity", hrp)
        bv.MaxForce = Vector3.new(400000,400000,400000)
        bv.Velocity = Vector3.new(0,0,0)
        bv.Enabled = false
    end
    flying = flyEnabled
end

-- Infinite Jump
LocalPlayer.Character.Humanoid.Jumping:Connect(function(active)
    if infJumpEnabled then
        LocalPlayer.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ESP logic
local espObjects = {}
local function updateESP()
    if not espEnabled then
        for _,v in pairs(espObjects) do
            if v and v:FindFirstChild("Billboard") then
                v.Billboard:Destroy()
            end
        end
        espObjects = {}
        return
    end
    for _,player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            if not espObjects[player] then
                local billboard = Instance.new("BillboardGui")
                billboard.Name = "Billboard"
                billboard.Size = UDim2.new(0,100,0,50)
                billboard.Adornee = player.Character.HumanoidRootPart
                billboard.AlwaysOnTop = true
                local text = Instance.new("TextLabel", billboard)
                text.Size = UDim2.new(1,0,1,0)
                text.BackgroundTransparency = 1
                text.Text = player.Name
                text.TextColor3 = Color3.fromRGB(255,0,0)
                text.TextScaled = true
                espObjects[player] = player.Character
                billboard.Parent = player.Character.HumanoidRootPart
            end
        end
    end
end

-- Main update
RunService.RenderStepped:Connect(function()
    initFly()
    if flyEnabled and bv then
        local move = Vector3.new()
        local cam = workspace.CurrentCamera.CFrame
        local uis = UserInputService
        if uis:IsKeyDown(Enum.KeyCode.W) then move = move + cam.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.S) then move = move - cam.LookVector end
        if uis:IsKeyDown(Enum.KeyCode.A) then move = move - cam.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.D) then move = move + cam.RightVector end
        if uis:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if uis:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        if move.Magnitude > 0 then
            bv.Velocity = move.Unit * flySpeed
        else
            bv.Velocity = Vector3.new(0,0,0)
        end
    elseif bv then
        bv.Velocity = Vector3.new(0,0,0)
    end

    updateESP()
end)