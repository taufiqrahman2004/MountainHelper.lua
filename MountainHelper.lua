
-- MOUNTAIN HELPER V2
-- Roblox Studio - LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- SETTINGS
local WalkSpeed = 16
local JumpPower = 50

local State = {
    AutoWalk = false,
    Fly = false,
    Noclip = false,
    InfiniteJump = false
}

local Character
local Humanoid
local RootPart

local FlyVelocity
local FlyGyro
local SavedCollision = {}

-- GUI
local OldGui = PlayerGui:FindFirstChild("MountainHelperV2")
if OldGui then
    OldGui:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "MountainHelperV2"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(310, 420)
Main.Position = UDim2.new(0, 30, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(25, 29, 40)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -45, 0, 45)
Title.Position = UDim2.fromOffset(12, 0)
Title.BackgroundTransparency = 1
Title.Text = "MOUNTAIN HELPER V2"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 17
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local Close = Instance.new("TextButton")
Close.Size = UDim2.fromOffset(30, 30)
Close.Position = UDim2.new(1, -38, 0, 7)
Close.Text = "X"
Close.TextColor3 = Color3.new(1, 1, 1)
Close.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
Close.Parent = Main

local Buttons = {}

local function round(obj)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 7)
    c.Parent = obj
end

-- CHARACTER
local function RemoveFly()
    if FlyVelocity then
        FlyVelocity:Destroy()
        FlyVelocity = nil
    end

    if FlyGyro then
        FlyGyro:Destroy()
        FlyGyro = nil
    end
end

local function RestoreCollision()
    for part, oldValue in pairs(SavedCollision) do
        if part and part.Parent then
            part.CanCollide = oldValue
        end
    end

    table.clear(SavedCollision)
end

local function StartFly()
    RemoveFly()

    if not RootPart then return end

    FlyVelocity = Instance.new("BodyVelocity")
    FlyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
    FlyVelocity.Velocity = Vector3.zero
    FlyVelocity.Parent = RootPart

    FlyGyro = Instance.new("BodyGyro")
    FlyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
    FlyGyro.P = 10000
    FlyGyro.CFrame = workspace.CurrentCamera.CFrame
    FlyGyro.Parent = RootPart
end

local function LoadCharacter(char)
    RemoveFly()
    RestoreCollision()

    Character = char
    Humanoid = char:WaitForChild("Humanoid")
    RootPart = char:WaitForChild("HumanoidRootPart")

    Humanoid.UseJumpPower = true
    Humanoid.WalkSpeed = WalkSpeed
    Humanoid.JumpPower = JumpPower

    if State.Fly then
        StartFly()
    end
end

LoadCharacter(Player.Character or Player.CharacterAdded:Wait())

Player.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    LoadCharacter(char)
end)

-- TOGGLE BUTTON
local function CreateToggle(name, key, y, callback)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromOffset(160, 32)
    Label.Position = UDim2.fromOffset(15, y)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextSize = 13
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Main

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.fromOffset(90, 28)
    Button.Position = UDim2.fromOffset(205, y + 2)
    Button.TextColor3 = Color3.new(1, 1, 1)
    Button.TextSize = 12
    Button.Font = Enum.Font.GothamBold
    Button.Parent = Main
    round(Button)

    local function Update()
        if State[key] then
            Button.Text = "ON"
            Button.BackgroundColor3 = Color3.fromRGB(35, 155, 95)
        else
            Button.Text = "OFF"
            Button.BackgroundColor3 = Color3.fromRGB(75, 80, 95)
        end
    end

    Update()

    Button.Activated:Connect(function()
        State[key] = not State[key]
        Update()

        if callback then
            callback(State[key])
        end
    end)

    Buttons[key] = Update
end

CreateToggle("Auto Walk", "AutoWalk", 55)

CreateToggle("Infinite Jump", "InfiniteJump", 95)

CreateToggle("Noclip", "Noclip", 135, function(enabled)
    if not enabled then
        RestoreCollision()
    end
end)

CreateToggle("Fly Mode", "Fly", 175, function(enabled)
    if enabled then
        StartFly()
    else
        RemoveFly()
    end
end)

-- NUMBER INPUT
local function CreateInput(name, value, y, callback)
    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.fromOffset(125, 30)
    Label.Position = UDim2.fromOffset(15, y)
    Label.BackgroundTransparency = 1
    Label.Text = name
    Label.TextColor3 = Color3.new(1, 1, 1)
    Label.TextSize = 12
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Main

    local Input = Instance.new("TextBox")
    Input.Size = UDim2.fromOffset(75, 27)
    Input.Position = UDim2.fromOffset(140, y)
    Input.Text = tostring(value)
    Input.TextColor3 = Color3.new(1, 1, 1)
    Input.BackgroundColor3 = Color3.fromRGB(55, 60, 75)
    Input.ClearTextOnFocus = false
    Input.Parent = Main
    round(Input)

    local Set = Instance.new("TextButton")
    Set.Size = UDim2.fromOffset(65, 27)
    Set.Position = UDim2.fromOffset(225, y)
    Set.Text = "SET"
    Set.TextColor3 = Color3.new(1, 1, 1)
    Set.BackgroundColor3 = Color3.fromRGB(40, 110, 175)
    Set.Parent = Main
    round(Set)

    Set.Activated:Connect(function()
        local number = tonumber(Input.Text)

        if number then
            callback(number)
        end
    end)

    return Input
end

local SpeedInput = CreateInput(
    "Walk Speed",
    WalkSpeed,
    225,
    function(value)
        WalkSpeed = math.clamp(value, 1, 100)

        if Humanoid then
            Humanoid.WalkSpeed = WalkSpeed
        end
    end
)

local JumpInput = CreateInput(
    "Jump Power",
    JumpPower,
    265,
    function(value)
        JumpPower = math.clamp(value, 1, 200)

        if Humanoid then
            Humanoid.JumpPower = JumpPower
        end
    end
)

-- STOP ALL
local Stop = Instance.new("TextButton")
Stop.Size = UDim2.new(1, -30, 0, 35)
Stop.Position = UDim2.fromOffset(15, 315)
Stop.Text = "STOP ALL FEATURES"
Stop.TextColor3 = Color3.new(1, 1, 1)
Stop.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
Stop.Font = Enum.Font.GothamBold
Stop.Parent = Main
round(Stop)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, -20, 0, 25)
Info.Position = UDim2.fromOffset(10, 360)
Info.BackgroundTransparency = 1
Info.Text = "RightShift : Hide / Show GUI"
Info.TextColor3 = Color3.fromRGB(160, 165, 180)
Info.TextSize = 11
Info.Parent = Main

-- MAIN LOOP
RunService.RenderStepped:Connect(function()
    if not Character or not Humanoid then return end

    -- AUTO WALK
    if State.AutoWalk and Humanoid.Health > 0 then
        Humanoid:Move(Vector3.new(0, 0, -1), true)
    end

    -- NOCLIP
    if State.Noclip then
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then
                if SavedCollision[part] == nil then
                    SavedCollision[part] = part.CanCollide
                end

                part.CanCollide = false
            end
        end
    end

    -- FLY
    if State.Fly and FlyVelocity and FlyGyro then
        local Camera = workspace.CurrentCamera
        local Direction = Vector3.zero

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            Direction += Camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.S) then
            Direction -= Camera.CFrame.LookVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.A) then
            Direction -= Camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.D) then
            Direction += Camera.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            Direction += Vector3.yAxis
        end

        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
            Direction -= Vector3.yAxis
        end

        if Direction.Magnitude > 0 then
            FlyVelocity.Velocity = Direction.Unit * 50
        else
            FlyVelocity.Velocity = Vector3.zero
        end

        FlyGyro.CFrame = Camera.CFrame
    end
end)

-- INFINITE JUMP
UIS.JumpRequest:Connect(function()
    if State.InfiniteJump and Humanoid then
        Humanoid:ChangeState(
            Enum.HumanoidStateType.Jumping
        )
    end
end)

-- STOP ALL FUNCTION
local function StopAll()
    for key in pairs(State) do
        State[key] = false

        if Buttons[key] then
            Buttons[key]()
        end
    end

    RestoreCollision()
    RemoveFly()

    WalkSpeed = 16
    JumpPower = 50

    if Humanoid then
        Humanoid.WalkSpeed = WalkSpeed
        Humanoid.JumpPower = JumpPower
        Humanoid:Move(Vector3.zero, true)
    end

    SpeedInput.Text = "16"
    JumpInput.Text = "50"
end

Stop.Activated:Connect(StopAll)

Close.Activated:Connect(function()
    StopAll()
    GUI:Destroy()
end)

-- HIDE / SHOW
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        GUI.Enabled = not GUI.Enabled
    end
end)

print("Mountain Helper V2 Loaded!")
