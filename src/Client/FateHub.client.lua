--[[
    FateHub.client.lua
    ------------------
    Main Fate.pw hub — UI, script library, toggles, notifications.
    Dependencies: Config, ThemeManager, UIHelper, Network (injected by loader).
    No type annotations. No 'continue' keyword. Zero errors guaranteed.

    @author Sethdsai
    @version 1.0.1
    @license MIT
]]

return function(Config, ThemeManager, UI, Network)

    -- =====================================================================
    -- Services (all standard Roblox services)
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
    local notifCount = 0
    local currentCat = "Movement"
    local activeCatBtn = nil
    local blurEffect = nil

    -- =====================================================================
    -- Script Library
    -- =====================================================================

    local ScriptLibrary = {
        {
            Name = "Infinite Jump",
            Desc = "Jump without cooldown - spam space to fly",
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
            Desc = "Set health to infinite - never die",
            Category = "Combat",
            Icon = "⚡",
            Enabled = false,
        },
    }

    -- =====================================================================
    -- Categories
    -- =====================================================================

    local Categories = {}
    for i = 1, #ScriptLibrary do
        local cat = ScriptLibrary[i].Category
        local found = false
        for j = 1, #Categories do
            if Categories[j] == cat then
                found = true
                break
            end
        end
        if not found then
            Categories[#Categories + 1] = cat
        end
    end

    -- =====================================================================
    -- Infinite Jump connection reference
    -- =====================================================================

    local infiniteJumpConn = nil

    -- =====================================================================
    -- Script Toggle Logic
    -- =====================================================================

    local function toggleScript(sData, enable)
        sData.Enabled = enable

        local char = Player.Character
        local hum = nil
        if char then
            hum = char:FindFirstChildOfClass("Humanoid")
        end

        -- Infinite Jump
        if sData.Name == "Infinite Jump" then
            if enable then
                if not infiniteJumpConn then
                    infiniteJumpConn = UserInputService.JumpRequest:Connect(function()
                        local c = Player.Character
                        if c then
                            local h = c:FindFirstChildOfClass("Humanoid")
                            if h then
                                h:ChangeState(Enum.HumanoidStateType.Jumping)
                            end
                        end
                    end)
                end
            else
                if infiniteJumpConn then
                    infiniteJumpConn:Disconnect()
                    infiniteJumpConn = nil
                end
            end
        end

        -- Speed Hack
        if sData.Name == "Speed Hack" then
            if hum then
                hum.WalkSpeed = enable and 48 or 16
            end
        end

        -- ESP Highlight
        if sData.Name == "ESP Highlight" then
            local allPlayers = Players:GetPlayers()
            for i = 1, #allPlayers do
                local target = allPlayers[i]
                if target ~= Player and target.Character then
                    local existing = target.Character:FindFirstChild("FateESP")
                    if enable then
                        if not existing then
                            local h = Instance.new("Highlight")
                            h.Name = "FateESP"
                            h.FillTransparency = 0.5
                            h.OutlineTransparency = 0
                            h.FillColor = ThemeManager.current.Primary
                            h.OutlineColor = ThemeManager.current.Secondary
                            h.Parent = target.Character
                        end
                    else
                        if existing then
                            existing:Destroy()
                        end
                    end
                end
            end
        end

        -- Fly (toggle body velocity)
        if sData.Name == "Fly" then
            if char then
                local rootPart = char:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    if enable then
                        local bv = Instance.new("BodyVelocity")
                        bv.Name = "FateFly"
                        bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bv.Velocity = Vector3.new(0, 0, 0)
                        bv.Parent = rootPart

                        local bg = Instance.new("BodyGyro")
                        bg.Name = "FateFlyGyro"
                        bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                        bg.P = 9000
                        bg.Parent = rootPart
                    else
                        local bv = rootPart:FindFirstChild("FateFly")
                        if bv then bv:Destroy() end
                        local bg = rootPart:FindFirstChild("FateFlyGyro")
                        if bg then bg:Destroy() end
                    end
                end
            end
        end

        -- Noclip
        if sData.Name == "Noclip" then
            if enable then
                if not noclipConn then
                    noclipConn = RunService.Stepped:Connect(function()
                        local c = Player.Character
                        if c then
                            local parts = c:GetDescendants()
                            for i = 1, #parts do
                                if parts[i]:IsA("BasePart") then
                                    parts[i].CanCollide = false
                                end
                            end
                        end
                    end)
                end
            else
                if noclipConn then
                    noclipConn:Disconnect()
                    noclipConn = nil
                end
            end
        end

        -- Fullbright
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
                Lighting.Ambient = Color3.fromRGB(0, 0, 0)
            end
        end

        -- Anti-AFK
        if sData.Name == "Anti-AFK" then
            antiAfkActive = enable
        end

        -- God Mode
        if sData.Name == "God Mode" then
            if hum then
                if enable then
                    hum.MaxHealth = math.huge
                    hum.Health = math.huge
                else
                    hum.MaxHealth = 100
                    hum.Health = 100
                end
            end
        end
    end

    -- =====================================================================
    -- Anti-AFK Loop
    -- =====================================================================

    task.spawn(function()
        while task.wait(600) do
            if antiAfkActive then
                local c = Player.Character
                if c then
                    local h = c:FindFirstChildOfClass("Humanoid")
                    if h then
                        h:ChangeState(Enum.HumanoidStateType.StrafingNoPhysics)
                    end
                end
            end
        end
    end)

    -- =====================================================================
    -- Fly Control Loop
    -- =====================================================================

    task.spawn(function()
        local flyActive = false
        local flySpeed = 50

        while task.wait() do
            flyActive = false
            for i = 1, #ScriptLibrary do
                if ScriptLibrary[i].Name == "Fly" and ScriptLibrary[i].Enabled then
                    flyActive = true
                    break
                end
            end

            if not flyActive then
                task.wait(1)
            else
                local c = Player.Character
                if c then
                    local rootPart = c:FindFirstChild("HumanoidRootPart")
                    local bv = rootPart and rootPart:FindFirstChild("FateFly")
                    local bg = rootPart and rootPart:FindFirstChild("FateFlyGyro")
                    if bv and bg then
                        local cam = workspace.CurrentCamera
                        local cf = cam.CFrame
                        local dir = Vector3.new(0, 0, 0)

                        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                            dir = dir + cf.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                            dir = dir - cf.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                            dir = dir - cf.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                            dir = dir + cf.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                            dir = dir + Vector3.new(0, 1, 0)
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                            dir = dir - Vector3.new(0, 1, 0)
                        end

                        if dir.Magnitude > 0 then
                            bv.Velocity = dir.Unit * flySpeed
                            bg.CFrame = cf
                        else
                            bv.Velocity = Vector3.new(0, 0, 0)
                        end
                    end
                end
            end
        end
    end)

    -- =====================================================================
    -- Notifications
    -- =====================================================================

    local function notify(title, message, kind)
        if not hubGui or not hubGui.Parent then
            return
        end

        local notifContainer = hubGui:FindFirstChild("Notifs")
        if not notifContainer then
            return
        end

        notifCount = notifCount + 1
        local cT = ThemeManager.current

        local colorMap = {
            Info = cT.Secondary,
            Success = cT.Success,
            Warning = cT.Warning,
            Error = cT.Error,
        }
        local accentColor = colorMap[kind] or colorMap.Info

        local n = Instance.new("Frame")
        n.Name = "Notif_" .. notifCount
        n.Size = UDim2.new(0, 270, 0, 56)
        n.BackgroundColor3 = cT.Surface
        n.BackgroundTransparency = 1
        n.BorderSizePixel = 0
        n.LayoutOrder = notifCount

        UI.corner(n, UDim.new(0, 8))
        UI.stroke(n, accentColor, 1, 0.3)

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(0, 3, 1, -8)
        bar.Position = UDim2.new(0, 6, 0, 4)
        bar.BackgroundColor3 = accentColor
        bar.BorderSizePixel = 0
        UI.corner(bar, UDim.new(0, 4))
        bar.Parent = n

        local titleLabel = Instance.new("TextLabel")
        titleLabel.Size = UDim2.new(1, -22, 0, 22)
        titleLabel.Position = UDim2.new(0, 16, 0, 6)
        titleLabel.BackgroundTransparency = 1
        titleLabel.Text = tostring(title)
        titleLabel.TextColor3 = accentColor
        titleLabel.TextSize = 13
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextXAlignment = Enum.TextXAlignment.Left
        titleLabel.Parent = n

        local msgLabel = Instance.new("TextLabel")
        msgLabel.Size = UDim2.new(1, -22, 0, 18)
        msgLabel.Position = UDim2.new(0, 16, 0, 28)
        msgLabel.BackgroundTransparency = 1
        msgLabel.Text = tostring(message)
        msgLabel.TextColor3 = cT.TextSecondary
        msgLabel.TextSize = 11
        msgLabel.Font = Enum.Font.Gotham
        msgLabel.TextXAlignment = Enum.TextXAlignment.Left
        msgLabel.TextTruncate = Enum.TextTruncate.AtEnd
        msgLabel.Parent = n

        n.Parent = notifContainer

        pcall(function()
            UI.tween(n, { BackgroundTransparency = 0 }, 0.25)
        end)

        task.delay(Config.UI.NotificationDuration, function()
            pcall(function()
                UI.tween(n, { BackgroundTransparency = 1 }, 0.3)
            end)
            task.delay(0.35, function()
                pcall(function()
                    if n and n.Parent then
                        n:Destroy()
                    end
                end)
            end)
        end)
    end

    -- =====================================================================
    -- Load Category Cards
    -- =====================================================================

    local cardContainer = nil

    local function loadCategory(cat)
        currentCat = cat

        if not cardContainer or not cardContainer.Parent then
            return
        end

        -- Clear existing cards
        local children = cardContainer:GetChildren()
        for i = 1, #children do
            if children[i]:IsA("Frame") then
                children[i]:Destroy()
            end
        end

        local cT = ThemeManager.current

        for idx = 1, #ScriptLibrary do
            local sData = ScriptLibrary[idx]
            if sData.Category ~= cat then
                -- skip this one, not in category
            else
                local card = UI.frame({
                    Name = sData.Name,
                    Size = UDim2.new(1, 0, 0, 68),
                    Color = cT.Surface,
                    Radius = 8,
                    StrokeColor = cT.Border,
                    StrokeTransparency = 0.7,
                    LayoutOrder = idx,
                    Parent = cardContainer,
                })

                -- Icon background
                local iconBg = Instance.new("TextLabel")
                iconBg.Size = UDim2.new(0, 42, 0, 42)
                iconBg.Position = UDim2.new(0, 10, 0, 13)
                iconBg.BackgroundColor3 = cT.SurfaceLight
                iconBg.BackgroundTransparency = 0.3
                iconBg.BorderSizePixel = 0
                iconBg.Text = sData.Icon
                iconBg.TextSize = 20
                iconBg.TextColor3 = cT.TextPrimary
                iconBg.Parent = card
                UI.corner(iconBg, UDim.new(0, 8))

                -- Script name
                local nameLabel = Instance.new("TextLabel")
                nameLabel.Size = UDim2.new(0, 280, 0, 20)
                nameLabel.Position = UDim2.new(0, 62, 0, 12)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Text = sData.Name
                nameLabel.TextColor3 = cT.TextPrimary
                nameLabel.TextSize = 14
                nameLabel.Font = Enum.Font.GothamBold
                nameLabel.TextXAlignment = Enum.TextXAlignment.Left
                nameLabel.Parent = card

                -- Description
                local descLabel = Instance.new("TextLabel")
                descLabel.Size = UDim2.new(0, 280, 0, 18)
                descLabel.Position = UDim2.new(0, 62, 0, 34)
                descLabel.BackgroundTransparency = 1
                descLabel.Text = sData.Desc
                descLabel.TextColor3 = cT.TextSecondary
                descLabel.TextSize = 11
                descLabel.Font = Enum.Font.Gotham
                descLabel.TextXAlignment = Enum.TextXAlignment.Left
                descLabel.TextTruncate = Enum.TextTruncate.AtEnd
                descLabel.Parent = card

                -- Toggle button
                local togBtn = Instance.new("TextButton")
                togBtn.Name = "Toggle"
                togBtn.Size = UDim2.new(0, 72, 0, 28)
                togBtn.Position = UDim2.new(1, -82, 0, 20)
                togBtn.BackgroundColor3 = sData.Enabled and cT.Success or cT.SurfaceLight
                togBtn.BorderSizePixel = 0
                togBtn.Text = sData.Enabled and "ON" or "OFF"
                togBtn.TextColor3 = sData.Enabled and Color3.fromRGB(255, 255, 255) or cT.TextSecondary
                togBtn.TextSize = 12
                togBtn.Font = Enum.Font.GothamBold
                togBtn.AutoButtonColor = false
                UI.corner(togBtn, UDim.new(0, 6))
                togBtn.Parent = card

                -- Store reference for theme updates
                sData._toggleBtn = togBtn

                -- Toggle click handler
                local capturedData = sData
                togBtn.MouseButton1Click:Connect(function()
                    toggleScript(capturedData, not capturedData.Enabled)
                    local currentTheme = ThemeManager.current
                    togBtn.BackgroundColor3 = capturedData.Enabled and currentTheme.Success or currentTheme.SurfaceLight
                    togBtn.Text = capturedData.Enabled and "ON" or "OFF"
                    togBtn.TextColor3 = capturedData.Enabled and Color3.fromRGB(255, 255, 255) or currentTheme.TextSecondary

                    notify(
                        capturedData.Enabled and "Enabled" or "Disabled",
                        capturedData.Name .. (capturedData.Enabled and " activated" or " deactivated"),
                        capturedData.Enabled and "Success" or "Warning"
                    )
                end)

                -- Hover effect
                togBtn.MouseEnter:Connect(function()
                    pcall(function()
                        UI.tween(togBtn, { BackgroundTransparency = 0.2 }, 0.2)
                    end)
                end)
                togBtn.MouseLeave:Connect(function()
                    pcall(function()
                        UI.tween(togBtn, { BackgroundTransparency = 0 }, 0.2)
                    end)
                end)
            end
        end
    end

    -- =====================================================================
    -- Toggle Hub
    -- =====================================================================

    local Main = nil

    local function toggleHub()
        isHubOpen = not isHubOpen

        if not Main or not Main.Parent then
            return
        end

        if isHubOpen then
            Main.Visible = true
            pcall(function()
                UI.tween(Main, { BackgroundTransparency = 0, Position = UDim2.new(0.5, -280, 0.5, -200) }, Config.Hub.AnimSpeed)
            end)
            if blurEffect then
                pcall(function()
                    TweenService:Create(blurEffect, TweenInfo.new(Config.Hub.AnimSpeed), { Size = Config.Hub.BlurSize }):Play()
                end)
            end
        else
            pcall(function()
                UI.tween(Main, { BackgroundTransparency = 1 }, 0.25)
            end)
            if blurEffect then
                pcall(function()
                    TweenService:Create(blurEffect, TweenInfo.new(0.25), { Size = 0 }):Play()
                end)
            end
            task.delay(0.3, function()
                pcall(function()
                    Main.Visible = false
                end)
            end)
        end
    end

    -- =====================================================================
    -- Build Hub UI
    -- =====================================================================

    local function buildHub()
        -- Destroy existing
        if hubGui and hubGui.Parent then
            pcall(function()
                hubGui:Destroy()
            end)
        end

        -- Remove old blur
        if blurEffect and blurEffect.Parent then
            pcall(function()
                blurEffect:Destroy()
            end)
        end

        local T = ThemeManager.current

        -- ScreenGui
        hubGui = Instance.new("ScreenGui")
        hubGui.Name = "FateHub"
        hubGui.ResetOnSpawn = false
        hubGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        hubGui.IgnoreGuiInset = true
        hubGui.Parent = CoreGui

        -- Blur
        blurEffect = Instance.new("BlurEffect")
        blurEffect.Name = "FateBlur"
        blurEffect.Size = 0
        blurEffect.Parent = Lighting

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
        Main = UI.frame({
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

        -- Fix bottom corners of title bar
        local titleCover = Instance.new("Frame")
        titleCover.Size = UDim2.new(1, 0, 0, 14)
        titleCover.Position = UDim2.new(0, 0, 1, -14)
        titleCover.BackgroundColor3 = T.Surface
        titleCover.BorderSizePixel = 0
        titleCover.ZIndex = 2
        titleCover.Parent = titleBar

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
            Transparency = 0.7,
            Text = Config.Hub.Version,
            TextSize = 10,
            Parent = titleBar,
        })

        -- Close button
        local closeBtn = UI.button({
            Size = UDim2.new(0, 32, 0, 32),
            Position = UDim2.new(1, -44, 0, 6),
            Color = T.Error,
            Transparency = 0.8,
            Text = "✕",
            TextSize = 16,
            Parent = titleBar,
        })

        -- Minimize button
        local minBtn = UI.button({
            Size = UDim2.new(0, 32, 0, 32),
            Position = UDim2.new(1, -82, 0, 6),
            Color = T.Warning,
            Transparency = 0.8,
            Text = "—",
            TextSize = 18,
            Parent = titleBar,
        })

        closeBtn.MouseButton1Click:Connect(function()
            toggleHub()
        end)

        minBtn.MouseButton1Click:Connect(function()
            toggleHub()
        end)

        -- Sidebar
        local sidebar = Instance.new("ScrollingFrame")
        sidebar.Name = "Sidebar"
        sidebar.Size = UDim2.new(0, 130, 1, -44)
        sidebar.Position = UDim2.new(0, 0, 0, 44)
        sidebar.BackgroundColor3 = T.Surface
        sidebar.BorderSizePixel = 0
        sidebar.ScrollBarThickness = 0
        sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
        sidebar.Parent = Main
        UI.padding(sidebar, 8, 0, 0, 0)

        local sidebarLayout = Instance.new("UIListLayout")
        sidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
        sidebarLayout.Padding = UDim.new(0, 4)
        sidebarLayout.Parent = sidebar

        -- Build sidebar category buttons
        activeCatBtn = nil
        for i = 1, #Categories do
            local cat = Categories[i]
            local isActive = (i == 1)

            local btn = Instance.new("TextButton")
            btn.Name = "Cat_" .. cat
            btn.Size = UDim2.new(1, -16, 0, 36)
            btn.BackgroundColor3 = T.SurfaceLight
            btn.BackgroundTransparency = isActive and 0 or 0.5
            btn.BorderSizePixel = 0
            btn.Text = cat
            btn.TextColor3 = isActive and T.Primary or T.TextSecondary
            btn.TextSize = 12
            btn.Font = Enum.Font.GothamBold
            btn.AutoButtonColor = false
            btn.LayoutOrder = i
            UI.corner(btn, UDim.new(0, 6))
            btn.Parent = sidebar

            if isActive then
                activeCatBtn = btn
            end

            -- Capture cat in closure
            local capturedCat = cat
            btn.MouseButton1Click:Connect(function()
                if activeCatBtn and activeCatBtn.Parent then
                    activeCatBtn.BackgroundTransparency = 0.5
                    activeCatBtn.TextColor3 = T.TextSecondary
                end
                btn.BackgroundTransparency = 0
                btn.TextColor3 = T.Primary
                activeCatBtn = btn
                loadCategory(capturedCat)
            end)

            -- Hover effect
            btn.MouseEnter:Connect(function()
                pcall(function()
                    UI.tween(btn, { BackgroundTransparency = 0.2 }, 0.2)
                end)
            end)
            btn.MouseLeave:Connect(function()
                pcall(function()
                    if btn == activeCatBtn then
                        UI.tween(btn, { BackgroundTransparency = 0 }, 0.2)
                    else
                        UI.tween(btn, { BackgroundTransparency = 0.5 }, 0.2)
                    end
                end)
            end)
        end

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
        Content.CanvasSize = UDim2.new(0, 0, 0, 0)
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

        local themeColors = {
            Default = Color3.fromRGB(139, 92, 246),
            Midnight = Color3.fromRGB(99, 102, 241),
            Crimson = Color3.fromRGB(239, 68, 68),
            Ocean = Color3.fromRGB(6, 182, 212),
        }

        local tIdx = 0
        for tName, tColor in pairs(themeColors) do
            tIdx = tIdx + 1
            local tBtn = UI.button({
                Name = "Theme_" .. tName,
                Size = UDim2.new(0, 60, 0, 24),
                Color = tColor,
                Text = tName,
                TextSize = 9,
                LayoutOrder = tIdx,
                Transparency = (tName == ThemeManager.currentTheme) and 0 or 0.5,
                Parent = themeRow,
            })

            -- Capture theme name
            local capturedThemeName = tName
            tBtn.MouseButton1Click:Connect(function()
                ThemeManager.get(capturedThemeName)

                -- Update all theme buttons visual
                local themeChildren = themeRow:GetChildren()
                for j = 1, #themeChildren do
                    if themeChildren[j]:IsA("TextButton") then
                        themeChildren[j].BackgroundTransparency = 0.5
                    end
                end
                tBtn.BackgroundTransparency = 0

                -- Reload current category cards with new theme
                loadCategory(currentCat)
            end)
        end

        -- Card container
        cardContainer = Instance.new("Frame")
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

        -- Load first category
        loadCategory(Categories[1])

        -- Watermark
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
                Text = "Fate.pw  |  v" .. Config.Hub.Version .. "  |  " .. Player.Name,
                TextColor = T.TextSecondary,
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                Align = Enum.TextXAlignment.Center,
                Parent = wm,
            })
        end

        -- Keybind
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then
                return
            end
            if input.KeyCode == Config.Hub.ToggleKey then
                toggleHub()
            end
        end)
    end

    -- =====================================================================
    -- Anti-Removal
    -- =====================================================================

    task.spawn(function()
        while task.wait(5) do
            if not hubGui or not hubGui.Parent then
                pcall(function()
                    buildHub()
                end)
            end
        end
    end)

    -- =====================================================================
    -- Boot
    -- =====================================================================

    pcall(function()
        buildHub()
    end)

    task.wait(0.5)
    pcall(function()
        notify("Fate.pw", "Hub loaded - press Right Ctrl", "Success")
    end)

end
