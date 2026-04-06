--[[
    UIHelper.lua
    ------------
    Reusable UI component factory for the Fate.pw hub.
    Creates styled buttons, toggles, labels, search bars, and cards.
    Dependency: ThemeManager (injected by loader)

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

return function(ThemeManager)
    local TweenService = game:GetService("TweenService")
    local ANIM_SPEED = 0.25

    local UI = {}

    -- shorthand
    local function T() return ThemeManager.current end

    -- =====================================================================
    -- Primitives
    -- =====================================================================

    function UI.corner(parent, rad)
        local c = Instance.new("UICorner")
        c.CornerRadius = rad or UDim.new(0, 8)
        c.Parent = parent
        return c
    end

    function UI.stroke(parent, color, thickness, transparency)
        local s = Instance.new("UIStroke")
        s.Color = color or T().Border
        s.Thickness = thickness or 1
        s.Transparency = transparency or 0.5
        s.Parent = parent
        return s
    end

    function UI.padding(parent, t, r, b, l)
        local p = Instance.new("UIPadding")
        p.PaddingTop = UDim.new(0, t or 0)
        p.PaddingRight = UDim.new(0, r or 0)
        p.PaddingBottom = UDim.new(0, b or 0)
        p.PaddingLeft = UDim.new(0, l or 0)
        p.Parent = parent
        return p
    end

    function UI.tween(obj, props, dur)
        return TweenService:Create(obj, TweenInfo.new(dur or ANIM_SPEED, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
    end

    -- =====================================================================
    -- Components
    -- =====================================================================

    function UI.frame(props)
        local f = Instance.new("Frame")
        f.BackgroundColor3 = props.Color or T().Surface
        f.BorderSizePixel = 0
        f.Size = props.Size or UDim2.new(1, 0, 0, 40)
        f.Position = props.Position or UDim2.new(0, 0, 0, 0)
        f.BackgroundTransparency = props.Transparency or 0
        f.Name = props.Name or "Frame"
        if props.Radius then UI.corner(f, typeof(props.Radius) == "UDim" and props.Radius or UDim.new(0, props.Radius)) end
        if props.StrokeColor then UI.stroke(f, props.StrokeColor, props.StrokeThickness, props.StrokeTransparency) end
        if props.Parent then f.Parent = props.Parent end
        return f
    end

    function UI.button(props)
        local btn = Instance.new("TextButton")
        btn.Size = props.Size or UDim2.new(0, 100, 0, 32)
        btn.Position = props.Position or UDim2.new(0, 0, 0, 0)
        btn.BackgroundColor3 = props.Color or T().SurfaceLight
        btn.BorderSizePixel = 0
        btn.Text = props.Text or "Button"
        btn.TextColor3 = props.TextColor or T().TextPrimary
        btn.TextSize = props.TextSize or 13
        btn.Font = props.Font or Enum.Font.GothamBold
        btn.Name = props.Name or "Button"
        btn.AutoButtonColor = false
        UI.corner(btn, UDim.new(0, 6))
        if props.Parent then btn.Parent = props.Parent end

        btn.MouseEnter:Connect(function() UI.tween(btn, { BackgroundTransparency = 0.2 }, 0.2) end)
        btn.MouseLeave:Connect(function() UI.tween(btn, { BackgroundTransparency = 0 }, 0.2) end)
        if props.OnClick then btn.MouseButton1Click:Connect(props.OnClick) end
        return btn
    end

    function UI.toggle(props)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(0, 48, 0, 26)
        container.Position = props.Position or UDim2.new(1, -58, 0.5, -13)
        container.BackgroundColor3 = props.On and T().Success or T().SurfaceLight
        container.BorderSizePixel = 0
        container.Name = props.Name or "Toggle"
        UI.corner(container, UDim.new(1, 0))

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 20, 0, 20)
        knob.Position = props.On and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        UI.corner(knob, UDim.new(1, 0))
        knob.Parent = container

        if props.Parent then container.Parent = props.Parent end

        local isOn = props.On or false
        local click = Instance.new("TextButton")
        click.Size = UDim2.new(1, 0, 1, 0)
        click.BackgroundTransparency = 1
        click.Text = ""
        click.Parent = container

        click.MouseButton1Click:Connect(function()
            isOn = not isOn
            TweenService:Create(container, TweenInfo.new(ANIM_SPEED), { BackgroundColor3 = isOn and T().Success or T().SurfaceLight }):Play()
            TweenService:Create(knob, TweenInfo.new(ANIM_SPEED), { Position = isOn and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 3, 0.5, -10) }):Play()
            if props.OnToggle then props.OnToggle(isOn) end
        end)

        return container
    end

    function UI.label(props)
        local lbl = Instance.new("TextLabel")
        lbl.Size = props.Size or UDim2.new(1, 0, 0, 20)
        lbl.Position = props.Position or UDim2.new(0, 0, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = props.Text or ""
        lbl.TextColor3 = props.TextColor or T().TextPrimary
        lbl.TextSize = props.TextSize or 14
        lbl.Font = props.Font or Enum.Font.Gotham
        lbl.TextXAlignment = props.Align or Enum.TextXAlignment.Left
        lbl.Name = props.Name or "Label"
        lbl.TextTruncate = Enum.TextTruncate.AtEnd
        if props.Parent then lbl.Parent = props.Parent end
        return lbl
    end

    function UI.searchBar(props)
        local frame = UI.frame({
            Name = "SearchBar",
            Size = props.Size or UDim2.new(1, -20, 0, 36),
            Position = props.Position or UDim2.new(0, 10, 0, 0),
            Radius = 8,
            StrokeColor = T().Border,
            Parent = props.Parent,
        })

        UI.label({
            Size = UDim2.new(0, 36, 0, 36),
            Position = UDim2.new(0, 0, 0, 0),
            Text = "🔍",
            TextSize = 16,
            Align = Enum.TextXAlignment.Center,
            Parent = frame,
        })

        local input = Instance.new("TextBox")
        input.Size = UDim2.new(1, -46, 1, 0)
        input.Position = UDim2.new(0, 36, 0, 0)
        input.BackgroundTransparency = 1
        input.Text = ""
        input.PlaceholderText = props.Placeholder or "Search scripts..."
        input.PlaceholderColor3 = T().TextSecondary
        input.TextColor3 = T().TextPrimary
        input.TextSize = 13
        input.Font = Enum.Font.Gotham
        input.TextXAlignment = Enum.TextXAlignment.Left
        input.ClearTextOnFocus = false
        input.Name = "Input"
        input.Parent = frame

        if props.OnSearch then
            input:GetPropertyChangedSignal("Text"):Connect(function()
                props.OnSearch(input.Text)
            end)
        end

        return input
    end

    return UI
end
