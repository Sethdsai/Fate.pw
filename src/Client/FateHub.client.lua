--[[
    Fate.pw - Universal Hub
    -----------------------
    Main loader for the Fate.pw universal script hub.
    Inject this into any Roblox game to access the hub UI and scripts.

    Keybind: Right Control to toggle the hub
    Discord: discord.gg/fatepw

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

-- =========================================================================
-- Services
-- =========================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

-- =========================================================================
-- State
-- =========================================================================

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local isHubOpen = false
local hubScreenGui = nil

-- =========================================================================
-- Theme / Colors
-- =========================================================================

local Theme = {
    Background = Color3.fromRGB(12, 12, 18),
    Primary = Color3.fromRGB(139, 92, 246),       -- Purple
    Secondary = Color3.fromRGB(6, 182, 212),        -- Cyan
    Accent = Color3.fromRGB(168, 85, 247),          -- Light purple
    Surface = Color3.fromRGB(20, 20, 32),
    SurfaceLight = Color3.fromRGB(30, 30, 48),
    TextPrimary = Color3.fromRGB(240, 240, 255),
    TextSecondary = Color3.fromRGB(160, 160, 190),
    Border = Color3.fromRGB(50, 50, 80),
    Success = Color3.fromRGB(34, 197, 94),
    Warning = Color3.fromRGB(250, 204, 21),
    Error = Color3.fromRGB(239, 68, 68),
    CornerRadius = UDim.new(0, 8),
}

-- =========================================================================
-- Configuration
-- =========================================================================

local Config = {
    ToggleKey = Enum.KeyCode.RightControl,
    NotificationDuration = 4,
    AnimSpeed = 0.35,
    BlurSize = 24,
}

-- =========================================================================
-- Script Library
-- =========================================================================

local ScriptLibrary = {
    {
        Name = "Infinite Jump",
        Description = "Jump infinitely without waiting to touch the ground.",
        Category = "Movement",
        Icon = "⬆️",
        Enabled = false,
        Callback = function(state)
            -- Infinite jump logic
            if state then
                UserInputService.JumpRequest:Connect(function()
                    if player.Character and player.Character:FindFirstChild("Humanoid") then
                        player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            end
        end,
    },
    {
        Name = "Speed Hack",
        Description = "Multiply your walk speed by a configurable factor.",
        Category = "Movement",
        Icon = "💨",
        Enabled = false,
        Options = { SpeedMultiplier = 3 },
        Callback = function(state, options)
            if player.Character and player.Character:FindFirstChild("Humanoid") then
                player.Character.Humanoid.WalkSpeed = state and (16 * (options.SpeedMultiplier or 3)) or 16
            end
        end,
    },
    {
        Name = "ESP Highlight",
        Description = "Highlight all players through walls with custom colors.",
        Category = "Visual",
        Icon = "👁️",
        Enabled = false,
        Options = { Color = "#8B5CF6", Transparency = 0.5 },
        Callback = function(state, options)
            -- ESP highlight logic
            for _, target in Players:GetPlayers() do
                if target ~= player and target.Character then
                    local highlight = target.Character:FindFirstChild("FateESP")
                    if state then
                        if not highlight then
                            highlight = Instance.new("Highlight")
                            highlight.Name = "FateESP"
                            highlight.FillTransparency = options.Transparency or 0.5
                            highlight.OutlineTransparency = 0
                            highlight.FillColor = Color3.fromHex(options.Color or "#8B5CF6")
                            highlight.OutlineColor = Color3.fromHex(options.Color or "#8B5CF6")
                            highlight.Parent = target.Character
                        end
                    elseif highlight then
                        highlight:Destroy()
                    end
                end
            end
        end,
    },
    {
        Name = "Fly",
        Description = "Free-flight mode with WASD controls.",
        Category = "Movement",
        Icon = "🕊️",
        Enabled = false,
        Options = { Speed = 50 },
        Callback = function(state, options)
            -- Fly logic placeholder
        end,
    },
    {
        Name = "Noclip",
        Description = "Walk through walls and objects.",
        Category = "Movement",
        Icon = "👻",
        Enabled = false,
        Callback = function(state)
            if state then
                RunService.Stepped:Connect(function()
                    if player.Character then
                        for _, part in player.Character:GetDescendants() do
                            if part:IsA("BasePart") then
                                part.CanCollide = false
                            end
                        end
                    end
                end)
            end
        end,
    },
    {
        Name = "Fullbright",
        Description = "Maximum brightness in any game environment.",
        Category = "Visual",
        Icon = "☀️",
        Enabled = false,
        Callback = function(state)
            local lighting = game:GetService("Lighting")
            if state then
                lighting.Brightness = 2
                lighting.ClockTime = 14
                lighting.FogEnd = 100000
                lighting.GlobalShadows = false
                lighting.Ambient = Color3.fromRGB(178, 178, 178)
            else
                lighting.Brightness = 1
                lighting.GlobalShadows = true
            end
        end,
    },
    {
        Name = "Anti-AFK",
        Description = "Prevent being kicked for being idle.",
        Category = "Utility",
        Icon = "🛡️",
        Enabled = false,
        Callback = function(state)
            if state then
                if player.Character then
                    local humanoid = player.Character:FindFirstChild("Humanoid")
                    if humanoid then
                        task.spawn(function()
                            while state do
                                humanoid:ChangeState(Enum.HumanoidStateType.StrafingNoPhysics)
                                task.wait(600)
                            end
                        end)
                    end
                end
            end
        end,
    },
    {
        Name = "God Mode",
        Description = "Set health to maximum and prevent taking damage.",
        Category = "Combat",
        Icon = "⚡",
        Enabled = false,
        Callback = function(state)
            if player.Character and player.Character:FindFirstChild("Humanoid") then
                local humanoid = player.Character.Humanoid
                if state then
                    humanoid.MaxHealth = math.huge
                    humanoid.Health = math.huge
                else
                    humanoid.MaxHealth = 100
                    humanoid.Health = 100
                end
            end
        end,
    },
}

-- =========================================================================
-- Utility Functions
-- =========================================================================

local function createInstance(className: string, properties: {[string]: any}): Instance
    local instance = Instance.new(className)
    for key, value in pairs(properties) do
        if key ~= "Parent" then
            instance[key] = value
        end
    end
    return instance
end

local function tweenIn(object: GuiObject, properties: {[string]: any}, duration: number?)
    local tween = TweenService:Create(object, TweenInfo.new(duration or Config.AnimSpeed, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties)
    tween:Play()
    return tween
end

local function tweenOut(object: GuiObject, properties: {[string]: any}, duration: number?)
    local tween = TweenService:Create(object, TweenInfo.new(duration or Config.AnimSpeed, Enum.EasingStyle.Quint, Enum.EasingDirection.In), properties)
    tween:Play()
    return tween
end

local function getCategoryScripts(category: string): {{Name: string, Description: string, Icon: string, Enabled: boolean}}
    local scripts = {}
    for _, script in ScriptLibrary do
        if script.Category == category then
            table.insert(scripts, script)
        end
    end
    return scripts
end

local categories = {}
for _, script in ScriptLibrary do
    if not table.find(categories, script.Category) then
        table.insert(categories, script.Category)
    end
end

-- =========================================================================
-- Notification System
-- =========================================================================

local function notify(title: string, message: string, notificationType: string?)
    -- Notification creation logic
    local notifContainer = hubScreenGui:FindFirstChild("Notifications")
    if not notifContainer then
        notifContainer = createInstance("Frame", {
            Name = "Notifications",
            Size = UDim2.new(0, 300, 1, 0),
            Position = UDim2.new(1, -320, 0, 0),
            BackgroundTransparency = 1,
        })
        notifContainer.Parent = hubScreenGui
    end

    local colors = {
        Info = Theme.Secondary,
        Success = Theme.Success,
        Warning = Theme.Warning,
        Error = Theme.Error,
    }
    local accentColor = colors[notificationType or "Info"] or colors.Info

    local notif = createInstance("Frame", {
        Name = "Notif_" .. tick(),
        Size = UDim2.new(0, 290, 0, 60),
        Position = UDim2.new(0, 10, 0, 10 + (#notifContainer:GetChildren() * 70)),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    })
    local corner = createInstance("UICorner", { CornerRadius = Theme.CornerRadius })
    corner.Parent = notif
    local stroke = createInstance("UIStroke", { Color = accentColor, Thickness = 1, Transparency = 0.5 })
    stroke.Parent = notif

    local accentBar = createInstance("Frame", {
        Size = UDim2.new(0, 3, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0,
    })
    accentBar.Parent = notif
    local barCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 4) })
    barCorner.Parent = accentBar

    local titleLabel = createInstance("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.new(0, 14, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = accentColor,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    titleLabel.Parent = notif

    local msgLabel = createInstance("TextLabel", {
        Name = "Message",
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 14, 0, 30),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })
    msgLabel.Parent = notif

    notif.Parent = notifContainer
    tweenIn(notif, { BackgroundTransparency = 0 })

    task.delay(Config.NotificationDuration, function()
        tweenOut(notif, { BackgroundTransparency = 1 })
        task.delay(Config.AnimSpeed, function()
            if notif then notif:Destroy() end
        end)
    end)
end

-- =========================================================================
-- Hub UI Builder
-- =========================================================================

local function buildHubUI()
    -- Destroy existing
    if hubScreenGui then
        hubScreenGui:Destroy()
    end

    hubScreenGui = createInstance("ScreenGui", {
        Name = "FateHub",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
    })
    hubScreenGui.Parent = CoreGui

    -- Blur effect
    local blur = createInstance("BlurEffect", {
        Name = "HubBlur",
        Size = 0,
    })
    blur.Parent = game:GetService("Lighting")

    -- Main Frame
    local mainFrame = createInstance("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(0, 580, 0, 420),
        Position = UDim2.new(0.5, -290, 0.5, -210),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Visible = false,
        BackgroundTransparency = 1,
    })
    local mainCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 12) })
    mainCorner.Parent = mainFrame
    local mainStroke = createInstance("UIStroke", { Color = Theme.Primary, Thickness = 1, Transparency = 0.7 })
    mainStroke.Parent = mainFrame
    mainFrame.Parent = hubScreenGui

    -- Title Bar
    local titleBar = createInstance("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    })
    local titleCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 12) })
    titleCorner.Parent = titleBar
    local titleStroke = createInstance("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.5 })
    titleStroke.Parent = titleBar
    titleBar.Parent = mainFrame

    -- Fix bottom corners of title bar
    local titleCover = createInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 12),
        Position = UDim2.new(0, 0, 1, -12),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    })
    titleCover.Parent = titleBar

    -- Logo Text
    local logoLabel = createInstance("TextLabel", {
        Name = "Logo",
        Size = UDim2.new(0, 120, 1, 0),
        Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1,
        Text = "Fate.pw",
        TextColor3 = Theme.Primary,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    logoLabel.Parent = titleBar

    -- Tag Label
    local tagLabel = createInstance("TextLabel", {
        Name = "Tag",
        Size = UDim2.new(0, 100, 0, 18),
        Position = UDim2.new(0, 130, 0, 13),
        BackgroundColor3 = Theme.Primary,
        BackgroundTransparency = 0.7,
        Text = "UNIVERSAL",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
    })
    local tagCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 4) })
    tagCorner.Parent = tagLabel
    tagLabel.Parent = titleBar

    -- Close Button
    local closeBtn = createInstance("TextButton", {
        Name = "CloseBtn",
        Size = UDim2.new(0, 32, 0, 32),
        Position = UDim2.new(1, -44, 0, 6),
        BackgroundColor3 = Theme.Error,
        BackgroundTransparency = 0.8,
        Text = "✕",
        TextColor3 = Theme.TextPrimary,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
    })
    local closeCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 6) })
    closeCorner.Parent = closeBtn
    closeBtn.Parent = titleBar

    closeBtn.MouseButton1Click:Connect(function()
        toggleHub()
    end)

    -- Sidebar (Categories)
    local sidebar = createInstance("ScrollingFrame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 140, 1, -44),
        Position = UDim2.new(0, 0, 0, 44),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(0, 0, 0, #categories * 46),
        Padding = createInstance("UIPadding", { PaddingTop = UDim.new(0, 6) }),
    })
    sidebar.Parent = mainFrame

    local sidebarLayout = createInstance("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    })
    sidebarLayout.Parent = sidebar

    local activeCategoryButton = nil

    for i, category in ipairs(categories) do
        local btn = createInstance("TextButton", {
            Name = category,
            Size = UDim2.new(1, -16, 0, 38),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundColor3 = Theme.SurfaceLight,
            BackgroundTransparency = i == 1 and 0 or 0.5,
            Text = category,
            TextColor3 = i == 1 and Theme.Primary or Theme.TextSecondary,
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            BorderSizePixel = 0,
            LayoutOrder = i,
        })
        local btnCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 6) })
        btnCorner.Parent = btn
        btn.Parent = sidebar

        if i == 1 then activeCategoryButton = btn end

        btn.MouseButton1Click:Connect(function()
            if activeCategoryButton then
                activeCategoryButton.BackgroundColor3 = Theme.SurfaceLight
                activeCategoryButton.BackgroundTransparency = 0.5
                activeCategoryButton.TextColor3 = Theme.TextSecondary
            end
            btn.BackgroundTransparency = 0
            btn.BackgroundColor3 = Theme.SurfaceLight
            btn.TextColor3 = Theme.Primary
            activeCategoryButton = btn
            loadScriptList(category)
        end)
    end

    -- Script List (Content Area)
    local contentFrame = createInstance("ScrollingFrame", {
        Name = "Content",
        Size = UDim2.new(1, -140, 1, -44),
        Position = UDim2.new(0, 140, 0, 44),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = Theme.Primary,
        CanvasSize = UDim2.new(0, 0, 0, 0),
    })
    contentFrame.Parent = mainFrame

    local contentLayout = createInstance("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 6),
    })
    contentLayout.Parent = contentFrame
    local contentPadding = createInstance("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    })
    contentPadding.Parent = contentFrame

    -- Watermark
    local watermark = createInstance("TextLabel", {
        Name = "Watermark",
        Size = UDim2.new(0, 200, 0, 28),
        Position = UDim2.new(0, 10, 1, -38),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.2,
        Text = "Fate.pw  |  v1.0.0  |  " .. player.Name,
        TextColor3 = Theme.TextSecondary,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        BorderSizePixel = 0,
    })
    local wmCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 6) })
    wmCorner.Parent = watermark
    local wmStroke = createInstance("UIStroke", { Color = Theme.Primary, Thickness = 1, Transparency = 0.6 })
    wmStroke.Parent = watermark
    watermark.Parent = hubScreenGui

    -- =========================================================================
    -- Load Script List for a Category
    -- =========================================================================

    function loadScriptList(category: string)
        for _, child in contentFrame:GetChildren() do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end

        local scripts = getCategoryScripts(category)
        contentFrame.CanvasSize = UDim2.new(0, 0, 0, #scripts * 80)

        for i, scriptData in ipairs(scripts) do
            local card = createInstance("Frame", {
                Name = scriptData.Name,
                Size = UDim2.new(1, -8, 0, 70),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                LayoutOrder = i,
            })
            local cardCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 8) })
            cardCorner.Parent = card
            local cardStroke = createInstance("UIStroke", { Color = Theme.Border, Thickness = 1, Transparency = 0.7 })
            cardStroke.Parent = card

            -- Icon
            local iconLabel = createInstance("TextLabel", {
                Size = UDim2.new(0, 40, 0, 40),
                Position = UDim2.new(0, 10, 0, 15),
                BackgroundColor3 = Theme.SurfaceLight,
                BackgroundTransparency = 0.3,
                Text = scriptData.Icon,
                TextSize = 20,
                BorderSizePixel = 0,
            })
            local iconCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 8) })
            iconCorner.Parent = iconLabel
            iconLabel.Parent = card

            -- Script Name
            local nameLabel = createInstance("TextLabel", {
                Size = UDim2.new(0, 300, 0, 20),
                Position = UDim2.new(0, 60, 0, 10),
                BackgroundTransparency = 1,
                Text = scriptData.Name,
                TextColor3 = Theme.TextPrimary,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
            nameLabel.Parent = card

            -- Description
            local descLabel = createInstance("TextLabel", {
                Size = UDim2.new(0, 300, 0, 18),
                Position = UDim2.new(0, 60, 0, 32),
                BackgroundTransparency = 1,
                Text = scriptData.Description,
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            descLabel.Parent = card

            -- Toggle Button
            local toggleBtn = createInstance("TextButton", {
                Name = "Toggle",
                Size = UDim2.new(0, 80, 0, 28),
                Position = UDim2.new(1, -90, 0, 21),
                BackgroundColor3 = scriptData.Enabled and Theme.Success or Theme.SurfaceLight,
                Text = scriptData.Enabled and "ON" or "OFF",
                TextColor3 = scriptData.Enabled and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary,
                TextSize = 12,
                Font = Enum.Font.GothamBold,
                BorderSizePixel = 0,
            })
            local toggleCorner = createInstance("UICorner", { CornerRadius = UDim.new(0, 6) })
            toggleCorner.Parent = toggleBtn
            toggleBtn.Parent = card

            toggleBtn.MouseButton1Click:Connect(function()
                scriptData.Enabled = not scriptData.Enabled
                toggleBtn.BackgroundColor3 = scriptData.Enabled and Theme.Success or Theme.SurfaceLight
                toggleBtn.Text = scriptData.Enabled and "ON" or "OFF"
                toggleBtn.TextColor3 = scriptData.Enabled and Color3.fromRGB(255, 255, 255) or Theme.TextSecondary

                if scriptData.Callback then
                    scriptData.Callback(scriptData.Enabled, scriptData.Options)
                end

                notify(
                    scriptData.Enabled and "Enabled" or "Disabled",
                    scriptData.Name .. " has been " .. (scriptData.Enabled and "activated" or "deactivated"),
                    scriptData.Enabled and "Success" or "Warning"
                )
            end)

            card.Parent = contentFrame
        end
    end

    -- Load first category
    loadScriptList(categories[1])

    -- =========================================================================
    -- Toggle Hub
    -- =========================================================================

    function toggleHub()
        isHubOpen = not isHubOpen

        if isHubOpen then
            mainFrame.Visible = true
            tweenIn(mainFrame, { BackgroundTransparency = 0 })
            tweenIn(mainFrame, { Position = UDim2.new(0.5, -290, 0.5, -210) })
            TweenService:Create(blur, TweenInfo.new(Config.AnimSpeed), { Size = Config.BlurSize }):Play()
            notify("Fate.pw", "Hub opened successfully", "Info")
        else
            tweenOut(mainFrame, { BackgroundTransparency = 1 })
            TweenService:Create(blur, TweenInfo.new(Config.AnimSpeed), { Size = 0 }):Play()
            task.delay(Config.AnimSpeed, function()
                mainFrame.Visible = false
            end)
        end
    end
end

-- =========================================================================
-- Keybind Handler
-- =========================================================================

UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
    if gameProcessed then return end
    if input.KeyCode == Config.ToggleKey then
        toggleHub()
    end
end)

-- =========================================================================
-- Anti-Detection (Watermark Shield)
-- =========================================================================

task.spawn(function()
    -- Periodically check if the GUI was destroyed (e.g., by anti-cheat)
    while true do
        task.wait(5)
        if hubScreenGui and not hubScreenGui.Parent then
            buildHubUI()
        end
    end
end)

-- =========================================================================
-- Bootstrap
-- =========================================================================

buildHubUI()
notify("Fate.pw", "Universal hub loaded! Press Right Ctrl to toggle.", "Success")
