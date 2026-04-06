--[[
    UIHelper.lua
    ------------
    Reusable UI component factory for the Fate.pw hub.
    Creates styled buttons, cards, toggles, and other elements.

    @author Sethdsai
    @version 1.0.0
    @license MIT
]]

local TweenService = game:GetService("TweenService")
local ThemeManager = require(script.Parent.Parent.Shared.Theme)

local UIHelper = {}

local ANIM_SPEED = 0.25

-- =========================================================================
-- Theme Shortcut
-- =========================================================================

local function getTheme()
    return ThemeManager.getTheme()
end

-- =========================================================================
-- Create Rounded Frame
-- =========================================================================

function UIHelper.createFrame(props: {[string]: any}): Frame
    local frame = Instance.new("Frame")
    frame.BackgroundColor3 = props.BackgroundColor3 or getTheme().Surface
    frame.BorderSizePixel = 0
    frame.Size = props.Size or UDim2.new(1, 0, 0, 40)
    frame.Position = props.Position or UDim2.new(0, 0, 0, 0)
    frame.BackgroundTransparency = props.BackgroundTransparency or 0
    frame.Name = props.Name or "Frame"

    if props.CornerRadius then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = typeof(props.CornerRadius) == "UDim" and props.CornerRadius or UDim.new(0, props.CornerRadius)
        corner.Parent = frame
    end

    if props.BorderColor3 then
        local stroke = Instance.new("UIStroke")
        stroke.Color = props.BorderColor3
        stroke.Thickness = props.BorderThickness or 1
        stroke.Transparency = props.BorderTransparency or 0.5
        stroke.Parent = frame
    end

    if props.Parent then
        frame.Parent = props.Parent
    end

    return frame
end

-- =========================================================================
-- Create Styled Button
-- =========================================================================

function UIHelper.createButton(props: {[string]: any}): TextButton
    local btn = Instance.new("TextButton")
    btn.Size = props.Size or UDim2.new(0, 100, 0, 32)
    btn.Position = props.Position or UDim2.new(0, 0, 0, 0)
    btn.BackgroundColor3 = props.BackgroundColor3 or getTheme().SurfaceLight
    btn.BorderSizePixel = 0
    btn.Text = props.Text or "Button"
    btn.TextColor3 = props.TextColor3 or getTheme().TextPrimary
    btn.TextSize = props.TextSize or 13
    btn.Font = props.Font or Enum.Font.GothamBold
    btn.Name = props.Name or "Button"
    btn.AutoButtonColor = false

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    if props.Parent then
        btn.Parent = props.Parent
    end

    -- Hover effect
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(ANIM_SPEED), {
            BackgroundTransparency = 0.2,
        }):Play()
    end)

    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(ANIM_SPEED), {
            BackgroundTransparency = 0,
        }):Play()
    end)

    if props.OnClick then
        btn.MouseButton1Click:Connect(props.OnClick)
    end

    return btn
end

-- =========================================================================
-- Create Toggle Switch
-- =========================================================================

function UIHelper.createToggle(props: {[string]: any}): Frame
    local container = Instance.new("Frame")
    container.Size = UDim2.new(0, 48, 0, 26)
    container.Position = props.Position or UDim2.new(1, -58, 0.5, -13)
    container.BackgroundColor3 = props.Enabled and getTheme().Success or getTheme().SurfaceLight
    container.BorderSizePixel = 0
    container.Name = props.Name or "Toggle"

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = container

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 20, 0, 20)
    knob.Position = props.Enabled and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    knob.Parent = container

    if props.Parent then
        container.Parent = props.Parent
    end

    local isOn = props.Enabled or false

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = container

    btn.MouseButton1Click:Connect(function()
        isOn = not isOn
        TweenService:Create(container, TweenInfo.new(ANIM_SPEED), {
            BackgroundColor3 = isOn and getTheme().Success or getTheme().SurfaceLight,
        }):Play()
        TweenService:Create(knob, TweenInfo.new(ANIM_SPEED), {
            Position = isOn and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 3, 0.5, -10),
        }):Play()

        if props.OnToggle then
            props.OnToggle(isOn)
        end
    end)

    return container, function() return isOn end
end

-- =========================================================================
-- Create Label
-- =========================================================================

function UIHelper.createLabel(props: {[string]: any}): TextLabel
    local label = Instance.new("TextLabel")
    label.Size = props.Size or UDim2.new(1, 0, 0, 20)
    label.Position = props.Position or UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = props.Text or ""
    label.TextColor3 = props.TextColor3 or getTheme().TextPrimary
    label.TextSize = props.TextSize or 14
    label.Font = props.Font or Enum.Font.Gotham
    label.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    label.Name = props.Name or "Label"
    label.TextTruncate = Enum.TextTruncate.AtEnd

    if props.Parent then
        label.Parent = props.Parent
    end

    return label
end

-- =========================================================================
-- Create Search Bar
-- =========================================================================

function UIHelper.createSearchBar(props: {[string]: any}): TextBox
    local frame = UIHelper.createFrame({
        Name = "SearchBar",
        Size = props.Size or UDim2.new(1, -20, 0, 36),
        Position = props.Position or UDim2.new(0, 10, 0, 0),
        BackgroundColor3 = getTheme().Surface,
        CornerRadius = 8,
        BorderColor3 = getTheme().Border,
        Parent = props.Parent,
    })

    local searchIcon = UIHelper.createLabel({
        Name = "SearchIcon",
        Size = UDim2.new(0, 36, 0, 36),
        Position = UDim2.new(0, 0, 0, 0),
        Text = "🔍",
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = frame,
    })

    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -46, 1, 0)
    input.Position = UDim2.new(0, 36, 0, 0)
    input.BackgroundTransparency = 1
    input.Text = props.Placeholder or "Search scripts..."
    input.PlaceholderText = props.Placeholder or "Search scripts..."
    input.PlaceholderColor3 = getTheme().TextSecondary
    input.TextColor3 = getTheme().TextPrimary
    input.TextSize = 13
    input.Font = Enum.Font.Gotham
    input.TextXAlignment = Enum.TextXAlignment.Left
    input.ClearTextOnFocus = false
    input.Name = "Input"

    if props.OnSearch then
        input:GetPropertyChangedSignal("Text"):Connect(function()
            props.OnSearch(input.Text)
        end)
    end

    input.Parent = frame
    return input
end

return UIHelper
