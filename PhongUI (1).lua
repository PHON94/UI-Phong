--[[
    PhongUI Aurora Crystal v1.12
    UI-only library for Roblox Studio experiences you own or are authorized to develop.
    v1.12: Adds a longer Aurora Core boot sequence with precision reticle, layered scans, and staged HUD deployment.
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
        Background = Color3.fromRGB(10, 13, 29),
        Surface = Color3.fromRGB(20, 24, 48),
        Surface2 = Color3.fromRGB(32, 37, 68),
        Text = Color3.fromRGB(246, 249, 255),
        Muted = Color3.fromRGB(170, 183, 218),
        Accent = Color3.fromRGB(62, 224, 255),
        Accent2 = Color3.fromRGB(164, 91, 255),
        Stroke = Color3.fromRGB(111, 133, 230),
    },
    Midnight = {
        Background = Color3.fromRGB(15, 17, 23),
        Surface = Color3.fromRGB(25, 28, 38),
        Surface2 = Color3.fromRGB(34, 38, 51),
        Text = Color3.fromRGB(245, 246, 250),
        Muted = Color3.fromRGB(160, 165, 180),
        Accent = Color3.fromRGB(115, 139, 255),
        Accent2 = Color3.fromRGB(89, 103, 190),
        Stroke = Color3.fromRGB(76, 84, 120),
    },
    Emerald = {
        Background = Color3.fromRGB(12, 23, 22),
        Surface = Color3.fromRGB(19, 37, 34),
        Surface2 = Color3.fromRGB(27, 49, 44),
        Text = Color3.fromRGB(235, 250, 243),
        Muted = Color3.fromRGB(148, 184, 169),
        Accent = Color3.fromRGB(49, 220, 157),
        Accent2 = Color3.fromRGB(36, 155, 129),
        Stroke = Color3.fromRGB(66, 137, 116),
    },
    Neon = {
        Background = Color3.fromRGB(17, 14, 27),
        Surface = Color3.fromRGB(29, 22, 43),
        Surface2 = Color3.fromRGB(42, 29, 58),
        Text = Color3.fromRGB(250, 242, 255),
        Muted = Color3.fromRGB(186, 159, 205),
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

local function tween(object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    )
    local animation = TweenService:Create(object, info, properties)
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

    if config.BackgroundTransparency ~= nil then
        parent.BackgroundTransparency = config.BackgroundTransparency
    end

    local gradient = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, baseColor:Lerp(theme.Accent, tint)),
            ColorSequenceKeypoint.new(0.5, baseColor:Lerp(theme.Surface, tint * 0.2)),
            ColorSequenceKeypoint.new(1, baseColor:Lerp(theme.Accent2, tint)),
        }),
        Rotation = tonumber(config.Rotation) or 22,
        Offset = Vector2.new(-0.28, 0),
    }, parent)

    if animated then
        loopTween(gradient, tonumber(config.Speed) or 9, {
            Offset = Vector2.new(0.28, 0),
            Rotation = (tonumber(config.Rotation) or 22) + 18,
        })
    end

    local outline = stroke(
        parent,
        theme.Stroke,
        tonumber(config.StrokeTransparency) or 0.42,
        tonumber(config.Thickness) or 1
    )

    if animated and config.AnimateStroke ~= false then
        loopTween(outline, tonumber(config.StrokeSpeed) or 3.8, {
            Color = theme.Accent2,
            Transparency = math.clamp((tonumber(config.StrokeTransparency) or 0.42) - 0.12, 0, 1),
        })
    end

    return outline, gradient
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
        ZIndex = 1,
    }, parent)

    make("UIGradient", {
        Color = ColorSequence.new(Color3.new(1, 1, 1)),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.3, 0.97),
            NumberSequenceKeypoint.new(0.5, 0.72),
            NumberSequenceKeypoint.new(0.7, 0.97),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Rotation = 0,
    }, sweep)

    if animated then
        loopTween(sweep, 8.5, {
            Position = UDim2.new(1.38, 0, 0.5, 0),
        })
    else
        sweep.Visible = false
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
            BackgroundColor3 = (index % 2 == 0) and Color3.fromRGB(190, 174, 255) or Color3.fromRGB(170, 245, 255),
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
            BackgroundTransparency = 0.94,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            Position = UDim2.fromScale(0, 0),
            Active = false,
            Selectable = false,
            ZIndex = button.ZIndex,
        }, button)
        corner(shine, config.Radius or 9)
        shineGradient = make("UIGradient", {
            Rotation = 16,
            Offset = Vector2.new(-1, 0),
            Color = ColorSequence.new(Color3.new(1, 1, 1)),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.36, 0.98),
                NumberSequenceKeypoint.new(0.5, 0.48),
                NumberSequenceKeypoint.new(0.64, 0.98),
                NumberSequenceKeypoint.new(1, 1),
            }),
        }, shine)
    end

    local hovered = false
    local pressed = false
    local baseTransparency = surface.BackgroundTransparency
    local hoverColor = config.HoverColor or baseColor:Lerp(theme.Accent, 0.085)

    local function animateState()
        local isActive = hovered or pressed
        local targetColor = pressed
            and baseColor:Lerp(theme.Accent2, 0.13)
            or (hovered and hoverColor or baseColor)

        if config.TintBackground ~= false then
            tween(surface, pressed and 0.08 or 0.16, {
                BackgroundColor3 = targetColor,
                BackgroundTransparency = baseTransparency,
            }, Enum.EasingStyle.Quad)
        end

        if outline and outline.Parent then
            tween(outline, 0.16, {
                Color = isActive and theme.Accent or theme.Stroke,
                Transparency = pressed and 0.16 or (hovered and 0.26 or (tonumber(config.OutlineTransparency) or 0.58)),
            }, Enum.EasingStyle.Sine)
        end

        if scaleObject and scaleObject.Parent then
            local targetScale = pressed and (tonumber(config.PressScale) or 0.975)
                or (hovered and (tonumber(config.HoverScale) or 1.012) or 1)
            tween(scaleObject, pressed and 0.08 or 0.16, {
                Scale = targetScale,
            }, Enum.EasingStyle.Quad)
        end

        if config.AnimateGradient ~= false and glassGradient and glassGradient.Parent then
            local targetOffset = pressed and Vector2.new(0.32, 0)
                or (hovered and Vector2.new(0.18, 0) or baseGradientOffset)
            tween(glassGradient, pressed and 0.24 or 0.3, {
                Offset = targetOffset,
            }, Enum.EasingStyle.Sine)
        end

        if shine and shine.Parent and shineGradient and shineGradient.Parent then
            tween(shine, 0.16, {
                BackgroundTransparency = pressed and 0.89 or (hovered and 0.92 or 0.96),
            }, Enum.EasingStyle.Sine)
            local offset = pressed and Vector2.new(1, 0)
                or (hovered and Vector2.new(0.55, 0) or Vector2.new(-1, 0))
            tween(shineGradient, pressed and 0.34 or 0.42, {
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
        Gradient = glassGradient,
        Scale = scaleObject,
        Shine = shine,
    }
end

local function makeButton(parent, theme, label, height)
    local button = make("TextButton", {
        AutoButtonColor = false,
        BackgroundColor3 = theme.Surface2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 38),
        Text = "",
    }, parent)
    corner(button, 9)
    local outline, glassGradient = applyGlass(button, theme, {
        BackgroundTransparency = 0.18,
        Tint = 0.07,
        StrokeTransparency = 0.48,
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

local function createContentPage(parent, theme)
    local page = make("ScrollingFrame", {
        Name = "Page",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        Visible = false,
        Position = UDim2.fromOffset(10, 0),
    }, parent)
    padding(page, 2, 8, 3, 8)
    make("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    return page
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
    -- A smaller default and sensible upper bounds keep the menu compact.
    -- The viewport fitter below reduces it further when the game window is smaller.
    local requestedWidth = math.clamp(tonumber(options.Width) or 600, 280, 600)
    local requestedHeight = math.clamp(tonumber(options.Height) or 390, 260, 390)
    local width, height = fitWindowSize(requestedWidth, requestedHeight)
    local sidebarWidth = math.clamp(math.floor(width * 0.215), 72, 148)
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
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Active = true,
    }, root)
    applyGlass(topbar, theme, {
        BackgroundTransparency = 0.2,
        Tint = 0.08 * glassIntensity,
        StrokeTransparency = 0.7,
        Animated = glassAnimationEnabled,
        AnimateStroke = false,
        Speed = 10,
    })

    local titleLabel = textLabel(topbar, title, 17, theme.Text, Enum.Font.GothamBold)
    titleLabel.Position = UDim2.fromOffset(18, 0)
    titleLabel.Size = UDim2.new(1, -115, 1, 0)

    local subtitle = textLabel(topbar, "AURORA INTERFACE", 9, theme.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(19, 32)
    subtitle.Size = UDim2.new(1, -120, 0, 13)

    local minimize = make("TextButton", {
        Name = "Minimize",
        AutoButtonColor = false,
        BackgroundColor3 = theme.Surface2,
        Position = UDim2.new(1, -75, 0, 13),
        Size = UDim2.fromOffset(25, 25),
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
        Position = UDim2.new(1, -42, 0, 13),
        Size = UDim2.fromOffset(25, 25),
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

    -- Floating restore icon shown while the main window is minimized.
    local miniIcon = make("TextButton", {
        Name = "PhongUI_RestoreIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(48, 48),
        BackgroundColor3 = theme.Surface2,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "P",
        TextColor3 = theme.Text,
        TextSize = 18,
        Font = Enum.Font.GothamBlack,
        Visible = false,
        ZIndex = 100,
    }, screen)
    corner(miniIcon, 17)
    local miniIconScale = make("UIScale", { Scale = 0.65 }, miniIcon)
    local miniOutline, miniGradient = applyGlass(miniIcon, theme, {
        BackgroundTransparency = 0.12,
        Tint = 0.14 * glassIntensity,
        StrokeTransparency = 0.18,
        Thickness = 1.35,
        Animated = glassAnimationEnabled,
        Speed = 6.5,
    })
    addGlassButtonFX(miniIcon, theme, {
        Outline = miniOutline,
        Gradient = miniGradient,
        AnimateGradient = false,
        Scale = false,
        Shine = false,
        HoverScale = 1.04,
        PressScale = 0.96,
        OutlineTransparency = 0.18,
    })

    local body = make("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 58),
        Size = UDim2.new(1, 0, 1, -58),
        BackgroundTransparency = 1,
    }, root)

    -- Scrollable tab rail: keeps the sidebar compact when many tabs are added.
    local sidebar = make("ScrollingFrame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.new(0, sidebarWidth, 1, -24),
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        ScrollBarImageTransparency = 0.15,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        ClipsDescendants = true,
    }, body)
    corner(sidebar, 11)
    applyGlass(sidebar, theme, {
        BackgroundTransparency = 0.2,
        Tint = 0.07 * glassIntensity,
        StrokeTransparency = 0.62,
        Animated = glassAnimationEnabled,
        Speed = 10,
    })
    padding(sidebar, 8, 8, 9, 9)
    local tabList = make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sidebar)

    local pageHolder = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(sidebarWidth + 24, 12),
        Size = UDim2.new(1, -(sidebarWidth + 36), 1, -24),
        BackgroundTransparency = 1,
    }, body)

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

    -- The entrance sequence is one-shot, lightweight, and can be safely cancelled
    -- when the window is minimized or destroyed before the animation completes.
    local openingSequenceActive = false
    local openingSequenceToken = 0
    local openingSequenceTweens = {}
    local openingOverlay = nil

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

        if restoreLayout and not window.Destroyed and root.Parent then
            root.Rotation = 0
            rootScale.Scale = 1
            root.BackgroundTransparency = glassTransparency
            rootStroke.Transparency = 0.2
            topbar.Position = UDim2.fromOffset(0, 4)
            body.Position = UDim2.fromOffset(0, 58)
            body.Size = UDim2.new(1, 0, 1, -58)
            sidebar.Position = UDim2.fromOffset(12, 12)
            pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 12)
        end
    end

    -- Re-fit the window when the game viewport changes (resolution/orientation changes).
    local function updateResponsiveLayout()
        if window.Destroyed or not root.Parent then return end

        width, height = fitWindowSize(requestedWidth, requestedHeight)
        sidebarWidth = math.clamp(math.floor(width * 0.215), 72, 148)

        root.Size = UDim2.fromOffset(width, minimized and 57 or height)
        sidebar.Size = UDim2.new(0, sidebarWidth, 1, -24)
        pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 12)
        pageHolder.Size = UDim2.new(1, -(sidebarWidth + 36), 1, -24)

        -- Re-center after a resolution change so the window cannot remain off-screen.
        root.Position = UDim2.fromScale(0.5, 0.5)
        if minimized and miniIcon.Parent then
            miniIcon.Position = UDim2.fromScale(0.5, 0.5)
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

            if dragRenderConnection then
                dragRenderConnection:Disconnect()
                dragRenderConnection = nil
            end
        end

        cancelDrag = stopDrag

        local function updateDrag()
            if not dragging then return end

            if window.Destroyed or not screen.Parent then
                stopDrag()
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
            finishOpeningSequence(true)
        end
        minimized = shouldMinimize
        if minimized then
            -- Place the restore icon where the menu currently is before shrinking away.
            local center = root.AbsolutePosition + (root.AbsoluteSize * 0.5)
            miniIcon.Position = UDim2.fromOffset(center.X, center.Y)
            miniIcon.Visible = true
            miniIconScale.Scale = 0.55

            tween(rootScale, 0.22, { Scale = 0.12 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
            tween(root, 0.2, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(rootStroke, 0.18, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            tween(miniIconScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)

            task.delay(0.21, function()
                if root.Parent and minimized then
                    root.Visible = false
                end
            end)
        else
            miniIcon.Visible = false
            root.Visible = true
            body.Visible = true
            rootScale.Scale = 0.78
            root.BackgroundTransparency = 1
            rootStroke.Transparency = 1

            tween(rootScale, 0.38, { Scale = 1 }, Enum.EasingStyle.Back)
            tween(root, 0.32, { BackgroundTransparency = glassTransparency }, Enum.EasingStyle.Sine)
            tween(rootStroke, 0.32, { Transparency = 0.2 }, Enum.EasingStyle.Sine)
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

    function window:CreateTab(tabName)
        tabName = tostring(tabName or "Tab")
        local tabButton = make("TextButton", {
            Name = "Tab_" .. tabName:gsub("%W", ""),
            AutoButtonColor = false,
            BackgroundColor3 = theme.Surface,
            Size = UDim2.new(1, 0, 0, 36),
            Text = "",
        }, sidebar)
        corner(tabButton, 8)
        local tabOutline, tabGradient = applyGlass(tabButton, theme, {
            BackgroundTransparency = 0.2,
            Tint = 0.055 * glassIntensity,
            StrokeTransparency = 0.7,
            Animated = false,
        })
        addGlassButtonFX(tabButton, theme, {
            Outline = tabOutline,
            Gradient = tabGradient,
            TintBackground = false,
            Shine = true,
            OutlineTransparency = 0.7,
            HoverScale = 1.012,
            PressScale = 0.985,
        })
        local tabText = textLabel(tabButton, tabName, 12, theme.Muted, Enum.Font.GothamMedium)
        tabText.ZIndex = tabButton.ZIndex + 2
        tabText.Position = UDim2.fromOffset(10, 0)
        tabText.Size = UDim2.new(1, -18, 1, 0)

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

        local page = createContentPage(pageHolder, theme)
        local tab = {
            Name = tabName,
            Button = tabButton,
            Page = page,
            Indicator = indicator,
            Sections = {},
        }

        local function selectTab()
            for _, existing in ipairs(window.Tabs) do
                existing.Page.Visible = false
                existing.Page.Position = UDim2.fromOffset(10, 0)
                existing.Indicator.Visible = false
                existing.Indicator.Size = UDim2.fromOffset(3, 0)
                tween(existing.Button, 0.18, { BackgroundColor3 = theme.Surface })
                existing.TextLabel.TextColor3 = theme.Muted
            end

            page.Visible = true
            page.Position = UDim2.fromOffset(12, 0)
            tween(page, 0.24, { Position = UDim2.fromOffset(0, 0) })
            window.ActiveTab = tab
            tween(tabButton, 0.18, { BackgroundColor3 = theme.Surface2 })
            tween(indicator, 0.22, { Size = UDim2.fromOffset(3, 18) }, Enum.EasingStyle.Back)
            indicator.Visible = true
            tabText.TextColor3 = theme.Accent
        end

        tab.TextLabel = tabText
        tabButton.MouseButton1Click:Connect(selectTab)
        table.insert(window.Tabs, tab)

        function tab:CreateSection(sectionName)
            local section = make("Frame", {
                Name = "Section",
                BackgroundColor3 = theme.Surface,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 45),
                AutomaticSize = Enum.AutomaticSize.Y,
            }, page)
            corner(section, 11)
            applyGlass(section, theme, {
                BackgroundTransparency = 0.22,
                Tint = 0.075 * glassIntensity,
                StrokeTransparency = 0.5,
                Animated = glassAnimationEnabled,
                Speed = 10,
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

            local heading = textLabel(section, tostring(sectionName or "Section"), 13, theme.Accent, Enum.Font.GothamBold)
            heading.Size = UDim2.new(1, 0, 0, 22)
            heading.LayoutOrder = 0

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

            function api:CreateToggle(control)
                control = control or {}
                local value = control.Default == true
                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 38),
                    LayoutOrder = 1 + #section:GetChildren(),
                }, section)
                corner(row, 9)
                local rowOutline, rowGradient = applyGlass(row, theme, {
                    BackgroundTransparency = 0.18,
                    Tint = 0.055 * glassIntensity,
                    StrokeTransparency = 0.72,
                    Animated = glassAnimationEnabled,
                    AnimateStroke = false,
                    Speed = 12,
                })
                local label = textLabel(row, tostring(control.Name or "Toggle"), 12, theme.Text, Enum.Font.GothamMedium)
                label.Position = UDim2.fromOffset(11, 0)
                label.Size = UDim2.new(1, -65, 1, 0)
                local track = make("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(38, 21),
                    BackgroundColor3 = value and theme.Accent or theme.Background,
                    BorderSizePixel = 0,
                }, row)
                corner(track, 12)
                local knob = make("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(15, 15),
                    BackgroundColor3 = Color3.fromRGB(245, 248, 255),
                    BorderSizePixel = 0,
                }, track)
                corner(knob, 10)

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

                local function setValue(nextValue, fireCallback)
                    value = nextValue == true
                    tween(track, 0.16, { BackgroundColor3 = value and theme.Accent or theme.Background })
                    tween(knob, 0.16, {
                        Position = value and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    })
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
                local hit = make("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 24),
                    Position = UDim2.fromOffset(0, -9),
                    Text = "",
                }, bar)

                local dragging = false
                local function setFromX(x)
                    local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                    value = min + (max - min) * ratio
                    if control.Rounding ~= false then value = math.floor(value + 0.5) end
                    valueLabel.Text = tostring(value)
                    tween(fill, 0.08, { Size = UDim2.new((value - min) / (max - min), 0, 1, 0) })
                    if type(control.Callback) == "function" then
                        task.spawn(control.Callback, value)
                    end
                end
                hit.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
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
                    end
                end))

                local sliderApi = {}
                function sliderApi:Set(nextValue)
                    value = math.clamp(tonumber(nextValue) or min, min, max)
                    if control.Rounding ~= false then value = math.floor(value + 0.5) end
                    valueLabel.Text = tostring(value)
                    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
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
                    tween(choices, 0.18, { Size = UDim2.new(1, 0, 0, 0) })
                    task.delay(0.19, function()
                        if not expanded then choices.Visible = false end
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
                    tween(choices, 0.18, { Size = UDim2.new(1, 0, 0, targetHeight) })
                    arrow.Text = expanded and "⌃" or "⌄"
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

            function api:CreateTextbox(control)
                control = control or {}
                local row = make("Frame", {
                    BackgroundColor3 = theme.Surface2,
                    BorderSizePixel = 0,
                    Size = UDim2.new(1, 0, 0, 40),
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
                box.FocusLost:Connect(function(enterPressed)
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
        pageHolder.Position = UDim2.fromOffset(sidebarWidth + 38, 12)

        local veil = make("Frame", {
            Name = "AuroraBootVeil",
            BackgroundColor3 = theme.Background,
            BackgroundTransparency = 0.07,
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
                NumberSequenceKeypoint.new(0, 0.02),
                NumberSequenceKeypoint.new(0.5, 0.18),
                NumberSequenceKeypoint.new(1, 0.02),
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
            Size = UDim2.fromOffset(hudWidth, 68),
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
        bootState.Position = UDim2.fromOffset(12, 25)
        bootState.Size = UDim2.new(1, -24, 0, 14)
        bootState.TextTransparency = 1
        bootState.ZIndex = 57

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
            Position = UDim2.fromOffset(12, 51),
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
            Position = UDim2.fromOffset(0, 58),
            Size = UDim2.new(1, 0, 1, -58),
        }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.25)
        addEntranceTween(sidebar, 0.76, { Position = UDim2.fromOffset(12, 12) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.48)
        addEntranceTween(pageHolder, 0.82, { Position = UDim2.fromOffset(sidebarWidth + 24, 12) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.62)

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
        addEntranceTween(statusDot, 0.35, { BackgroundTransparency = 0.05 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.52)
        addEntranceTween(progressTrack, 0.4, { BackgroundTransparency = 0.24 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0.48)
        addEntranceTween(progressFill, 2.55, { Size = UDim2.new(1, 0, 1, 0) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0.58)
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

        setBootStage(0.92, "CALIBRATING OPTICAL MATRIX", theme.Text)
        setBootStage(1.62, "SYNCHRONIZING AURORA LAYERS", theme.Text)
        setBootStage(2.28, "DEPLOYING INTERFACE MODULES", theme.Text)
        setBootStage(2.55, "SYSTEM ONLINE  /  READY", theme.Accent)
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
        addEntranceTween(hud, 0.42, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(hudStroke, 0.4, { Transparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(hudTitle, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(bootState, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(statusDot, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(progressTrack, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(progressFill, 0.34, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)
        addEntranceTween(footer, 0.34, { TextTransparency = 1 }, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 3.12)

        task.delay(3.78, function()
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
                    body.Position = UDim2.fromOffset(0, 58)
                    body.Size = UDim2.new(1, 0, 1, -58)
                    sidebar.Position = UDim2.fromOffset(12, 12)
                    pageHolder.Position = UDim2.fromOffset(sidebarWidth + 24, 12)
                end
            end
        end)
    end

    playOpeningSequence()

    return window
end

function PhongUI:GetVersion()
    return "1.12-AuroraCrystal-CinematicCore"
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
