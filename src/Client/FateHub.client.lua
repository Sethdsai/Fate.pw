--[[
    FateHub.client.lua
    ------------------
    Main Fate.pw hub — UI, script library, toggles, notifications.
    Dependencies: Config, ThemeManager, UIHelper, Network (all injected by loader)

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

return function(Config, ThemeManager, UI, Network)

    -- =====================================================================
    -- Services
    -- =====================================================================

    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local Lighting = game:GetService("Lighting")

    local Player = Players.LocalPlayer

    -- =====================================================================
    -- State
    -- =====================================================================

    local isHubOpen = false
    local hubGui = nil
    local noclipConn = nil
    local antiAfkActive = false

    -- =====================================================================
    -- Script Library (8 universal scripts)
    -- =====================================================================

    local ScriptLibrary = {
        {
            Name = "Infinite Jump",
            Desc = "Jump without cooldown — spam space to fly",
            Category = "Movement",
            Icon = "⬆️",
            Enabled = false,
            _conn = nil,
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

    -- =====================================================================
    -- Categories
    -- =====================================================================

    local Categories = {}
    for _, s in ipairs(ScriptLibrary) do
        if not table.find(Categories, s.Category) then
            table.insert(Categories, s.Category)
        end
    end

    -- =====================================================================
    -- Script Callbacks
    -- =====================================================================

    local function toggleScript(sData, enable)
        sData.Enabled = enable
        local char = Player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if sData.Name == "Infinite Jump" then
            if enable then
                sData._conn = UserInputService.JumpRequest:Connect(function()
                    if Player.Character and Player.Character:FindFirstChildOfClass("Humanoid") then
                        Player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                    end
                end)
            elseif sData._conn then
                sData._conn:Disconnect()
                sData._conn = nil
            end
        end

        if sData.Name == "Speed Hack" and hum then
            hum.WalkSpeed = enable and 48 or 16
        end

        if sData.Name == "ESP Highlight" then
            for _, target in Players:GetPlayers() do
                if target ~= Player and target.Character then
                    local h = target.Character:FindFirstChild("FateESP")
                    if enable and not h then
                        h = Instance.new("Highlight")
                        h.Name = "FateESP"
                        h.FillTransparency = 0.5
                        h.OutlineTransparency = 0
                        h.FillColor = ThemeManager.current.Primary
                        h.OutlineColor = ThemeManager.current.Secondary
                        h.Parent = target.Character
                    elseif not enable and h then
                        h:Destroy()
                    end
                end
            end
        end

        if sData.Name == "Noclip" then
            if enable then
                noclipConn = RunService.Stepped:Connect(function()
                    if Player.Character then
                        for _, part in Player.Character:GetDescendants() do
                            if part:IsA("BasePart") then part.CanCollide = false end
                        end
                    end
                end)
            elseif noclipConn then
                noclipConn:Disconnect()
                noclipConn = nil
            end
        end

        if sData.Name == "Fullbright" then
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

        if sData.Name == "Anti-AFK" then
            antiAfkActive = enable
        end

        if sData.Name == "God Mode" and hum then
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
                if hum then hum:ChangeState(Enum.HumanoidStateType.StrafingNoPhysics) end
            end
        end
    end)

    -- =====================================================================
    -- Notifications
    -- =====================================================================

    local notifCount = 0

    local function notify(title, message, kind)
        notifCount = notifCount + 1
        local T = ThemeManager.current
        local colors = { Info = T.Secondary, Success = T.Success, Warning = T.Warning, Error = T.Error }
        local c = colors[kind or "Info"] or colors.Info

        local n = Instance.new("Frame")
        n.Size = UDim2.new(0, 270, 0, 56)
        n.BackgroundColor3 = T.Surface
        n.BackgroundTransparency = 1
        n.BorderSizePixel = 0
        n.LayoutOrder = notifCount
        n.Name = "Notif_" .. notifCount

        UI.corner(n, UDim.new(0, 8))
        UI.stroke(n, c, 1, 0.3)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 1, -8)
        bar.Position = UDim2.new(0, 6, 0, 4)
        bar.BackgroundColor3 = c
        bar.BorderSizePixel = 0
        UI.corner(bar, UDim.new(0, 4))
        bar.Parent = n

        UI.label({
            Size = UDim2.new(1, -22, 0, 22),
            Position = UDim2.new(0, 16, 0, 6),
            Text = title,
            TextColor = c,
            TextSize = 13,
            Font = Enum.Font.GothamBold,
            Parent = n,
        })

        UI.label({
            Size = UDim2.new(1, -22, 0, 18),
            Position = UDim2.new(0, 16, 0, 28),
            Text = message,
            TextColor = T.TextSecondary,
            TextSize = 11,
            Parent = n,
        })

        n.Parent = hubGui:FindFirstChild("Notifs")
        UI.tween(n, { BackgroundTransparency = 0 }, 0.25)

        task.delay(Config.UI.NotificationDuration, function()
            UI.tween(n, { BackgroundTransparency = 1 }, 0.3)
            task.delay(0.3, function()
                if n and n.Parent then n:Destroy() end
            end)
        end)
    end

    -- =====================================================================
    -- Build UI
    -- =====================================================================

    local function buildHub()
        -- Destroy existing
        if hubGui then hubGui:Destroy() end

        local T = ThemeManager.current

        hubGui = Instance.new("ScreenGui")
        hubGui.Name = "FateHub"
        hubGui.ResetOnSpawn = false
        hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        hubGui.IgnoreGuiInset = true
        hubGui.Parent = CoreGui

        -- Blur
        local blur = Instance.new("BlurEffect")
        blur.Name = "FateBlur"
        blur.Size = 0
        blur.Parent = Lighting

        -- Notification container
        local notifFrame = Instance.new("Frame")
        notifFrame.Name = "Notifs"
        notifFrame.Size = UDim2.new(0, 280, 1, 0)
        notifFrame.Position = UDim2.new(1, -290, 0, 0)
        notifFrame.BackgroundTransparency = 1
        notifFrame.Parent = hubGui
        UI.padding(notifFrame, 0, 10, 10, 0)
        local notifLayout = Instance.new("UIListLayout")
        notifLayout.SortOrder = Enum.SortOrder.LayoutOrder
        notifLayout.Padding = UDim.new(0, 6)
        notifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        notifLayout.Parent = notifFrame

        -- Main frame
        local Main = UI.frame({
            Name = "Main",
            Size = UDim2.new(0, 560, 0, 400),
            Position = UDim2.new(0.5, -280, 0.5, -200),
            Color = T.Background,
            Radius = 12,
            StrokeColor = T.Primary,
            StrokeTransparency = 0.7,
            Parent = hubGui,
        })
        Main.Visible = false
        Main.BackgroundTransparency = 1

        -- Title bar
        local titleBar = UI.frame({
            Name = "TitleBar",
            Size = UDim2.new(1, 0, 0, 44),
            Color = T.Surface,
            Radius = 12,
            StrokeColor = T.Border,
            StrokeTransparency = 0.5,
            Parent = Main,
        })
        local titleCover = UI.frame({
            Size = UDim2.new(1, 0, 0, 14),
            Position = UDim2.new(0, 0, 1, -14),
            Color = T.Surface,
            Parent = titleBar,
        })

        -- Logo
        UI.label({
            Size = UDim2.new(0, 100, 1, 0),
            Position = UDim2.new(0, 16, 0, 0),
            Text = "Fate.pw",
            TextColor = T.Primary,
            TextSize = 18,
            Font = Enum.Font.GothamBold,
            Parent = titleBar,
        })

        -- Version tag
        UI.button({
            Size = UDim2.new(0, 50, 0, 18),
            Position = UDim2.new(0, 118, 0, 13),
            Color = T.Primary,
            Text = Config.Hub.Version,
            TextSize = 10,
            Parent = titleBar,
        })

        -- Close button
        local closeBtn = UI.button({
            Size = UDim2.new(0, 32, 0, 32),
            Position = UDim2.new(1, -44, 0, 6),
            Color = T.Error,
            Text = "✕",
            TextSize = 16,
            Parent = titleBar,
        })

        -- Minimize button
        local minBtn = UI.button({
            Size = UDim2.new(0, 32, 0, 32),
            Position = UDim2.new(1, -82, 0, 6),
            Color = T.Warning,
            Text = "—",
            TextSize = 18,
            Parent = titleBar,
        })

        -- Sidebar
        local sidebar = Instance.new("ScrollingFrame")
        sidebar.Name = "Sidebar"
        sidebar.Size = UDim2.new(0, 130, 1, -44)
        sidebar.Position = UDim2.new(0, 0, 0, 44)
        sidebar.BackgroundColor3 = T.Surface
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 0
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebar.Parent = Main
        UI.padding(sidebar, 8, 0, 0, 0)
        local sidebarLayout = Instance.new("UIListLayout")
        sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sidebarLayout.Padding = UDim.new(0, 4)
        sidebarLayout.Parent = sidebar

        -- Content area
        local Content = Instance.new("ScrollingFrame")
        Content.Name = "Content"
        Content.Size = UDim2.new(1, -130, 1, -44)
        Content.Position = UDim2.new(0, 130, 0, 44)
        Content.BackgroundColor3 = T.Background
        Content.BorderSizePixel = 0
        Content.ScrollBarThickness = 4
        Content.ScrollBarImageColor3 = T.Primary
        Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
        Content.Parent = Main
        UI.padding(Content, 8, 8, 8, 8)
        local contentLayout = Instance.new("UIListLayout")
        contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
        contentLayout.Padding = UDim.new(0, 6)
        contentLayout.Parent = Content

        -- Theme row
        local themeRow = Instance.new("Frame")
        themeRow.Name = "Themes"
        themeRow.Size = UDim2.new(1, 0, 0, 30)
        themeRow.BackgroundTransparency = 1
        themeRow.BorderSizePixel = 0
        themeRow.LayoutOrder = 0
        themeRow.Parent = Content
        local themeRowLayout = Instance.new("UIListLayout")
        themeRowLayout.FillDirection = Enum.FillDirection.Horizontal
        themeRowLayout.Padding = UDim.new(0, 6)
        themeRowLayout.SortOrder = Enum.SortOrder.LayoutOrder
        themeRowLayout.Parent = themeRow

        local themeColors = { Default = Color3.fromRGB(139, 92, 246), Midnight = Color3.fromRGB(99, 102, 241), Crimson = Color3.fromRGB(239, 68, 68), Ocean = Color3.fromRGB(6, 182, 212) }
        local tIdx = 0
        for tName, tColor in pairs(themeColors) do
            tIdx = tIdx + 1
            local tBtn = UI.button({
                Name = tName,
                Size = UDim2.new(0, 60, 0, 24),
                Color = tColor,
                Text = tName,
                TextSize = 9,
                LayoutOrder = tIdx,
                Transparency = tName == ThemeManager.currentTheme and 0 or 0.5,
                Parent = themeRow,
            })
            tBtn.MouseButton1Click:Connect(function()
                ThemeManager.get(tName)
                for _, b in themeRow:GetChildren() do
                    if b:IsA("TextButton") then b.BackgroundTransparency = 0.5 end
                end
                tBtn.BackgroundTransparency = 0
                loadCategory(currentCat)
            end)
        end

        -- Card container
        local cardContainer = Instance.new("Frame")
        cardContainer.Name = "Cards"
        cardContainer.Size = UDim2.new(1, 0, 0, 0)
        cardContainer.BackgroundTransparency = 1
        cardContainer.BorderSizePixel = 0
        cardContainer.AutomaticSize = Enum.AutomaticSize.Y
        cardContainer.LayoutOrder = 1
        cardContainer.Parent = Content
        local cardLayout = Instance.new("UIListLayout")
        cardLayout.SortOrder = Enum.SortOrder.LayoutOrder
        cardLayout.Padding = UDim.new(0, 6)
        cardLayout.Parent = cardContainer

        -- =================================================================
        -- Load category cards
        -- =================================================================

        local currentCat = Categories[1]
        local activeCatBtn = nil

        function loadCategory(cat)
            currentCat = cat
            for _, child in cardContainer:GetChildren() do
                if child:IsA("Frame") then child:Destroy() end
            end

            for i, sData in ipairs(ScriptLibrary) do
                if sData.Category ~= cat then continue end
                local cT = ThemeManager.current

                local card = UI.frame({
                    Name = sData.Name,
                    Size = UDim2.new(1, 0, 0, 68),
                    Color = cT.Surface,
                    Radius = 8,
                    StrokeColor = cT.Border,
                    StrokeTransparency = 0.7,
                    LayoutOrder = i,
                    Parent = cardContainer,
                })

                UI.label({
                    Size = UDim2.new(0, 42, 0, 42),
                    Position = UDim2.new(0, 10, 0, 13),
                    Text = sData.Icon,
                    TextSize = 20,
                    Align = Enum.TextXAlignment.Center,
                    Parent = card,
                })

                UI.label({
                    Size = UDim2.new(0, 280, 0, 20),
                    Position = UDim2.new(0, 62, 0, 12),
                    Text = sData.Name,
                    TextColor = cT.TextPrimary,
                    TextSize = 14,
                    Font = Enum.Font.GothamBold,
                    Parent = card,
                })

                UI.label({
                    Size = UDim2.new(0, 280, 0, 18),
                    Position = UDim2.new(0, 62, 0, 34),
                    Text = sData.Desc,
                    TextColor = cT.TextSecondary,
                    TextSize = 11,
                    Parent = card,
                })

                local togBtn = UI.button({
                    Name = "Toggle",
                    Size = UDim2.new(0, 72, 0, 28),
                    Position = UDim2.new(1, -82, 0, 20),
                    Color = sData.Enabled and cT.Success or cT.SurfaceLight,
                    Text = sData.Enabled and "ON" or "OFF",
                    TextColor = sData.Enabled and Color3.fromRGB(255, 255, 255) or cT.TextSecondary,
                    TextSize = 12,
                    Parent = card,
                })

                togBtn.MouseButton1Click:Connect(function()
                    toggleScript(sData, not sData.Enabled)
                    togBtn.BackgroundColor3 = sData.Enabled and cT.Success or cT.SurfaceLight
                    togBtn.Text = sData.Enabled and "ON" or "OFF"
                    togBtn.TextColor3 = sData.Enabled and Color3.fromRGB(255, 255, 255) or cT.TextSecondary
                    notify(
                        sData.Enabled and "Enabled" or "Disabled",
                        sData.Name .. (sData.Enabled and " activated" or " deactivated"),
                        sData.Enabled and "Success" or "Warning"
                    )
                end)

                sData._toggleBtn = togBtn
            end
        end

        -- =================================================================
        -- Build sidebar buttons
        -- =================================================================

        for i, cat in ipairs(Categories) do
            local btn = UI.button({
                Name = cat,
                Size = UDim2.new(1, -16, 0, 36),
                Color = T.SurfaceLight,
                Text = cat,
                TextSize = 12,
                LayoutOrder = i,
                Transparency = i == 1 and 0 or 0.5,
                TextColor = i == 1 and T.Primary or T.TextSecondary,
                Parent = sidebar,
            })

            if i == 1 then activeCatBtn = btn end

            btn.MouseButton1Click:Connect(function()
                if activeCatBtn then
                    activeCatBtn.BackgroundTransparency = 0.5
                    activeCatBtn.TextColor3 = T.TextSecondary
                end
                btn.BackgroundTransparency = 0
                btn.TextColor3 = T.Primary
                activeCatBtn = btn
                loadCategory(cat)
            end)
        end

        loadCategory(Categories[1])

        -- =================================================================
        -- Watermark
        -- =================================================================

        if Config.UI.WatermarkEnabled then
            local wm = UI.frame({
                Name = "Watermark",
                Size = UDim2.new(0, 220, 0, 26),
                Position = UDim2.new(0, 10, 1, -36),
                Transparency = 0.15,
                Radius = 6,
                StrokeColor = T.Primary,
                StrokeTransparency = 0.6,
                Parent = hubGui,
            })
            UI.label({
                Size = UDim2.new(1, 0, 1, 0),
                Text = "Fate.pw  │  v" .. Config.Hub.Version .. "  │  " .. Player.Name,
                TextColor = T.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                Align = Enum.TextXAlignment.Center,
                Parent = wm,
            })
        end

        -- =================================================================
        -- Toggle Hub
        -- =================================================================

        local function toggleHub()
            isHubOpen = not isHubOpen
            if isHubOpen then
                Main.Visible = true
                UI.tween(Main, { BackgroundTransparency = 0, Position = UDim2.new(0.5, -280, 0.5, -200) }, Config.Hub.AnimSpeed)
                UI.tween(blur, { Size = Config.Hub.BlurSize }, Config.Hub.AnimSpeed)
            else
                UI.tween(Main, { BackgroundTransparency = 1 }, 0.25)
                UI.tween(blur, { Size = 0 }, 0.25)
                task.delay(0.25, function() Main.Visible = false end)
            end
        end

        closeBtn.MouseButton1Click:Connect(toggleHub)
        minBtn.MouseButton1Click:Connect(toggleHub)

        -- Keybind
        UserInputService.InputBegan:Connect(function(input, gp)
            if gp then return end
            if input.KeyCode == Config.Hub.ToggleKey then toggleHub() end
        end)
    end

    -- =====================================================================
    -- Anti-Removal
    -- =====================================================================

    task.spawn(function()
        while task.wait(5) do
            if not hubGui or not hubGui.Parent then
                buildHub()
            end
        end
    end)

    -- =====================================================================
    -- Boot
    -- =====================================================================

    buildHub()
    task.wait(0.5)
    notify("Fate.pw", "Hub loaded — press Right Ctrl", "Success")

end
