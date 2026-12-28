
-- MM2 CONTROL PANEL
-- main.lua

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    Stretch = false,
    SilentAim = false,
    ShowFOV = true,
    FOV = 120,
    Distance = 500,
    Target = nil,
    Aspect = "16:9"
}

-- GUI PARENT
local Parent = LP:WaitForChild("PlayerGui")

if typeof(gethui) == "function" then
    local success, result = pcall(gethui)
    if success and result then
        Parent = result
    end
end

local old = Parent:FindFirstChild("MM2ControlPanel")
if old then old:Destroy() end

local GUI = Instance.new("ScreenGui")
GUI.Name = "MM2ControlPanel"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.Parent = Parent

-- MAIN WINDOW
local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(560, 390)
Main.Position = UDim2.new(.5, -280, .5, -195)
Main.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
Main.BorderSizePixel = 0
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius =
    UDim.new(0, 10)

local Border = Instance.new("UIStroke", Main)
Border.Color = Color3.fromRGB(135, 75, 255)
Border.Thickness = 1.5

-- TITLE
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 55)
Title.Position = UDim2.fromOffset(15, 0)
Title.BackgroundTransparency = 1
Title.Text = "MM2 CONTROL PANEL"
Title.TextColor3 = Color3.fromRGB(190, 145, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

-- SIDEBAR
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(12, 65)
Sidebar.Size = UDim2.new(0, 145, 1, -78)
Sidebar.BackgroundColor3 = Color3.fromRGB(22, 22, 29)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

Instance.new("UICorner", Sidebar).CornerRadius =
    UDim.new(0, 8)

local SideLayout = Instance.new("UIListLayout")
SideLayout.Padding = UDim.new(0, 9)
SideLayout.Parent = Sidebar

local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 12)
Padding.PaddingLeft = UDim.new(0, 8)
Padding.PaddingRight = UDim.new(0, 8)
Padding.Parent = Sidebar

-- CONTENT
local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(170, 65)
Content.Size = UDim2.new(1, -185, 1, -78)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Pages = {}

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 =
        Color3.fromRGB(145, 85, 255)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = Content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 12)
    layout.Parent = page

    Pages[name] = page
    return page
end

local StretchPage = CreatePage("Stretch")
local AimPage = CreatePage("Aim")

local function Button(parent, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(34, 29, 45)
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.AutoButtonColor = true
    b.Parent = parent

    Instance.new("UICorner", b).CornerRadius =
        UDim.new(0, 6)

    b.MouseButton1Click:Connect(callback)
    return b
end

local function Label(parent, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 25)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(180, 155, 210)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function Toggle(parent, name, key)
    local b

    local function update()
        b.Text = name .. ": " ..
            (Config[key] and "ON" or "OFF")

        b.BackgroundColor3 = Config[key]
            and Color3.fromRGB(95, 55, 155)
            or Color3.fromRGB(34, 29, 45)
    end

    b = Button(parent, name, function()
        Config[key] = not Config[key]
        update()
    end)

    update()
    return b
end

local function Slider(parent, name, key, min, max)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 55)
    container.BackgroundTransparency = 1
    container.Parent = parent

    local valueLabel = Label(container,
        name .. ": " .. Config[key])

    local bar = Instance.new("TextButton")
    bar.Position = UDim2.fromOffset(0, 35)
    bar.Size = UDim2.new(1, 0, 0, 8)
    bar.BackgroundColor3 = Color3.fromRGB(55, 48, 68)
    bar.Text = ""
    bar.Parent = container

    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = Color3.fromRGB(150, 90, 255)
    fill.Size = UDim2.fromScale(
        (Config[key] - min) / (max - min), 1)
    fill.Parent = bar

    local dragging = false

    local function update(x)
        local alpha = math.clamp(
            (x - bar.AbsolutePosition.X) /
            bar.AbsoluteSize.X, 0, 1)

        Config[key] = math.floor(
            min + alpha * (max - min))

        fill.Size = UDim2.fromScale(alpha, 1)
        valueLabel.Text = name .. ": " .. Config[key]
    end

    bar.MouseButton1Down:Connect(function()
        dragging = true
        update(UIS:GetMouseLocation().X)
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and
            input.UserInputType ==
            Enum.UserInputType.MouseMovement then
            update(input.Position.X)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType ==
            Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

-- STRETCH PAGE
Label(StretchPage, "SCREEN STRETCH")

Toggle(StretchPage, "Stretch Mode", "Stretch")

for _, ratio in ipairs({
    "16:9",
    "4:3",
    "5:4",
    "16:10"
}) do
    Button(StretchPage, ratio, function()
        Config.Aspect = ratio
        print("[MM2] Aspect preset:", ratio)
    end)
end

Label(StretchPage,
    "Presets selecionam a proporção desejada.")

-- AIM PAGE
Label(AimPage, "SILENT AIM")

Toggle(AimPage, "Silent Aim", "SilentAim")
Toggle(AimPage, "Show FOV", "ShowFOV")

Slider(AimPage, "FOV", "FOV", 20, 400)
Slider(AimPage, "Max Distance", "Distance", 50, 1000)

-- FOV CIRCLE
local Circle = Instance.new("Frame")
Circle.Name = "FOVCircle"
Circle.AnchorPoint = Vector2.new(.5, .5)
Circle.BackgroundTransparency = 1
Circle.Parent = GUI

Instance.new("UICorner", Circle).CornerRadius =
    UDim.new(1, 0)

local CircleBorder = Instance.new("UIStroke", Circle)
CircleBorder.Color = Color3.fromRGB(160, 95, 255)
CircleBorder.Thickness = 1.5

-- TARGET ACQUISITION
local function GetClosestTarget()
    local closest = nil
    local shortest = Config.FOV

    local center = Camera.ViewportSize / 2

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LP and player.Character then
            local character = player.Character
            local humanoid =
                character:FindFirstChildOfClass("Humanoid")
            local root =
                character:FindFirstChild("HumanoidRootPart")

            if humanoid and root and humanoid.Health > 0 then
                local distance =
                    (root.Position -
                    Camera.CFrame.Position).Magnitude

                if distance <= Config.Distance then
                    local position, visible =
                        Camera:WorldToViewportPoint(root.Position)

                    if visible then
                        local screenDistance =
                            (Vector2.new(position.X, position.Y)
                            - center).Magnitude

                        if screenDistance < shortest then
                            shortest = screenDistance
                            closest = player
                        end
                    end
                end
            end
        end
    end

    return closest
end

-- UPDATE
local connection

connection = RunService.RenderStepped:Connect(function()
    if not GUI.Parent then
        connection:Disconnect()
        return
    end

    Camera = workspace.CurrentCamera

    local center = Camera.ViewportSize / 2

    Circle.Position = UDim2.fromOffset(
        center.X, center.Y)

    Circle.Size = UDim2.fromOffset(
        Config.FOV * 2, Config.FOV * 2)

    Circle.Visible =
        Config.SilentAim and Config.ShowFOV

    Config.Target = Config.SilentAim
        and GetClosestTarget() or nil
end)

-- TAB SWITCHING
local function Tab(name)
    for _, page in pairs(Pages) do
        page.Visible = false
    end

    Pages[name].Visible = true
end

Button(Sidebar, "SCREEN STRETCH", function()
    Tab("Stretch")
end)

Button(Sidebar, "SILENT AIM", function()
    Tab("Aim")
end)

Button(Sidebar, "CLOSE MENU", function()
    Main.Visible = false
end)

Tab("Stretch")

-- DRAG WINDOW
local dragging = false
local dragStart
local startPosition

Title.InputBegan:Connect(function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and input.UserInputType ==
        Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- INSERT TOGGLE
UIS.InputBegan:Connect(function(input, processed)
    if not processed and
        input.KeyCode == Enum.KeyCode.Insert then
        Main.Visible = not Main.Visible
    end
end)

print("[MM2] Control Panel initialized.")
