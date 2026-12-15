-- AD NEBULA v1.0
-- Roblox Studio | LocalScript
-- GUI prototype only

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local Old = PlayerGui:FindFirstChild("AD_NEBULA")
if Old then Old:Destroy() end

local Purple = Color3.fromRGB(153, 85, 255)
local Background = Color3.fromRGB(11, 10, 19)
local Panel = Color3.fromRGB(19, 17, 31)
local Text = Color3.fromRGB(240, 235, 255)
local Muted = Color3.fromRGB(137, 130, 158)

local Screen = Instance.new("ScreenGui")
Screen.Name = "AD_NEBULA"
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = true
Screen.Parent = PlayerGui

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, obj)
end

local function Stroke(obj, color, transparency)
    Create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = 1
    }, obj)
end

local function Animate(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        props
    ):Play()
end

local Main = Create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(650, 410),
    Position = UDim2.new(0.5, -325, 0.5, -205),
    BackgroundColor3 = Background,
    BorderSizePixel = 0
}, Screen)

Corner(Main, 14)
Stroke(Main, Purple, 0.35)

local UIScale = Create("UIScale", {
    Scale = 1
}, Main)

local Camera = workspace.CurrentCamera

local function UpdateScale()
    local viewport = Camera.ViewportSize
    UIScale.Scale = math.clamp(
        math.min(viewport.X / 720, viewport.Y / 480),
        0.65,
        1
    )
end

UpdateScale()
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)

-- HEADER

local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 14)

Create("Frame", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.new(0, 0, 1, -14),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Header)

Create("TextLabel", {
    Position = UDim2.fromOffset(19, 7),
    Size = UDim2.fromOffset(150, 25),
    BackgroundTransparency = 1,
    Text = "AD  NEBULA",
    TextColor3 = Text,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("TextLabel", {
    Position = UDim2.fromOffset(20, 32),
    Size = UDim2.fromOffset(170, 15),
    BackgroundTransparency = 1,
    Text = "PERSONAL INTERFACE",
    TextColor3 = Muted,
    TextSize = 9,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = Create("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -43, 0, 12),
    BackgroundColor3 = Color3.fromRGB(65, 30, 52),
    Text = "×",
    TextColor3 = Text,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Close, 8)

local Minimize = Create("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -81, 0, 12),
    BackgroundColor3 = Color3.fromRGB(39, 34, 57),
    Text = "—",
    TextColor3 = Text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Minimize, 8)

-- SIDEBAR

local Sidebar = Create("Frame", {
    Position = UDim2.fromOffset(12, 68),
    Size = UDim2.new(0, 155, 1, -82),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Main)

Corner(Sidebar, 11)

Create("TextLabel", {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.new(1, -20, 0, 20),
    BackgroundTransparency = 1,
    Text = "NAVIGATION",
    TextColor3 = Muted,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Sidebar)

local Navigation = Create("Frame", {
    Position = UDim2.fromOffset(8, 43),
    Size = UDim2.new(1, -16, 1, -50),
    BackgroundTransparency = 1
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Navigation)

-- CONTENT

local Content = Create("Frame", {
    Position = UDim2.fromOffset(180, 68),
    Size = UDim2.new(1, -192, 1, -82),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Main)

Corner(Content, 11)

local Pages = {}
local Buttons = {}
local CurrentPage = nil

local function NewPage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -20, 1, -20),
        Position = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, Content)

    Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page
    return page
end

local function Label(parent, title, description)
    local card = Create("Frame", {
        Size = UDim2.new(1, -5, 0, description and 73 or 45),
        BackgroundColor3 = Color3.fromRGB(27, 24, 42),
        BorderSizePixel = 0
    }, parent)

    Corner(card, 9)

    Create("TextLabel", {
        Position = UDim2.fromOffset(13, 9),
        Size = UDim2.new(1, -25, 0, 22),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Text,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    if description then
        Create("TextLabel", {
            Position = UDim2.fromOffset(13, 34),
            Size = UDim2.new(1, -25, 0, 28),
            BackgroundTransparency = 1,
            Text = description,
            TextColor3 = Muted,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top
        }, card)
    end

    return card
end

local function Toggle(parent, title, callback)
    local card = Label(parent, title)
    local enabled = false

    local button = Create("TextButton", {
        Size = UDim2.fromOffset(43, 23),
        Position = UDim2.new(1, -55, 0.5, -11),
        BackgroundColor3 = Color3.fromRGB(55, 50, 70),
        Text = "",
        AutoButtonColor = false
    }, card)

    Corner(button, 12)

    local dot = Create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Text,
        BorderSizePixel = 0
    }, button)

    Corner(dot, 10)

    button.Activated:Connect(function()
        enabled = not enabled

        Animate(button, {
            BackgroundColor3 = enabled and Purple or Color3.fromRGB(55, 50, 70)
        })

        Animate(dot, {
            Position = enabled and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3)
        })

        if callback then
            callback(enabled)
        end
    end)

    return button
end

-- HOME

local Home = NewPage("Home")

Label(Home, "Welcome to AD NEBULA", "A clean interface built around smooth animations and simple navigation.")

Label(Home, "SYSTEM STATUS", "Interface successfully initialized.")

Label(Home, "YOUR EXPERIENCE", Player.Name)

Label(Home, "VERSION", "AD NEBULA 1.0 | UI EDITION")

-- VISUAL

local Visual = NewPage("Visual")

Label(Visual, "VISUAL SETTINGS", "Customize the appearance of this interface.")

Toggle(Visual, "Interface glow", function(value)
    Animate(Main.UIStroke, {
        Transparency = value and 0 or 0.65
    })
end)

Toggle(Visual, "Compact sidebar", function(value)
    Animate(Sidebar, {
        Size = value and UDim2.new(0, 105, 1, -82)
            or UDim2.new(0, 155, 1, -82)
    })

    Animate(Content, {
        Position = value and UDim2.fromOffset(130, 68)
            or UDim2.fromOffset(180, 68),

        Size = value and UDim2.new(1, -142, 1, -82)
            or UDim2.new(1, -192, 1, -82)
    })
end)

-- PERFORMANCE

local Performance = NewPage("Performance")

Label(Performance, "PERFORMANCE", "Lightweight interface settings.")

Label(Performance, "RECOMMENDATION", "Keep unnecessary interface animations disabled on weaker devices.")

Toggle(Performance, "Reduced animations", function(value)
    Screen:SetAttribute("ReducedAnimations", value)
end)

-- SETTINGS

local Settings = NewPage("Settings")

Label(Settings, "GENERAL SETTINGS", "Personalize your interface.")

Toggle(Settings, "Purple / blue accent", function(value)
    Purple = value
        and Color3.fromRGB(65, 145, 255)
        or Color3.fromRGB(153, 85, 255)

    for _, button in pairs(Buttons) do
        if button:GetAttribute("Selected") then
            button.BackgroundColor3 = Purple
        end
    end

    Main.UIStroke.Color = Purple
end)

Toggle(Settings, "Show interface border", function(value)
    Main.UIStroke.Enabled = value
end)

-- ABOUT

local About = NewPage("About")

Label(About, "AD NEBULA", "A custom Roblox interface concept.")

Label(About, "DEVELOPER", "Personal project")

Label(About, "BUILD", "Version 1.0")

Label(About, "PLATFORM", "Roblox")

-- NAVIGATION

local function OpenPage(name)
    if CurrentPage == name then return end

    CurrentPage = name

    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end

    for buttonName, button in pairs(Buttons) do
        local selected = buttonName == name

        Animate(button, {
            BackgroundColor3 = selected
                and Purple
                or Color3.fromRGB(27, 24, 42)
        })

        button:SetAttribute("Selected", selected)
    end
end

local TabNames = {
    "Home",
    "Visual",
    "Performance",
    "Settings",
    "About"
}

for index, name in ipairs(TabNames) do
    local button = Create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 39),
        BackgroundColor3 = Color3.fromRGB(27, 24, 42),
        Text = name,
        TextColor3 = Text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = false,
        LayoutOrder = index
    }, Navigation)

    Corner(button, 8)
    Buttons[name] = button

    button.Activated:Connect(function()
        OpenPage(name)
    end)
end

OpenPage("Home")

-- DRAG WINDOW

local dragging = false
local dragStart
local startPosition

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- MINIMIZE / CLOSE

local minimized = false

Minimize.Activated:Connect(function()
    minimized = not minimized

    Sidebar.Visible = not minimized
    Content.Visible = not minimized

    Animate(Main, {
        Size = minimized
            and UDim2.fromOffset(260, 55)
            or UDim2.fromOffset(650, 410)
    })
end)

Close.Activated:Connect(function()
    Animate(Main, {
        Size = UDim2.fromOffset(0, 0)
    }, 0.18)

    task.wait(0.2)
    Screen:Destroy()
end)

print("[AD NEBULA] Interface loaded successfully.")
