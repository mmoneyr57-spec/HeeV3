-- [[ CONFIGURATION & SERVICE SETUP ]] --
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Settings = {
    AimbotEnabled = false,
    LockPart = "Head",
    FOVRadius = 150,
    RainbowFOV = true,
    AutoShoot = false,
    BulletTracers = true,
    ESPEnabled = false,
}

-- // AUDIO SYSTEM
local function playPingSound()
    local sound = Instance.new("Sound", workspace)
    sound.SoundId = "rbxassetid://9114223141"
    sound.Volume = 1
    sound.PlayOnRemove = true
    sound:Destroy()
end

-- // RAINBOW SYSTEM
local function getRainbowColor()
    return Color3.fromHSV(math.sin(0.5 * tick()) * 0.5 + 0.5, 1, 1)
end

-- // FOV CIRCLE (อยู่ตรงกลางจอ)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 60
FOVCircle.Radius = Settings.FOVRadius
FOVCircle.Filled = false
FOVCircle.Visible = true

RunService.RenderStepped:Connect(function()
    local viewport = Camera.ViewportSize
    FOVCircle.Position = Vector2.new(viewport.X / 2, viewport.Y / 2) -- ตรงกลางจอ
    FOVCircle.Radius = Settings.FOVRadius
    FOVCircle.Color = Settings.RainbowFOV and getRainbowColor() or Color3.fromRGB(255, 255, 255)
end)

-- // AIMBOT CORE
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer 
            and player.Character 
            and player.Character:FindFirstChild(Settings.LockPart) 
            and player.Character:FindFirstChildOfClass("Humanoid") 
            and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            
            local targetPart = player.Character[Settings.LockPart]
            local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
            
            if onScreen then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                
                if distance < shortestDistance and distance <= Settings.FOVRadius then
                    closestPlayer = player
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- // TRACER SYSTEM
local function createBulletTracer(startPos, endPos, hitTarget)
    if not Settings.BulletTracers then return end
    
    local tracer = Drawing.new("Line")
    tracer.Thickness = 2.5
    tracer.Transparency = 1
    tracer.Color = hitTarget and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
    
    task.spawn(function()
        local duration = 2.5
        local startTick = tick()
        
        while tick() - startTick < duration do
            local startScreen, startOnScreen = Camera:WorldToViewportPoint(startPos)
            local endScreen, endOnScreen = Camera:WorldToViewportPoint(endPos)
            
            if startOnScreen and endOnScreen then
                tracer.Visible = true
                tracer.From = Vector2.new(startScreen.X, startScreen.Y)
                tracer.To = Vector2.new(endScreen.X, endScreen.Y)
            else
                tracer.Visible = false
            end
            RunService.RenderStepped:Wait()
        end
        tracer:Destroy()
    end)
end

-- // MAIN COMBAT LOOP
RunService.RenderStepped:Connect(function()
    if not Settings.AimbotEnabled then return end
    
    local targetPlayer = getClosestPlayer()
    if targetPlayer and targetPlayer.Character then
        local targetPart = targetPlayer.Character:FindFirstChild(Settings.LockPart)
        if targetPart then
            -- ล็อกกล้องไปที่เป้าหมาย
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            
            if Settings.AutoShoot then
                local mouse1press = mouse1press or function() end
                local mouse1release = mouse1release or function() end
                
                mouse1press()
                task.wait(0.01)
                mouse1release()
                
                createBulletTracer(Camera.CFrame.Position, targetPart.Position, true)
            end
        end
    end
end)

-- // ESP SYSTEM
RunService.RenderStepped:Connect(function()
    if not Settings.ESPEnabled then 
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character then
                local highlight = player.Character:FindFirstChildOfClass("Highlight")
                if highlight then highlight:Destroy() end
                local head = player.Character:FindFirstChild("Head")
                if head and head:FindFirstChild("RainbowNameTag") then
                    head.RainbowNameTag:Destroy()
                end
            end
        end
        return 
    end
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local character = player.Character
            local rainbowColor = getRainbowColor()
            
            local highlight = character:FindFirstChildOfClass("Highlight")
            if not highlight then
                highlight = Instance.new("Highlight", character)
                highlight.FillTransparency = 1
                highlight.OutlineTransparency = 0
            end
            highlight.OutlineColor = rainbowColor
            
            local head = character:FindFirstChild("Head")
            if head then
                local bbGui = head:FindFirstChild("RainbowNameTag")
                if not bbGui then
                    bbGui = Instance.new("BillboardGui", head)
                    bbGui.Name = "RainbowNameTag"
                    bbGui.Size = UDim2.new(0, 200, 0, 50)
                    bbGui.StudsOffset = Vector3.new(0, 2.5, 0)
                    bbGui.AlwaysOnTop = true
                    
                    local textLabel = Instance.new("TextLabel", bbGui)
                    textLabel.Size = UDim2.new(1, 0, 1, 0)
                    textLabel.BackgroundTransparency = 1
                    textLabel.Font = Enum.Font.GothamBold
                    textLabel.TextSize = 16
                end
                bbGui.TextLabel.Text = player.Name
                bbGui.TextLabel.TextColor3 = rainbowColor
            end
        end
    end
end)

-- // GUI SETUP
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.ResetOnSpawn = false
ScreenGui.Name = "HeeV2Gui"

-- Toggle Button
local ToggleButton = Instance.new("ImageButton", ScreenGui)
ToggleButton.Size = UDim2.new(0, 60, 0, 60)
ToggleButton.Position = UDim2.new(0.1, 0, 0.5, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleButton.Image = "rbxassetid://6031068433"
ToggleButton.ImageColor3 = Color3.fromRGB(0, 255, 255)

Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(1, 0)

local UIStrokeBtn = Instance.new("UIStroke", ToggleButton)
UIStrokeBtn.Thickness = 3
UIStrokeBtn.Color = Color3.fromRGB(0, 255, 255)

-- Main Menu
local MainMenu = Instance.new("Frame", ScreenGui)
MainMenu.Size = UDim2.new(0, 300, 0, 480)
MainMenu.Position = UDim2.new(0.3, 0, 0.25, 0)
MainMenu.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainMenu.Visible = false

Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 15)

local MenuStroke = Instance.new("UIStroke", MainMenu)
MenuStroke.Thickness = 2
MenuStroke.Color = Color3.fromRGB(255, 0, 255)

-- Title
local Title = Instance.new("TextLabel", MainMenu)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "ADVANCED COMBAT"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18

-- Draggable
local function makeDraggable(guiObject)
    local dragging, dragInput, dragStart, startPos
    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = guiObject.Position
        end
    end)
    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            guiObject.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

makeDraggable(ToggleButton)
makeDraggable(MainMenu)

-- Toggle Menu
ToggleButton.MouseButton1Click:Connect(function()
    playPingSound()
    MainMenu.Visible = not MainMenu.Visible
    UIStrokeBtn.Color = MainMenu.Visible and Color3.fromRGB(255, 0, 255) or Color3.fromRGB(0, 255, 255)
end)

-- สร้างปุ่ม Toggle
local function createToggleButton(text, yPos, settingKey)
    local btn = Instance.new("TextButton", MainMenu)
    btn.Size = UDim2.new(0, 260, 0, 36)
    btn.Position = UDim2.new(0, 20, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 80, 80)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(50, 50, 50)
    
    btn.MouseButton1Click:Connect(function()
        playPingSound()
        Settings[settingKey] = not Settings[settingKey]
        
        if Settings[settingKey] then
            btn.Text = text .. ": ON"
            btn.TextColor3 = Color3.fromRGB(80, 255, 80)
            stroke.Color = Color3.fromRGB(0, 255, 100)
        else
            btn.Text = text .. ": OFF"
            btn.TextColor3 = Color3.fromRGB(255, 80, 80)
            stroke.Color = Color3.fromRGB(50, 50, 50)
        end
    end)
end

-- สร้างปุ่มทั้งหมด
createToggleButton("Aimbot", 55, "AimbotEnabled")
createToggleButton("ESP", 100, "ESPEnabled")
createToggleButton("Auto Shoot", 145, "AutoShoot")
createToggleButton("Bullet Tracers", 190, "BulletTracers")
createToggleButton("Rainbow FOV", 235, "RainbowFOV")

-- ปุ่มสลับ LockPart
local lockBtn = Instance.new("TextButton", MainMenu)
lockBtn.Size = UDim2.new(0, 260, 0, 36)
lockBtn.Position = UDim2.new(0, 20, 0, 280)
lockBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
lockBtn.Text = "Lock: Head"
lockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextSize = 14
Instance.new("UICorner", lockBtn).CornerRadius = UDim.new(0, 8)

lockBtn.MouseButton1Click:Connect(function()
    playPingSound()
    if Settings.LockPart == "Head" then
        Settings.LockPart = "HumanoidRootPart"
        lockBtn.Text = "Lock: Body"
    else
        Settings.LockPart = "Head"
        lockBtn.Text = "Lock: Head"
    end
end)

-- ปุ่มปรับขนาด FOV
local fovLabel = Instance.new("TextLabel", MainMenu)
fovLabel.Size = UDim2.new(0, 260, 0, 25)
fovLabel.Position = UDim2.new(0, 20, 0, 330)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV Size: " .. Settings.FOVRadius
fovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
fovLabel.Font = Enum.Font.Gotham
fovLabel.TextSize = 14

local function createFOVButton(text, xPos, change)
    local btn = Instance.new("TextButton", MainMenu)
    btn.Size = UDim2.new(0, 80, 0, 32)
    btn.Position = UDim2.new(0, xPos, 0, 360)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        playPingSound()
        Settings.FOVRadius = math.clamp(Settings.FOVRadius + change, 50, 400)
        fovLabel.Text = "FOV Size: " .. Settings.FOVRadius
    end)
end

createFOVButton("-50", 20, -50)
createFOVButton("-10", 110, -10)
createFOVButton("+10", 200, 10)

local plus50 = Instance.new("TextButton", MainMenu)
plus50.Size = UDim2.new(0, 80, 0, 32)
plus50.Position = UDim2.new(0, 110, 0, 400)
plus50.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
plus50.Text = "+50"
plus50.TextColor3 = Color3.fromRGB(255, 255, 255)
plus50.Font = Enum.Font.GothamBold
plus50.TextSize = 14
Instance.new("UICorner", plus50).CornerRadius = UDim.new(0, 6)

plus50.MouseButton1Click:Connect(function()
    playPingSound()
    Settings.FOVRadius = math.clamp(Settings.FOVRadius + 50, 50, 400)
    fovLabel.Text = "FOV Size: " .. Settings.FOVRadius
end)

print("Hee V2 Fixed - FOV Centered & Adjustable")
