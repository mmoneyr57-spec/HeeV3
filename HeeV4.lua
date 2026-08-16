-- [[ Hee V4 - ปรับปรุงตามคำขอ ]] --
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Settings = {
    AimbotEnabled = false,
    LockPart = "Head",
    FOVRadius = 150,
    RainbowFOV = true,
    AutoShoot = false,
    ESPEnabled = false,
}

-- เสียงปิง
local function playPingSound()
    local sound = Instance.new("Sound", workspace)
    sound.SoundId = "rbxassetid://9114223141"
    sound.Volume = 1
    sound.PlayOnRemove = true
    sound:Destroy()
end

-- สีรุ้ง
local function getRainbowColor()
    return Color3.fromHSV(math.sin(0.5 * tick()) * 0.5 + 0.5, 1, 1)
end

-- วง FOV ตรงกลางจอ
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 60
FOVCircle.Radius = Settings.FOVRadius
FOVCircle.Filled = false
FOVCircle.Visible = true

RunService.RenderStepped:Connect(function()
    local viewport = Camera.ViewportSize
    FOVCircle.Position = Vector2.new(viewport.X / 2, viewport.Y / 2)
    FOVCircle.Radius = Settings.FOVRadius
    FOVCircle.Color = Settings.RainbowFOV and getRainbowColor() or Color3.fromRGB(255, 255, 255)
end)

-- เช็คว่ามีกำแพงบังหรือไม่
local function isVisible(targetPart)
    local origin = Camera.CFrame.Position
    local direction = (targetPart.Position - origin)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {LocalPlayer.Character, targetPart.Parent}
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    
    local result = workspace:Raycast(origin, direction, rayParams)
    return result == nil -- ไม่มีอะไรบัง = มองเห็น
end

-- หาเป้าหมายที่ใกล้ที่สุดในวง + มองเห็น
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
            
            if onScreen and isVisible(targetPart) then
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

-- ระบบล็อก + ยิงอัตโนมัติ
RunService.RenderStepped:Connect(function()
    if not Settings.AimbotEnabled then return end
    
    local targetPlayer = getClosestPlayer()
    if targetPlayer and targetPlayer.Character then
        local targetPart = targetPlayer.Character:FindFirstChild(Settings.LockPart)
        if targetPart then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, targetPart.Position)
            
            if Settings.AutoShoot then
                local mouse1press = mouse1press or function() end
                local mouse1release = mouse1release or function() end
                
                mouse1press()
                task.wait(0.01)
                mouse1release()
            end
        end
    end
end)

-- ระบบ ESP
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

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.ResetOnSpawn = false
ScreenGui.Name = "HeeV4Gui"

-- ปุ่มเปิดเมนู
local ToggleButton = Instance.new("ImageButton", ScreenGui)
ToggleButton.Size = UDim2.new(0, 55, 0, 55)
ToggleButton.Position = UDim2.new(0.08, 0, 0.45, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
ToggleButton.Image = "rbxassetid://6031068433"
ToggleButton.ImageColor3 = Color3.fromRGB(0, 255, 255)
Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(1, 0)

local UIStrokeBtn = Instance.new("UIStroke", ToggleButton)
UIStrokeBtn.Thickness = 3
UIStrokeBtn.Color = Color3.fromRGB(0, 255, 255)

-- เมนูหลัก
local MainMenu = Instance.new("Frame", ScreenGui)
MainMenu.Size = UDim2.new(0, 290, 0, 460)
MainMenu.Position = UDim2.new(0.3, 0, 0.22, 0)
MainMenu.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
MainMenu.Visible = false
Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 14)

local MenuStroke = Instance.new("UIStroke", MainMenu)
MenuStroke.Thickness = 2
MenuStroke.Color = Color3.fromRGB(180, 0, 255)

-- หัวข้อ
local Title = Instance.new("TextLabel", MainMenu)
Title.Size = UDim2.new(1, 0, 0, 42)
Title.BackgroundTransparency = 1
Title.Text = "ระบบต่อสู้ขั้นสูง"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18

-- ทำให้ลากได้
local function makeDraggable(gui)
    local dragging, dragInput, dragStart, startPos
    gui.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
        end
    end)
    gui.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            gui.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeDraggable(ToggleButton)
makeDraggable(MainMenu)

-- เปิด-ปิดเมนู
ToggleButton.MouseButton1Click:Connect(function()
    playPingSound()
    MainMenu.Visible = not MainMenu.Visible
    UIStrokeBtn.Color = MainMenu.Visible and Color3.fromRGB(180, 0, 255) or Color3.fromRGB(0, 255, 255)
end)

-- สร้างปุ่ม
local function createToggle(text, y, key)
    local btn = Instance.new("TextButton", MainMenu)
    btn.Size = UDim2.new(0, 250, 0, 36)
    btn.Position = UDim2.new(0, 20, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    btn.Text = text .. " : ปิด"
    btn.TextColor3 = Color3.fromRGB(255, 90, 90)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(55, 55, 55)
    
    btn.MouseButton1Click:Connect(function()
        playPingSound()
        Settings[key] = not Settings[key]
        if Settings[key] then
            btn.Text = text .. " : เปิด"
            btn.TextColor3 = Color3.fromRGB(80, 255, 120)
            stroke.Color = Color3.fromRGB(0, 220, 100)
        else
            btn.Text = text .. " : ปิด"
            btn.TextColor3 = Color3.fromRGB(255, 90, 90)
            stroke.Color = Color3.fromRGB(55, 55, 55)
        end
    end)
end

createToggle("ล็อกเป้า (Aimbot)", 55, "AimbotEnabled")
createToggle("มองเห็นศัตรู (ESP)", 100, "ESPEnabled")
createToggle("ยิงอัตโนมัติ", 145, "AutoShoot")
createToggle("วงสีรุ้ง", 190, "RainbowFOV")

-- ปุ่มสลับหัว/ตัว
local lockBtn = Instance.new("TextButton", MainMenu)
lockBtn.Size = UDim2.new(0, 250, 0, 36)
lockBtn.Position = UDim2.new(0, 20, 0, 235)
lockBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
lockBtn.Text = "ล็อกที่ : หัว"
lockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextSize = 14
Instance.new("UICorner", lockBtn).CornerRadius = UDim.new(0, 8)

lockBtn.MouseButton1Click:Connect(function()
    playPingSound()
    if Settings.LockPart == "Head" then
        Settings.LockPart = "HumanoidRootPart"
        lockBtn.Text = "ล็อกที่ : ตัว"
    else
        Settings.LockPart = "Head"
        lockBtn.Text = "ล็อกที่ : หัว"
    end
end)

-- ปรับขนาดวง FOV
local fovLabel = Instance.new("TextLabel", MainMenu)
fovLabel.Size = UDim2.new(0, 250, 0, 24)
fovLabel.Position = UDim2.new(0, 20, 0, 285)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "ขนาดวงล็อก : " .. Settings.FOVRadius
fovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
fovLabel.Font = Enum.Font.Gotham
fovLabel.TextSize = 14

local function makeFOVBtn(text, x, change)
    local btn = Instance.new("TextButton", MainMenu)
    btn.Size = UDim2.new(0, 75, 0, 32)
    btn.Position = UDim2.new(0, x, 0, 320)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    btn.MouseButton1Click:Connect(function()
        playPingSound()
        Settings.FOVRadius = math.clamp(Settings.FOVRadius + change, 50, 400)
        fovLabel.Text = "ขนาดวงล็อก : " .. Settings.FOVRadius
    end)
end

makeFOVBtn("-50", 20, -50)
makeFOVBtn("-10", 105, -10)
makeFOVBtn("+10", 190, 10)

local plus50 = Instance.new("TextButton", MainMenu)
plus50.Size = UDim2.new(0, 75, 0, 32)
plus50.Position = UDim2.new(0, 105, 0, 365)
plus50.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
plus50.Text = "+50"
plus50.TextColor3 = Color3.fromRGB(255, 255, 255)
plus50.Font = Enum.Font.GothamBold
plus50.TextSize = 14
Instance.new("UICorner", plus50).CornerRadius = UDim.new(0, 6)

plus50.MouseButton1Click:Connect(function()
    playPingSound()
    Settings.FOVRadius = math.clamp(Settings.FOVRadius + 50, 50, 400)
    fovLabel.Text = "ขนาดวงล็อก : " .. Settings.FOVRadius
end)

print("✅ Hee V4 โหลดสำเร็จ - เมนูภาษาไทย + เช็คกำแพง")
