--[[
    PhongUI Aurora Crystal v1.25
    UI-only library for Roblox Studio experiences you own or are authorized to develop.
    v1.25: Adds four-corner interactive resizing with viewport-aware size limits.
    v1.24: Replaces the minimized restore icon with a draggable Dynamic Island pill.
    v1.23: Rebuilds the visual shell as a dark dashboard with a navigation rail and two-column glass cards.
    v1.22: Improves tab navigation readability with clearer contrast, spacing, and active-state styling.
    v1.21: Preserves each tab's scroll position when the window is minimized and restored.
    v1.20: Improves text readability with brighter muted labels and subtle dark text outlines.
    v1.19: Adds a multi-selection glass box for selecting multiple sea events.
    v1.18: Adds a collapsible multi-group Skill Selector UI with X/C/Z/V/F selection states.
    v1.17: Adds per-wave tab batch sizing during the cinematic intro (e.g. 3 tabs, then 5).
    v1.16: Deploys tab groups visibly during the cinematic intro and tracks live tab progress.
    v1.14: Adds a metallic-gold action row with a right-aligned pill Click button and reactive lighting.
    v1.8: Enhances Aurora colors, animated glass reflections, glowing borders, and subtle sparkles.
          Preserves draggable window, minimized icon, and scrollable tab sidebar.

    Install:
      1. Create a ModuleScript named "PhongUI" in ReplicatedStorage.
      2. Paste this source into the ModuleScript.
      3. From a LocalScript, call:
           local PhongUI = require(game:GetService("ReplicatedStorage"):WaitForChild("PhongUI"))
           local Window = PhongUI:CreateWindow({
               Title = "PhongdzHub",
               Theme = "Aurora",
               LiquidGlass = true,
               AuroraAnimation = true,
               OpeningAnimation = true,
               TabBatchSizes = {3, 5, 4}, -- Wave 1: 3 tabs; wave 2: 5; wave 3: 4
               TabBatchDelay = 0.62,
               GlassIntensity = 0.9,
               GlassTransparency = 0.1,
           })

    This library handles UI and callbacks only. Put your feature logic in your own LocalScript.
]]

local PhongUI = {}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Themes = {
    Aurora = {
        Background = Color3.fromRGB(13, 14, 17),
        Surface = Color3.fromRGB(24, 25, 30),
        Surface2 = Color3.fromRGB(34, 35, 41),
        Text = Color3.fromRGB(244, 242, 235),
        Muted = Color3.fromRGB(174, 174, 178),
        Accent = Color3.fromRGB(230, 211, 157),
        Accent2 = Color3.fromRGB(173, 145, 91),
        Stroke = Color3.fromRGB(91, 92, 98),
    },
    Midnight = {
        Background = Color3.fromRGB(15, 17, 23),
        Surface = Color3.fromRGB(25, 28, 38),
        Surface2 = Color3.fromRGB(34, 38, 51),
        Text = Color3.fromRGB(245, 246, 250),
        Muted = Color3.fromRGB(207, 213, 229),
        Accent = Color3.fromRGB(115, 139, 255),
        Accent2 = Color3.fromRGB(89, 103, 190),
        Stroke = Color3.fromRGB(76, 84, 120),
    },
    Emerald = {
        Background = Color3.fromRGB(12, 23, 22),
        Surface = Color3.fromRGB(19, 37, 34),
        Surface2 = Color3.fromRGB(27, 49, 44),
        Text = Color3.fromRGB(235, 250, 243),
        Muted = Color3.fromRGB(197, 225, 212),
        Accent = Color3.fromRGB(49, 220, 157),
        Accent2 = Color3.fromRGB(36, 155, 129),
        Stroke = Color3.fromRGB(66, 137, 116),
    },
    Neon = {
        Background = Color3.fromRGB(17, 14, 27),
        Surface = Color3.fromRGB(29, 22, 43),
        Surface2 = Color3.fromRGB(42, 29, 58),
        Text = Color3.fromRGB(250, 242, 255),
        Muted = Color3.fromRGB(222, 202, 239),
        Accent = Color3.fromRGB(232, 82, 255),
        Accent2 = Color3.fromRGB(91, 128, 255),
        Stroke = Color3.fromRGB(132, 79, 163),
    },
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end

    -- A subtle dark outline separates text from bright game-world details
    -- showing through the translucent glass panels.
    if className == "TextLabel" or className == "TextButton" then
        if not props or props.TextStrokeColor3 == nil then
            object.TextStrokeColor3 = Color3.fromRGB(3, 6, 16)
        end
        if not props or props.TextStrokeTransparency == nil then
            object.TextStrokeTransparency = 0.62
        end
    end

    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    }, parent)
end

local function padding(parent, left, right, top, bottom)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

-- Keep one active tween per object/property. This prevents rapid hover, click,
-- tab, and dropdown interactions from stacking conflicting animations.
local activePropertyTweens = setmetatable({}, { __mode = "k" })

local function tween(object, duration, properties, style, direction)
    if not object or not object.Parent then
        return nil
    end

    local channels = activePropertyTweens[object]
    if not channels then
        channels = {}
        activePropertyTweens[object] = channels
    end

    local cancelled = {}
    for property in pairs(properties or {}) do
        local previous = channels[property]
        if previous and not cancelled[previous] then
            cancelled[previous] = true
            pcall(function()
                previous:Cancel()
            end)
        end
    end

    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
    for property in pairs(properties or {}) do
        channels[property] = animation
    end

    local completedConnection
    completedConnection = animation.Completed:Connect(function()
        for property in pairs(properties or {}) do
            if channels[property] == animation then
                channels[property] = nil
            end
        end
        if next(channels) == nil then
            activePropertyTweens[object] = nil
        end
        if completedConnection then
            completedConnection:Disconnect()
            completedConnection = nil
        end
    end)

    animation:Play()
    return animation
end

local function loopTween(object, duration, properties, style)
    local info = TweenInfo.new(
        duration or 6,
        style or Enum.EasingStyle.Sine,
        Enum.EasingDirection.InOut,
        -1,
        true
    )
    local animation = TweenService:Create(object, info, properties)
    animation:Play()
    return animation
end

-- Adds a subtle moving color wash and a breathing glass edge to a GuiObject.
-- This is a Roblox UI approximation of Liquid Glass; it is not a true refraction shader.
local function applyGlass(parent, theme, config)
    config = config or {}

    local baseColor = parent.BackgroundColor3
    local tint = math.clamp(tonumber(config.Tint) or 0.08, 0, 0.3)
    local animated = config.Animated ~= false
    local baseRotation = tonumber(config.Rotation) or 22

    if config.BackgroundTransparency ~= nil then
        parent.BackgroundTransparency = config.BackgroundTransparency
    end

    -- Multi-stop color wash gives the surface depth without pretending to be
    -- a real refraction shader. The moving gradient is deliberately slow.
    local gradient = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, baseColor:Lerp(theme.Accent, math.min(tint * 1.45, 0.38))),
            ColorSequenceKeypoint.new(0.22, baseColor:Lerp(Color3.fromRGB(238, 248, 255), tint * 0.34)),
            ColorSequenceKeypoint.new(0.5, baseColor:Lerp(theme.Surface, tint * 0.12)),
            ColorSequenceKeypoint.new(0.78, baseColor:Lerp(theme.Accent2, math.min(tint * 1.35, 0.36))),
            ColorSequenceKeypoint.new(1, baseColor:Lerp(theme.Accent, tint * 0.82)),
        }),
        Rotation = baseRotation,
        Offset = Vector2.new(-0.38, 0),
    }, parent)

    if animated then
        loopTween(gradient, tonumber(config.Speed) or 11, {
            Offset = Vector2.new(0.38, 0),
            Rotation = baseRotation + 24,
        }, Enum.EasingStyle.Sine)
    end

    local outline = stroke(
        parent,
        theme.Stroke,
        tonumber(config.StrokeTransparency) or 0.42,
        tonumber(config.Thickness) or 1
    )

    -- Fine inner rim creates the crisp polished edge seen on layered glass.
    local innerRim = stroke(
        parent,
        config.RimColor or Color3.fromRGB(225, 245, 255),
        tonumber(config.RimTransparency) or 0.84,
        tonumber(config.RimThickness) or 0.65
    )

    -- A very thin top reflection and lower color bounce add a glass highlight
    -- while keeping text and controls fully legible.
    local topReflection = make("Frame", {
        Name = "GlassSpecularTop",
        Position = UDim2.fromOffset(7, 1),
        Size = UDim2.new(1, -14, 0, 1),
        BackgroundColor3 = Color3.fromRGB(245, 252, 255),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Active = false,
        Selectable = false,
        ZIndex = parent.ZIndex,
    }, parent)
    corner(topReflection, 2)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, theme.Accent2),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(250, 254, 255)),
            ColorSequenceKeypoint.new(1, theme.Accent),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.72),
            NumberSequenceKeypoint.new(0.5, 0.12),
            NumberSequenceKeypoint.new(1, 0.72),
        }),
        Rotation = 0,
    }, topReflection)

    local bottomReflection = make("Frame", {
        Name = "GlassSpecularBottom",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 9, 1, -1),
        Size = UDim2.new(1, -18, 0, 1),
        BackgroundColor3 = theme.Accent2,
        BackgroundTransparency = 0.52,
        BorderSizePixel = 0,
        Active = false,
        Selectable = false,
        ZIndex = parent.ZIndex,
    }, parent)
    corner(bottomReflection, 2)
    make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.28),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
    }, bottomReflection)

    if animated and config.AnimateStroke ~= false then
        loopTween(outline, tonumber(config.StrokeSpeed) or 5.2, {
            Color = theme.Accent2,
            Transparency = math.clamp((tonumber(config.StrokeTransparency) or 0.42) - 0.16, 0, 1),
        }, Enum.EasingStyle.Sine)
    end

    if animated and config.AnimateRim == true then
        loopTween(innerRim, tonumber(config.RimSpeed) or 6.8, {
            Color = theme.Accent,
            Transparency = math.clamp((tonumber(config.RimTransparency) or 0.84) - 0.12, 0, 1),
        }, Enum.EasingStyle.Sine)
    end

    return outline, gradient, innerRim
end

local function textLabel(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

local function addGradient(parent, theme, animated)
    local gradient = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, theme.Accent),
            ColorSequenceKeypoint.new(0.52, theme.Accent2),
            ColorSequenceKeypoint.new(1, theme.Accent),
        }),
        Rotation = 0,
        Offset = Vector2.new(-0.25, 0),
    }, parent)

    if animated then
        loopTween(gradient, 7, {
            Rotation = 32,
            Offset = Vector2.new(0.25, 0),
        })
    end
    return gradient
end

-- A narrow reflective band sweeps across the window continuously.
local function addGlassSweep(parent, animated)
    local sweep = make("Frame", {
        Name = "LiquidGlassReflection",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(-0.38, 0, 0.5, 0),
        Size = UDim2.new(0.34, 0, 1.35, 0),
        Rotation = 16,
        BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Active = false,
        Selectable = false,
        ZIndex = 1,
    }, parent)

    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(246, 237, 210)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.28, 0.97),
            NumberSequenceKeypoint.new(0.5, 0.64),
            NumberSequenceKeypoint.new(0.72, 0.97),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
    }, sweep)

    local edgeSweep = make("Frame", {
        Name = "LiquidGlassEdgeSweep",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(-0.55, 0, 0.5, 0),
        Size = UDim2.new(0.075, 0, 1.18, 0),
        Rotation = 16,
        BackgroundColor3 = Color3.fromRGB(238, 221, 181),
        BackgroundTransparency = 0.18,
        BorderSizePixel = 0,
        Active = false,
        Selectable = false,
        ZIndex = 1,
    }, parent)
    make("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.12),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
    }, edgeSweep)

    if animated then
        loopTween(sweep, 9.4, {
            Position = UDim2.new(1.38, 0, 0.5, 0),
        }, Enum.EasingStyle.Sine)
        loopTween(edgeSweep, 11.8, {
            Position = UDim2.new(1.55, 0, 0.5, 0),
        }, Enum.EasingStyle.Sine)
    else
        sweep.Visible = false
        edgeSweep.Visible = false
    end

    return sweep
end

-- Small, low-cost glints that drift and softly pulse behind the controls.
local function addSparkleLayer(parent, animated)
    local layer = make("Frame", {
        Name = "AuroraSparkles",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
        ZIndex = 1,
    }, parent)

    local spots = {
        {0.12, 0.16, 3}, {0.34, 0.31, 2}, {0.61, 0.13, 3},
        {0.83, 0.27, 2}, {0.22, 0.72, 2}, {0.72, 0.78, 3},
        {0.91, 0.58, 2}, {0.48, 0.88, 2},
    }
    for index, spot in ipairs(spots) do
        local glint = make("Frame", {
            Name = "Glint" .. index,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(spot[1], spot[2]),
            Size = UDim2.fromOffset(spot[3], spot[3]),
            BackgroundColor3 = (index % 2 == 0) and Color3.fromRGB(202, 181, 137) or Color3.fromRGB(239, 224, 186),
            BackgroundTransparency = 0.42,
            BorderSizePixel = 0,
            Rotation = 45,
            ZIndex = 1,
        }, layer)
        corner(glint, 99)
        if animated then
            local drift = ((index % 2 == 0) and 5 or -5)
            loopTween(glint, 2.4 + (index % 4) * 0.65, {
                BackgroundTransparency = 0.92,
                Size = UDim2.fromOffset(spot[3] + 2, spot[3] + 2),
                Position = UDim2.new(spot[1], drift, spot[2], -drift),
            }, Enum.EasingStyle.Sine)
        end
    end
    return layer
end

-- Adds lightweight interaction feedback to buttons without running permanent loops.
-- The shine only sweeps on hover/press, keeping idle UI inexpensive.
local function addGlassButtonFX(button, theme, config)
    config = config or {}
    if not button or not button:IsA("GuiButton") then
        return nil
    end

    local surface = config.Surface or button
    local baseColor = surface.BackgroundColor3
    local outline = config.Outline
    if not outline then
        outline = stroke(surface, theme.Stroke, 0.58, 1)
    end
    local glow = config.GlowObject
    if not glow and config.Glow ~= false then
        glow = stroke(surface, theme.Accent, 0.88, 2)
    end

    local glassGradient = config.Gradient or surface:FindFirstChildOfClass("UIGradient")
    local baseGradientOffset = glassGradient and glassGradient.Offset or Vector2.new(0, 0)

    local scaleObject = config.ScaleObject
    if config.Scale ~= false and not scaleObject then
        scaleObject = make("UIScale", { Scale = 1 }, button)
    end

    local shine
    local shineGradient
    if config.Shine ~= false then
        shine = make("Frame", {
            Name = "GlassInteractionSheen",
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.95,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromScale(0, 0),
            Active = false,
            Selectable = false,
            ZIndex = button.ZIndex + 1,
        }, button)
        corner(shine, config.Radius or 9)
        shineGradient = make("UIGradient", {
            Rotation = 16,
            Offset = Vector2.new(-1, 0),
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                ColorSequenceKeypoint.new(0.5, theme.Accent),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.36, 0.96),
                NumberSequenceKeypoint.new(0.5, 0.36),
                NumberSequenceKeypoint.new(0.64, 0.96),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, shine)
    end

    local rippleClip
    if config.Ripple ~= false and config.Shine ~= false then
        rippleClip = make("Frame", {
            Name = "GlassRippleClip",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ClipsDescendants = true,
            Active = false,
            Selectable = false,
            ZIndex = button.ZIndex,
        }, button)
        corner(rippleClip, config.Radius or 9)
    end

    local hovered = false
    local pressed = false
    local baseTransparency = surface.BackgroundTransparency
    local hoverColor = config.HoverColor or baseColor:Lerp(theme.Accent, 0.13)

    local function playRipple(input)
        if not rippleClip or not rippleClip.Parent then return end
        local point
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            point = UserInputService:GetMouseLocation()
        else
            point = Vector2.new(input.Position.X, input.Position.Y)
        end
        local absolute = button.AbsolutePosition
        local localPoint = point - absolute
        local bounds = button.AbsoluteSize
        local diameter = math.max(bounds.X, bounds.Y) * 1.75
        local ripple = make("Frame", {
            Name = "GlassClickRipple",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(localPoint.X, localPoint.Y),
            Size = UDim2.fromOffset(0, 0),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 0.66,
            BorderSizePixel = 0,
            Active = false,
            Selectable = false,
            ZIndex = rippleClip.ZIndex + 1,
        }, rippleClip)
        corner(ripple, 99)
        make("UIGradient", {
            Color = ColorSequence.new(theme.Accent, theme.Accent2),
            Rotation = 25,
        }, ripple)
        tween(ripple, 0.48, {
            Size = UDim2.fromOffset(diameter, diameter),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        task.delay(0.52, function()
            if ripple and ripple.Parent then
                ripple:Destroy()
            end
        end)
    end

    local function animateState()
        local isActive = hovered or pressed
        local targetColor = pressed
            and baseColor:Lerp(theme.Accent2, 0.18)
            or (hovered and hoverColor or baseColor)

        if config.TintBackground ~= false then
            tween(surface, pressed and 0.09 or 0.2, {
                BackgroundColor3 = targetColor,
                BackgroundTransparency = baseTransparency,
            }, Enum.EasingStyle.Sine)
        end

        if outline and outline.Parent then
            tween(outline, 0.2, {
                Color = isActive and theme.Accent or theme.Stroke,
                Transparency = pressed and 0.12 or (hovered and 0.2 or (tonumber(config.OutlineTransparency) or 0.58)),
            }, Enum.EasingStyle.Sine)
        end

        if glow and glow.Parent then
            tween(glow, 0.24, {
                Color = hovered and theme.Accent or theme.Accent2,
                Transparency = pressed and 0.5 or (hovered and 0.68 or 0.9),
                Thickness = pressed and 2.8 or (hovered and 2.3 or 1.5),
            }, Enum.EasingStyle.Sine)
        end

        if scaleObject and scaleObject.Parent then
            local targetScale = pressed and (tonumber(config.PressScale) or 0.968)
                or (hovered and (tonumber(config.HoverScale) or 1.02) or 1)
            tween(scaleObject, pressed and 0.09 or 0.2, {
                Scale = targetScale,
            }, pressed and Enum.EasingStyle.Quad or Enum.EasingStyle.Back)
        end

        if config.AnimateGradient ~= false and glassGradient and glassGradient.Parent then
            local targetOffset = pressed and Vector2.new(0.38, 0)
                or (hovered and Vector2.new(0.25, 0) or baseGradientOffset)
            tween(glassGradient, pressed and 0.22 or 0.34, {
                Offset = targetOffset,
            }, Enum.EasingStyle.Sine)
        end

        if shine and shine.Parent and shineGradient and shineGradient.Parent then
            tween(shine, 0.2, {
                BackgroundTransparency = pressed and 0.84 or (hovered and 0.88 or 0.96),
            }, Enum.EasingStyle.Sine)
            local offset = pressed and Vector2.new(1, 0)
                or (hovered and Vector2.new(0.78, 0) or Vector2.new(-1, 0))
            tween(shineGradient, pressed and 0.34 or 0.5, {
                Offset = offset,
            }, Enum.EasingStyle.Sine)
        end
    end

    button.MouseEnter:Connect(function()
        hovered = true
        animateState()
    end)

    button.MouseLeave:Connect(function()
        hovered = false
        pressed = false
        animateState()
    end)

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            pressed = true
            playRipple(input)
            animateState()
        end
    end)

    button.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            pressed = false
            animateState()
        end
    end)

    button.MouseButton1Up:Connect(function()
        pressed = false
        animateState()
    end)

    return {
        Outline = outline,
        Glow = glow,
        Gradient = glassGradient,
        Scale = scaleObject,
        Shine = shine,
        RippleClip = rippleClip,
    }
end

local function makeButton(parent, theme, label, height)
    local button = make("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = Color3.fromRGB(40, 41, 47),
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 38),
        Text = "",
    }, parent)
    corner(button, 9)
    local outline, glassGradient = applyGlass(button, theme, {
        BackgroundTransparency = 0.08,
        Tint = 0.035,
        StrokeTransparency = 0.68,
        Animated = false,
    })
    local buttonScale = make("UIScale", { Scale = 1 }, button)
    addGlassButtonFX(button, theme, {
        Outline = outline,
        Gradient = glassGradient,
        ScaleObject = buttonScale,
        Shine = true,
        OutlineTransparency = 0.48,
        HoverScale = 1.018,
        PressScale = 0.975,
    })

    local caption = textLabel(button, label, 13, theme.Text, Enum.Font.GothamMedium)
    caption.ZIndex = button.ZIndex + 2
    caption.Position = UDim2.fromOffset(12, 0)
    caption.Size = UDim2.new(1, -24, 1, 0)

    return button, caption
end

-- Premium gold action row inspired by the compact label + pill-button layout.
-- This is separate from CreateButton so existing button layouts remain unchanged.
local function makeGoldActionRow(parent, theme, control)
    control = control or {}

    local rowHeight = math.clamp(tonumber(control.Height) or 48, 36, 68)
    local buttonWidth = math.clamp(tonumber(control.ButtonWidth) or 122, 88, 180)
    local availableWidth = parent.AbsoluteSize.X
    if availableWidth > 0 then
        buttonWidth = math.min(buttonWidth, math.max(88, math.floor(availableWidth * 0.34)))
    end
    local buttonHeight = math.clamp(tonumber(control.ButtonHeight) or 36, 26, rowHeight - 8)
    local radius = math.floor(buttonHeight * 0.48)

    local row = make("Frame", {
        Name = "GoldActionRow",
        BackgroundColor3 = theme.Surface2,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, rowHeight),
        ClipsDescendants = true,
    }, parent)
    corner(row, 9)
    applyGlass(row, theme, {
        BackgroundTransparency = 0.12,
        Tint = 0.035,
        StrokeTransparency = 0.76,
        Thickness = 0.9,
        RimTransparency = 0.9,
        Animated = false,
        AnimateStroke = false,
    })

    local label = textLabel(
        row,
        tostring(control.Name or "Action"),
        math.clamp(tonumber(control.TextSize) or 12, 10, 16),
        control.LabelColor or theme.Text,
        Enum.Font.GothamBold
    )
    label.Name = "ActionLabel"
    label.Position = UDim2.fromOffset(13, 0)
    label.Size = UDim2.new(1, -(buttonWidth + 34), 1, 0)
    label.ZIndex = row.ZIndex + 2

    local buttonShadow = make("Frame", {
        Name = "GoldActionShadow",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 2),
        Size = UDim2.fromOffset(buttonWidth, buttonHeight),
        BackgroundColor3 = Color3.fromRGB(91, 66, 29),
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        ZIndex = row.ZIndex + 1,
        Active = false,
        Selectable = false,
    }, row)
    corner(buttonShadow, radius)

    local button = make("TextButton", {
        Name = "GoldClickButton",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, -1),
        Size = UDim2.fromOffset(buttonWidth, buttonHeight),
        BackgroundColor3 = Color3.fromRGB(213, 181, 111),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = row.ZIndex + 2,
        Active = control.Disabled ~= true,
        Selectable = control.Disabled ~= true,
    }, row)
    corner(button, radius)

    local goldGradient = make("UIGradient", {
        Rotation = 90,
        Offset = Vector2.new(0, 0),
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(246, 226, 177)),
            ColorSequenceKeypoint.new(0.2, Color3.fromRGB(226, 201, 143)),
            ColorSequenceKeypoint.new(0.52, Color3.fromRGB(190, 157, 91)),
            ColorSequenceKeypoint.new(0.78, Color3.fromRGB(221, 194, 130)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(171, 135, 68)),
        }),
    }, button)

    local buttonOutline = stroke(button, Color3.fromRGB(255, 232, 177), 0.22, 1.15)
    local innerOutline = stroke(button, Color3.fromRGB(126, 94, 43), 0.68, 0.65)
    innerOutline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local topHighlight = make("Frame", {
        Name = "GoldSpecularHighlight",
        Position = UDim2.fromOffset(5, 2),
        Size = UDim2.new(1, -10, 0, math.max(5, math.floor(buttonHeight * 0.27))),
        BackgroundColor3 = Color3.fromRGB(255, 249, 222),
        BackgroundTransparency = 0.58,
        BorderSizePixel = 0,
        ZIndex = button.ZIndex + 1,
        Active = false,
        Selectable = false,
    }, button)
    corner(topHighlight, math.max(4, radius - 3))
    make("UIGradient", {
        Rotation = 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.25),
            NumberSequenceKeypoint.new(0.5, 0.58),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, topHighlight)

    local sheen = make("Frame", {
        Name = "GoldActionSheen",
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.92,
        BorderSizePixel = 0,
        Size = UDim2.new(0.42, 0, 1.35, 0),
        Position = UDim2.new(-0.5, 0, -0.16, 0),
        Rotation = 14,
        ZIndex = button.ZIndex + 2,
        Active = false,
        Selectable = false,
    }, button)
    corner(sheen, radius)
    local sheenGradient = make("UIGradient", {
        Rotation = 0,
        Color = ColorSequence.new(Color3.new(1, 1, 1)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.34),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, sheen)

    local caption = textLabel(
        button,
        tostring(control.ButtonText or control.ActionText or "Click"),
        math.clamp(tonumber(control.ButtonTextSize) or 13, 10, 16),
        Color3.fromRGB(76, 58, 27),
        Enum.Font.GothamBlack
    )
    caption.Name = "GoldActionCaption"
    caption.TextXAlignment = Enum.TextXAlignment.Center
    caption.Size = UDim2.fromScale(1, 1)
    caption.ZIndex = button.ZIndex + 3

    local buttonScale = make("UIScale", { Scale = 1 }, button)
    local glow = stroke(button, Color3.fromRGB(255, 215, 132), 0.82, 2)
    glow.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    local hovered = false
    local pressed = false
    local disabled = control.Disabled == true

    local function updateButtonState()
        if disabled or not button.Parent then return end
        local isActive = hovered or pressed
        tween(buttonScale, pressed and 0.08 or 0.18, {
            Scale = pressed and 0.955 or (hovered and 1.035 or 1),
        }, pressed and Enum.EasingStyle.Quad or Enum.EasingStyle.Back)
        tween(buttonOutline, 0.18, {
            Transparency = pressed and 0.08 or (hovered and 0.08 or 0.22),
            Thickness = pressed and 1.6 or (hovered and 1.4 or 1.15),
        }, Enum.EasingStyle.Sine)
        tween(innerOutline, 0.18, {
            Transparency = isActive and 0.82 or 0.68,
        }, Enum.EasingStyle.Sine)
        tween(glow, 0.2, {
            Transparency = pressed and 0.48 or (hovered and 0.58 or 0.82),
            Thickness = pressed and 3 or (hovered and 2.8 or 2),
        }, Enum.EasingStyle.Sine)
        tween(button, 0.2, {
            BackgroundColor3 = hovered and Color3.fromRGB(235, 211, 157) or Color3.fromRGB(213, 181, 111),
        }, Enum.EasingStyle.Sine)
        tween(goldGradient, 0.24, {
            Offset = pressed and Vector2.new(0.18, 0) or (hovered and Vector2.new(0.1, 0) or Vector2.new(0, 0)),
        }, Enum.EasingStyle.Sine)
        tween(sheenGradient, pressed and 0.2 or 0.46, {
            Offset = hovered and Vector2.new(1.15, 0) or Vector2.new(-0.9, 0),
        }, Enum.EasingStyle.Sine)
        tween(sheen, 0.18, {
            BackgroundTransparency = hovered and 0.8 or 0.92,
        }, Enum.EasingStyle.Sine)
        tween(buttonShadow, 0.14, {
            Position = UDim2.new(1, -8, 0.5, pressed and 1 or 2),
            BackgroundTransparency = pressed and 0.42 or 0.3,
        }, Enum.EasingStyle.Quad)
    end

    if not disabled then
        button.MouseEnter:Connect(function()
            hovered = true
            updateButtonState()
        end)
        button.MouseLeave:Connect(function()
            hovered = false
            pressed = false
            updateButtonState()
        end)
        button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                pressed = true
                updateButtonState()
            end
        end)
        button.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                pressed = false
                updateButtonState()
            end
        end)
        button.MouseButton1Up:Connect(function()
            pressed = false
            updateButtonState()
        end)
    else
        button.BackgroundTransparency = 0.3
        caption.TextTransparency = 0.35
        glow.Transparency = 1
    end

    return row, button, label
end

local function createContentPage(parent, theme)
    local page = make("ScrollingFrame", {
        Name = "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.None,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        ScrollBarImageTransparency = 0.18,
        Visible = false,
        Position = UDim2.fromOffset(10, 0),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
    }, parent)
    padding(page, 8, 12, 8, 12)

    local leftColumn = make("Frame", {
        Name = "DashboardColumnLeft",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 8),
        Size = UDim2.new(0.5, -7, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, page)
    local rightColumn = make("Frame", {
        Name = "DashboardColumnRight",
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 7, 0, 8),
        Size = UDim2.new(0.5, -7, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, page)
    local leftLayout = make("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, leftColumn)
    local rightLayout = make("UIListLayout", {
        Padding = UDim.new(0, 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, rightColumn)

    local function updateGridLayout()
        if not page.Parent then return end
        local twoColumns = page.AbsoluteSize.X >= 680
        local leftHeight = leftLayout.AbsoluteContentSize.Y
        local rightHeight = rightLayout.AbsoluteContentSize.Y
        if twoColumns then
            leftColumn.Position = UDim2.fromOffset(0, 8)
            leftColumn.Size = UDim2.new(0.5, -7, 0, 0)
            rightColumn.Position = UDim2.new(0.5, 7, 0, 8)
            rightColumn.Size = UDim2.new(0.5, -7, 0, 0)
            page.CanvasSize = UDim2.new(0, 0, 0, math.max(leftHeight, rightHeight) + 22)
        else
            leftColumn.Position = UDim2.fromOffset(0, 8)
            leftColumn.Size = UDim2.new(1, 0, 0, 0)
            rightColumn.Position = UDim2.new(0, 0, 0, leftHeight + 20)
            rightColumn.Size = UDim2.new(1, 0, 0, 0)
            page.CanvasSize = UDim2.new(0, 0, 0, leftHeight + rightHeight + 34)
        end
    end

    leftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateGridLayout)
    rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateGridLayout)
    page:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateGridLayout)
    task.defer(updateGridLayout)

    return page, {leftColumn, rightColumn}
end

local function getViewportSize()
    local camera = workspace.CurrentCamera
    if camera then
        local size = camera.ViewportSize
        if size.X > 0 and size.Y > 0 then
            return size
        end
    end
    return Vector2.new(1280, 720)
end

local function fitWindowSize(requestedWidth, requestedHeight)
    local viewport = getViewportSize()
    -- Keep a visible margin around the window on small game windows and mobile screens.
    local maxWidth = math.max(200, viewport.X - 32)
    local maxHeight = math.max(180, viewport.Y - 40)
    return math.floor(math.min(requestedWidth, maxWidth)),
        math.floor(math.min(requestedHeight, maxHeight))
end

function PhongUI:CreateWindow(options)
    options = options or {}
    local theme = Themes[options.Theme or "Aurora"] or Themes.Aurora
    -- Dashboard-first defaults; fitWindowSize still adapts to small windows and mobile.
    local requestedWidth = math.clamp(tonumber(options.Width) or 1080, 360, 1400)
    local requestedHeight = math.clamp(tonumber(options.Height) or 690, 300, 960)
    local width, height = fitWindowSize(requestedWidth, requestedHeight)
    local sidebarWidth = math.clamp(math.floor(width * 0.235), 118, 270)
    local title = tostring(options.Title or "PhongUI")
    local animateAurora = options.AuroraAnimation ~= false
    local liquidGlass = options.LiquidGlass ~= false
    local glassAnimationEnabled = animateAurora and liquidGlass
    local glassIntensity = math.clamp(tonumber(options.GlassIntensity) or 0.72, 0, 1)
    local glassTransparency = math.clamp(tonumber(options.GlassTransparency) or 0.14, 0, 0.45)

    local playerGui = LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("PhongUI_" .. title:gsub("%W", ""))
    if old then old:Destroy() end

    local screen = make("ScreenGui", {
        Name = "PhongUI_" .. title:gsub("%W", ""),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, screen)
    corner(root, 15)
    local rootScale = make("UIScale", { Scale = 0.93 }, root)
    addGlassSweep(root, glassAnimationEnabled)
    addSparkleLayer(root, glassAnimationEnabled)
    local rootStroke = applyGlass(root, theme, {
        BackgroundTransparency = glassTransparency,
        Tint = 0.14 + (0.16 * glassIntensity),
        StrokeTransparency = 0.18,
        Thickness = 1.2,
        Animated = glassAnimationEnabled,
        AnimateStroke = false,
        Speed = 11,
    })
    root.BackgroundTransparency = math.max(0.06, glassTransparency)
    rootStroke.Transparency = 0.2
    if glassAnimationEnabled then
        loopTween(rootStroke, 4.2, {
            Color = theme.Accent2,
            Transparency = 0.06,
        }, Enum.EasingStyle.Sine)
    end

    local topAccent = make("Frame", {
        Name = "AuroraAccent",
        Size = UDim2.new(1, 0, 0, 4),
        BorderSizePixel = 0,
        BackgroundColor3 = theme.Accent,
    }, root)
    addGradient(topAccent, theme, animateAurora)

    local topbar = make("Frame", {
        Name = "Topbar",
        Position = UDim2.fromOffset(0, 4),
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = Color3.fromRGB(17, 18, 21),
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 5,
    }, root)
    applyGlass(topbar, theme, {
        BackgroundTransparency = 0.08,
        Tint = 0.035 * glassIntensity,
        StrokeTransparency = 0.76,
        Animated = glassAnimationEnabled,
        AnimateStroke = false,
        Speed = 12,
    })

    local brandMark = make("Frame", {
        Name = "BrandMark",
        Position = UDim2.fromOffset(16, 13),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = theme.Accent:Lerp(theme.Surface2, 0.75),
        BorderSizePixel = 0,
        ZIndex = 6,
    }, topbar)
    corner(brandMark, 10)
    stroke(brandMark, theme.Accent, 0.42, 1)
    local brandGlyph = textLabel(brandMark, tostring(options.BrandGlyph or string.sub(title, 1, 1)):upper(), 15, theme.Accent, Enum.Font.GothamBlack)
    brandGlyph.Size = UDim2.fromScale(1, 1)
    brandGlyph.TextXAlignment = Enum.TextXAlignment.Center
    brandGlyph.ZIndex = 7

    local titleLabel = textLabel(topbar, title, 16, theme.Text, Enum.Font.GothamBold)
    titleLabel.Position = UDim2.fromOffset(62, 7)
    titleLabel.Size = UDim2.new(0.55, -70, 0, 26)
    titleLabel.ZIndex = 6

    local versionChip = make("Frame", {
        Name = "VersionChip",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.fromOffset(54, 20),
        BackgroundColor3 = Color3.fromRGB(58, 52, 39),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, topbar)
    versionChip.Position = UDim2.fromOffset(62 + math.clamp(#title * 9, 80, 210) + 8, 20)
    corner(versionChip, 8)
    local versionText = textLabel(versionChip, tostring(options.Version or "v1.25"), 9, theme.Accent, Enum.Font.GothamBold)
    versionText.Size = UDim2.fromScale(1, 1)
    versionText.TextXAlignment = Enum.TextXAlignment.Center
    versionText.ZIndex = 7

    local subtitle = textLabel(topbar, tostring(options.Subtitle or "DASHBOARD  /  CONFIGURATION"), 9, theme.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(63, 34)
    subtitle.Size = UDim2.new(0.6, -70, 0, 15)
    subtitle.ZIndex = 6

    local statusPill = make("Frame", {
        Name = "StatusPill",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -118, 0.5, 0),
        Size = UDim2.fromOffset(88, 30),
        BackgroundColor3 = Color3.fromRGB(36, 38, 40),
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, topbar)
    corner(statusPill, 15)
    stroke(statusPill, theme.Stroke, 0.72, 1)
    local statusDot = make("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Color3.fromRGB(111, 218, 188),
        BorderSizePixel = 0,
        ZIndex = 7,
    }, statusPill)
    corner(statusDot, 99)
    local statusLabel = textLabel(statusPill, "Ready", 10, theme.Text, Enum.Font.GothamMedium)
    statusLabel.Position = UDim2.fromOffset(25, 0)
    statusLabel.Size = UDim2.new(1, -30, 1, 0)
    statusLabel.ZIndex = 7

    local minimize = make("TextButton", {
        Name = "Minimize",
        AutoButtonColor = false,
        BackgroundColor3 = theme.Surface2,
        Position = UDim2.new(1, -76, 0, 18),
        Size = UDim2.fromOffset(28, 28),
        Text = "–",
        TextColor3 = theme.Text,
        TextSize = 20,
        Font = Enum.Font.GothamBold,
    }, topbar)
    corner(minimize, 7)
    local minimizeOutline, minimizeGradient = applyGlass(minimize, theme, {
        BackgroundTransparency = 0.18,
        Tint = 0.08,
        StrokeTransparency = 0.56,
        Animated = false,
    })
    addGlassButtonFX(minimize, theme, {
        Outline = minimizeOutline,
        Gradient = minimizeGradient,
        Shine = false,
        HoverScale = 1.06,
        PressScale = 0.92,
        OutlineTransparency = 0.56,
    })

    local close = make("TextButton", {
        Name = "Close",
        AutoButtonColor = false,
        BackgroundColor3 = theme.Surface2,
        Position = UDim2.new(1, -40, 0, 18),
        Size = UDim2.fromOffset(28, 28),
        Text = "×",
        TextColor3 = theme.Text,
        TextSize = 18,
        Font = Enum.Font.GothamMedium,
    }, topbar)
    corner(close, 7)
    local closeOutline, closeGradient = applyGlass(close, theme, {
        BackgroundTransparency = 0.18,
        Tint = 0.08,
        StrokeTransparency = 0.56,
        Animated = false,
    })
    addGlassButtonFX(close, theme, {
        Outline = closeOutline,
        Gradient = closeGradient,
        Shine = false,
        HoverColor = Color3.fromRGB(190, 65, 93),
        HoverScale = 1.06,
        PressScale = 0.92,
        OutlineTransparency = 0.56,
    })

    -- Four compact corner grips let users resize the window directly.
    -- The hit areas are transparent; only a subtle L-shaped glass accent is visible.
    local resizeHandles = {}
    local resizeGripConfigs = {
        {Name = "TopLeft", Anchor = Vector2.new(0, 0), Position = UDim2.fromOffset(0, 0), X = -1, Y = -1},
        {Name = "TopRight", Anchor = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), X = 1, Y = -1},
        {Name = "BottomLeft", Anchor = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), X = -1, Y = 1},
        {Name = "BottomRight", Anchor = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), X = 1, Y = 1},
    }

    for _, config in ipairs(resizeGripConfigs) do
        local handle = make("TextButton", {
            Name = "ResizeGrip_" .. config.Name,
            AnchorPoint = config.Anchor,
            Position = config.Position,
            Size = UDim2.fromOffset(20, 20),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            Text = "",
            Active = true,
            Selectable = false,
            ZIndex = 80,
        }, root)
        corner(handle, 6)

        local horizontal = make("Frame", {
            Name = "GripHorizontal",
            AnchorPoint = Vector2.new(config.X < 0 and 0 or 1, config.Y < 0 and 0 or 1),
            Position = UDim2.new(config.X < 0 and 0 or 1, config.X < 0 and 4 or -4, config.Y < 0 and 0 or 1, config.Y < 0 and 4 or -4),
            Size = UDim2.fromOffset(9, 2),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 0.28,
            BorderSizePixel = 0,
            ZIndex = 81,
            Active = false,
            Selectable = false,
        }, handle)
        corner(horizontal, 2)

        local vertical = make("Frame", {
            Name = "GripVertical",
            AnchorPoint = Vector2.new(config.X < 0 and 0 or 1, config.Y < 0 and 0 or 1),
            Position = UDim2.new(config.X < 0 and 0 or 1, config.X < 0 and 4 or -4, config.Y < 0 and 0 or 1, config.Y < 0 and 4 or -4),
            Size = UDim2.fromOffset(2, 9),
            BackgroundColor3 = theme.Accent2,
            BackgroundTransparency = 0.28,
            BorderSizePixel = 0,
            ZIndex = 81,
            Active = false,
            Selectable = false,
        }, handle)
        corner(vertical, 2)

        table.insert(resizeHandles, {
            Button = handle,
            X = config.X,
            Y = config.Y,
        })
    end

    -- Dynamic Island restore pill shown while the main window is minimized.
    -- It remains a single TextButton so the existing drag/restore behavior is preserved.
    local miniIcon = make("TextButton", {
        Name = "PhongUI_DynamicIsland",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 30),
        Size = UDim2.fromOffset(188, 44),
        BackgroundColor3 = Color3.fromRGB(8, 10, 15),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        ZIndex = 100,
    }, screen)
    corner(miniIcon, 22)
    local miniIconScale = make("UIScale", { Scale = 0.82 }, miniIcon)
    local miniOutline, miniGradient = applyGlass(miniIcon, theme, {
        BackgroundTransparency = 0.04,
        Tint = 0.12 * glassIntensity,
        StrokeTransparency = 0.22,
        Thickness = 1.25,
        Animated = glassAnimationEnabled,
        Speed = 6.5,
        RimTransparency = 0.78,
        AnimateRim = true,
        RimSpeed = 5.5,
    })
    addGlassButtonFX(miniIcon, theme, {
        Outline = miniOutline,
        Gradient = miniGradient,
        AnimateGradient = false,
        Scale = false,
        Shine = true,
        HoverScale = 1.025,
        PressScale = 0.975,
        OutlineTransparency = 0.22,
        Radius = 22,
    })

    local miniIslandLogo = make("Frame", {
        Name = "IslandLogo",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = Color3.fromRGB(42, 37, 27),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ZIndex = 102,
        Active = false,
        Selectable = false,
    }, miniIcon)
    corner(miniIslandLogo, 10)
    stroke(miniIslandLogo, Color3.fromRGB(218, 184, 105), 0.38, 1)
    local miniIslandMark = textLabel(miniIslandLogo, tostring(options.MiniIslandMark or "P"), 13, Color3.fromRGB(248, 224, 165), Enum.Font.GothamBlack)
    miniIslandMark.Size = UDim2.fromScale(1, 1)
    miniIslandMark.TextXAlignment = Enum.TextXAlignment.Center
    miniIslandMark.ZIndex = 103

    local miniIslandTitle = textLabel(miniIcon, title, 12, Color3.fromRGB(245, 246, 250), Enum.Font.GothamBold)
    miniIslandTitle.Name = "IslandTitle"
    miniIslandTitle.Position = UDim2.fromOffset(45, 0)
    miniIslandTitle.Size = UDim2.new(1, -78, 1, 0)
    miniIslandTitle.ZIndex = 102
    miniIslandTitle.Active = false
    miniIslandTitle.Selectable = false

    local miniIslandDot = make("Frame", {
        Name = "IslandStatusDot",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Color3.fromRGB(111, 218, 188),
        BorderSizePixel = 0,
        ZIndex = 103,
        Active = false,
        Selectable = false,
    }, miniIcon)
    corner(miniIslandDot, 99)
    stroke(miniIslandDot, Color3.fromRGB(111, 218, 188), 0.55, 1)

    local body = make("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 66),
        Size = UDim2.new(1, 0, 1, -66),
        BackgroundTransparency = 1,
    }, root)

    -- Left navigation rail: quick search, navigation caption, tab items and footer.
    local sidebar = make("ScrollingFrame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 10),
        Size = UDim2.new(0, sidebarWidth, 1, -20),
        BackgroundColor3 = Color3.fromRGB(17, 18, 22),
        BackgroundTransparency = 0.025,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        ScrollBarImageTransparency = 0.22,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        ClipsDescendants = true,
    }, body)
    corner(sidebar, 14)
    applyGlass(sidebar, theme, {
        BackgroundTransparency = 0.025,
        Tint = 0.025 * glassIntensity,
        StrokeTransparency = 0.76,
        Animated = glassAnimationEnabled,
        Speed = 13,
    })
    padding(sidebar, 10, 10, 12, 12)
    local tabList = make("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sidebar)

    local searchShell = make("Frame", {
        Name = "QuickSearch",
        BackgroundColor3 = Color3.fromRGB(30, 31, 36),
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 40),
        LayoutOrder = 0,
    }, sidebar)
    corner(searchShell, 20)
    stroke(searchShell, theme.Stroke, 0.72, 1)
    local searchGlyph = textLabel(searchShell, "⌕", 20, theme.Muted, Enum.Font.GothamMedium)
    searchGlyph.Position = UDim2.fromOffset(12, 0)
    searchGlyph.Size = UDim2.fromOffset(20, 40)
    searchGlyph.TextXAlignment = Enum.TextXAlignment.Center
    local searchBox = make("TextBox", {
        Name = "SearchInput",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -48, 1, 0),
        ClearTextOnFocus = false,
        PlaceholderText = "Quick search...",
        PlaceholderColor3 = Color3.fromRGB(135, 137, 144),
        Text = "",
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, searchShell)

    local navigationLabel = textLabel(sidebar, "NAVIGATION", 9, theme.Muted, Enum.Font.GothamBold)
    navigationLabel.Name = "NavigationCaption"
    navigationLabel.Position = UDim2.new(0, 7, 0, 0)
    navigationLabel.Size = UDim2.new(1, -14, 0, 20)
    navigationLabel.LayoutOrder = 1

    local sidebarFooter = textLabel(sidebar, "PHONGUI  •  DASHBOARD", 8, theme.Muted, Enum.Font.Code)
    sidebarFooter.Name = "SidebarFooter"
    sidebarFooter.Size = UDim2.new(1, -8, 0, 22)
    sidebarFooter.LayoutOrder = 999999

    local pageHolder = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(sidebarWidth + 24, 10),
        Size = UDim2.new(1, -(sidebarWidth + 36), 1, -20),
        BackgroundTransparency = 1,
    }, body)

    local contentHeader = make("Frame", {
        Name = "ContentHeader",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 68),
        BackgroundTransparency = 1,
    }, pageHolder)
    local mainPageTitle = textLabel(contentHeader, "Dashboard", 21, theme.Text, Enum.Font.GothamBold)
    mainPageTitle.Position = UDim2.fromOffset(8, 2)
    mainPageTitle.Size = UDim2.new(1, -190, 0, 29)
    local mainPageSubtitle = textLabel(contentHeader, "Workspace / Select a navigation item", 11, theme.Muted, Enum.Font.Gotham)
    mainPageSubtitle.Position = UDim2.fromOffset(9, 34)
    mainPageSubtitle.Size = UDim2.new(1, -190, 0, 20)
    local contentModeLabel = textLabel(contentHeader, "DASHBOARD VIEW", 9, theme.Muted, Enum.Font.Code)
    contentModeLabel.AnchorPoint = Vector2.new(1, 0.5)
    contentModeLabel.Position = UDim2.new(1, -8, 0.5, 0)
    contentModeLabel.Size = UDim2.fromOffset(135, 20)
    contentModeLabel.TextXAlignment = Enum.TextXAlignment.Right
    contentModeLabel.Visible = width - sidebarWidth > 560
    statusPill.Visible = width > 660

    local headerRule = make("Frame", {
        Name = "ContentHeaderRule",
        Position = UDim2.new(0, 0, 0, 68),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = theme.Stroke,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
    }, pageHolder)

    local pageViewport = make("Frame", {
        Name = "PageViewport",
        Position = UDim2.fromOffset(0, 78),
        Size = UDim2.new(1, 0, 1, -78),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, pageHolder)

    local window = {
        ScreenGui = screen,
        Root = root,
        Theme = theme,
        Tabs = {},
        ActiveTab = nil,
        Destroyed = false,
        Connections = {},
    }

    local function trackConnection(connection)
        table.insert(window.Connections, connection)
        return connection
    end

    local minimized = false

    -- Keep each tab's scroll offset when the whole window is hidden as a minimized icon.
    -- CanvasPosition is captured before hiding and restored after the window's scale
    -- animation finishes, once AutomaticCanvasSize has had time to settle.
    local savedTabScrollPositions = {}
    local scrollRestoreToken = 0

    local function captureTabScrollPositions()
        table.clear(savedTabScrollPositions)
        for _, tab in ipairs(window.Tabs) do
            if tab.Page and tab.Page.Parent then
                savedTabScrollPositions[tab] = tab.Page.CanvasPosition
            end
        end
    end

    local function applySavedTabScrollPositions()
        for tab, savedPosition in pairs(savedTabScrollPositions) do
            local page = tab.Page
            if page and page.Parent then
                local canvasSize = page.AbsoluteCanvasSize
                local windowSize = page.AbsoluteWindowSize
                local maxX = math.max(0, canvasSize.X - windowSize.X)
                local maxY = math.max(0, canvasSize.Y - windowSize.Y)
                page.CanvasPosition = Vector2.new(
                    math.clamp(savedPosition.X, 0, maxX),
                    math.clamp(savedPosition.Y, 0, maxY)
                )
            end
        end
    end

    local function restoreTabScrollPositions(openingAnimation)
        scrollRestoreToken = scrollRestoreToken + 1
        local token = scrollRestoreToken
        task.spawn(function()
            if openingAnimation then
                task.wait(0.42)
            end
            if window.Destroyed or minimized or token ~= scrollRestoreToken then
                return
            end

            RunService.RenderStepped:Wait()
            applySavedTabScrollPositions()

            -- A second pass covers UIListLayout / AutomaticCanvasSize recalculation
            -- on devices where the page's absolute canvas updates one frame later.
            task.wait(0.12)
            if not window.Destroyed and not minimized and token == scrollRestoreToken then
                applySavedTabScrollPositions()
            end
        end)
    end

    -- The entrance sequence is one-shot, lightweight, and can be safely cancelled
    -- when the window is minimized or destroyed before the animation completes.
    local openingSequenceActive = false
    local openingSequenceToken = 0
    local openingSequenceTweens = {}
    local openingOverlay = nil

    -- Tabs can be deployed progressively in the same rhythm as the boot intro.
    local tabStagingEnabled = options.TabStaggeredLoading ~= false and options.OpeningAnimation ~= false
    local tabDeploymentStarted = false
    local tabDeploymentToken = 0

    -- TabBatchSizes configures each deployment wave independently, in order.
    -- Example: {3, 5, 4} means wave 1 deploys 3 tabs, wave 2 deploys 5,
    -- wave 3 deploys 4; later waves use TabBatchSize (or the default of 4).
    -- Legacy TabBatchSize remains supported as a fixed size for every wave.
    local tabBatchSizeFallback = math.clamp(math.floor(tonumber(options.TabBatchSize) or 4), 3, 5)
    local tabBatchSizeSequence = {}
    local hasCustomTabBatchSizes = type(options.TabBatchSizes) == "table"
        and #options.TabBatchSizes > 0

    if hasCustomTabBatchSizes then
        for _, requestedSize in ipairs(options.TabBatchSizes) do
            local numericSize = tonumber(requestedSize)
            if numericSize then
                table.insert(tabBatchSizeSequence, math.clamp(math.floor(numericSize), 3, 5))
            end
        end
        hasCustomTabBatchSizes = #tabBatchSizeSequence > 0
    end

    local legacyFixedBatchSize = nil
    if not hasCustomTabBatchSizes and options.TabBatchSize ~= nil then
        legacyFixedBatchSize = tabBatchSizeFallback
    end

    local tabBatchDelay = math.clamp(tonumber(options.TabBatchDelay) or 0.62, 0.25, 1.5)
    local tabRevealStagger = math.clamp(tonumber(options.TabRevealStagger) or 0.085, 0.025, 0.18)

    local function getTabBatchSize(waveNumber)
        if hasCustomTabBatchSizes and tabBatchSizeSequence[waveNumber] then
            return tabBatchSizeSequence[waveNumber]
        end
        if legacyFixedBatchSize then
            return legacyFixedBatchSize
        end
        -- Default cinematic rhythm: 3 tabs first, then 5, then 4 per later wave.
        if not hasCustomTabBatchSizes and waveNumber == 1 then return 3 end
        if not hasCustomTabBatchSizes and waveNumber == 2 then return 5 end
        return tabBatchSizeFallback
    end
    local tabBootInfo = nil
    local tabBootProgressFill = nil

    local function revealTab(tab, delaySeconds, motionDuration)
        if not tab then return end
        local duration = math.clamp(tonumber(motionDuration) or 0.34, 0.16, 0.42)
        task.delay(math.max(0, delaySeconds or 0), function()
            if window.Destroyed or tab.Deployed or not tab.Button or not tab.Button.Parent then return end
            tab.Deployed = true
            tab.Button.Visible = true
            tab.Button.BackgroundTransparency = 1
            if tab.ButtonScale then tab.ButtonScale.Scale = 0.9 end
            if tab.TextLabel then tab.TextLabel.TextTransparency = 1 end
            tween(tab.Button, duration, { BackgroundTransparency = 0.08 }, Enum.EasingStyle.Sine)
            if tab.ButtonScale then
                tween(tab.ButtonScale, duration + 0.08, { Scale = 1 }, Enum.EasingStyle.Back)
            end
            if tab.TextLabel then
                tween(tab.TextLabel, duration * 0.94, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
            end
            if tab.IconLabel then tab.IconLabel.TextTransparency = 0 end
            if tab.Button and tab.Button.Parent then
                local query = string.lower(tostring(searchBox.Text or ""))
                tab.Button.Visible = query == "" or string.find(string.lower(tab.Name), query, 1, true) ~= nil
            end
            if window.ActiveTab == tab then
                tab.Page.Visible = true
                tab.Page.Position = UDim2.fromOffset(10, 0)
                tween(tab.Page, duration, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
            end
        end)
    end

    local function revealAllTabsImmediately()
        tabDeploymentToken = tabDeploymentToken + 1
        tabDeploymentStarted = true
        for _, tab in ipairs(window.Tabs) do
            tab.Deployed = true
            if tab.Button and tab.Button.Parent then
                local query = string.lower(tostring(searchBox.Text or ""))
                local matches = query == "" or string.find(string.lower(tab.Name), query, 1, true) ~= nil
                tab.Button.Visible = matches
                tab.Button.BackgroundTransparency = 0.08
            end
            if tab.TextLabel then tab.TextLabel.TextTransparency = 0 end
            if tab.IconLabel then tab.IconLabel.TextTransparency = 0 end
            if tab.ButtonScale then tab.ButtonScale.Scale = 1 end
            if window.ActiveTab == tab and tab.Page then tab.Page.Visible = true end
        end
    end

    local function startTabDeployment()
        if not tabStagingEnabled or tabDeploymentStarted or window.Destroyed then
            if not tabStagingEnabled then revealAllTabsImmediately() end
            return
        end

        tabDeploymentStarted = true
        tabDeploymentToken = tabDeploymentToken + 1
        local token = tabDeploymentToken
        local totalTabs = #window.Tabs
        if totalTabs == 0 then
            if tabBootInfo and tabBootInfo.Parent then
                tabBootInfo.Text = "NO NAVIGATION MODULES / SKIPPED"
            end
            if tabBootProgressFill and tabBootProgressFill.Parent then
                tween(tabBootProgressFill, 0.22, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Sine)
            end
            return
        end

        -- Build the exact wave plan first because each wave may have a different
        -- tab count. Any unconfigured waves fall back to TabBatchSize (default 4).
        local deploymentWaves = {}
        local nextTabIndex = 1
        while nextTabIndex <= totalTabs do
            local waveNumber = #deploymentWaves + 1
            local waveSize = getTabBatchSize(waveNumber)
            local lastIndex = math.min(nextTabIndex + waveSize - 1, totalTabs)
            table.insert(deploymentWaves, {
                First = nextTabIndex,
                Last = lastIndex,
                Count = lastIndex - nextTabIndex + 1,
            })
            nextTabIndex = lastIndex + 1
        end

        local groupCount = #deploymentWaves
        -- Fit all waves into the intro deployment window. The configured delay is
        -- a maximum; menus with many waves automatically tighten the cadence.
        local groupInterval = math.min(tabBatchDelay, 2.5 / math.max(1, groupCount - 1))
        groupInterval = math.max(0.18, groupInterval)
        local motionDuration = math.clamp(groupInterval * 0.72, 0.16, 0.34)

        task.spawn(function()
            for groupNumber, wave in ipairs(deploymentWaves) do
                if window.Destroyed or token ~= tabDeploymentToken then break end

                local itemStagger = math.min(
                    tabRevealStagger,
                    math.max(0.012, (groupInterval - motionDuration) / math.max(1, wave.Count - 1))
                )
                if tabBootInfo and tabBootInfo.Parent then
                    tabBootInfo.Text = string.format(
                        "DEPLOYING TAB GROUP %02d/%02d  /  %02d OF %02d",
                        groupNumber, groupCount, wave.Last, totalTabs
                    )
                end
                for tabIndex = wave.First, wave.Last do
                    revealTab(window.Tabs[tabIndex], (tabIndex - wave.First) * itemStagger, motionDuration)
                end
                if tabBootProgressFill and tabBootProgressFill.Parent then
                    tween(tabBootProgressFill, math.min(0.3, groupInterval), {
                        Size = UDim2.new(wave.Last / totalTabs, 0, 1, 0),
                    }, Enum.EasingStyle.Quint)
                end
                if groupNumber < groupCount then task.wait(groupInterval) end
            end
            if token == tabDeploymentToken and tabBootInfo and tabBootInfo.Parent then
                tabBootInfo.Text = string.format("TAB DEPLOYMENT COMPLETE  /  %02d MODULES", totalTabs)
            end
        end)
    end

    local function finishOpeningSequence(restoreLayout)
        openingSequenceToken = openingSequenceToken + 1
        openingSequenceActive = false

        for _, animation in ipairs(openingSequenceTweens) do
            if animation then
                pcall(function()
                    animation:Cancel()
                end)
            end
        end
        table.clear(openingSequenceTweens)

        if openingOverlay and openingOverlay.Parent then
            openingOverlay:Destroy()
        end
        openingOverlay = nil
        revealAllTabsImmediately()

        if restoreLayout and not window.Destroyed and root.Parent then
            root.Rotation = 0
            rootScale.Scale = 1
            root.BackgroundTransparency = glassTransparency
            rootStroke.Transparency = 0.2
            topbar.Position = UDim2.fromOffset(0, 4)
            body.Position = UDim2.fromOffset(0, 66)
            body.Size = UDim2.new(1, 0, 1, -66)
            sidebar.Position = UDim2.fromOffset(12, 10)
            pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 10)
        end
    end

    -- Re-fit the window when the game viewport changes (resolution/orientation changes).
    local function updateResponsiveLayout()
        if window.Destroyed or not root.Parent then return end

        width, height = fitWindowSize(requestedWidth, requestedHeight)
        sidebarWidth = math.clamp(math.floor(width * 0.235), 118, 270)

        root.Size = UDim2.fromOffset(width, minimized and 66 or height)
        body.Position = UDim2.fromOffset(0, 66)
        body.Size = UDim2.new(1, 0, 1, -66)
        sidebar.Position = UDim2.fromOffset(12, 10)
        sidebar.Size = UDim2.new(0, sidebarWidth, 1, -20)
        pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 10)
        pageHolder.Size = UDim2.new(1, -(sidebarWidth + 36), 1, -20)
        contentModeLabel.Visible = width - sidebarWidth > 560
        statusPill.Visible = width > 660

        -- Re-center after a resolution change so the window cannot remain off-screen.
        root.Position = UDim2.fromScale(0.5, 0.5)
        if minimized and miniIcon.Parent then
            miniIcon.Position = UDim2.new(0.5, 0, 0, 30)
        end
    end

    local viewportConnection
    local function bindViewport()
        if viewportConnection then
            viewportConnection:Disconnect()
            viewportConnection = nil
        end
        local camera = workspace.CurrentCamera
        if camera then
            viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                task.defer(updateResponsiveLayout)
            end)
            trackConnection(viewportConnection)
        end
    end

    bindViewport()
    trackConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindViewport()
        task.defer(updateResponsiveLayout)
    end))

    -- Drag both the full window and the minimized icon. Movement is applied once
    -- per rendered frame while dragging, rather than once per input event. This
    -- keeps the menu aligned with the pointer without creating idle frame work.
    local cancelDrag = function() end
    do
        local dragging = false
        local dragTarget = nil
        local dragStartPointer = nil
        local dragStartCenter = nil
        local dragPointer = nil
        local dragInputType = nil
        local dragMoved = false
        local resizeDirection = nil
        local resizeStartSize = nil
        local suppressMiniClick = false
        local suppressClickToken = 0
        local dragRenderConnection = nil
        local DRAG_THRESHOLD = 4

        local function toVector2(position)
            return Vector2.new(position.X, position.Y)
        end

        local function getPointerPosition(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.MouseMovement then
                return UserInputService:GetMouseLocation()
            end
            return toVector2(input.Position)
        end

        local function pointInside(guiObject, point)
            local position = guiObject.AbsolutePosition
            local size = guiObject.AbsoluteSize
            return point.X >= position.X
                and point.X <= position.X + size.X
                and point.Y >= position.Y
                and point.Y <= position.Y + size.Y
        end

        local function clampCenter(center, guiSize)
            local viewport = getViewportSize()
            local halfSize = guiSize * 0.5
            local minX = math.min(halfSize.X + 8, viewport.X * 0.5)
            local maxX = math.max(viewport.X - halfSize.X - 8, minX)
            local minY = math.min(halfSize.Y + 8, viewport.Y * 0.5)
            local maxY = math.max(viewport.Y - halfSize.Y - 8, minY)

            return Vector2.new(
                math.clamp(center.X, minX, maxX),
                math.clamp(center.Y, minY, maxY)
            )
        end

        local function stopDrag()
            dragging = false
            dragTarget = nil
            dragStartPointer = nil
            dragStartCenter = nil
            dragPointer = nil
            dragInputType = nil
            dragMoved = false
            resizeDirection = nil
            resizeStartSize = nil

            if dragRenderConnection then
                dragRenderConnection:Disconnect()
                dragRenderConnection = nil
            end
        end

        cancelDrag = stopDrag

        local function applyResizedLayout(newWidth, newHeight, targetCenter)
            local viewport = getViewportSize()
            local maxWidth = math.max(240, math.min(1400, viewport.X - 24))
            local maxHeight = math.max(220, math.min(960, viewport.Y - 24))
            width = math.floor(math.clamp(newWidth, math.min(520, maxWidth), maxWidth))
            height = math.floor(math.clamp(newHeight, math.min(360, maxHeight), maxHeight))
            requestedWidth = width
            requestedHeight = height
            sidebarWidth = math.clamp(math.floor(width * 0.235), 118, 270)

            root.Size = UDim2.fromOffset(width, height)
            body.Position = UDim2.fromOffset(0, 66)
            body.Size = UDim2.new(1, 0, 1, -66)
            sidebar.Position = UDim2.fromOffset(12, 10)
            sidebar.Size = UDim2.new(0, sidebarWidth, 1, -20)
            pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 10)
            pageHolder.Size = UDim2.new(1, -(sidebarWidth + 36), 1, -20)
            contentModeLabel.Visible = width - sidebarWidth > 560
            statusPill.Visible = width > 660

            local halfSize = Vector2.new(width, height) * 0.5
            local minCenter = Vector2.new(halfSize.X + 8, halfSize.Y + 8)
            local maxCenter = Vector2.new(viewport.X - halfSize.X - 8, viewport.Y - halfSize.Y - 8)
            targetCenter = Vector2.new(
                math.clamp(targetCenter.X, math.min(minCenter.X, viewport.X * 0.5), math.max(maxCenter.X, viewport.X * 0.5)),
                math.clamp(targetCenter.Y, math.min(minCenter.Y, viewport.Y * 0.5), math.max(maxCenter.Y, viewport.Y * 0.5))
            )
            root.Position = UDim2.new(
                0.5, targetCenter.X - viewport.X * 0.5,
                0.5, targetCenter.Y - viewport.Y * 0.5
            )
        end

        local function updateDrag()
            if not dragging then return end

            if window.Destroyed or not screen.Parent then
                stopDrag()
                return
            end

            if dragTarget == "resize" then
                if minimized or not root.Visible or not resizeDirection or not resizeStartSize then
                    stopDrag()
                    return
                end

                local currentPointer
                if dragInputType == Enum.UserInputType.MouseButton1 then
                    currentPointer = UserInputService:GetMouseLocation()
                else
                    currentPointer = dragPointer
                end
                if not currentPointer then return end

                local delta = currentPointer - dragStartPointer
                if not dragMoved then
                    if delta.Magnitude < DRAG_THRESHOLD then return end
                    dragMoved = true
                end

                local viewport = getViewportSize()
                local maxWidth = math.max(240, math.min(1400, viewport.X - 24))
                local maxHeight = math.max(220, math.min(960, viewport.Y - 24))
                local minWidth = math.min(520, maxWidth)
                local minHeight = math.min(360, maxHeight)
                local nextWidth = math.clamp(
                    resizeStartSize.X + resizeDirection.X * delta.X,
                    minWidth,
                    maxWidth
                )
                local nextHeight = math.clamp(
                    resizeStartSize.Y + resizeDirection.Y * delta.Y,
                    minHeight,
                    maxHeight
                )
                local targetCenter = dragStartCenter + Vector2.new(
                    resizeDirection.X * (nextWidth - resizeStartSize.X) * 0.5,
                    resizeDirection.Y * (nextHeight - resizeStartSize.Y) * 0.5
                )
                applyResizedLayout(nextWidth, nextHeight, targetCenter)
                return
            end

            local object = dragTarget == "window" and root or miniIcon
            if not object.Parent or not object.Visible then
                stopDrag()
                return
            end

            local currentPointer
            if dragInputType == Enum.UserInputType.MouseButton1 then
                currentPointer = UserInputService:GetMouseLocation()
            else
                currentPointer = dragPointer
            end
            if not currentPointer then return end

            local delta = currentPointer - dragStartPointer
            if not dragMoved then
                if delta.Magnitude < DRAG_THRESHOLD then return end
                dragMoved = true
                if dragTarget == "icon" then
                    suppressMiniClick = true
                end
            end

            local targetCenter = clampCenter(
                dragStartCenter + delta,
                object.AbsoluteSize
            )

            if dragTarget == "window" then
                local viewport = getViewportSize()
                root.Position = UDim2.new(
                    0.5, targetCenter.X - (viewport.X * 0.5),
                    0.5, targetCenter.Y - (viewport.Y * 0.5)
                )
            else
                miniIcon.Position = UDim2.fromOffset(targetCenter.X, targetCenter.Y)
            end
        end

        local function beginDrag(input, target)
            if dragging then return end

            dragging = true
            dragTarget = target
            dragInputType = input.UserInputType
            dragStartPointer = getPointerPosition(input)
            dragPointer = dragStartPointer

            local object = target == "window" and root or miniIcon
            dragStartCenter = object.AbsolutePosition + (object.AbsoluteSize * 0.5)
            dragMoved = false
            resizeDirection = nil
            resizeStartSize = nil

            if dragRenderConnection then
                dragRenderConnection:Disconnect()
            end
            dragRenderConnection = RunService.RenderStepped:Connect(updateDrag)
        end

        local function beginResize(input, directionX, directionY)
            if dragging or minimized or not root.Visible then return end

            dragging = true
            dragTarget = "resize"
            dragInputType = input.UserInputType
            dragStartPointer = getPointerPosition(input)
            dragPointer = dragStartPointer
            dragStartCenter = root.AbsolutePosition + (root.AbsoluteSize * 0.5)
            dragMoved = false
            resizeDirection = Vector2.new(directionX, directionY)
            resizeStartSize = root.AbsoluteSize

            if dragRenderConnection then
                dragRenderConnection:Disconnect()
            end
            dragRenderConnection = RunService.RenderStepped:Connect(updateDrag)
        end

        -- Detect presses by screen position. Title text and other topbar children
        -- remain draggable; the minimize and close buttons keep their click actions.
        trackConnection(UserInputService.InputBegan:Connect(function(input)
            local inputType = input.UserInputType
            if inputType ~= Enum.UserInputType.MouseButton1
                and inputType ~= Enum.UserInputType.Touch then
                return
            end
            if openingSequenceActive or dragging then return end

            local point = getPointerPosition(input)
            if not minimized and root.Visible then
                for _, handle in ipairs(resizeHandles) do
                    if pointInside(handle.Button, point) then
                        beginResize(input, handle.X, handle.Y)
                        return
                    end
                end
            end

            if minimized and miniIcon.Visible and pointInside(miniIcon, point) then
                beginDrag(input, "icon")
                return
            end

            if not minimized and root.Visible and pointInside(topbar, point)
                and not pointInside(minimize, point)
                and not pointInside(close, point) then
                beginDrag(input, "window")
            end
        end))

        -- Touch InputObjects carry the latest finger position. Mouse position is
        -- sampled on RenderStepped for consistent frame-paced movement.
        trackConnection(UserInputService.TouchMoved:Connect(function(input)
            if dragging and dragInputType == Enum.UserInputType.Touch then
                dragPointer = toVector2(input.Position)
            end
        end))

        trackConnection(UserInputService.InputEnded:Connect(function(input)
            local inputType = input.UserInputType
            local matchingMouseEnd = inputType == Enum.UserInputType.MouseButton1
                and dragInputType == Enum.UserInputType.MouseButton1
            local matchingTouchEnd = inputType == Enum.UserInputType.Touch
                and dragInputType == Enum.UserInputType.Touch

            if dragging and (matchingMouseEnd or matchingTouchEnd) then
                local movedMiniIcon = dragTarget == "icon" and dragMoved
                stopDrag()

                if movedMiniIcon then
                    suppressMiniClick = true
                    suppressClickToken = suppressClickToken + 1
                    local token = suppressClickToken
                    task.delay(0.3, function()
                        if suppressClickToken == token then
                            suppressMiniClick = false
                        end
                    end)
                end
            end
        end))

        trackConnection(UserInputService.WindowFocusReleased:Connect(function()
            stopDrag()
            suppressMiniClick = false
            suppressClickToken = suppressClickToken + 1
        end))

        trackConnection(miniIcon.MouseButton1Click:Connect(function()
            if suppressMiniClick then
                suppressMiniClick = false
                suppressClickToken = suppressClickToken + 1
                return
            end
            window:SetMinimized(false)
        end))
    end
    local function setMinimized(shouldMinimize)
        shouldMinimize = shouldMinimize == true
        if window.Destroyed or minimized == shouldMinimize then return end

        cancelDrag()
        if shouldMinimize then
            -- Capture every tab, not only the active one, so switching tabs after
            -- restoring the menu also returns each page to its previous position.
            scrollRestoreToken = scrollRestoreToken + 1
            captureTabScrollPositions()
            finishOpeningSequence(true)
        end
        minimized = shouldMinimize
        if minimized then
            -- Dock the restore pill at the top-center, like an iPhone Dynamic Island.
            miniIcon.AnchorPoint = Vector2.new(0.5, 0.5)
            miniIcon.Position = UDim2.new(0.5, 0, 0, 30)
            miniIcon.Size = UDim2.fromOffset(30, 30)
            miniIcon.Visible = true
            miniIconScale.Scale = 0.82
            miniIslandTitle.TextTransparency = 1
            miniIslandDot.BackgroundTransparency = 1

            tween(rootScale, 0.22, { Scale = 0.12 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            tween(root, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(rootStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(miniIcon, 0.32, { Size = UDim2.fromOffset(188, 44) }, Enum.EasingStyle.Back)
            tween(miniIconScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
            tween(miniIslandTitle, 0.22, { TextTransparency = 0 }, Enum.EasingStyle.Sine)
            tween(miniIslandDot, 0.22, { BackgroundTransparency = 0 }, Enum.EasingStyle.Sine)

            task.delay(0.21, function()
                if root.Parent and minimized then
                    root.Visible = false
                end
            end)
        else
            miniIcon.Visible = false
            miniIcon.Size = UDim2.fromOffset(188, 44)
            miniIconScale.Scale = 0.82
            miniIslandTitle.TextTransparency = 0
            miniIslandDot.BackgroundTransparency = 0
            root.Visible = true
            body.Visible = true
            rootScale.Scale = 0.78
            root.BackgroundTransparency = 1
            rootStroke.Transparency = 1

            tween(rootScale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back)
            tween(root, 0.32, { BackgroundTransparency = glassTransparency }, Enum.EasingStyle.Sine)
            tween(rootStroke, 0.32, { Transparency = 0.2 }, Enum.EasingStyle.Sine)
            restoreTabScrollPositions(true)
        end
    end

    minimize.MouseButton1Click:Connect(function()
        setMinimized(true)
    end)

    function window:SetMinimized(state)
        setMinimized(state)
    end

    function window:IsMinimized()
        return minimized
    end

    close.MouseButton1Click:Connect(function()
        window:Destroy()
    end)

    function window:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        finishOpeningSequence(false)
        cancelDrag()

        for _, connection in ipairs(self.Connections) do
            if connection and connection.Connected then
                connection:Disconnect()
            end
        end
        table.clear(self.Connections)

        tween(rootScale, 0.2, { Scale = 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(root, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        tween(rootStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.22, function()
            if screen.Parent then
                screen:Destroy()
            end
        end)
    end

    function window:SetTitle(newTitle)
        titleLabel.Text = tostring(newTitle)
    end

    function window:Notify(notifyOptions)
        notifyOptions = notifyOptions or {}
        local card = make("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 320, 0, 18),
            Size = UDim2.fromOffset(285, 76),
            BackgroundColor3 = theme.Surface,
            BackgroundTransparency = 0.16,
            BorderSizePixel = 0,
        }, screen)
        corner(card, 11)
        applyGlass(card, theme, {
            BackgroundTransparency = 0.16,
            Tint = 0.1 * glassIntensity,
            StrokeTransparency = 0.3,
            Animated = glassAnimationEnabled,
            Speed = 8,
        })
        local cardScale = make("UIScale", { Scale = 0.96 }, card)
        tween(cardScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
        local accent = make("Frame", {
            Size = UDim2.new(0, 3, 1, -18),
            Position = UDim2.fromOffset(9, 9),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
        }, card)
        corner(accent, 3)
        local heading = textLabel(card, tostring(notifyOptions.Title or "PhongUI"), 13, theme.Text, Enum.Font.GothamBold)
        heading.Position = UDim2.fromOffset(22, 10)
        heading.Size = UDim2.new(1, -32, 0, 22)
        local message = textLabel(card, tostring(notifyOptions.Content or ""), 11, theme.Muted)
        message.Position = UDim2.fromOffset(22, 34)
        message.Size = UDim2.new(1, -32, 0, 29)
        tween(card, 0.3, { Position = UDim2.new(1, -18, 0, 18) })
        task.delay(tonumber(notifyOptions.Duration) or 3, function()
            if card.Parent then
                tween(card, 0.25, { Position = UDim2.new(1, 320, 0, 18) })
                task.wait(0.27)
                if card.Parent then card:Destroy() end
            end
        end)
    end

    local defaultTabIcons = {
        ["Auto farm"] = "◉",
        Farm = "◉",
        Overview = "◷",
        ["Combat & skills"] = "⚔",
        ["Visuals & ESP"] = "◎",
        Settings = "☷",
        Sea = "≈",
    }

    local function refreshTabSearch()
        local query = string.lower(tostring(searchBox.Text or ""))
        for _, registeredTab in ipairs(window.Tabs) do
            local matches = query == "" or string.find(string.lower(registeredTab.Name), query, 1, true) ~= nil
            registeredTab.Button.Visible = registeredTab.Deployed and matches
        end
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(refreshTabSearch)

    function window:CreateTab(tabName)
        tabName = tostring(tabName or "Tab")
        local tabButton = make("TextButton", {
            Name = "Tab_" .. tabName:gsub("%W", ""),
            AutoButtonColor = false,
            BackgroundColor3 = Color3.fromRGB(31, 32, 37),
            BackgroundTransparency = tabStagingEnabled and 1 or 0.12,
            Size = UDim2.new(1, 0, 0, 42),
            Text = "",
            Visible = not tabStagingEnabled,
            LayoutOrder = 10 + #window.Tabs,
        }, sidebar)
        corner(tabButton, 10)
        local tabOutline, tabGradient = applyGlass(tabButton, theme, {
            BackgroundTransparency = 0.12,
            Tint = 0.035 * glassIntensity,
            StrokeTransparency = 0.76,
            Thickness = 1,
            Animated = false,
        })
        addGlassButtonFX(tabButton, theme, {
            Outline = tabOutline,
            Gradient = tabGradient,
            TintBackground = false,
            Shine = true,
            OutlineTransparency = 0.76,
            HoverScale = 1.012,
            PressScale = 0.988,
        })
        local tabButtonScale = make("UIScale", { Scale = tabStagingEnabled and 0.9 or 1 }, tabButton)
        local tabIconValue = (type(options.TabIcons) == "table" and options.TabIcons[tabName]) or defaultTabIcons[tabName] or "◇"
        local tabGlyph = textLabel(tabButton, tostring(tabIconValue), 15, theme.Muted, Enum.Font.GothamMedium)
        tabGlyph.Name = "TabIcon"
        tabGlyph.TextXAlignment = Enum.TextXAlignment.Center
        tabGlyph.Position = UDim2.fromOffset(8, 0)
        tabGlyph.Size = UDim2.fromOffset(25, 42)
        tabGlyph.ZIndex = tabButton.ZIndex + 2
        local tabText = textLabel(tabButton, tabName, 12, Color3.fromRGB(205, 205, 208), Enum.Font.GothamMedium)
        tabText.TextStrokeTransparency = 0.58
        if tabStagingEnabled then tabText.TextTransparency = 1 end
        tabText.ZIndex = tabButton.ZIndex + 2
        tabText.Position = UDim2.fromOffset(39, 0)
        tabText.Size = UDim2.new(1, -48, 1, 0)

        local indicator = make("Frame", {
            Name = "ActiveIndicator",
            Position = UDim2.fromOffset(0, 9),
            Size = UDim2.fromOffset(3, 0),
            BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = tabButton.ZIndex + 1,
        }, tabButton)
        corner(indicator, 3)
        addGradient(indicator, theme, glassAnimationEnabled)

        local page, pageColumns = createContentPage(pageViewport, theme)
        local pageScale = make("UIScale", { Scale = 1 }, page)
        local tab = {
            Name = tabName,
            Button = tabButton,
            Page = page,
            Indicator = indicator,
            Outline = tabOutline,
            PageScale = pageScale,
            ButtonScale = tabButtonScale,
            Deployed = not tabStagingEnabled,
            Sections = {},
            SectionColumnCounts = {0, 0},
        }

        local function selectTab()
            for _, existing in ipairs(window.Tabs) do
                existing.Page.Visible = false
                existing.Page.Position = UDim2.fromOffset(10, 0)
                existing.Indicator.Visible = false
                existing.Indicator.Size = UDim2.fromOffset(3, 0)
                tween(existing.Button, 0.22, {
                    BackgroundColor3 = Color3.fromRGB(31, 32, 37),
                    BackgroundTransparency = 0.12,
                }, Enum.EasingStyle.Sine)
                if existing.Outline and existing.Outline.Parent then
                    tween(existing.Outline, 0.22, {
                        Color = theme.Stroke,
                        Transparency = 0.76,
                    }, Enum.EasingStyle.Sine)
                end
                existing.TextLabel.TextColor3 = Color3.fromRGB(205, 205, 208)
                existing.TextLabel.Font = Enum.Font.GothamMedium
                if existing.IconLabel then existing.IconLabel.TextColor3 = theme.Muted end
            end

            page.Visible = tab.Deployed == true
            mainPageTitle.Text = tabName
            mainPageSubtitle.Text = "CONFIGURATION  /  " .. string.upper(tabName)
            contentModeLabel.Text = string.format("%02d MODULES", #tab.Sections)
            page.Position = UDim2.fromOffset(15, 0)
            pageScale.Scale = 0.988
            tween(page, 0.32, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
            tween(pageScale, 0.34, { Scale = 1 }, Enum.EasingStyle.Back)
            window.ActiveTab = tab
            tween(tabButton, 0.24, {
                BackgroundColor3 = Color3.fromRGB(57, 54, 45),
                BackgroundTransparency = 0.04,
            }, Enum.EasingStyle.Sine)
            tween(tabOutline, 0.24, {
                Color = theme.Accent,
                Transparency = 0.24,
            }, Enum.EasingStyle.Sine)
            tween(indicator, 0.28, { Size = UDim2.fromOffset(3, 20) }, Enum.EasingStyle.Back)
            indicator.Visible = true
            tabText.TextColor3 = theme.Text
            tabText.Font = Enum.Font.GothamBold
            tabGlyph.TextColor3 = theme.Accent
            tab.IconLabel = tabGlyph
        end

        tab.TextLabel = tabText
        tab.IconLabel = tabGlyph
        tabButton.MouseButton1Click:Connect(selectTab)
        table.insert(window.Tabs, tab)
        refreshTabSearch()

        function tab:CreateSection(sectionName)
            local columnIndex = (self.SectionColumnCounts[1] <= self.SectionColumnCounts[2]) and 1 or 2
            self.SectionColumnCounts[columnIndex] = self.SectionColumnCounts[columnIndex] + 1
            local sectionParent = pageColumns[columnIndex]
            local sectionOrder = self.SectionColumnCounts[columnIndex]
            local section = make("Frame", {
                Name = "Section",
                BackgroundColor3 = Color3.fromRGB(25, 26, 31),
                BackgroundTransparency = 0.04,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 45),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = sectionOrder,
            }, sectionParent)
            corner(section, 14)
            applyGlass(section, theme, {
                BackgroundTransparency = 0.04,
                Tint = 0.028 * glassIntensity,
                StrokeTransparency = 0.72,
                Thickness = 1,
                Animated = glassAnimationEnabled,
                Speed = 14,
            })
            local sectionScale = make("UIScale", { Scale = 0.985 }, section)
            task.defer(function()
                if section.Parent then
                    tween(sectionScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
                end
            end)
            padding(section, 12, 12, 10, 12)

            local layout = make("UIListLayout", {
                Padding = UDim.new(0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, section)

            local sectionHeader = make("Frame", {
                Name = "SectionHeader",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 26),
                LayoutOrder = 0,
            }, section)
            local heading = textLabel(sectionHeader, tostring(sectionName or "Section"), 13, theme.Text, Enum.Font.GothamBold)
            heading.Position = UDim2.fromOffset(2, 0)
            heading.Size = UDim2.new(1, -42, 1, 0)
            heading.ZIndex = 3
            local sectionCaret = textLabel(sectionHeader, "⌄", 14, theme.Muted, Enum.Font.GothamMedium)
            sectionCaret.TextXAlignment = Enum.TextXAlignment.Center
            sectionCaret.AnchorPoint = Vector2.new(1, 0)
            sectionCaret.Position = UDim2.new(1, -2, 0, 0)
            sectionCaret.Size = UDim2.fromOffset(22, 26)
            sectionCaret.ZIndex = 3
            local sectionDivider = make("Frame", {
                Name = "SectionDivider",
                Position = UDim2.new(0, -12, 1, 3),
                Size = UDim2.new(1, 24, 0, 1),
                BackgroundColor3 = theme.Stroke,
                BackgroundTransparency = 0.68,
                BorderSizePixel = 0,
            }, sectionHeader)
            local api = {}

            function api:CreateButton(control)
                control = control or {}
                local button, caption = makeButton(section, theme, tostring(control.Name or "Button"), 36)
                button.LayoutOrder = 1 + #section:GetChildren()
                button.MouseButton1Click:Connect(function()
                    if type(control.Callback) == "function" then
                        task.spawn(control.Callback)
                    end
                end)
                return button
            end

            -- Gold pill action row: left-side label with a right-aligned Click button.
            -- Existing CreateButton remains unchanged for backward compatibility.
            function api:CreateActionButton(control)
                control = control or {}
                local row, button = makeGoldActionRow(section, theme, control)
                row.LayoutOrder = 1 + #section:GetChildren()

                button.MouseButton1Click:Connect(function()
                    if control.Disabled == true then return end
                    if type(control.Callback) == "function" then
                        task.spawn(control.Callback)
                    end
                end)

                return button, row
            end

            -- Alias for scripts that prefer the more literal CreateClickButton name.
            function api:CreateClickButton(control)
                return self:CreateActionButton(control)
            end

            function api:CreateToggle(control)
                control = control or {}
                local value = control.Default == true
                local row = make("Frame", {
                    BackgroundColor3 = Color3.fromRGB(39, 40, 46),
                    BackgroundTransparency = 0.03,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 42),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(row, 9)
                local rowOutline, rowGradient = applyGlass(row, theme, {
                    BackgroundTransparency = 0.03,
                    Tint = 0.025 * glassIntensity,
                    StrokeTransparency = 0.78,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })
                local label = textLabel(row, tostring(control.Name or "Toggle"), 13, theme.Text, Enum.Font.GothamSemibold)
                label.Position = UDim2.fromOffset(13, 0)
                label.Size = UDim2.new(1, -72, 1, 0)
                local track = make("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(38, 21),
                    BackgroundColor3 = value and theme.Accent or theme.Background,
                    BorderSizePixel = 0,
                }, row)
                corner(track, 12)
                local trackRim = stroke(track, value and theme.Accent or theme.Stroke, value and 0.24 or 0.72, 1)
                local knob = make("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(15, 15),
                    BackgroundColor3 = Color3.fromRGB(245, 248, 255),
                    BorderSizePixel = 0,
                }, track)
                corner(knob, 10)
                local knobScale = make("UIScale", { Scale = 1 }, knob)
                local knobHighlight = make("Frame", {
                    Name = "KnobSpecular",
                    Position = UDim2.fromOffset(3, 2),
                    Size = UDim2.new(1, -6, 0, 3),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0.28,
                    BorderSizePixel = 0,
                    Active = false,
                    Selectable = false,
                }, knob)
                corner(knobHighlight, 3)

                local toggleButton = make("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Text = "",
                    ZIndex = row.ZIndex + 1,
                }, row)
                addGlassButtonFX(toggleButton, theme, {
                    Surface = row,
                    Outline = rowOutline,
                    Gradient = rowGradient,
                    AnimateGradient = false,
                    Scale = false,
                    Shine = false,
                    OutlineTransparency = 0.72,
                    HoverScale = 1,
                    PressScale = 1,
                })

                local togglePulseToken = 0
                local function setValue(nextValue, fireCallback)
                    value = nextValue == true
                    togglePulseToken = togglePulseToken + 1
                    local pulseToken = togglePulseToken
                    tween(track, 0.22, { BackgroundColor3 = value and theme.Accent:Lerp(theme.Accent2, 0.28) or theme.Background }, Enum.EasingStyle.Sine)
                    tween(trackRim, 0.22, {
                        Color = value and theme.Accent or theme.Stroke,
                        Transparency = value and 0.16 or 0.74,
                    }, Enum.EasingStyle.Sine)
                    tween(knob, 0.24, {
                        Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    }, Enum.EasingStyle.Back)
                    tween(knobScale, 0.12, { Scale = 1.1 }, Enum.EasingStyle.Quad)
                    task.delay(0.12, function()
                        if pulseToken == togglePulseToken and knobScale.Parent then
                            tween(knobScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
                        end
                    end)
                    if fireCallback ~= false and type(control.Callback) == "function" then
                        task.spawn(control.Callback, value)
                    end
                end

                toggleButton.MouseButton1Click:Connect(function()
                    setValue(not value, true)
                end)

                local toggleApi = {}
                function toggleApi:Set(nextValue) setValue(nextValue, true) end
                function toggleApi:Get() return value end
                return toggleApi
            end

            function api:CreateSlider(control)
                control = control or {}
                local min = tonumber(control.Min) or 0
                local max = tonumber(control.Max) or 100
                if max <= min then max = min + 1 end
                local value = math.clamp(tonumber(control.Default) or min, min, max)

                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 58),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(row, 9)
                applyGlass(row, theme, {
                    BackgroundTransparency = 0.18,
                    Tint = 0.055 * glassIntensity,
                    StrokeTransparency = 0.72,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })
                local label = textLabel(row, tostring(control.Name or "Slider"), 12, theme.Text, Enum.Font.GothamMedium)
                label.Position = UDim2.fromOffset(11, 5)
                label.Size = UDim2.new(1, -70, 0, 20)
                local valueLabel = textLabel(row, tostring(value), 11, theme.Accent, Enum.Font.GothamBold)
                valueLabel.TextXAlignment = Enum.TextXAlignment.Right
                valueLabel.Position = UDim2.new(1, -55, 0, 5)
                valueLabel.Size = UDim2.fromOffset(43, 20)
                local bar = make("Frame", {
                    Position = UDim2.fromOffset(11, 37),
                    Size = UDim2.new(1, -22, 0, 6),
                    BackgroundColor3 = theme.Background,
                    BorderSizePixel = 0,
                }, row)
                corner(bar, 5)
                local fill = make("Frame", {
                    Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                    BackgroundColor3 = theme.Accent,
                    BorderSizePixel = 0,
                }, bar)
                corner(fill, 5)
                make("UIGradient", {
                    Color = ColorSequence.new(theme.Accent, theme.Accent2),
                    Rotation = 0,
                }, fill)
                local thumb = make("Frame", {
                    Name = "SliderGlassThumb",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = Color3.fromRGB(242, 250, 255),
                    BorderSizePixel = 0,
                    ZIndex = bar.ZIndex + 2,
                }, bar)
                corner(thumb, 99)
                stroke(thumb, theme.Accent, 0.12, 1.15)
                local thumbScale = make("UIScale", { Scale = 1 }, thumb)
                local hit = make("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 24),
                    Position = UDim2.fromOffset(0, -9),
                    Text = "",
                }, bar)

                local dragging = false
                local function setFromX(x)
                    local barWidth = bar.AbsoluteSize.X
                    if barWidth <= 0 then return end
                    local ratio = math.clamp((x - bar.AbsolutePosition.X) / barWidth, 0, 1)
                    value = min + (max - min) * ratio
                    if control.Rounding ~= false then value = math.floor(value + 0.5) end
                    valueLabel.Text = tostring(value)
                    ratio = (value - min) / (max - min)
                    tween(fill, 0.07, { Size = UDim2.new(ratio, 0, 1, 0) }, Enum.EasingStyle.Sine)
                    tween(thumb, 0.07, { Position = UDim2.new(ratio, 0, 0.5, 0) }, Enum.EasingStyle.Sine)
                    if type(control.Callback) == "function" then
                        task.spawn(control.Callback, value)
                    end
                end
                hit.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        tween(thumbScale, 0.12, { Scale = 1.28 }, Enum.EasingStyle.Back)
                        setFromX(input.Position.X)
                    end
                end)
                trackConnection(UserInputService.InputChanged:Connect(function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        setFromX(input.Position.X)
                    end
                end))
                trackConnection(UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                        tween(thumbScale, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
                    end
                end))

                local sliderApi = {}
                function sliderApi:Set(nextValue)
                    value = math.clamp(tonumber(nextValue) or min, min, max)
                    if control.Rounding ~= false then value = math.floor(value + 0.5) end
                    valueLabel.Text = tostring(value)
                    local ratio = (value - min) / (max - min)
                    fill.Size = UDim2.new(ratio, 0, 1, 0)
                    thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
                    if type(control.Callback) == "function" then task.spawn(control.Callback, value) end
                end
                function sliderApi:Get() return value end
                return sliderApi
            end

            function api:CreateDropdown(control)
                control = control or {}
                local optionsList = control.Options or {}
                local selected = control.Default
                local expanded = false
                local holder = make("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 38),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                local button = make("TextButton", {
                    AutoButtonColor = false,
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 38),
                    Text = "",
                }, holder)
                corner(button, 9)
                local dropdownOutline, dropdownGradient = applyGlass(button, theme, {
                    BackgroundTransparency = 0.16,
                    Tint = 0.06 * glassIntensity,
                    StrokeTransparency = 0.65,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 11,
                })
                addGlassButtonFX(button, theme, {
                    Outline = dropdownOutline,
                    Gradient = dropdownGradient,
                    AnimateGradient = false,
                    Shine = true,
                    OutlineTransparency = 0.65,
                    HoverScale = 1.012,
                    PressScale = 0.985,
                })
                local label = textLabel(button, tostring(control.Name or "Dropdown"), 12, theme.Text, Enum.Font.GothamMedium)
                label.ZIndex = button.ZIndex + 2
                label.Position = UDim2.fromOffset(11, 0)
                label.Size = UDim2.new(0.5, -10, 1, 0)
                local current = textLabel(button, tostring(selected or "Select"), 11, theme.Accent, Enum.Font.GothamMedium)
                current.TextXAlignment = Enum.TextXAlignment.Right
                current.Position = UDim2.new(0.5, 0, 0, 0)
                current.Size = UDim2.new(0.5, -25, 1, 0)
                current.ZIndex = button.ZIndex + 2
                local arrow = textLabel(button, "⌄", 16, theme.Muted)
                arrow.TextXAlignment = Enum.TextXAlignment.Center
                arrow.Position = UDim2.new(1, -25, 0, 0)
                arrow.Size = UDim2.fromOffset(18, 38)
                arrow.ZIndex = button.ZIndex + 2

                local choices = make("Frame", {
                    Position = UDim2.fromOffset(0, 43),
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Visible = false,
                }, holder)
                corner(choices, 8)
                applyGlass(choices, theme, {
                    BackgroundTransparency = 0.12,
                    Tint = 0.08 * glassIntensity,
                    StrokeTransparency = 0.58,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 10,
                })
                local choiceLayout = make("UIListLayout", {
                    Padding = UDim.new(0, 3),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, choices)
                padding(choices, 5, 5, 5, 5)

                local function choose(option)
                    selected = option
                    current.Text = tostring(option)
                    expanded = false
                    arrow.Text = "⌄"
                    tween(choices, 0.24, { Size = UDim2.new(1, 0, 0, 0) }, Enum.EasingStyle.Quint)
                    tween(arrow, 0.22, { Rotation = 0 }, Enum.EasingStyle.Quint)
                    task.delay(0.25, function()
                        if not expanded and choices.Parent then choices.Visible = false end
                    end)
                    if type(control.Callback) == "function" then task.spawn(control.Callback, option) end
                end

                for index, option in ipairs(optionsList) do
                    local choice = make("TextButton", {
                        AutoButtonColor = false,
                        BackgroundColor3 = theme.Surface,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, 29),
                        Text = tostring(option),
                        TextColor3 = theme.Text,
                        TextSize = 11,
                        Font = Enum.Font.Gotham,
                        LayoutOrder = index,
                    }, choices)
                    corner(choice, 6)
                    local choiceOutline, choiceGradient = applyGlass(choice, theme, {
                        BackgroundTransparency = 0.16,
                        Tint = 0.045,
                        StrokeTransparency = 0.72,
                        Animated = false,
                    })
                    addGlassButtonFX(choice, theme, {
                        Outline = choiceOutline,
                        Gradient = choiceGradient,
                        Shine = false,
                        OutlineTransparency = 0.72,
                        HoverScale = 1.008,
                        PressScale = 0.985,
                    })
                    choice.MouseButton1Click:Connect(function() choose(option) end)
                end

                button.MouseButton1Click:Connect(function()
                    expanded = not expanded
                    choices.Visible = true
                    local targetHeight = expanded and math.min(#optionsList * 32 + 10, 150) or 0
                    tween(choices, 0.26, { Size = UDim2.new(1, 0, 0, targetHeight) }, Enum.EasingStyle.Quint)
                    arrow.Text = "⌄"
                    tween(arrow, 0.24, { Rotation = expanded and 180 or 0 }, Enum.EasingStyle.Quint)
                end)

                local dropdownApi = {}
                function dropdownApi:Set(option) choose(option) end
                function dropdownApi:Get() return selected end
                return dropdownApi
            end

            function api:CreateSelectionBox(control)
                control = control or {}
                local optionsList = type(control.Options) == "table" and control.Options or {}
                local boxHeight = math.clamp(tonumber(control.Height) or 132, 78, 260)
                local compactHeight = 40
                local expanded = false
                local selected = nil

                -- Accept the default only when it exists in the provided options.
                for _, option in ipairs(optionsList) do
                    if option == control.Default then
                        selected = option
                        break
                    end
                end

                local holder = make("Frame", {
                    Name = "SelectionBox",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, compactHeight),
                    ClipsDescendants = false,
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)

                -- Compact glass header: the option list stays hidden until the arrow is pressed.
                local header = make("Frame", {
                    Name = "SelectionHeader",
                    BackgroundColor3 = theme.Surface2,
                    BackgroundTransparency = 0.14,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, compactHeight),
                }, holder)
                corner(header, 9)
                local selectionHeaderOutline, selectionHeaderGradient = applyGlass(header, theme, {
                    BackgroundTransparency = 0.14,
                    Tint = 0.08 * glassIntensity,
                    StrokeTransparency = 0.58,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 9,
                })

                local heading = textLabel(header, tostring(control.Name or "Select an item"), 12, theme.Text, Enum.Font.GothamMedium)
                heading.Position = UDim2.fromOffset(11, 0)
                heading.Size = UDim2.new(0.42, -12, 1, 0)

                local selectedLabel = textLabel(header, "", 11, theme.Accent, Enum.Font.GothamMedium)
                selectedLabel.TextXAlignment = Enum.TextXAlignment.Right
                selectedLabel.Position = UDim2.new(0.42, 0, 0, 0)
                selectedLabel.Size = UDim2.new(0.58, -43, 1, 0)

                local arrowButton = make("TextButton", {
                    Name = "ExpandArrow",
                    AutoButtonColor = false,
                    BackgroundColor3 = theme.Surface,
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -6, 0.5, 0),
                    Size = UDim2.fromOffset(28, 28),
                    Text = "⌄",
                    TextColor3 = theme.Text,
                    TextSize = 18,
                    Font = Enum.Font.GothamMedium,
                }, header)
                corner(arrowButton, 8)
                addGlassButtonFX(arrowButton, theme, {
                    Surface = header,
                    Outline = selectionHeaderOutline,
                    Gradient = selectionHeaderGradient,
                    AnimateGradient = false,
                    Scale = false,
                    Shine = false,
                    OutlineTransparency = 0.58,
                    HoverScale = 1,
                    PressScale = 1,
                })

                local panel = make("Frame", {
                    Name = "OptionsPanel",
                    Position = UDim2.fromOffset(0, compactHeight + 5),
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundColor3 = theme.Surface2,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Visible = false,
                }, holder)
                corner(panel, 9)
                local panelStroke = applyGlass(panel, theme, {
                    BackgroundTransparency = 0.14,
                    Tint = 0.07 * glassIntensity,
                    StrokeTransparency = 0.56,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 10,
                })
                panel.BackgroundTransparency = 1
                panelStroke.Transparency = 1

                local scrolling = make("ScrollingFrame", {
                    Name = "Options",
                    Position = UDim2.fromOffset(4, 4),
                    Size = UDim2.new(1, -8, 1, -8),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = theme.Accent,
                }, panel)
                padding(scrolling, 2, 4, 2, 2)
                make("UIListLayout", {
                    Padding = UDim.new(0, 4),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, scrolling)

                local optionRows = {}

                local function setExpanded(state)
                    state = state == true
                    if expanded == state then return end
                    expanded = state

                    if expanded then
                        panel.Visible = true
                        panel.BackgroundTransparency = 1
                        panelStroke.Transparency = 1
                        tween(holder, 0.24, {
                            Size = UDim2.new(1, 0, 0, compactHeight + 5 + boxHeight),
                        }, Enum.EasingStyle.Quint)
                        tween(panel, 0.24, {
                            Size = UDim2.new(1, 0, 0, boxHeight),
                            BackgroundTransparency = 0.14,
                        }, Enum.EasingStyle.Quint)
                        tween(panelStroke, 0.22, { Transparency = 0.56 })
                        tween(arrowButton, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint)
                    else
                        tween(holder, 0.2, {
                            Size = UDim2.new(1, 0, 0, compactHeight),
                        }, Enum.EasingStyle.Quint)
                        tween(panel, 0.2, {
                            Size = UDim2.new(1, 0, 0, 0),
                            BackgroundTransparency = 1,
                        }, Enum.EasingStyle.Quint)
                        tween(panelStroke, 0.16, { Transparency = 1 })
                        tween(arrowButton, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quint)
                        task.delay(0.22, function()
                            if not expanded and panel.Parent then
                                panel.Visible = false
                            end
                        end)
                    end
                end

                local function refreshSelection()
                    selectedLabel.Text = selected ~= nil
                        and tostring(selected)
                        or tostring(control.Placeholder or "No selection")

                    for _, row in ipairs(optionRows) do
                        local isSelected = row.Value == selected
                        tween(row.Button, 0.13, {
                            BackgroundColor3 = isSelected
                                and theme.Accent:Lerp(theme.Surface, 0.72)
                                or theme.Surface,
                        })
                        row.Indicator.Text = isSelected and "●" or "○"
                        row.Indicator.TextColor3 = isSelected and theme.Accent or theme.Muted
                        row.Label.TextColor3 = isSelected and theme.Text or theme.Muted
                        row.Outline.Transparency = isSelected and 0.16 or 0.78
                        row.Outline.Color = isSelected and theme.Accent or theme.Stroke
                    end
                end

                local function choose(option, fireCallback)
                    selected = option
                    refreshSelection()
                    if expanded then
                        setExpanded(false)
                    end
                    if fireCallback ~= false and type(control.Callback) == "function" then
                        task.spawn(control.Callback, selected)
                    end
                end

                for index, option in ipairs(optionsList) do
                    local optionButton = make("TextButton", {
                        Name = "Option_" .. tostring(index),
                        AutoButtonColor = false,
                        BackgroundColor3 = theme.Surface,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, -2, 0, 30),
                        Text = "",
                        LayoutOrder = index,
                    }, scrolling)
                    corner(optionButton, 7)
                    local optionOutline, optionGradient = applyGlass(optionButton, theme, {
                        BackgroundTransparency = 0.16,
                        Tint = 0.035,
                        StrokeTransparency = 0.78,
                        Animated = false,
                    })
                    addGlassButtonFX(optionButton, theme, {
                        Outline = optionOutline,
                        Gradient = optionGradient,
                        TintBackground = false,
                        Shine = false,
                        OutlineTransparency = 0.78,
                        HoverScale = 1.008,
                        PressScale = 0.985,
                    })

                    local optionLabel = textLabel(optionButton, tostring(option), 11, theme.Muted, Enum.Font.Gotham)
                    optionLabel.Position = UDim2.fromOffset(10, 0)
                    optionLabel.Size = UDim2.new(1, -38, 1, 0)

                    local indicator = textLabel(optionButton, "○", 14, theme.Muted, Enum.Font.GothamBold)
                    indicator.TextXAlignment = Enum.TextXAlignment.Center
                    indicator.Position = UDim2.new(1, -29, 0, 0)
                    indicator.Size = UDim2.fromOffset(20, 30)

                    local row = {
                        Value = option,
                        Button = optionButton,
                        Label = optionLabel,
                        Indicator = indicator,
                        Outline = optionOutline,
                    }
                    table.insert(optionRows, row)
                    optionButton.MouseButton1Click:Connect(function()
                        choose(option, true)
                    end)
                end

                if #optionsList == 0 then
                    local emptyLabel = textLabel(scrolling, tostring(control.EmptyText or "No options available"), 11, theme.Muted)
                    emptyLabel.Size = UDim2.new(1, -4, 0, 30)
                    emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
                end

                arrowButton.MouseButton1Click:Connect(function()
                    setExpanded(not expanded)
                end)

                local selectionBoxApi = {}

                function selectionBoxApi:Get()
                    return selected
                end

                function selectionBoxApi:Set(option, fireCallback)
                    if option == nil then
                        choose(nil, fireCallback)
                        return true
                    end

                    for _, availableOption in ipairs(optionsList) do
                        if availableOption == option then
                            choose(availableOption, fireCallback)
                            return true
                        end
                    end

                    return false
                end

                function selectionBoxApi:Clear(fireCallback)
                    choose(nil, fireCallback)
                end

                function selectionBoxApi:GetOptions()
                    local copy = {}
                    for index, option in ipairs(optionsList) do
                        copy[index] = option
                    end
                    return copy
                end

                function selectionBoxApi:SetExpanded(state)
                    setExpanded(state)
                end

                function selectionBoxApi:IsExpanded()
                    return expanded
                end

                refreshSelection()
                return selectionBoxApi
            end

            -- Multi-selection glass box for choosing several independent options.
            -- Single-choice controls should use CreateSelectionBox instead.
            function api:CreateMultiSelectionBox(control)
                control = control or {}
                local optionsList = type(control.Options) == "table" and control.Options or {}
                local boxHeight = math.clamp(tonumber(control.Height) or 156, 78, 280)
                local compactHeight = 40
                local expanded = false
                local selectedSet = {}
                local selectedOrder = {}

                local function isAvailable(option)
                    for _, available in ipairs(optionsList) do
                        if available == option then
                            return true
                        end
                    end
                    return false
                end

                local function copySelected()
                    local result = {}
                    for _, option in ipairs(selectedOrder) do
                        if selectedSet[option] then
                            table.insert(result, option)
                        end
                    end
                    return result
                end

                local defaults = control.Defaults
                if type(defaults) == "table" then
                    if #defaults > 0 then
                        for _, option in ipairs(defaults) do
                            if isAvailable(option) and not selectedSet[option] then
                                selectedSet[option] = true
                                table.insert(selectedOrder, option)
                            end
                        end
                    else
                        for _, option in ipairs(optionsList) do
                            if defaults[option] == true then
                                selectedSet[option] = true
                                table.insert(selectedOrder, option)
                            end
                        end
                    end
                elseif control.Default ~= nil and isAvailable(control.Default) then
                    selectedSet[control.Default] = true
                    table.insert(selectedOrder, control.Default)
                end

                local holder = make("Frame", {
                    Name = "MultiSelectionBox",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, compactHeight),
                    ClipsDescendants = false,
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)

                local header = make("Frame", {
                    Name = "SelectionHeader",
                    BackgroundColor3 = theme.Surface2,
                    BackgroundTransparency = 0.14,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, compactHeight),
                }, holder)
                corner(header, 9)
                local headerOutline, headerGradient = applyGlass(header, theme, {
                    BackgroundTransparency = 0.14,
                    Tint = 0.08 * glassIntensity,
                    StrokeTransparency = 0.58,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 9,
                })

                local heading = textLabel(
                    header,
                    tostring(control.Name or "Select multiple items"),
                    12,
                    theme.Text,
                    Enum.Font.GothamMedium
                )
                heading.Position = UDim2.fromOffset(11, 0)
                heading.Size = UDim2.new(0.42, -12, 1, 0)

                local selectedLabel = textLabel(header, "", 11, theme.Accent, Enum.Font.GothamMedium)
                selectedLabel.TextXAlignment = Enum.TextXAlignment.Right
                selectedLabel.Position = UDim2.new(0.42, 0, 0, 0)
                selectedLabel.Size = UDim2.new(0.58, -43, 1, 0)

                local arrowButton = make("TextButton", {
                    Name = "ExpandArrow",
                    AutoButtonColor = false,
                    BackgroundColor3 = theme.Surface,
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -6, 0.5, 0),
                    Size = UDim2.fromOffset(28, 28),
                    Text = "⌄",
                    TextColor3 = theme.Text,
                    TextSize = 18,
                    Font = Enum.Font.GothamMedium,
                }, header)
                corner(arrowButton, 8)
                addGlassButtonFX(arrowButton, theme, {
                    Surface = header,
                    Outline = headerOutline,
                    Gradient = headerGradient,
                    AnimateGradient = false,
                    Scale = false,
                    Shine = false,
                    OutlineTransparency = 0.58,
                    HoverScale = 1,
                    PressScale = 1,
                })

                local panel = make("Frame", {
                    Name = "OptionsPanel",
                    Position = UDim2.fromOffset(0, compactHeight + 5),
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundColor3 = theme.Surface2,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Visible = false,
                }, holder)
                corner(panel, 9)
                local panelStroke = applyGlass(panel, theme, {
                    BackgroundTransparency = 0.14,
                    Tint = 0.07 * glassIntensity,
                    StrokeTransparency = 0.56,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 10,
                })
                panel.BackgroundTransparency = 1
                panelStroke.Transparency = 1

                local scrolling = make("ScrollingFrame", {
                    Name = "Options",
                    Position = UDim2.fromOffset(4, 4),
                    Size = UDim2.new(1, -8, 1, -8),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = theme.Accent,
                }, panel)
                padding(scrolling, 2, 4, 2, 2)
                make("UIListLayout", {
                    Padding = UDim.new(0, 4),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, scrolling)

                local optionRows = {}

                local function refreshSelection()
                    local selected = copySelected()
                    if #selected == 0 then
                        selectedLabel.Text = tostring(control.Placeholder or "No selection")
                    elseif #selected <= 2 then
                        local names = {}
                        for _, option in ipairs(selected) do
                            table.insert(names, tostring(option))
                        end
                        selectedLabel.Text = table.concat(names, ", ")
                    else
                        selectedLabel.Text = tostring(#selected) .. " selected"
                    end

                    for _, row in ipairs(optionRows) do
                        local isSelected = selectedSet[row.Value] == true
                        tween(row.Button, 0.13, {
                            BackgroundColor3 = isSelected
                                and theme.Accent:Lerp(theme.Surface, 0.72)
                                or theme.Surface,
                        })
                        row.Indicator.Text = isSelected and "✓" or "○"
                        row.Indicator.TextColor3 = isSelected and theme.Accent or theme.Muted
                        row.Label.TextColor3 = isSelected and theme.Text or theme.Muted
                        row.Outline.Transparency = isSelected and 0.16 or 0.78
                        row.Outline.Color = isSelected and theme.Accent or theme.Stroke
                    end
                end

                local function setExpanded(state)
                    state = state == true
                    if expanded == state then return end
                    expanded = state

                    if expanded then
                        panel.Visible = true
                        panel.BackgroundTransparency = 1
                        panelStroke.Transparency = 1
                        tween(holder, 0.24, {
                            Size = UDim2.new(1, 0, 0, compactHeight + 5 + boxHeight),
                        }, Enum.EasingStyle.Quint)
                        tween(panel, 0.24, {
                            Size = UDim2.new(1, 0, 0, boxHeight),
                            BackgroundTransparency = 0.14,
                        }, Enum.EasingStyle.Quint)
                        tween(panelStroke, 0.22, { Transparency = 0.56 })
                        tween(arrowButton, 0.2, { Rotation = 180 }, Enum.EasingStyle.Quint)
                    else
                        tween(holder, 0.2, {
                            Size = UDim2.new(1, 0, 0, compactHeight),
                        }, Enum.EasingStyle.Quint)
                        tween(panel, 0.2, {
                            Size = UDim2.new(1, 0, 0, 0),
                            BackgroundTransparency = 1,
                        }, Enum.EasingStyle.Quint)
                        tween(panelStroke, 0.16, { Transparency = 1 })
                        tween(arrowButton, 0.2, { Rotation = 0 }, Enum.EasingStyle.Quint)
                        task.delay(0.22, function()
                            if not expanded and panel.Parent then
                                panel.Visible = false
                            end
                        end)
                    end
                end

                local function choose(option, nextValue, fireCallback)
                    if not isAvailable(option) then return false end

                    local isSelected = selectedSet[option] == true
                    if nextValue == nil then
                        nextValue = not isSelected
                    else
                        nextValue = nextValue == true
                    end

                    if nextValue and not isSelected then
                        selectedSet[option] = true
                        table.insert(selectedOrder, option)
                    elseif not nextValue and isSelected then
                        selectedSet[option] = nil
                        for index = #selectedOrder, 1, -1 do
                            if selectedOrder[index] == option then
                                table.remove(selectedOrder, index)
                                break
                            end
                        end
                    end

                    refreshSelection()
                    if fireCallback ~= false and type(control.Callback) == "function" then
                        task.spawn(control.Callback, copySelected(), option, nextValue)
                    end
                    return true
                end

                for index, option in ipairs(optionsList) do
                    local optionButton = make("TextButton", {
                        Name = "Option_" .. tostring(index),
                        AutoButtonColor = false,
                        BackgroundColor3 = theme.Surface,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, -2, 0, 30),
                        Text = "",
                        LayoutOrder = index,
                    }, scrolling)
                    corner(optionButton, 7)
                    local optionOutline, optionGradient = applyGlass(optionButton, theme, {
                        BackgroundTransparency = 0.16,
                        Tint = 0.035,
                        StrokeTransparency = 0.78,
                        Animated = false,
                    })
                    addGlassButtonFX(optionButton, theme, {
                        Outline = optionOutline,
                        Gradient = optionGradient,
                        TintBackground = false,
                        Shine = false,
                        OutlineTransparency = 0.78,
                        HoverScale = 1.008,
                        PressScale = 0.985,
                    })

                    local optionLabel = textLabel(optionButton, tostring(option), 11, theme.Muted, Enum.Font.Gotham)
                    optionLabel.Position = UDim2.fromOffset(10, 0)
                    optionLabel.Size = UDim2.new(1, -38, 1, 0)

                    local indicator = textLabel(optionButton, "○", 14, theme.Muted, Enum.Font.GothamBold)
                    indicator.TextXAlignment = Enum.TextXAlignment.Center
                    indicator.Position = UDim2.new(1, -29, 0, 0)
                    indicator.Size = UDim2.fromOffset(20, 30)

                    local row = {
                        Value = option,
                        Button = optionButton,
                        Label = optionLabel,
                        Indicator = indicator,
                        Outline = optionOutline,
                    }
                    table.insert(optionRows, row)
                    optionButton.MouseButton1Click:Connect(function()
                        choose(option, nil, true)
                    end)
                end

                if #optionsList == 0 then
                    local emptyLabel = textLabel(
                        scrolling,
                        tostring(control.EmptyText or "No options available"),
                        11,
                        theme.Muted
                    )
                    emptyLabel.Size = UDim2.new(1, -4, 0, 30)
                    emptyLabel.TextXAlignment = Enum.TextXAlignment.Center
                end

                arrowButton.MouseButton1Click:Connect(function()
                    setExpanded(not expanded)
                end)

                local multiSelectionApi = {}

                function multiSelectionApi:Get()
                    return copySelected()
                end

                function multiSelectionApi:Set(option, enabled, fireCallback)
                    if type(option) == "table" then
                        local requested = option
                        local shouldFireCallback = enabled ~= false
                        selectedSet = {}
                        selectedOrder = {}

                        if #requested > 0 then
                            for _, requestedOption in ipairs(requested) do
                                if isAvailable(requestedOption) and not selectedSet[requestedOption] then
                                    selectedSet[requestedOption] = true
                                    table.insert(selectedOrder, requestedOption)
                                end
                            end
                        else
                            for _, available in ipairs(optionsList) do
                                if requested[available] == true then
                                    selectedSet[available] = true
                                    table.insert(selectedOrder, available)
                                end
                            end
                        end

                        refreshSelection()
                        if shouldFireCallback and type(control.Callback) == "function" then
                            task.spawn(control.Callback, copySelected(), nil, nil)
                        end
                        return true
                    end
                    return choose(option, enabled, fireCallback)
                end

                function multiSelectionApi:Toggle(option, fireCallback)
                    return choose(option, nil, fireCallback)
                end

                function multiSelectionApi:Clear(fireCallback)
                    selectedSet = {}
                    selectedOrder = {}
                    refreshSelection()
                    if fireCallback ~= false and type(control.Callback) == "function" then
                        task.spawn(control.Callback, {}, nil, false)
                    end
                end

                function multiSelectionApi:GetOptions()
                    local copy = {}
                    for index, option in ipairs(optionsList) do
                        copy[index] = option
                    end
                    return copy
                end

                function multiSelectionApi:SetExpanded(state)
                    setExpanded(state)
                end

                function multiSelectionApi:IsExpanded()
                    return expanded
                end

                refreshSelection()
                return multiSelectionApi
            end

            -- Compact multi-group skill selector. This is a UI-only control:
            -- it stores selection state and reports it through the optional callback.
            function api:CreateSkillSelector(control)
                control = control or {}

                local skillNames = type(control.Skills) == "table" and control.Skills or {"X", "C", "Z", "V", "F"}
                local groupDefinitions = {
                    {Key = "Melee", Label = "Select Skills Melee:"},
                    {Key = "Sword", Label = "Select Skills Sword:"},
                    {Key = "Gun", Label = "Select Skills Gun:"},
                    {Key = "BloxFruit", Label = "Select Skills Blox Fruit:"},
                }
                local defaults = type(control.Defaults) == "table" and control.Defaults or {}
                local expandedConfig = control.ExpandedGroups
                local compactHeight = 38
                local optionHeight = 30
                local optionGap = 4
                local panelPadding = 10
                local panelHeight = panelPadding + (#skillNames * optionHeight)
                    + (math.max(0, #skillNames - 1) * optionGap)

                local selector = make("Frame", {
                    Name = "SkillSelector",
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)

                local selectorLayout = make("UIListLayout", {
                    Padding = UDim.new(0, 7),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, selector)

                local selectorHeading = textLabel(
                    selector,
                    tostring(control.Name or "Setting Hold and Select Skill"),
                    13,
                    theme.Text,
                    Enum.Font.GothamBold
                )
                selectorHeading.Size = UDim2.new(1, 0, 0, 21)
                selectorHeading.LayoutOrder = 0

                local values = {}
                local groupControls = {}

                local function copyValues()
                    local result = {}
                    for groupKey, skillValues in pairs(values) do
                        result[groupKey] = {}
                        for skillName, enabled in pairs(skillValues) do
                            result[groupKey][skillName] = enabled
                        end
                    end
                    return result
                end

                local function getDefaultFor(groupKey, skillName)
                    local groupDefaults = defaults[groupKey]
                    if type(groupDefaults) == "boolean" then
                        return groupDefaults
                    end
                    if type(groupDefaults) == "table" then
                        if type(groupDefaults[skillName]) == "boolean" then
                            return groupDefaults[skillName]
                        end
                        for _, selectedName in ipairs(groupDefaults) do
                            if selectedName == skillName then
                                return true
                            end
                        end
                        return false
                    end
                    return control.Default == true
                end

                local function shouldStartExpanded(groupKey)
                    if expandedConfig == nil then
                        return groupKey == "BloxFruit"
                    end
                    if type(expandedConfig) == "string" then
                        return expandedConfig == groupKey
                    end
                    if type(expandedConfig) == "table" then
                        if expandedConfig[groupKey] ~= nil then
                            return expandedConfig[groupKey] == true
                        end
                        for _, requestedGroup in ipairs(expandedConfig) do
                            if requestedGroup == groupKey then
                                return true
                            end
                        end
                    end
                    return false
                end

                local function refreshSkill(groupKey, skillName)
                    local group = groupControls[groupKey]
                    local row = group and group.Rows[skillName]
                    if not row then return end

                    local enabled = values[groupKey][skillName] == true
                    tween(row.Button, 0.18, {
                        BackgroundColor3 = enabled
                            and theme.Accent:Lerp(theme.Surface2, 0.62)
                            or theme.Surface,
                    }, Enum.EasingStyle.Sine)
                    tween(row.Outline, 0.18, {
                        Color = enabled and theme.Accent or theme.Stroke,
                        Transparency = enabled and 0.18 or 0.78,
                    }, Enum.EasingStyle.Sine)
                    row.Label.TextColor3 = enabled and theme.Text or theme.Muted
                    row.Check.Text = enabled and "✓" or ""
                    row.Check.TextColor3 = theme.Text
                end

                local function setSkill(groupKey, skillName, nextValue, fireCallback)
                    if not values[groupKey] or values[groupKey][skillName] == nil then
                        return false
                    end

                    values[groupKey][skillName] = nextValue == true
                    refreshSkill(groupKey, skillName)

                    if fireCallback ~= false and type(control.Callback) == "function" then
                        task.spawn(
                            control.Callback,
                            groupKey,
                            skillName,
                            values[groupKey][skillName],
                            copyValues()
                        )
                    end
                    return true
                end

                for groupIndex, groupDefinition in ipairs(groupDefinitions) do
                    local groupKey = groupDefinition.Key
                    values[groupKey] = {}

                    for _, skillName in ipairs(skillNames) do
                        values[groupKey][skillName] = getDefaultFor(groupKey, skillName)
                    end

                    local groupHolder = make("Frame", {
                        Name = "SkillGroup_" .. groupKey,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, compactHeight),
                        ClipsDescendants = true,
                        LayoutOrder = groupIndex,
                    }, selector)

                    local header = make("TextButton", {
                        Name = "SkillGroupHeader",
                        AutoButtonColor = false,
                        BackgroundColor3 = theme.Surface2,
                        BackgroundTransparency = 0.16,
                        BorderSizePixel = 0,
                        Size = UDim2.new(1, 0, 0, compactHeight),
                        Text = "",
                    }, groupHolder)
                    corner(header, 9)
                    local headerOutline, headerGradient = applyGlass(header, theme, {
                        BackgroundTransparency = 0.16,
                        Tint = 0.065 * glassIntensity,
                        StrokeTransparency = 0.62,
                        Animated = glassAnimationEnabled,
                        AnimateStroke = false,
                        Speed = 10,
                    })
                    addGlassButtonFX(header, theme, {
                        Outline = headerOutline,
                        Gradient = headerGradient,
                        AnimateGradient = false,
                        Shine = true,
                        OutlineTransparency = 0.62,
                        HoverScale = 1.008,
                        PressScale = 0.985,
                    })

                    local groupLabel = textLabel(
                        header,
                        groupDefinition.Label,
                        12,
                        theme.Text,
                        Enum.Font.GothamBold
                    )
                    groupLabel.Position = UDim2.fromOffset(12, 0)
                    groupLabel.Size = UDim2.new(1, -52, 1, 0)
                    groupLabel.ZIndex = header.ZIndex + 2

                    local arrow = textLabel(header, "›", 21, theme.Text, Enum.Font.GothamMedium)
                    arrow.TextXAlignment = Enum.TextXAlignment.Center
                    arrow.Position = UDim2.new(1, -36, 0, 0)
                    arrow.Size = UDim2.fromOffset(28, compactHeight)
                    arrow.ZIndex = header.ZIndex + 2

                    local panel = make("Frame", {
                        Name = "SkillOptionsPanel",
                        Position = UDim2.fromOffset(0, compactHeight + 5),
                        Size = UDim2.new(1, 0, 0, 0),
                        BackgroundColor3 = theme.Surface,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ClipsDescendants = true,
                        Visible = false,
                    }, groupHolder)
                    corner(panel, 9)
                    local panelOutline = applyGlass(panel, theme, {
                        BackgroundTransparency = 0.14,
                        Tint = 0.055 * glassIntensity,
                        StrokeTransparency = 0.62,
                        Animated = glassAnimationEnabled,
                        AnimateStroke = false,
                        Speed = 11,
                    })
                    panel.BackgroundTransparency = 1
                    panelOutline.Transparency = 1

                    -- Keep the glass reflection layers outside the list layout.
                    local optionsContent = make("Frame", {
                        Name = "SkillOptionsContent",
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Size = UDim2.fromScale(1, 1),
                    }, panel)
                    padding(optionsContent, 6, 6, 5, 5)
                    make("UIListLayout", {
                        Padding = UDim.new(0, optionGap),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }, optionsContent)

                    local groupControl = {
                        Holder = groupHolder,
                        Header = header,
                        Arrow = arrow,
                        Panel = panel,
                        PanelOutline = panelOutline,
                        Expanded = false,
                        Rows = {},
                    }
                    groupControls[groupKey] = groupControl

                    for skillIndex, skillNameValue in ipairs(skillNames) do
                        local skillName = tostring(skillNameValue)
                        -- Keep state keys consistent with the visible skill labels.
                        if values[groupKey][skillName] == nil then
                            values[groupKey][skillName] = getDefaultFor(groupKey, skillName)
                        end

                        local optionButton = make("TextButton", {
                            Name = "Skill_" .. skillName:gsub("%W", ""),
                            AutoButtonColor = false,
                            BackgroundColor3 = theme.Surface,
                            BorderSizePixel = 0,
                            Size = UDim2.new(1, 0, 0, optionHeight),
                            Text = "",
                            LayoutOrder = skillIndex,
                        }, optionsContent)
                        corner(optionButton, 7)
                        local optionOutline = stroke(optionButton, theme.Stroke, 0.78, 1)

                        local optionLabel = textLabel(
                            optionButton,
                            skillName,
                            12,
                            theme.Muted,
                            Enum.Font.GothamBold
                        )
                        optionLabel.Position = UDim2.fromOffset(11, 0)
                        optionLabel.Size = UDim2.new(1, -46, 1, 0)

                        local check = textLabel(
                            optionButton,
                            "",
                            18,
                            theme.Text,
                            Enum.Font.GothamBlack
                        )
                        check.TextXAlignment = Enum.TextXAlignment.Center
                        check.Position = UDim2.new(1, -35, 0, 0)
                        check.Size = UDim2.fromOffset(25, optionHeight)

                        groupControl.Rows[skillName] = {
                            Button = optionButton,
                            Outline = optionOutline,
                            Label = optionLabel,
                            Check = check,
                        }

                        optionButton.MouseButton1Click:Connect(function()
                            setSkill(groupKey, skillName, not values[groupKey][skillName], true)
                        end)
                        refreshSkill(groupKey, skillName)
                    end

                    local expanded = false
                    local function setExpanded(state, instant)
                        state = state == true
                        if expanded == state then return end
                        expanded = state
                        groupControl.Expanded = expanded

                        local targetPanelHeight = expanded and panelHeight or 0
                        local targetHolderHeight = expanded
                            and (compactHeight + 5 + panelHeight)
                            or compactHeight

                        if expanded then
                            panel.Visible = true
                            if instant then
                                groupHolder.Size = UDim2.new(1, 0, 0, targetHolderHeight)
                                panel.Size = UDim2.new(1, 0, 0, targetPanelHeight)
                                panel.BackgroundTransparency = 0.14
                                panelOutline.Transparency = 0.62
                                arrow.Rotation = 90
                            else
                                panel.BackgroundTransparency = 1
                                panelOutline.Transparency = 1
                                tween(groupHolder, 0.24, {
                                    Size = UDim2.new(1, 0, 0, targetHolderHeight),
                                }, Enum.EasingStyle.Quint)
                                tween(panel, 0.24, {
                                    Size = UDim2.new(1, 0, 0, targetPanelHeight),
                                    BackgroundTransparency = 0.14,
                                }, Enum.EasingStyle.Quint)
                                tween(panelOutline, 0.22, {Transparency = 0.62})
                                tween(arrow, 0.2, {Rotation = 90}, Enum.EasingStyle.Quint)
                            end
                        else
                            if instant then
                                groupHolder.Size = UDim2.new(1, 0, 0, compactHeight)
                                panel.Size = UDim2.new(1, 0, 0, 0)
                                panel.BackgroundTransparency = 1
                                panelOutline.Transparency = 1
                                arrow.Rotation = 0
                                panel.Visible = false
                            else
                                tween(groupHolder, 0.2, {
                                    Size = UDim2.new(1, 0, 0, compactHeight),
                                }, Enum.EasingStyle.Quint)
                                tween(panel, 0.2, {
                                    Size = UDim2.new(1, 0, 0, 0),
                                    BackgroundTransparency = 1,
                                }, Enum.EasingStyle.Quint)
                                tween(panelOutline, 0.16, {Transparency = 1})
                                tween(arrow, 0.2, {Rotation = 0}, Enum.EasingStyle.Quint)
                                task.delay(0.22, function()
                                    if not expanded and panel.Parent then
                                        panel.Visible = false
                                    end
                                end)
                            end
                        end
                    end

                    groupControl.SetExpanded = setExpanded
                    header.MouseButton1Click:Connect(function()
                        setExpanded(not expanded, false)
                    end)

                    if shouldStartExpanded(groupKey) then
                        setExpanded(true, true)
                    end
                end

                local selectorApi = {}

                function selectorApi:Get(groupName, skillName)
                    if groupName == nil then
                        return copyValues()
                    end
                    if values[groupName] == nil then
                        return nil
                    end
                    if skillName == nil then
                        local groupCopy = {}
                        for name, enabled in pairs(values[groupName]) do
                            groupCopy[name] = enabled
                        end
                        return groupCopy
                    end
                    return values[groupName][skillName]
                end

                function selectorApi:Set(groupName, skillName, enabled, fireCallback)
                    return setSkill(groupName, skillName, enabled, fireCallback)
                end

                function selectorApi:SetGroupExpanded(groupName, state)
                    local group = groupControls[groupName]
                    if not group then return false end
                    group.SetExpanded(state, false)
                    return true
                end

                function selectorApi:IsGroupExpanded(groupName)
                    local group = groupControls[groupName]
                    return group and group.Expanded or false
                end

                function selectorApi:SetAll(enabled, fireCallback)
                    for groupKey, groupValues in pairs(values) do
                        for skillName in pairs(groupValues) do
                            setSkill(groupKey, skillName, enabled, fireCallback)
                        end
                    end
                end

                return selectorApi
            end

            function api:CreateTextbox(control)
                control = control or {}
                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 40),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(row, 9)
                local textboxOutline = applyGlass(row, theme, {
                    BackgroundTransparency = 0.18,
                    Tint = 0.075 * glassIntensity,
                    StrokeTransparency = 0.68,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })
                local textboxFocusGlow = stroke(row, theme.Accent, 0.9, 2)
                local box = make("TextBox", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(1, -22, 1, 0),
                    ClearTextOnFocus = false,
                    PlaceholderText = tostring(control.Placeholder or control.Name or "Enter text..."),
                    PlaceholderColor3 = theme.Muted,
                    Text = tostring(control.Default or ""),
                    TextColor3 = theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                box.Focused:Connect(function()
                    tween(textboxOutline, 0.2, {
                        Color = theme.Accent,
                        Transparency = 0.22,
                    }, Enum.EasingStyle.Sine)
                    tween(textboxFocusGlow, 0.24, {
                        Transparency = 0.68,
                        Thickness = 2.4,
                    }, Enum.EasingStyle.Sine)
                end)
                box.FocusLost:Connect(function(enterPressed)
                    tween(textboxOutline, 0.22, {
                        Color = theme.Stroke,
                        Transparency = 0.68,
                    }, Enum.EasingStyle.Sine)
                    tween(textboxFocusGlow, 0.22, {
                        Transparency = 0.9,
                        Thickness = 1.5,
                    }, Enum.EasingStyle.Sine)
                    if type(control.Callback) == "function" then
                        task.spawn(control.Callback, box.Text, enterPressed)
                    end
                end)
                local textboxApi = {}
                function textboxApi:Set(value) box.Text = tostring(value) end
                function textboxApi:Get() return box.Text end
                return textboxApi
            end

            function api:CreateLabel(control)
                control = control or {}
                local label = textLabel(section, tostring(control.Name or control.Text or "Label"), 12, theme.Muted)
                label.Size = UDim2.new(1, 0, 0, 24)
                label.LayoutOrder = 1 + #section:GetChildren()
                local labelApi = {}
                function labelApi:Set(value) label.Text = tostring(value) end
                return labelApi
            end

            -- One-line status indicator with a public Set/Get API.
            function api:CreateStatus(control)
                control = control or {}
                local statusValue = control.Default == true

                local row = make("Frame", {
                    Name = "Status_" .. tostring(control.Name or "Status"):gsub("%W", ""),
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 36),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(row, 9)
                applyGlass(row, theme, {
                    BackgroundTransparency = 0.2,
                    Tint = 0.05 * glassIntensity,
                    StrokeTransparency = 0.76,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })

                local nameLabel = textLabel(
                    row,
                    tostring(control.Name or "Status"),
                    12,
                    theme.Text,
                    Enum.Font.GothamMedium
                )
                nameLabel.Position = UDim2.fromOffset(11, 0)
                nameLabel.Size = UDim2.new(1, -105, 1, 0)

                local valueLabel = textLabel(row, "", 11, theme.Muted, Enum.Font.GothamBold)
                valueLabel.TextXAlignment = Enum.TextXAlignment.Right
                valueLabel.Position = UDim2.new(1, -91, 0, 0)
                valueLabel.Size = UDim2.fromOffset(80, 36)

                local function setStatus(nextValue)
                    statusValue = nextValue == true
                    valueLabel.Text = statusValue and "✓ Có" or "✕ Không"
                    valueLabel.TextColor3 = statusValue
                        and Color3.fromRGB(92, 235, 155)
                        or Color3.fromRGB(255, 112, 125)
                end

                local statusApi = {}
                function statusApi:Set(nextValue)
                    setStatus(nextValue)
                end
                function statusApi:Get()
                    return statusValue
                end

                setStatus(statusValue)
                return statusApi
            end

            function api:CreateParagraph(control)
                control = control or {}
                local frame = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 64),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(frame, 8)
                applyGlass(frame, theme, {
                    BackgroundTransparency = 0.16,
                    Tint = 0.06 * glassIntensity,
                    StrokeTransparency = 0.72,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })
                padding(frame, 10, 10, 8, 8)
                local layout = make("UIListLayout", { Padding = UDim.new(0, 3) }, frame)
                local headingText = tostring(control.Title or "Information")
                local bodyText = tostring(control.Content or "")
                local headingLabel = textLabel(frame, headingText, 12, theme.Text, Enum.Font.GothamBold)
                headingLabel.Size = UDim2.new(1, 0, 0, 19)
                local bodyLabel = textLabel(frame, bodyText, 11, theme.Muted)
                bodyLabel.Size = UDim2.new(1, 0, 0, 18)
                bodyLabel.TextWrapped = true
                bodyLabel.AutomaticSize = Enum.AutomaticSize.Y
                local paragraphApi = {}
                function paragraphApi:Set(value) bodyLabel.Text = tostring(value) end
                return paragraphApi
            end

            function api:CreateDivider()
                local line = make("Frame", {
                    BackgroundColor3 = theme.Stroke,
                    BackgroundTransparency = 0.35,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 1),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                return line
            end

            table.insert(tab.Sections, api)
            if window.ActiveTab == tab then
                contentModeLabel.Text = string.format("%02d MODULES", #tab.Sections)
            end
            return api
        end

        if #window.Tabs == 1 then selectTab() end
        return tab
    end

    -- Cinematic one-time entrance: extended Aurora boot, precision reticle,
    -- layered scan passes, and a staged interface deployment.
    -- Set OpeningAnimation = false in CreateWindow options to skip the sequence.
    local function playOpeningSequence()
        if options.OpeningAnimation == false then
            root.Rotation = 0
            rootScale.Scale = 1
            root.BackgroundTransparency = glassTransparency
            rootStroke.Transparency = 0.2
            return
        end

        openingSequenceActive = true
        openingSequenceToken = openingSequenceToken + 1
        local sequenceToken = openingSequenceToken
        local bootState

        local function addEntranceTween(object, duration, properties, style, direction, delaySeconds)
            if not object then return nil end
            local animation = TweenService:Create(
                object,
                TweenInfo.new(
                    duration,
                    style or Enum.EasingStyle.Quint,
                    direction or Enum.EasingDirection.Out
                ),
                properties
            )
            table.insert(openingSequenceTweens, animation)

            if delaySeconds and delaySeconds > 0 then
                task.delay(delaySeconds, function()
                    if openingSequenceActive
                        and openingSequenceToken == sequenceToken
                        and object.Parent then
                        animation:Play()
                    end
                end)
            else
                animation:Play()
            end
            return animation
        end

        local function setBootStage(delaySeconds, message, color)
            task.delay(delaySeconds, function()
                if openingSequenceActive
                    and openingSequenceToken == sequenceToken
                    and bootState
                    and bootState.Parent then
                    bootState.Text = message
                    bootState.TextColor3 = color or theme.Text
                end
            end)
        end

        -- Start with the shell just outside its final visual state. The whole
        -- sequence is finite; no new RenderStepped loop or permanent tween is added.
        root.Rotation = -1.8
        rootScale.Scale = 0.76
        root.BackgroundTransparency = 1
        rootStroke.Transparency = 1
        topbar.Position = UDim2.fromOffset(0, -18)
        body.Position = UDim2.fromOffset(0, 76)
        body.Size = UDim2.new(1, 0, 1, -76)
        sidebar.Position = UDim2.fromOffset(-14, 12)
        pageHolder.Position = UDim2.fromOffset(sidebarWidth + 38, 10)

        local veil = make("Frame", {
            Name = "AuroraBootVeil",
            BackgroundColor3 = theme.Background,
            BackgroundTransparency = 0.34,
            BorderSizePixel = 0,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            Active = true,
            Selectable = false,
            ZIndex = 50,
        }, root)
        openingOverlay = veil

        local veilGradient = make("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.Background:Lerp(theme.Accent2, 0.34)),
                ColorSequenceKeypoint.new(0.48, theme.Background:Lerp(theme.Accent, 0.22)),
                ColorSequenceKeypoint.new(1, theme.Background:Lerp(theme.Accent2, 0.30)),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.48),
                NumberSequenceKeypoint.new(0.5, 0.64),
                NumberSequenceKeypoint.new(1, 0.48),
            }),
            Rotation = 18,
            Offset = Vector2.new(-0.35, 0),
        }, veil)
        local veilStroke = stroke(veil, theme.Accent, 0.22, 1.35)

        -- Sparse technical grid: enough depth to read as a HUD without cluttering the menu.
        local grid = make("Frame", {
            Name = "AuroraBootGrid",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 51,
        }, veil)
        local gridLines = {}
        for index = 1, 8 do
            local line = make("Frame", {
                Name = "GridV" .. index,
                Position = UDim2.new(index / 9, 0, 0, 0),
                Size = UDim2.new(0, 1, 1, 0),
                BackgroundColor3 = theme.Accent,
                BackgroundTransparency = 0.93,
                BorderSizePixel = 0,
                ZIndex = 51,
            }, grid)
            table.insert(gridLines, line)
        end
        for index = 1, 4 do
            local line = make("Frame", {
                Name = "GridH" .. index,
                Position = UDim2.new(0, 0, index / 5, 0),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = theme.Accent2,
                BackgroundTransparency = 0.94,
                BorderSizePixel = 0,
                ZIndex = 51,
            }, grid)
            table.insert(gridLines, line)
        end

        local brand = textLabel(veil, "PHONGUI  //  AURORA INTERFACE", 10, theme.Accent, Enum.Font.GothamBold)
        brand.Position = UDim2.fromOffset(17, 13)
        brand.Size = UDim2.new(1, -34, 0, 17)
        brand.TextTransparency = 1
        brand.ZIndex = 55

        local buildInfo = textLabel(veil, "VISUAL ENGINE  /  CORE INITIALIZATION", 8, theme.Muted, Enum.Font.Code)
        buildInfo.Position = UDim2.fromOffset(18, 31)
        buildInfo.Size = UDim2.new(1, -36, 0, 13)
        buildInfo.TextTransparency = 1
        buildInfo.ZIndex = 55

        local buildTag = textLabel(veil, "BOOT  //  01.12", 8, theme.Accent2, Enum.Font.Code)
        buildTag.Position = UDim2.new(1, -118, 0, 15)
        buildTag.Size = UDim2.fromOffset(100, 14)
        buildTag.TextXAlignment = Enum.TextXAlignment.Right
        buildTag.TextTransparency = 1
        buildTag.ZIndex = 55

        local headerRule = make("Frame", {
            Name = "BootHeaderRule",
            Position = UDim2.fromOffset(18, 49),
            Size = UDim2.new(1, -36, 0, 1),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 52,
        }, veil)

        -- Central precision reticle with rotating markers.
        local reticleCenterY = 0.405
        local function createReticleRing(name, diameter, color, initialRotation, thickness)
            local ring = make("Frame", {
                Name = name,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, reticleCenterY, 0),
                Size = UDim2.fromOffset(diameter, diameter),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Rotation = initialRotation,
                ZIndex = 52,
            }, veil)
            corner(ring, math.floor(diameter / 2))
            local ringOutline = stroke(ring, color, 0.28, thickness)
            local marker = make("Frame", {
                Name = "ReticleMarker",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0, 2),
                Size = UDim2.fromOffset(7, 2),
                BackgroundColor3 = color,
                BackgroundTransparency = 0.05,
                BorderSizePixel = 0,
                ZIndex = 53,
            }, ring)
            corner(marker, 2)
            return ring, ringOutline
        end

        local outerRing, outerRingStroke = createReticleRing("AuroraReticleOuter", 128, theme.Accent, -24, 1.35)
        local innerRing, innerRingStroke = createReticleRing("AuroraReticleInner", 92, theme.Accent2, 18, 1.1)

        local core = make("Frame", {
            Name = "AuroraCoreNode",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, reticleCenterY, 0),
            Size = UDim2.fromOffset(11, 11),
            BackgroundColor3 = Color3.fromRGB(232, 250, 255),
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            ZIndex = 54,
        }, veil)
        corner(core, 99)
        local coreStroke = stroke(core, theme.Accent, 0.05, 1.4)
        local coreScale = make("UIScale", { Scale = 0.2 }, core)

        local coreCaption = textLabel(veil, "A U R O R A   C O R E", 8, theme.Muted, Enum.Font.Code)
        coreCaption.AnchorPoint = Vector2.new(0.5, 0)
        coreCaption.Position = UDim2.new(0.5, 0, reticleCenterY, 69)
        coreCaption.Size = UDim2.fromOffset(190, 13)
        coreCaption.TextXAlignment = Enum.TextXAlignment.Center
        coreCaption.TextTransparency = 1
        coreCaption.ZIndex = 55

        -- Two independent scan passes add depth; both are destroyed with the veil.
        local scan = make("Frame", {
            Name = "AuroraBootScanBeam",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(-0.28, 0, 0.5, 0),
            Size = UDim2.new(0.2, 0, 1.45, 0),
            Rotation = 14,
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 0.26,
            BorderSizePixel = 0,
            Active = false,
            ZIndex = 54,
        }, veil)
        make("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.Accent2),
                ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, theme.Accent),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.34, 0.91),
                NumberSequenceKeypoint.new(0.5, 0.18),
                NumberSequenceKeypoint.new(0.66, 0.91),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Rotation = 0,
        }, scan)

        local scanLine = make("Frame", {
            Name = "AuroraHorizontalScan",
            Position = UDim2.new(0, 0, -0.12, 0),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 0.62,
            BorderSizePixel = 0,
            ZIndex = 53,
        }, veil)
        make("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, theme.Accent2),
                ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)),
                ColorSequenceKeypoint.new(1, theme.Accent),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.5, 0.28),
                NumberSequenceKeypoint.new(1, 1),
            }),
            Rotation = 0,
        }, scanLine)

        -- Compact status console and progress meter.
        local hudWidth = math.max(174, math.min(270, width - 32))
        local hud = make("Frame", {
            Name = "AuroraBootHUD",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.765, 0),
            Size = UDim2.fromOffset(hudWidth, 76),
            BackgroundColor3 = theme.Surface2,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 56,
        }, veil)
        corner(hud, 10)
        local hudStroke = stroke(hud, theme.Accent, 0.22, 1.25)
        local hudScale = make("UIScale", { Scale = 0.82 }, hud)

        local hudTitle = textLabel(hud, "PHONGUI  /  AURORA CORE", 9, theme.Accent, Enum.Font.GothamBold)
        hudTitle.Position = UDim2.fromOffset(12, 7)
        hudTitle.Size = UDim2.new(1, -24, 0, 15)
        hudTitle.TextTransparency = 1
        hudTitle.ZIndex = 57

        bootState = textLabel(hud, "POWERING UP  /  GLASS ENGINE", 9, theme.Text, Enum.Font.Code)
        bootState.Position = UDim2.fromOffset(12, 23)
        bootState.Size = UDim2.new(1, -24, 0, 14)
        bootState.TextTransparency = 1
        bootState.ZIndex = 57

        tabBootInfo = textLabel(hud, "TAB MODULES  /  STANDBY", 7, theme.Muted, Enum.Font.Code)
        tabBootInfo.Position = UDim2.fromOffset(12, 41)
        tabBootInfo.Size = UDim2.new(1, -24, 0, 10)
        tabBootInfo.TextTransparency = 1
        tabBootInfo.ZIndex = 57

        local statusDot = make("Frame", {
            Name = "BootStatusDot",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0, 32),
            Size = UDim2.fromOffset(5, 5),
            BackgroundColor3 = theme.Accent2,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 58,
        }, hud)
        corner(statusDot, 99)

        local progressTrack = make("Frame", {
            Name = "BootProgressTrack",
            Position = UDim2.fromOffset(12, 58),
            Size = UDim2.new(1, -24, 0, 4),
            BackgroundColor3 = theme.Background,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 57,
        }, hud)
        corner(progressTrack, 4)

        local progressFill = make("Frame", {
            Name = "BootProgressFill",
            Size = UDim2.new(0, 0, 1, 0),
            BackgroundColor3 = theme.Accent,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            ZIndex = 58,
        }, progressTrack)
        corner(progressFill, 4)
        tabBootProgressFill = progressFill
        make("UIGradient", {
            Color = ColorSequence.new(theme.Accent, theme.Accent2),
            Rotation = 0,
        }, progressFill)

        local footer = textLabel(veil, "SECURE SESSION  /  INTERFACE DEPLOYMENT", 8, theme.Muted, Enum.Font.Code)
        footer.AnchorPoint = Vector2.new(0.5, 1)
        footer.Position = UDim2.new(0.5, 0, 1, -11)
        footer.Size = UDim2.new(1, -32, 0, 12)
        footer.TextXAlignment = Enum.TextXAlignment.Center
        footer.TextTransparency = 1
        footer.ZIndex = 55

        -- Reveal the shell first, then deploy the navigation and content in sequence.
        addEntranceTween(rootScale, 0.92, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        addEntranceTween(root, 0.8, { BackgroundTransparency = glassTransparency }, Enum.EasingStyle.Sine)
        addEntranceTween(root, 1.05, { Rotation = 0 }, Enum.EasingStyle.Quint)
        addEntranceTween(rootStroke, 0.42, { Transparency = 0.07 }, Enum.EasingStyle.Sine)
        addEntranceTween(rootStroke, 0.48, { Transparency = 0.2 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.7)
        addEntranceTween(topbar, 0.78, { Position = UDim2.fromOffset(0, 4) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.16)
        addEntranceTween(body, 0.88, {
            Position = UDim2.fromOffset(0, 66),
            Size = UDim2.new(1, 0, 1, -66),
        }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.25)
        addEntranceTween(sidebar, 0.76, { Position = UDim2.fromOffset(12, 12) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.48)
        addEntranceTween(pageHolder, 0.82, { Position = UDim2.fromOffset(sidebarWidth + 24, 10) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.62)

        -- Reticle spins in opposing directions while the core powers on.
        addEntranceTween(outerRing, 2.65, { Rotation = 336 }, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0.12)
        addEntranceTween(innerRing, 2.5, { Rotation = -342 }, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0.16)
        addEntranceTween(coreScale, 0.62, { Scale = 1.12 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.32)
        addEntranceTween(coreScale, 0.42, { Scale = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 1.02)
        addEntranceTween(coreStroke, 0.55, { Transparency = 0.48 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 1.5)
        addEntranceTween(coreCaption, 0.38, { TextTransparency = 0.12 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.55)

        -- Boot diagnostics fade in with the scan passes and a clearly visible progress bar.
        addEntranceTween(brand, 0.38, { TextTransparency = 0.02 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.12)
        addEntranceTween(buildInfo, 0.42, { TextTransparency = 0.22 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.24)
        addEntranceTween(buildTag, 0.38, { TextTransparency = 0.12 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.2)
        addEntranceTween(headerRule, 0.4, { BackgroundTransparency = 0.38 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.22)
        addEntranceTween(hud, 0.52, { BackgroundTransparency = 0.13 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.42)
        addEntranceTween(hudStroke, 0.52, { Transparency = 0.12 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.42)
        addEntranceTween(hudScale, 0.62, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.4)
        addEntranceTween(hudTitle, 0.4, { TextTransparency = 0.02 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.48)
        addEntranceTween(bootState, 0.42, { TextTransparency = 0.08 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.55)
        addEntranceTween(tabBootInfo, 0.4, { TextTransparency = 0.16 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.58)
        addEntranceTween(statusDot, 0.35, { BackgroundTransparency = 0.05 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.52)
        addEntranceTween(progressTrack, 0.4, { BackgroundTransparency = 0.24 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.48)
        addEntranceTween(footer, 0.42, { TextTransparency = 0.25 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.7)

        addEntranceTween(scan, 2.45, {
            Position = UDim2.new(1.28, 0, 0.5, 0),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0.12)
        addEntranceTween(scanLine, 2.2, {
            Position = UDim2.new(0, 0, 1.12, 0),
            BackgroundTransparency = 1,
        }, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0.28)
        addEntranceTween(veilGradient, 2.8, {
            Rotation = -12,
            Offset = Vector2.new(0.35, 0),
        }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0.08)

        setBootStage(0.92, "INITIALIZING NAVIGATION RAILS", theme.Text)
        setBootStage(1.62, "DEPLOYING INTERFACE MODULES", theme.Text)
        setBootStage(2.28, "SYNCHRONIZING TAB GROUPS", theme.Text)
        task.delay(0.58, function()
            if not window.Destroyed and openingSequenceToken == sequenceToken then
                startTabDeployment()
            end
        end)
        setBootStage(3.12, "SYSTEM ONLINE  /  READY", theme.Accent)
        addEntranceTween(statusDot, 0.28, { BackgroundColor3 = theme.Accent }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.55)

        -- The veil remains long enough for the boot sequence to read clearly, then
        -- dissolves in layers. Decorative objects are all removed with the overlay.
        addEntranceTween(veil, 0.92, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.72)
        addEntranceTween(veilStroke, 0.88, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.72)
        addEntranceTween(grid, 0.68, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.68)
        for _, line in ipairs(gridLines) do
            addEntranceTween(line, 0.55, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        end
        addEntranceTween(outerRingStroke, 0.62, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        addEntranceTween(innerRingStroke, 0.62, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        addEntranceTween(core, 0.45, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        addEntranceTween(coreStroke, 0.45, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        addEntranceTween(coreCaption, 0.38, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.62)
        addEntranceTween(brand, 0.4, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.68)
        addEntranceTween(buildInfo, 0.4, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.68)
        addEntranceTween(buildTag, 0.4, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.68)
        addEntranceTween(headerRule, 0.4, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 2.68)
        addEntranceTween(hud, 0.42, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(hudStroke, 0.4, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(hudTitle, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(bootState, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(tabBootInfo, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(statusDot, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(progressTrack, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(progressFill, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)
        addEntranceTween(footer, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.42)

        task.delay(4.08, function()
            if openingSequenceActive and openingSequenceToken == sequenceToken then
                if openingOverlay and openingOverlay.Parent then
                    openingOverlay:Destroy()
                end
                openingOverlay = nil
                openingSequenceActive = false
                table.clear(openingSequenceTweens)
                if root.Parent then
                    root.Rotation = 0
                    rootScale.Scale = 1
                    root.BackgroundTransparency = glassTransparency
                    rootStroke.Transparency = 0.2
                    topbar.Position = UDim2.fromOffset(0, 4)
                    body.Position = UDim2.fromOffset(0, 66)
                    body.Size = UDim2.new(1, 0, 1, -66)
                    sidebar.Position = UDim2.fromOffset(12, 10)
                    pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 10)
                end
            end
        end)
    end

    playOpeningSequence()

    return window
end

function PhongUI:GetVersion()
    return "1.25-AuroraCrystal-CornerResize"
end

function PhongUI:GetThemes()
    local names = {}
    for name in pairs(Themes) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

return PhongUI
