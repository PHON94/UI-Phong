--[[
    PhongUI Aurora v1.0
    A reusable UI library for Roblox experiences you own or are authorized to develop.

    Installation:
      1. Put this file in a ModuleScript named PhongUI.
      2. Require it from a LocalScript:
           local PhongUI = require(path.To.PhongUI)

    This library only provides UI components and presentation. Add your own
    experience logic inside the callbacks.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local PhongUI = {}
PhongUI.__index = PhongUI

local WindowMethods = {}
WindowMethods.__index = WindowMethods

local TabMethods = {}
TabMethods.__index = TabMethods

local SectionMethods = {}
SectionMethods.__index = SectionMethods

local DEFAULT_THEME = {
    Background = Color3.fromRGB(13, 17, 29),
    Surface = Color3.fromRGB(20, 27, 43),
    SurfaceHover = Color3.fromRGB(30, 40, 61),
    SurfaceSoft = Color3.fromRGB(25, 33, 51),
    Text = Color3.fromRGB(239, 245, 255),
    Muted = Color3.fromRGB(150, 165, 190),
    Border = Color3.fromRGB(80, 105, 150),
    Cyan = Color3.fromRGB(74, 221, 255),
    Blue = Color3.fromRGB(91, 132, 255),
    Purple = Color3.fromRGB(183, 111, 255),
    Green = Color3.fromRGB(93, 226, 177),
    Red = Color3.fromRGB(255, 105, 130),
}

local THEMES = {
    Aurora = DEFAULT_THEME,

    Neon = {
        Background = Color3.fromRGB(18, 13, 27),
        Surface = Color3.fromRGB(31, 21, 43),
        SurfaceHover = Color3.fromRGB(48, 29, 62),
        SurfaceSoft = Color3.fromRGB(38, 25, 52),
        Text = Color3.fromRGB(250, 240, 255),
        Muted = Color3.fromRGB(190, 155, 205),
        Border = Color3.fromRGB(135, 75, 160),
        Cyan = Color3.fromRGB(255, 91, 190),
        Blue = Color3.fromRGB(173, 93, 255),
        Purple = Color3.fromRGB(112, 110, 255),
        Green = Color3.fromRGB(105, 235, 190),
        Red = Color3.fromRGB(255, 105, 130),
    },

    Emerald = {
        Background = Color3.fromRGB(11, 23, 21),
        Surface = Color3.fromRGB(18, 36, 32),
        SurfaceHover = Color3.fromRGB(27, 52, 44),
        SurfaceSoft = Color3.fromRGB(22, 43, 37),
        Text = Color3.fromRGB(234, 255, 247),
        Muted = Color3.fromRGB(150, 190, 175),
        Border = Color3.fromRGB(69, 140, 112),
        Cyan = Color3.fromRGB(85, 230, 184),
        Blue = Color3.fromRGB(73, 190, 190),
        Purple = Color3.fromRGB(116, 220, 164),
        Green = Color3.fromRGB(93, 226, 177),
        Red = Color3.fromRGB(255, 105, 130),
    },

    Midnight = {
        Background = Color3.fromRGB(15, 17, 23),
        Surface = Color3.fromRGB(27, 30, 39),
        SurfaceHover = Color3.fromRGB(40, 44, 56),
        SurfaceSoft = Color3.fromRGB(33, 36, 46),
        Text = Color3.fromRGB(245, 246, 250),
        Muted = Color3.fromRGB(164, 169, 183),
        Border = Color3.fromRGB(90, 96, 112),
        Cyan = Color3.fromRGB(150, 190, 255),
        Blue = Color3.fromRGB(120, 150, 220),
        Purple = Color3.fromRGB(170, 150, 220),
        Green = Color3.fromRGB(130, 210, 170),
        Red = Color3.fromRGB(255, 120, 140),
    },
}

local function create(className, properties, parent)
    local instance = Instance.new(className)

    for property, value in pairs(properties or {}) do
        instance[property] = value
    end

    if parent then
        instance.Parent = parent
    end

    return instance
end

local function addCorner(parent, radius)
    return create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10),
    }, parent)
end

local function addStroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function tween(instance, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quint,
        direction or Enum.EasingDirection.Out
    )

    local animation = TweenService:Create(instance, info, properties)
    animation:Play()
    return animation
end

local function makeGradient(parent, theme, rotation)
    local gradient = create("UIGradient", {
        Rotation = rotation or 0,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, theme.Cyan),
            ColorSequenceKeypoint.new(0.48, theme.Blue),
            ColorSequenceKeypoint.new(1, theme.Purple),
        }),
    }, parent)

    return gradient
end

local function startAuroraAnimation(gradient, enabled)
    if not enabled then
        return
    end

    task.spawn(function()
        while gradient and gradient.Parent do
            local first = tween(gradient, 5, {
                Rotation = gradient.Rotation + 120,
            }, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)

            first.Completed:Wait()
            if not gradient or not gradient.Parent then
                break
            end

            local second = tween(gradient, 5, {
                Rotation = gradient.Rotation + 120,
            }, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)

            second.Completed:Wait()
        end
    end)
end

local function makeText(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text or ""),
        TextColor3 = color,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    }, parent)
end

local function safeCallback(callback, ...)
    if typeof(callback) ~= "function" then
        return
    end

    local success, message = pcall(callback, ...)
    if not success then
        warn("[PhongUI] Callback error: " .. tostring(message))
    end
end

local function getTheme(themeName)
    local selected = THEMES[themeName] or DEFAULT_THEME
    local copy = {}

    for key, value in pairs(selected) do
        copy[key] = value
    end

    return copy
end

local function formatNumber(value, decimals)
    decimals = decimals or 0
    if decimals <= 0 then
        return tostring(math.floor(value + 0.5))
    end

    return string.format("%." .. tostring(decimals) .. "f", value)
end

-- Window creation ------------------------------------------------------------

function PhongUI:CreateWindow(config)
    config = config or {}

    local player = Players.LocalPlayer
    assert(player, "PhongUI:CreateWindow must be called from a LocalScript.")

    local parent = config.Parent or player:WaitForChild("PlayerGui")
    local theme = getTheme(config.Theme or "Aurora")
    local width = math.clamp(tonumber(config.Width) or 720, 520, 1100)
    local height = math.clamp(tonumber(config.Height) or 470, 360, 800)

    local screenGui = create("ScreenGui", {
        Name = config.Name or "PhongUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = config.DisplayOrder or 20,
    }, parent)

    local root = create("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = theme.Background,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, screenGui)

    addCorner(root, 15)

    local rootStroke = addStroke(root, theme.Border, 0.12, 1.2)
    local borderGradient = makeGradient(rootStroke, theme, 25)
    startAuroraAnimation(borderGradient, config.AuroraAnimation ~= false)

    local scale = create("UIScale", {
        Scale = 0.92,
    }, root)

    local topbar = create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, root)

    addCorner(topbar, 15)

    local topbarCover = create("Frame", {
        Position = UDim2.new(0, 0, 1, -15),
        Size = UDim2.new(1, 0, 0, 15),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, topbar)

    local accent = create("Frame", {
        Name = "AuroraAccent",
        Position = UDim2.new(0, 18, 1, -2),
        Size = UDim2.new(1, -36, 0, 2),
        BackgroundColor3 = theme.Cyan,
        BorderSizePixel = 0,
    }, topbar)

    local accentGradient = makeGradient(accent, theme, 0)
    startAuroraAnimation(accentGradient, config.AuroraAnimation ~= false)

    local title = makeText(topbar, config.Title or "PhongUI", 15, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(20, 0)
    title.Size = UDim2.new(1, -130, 1, 0)

    local closeButton = create("TextButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -13, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = theme.SurfaceSoft,
        Text = "×",
        TextColor3 = theme.Muted,
        TextSize = 22,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, topbar)
    addCorner(closeButton, 8)

    local minimizeButton = create("TextButton", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -48, 0.5, 0),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = theme.SurfaceSoft,
        Text = "–",
        TextColor3 = theme.Muted,
        TextSize = 20,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, topbar)
    addCorner(minimizeButton, 8)

    local body = create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 1, -48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, root)

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.new(0, 150, 1, -24),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, body)
    addCorner(sidebar, 11)

    local sidebarPadding = create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    }, sidebar)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
    }, sidebar)

    local pageHolder = create("Frame", {
        Name = "Pages",
        Position = UDim2.new(0, 174, 0, 12),
        Size = UDim2.new(1, -186, 1, -24),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, body)

    local self = setmetatable({
        ScreenGui = screenGui,
        Root = root,
        Body = body,
        Sidebar = sidebar,
        PageHolder = pageHolder,
        Theme = theme,
        Config = config,
        Tabs = {},
        ActiveTab = nil,
        Width = width,
        Height = height,
        Minimized = false,
        Destroyed = false,
        _connections = {},
    }, WindowMethods)

    -- Dragging the window from the top bar.
    do
        local dragging = false
        local dragStart
        local startPosition

        topbar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPosition = root.Position

                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)

        local dragConnection = UserInputService.InputChanged:Connect(function(input)
            if not dragging then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                local delta = input.Position - dragStart
                root.Position = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
            end
        end)
        table.insert(self._connections, dragConnection)
    end

    closeButton.MouseEnter:Connect(function()
        tween(closeButton, 0.14, {
            BackgroundColor3 = theme.Red,
            TextColor3 = Color3.new(1, 1, 1),
        })
    end)

    closeButton.MouseLeave:Connect(function()
        tween(closeButton, 0.14, {
            BackgroundColor3 = theme.SurfaceSoft,
            TextColor3 = theme.Muted,
        })
    end)

    closeButton.Activated:Connect(function()
        self:Destroy()
    end)

    minimizeButton.MouseEnter:Connect(function()
        tween(minimizeButton, 0.14, {
            BackgroundColor3 = theme.SurfaceHover,
            TextColor3 = theme.Text,
        })
    end)

    minimizeButton.MouseLeave:Connect(function()
        tween(minimizeButton, 0.14, {
            BackgroundColor3 = theme.SurfaceSoft,
            TextColor3 = theme.Muted,
        })
    end)

    minimizeButton.Activated:Connect(function()
        self:ToggleMinimize()
    end)

    tween(scale, 0.32, {
        Scale = 1,
    }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

    return self
end

-- Window methods -------------------------------------------------------------

function WindowMethods:CreateTab(name)
    assert(not self.Destroyed, "Cannot create a tab on a destroyed window.")

    local theme = self.Theme
    local order = #self.Tabs + 1

    local tabButton = create("TextButton", {
        Name = "Tab_" .. tostring(order),
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = theme.Surface,
        Text = tostring(name or ("Tab " .. order)),
        TextColor3 = theme.Muted,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        LayoutOrder = order,
    }, self.Sidebar)

    create("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 8),
    }, tabButton)
    addCorner(tabButton, 8)

    local activeBar = create("Frame", {
        Name = "ActiveIndicator",
        Position = UDim2.new(0, 0, 0.18, 0),
        Size = UDim2.new(0, 3, 0.64, 0),
        BackgroundColor3 = theme.Cyan,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, tabButton)
    addCorner(activeBar, 4)

    local page = create("ScrollingFrame", {
        Name = "Page_" .. tostring(order),
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Blue,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, self.PageHolder)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 8),
    }, page)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 12),
    }, page)

    local tab = setmetatable({
        Name = tostring(name or ("Tab " .. order)),
        Button = tabButton,
        Page = page,
        ActiveBar = activeBar,
        Sections = {},
        Window = self,
    }, TabMethods)

    table.insert(self.Tabs, tab)

    tabButton.MouseEnter:Connect(function()
        if self.ActiveTab ~= tab then
            tween(tabButton, 0.15, {
                BackgroundColor3 = theme.SurfaceHover,
                TextColor3 = theme.Text,
            })
        end
    end)

    tabButton.MouseLeave:Connect(function()
        if self.ActiveTab ~= tab then
            tween(tabButton, 0.15, {
                BackgroundColor3 = theme.Surface,
                TextColor3 = theme.Muted,
            })
        end
    end)

    tabButton.Activated:Connect(function()
        self:SelectTab(tab)
    end)

    if #self.Tabs == 1 then
        self:SelectTab(tab, true)
    end

    return tab
end

function WindowMethods:SelectTab(tab, instant)
    if not tab or tab.Window ~= self then
        return
    end

    local theme = self.Theme

    for _, current in ipairs(self.Tabs) do
        local selected = current == tab

        tween(current.Button, 0.16, {
            BackgroundColor3 = selected and theme.SurfaceHover or theme.Surface,
            TextColor3 = selected and theme.Text or theme.Muted,
        })

        tween(current.ActiveBar, 0.16, {
            BackgroundTransparency = selected and 0 or 1,
        })

        if selected then
            current.Page.Visible = true
            current.Page.Position = instant and UDim2.fromOffset(0, 0) or UDim2.fromOffset(12, 0)
            current.Page.ScrollBarImageTransparency = instant and 0 or 1

            if not instant then
                tween(current.Page, 0.2, {
                    Position = UDim2.fromOffset(0, 0),
                    ScrollBarImageTransparency = 0,
                })
            end
        else
            current.Page.Visible = false
        end
    end

    self.ActiveTab = tab
end

function WindowMethods:ToggleMinimize()
    if self.Destroyed then
        return
    end

    self.Minimized = not self.Minimized

    if self.Minimized then
        self.Body.Visible = false
        tween(self.Root, 0.22, {
            Size = UDim2.fromOffset(self.Width, 48),
        })
    else
        self.Body.Visible = true
        tween(self.Root, 0.25, {
            Size = UDim2.fromOffset(self.Width, self.Height),
        }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
end

function WindowMethods:Notify(config)
    config = config or {}

    local theme = self.Theme
    local titleText = config.Title or "PhongUI"
    local messageText = config.Content or config.Message or ""
    local duration = math.max(tonumber(config.Duration) or 3, 0.5)

    local holder = self.ScreenGui:FindFirstChild("Notifications")
    if not holder then
        holder = create("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -18, 1, -18),
            Size = UDim2.fromOffset(310, 300),
            BackgroundTransparency = 1,
        }, self.ScreenGui)

        create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 9),
        }, holder)
    end

    local toast = create("Frame", {
        Size = UDim2.fromOffset(290, 76),
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, holder)
    addCorner(toast, 11)
    addStroke(toast, theme.Border, 0.25, 1)

    local topLine = create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = theme.Cyan,
        BorderSizePixel = 0,
    }, toast)
    makeGradient(topLine, theme, 0)

    local toastTitle = makeText(toast, titleText, 13, theme.Text, Enum.Font.GothamBold)
    toastTitle.Position = UDim2.fromOffset(13, 10)
    toastTitle.Size = UDim2.new(1, -26, 0, 20)

    local toastMessage = makeText(toast, messageText, 11, theme.Muted, Enum.Font.Gotham)
    toastMessage.Position = UDim2.fromOffset(13, 32)
    toastMessage.Size = UDim2.new(1, -26, 0, 32)
    toastMessage.TextWrapped = true
    toastMessage.TextYAlignment = Enum.TextYAlignment.Top

    toast.Position = UDim2.fromOffset(24, 0)
    toast.BackgroundTransparency = 1
    tween(toast, 0.22, {
        Position = UDim2.fromOffset(0, 0),
        BackgroundTransparency = 0.04,
    })

    task.delay(duration, function()
        if toast and toast.Parent then
            local out = tween(toast, 0.2, {
                Position = UDim2.fromOffset(24, 0),
                BackgroundTransparency = 1,
            })
            out.Completed:Wait()
            if toast then
                toast:Destroy()
            end
        end
    end)
end

function WindowMethods:Destroy()
    if self.Destroyed then
        return
    end

    self.Destroyed = true

    for _, connection in ipairs(self._connections or {}) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
    table.clear(self._connections or {})

    if self.Root and self.Root.Parent then
        local scale = self.Root:FindFirstChildOfClass("UIScale")
        if scale then
            local animation = tween(scale, 0.18, {
                Scale = 0.9,
            })
            animation.Completed:Wait()
        end
    end

    if self.ScreenGui then
        self.ScreenGui:Destroy()
    end
end

-- Tab and section methods -----------------------------------------------------

function TabMethods:CreateSection(name)
    local theme = self.Window.Theme

    local sectionFrame = create("Frame", {
        Name = "Section",
        Size = UDim2.new(1, -4, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, self.Page)

    addCorner(sectionFrame, 10)
    addStroke(sectionFrame, theme.Border, 0.72, 1)

    create("UIPadding", {
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 11),
        PaddingLeft = UDim.new(0, 11),
        PaddingRight = UDim.new(0, 11),
    }, sectionFrame)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
    }, sectionFrame)

    local heading = makeText(sectionFrame, name or "Section", 12, theme.Cyan, Enum.Font.GothamBold)
    heading.Name = "SectionTitle"
    heading.Size = UDim2.new(1, 0, 0, 20)
    heading.LayoutOrder = 1

    local content = create("Frame", {
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, sectionFrame)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 7),
    }, content)

    local section = setmetatable({
        Frame = sectionFrame,
        Content = content,
        Theme = theme,
        Order = 0,
    }, SectionMethods)

    table.insert(self.Sections, section)
    return section
end

local function nextOrder(section)
    section.Order += 1
    return section.Order
end

local function makeControlCard(section, name, height)
    local theme = section.Theme

    local card = create("Frame", {
        Name = name,
        Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = theme.SurfaceSoft,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = nextOrder(section),
    }, section.Content)

    addCorner(card, 8)

    return card
end

-- Button ----------------------------------------------------------------------

function SectionMethods:CreateButton(config)
    config = config or {}
    local theme = self.Theme
    local card = makeControlCard(self, "Button", 38)

    local button = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = config.Name or "Button",
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
        BorderSizePixel = 0,
    }, card)

    button.MouseEnter:Connect(function()
        tween(card, 0.14, {
            BackgroundColor3 = theme.SurfaceHover,
        })
    end)

    button.MouseLeave:Connect(function()
        tween(card, 0.14, {
            BackgroundColor3 = theme.SurfaceSoft,
        })
    end)

    button.Activated:Connect(function()
        tween(card, 0.08, {
            BackgroundColor3 = theme.Blue,
        })
        task.delay(0.09, function()
            if card and card.Parent then
                tween(card, 0.16, {
                    BackgroundColor3 = theme.SurfaceHover,
                })
            end
        end)

        safeCallback(config.Callback)
    end)

    return {
        Instance = card,
        SetText = function(_, text)
            button.Text = tostring(text)
        end,
    }
end

-- Toggle ----------------------------------------------------------------------

function SectionMethods:CreateToggle(config)
    config = config or {}
    local theme = self.Theme
    local card = makeControlCard(self, "Toggle", 42)

    local label = makeText(card, config.Name or "Toggle", 12, theme.Text, Enum.Font.GothamMedium)
    label.Position = UDim2.fromOffset(12, 0)
    label.Size = UDim2.new(1, -72, 1, 0)

    local switch = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.fromOffset(38, 20),
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
    }, card)
    addCorner(switch, 20)

    local knob = create("Frame", {
        Position = UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = theme.Muted,
        BorderSizePixel = 0,
    }, switch)
    addCorner(knob, 20)

    local value = config.Default == true

    local function update(shouldCallback)
        tween(switch, 0.18, {
            BackgroundColor3 = value and theme.Cyan or theme.SurfaceHover,
        })

        tween(knob, 0.18, {
            Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = value and Color3.fromRGB(255, 255, 255) or theme.Muted,
        })

        if shouldCallback then
            safeCallback(config.Callback, value)
        end
    end

    local clickArea = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, card)

    clickArea.Activated:Connect(function()
        value = not value
        update(true)
    end)

    update(false)

    return {
        Instance = card,
        GetValue = function()
            return value
        end,
        SetValue = function(_, newValue, shouldCallback)
            value = newValue == true
            update(shouldCallback == true)
        end,
    }
end

-- Slider ----------------------------------------------------------------------

function SectionMethods:CreateSlider(config)
    config = config or {}

    local theme = self.Theme
    local minimum = tonumber(config.Min) or 0
    local maximum = tonumber(config.Max) or 100
    local step = math.max(tonumber(config.Step) or 1, 0.000001)
    local decimals = math.clamp(tonumber(config.Decimals) or 0, 0, 4)

    assert(maximum > minimum, "PhongUI Slider: Max must be greater than Min.")

    local card = makeControlCard(self, "Slider", 57)

    local label = makeText(card, config.Name or "Slider", 11, theme.Text, Enum.Font.GothamMedium)
    label.Position = UDim2.fromOffset(11, 5)
    label.Size = UDim2.new(1, -90, 0, 18)

    local valueText = makeText(card, "", 10, theme.Cyan, Enum.Font.GothamBold)
    valueText.TextXAlignment = Enum.TextXAlignment.Right
    valueText.Position = UDim2.new(1, -75, 0, 5)
    valueText.Size = UDim2.fromOffset(64, 18)

    local bar = create("Frame", {
        Position = UDim2.new(0, 11, 0, 35),
        Size = UDim2.new(1, -22, 0, 5),
        BackgroundColor3 = theme.SurfaceHover,
        BorderSizePixel = 0,
    }, card)
    addCorner(bar, 8)

    local fill = create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = theme.Cyan,
        BorderSizePixel = 0,
    }, bar)
    addCorner(fill, 8)
    makeGradient(fill, theme, 0)

    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Color3.fromRGB(245, 250, 255),
        BorderSizePixel = 0,
    }, bar)
    addCorner(knob, 20)
    addStroke(knob, theme.Cyan, 0.1, 1.5)

    local value = math.clamp(tonumber(config.Default) or minimum, minimum, maximum)
    local dragging = false

    local function setValue(newValue, shouldCallback)
        newValue = math.clamp(newValue, minimum, maximum)
        newValue = minimum + math.floor(((newValue - minimum) / step) + 0.5) * step
        newValue = math.clamp(newValue, minimum, maximum)

        value = newValue
        local alpha = (value - minimum) / (maximum - minimum)

        tween(fill, 0.08, {
            Size = UDim2.new(alpha, 0, 1, 0),
        }, Enum.EasingStyle.Quad)

        tween(knob, 0.08, {
            Position = UDim2.new(alpha, 0, 0.5, 0),
        }, Enum.EasingStyle.Quad)

        valueText.Text = formatNumber(value, decimals)

        if shouldCallback then
            safeCallback(config.Callback, value)
        end
    end

    local function updateFromInput(input)
        local alpha = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1),
            0,
            1
        )
        setValue(minimum + (maximum - minimum) * alpha, true)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromInput(input)
        end
    end)

    local moveConnection = UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            updateFromInput(input)
        end
    end)

    local endConnection = UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    card.Destroying:Connect(function()
        if moveConnection.Connected then
            moveConnection:Disconnect()
        end
        if endConnection.Connected then
            endConnection:Disconnect()
        end
    end)

    setValue(value, false)

    return {
        Instance = card,
        GetValue = function()
            return value
        end,
        SetValue = function(_, newValue, shouldCallback)
            setValue(tonumber(newValue) or minimum, shouldCallback == true)
        end,
    }
end

-- Dropdown --------------------------------------------------------------------

function SectionMethods:CreateDropdown(config)
    config = config or {}

    local theme = self.Theme
    local options = config.Options or {}
    local selected = config.Default
    local expanded = false
    local optionHeight = 29
    local maxVisible = math.min(#options, math.max(1, tonumber(config.MaxVisible) or 4))

    local card = makeControlCard(self, "Dropdown", 41)

    local header = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 41),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, card)

    local label = makeText(header, config.Name or "Dropdown", 11, theme.Text, Enum.Font.GothamMedium)
    label.Position = UDim2.fromOffset(11, 0)
    label.Size = UDim2.new(0.55, -8, 1, 0)

    local selectedText = makeText(header, selected or "Select...", 10, theme.Cyan, Enum.Font.Gotham)
    selectedText.TextXAlignment = Enum.TextXAlignment.Right
    selectedText.Position = UDim2.new(0.55, 0, 0, 0)
    selectedText.Size = UDim2.new(0.45, -30, 1, 0)

    local arrow = makeText(header, "⌄", 17, theme.Muted, Enum.Font.Gotham)
    arrow.TextXAlignment = Enum.TextXAlignment.Center
    arrow.Position = UDim2.new(1, -27, 0, 0)
    arrow.Size = UDim2.fromOffset(20, 41)

    local optionsHolder = create("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 41),
        Size = UDim2.new(1, -16, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Blue,
        ScrollBarImageTransparency = 0.25,
    }, card)

    create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
    }, optionsHolder)

    local function resize(open)
        expanded = open
        local targetHeight = open and (41 + maxVisible * optionHeight + 8) or 41

        tween(card, 0.2, {
            Size = UDim2.new(1, 0, 0, targetHeight),
        })

        tween(optionsHolder, 0.2, {
            Size = UDim2.new(1, -16, 0, open and (maxVisible * optionHeight + 4) or 0),
        })

        tween(arrow, 0.18, {
            Rotation = open and 180 or 0,
        })
    end

    local function choose(option)
        selected = option
        selectedText.Text = tostring(option)
        resize(false)
        safeCallback(config.Callback, option)
    end

    for index, option in ipairs(options) do
        local optionButton = create("TextButton", {
            Name = "Option_" .. tostring(index),
            Size = UDim2.new(1, 0, 0, optionHeight - 3),
            BackgroundColor3 = theme.SurfaceHover,
            Text = tostring(option),
            TextColor3 = theme.Muted,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = index,
        }, optionsHolder)

        addCorner(optionButton, 6)

        optionButton.MouseEnter:Connect(function()
            tween(optionButton, 0.12, {
                TextColor3 = theme.Text,
                BackgroundColor3 = theme.Border,
            })
        end)

        optionButton.MouseLeave:Connect(function()
            tween(optionButton, 0.12, {
                TextColor3 = theme.Muted,
                BackgroundColor3 = theme.SurfaceHover,
            })
        end)

        optionButton.Activated:Connect(function()
            choose(option)
        end)
    end

    header.Activated:Connect(function()
        resize(not expanded)
    end)

    return {
        Instance = card,
        GetValue = function()
            return selected
        end,
        SetValue = function(_, newValue, shouldCallback)
            selected = newValue
            selectedText.Text = tostring(newValue)
            if shouldCallback then
                safeCallback(config.Callback, newValue)
            end
        end,
        Refresh = function(_, newOptions)
            options = newOptions or {}
            for _, child in ipairs(optionsHolder:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            maxVisible = math.min(#options, math.max(1, tonumber(config.MaxVisible) or 4))
            for index, option in ipairs(options) do
                local optionButton = create("TextButton", {
                    Name = "Option_" .. tostring(index),
                    Size = UDim2.new(1, 0, 0, optionHeight - 3),
                    BackgroundColor3 = theme.SurfaceHover,
                    Text = tostring(option),
                    TextColor3 = theme.Muted,
                    TextSize = 10,
                    Font = Enum.Font.Gotham,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    LayoutOrder = index,
                }, optionsHolder)
                addCorner(optionButton, 6)
                optionButton.Activated:Connect(function()
                    choose(option)
                end)
            end
            if expanded then
                resize(true)
            end
        end,
    }
end

-- Textbox ---------------------------------------------------------------------

function SectionMethods:CreateTextbox(config)
    config = config or {}

    local theme = self.Theme
    local card = makeControlCard(self, "Textbox", 45)

    local label = makeText(card, config.Name or "Textbox", 11, theme.Text, Enum.Font.GothamMedium)
    label.Position = UDim2.fromOffset(11, 0)
    label.Size = UDim2.new(0.42, -5, 1, 0)

    local input = create("TextBox", {
        Position = UDim2.new(0.42, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.new(0.58, -10, 0, 29),
        BackgroundColor3 = theme.SurfaceHover,
        Text = config.Default or "",
        PlaceholderText = config.Placeholder or "Enter text...",
        PlaceholderColor3 = theme.Muted,
        TextColor3 = theme.Text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = config.ClearOnFocus == true,
        TextXAlignment = Enum.TextXAlignment.Left,
        BorderSizePixel = 0,
    }, card)

    addCorner(input, 6)

    create("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
    }, input)

    input.FocusLost:Connect(function(enterPressed)
        if config.FireOnEnter == false or enterPressed then
            safeCallback(config.Callback, input.Text)
        end
    end)

    return {
        Instance = card,
        GetValue = function()
            return input.Text
        end,
        SetValue = function(_, value, shouldCallback)
            input.Text = tostring(value or "")
            if shouldCallback then
                safeCallback(config.Callback, input.Text)
            end
        end,
    }
end

-- Label and paragraph ---------------------------------------------------------

function SectionMethods:CreateLabel(config)
    if typeof(config) == "string" then
        config = { Text = config }
    end
    config = config or {}

    local label = makeText(self.Content, config.Text or config.Name or "Label",
        config.TextSize or 11, config.Color or self.Theme.Muted, Enum.Font.Gotham)
    label.Name = "Label"
    label.Size = UDim2.new(1, 0, 0, config.Height or 24)
    label.LayoutOrder = nextOrder(self)
    label.TextWrapped = config.Wrapped == true

    return {
        Instance = label,
        SetText = function(_, text)
            label.Text = tostring(text)
        end,
    }
end

function SectionMethods:CreateParagraph(config)
    config = config or {}

    local card = makeControlCard(self, "Paragraph", config.Height or 66)
    local titleLabel = makeText(card, config.Title or "Information",
        11, self.Theme.Text, Enum.Font.GothamBold)
    titleLabel.Position = UDim2.fromOffset(10, 7)
    titleLabel.Size = UDim2.new(1, -20, 0, 17)

    local bodyLabel = makeText(card, config.Content or "Description",
        10, self.Theme.Muted, Enum.Font.Gotham)
    bodyLabel.Position = UDim2.fromOffset(10, 26)
    bodyLabel.Size = UDim2.new(1, -20, 1, -32)
    bodyLabel.TextWrapped = true
    bodyLabel.TextYAlignment = Enum.TextYAlignment.Top

    return {
        Instance = card,
        SetTitle = function(_, text)
            titleLabel.Text = tostring(text)
        end,
        SetContent = function(_, text)
            bodyLabel.Text = tostring(text)
        end,
    }
end

function SectionMethods:CreateDivider()
    local holder = create("Frame", {
        Name = "Divider",
        Size = UDim2.new(1, 0, 0, 8),
        BackgroundTransparency = 1,
        LayoutOrder = nextOrder(self),
    }, self.Content)

    local line = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = self.Theme.Border,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
    }, holder)

    return holder
end

return PhongUI
