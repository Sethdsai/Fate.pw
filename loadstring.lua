--[[
    ██████╗ ██╗  ██╗ ██████╗ ██╗  ██╗████████╗
    ██╔══██╗██║  ██║██╔═══██╗██║ ██╔╝╚══██╔══╝
    ██████╔╝███████║██║   ██║█████╔╝    ██║   
    ██╔═══╝ ██╔══██║██║   ██║██╔═██╗    ██║   
    ██║     ██║  ██║╚██████╔╝██║  ██╗   ██║   
    ╚═╝     ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝   ╚═╝   

    Fate.pw — Universal Script Hub v1.0.0
    Toggle: Right Ctrl  |  discord.gg/fatepw

    @author Sethdsai
    @license MIT
]]

-- ============================================================
-- SERVICES
-- ============================================================
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

-- ============================================================
-- PLAYER
-- ============================================================
local Player = Players.LocalPlayer

-- ============================================================
-- THEME
-- ============================================================
local Themes = {
    Default = {
        Background = Color3.fromRGB(12, 12, 18),
        Primary = Color3.fromRGB(139, 92, 246),
        Secondary = Color3.fromRGB(6, 182, 212),
        Accent = Color3.fromRGB(168, 85, 247),
        Surface = Color3.fromRGB(20, 20, 32),
        SurfaceLight = Color3.fromRGB(30, 30, 48),
        TextPrimary = Color3.fromRGB(240, 240, 255),
        TextSecondary = Color3.fromRGB(160, 160, 190),
        Border = Color3.fromRGB(50, 50, 80),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(250, 204, 21),
        Error = Color3.fromRGB(239, 68, 68),
    },
    Midnight = {
        Background = Color3.fromRGB(8, 8, 14),
        Primary = Color3.fromRGB(99, 102, 241),
        Secondary = Color3.fromRGB(139, 92, 246),
        Accent = Color3.fromRGB(59, 130, 246),
        Surface = Color3.fromRGB(15, 15, 25),
        SurfaceLight = Color3.fromRGB(22, 22, 38),
        TextPrimary = Color3.fromRGB(230, 230, 255),
        TextSecondary = Color3.fromRGB(140, 140, 175),
        Border = Color3.fromRGB(40, 40, 65),
        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Error = Color3.fromRGB(248, 113, 113),
    },
    Crimson = {
        Background = Color3.fromRGB(14, 8, 10),
        Primary = Color3.fromRGB(239, 68, 68),
        Secondary = Color3.fromRGB(249, 115, 22),
        Accent = Color3.fromRGB(220, 38, 38),
        Surface = Color3.fromRGB(25, 15, 18),
        SurfaceLight = Color3.fromRGB(38, 22, 26),
        TextPrimary = Color3.fromRGB(255, 235, 235),
        TextSecondary = Color3.fromRGB(190, 150, 150),
        Border = Color3.fromRGB(80, 40, 45),
        Success = Color3.fromRGB(34, 197, 94),
        Warning = Color3.fromRGB(250, 204, 21),
        Error = Color3.fromRGB(239, 68, 68),
    },
    Ocean = {
        Background = Color3.fromRGB(8, 12, 18),
        Primary = Color3.fromRGB(6, 182, 212),
        Secondary = Color3.fromRGB(59, 130, 246),
        Accent = Color3.fromRGB(14, 165, 233),
        Surface = Color3.fromRGB(15, 22, 32),
        SurfaceLight = Color3.fromRGB(22, 32, 48),
        TextPrimary = Color3.fromRGB(230, 245, 255),
        TextSecondary = Color3.fromRGB(140, 170, 190),
        Border = Color3.fromRGB(35, 55, 75),
        Success = Color3.fromRGB(52, 211, 153),
        Warning = Color3.fromRGB(251, 191, 36),
        Error = Color3.fromRGB(248, 113, 113),
    },
}

local currentThemeName = "Default"
local T = Themes.Default

local function applyTheme(name)
    currentThemeName = name
    T = Themes[name] or Themes.Default
end

-- ============================================================
-- SCRIPT LIBRARY
-- ============================================================
local noclipConn = nil
local antiAfkActive = false

local ScriptLibrary = {
    {
        Name = "Infinite Jump",
        Desc = "Jump without cooldown — spam space to fly",
        Category = "Movement",
        Icon = "⬆️",
        Enabled = false,
    },
    {
        Name = "Speed Hack",
        Desc = "Multiply your walk speed (3x default)",
        Category = "Movement",
        Icon = "💨",
        Enabled = false,
    },
    {
        Name = "ESP Highlight",
        Desc = "Highlight all players through walls",
        Category = "Visual",
        Icon = "👁️",
        Enabled = false,
    },
    {
        Name = "Fly",
        Desc = "Free-flight with WASD + Space/Shift",
        Category = "Movement",
        Icon = "🕊️",
        Enabled = false,
    },
    {
        Name = "Noclip",
        Desc = "Walk through walls and solid objects",
        Category = "Movement",
        Icon = "👻",
        Enabled = false,
    },
    {
        Name = "Fullbright",
        Desc = "Maximum brightness in any environment",
        Category = "Visual",
        Icon = "☀️",
        Enabled = false,
    },
    {
        Name = "Anti-AFK",
        Desc = "Prevent getting kicked for being idle",
        Category = "Utility",
        Icon = "🛡️",
        Enabled = false,
    },
    {
        Name = "God Mode",
        Desc = "Set health to infinite — never die",
        Category = "Combat",
        Icon = "⚡",
        Enabled = false,
    },
}

-- ============================================================
-- CATEGORIES
-- ============================================================
local Categories = {}
for _, s in ipairs(ScriptLibrary) do
    if not table.find(Categories, s.Category) then
        table.insert(Categories, s.Category)
    end
end

-- ============================================================
-- HELPERS
-- ============================================================
local function new(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        if k ~= "Parent" then inst[k] = v end
    end
    return inst
end

local function tween(obj, props, dur)
    return TweenService:Create(obj, TweenInfo.new(dur or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local function corner(parent, rad)
    local c = Instance.new("UICorner")
    c.CornerRadius = rad or UDim.new(0, 8)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or T.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.5
    s.Parent = parent
    return s
end

local function padding(parent, t, r, b, l)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingRight = UDim.new(0, r or 0)
    p.PaddingBottom = UDim.new(0, b or 0)
    p.PaddingLeft = UDim.new(0, l or 0)
    p.Parent = parent
    return p
end

-- ============================================================
-- SCRIPT CALLBACKS
-- ============================================================
local function toggleScript(scriptData, enable)
    scriptData.Enabled = enable

    local char = Player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")

    if scriptData.Name == "Infinite Jump" and enable then
        local conn
        conn = UserInputService.JumpRequest:Connect(function()
            if Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
                Player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
        ScriptLibrary[1]._conn = conn
    elseif scriptData.Name == "Infinite Jump" and not enable then
        if ScriptLibrary[1]._conn then
            ScriptLibrary[1]._conn:Disconnect()
            ScriptLibrary[1]._conn = nil
        end
    end

    if scriptData.Name == "Speed Hack" and hum then
        hum.WalkSpeed = enable and 48 or 16
    end

    if scriptData.Name == "ESP Highlight" then
        for _, target in Players:GetPlayers() do
            if target ~= Player and target.Character then
                local h = target.Character:FindFirstChild("FateESP")
                if enable and not h then
                    h = Instance.new("Highlight")
                    h.Name = "FateESP"
                    h.FillTransparency = 0.5
                    h.OutlineTransparency = 0
                    h.FillColor = T.Primary
                    h.OutlineColor = T.Secondary
                    h.Parent = target.Character
                elseif not enable and h then
                    h:Destroy()
                end
            end
        end
    end

    if scriptData.Name == "Noclip" then
        if enable then
            noclipConn = RunService.Stepped:Connect(function()
                if Player.Character then
                    for _, part in Player.Character:GetDescendants() do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        elseif noclipConn then
            noclipConn:Disconnect()
            noclipConn = nil
        end
    end

    if scriptData.Name == "Fullbright" then
        if enable then
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.FogEnd = 100000
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        else
            Lighting.Brightness = 1
            Lighting.GlobalShadows = true
        end
    end

    if scriptData.Name == "Anti-AFK" then
        antiAfkActive = enable
    end

    if scriptData.Name == "God Mode" and hum then
        if enable then
            hum.MaxHealth = math.huge
            hum.Health = math.huge
        else
            hum.MaxHealth = 100
            hum.Health = 100
        end
    end
end

-- Anti-AFK loop
task.spawn(function()
    while task.wait(600) do
        if antiAfkActive and Player.Character then
            local hum = Player.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.StrafingNoPhysics)
            end
        end
    end
end)

-- ============================================================
-- BUILD HUB UI
-- ============================================================
local hubGui = new("ScreenGui", { Name = "FateHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true })
hubGui.Parent = CoreGui

local blur = new("BlurEffect", { Name = "FateBlur", Size = 0 })
blur.Parent = Lighting

-- Main Frame
local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 560, 0, 400),
    Position = UDim2.new(0.5, -280, 0.5, -200),
    BackgroundColor3 = T.Background,
    BorderSizePixel = 0,
    Visible = false,
    BackgroundTransparency = 1,
})
corner(Main, UDim.new(0, 12))
stroke(Main, T.Primary, 1, 0.7)
Main.Parent = hubGui

-- Title Bar
local TitleBar = new("Frame", { Name = "TitleBar", Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = T.Surface, BorderSizePixel = 0 })
corner(TitleBar, UDim.new(0, 12))
stroke(TitleBar, T.Border, 1, 0.5)
TitleBar.Parent = Main
local titleCover = new("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = T.Surface, BorderSizePixel = 0 })
titleCover.Parent = TitleBar

-- Logo
local Logo = new("TextLabel", {
    Size = UDim2.new(0, 100, 1, 0),
    Position = UDim2.new(0, 16, 0, 0),
    BackgroundTransparency = 1,
    Text = "Fate.pw",
    TextColor3 = T.Primary,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
})
Logo.Parent = TitleBar

-- Version tag
local Tag = new("TextLabel", {
    Size = UDim2.new(0, 72, 0, 18),
    Position = UDim2.new(0, 118, 0, 13),
    BackgroundColor3 = T.Primary,
    BackgroundTransparency = 0.7,
    Text = "v1.0.0",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 10,
    Font = Enum.Font.GothamBold,
})
corner(Tag, UDim.new(0, 4))
Tag.Parent = TitleBar

-- Close Button
local CloseBtn = new("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -44, 0, 6),
    BackgroundColor3 = T.Error,
    BackgroundTransparency = 0.8,
    Text = "✕",
    TextColor3 = T.TextPrimary,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
})
corner(CloseBtn, UDim.new(0, 6))
CloseBtn.Parent = TitleBar

-- Minimize Button
local MinBtn = new("TextButton", {
    Size = UDim2.new(0, 32, 0, 32),
    Position = UDim2.new(1, -82, 0, 6),
    BackgroundColor3 = T.Warning,
    BackgroundTransparency = 0.8,
    Text = "—",
    TextColor3 = T.TextPrimary,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
})
corner(MinBtn, UDim.new(0, 6))
MinBtn.Parent = TitleBar

-- Sidebar
local Sidebar = new("ScrollingFrame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 130, 1, -44),
    Position = UDim2.new(0, 0, 0, 44),
    BackgroundColor3 = T.Surface,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, #Categories * 44),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
padding(Sidebar, 8, 0, 0, 0)
Sidebar.Parent = Main

local SidebarLayout = new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
SidebarLayout.Parent = Sidebar

-- Content Area
local Content = new("ScrollingFrame", {
    Name = "Content",
    Size = UDim2.new(1, -130, 1, -44),
    Position = UDim2.new(0, 130, 0, 44),
    BackgroundColor3 = T.Background,
    BorderSizePixel = 0,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = T.Primary,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
padding(Content, 8, 8, 8, 8)
local ContentLayout = new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) })
ContentLayout.Parent = Content

-- Theme Buttons Row
local ThemeRow = new("Frame", { Name = "ThemeRow", Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, BorderSizePixel = 0, LayoutOrder = 0 })
padding(ThemeRow, 0, 0, 0, 0)
ThemeRow.Parent = Content
local ThemeRowLayout = new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
ThemeRowLayout.Parent = ThemeRow

local themeColors = { Default = Color3.fromRGB(139, 92, 246), Midnight = Color3.fromRGB(99, 102, 241), Crimson = Color3.fromRGB(239, 68, 68), Ocean = Color3.fromRGB(6, 182, 212) }
local themeIndex = 0
for tName, tColor in pairs(themeColors) do
    themeIndex = themeIndex + 1
    local tBtn = new("TextButton", {
        Name = tName,
        Size = UDim2.new(0, 60, 0, 24),
        BackgroundColor3 = tColor,
        BackgroundTransparency = tName == currentThemeName and 0 or 0.5,
        Text = tName,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 9,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        LayoutOrder = themeIndex,
    })
    corner(tBtn, UDim.new(0, 4))
    tBtn.Parent = ThemeRow

    tBtn.MouseButton1Click:Connect(function()
        applyTheme(tName)
        -- Update theme button visuals
        for _, b in ThemeRow:GetChildren() do
            if b:IsA("TextButton") then
                b.BackgroundTransparency = 0.5
            end
        end
        tBtn.BackgroundTransparency = 0
        -- Rebuild cards with new theme
        loadCategory(currentCategoryName)
    end)
end

local currentCategoryName = Categories[1]
local activeCategoryBtn = nil

-- ============================================================
-- BUILD SIDEBAR
-- ============================================================
for i, cat in ipairs(Categories) do
    local btn = new("TextButton", {
        Name = cat,
        Size = UDim2.new(1, -16, 0, 36),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundColor3 = T.SurfaceLight,
        BackgroundTransparency = i == 1 and 0 or 0.5,
        Text = cat,
        TextColor3 = i == 1 and T.Primary or T.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
        LayoutOrder = i,
    })
    corner(btn, UDim.new(0, 6))
    btn.Parent = Sidebar

    if i == 1 then activeCategoryBtn = btn end

    btn.MouseButton1Click:Connect(function()
        if activeCategoryBtn then
            activeCategoryBtn.BackgroundTransparency = 0.5
            activeCategoryBtn.TextColor3 = T.TextSecondary
        end
        btn.BackgroundTransparency = 0
        btn.TextColor3 = T.Primary
        activeCategoryBtn = btn
        loadCategory(cat)
    end)
end

-- ============================================================
-- BUILD CATEGORY CARDS
-- ============================================================
local cardContainer = new("Frame", {
    Name = "Cards",
    Size = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    AutomaticSize = Enum.AutomaticSize.Y,
    LayoutOrder = 1,
})
local cardLayout = new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6) })
cardLayout.Parent = cardContainer
cardContainer.Parent = Content

function loadCategory(cat)
    currentCategoryName = cat

    for _, child in cardContainer:GetChildren() do
        if child:IsA("Frame") then child:Destroy() end
    end

    for i, sData in ipairs(ScriptLibrary) do
        if sData.Category == cat then
            local card = new("Frame", {
                Name = sData.Name,
                Size = UDim2.new(1, 0, 0, 68),
                BackgroundColor3 = T.Surface,
                BorderSizePixel = 0,
                LayoutOrder = i,
            })
            corner(card, UDim.new(0, 8))
            stroke(card, T.Border, 1, 0.7)

            -- Icon
            local iconBg = new("TextLabel", {
                Size = UDim2.new(0, 42, 0, 42),
                Position = UDim2.new(0, 10, 0, 13),
                BackgroundColor3 = T.SurfaceLight,
                BackgroundTransparency = 0.3,
                Text = sData.Icon,
                TextSize = 20,
                BorderSizePixel = 0,
            })
            corner(iconBg, UDim.new(0, 8))
            iconBg.Parent = card

            -- Name
            new("TextLabel", {
                Size = UDim2.new(0, 280, 0, 20),
                Position = UDim2.new(0, 62, 0, 12),
                BackgroundTransparency = 1,
                Text = sData.Name,
                TextColor3 = T.TextPrimary,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })

            -- Description
            new("TextLabel", {
                Size = UDim2.new(0, 280, 0, 18),
                Position = UDim2.new(0, 62, 0, 34),
                BackgroundTransparency = 1,
                Text = sData.Desc,
                TextColor3 = T.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            -- Toggle Button
            local toggle = new("TextButton", {
                Name = "Toggle",
                Size = UDim2.new(0, 72, 0, 28),
                Position = UDim2.new(1, -82, 0, 20),
                BackgroundColor3 = sData.Enabled and T.Success or T.SurfaceLight,
                Text = sData.Enabled and "ON" or "OFF",
                TextColor3 = sData.Enabled and Color3.fromRGB(255, 255, 255) or T.TextSecondary,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                BorderSizePixel = 0,
            })
            corner(toggle, UDim.new(0, 6))
            toggle.Parent = card

            -- Create a reference to toggle for theme updates
            sData._toggleBtn = toggle

            toggle.MouseButton1Click:Connect(function()
                toggleScript(sData, not sData.Enabled)
                toggle.BackgroundColor3 = sData.Enabled and T.Success or T.SurfaceLight
                toggle.Text = sData.Enabled and "ON" or "OFF"
                toggle.TextColor3 = sData.Enabled and Color3.fromRGB(255, 255, 255) or T.TextSecondary
                notify(sData.Enabled and "Enabled" or "Disabled", sData.Name .. (sData.Enabled and " activated" or " deactivated"), sData.Enabled and "Success" or "Warning")
            end)

            -- Hover effect
            toggle.MouseEnter:Connect(function()
                tween(toggle, { BackgroundTransparency = 0.2 }, 0.2)
            end)
            toggle.MouseLeave:Connect(function()
                tween(toggle, { BackgroundTransparency = 0 }, 0.2)
            end)

            card.Parent = cardContainer
        end
    end
end

-- Load first category
loadCategory(currentCategoryName)

-- ============================================================
-- NOTIFICATIONS
-- ============================================================
local NotifContainer = new("Frame", { Name = "Notifs", Size = UDim2.new(0, 280, 1, 0), Position = UDim2.new(1, -290, 0, 0), BackgroundTransparency = 1 })
NotifContainer.Parent = hubGui

local NotifLayout = new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), VerticalAlignment = Enum.VerticalAlignment.Bottom })
padding(NotifContainer, 0, 10, 10, 0)
NotifLayout.Parent = NotifContainer

local notifCount = 0

function notify(title, message, kind)
    notifCount = notifCount + 1
    local colors = { Info = T.Secondary, Success = T.Success, Warning = T.Warning, Error = T.Error }
    local c = colors[kind or "Info"] or colors.Info

    local n = new("Frame", {
        Size = UDim2.new(0, 270, 0, 56),
        BackgroundColor3 = T.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = notifCount,
    })
    corner(n, UDim.new(0, 8))
    stroke(n, c, 1, 0.3)

    -- Accent bar
    local bar = new("Frame", { Size = UDim2.new(0, 3, 1, -8), Position = UDim2.new(0, 6, 0, 4), BackgroundColor3 = c, BorderSizePixel = 0 })
    corner(bar, UDim.new(0, 4))
    bar.Parent = n

    new("TextLabel", {
        Size = UDim2.new(1, -22, 0, 22),
        Position = UDim2.new(0, 16, 0, 6),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = c,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })

    new("TextLabel", {
        Size = UDim2.new(1, -22, 0, 18),
        Position = UDim2.new(0, 16, 0, 28),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = T.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = n,
    })

    n.Parent = NotifContainer
    tween(n, { BackgroundTransparency = 0 }, 0.25)

    task.delay(3.5, function()
        tween(n, { BackgroundTransparency = 1 }, 0.3)
        task.delay(0.3, function()
            if n and n.Parent then n:Destroy() end
        end)
    end)
end

-- ============================================================
-- WATERMARK
-- ============================================================
local Watermark = new("TextLabel", {
    Name = "Watermark",
    Size = UDim2.new(0, 210, 0, 26),
    Position = UDim2.new(0, 10, 1, -36),
    BackgroundColor3 = T.Surface,
    BackgroundTransparency = 0.15,
    Text = "Fate.pw  │  v1.0.0  │  " .. Player.Name,
    TextColor3 = T.TextSecondary,
    TextSize = 11,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
})
corner(Watermark, UDim.new(0, 6))
stroke(Watermark, T.Primary, 1, 0.6)
Watermark.Parent = hubGui

-- ============================================================
-- TOGGLE HUB
-- ============================================================
local isHubOpen = false

local function toggleHub()
    isHubOpen = not isHubOpen
    if isHubOpen then
        Main.Visible = true
        Main.Position = UDim2.new(0.5, -280, 0.5, -180)
        tween(Main, { BackgroundTransparency = 0, Position = UDim2.new(0.5, -280, 0.5, -200) }, 0.35)
        tween(blur, { Size = 20 }, 0.35)
    else
        tween(Main, { BackgroundTransparency = 1 }, 0.25)
        tween(blur, { Size = 0 }, 0.25)
        task.delay(0.25, function()
            Main.Visible = false
        end)
    end
end

CloseBtn.MouseButton1Click:Connect(toggleHub)
MinBtn.MouseButton1Click:Connect(toggleHub)

-- Keybind
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        toggleHub()
    end
end)

-- ============================================================
-- ANTI-REMOVAL
-- ============================================================
task.spawn(function()
    while task.wait(5) do
        if not hubGui.Parent then
            hubGui.Parent = CoreGui
        end
    end
end)

-- ============================================================
-- BOOT
-- ============================================================
notify("Fate.pw", "Hub loaded — press Right Ctrl", "Success")
