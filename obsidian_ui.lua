-- Obsidian Red Luxe v4.0 — Standalone UI Library Bundle
-- Host this file publicly (GitHub Raw / CDN) for native non-VM UI rendering.

    local __DwagUIModules = {}
    __DwagUIModules.Theme = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Theme.lua
-- Centralized color tokens, typography hierarchy, and spacing
--============================================================

local Theme = {}

Theme.Presets = {
    ["Obsidian Red Luxe"] = {
        Background        = Color3.fromRGB(17, 17, 19),   -- #111113
        Surface           = Color3.fromRGB(24, 24, 27),   -- #18181B
        SurfaceElevated   = Color3.fromRGB(32, 32, 36),   -- #202024
        SurfaceHover      = Color3.fromRGB(40, 40, 46),   -- #28282E
        Sidebar           = Color3.fromRGB(20, 20, 23),   -- #141417
        Header            = Color3.fromRGB(22, 22, 25),   -- #161619
        InputBg           = Color3.fromRGB(15, 15, 18),   -- #0F0F12
        TrackOff          = Color3.fromRGB(46, 46, 54),   -- #2E2E36

        Accent            = Color3.fromRGB(225, 29, 54),  -- #E11D36
        AccentBright      = Color3.fromRGB(255, 48, 72),  -- #FF3048
        AccentDark        = Color3.fromRGB(64, 16, 26),   -- #40101A

        TextPrimary       = Color3.fromRGB(244, 244, 248),
        TextSecondary     = Color3.fromRGB(176, 176, 188),
        TextMuted         = Color3.fromRGB(130, 130, 144),

        BorderSubtle      = Color3.fromRGB(39, 39, 44),   -- #27272C solid 1px hairline
        BorderSubtleAlpha = 0,
        BorderStrong      = Color3.fromRGB(56, 56, 64),   -- #383840
        BorderStrongAlpha = 0,
        BorderAccent      = Color3.fromRGB(225, 29, 54),
        BorderAccentAlpha = 0.45,

        Success           = Color3.fromRGB(52, 211, 132),
        Warning           = Color3.fromRGB(245, 180, 60),
        Danger            = Color3.fromRGB(255, 48, 72),
    },
    ["Dark Classic"] = {
        Background        = Color3.fromRGB(16, 16, 19),
        Surface           = Color3.fromRGB(23, 23, 26),
        SurfaceElevated   = Color3.fromRGB(31, 31, 35),
        SurfaceHover      = Color3.fromRGB(39, 39, 45),
        Sidebar           = Color3.fromRGB(19, 19, 22),
        Header            = Color3.fromRGB(21, 21, 24),
        InputBg           = Color3.fromRGB(14, 14, 17),
        TrackOff          = Color3.fromRGB(46, 46, 54),
        Accent            = Color3.fromRGB(255, 48, 72),
        AccentBright      = Color3.fromRGB(255, 48, 72),
        AccentDark        = Color3.fromRGB(64, 16, 26),
        BorderAccent      = Color3.fromRGB(255, 48, 72),
    },
    ["Crimson Ember"] = {
        Accent          = Color3.fromRGB(235, 52, 42),
        AccentBright    = Color3.fromRGB(255, 92, 72),
        AccentDark      = Color3.fromRGB(112, 22, 18),
        BorderAccent    = Color3.fromRGB(235, 52, 42),
    },
    ["Ruby Noir"] = {
        Accent          = Color3.fromRGB(190, 20, 75),
        AccentBright    = Color3.fromRGB(240, 52, 112),
        AccentDark      = Color3.fromRGB(88, 12, 38),
        BorderAccent    = Color3.fromRGB(190, 20, 75),
    },
    ["Obsidian Gold"] = {
        Accent          = Color3.fromRGB(218, 165, 52),
        AccentBright    = Color3.fromRGB(248, 198, 86),
        AccentDark      = Color3.fromRGB(102, 74, 20),
        BorderAccent    = Color3.fromRGB(218, 165, 52),
    },
    ["Arctic Steel"] = {
        Accent          = Color3.fromRGB(64, 156, 255),
        AccentBright    = Color3.fromRGB(110, 186, 255),
        AccentDark      = Color3.fromRGB(28, 68, 118),
        BorderAccent    = Color3.fromRGB(64, 156, 255),
    },
}

Theme.Typography = {
    Title       = { Font = Enum.Font.GothamBold,     Size = 15 },
    TabHeader   = { Font = Enum.Font.GothamBold,     Size = 15 },
    Section     = { Font = Enum.Font.GothamSemibold, Size = 13 },
    Label       = { Font = Enum.Font.GothamMedium,   Size = 13 },
    Description = { Font = Enum.Font.Gotham,         Size = 12 },
    Control     = { Font = Enum.Font.GothamSemibold, Size = 12 },
    Badge       = { Font = Enum.Font.GothamBold,     Size = 11 },
    Mono        = { Font = Enum.Font.RobotoMono,     Size = 12 },
}

Theme.Metrics = {
    WindowRadius    = 18,
    CardRadius      = 10,
    ControlRadius   = 6,
    PillRadius      = 99,
    SidebarWidth    = 172,
    HeaderHeight    = 44,
    SectionPadding  = 10,
    RowHeight       = 38,
    RowGap          = 6,
    SectionGap      = 10,
}

function Theme.BuildFromAccent(accentColor)
    local h, s, v = Color3.toHSV(accentColor)
    local bright = Color3.fromHSV(h, math.max(0, s * 0.92), math.min(1, v * 1.18))
    local dark   = Color3.fromHSV(h, math.min(1, s * 1.05), math.max(0.18, v * 0.45))
    return {
        Accent       = accentColor,
        AccentBright = bright,
        AccentDark   = dark,
        BorderAccent = accentColor,
    }
end

return Theme
    end)()
    __DwagUIModules.Cleanup = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Services/Cleanup.lua
-- Centralized connection, instance, and callback janitor
--============================================================

local Cleanup = {}
Cleanup.__index = Cleanup

function Cleanup.new()
    return setmetatable({
        _connections = {},
        _instances   = {},
        _callbacks   = {},
        _cleaned     = false,
    }, Cleanup)
end

function Cleanup:AddConnection(conn)
    if not conn then return nil end
    if self._cleaned then
        pcall(function() conn:Disconnect() end)
        return nil
    end
    table.insert(self._connections, conn)
    return conn
end

function Cleanup:AddInstance(inst)
    if not inst then return nil end
    if self._cleaned then
        pcall(function() inst:Destroy() end)
        return nil
    end
    table.insert(self._instances, inst)
    return inst
end

function Cleanup:AddCallback(fn)
    if type(fn) ~= "function" then return nil end
    if self._cleaned then
        pcall(fn)
        return nil
    end
    table.insert(self._callbacks, fn)
    return fn
end

function Cleanup:CleanAll()
    if self._cleaned then return end
    self._cleaned = true

    for i = #self._connections, 1, -1 do
        local c = self._connections[i]
        self._connections[i] = nil
        pcall(function() c:Disconnect() end)
    end
    for i = #self._callbacks, 1, -1 do
        local fn = self._callbacks[i]
        self._callbacks[i] = nil
        pcall(fn)
    end
    for i = #self._instances, 1, -1 do
        local inst = self._instances[i]
        self._instances[i] = nil
        pcall(function() inst:Destroy() end)
    end
end

return Cleanup
    end)()
    __DwagUIModules.Animation = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe v4.2
-- Module: UI/Services/Animation.lua
-- Smooth TweenService animation engine with completion callbacks
--============================================================

local TweenService = game:GetService("TweenService")

local Animation = {}

Animation.Enabled = true

-- Standardized durations (seconds)
Animation.Durations = {
    Hover        = 0.14, -- 140ms
    Press        = 0.08, -- 80ms tactile feedback
    Toggle       = 0.18, -- 180ms
    Slider       = 0.10, -- 100ms smooth glide
    Dropdown     = 0.18, -- 180ms
    Tab          = 0.22, -- 220ms
    Window       = 0.26, -- 260ms
    Notification = 0.22, -- 220ms
}

local activeTweens = setmetatable({}, { __mode = "k" })

function Animation.SetEnabled(enabled)
    Animation.Enabled = (enabled ~= false)
end

function Animation.Tween(instance, props, durationOrPreset, easingStyle, easingDirection, onCompleted)
    if not instance or not props then
        if onCompleted then task.spawn(onCompleted) end
        return nil
    end

    local dur = durationOrPreset
    if type(dur) == "string" then
        dur = Animation.Durations[dur] or 0.16
    elseif type(dur) ~= "number" then
        dur = 0.16
    end

    local prevMap = activeTweens[instance]
    if prevMap then
        local cancelled = {}
        for prop, _ in pairs(props) do
            local prevTw = prevMap[prop]
            if prevTw then
                if not cancelled[prevTw] then
                    cancelled[prevTw] = true
                    pcall(function() prevTw:Cancel() end)
                end
                prevMap[prop] = nil
            end
        end
        if next(cancelled) then
            for k, twRef in pairs(prevMap) do
                if cancelled[twRef] then
                    prevMap[k] = nil
                end
            end
        end
    end

    if not Animation.Enabled or dur <= 0 then
        for prop, val in pairs(props) do
            pcall(function() instance[prop] = val end)
        end
        if onCompleted then task.spawn(onCompleted) end
        return nil
    end

    local info = TweenInfo.new(
        dur,
        easingStyle or Enum.EasingStyle.Quint,
        easingDirection or Enum.EasingDirection.Out
    )
    local ok, tween = pcall(function()
        return TweenService:Create(instance, info, props)
    end)
    if ok and tween then
        local propMap = activeTweens[instance]
        if not propMap then
            propMap = {}
            activeTweens[instance] = propMap
        end
        for prop, _ in pairs(props) do
            propMap[prop] = tween
        end
        tween.Completed:Once(function(playbackState)
            local pm = activeTweens[instance]
            if pm then
                for prop, _ in pairs(props) do
                    if pm[prop] == tween then
                        pm[prop] = nil
                    end
                end
                if next(pm) == nil then
                    activeTweens[instance] = nil
                end
            end
            if onCompleted and playbackState == Enum.PlaybackState.Completed then
                pcall(onCompleted)
            end
        end)
        tween:Play()
        return tween
    else
        for prop, val in pairs(props) do
            pcall(function() instance[prop] = val end)
        end
        if onCompleted then task.spawn(onCompleted) end
    end
    return nil
end

return Animation
    end)()
    __DwagUIModules.ThemeManager = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Services/ThemeManager.lua
-- Live reactive theme token propagation across all components
--============================================================

local ThemeManager = {}
ThemeManager.__index = ThemeManager

function ThemeManager.new(ThemeModule, AnimationModule)
    local base = {}
    for k, v in pairs(ThemeModule.Presets["Obsidian Red Luxe"]) do
        base[k] = v
    end
    return setmetatable({
        _themeModule = ThemeModule,
        _anim        = AnimationModule,
        Tokens       = base,
        CurrentName  = "Obsidian Red Luxe",
        _bindings    = {}, -- { {inst=Instance, prop=string, token=string, condition=fn?} }
        _listeners   = {}, -- { fn(tokens) }
    }, ThemeManager)
end

function ThemeManager:Get(tokenKey)
    return self.Tokens[tokenKey]
end

function ThemeManager:Clear()
    table.clear(self._bindings)
    table.clear(self._listeners)
end

function ThemeManager:Bind(instance, property, tokenKey, conditionFn)
    if not instance or not property or not tokenKey then return instance end
    local val = self.Tokens[tokenKey]
    if val ~= nil then
        pcall(function() instance[property] = val end)
    end
    table.insert(self._bindings, {
        inst = instance,
        prop = property,
        token = tokenKey,
        cond = conditionFn,
        hadParent = instance.Parent ~= nil,
    })
    return instance
end

function ThemeManager:OnChange(fn)
    if type(fn) == "function" then
        table.insert(self._listeners, fn)
    end
end

function ThemeManager:_propagate()
    -- Prune destroyed or unparented instances while updating live ones
    for i = #self._bindings, 1, -1 do
        local b = self._bindings[i]
        local hasParent = false
        local alive = pcall(function()
            hasParent = (b.inst and b.inst.Parent ~= nil) == true
            return b.inst.ClassName
        end)
        if hasParent then b.hadParent = true end
        if not alive or not b.inst or (b.hadParent and not hasParent) then
            table.remove(self._bindings, i)
        else
            local shouldApply = true
            if b.cond then
                local ok, res = pcall(b.cond)
                shouldApply = ok and res == true
            end
            if shouldApply then
                local val = self.Tokens[b.token]
                if val ~= nil then
                    pcall(function() b.inst[b.prop] = val end)
                end
            end
        end
    end

    for _, fn in ipairs(self._listeners) do
        pcall(fn, self.Tokens)
    end
end

function ThemeManager:SetAccent(accentColor)
    if typeof(accentColor) ~= "Color3" then return end
    local derived = self._themeModule.BuildFromAccent(accentColor)
    for k, v in pairs(derived) do
        self.Tokens[k] = v
    end
    self:_propagate()
end

function ThemeManager:ApplyPreset(presetName)
    local base = self._themeModule.Presets["Obsidian Red Luxe"]
    local preset = self._themeModule.Presets[presetName]
    if not preset then return false end
    for k, v in pairs(base) do
        self.Tokens[k] = v
    end
    for k, v in pairs(preset) do
        self.Tokens[k] = v
    end
    self.CurrentName = presetName
    self:_propagate()
    return true
end

function ThemeManager:GetPresetNames()
    local names = {}
    for k in pairs(self._themeModule.Presets) do
        table.insert(names, k)
    end
    table.sort(names)
    return names
end

return ThemeManager
    end)()
    __DwagUIModules.UIBackend = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe v6.0
-- Module: UI/Services/UIBackend.lua
-- Razor-sharp GothamSSm FontFace + AutoLocalize=false
--============================================================

local CoreGui = nil
pcall(function() CoreGui = game:GetService("CoreGui") end)
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local function _detectMobileDevice()
    local platOk, plat = pcall(function() return UIS:GetPlatform() end)
    local isMobileOS, isDesktopOS = false, false
    if platOk and plat ~= nil then
        pcall(function()
            isMobileOS = (plat == Enum.Platform.IOS or plat == Enum.Platform.Android)
            isDesktopOS = (plat == Enum.Platform.Windows or plat == Enum.Platform.OSX or plat == Enum.Platform.Linux or plat == Enum.Platform.UWP)
        end)
        if isMobileOS then return true end
    end
    if not UIS.TouchEnabled then return false end
    if not UIS.KeyboardEnabled or UIS.MouseEnabled == false then return true end
    if not isDesktopOS then
        local prefOk, isTouchPref = pcall(function() return UIS.PreferredInput == Enum.PreferredInput.Touch end)
        if prefOk and isTouchPref then return true end
        local vpNow = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
        if vpNow and vpNow.X > 10 and vpNow.Y > 10 and math.min(vpNow.X, vpNow.Y) < 620 then
            return true
        end
    end
    return false
end

local _isMobile = _detectMobileDevice()

local UIBackend = {
    IsMobile = _detectMobileDevice,
}

local GOTHAM_FAMILY = "rbxasset://fonts/families/GothamSSm.json"
local MONO_FAMILY   = "rbxasset://fonts/families/RobotoMono.json"

local WEIGHT_MAP = {
    Regular   = Enum.FontWeight.Regular,
    Medium    = Enum.FontWeight.Medium,
    SemiBold  = Enum.FontWeight.SemiBold,
    Bold      = Enum.FontWeight.Bold,
    ExtraBold = Enum.FontWeight.ExtraBold,
}

local FALLBACK_ENUM = {
    Regular   = Enum.Font.Gotham,
    Medium    = Enum.Font.GothamMedium,
    SemiBold  = Enum.Font.GothamSemibold,
    Bold      = Enum.Font.GothamBold,
    ExtraBold = Enum.Font.GothamBlack,
}

local function applyCrispFont(inst, fontEnum)
    local isMono = (fontEnum == Enum.Font.RobotoMono or fontEnum == Enum.Font.Code)
    local weightKey = "Medium"
    if fontEnum == Enum.Font.Gotham then weightKey = "Regular"
    elseif fontEnum == Enum.Font.GothamMedium then weightKey = "Medium"
    elseif fontEnum == Enum.Font.GothamSemibold then weightKey = "SemiBold"
    elseif fontEnum == Enum.Font.GothamBold then weightKey = "Bold"
    elseif fontEnum == Enum.Font.GothamBlack then weightKey = "ExtraBold" end

    local ok = pcall(function()
        inst.Font = isMono and Enum.Font.RobotoMono or (FALLBACK_ENUM[weightKey] or Enum.Font.GothamMedium)
    end)
    if not ok then
        pcall(function()
            inst.Font = isMono and Enum.Font.RobotoMono or (FALLBACK_ENUM[weightKey] or Enum.Font.GothamMedium)
        end)
    end
end

function UIBackend.DetectCapabilities()
    local hasDrawing = false
    pcall(function()
        hasDrawing = (type(Drawing) == "table" or typeof(Drawing) == "table") and type(Drawing.new) == "function"
    end)
    return {
        Instance = true,
        Drawing  = hasDrawing,
        GetHui   = (type(gethui) == "function"),
        PreferredUIBackend = "Instance",
    }
end

function UIBackend.ResolveGuiParent()
    local target = nil
    pcall(function()
        if type(gethui) == "function" then target = gethui() end
    end)
    if target then return target end
    local ok, cg = pcall(function() return CoreGui end)
    if ok and cg then
        local testOk = pcall(function() local t = Instance.new("Folder"); t.Parent = cg; t:Destroy() end)
        if testOk then return cg end
    end
    local lp = Players.LocalPlayer
    if lp then
        local okP, pg = pcall(function() return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5) end)
        if okP and pg then return pg end
    end
    return nil
end

UIBackend.Instance = {}

function UIBackend.Instance.ApplyFont(inst, fontEnum)
    applyCrispFont(inst, fontEnum)
end

function UIBackend.Instance.Create(className, props, parent)
    local obj = Instance.new(className)
    if className == "ScreenGui" then
        pcall(function() obj.AutoLocalize = false end)
    elseif className == "TextBox" then
        obj.ClipsDescendants = true
        pcall(function() obj.TextTruncate = Enum.TextTruncate.AtEnd end)
    end
    local requestedFont = nil
    if props then
        for k, v in pairs(props) do
            if k == "Font" then
                requestedFont = v
            else
                obj[k] = v
            end
        end
    end
    if requestedFont ~= nil then
        applyCrispFont(obj, requestedFont)
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

function UIBackend.Instance.Corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

function UIBackend.Instance.Stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(39, 39, 44)
    s.Thickness = thickness or 1
    s.Transparency = transparency ~= nil and transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

function UIBackend.Instance.Padding(parent, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, top or 0)
    p.PaddingBottom = UDim.new(0, bottom or top or 0)
    p.PaddingLeft   = UDim.new(0, left or top or 0)
    p.PaddingRight  = UDim.new(0, right or left or top or 0)
    p.Parent = parent
    return p
end

function UIBackend.Instance.Shadow(parent, transparency)
    local sh = Instance.new("ImageLabel")
    sh.Name = "AmbientShadow"
    sh.BackgroundTransparency = 1
    sh.Image = "rbxassetid://1316045217"
    sh.ImageColor3 = Color3.fromRGB(0, 0, 0)
    sh.ImageTransparency = transparency or 0.35
    sh.ScaleType = Enum.ScaleType.Slice
    sh.SliceCenter = Rect.new(10, 10, 118, 118)
    sh.Size = UDim2.new(1, 36, 1, 36)
    sh.Position = UDim2.fromOffset(-18, -16)
    sh.ZIndex = 0
    sh.Parent = parent
    return sh
end

function UIBackend.Instance.Gradient(parent, c1, c2, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2),
    })
    g.Rotation = rotation or 90
    g.Parent = parent
    return g
end

UIBackend.Drawing = {}

function UIBackend.Drawing.IsSupported()
    return UIBackend.DetectCapabilities().Drawing
end

function UIBackend.Drawing.Create(drawType, props)
    if not UIBackend.Drawing.IsSupported() then return nil end
    local ok, obj = pcall(Drawing.new, drawType)
    if not ok or not obj then return nil end
    if props then
        for k, v in pairs(props) do
            pcall(function() obj[k] = v end)
        end
    end
    return obj
end

function UIBackend.Drawing.Destroy(obj)
    if not obj then return end
    pcall(function()
        obj.Visible = false
        if obj.Remove then obj:Remove()
        elseif obj.Destroy then obj:Destroy() end
    end)
end

return UIBackend
    end)()
    __DwagUIModules.InputManager = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Services/InputManager.lua
-- Single centralized UserInputService drag/move/release router
-- Eliminates duplicate per-component global UIS connections
--============================================================

local UIS = game:GetService("UserInputService")

local InputManager = {}
InputManager.__index = InputManager

function InputManager.new(cleanup)
    local self = setmetatable({
        _changedHandlers = {}, -- [id] = fn(input)
        _endedHandlers   = {}, -- [id] = fn(input)
        _nextId          = 0,
    }, InputManager)

    local c1 = UIS.InputChanged:Connect(function(input)
        for _, fn in pairs(self._changedHandlers) do
            pcall(fn, input)
        end
    end)
    local c2 = UIS.InputEnded:Connect(function(input)
        for _, fn in pairs(self._endedHandlers) do
            pcall(fn, input)
        end
    end)

    if cleanup then
        cleanup:AddConnection(c1)
        cleanup:AddConnection(c2)
        cleanup:AddCallback(function()
            table.clear(self._changedHandlers)
            table.clear(self._endedHandlers)
        end)
    end

    return self
end

function InputManager:IsTyping()
    local focused = nil
    pcall(function() focused = UIS:GetFocusedTextBox() end)
    return focused ~= nil
end

function InputManager:OnInputChanged(fn)
    self._nextId = self._nextId + 1
    local id = self._nextId
    self._changedHandlers[id] = fn
    return function()
        self._changedHandlers[id] = nil
    end
end

function InputManager:OnInputEnded(fn)
    self._nextId = self._nextId + 1
    local id = self._nextId
    self._endedHandlers[id] = fn
    return function()
        self._endedHandlers[id] = nil
    end
end

-- Attach a drag session only while actively pressed (zero idle overhead)
function InputManager:BeginDrag(onMove, onEnd, touchInput)
    local unsubMove, unsubEnd
    local active = true
    local filterTouch = (touchInput and touchInput.UserInputType == Enum.UserInputType.Touch) and touchInput or nil
    unsubMove = self:OnInputChanged(function(input)
        if not active then return end
        if filterTouch and input ~= filterTouch then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            pcall(onMove, input)
        end
    end)
    unsubEnd = self:OnInputEnded(function(input)
        if not active then return end
        if filterTouch and input ~= filterTouch then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            active = false
            if unsubMove then unsubMove() end
            if unsubEnd then unsubEnd() end
            if onEnd then pcall(onEnd, input) end
        end
    end)
    return function()
        if not active then return end
        active = false
        if unsubMove then unsubMove() end
        if unsubEnd then unsubEnd() end
    end
end

return InputManager
    end)()
    __DwagUIModules.KeybindManager = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Services/KeybindManager.lua
-- Centralized keybind registry, capture mode, conflict detection,
-- repeat debounce, typing guard, and menu toggle keybind
--============================================================

local UIS = game:GetService("UserInputService")

local KeybindManager = { _supportsGamepad = true }
KeybindManager.__index = KeybindManager

local CLEAR_KEYS = {
    Escape    = true,
    Backspace = true,
    Delete    = true,
}

local IGNORED_PAD_KEYS = {
    Unknown     = true,
    Thumbstick1 = true,
    Thumbstick2 = true,
}

local PAD_SHORT_LABELS = {
    ButtonL1 = "L1", ButtonL2 = "L2", ButtonL3 = "L3",
    ButtonR1 = "R1", ButtonR2 = "R2", ButtonR3 = "R3",
    ButtonA = "PadA", ButtonB = "PadB", ButtonX = "PadX", ButtonY = "PadY",
    ButtonStart = "Start", ButtonSelect = "Sel",
    DPadUp = "D-Up", DPadDown = "D-Dn", DPadLeft = "D-Lt", DPadRight = "D-Rt",
}

local function isGamepadInputType(ut)
    if not ut then return false end
    local s = tostring(ut.Name or "")
    return s:sub(1, 7) == "Gamepad"
end

function KeybindManager.FormatKey(key)
    local s = tostring(key or "NONE")
    if s == "" or s == "NONE" then return "NONE" end
    return PAD_SHORT_LABELS[s] or s
end

local function normalizeKey(key)
    if not key then return "NONE" end
    local s = tostring(key)
    if s == "" or s == "Unknown" or s == "NONE" or s == "None" or IGNORED_PAD_KEYS[s] then
        return "NONE"
    end
    return s
end

function KeybindManager.new(cleanup, inputManager, onConflictFn)
    local self = setmetatable({
        _entries       = {},      -- [id] = { id, key, callback, onChanged, lastFired, debounce }
        _capturing     = nil,     -- { id, onCaptured, onCancel }
        _inputManager  = inputManager,
        _onConflict    = onConflictFn,
        _menuKey       = "RightAlt",
        _menuCallback  = nil,
        _debounceSec   = 0.12,
        _enabled       = true,
    }, KeybindManager)

    local conn = UIS.InputBegan:Connect(function(input, gameProcessed)
        if not self._enabled then return end
        local isKb = (input.UserInputType == Enum.UserInputType.Keyboard)
        local isPad = isGamepadInputType(input.UserInputType)
        if not isKb and not isPad then return end
        if input.KeyCode == Enum.KeyCode.Unknown then return end

        local keyName = input.KeyCode.Name
        if isPad and IGNORED_PAD_KEYS[keyName] then return end

        -- Capture mode takes priority (even if UI button was clicked)
        if self._capturing then
            if self._inputManager and self._inputManager:IsTyping() then return end
            local cap = self._capturing
            self._capturing = nil
            if CLEAR_KEYS[keyName] then
                if cap.onCaptured then pcall(cap.onCaptured, "NONE") end
            else
                if cap.onCaptured then pcall(cap.onCaptured, keyName) end
            end
            return
        end

        if isKb and gameProcessed then return end
        if self._inputManager and self._inputManager:IsTyping() then return end

        -- Menu visibility shortcut
        if self._menuKey ~= "NONE" and keyName == self._menuKey and self._menuCallback then
            pcall(self._menuCallback)
            return
        end

        -- Dispatch registered feature keybinds with repeat debounce
        local now = os.clock()
        for _, entry in pairs(self._entries) do
            if entry.key ~= "NONE" and entry.key == keyName then
                if (now - (entry.lastFired or 0)) >= (entry.debounce or self._debounceSec) then
                    entry.lastFired = now
                    if entry.callback then
                        task.spawn(entry.callback, keyName)
                    end
                end
            end
        end
    end)

    if cleanup then
        cleanup:AddConnection(conn)
        cleanup:AddCallback(function()
            self._enabled = false
            self._capturing = nil
            table.clear(self._entries)
        end)
    end

    return self
end

function KeybindManager:SetMenuToggle(keyName, callback)
    self._menuKey = normalizeKey(keyName)
    if callback then self._menuCallback = callback end
end

function KeybindManager:GetMenuToggleKey()
    return self._menuKey
end

function KeybindManager:FindConflicts(keyName, excludeId)
    local norm = normalizeKey(keyName)
    if norm == "NONE" then return {} end
    local conflicts = {}
    if excludeId ~= "__MENU_TOGGLE__" and self._menuKey == norm then
        table.insert(conflicts, "Menu Toggle")
    end
    for id, entry in pairs(self._entries) do
        if id ~= excludeId and entry.key == norm then
            table.insert(conflicts, id)
        end
    end
    return conflicts
end

function KeybindManager:Register(id, initialKey, callback, onChanged)
    local norm = normalizeKey(initialKey)
    local entry = {
        id        = id,
        key       = norm,
        callback  = callback,
        onChanged = onChanged,
        lastFired = 0,
        debounce  = self._debounceSec,
    }
    self._entries[id] = entry
    return entry
end

function KeybindManager:Unregister(id)
    if self._capturing and self._capturing.id == id then
        self._capturing = nil
    end
    self._entries[id] = nil
end

function KeybindManager:Reassign(id, newKey, silent)
    local norm = normalizeKey(newKey)
    local entry = self._entries[id]
    if not entry then return norm, {} end

    local conflicts = self:FindConflicts(norm, id)
    entry.key = norm

    if not silent and #conflicts > 0 and self._onConflict then
        pcall(self._onConflict, id, norm, conflicts)
    end
    if not silent and entry.onChanged then
        pcall(entry.onChanged, norm)
    end
    return norm, conflicts
end

function KeybindManager:BeginCapture(id, onCaptured, onCancel)
    if self._capturing and self._capturing.onCancel then
        pcall(self._capturing.onCancel)
    end
    self._capturing = {
        id         = id,
        onCaptured = onCaptured,
        onCancel   = onCancel,
    }
end

function KeybindManager:CancelCapture(id)
    if self._capturing and (not id or self._capturing.id == id) then
        local cancel = self._capturing.onCancel
        self._capturing = nil
        if cancel then pcall(cancel) end
    end
end

function KeybindManager:Export()
    local out = {}
    for id, entry in pairs(self._entries) do
        if entry.key ~= "NONE" then
            out[id] = entry.key
        end
    end
    return out
end

function KeybindManager:GetAll()
    local list = {}
    for id, entry in pairs(self._entries) do
        if entry.key ~= "NONE" then
            table.insert(list, { Id = id, Key = entry.key })
        end
    end
    table.sort(list, function(a, b) return a.Id < b.Id end)
    return list
end

return KeybindManager
    end)()
    __DwagUIModules.StateManager = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Services/StateManager.lua
-- Single source of truth synchronizing UI components with
-- legacy feature state tables and config keys
--============================================================

local StateManager = {}
StateManager.__index = StateManager

function StateManager.new(externalState)
    return setmetatable({
        _store      = externalState or {},
        _components = {}, -- [flagKey] = componentObj
        _listeners  = {}, -- [flagKey] = { fn(val) }
    }, StateManager)
end

function StateManager:BindComponent(key, componentObj, initialValue)
    if not key then return end
    self._components[key] = componentObj
    if initialValue ~= nil and self._store[key] == nil then
        self._store[key] = initialValue
    end
end

function StateManager:Get(key)
    return self._store[key]
end

function StateManager:Set(key, value, silent)
    self._store[key] = value
    if not silent and self._listeners[key] then
        for _, fn in ipairs(self._listeners[key]) do
            pcall(fn, value)
        end
    end
end

function StateManager:PushToComponent(key, value, silent)
    self._store[key] = value
    local comp = self._components[key]
    if comp and comp.Set then
        pcall(function() comp:Set(value, silent) end)
    end
end

function StateManager:Subscribe(key, fn)
    if not self._listeners[key] then self._listeners[key] = {} end
    table.insert(self._listeners[key], fn)
end

function StateManager:GetComponent(key)
    return self._components[key]
end

function StateManager:ExportSnapshot()
    local snap = {}
    for k, v in pairs(self._store) do
        if typeof(v) ~= "Color3" then
            snap[k] = v
        end
    end
    return snap
end

return StateManager
    end)()
    __DwagUIModules.Notification = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Components/Notification.lua
-- Obsidian Red Luxe toast notification stack
--============================================================

local Notification = {}
Notification.__index = Notification

function Notification.new(ctx)
    local self = setmetatable({
        _ctx      = ctx,
        _gui      = nil,
        _list     = nil,
        _scaleObj = nil,
        _enabled  = true,
    }, Notification)
    return self
end

function Notification:SetEnabled(enabled)
    self._enabled = (enabled ~= false)
end

function Notification:SetScale(scaleVal)
    local mult = (self._ctx and self._ctx.Backend and self._ctx.Backend.IsMobile and self._ctx.Backend.IsMobile()) and 0.72 or 1.0
    self._baseHudScale = math.clamp(tonumber(scaleVal) or 1.0, 0.5, 1.5)
    if self._scaleObj then
        self._scaleObj.Scale = math.clamp(self._baseHudScale * mult, 0.45, 1.5)
    end
end

function Notification:_ensureContainer()
    if self._gui and self._gui.Parent then return end
    local ui = self._ctx.Backend.Instance
    local parent = self._ctx.Backend.ResolveGuiParent()
    local existing = parent and parent:FindFirstChild("DwagUI_Notif")
    if existing then pcall(function() existing:Destroy() end) end

    self._gui = ui.Create("ScreenGui", {
        Name = "DwagUI_Notif",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    }, parent)

    local isMob = (self._ctx and self._ctx.Backend and self._ctx.Backend.IsMobile and self._ctx.Backend.IsMobile())
        or (UIBackend and UIBackend.IsMobile and UIBackend.IsMobile()) or false
    local baseMul = isMob and 0.72 or 1.0
    local hudSc = math.clamp(tonumber(self._baseHudScale) or 1.0, 0.5, 1.5)
    self._scaleObj = ui.Create("UIScale", { Scale = math.clamp(hudSc * baseMul, 0.45, 1.5) }, self._gui)
    local listW = isMob and 236 or 316
    self._list = ui.Create("Frame", {
        Size = UDim2.new(0, listW, 1, -24),
        Position = UDim2.new(1, -(listW + 10), 0, 12),
        BackgroundTransparency = 1,
    }, self._gui)

    ui.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
    }, self._list)

    if self._ctx.Cleanup then
        self._ctx.Cleanup:AddInstance(self._gui)
    end
end

function Notification:Push(opts)
    if not self._enabled then return end
    opts = opts or {}
    self:_ensureContainer()

    local ui    = self._ctx.Backend.Instance
    local theme = self._ctx.ThemeManager
    local anim  = self._ctx.Animation
    local T     = theme.Tokens
    local dur   = tonumber(opts.Duration) or 3.5

    local toast = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = T.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self._list)
    ui.Corner(toast, 8)
    local border = ui.Stroke(toast, T.BorderAccent, 1, 1)

    local bar = ui.Create("Frame", {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 6, 0, 7),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
    }, toast)
    ui.Corner(bar, 2)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 18),
        Position = UDim2.new(0, 18, 0, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(opts.Title or "dwagcommunity"),
    }, toast)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 28),
        Position = UDim2.new(0, 18, 0, 27),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Text = tostring(opts.Content or opts.Description or ""),
    }, toast)

    local progBg = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, toast)
    local progFill = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
    }, progBg)

    anim.Tween(toast, { BackgroundTransparency = 0.04 }, "Notification")
    anim.Tween(border, { Transparency = T.BorderAccentAlpha }, "Notification")
    anim.Tween(progFill, { Size = UDim2.new(0, 0, 1, 0) }, dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

    task.delay(dur, function()
        if not toast or not toast.Parent then return end
        anim.Tween(toast, { BackgroundTransparency = 1 }, 0.22)
        anim.Tween(border, { Transparency = 1 }, 0.22)
        task.wait(0.24)
        if toast and toast.Parent then
            pcall(function() toast:Destroy() end)
        end
    end)
end

return Notification
    end)()
    __DwagUIModules.Tooltip = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Components/Tooltip.lua
-- Hover tooltip overlay anchored cleanly within window bounds
--============================================================

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(ctx, hostFrame)
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local box = ui.Create("Frame", {
        Name = "DwagTooltip",
        Size = UDim2.fromOffset(200, 28),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = T.Background,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 200,
    }, hostFrame)
    ui.Corner(box, 6)
    ui.Stroke(box, T.BorderAccent, 1, T.BorderAccentAlpha)
    ui.Padding(box, 5, 5, 9, 9)

    local lbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = T.TextPrimary,
        TextWrapped = true,
        Text = "",
        ZIndex = 201,
    }, box)

    return setmetatable({
        _box  = box,
        _lbl  = lbl,
        _host = hostFrame,
    }, Tooltip)
end

function Tooltip:Attach(target, text)
    if not target or not text or text == "" then return end
    target.MouseEnter:Connect(function()
        self._lbl.Text = tostring(text)
        local relX = target.AbsolutePosition.X - self._host.AbsolutePosition.X + 8
        local relY = target.AbsolutePosition.Y - self._host.AbsolutePosition.Y - 30
        if relY < 8 then
            relY = target.AbsolutePosition.Y - self._host.AbsolutePosition.Y + target.AbsoluteSize.Y + 6
        end
        self._box.Position = UDim2.fromOffset(math.max(8, relX), math.max(8, relY))
        self._box.Visible = true
    end)
    target.MouseLeave:Connect(function()
        self._box.Visible = false
    end)
end

return Tooltip
    end)()
    __DwagUIModules.Controls = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe v4.1
-- Module: UI/Components/Controls.lua
-- Sleek hairline-divided rows (no boxy gray-on-gray nesting),
-- glowing Blood-Red toggles, compact [KEY] badges, slim sliders,
-- full SV+Hue+HEX+RGB+Presets ColorPicker, MetricStrip & KeybindsOverview
--============================================================

local Controls = {}

local function colorToHex(c)
    return string.format("#%02X%02X%02X",
        math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.B * 255 + 0.5), 0, 255))
end

local function hexToColor(hex)
    if type(hex) ~= "string" then return nil end
    local clean = hex:gsub("#", ""):gsub("%s+", "")
    if #clean ~= 6 then return nil end
    local r = tonumber(clean:sub(1, 2), 16)
    local g = tonumber(clean:sub(3, 4), 16)
    local b = tonumber(clean:sub(5, 6), 16)
    if not (r and g and b) then return nil end
    return Color3.fromRGB(r, g, b)
end

local function addBottomDivider(ui, parent)
    ui.Create("Frame", {
        Size = UDim2.new(1, -12, 0, 1),
        Position = UDim2.new(0, 6, 1, -1),
        BackgroundColor3 = Color3.fromRGB(38, 38, 44),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
    }, parent)
end

local function bindPopupOutsideDismiss(windowObj, popup, ownerInst)
    local UIS = game:GetService("UserInputService")
    local GuiSvc = game:GetService("GuiService")
    local openedAt = os.clock()
    local insidePressAt = 0
    local extraConns = {}
    local function markInside()
        insidePressAt = os.clock()
    end
    local function hookInside(inst)
        if not (inst and inst:IsA("GuiObject")) then return end
        local okC, cn = pcall(function()
            return inst.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    markInside()
                end
            end)
        end)
        if okC and cn then table.insert(extraConns, cn) end
    end
    hookInside(popup)
    hookInside(ownerInst)
    if popup then
        for _, d in ipairs(popup:GetDescendants()) do hookInside(d) end
        local okDa, da = pcall(function() return popup.DescendantAdded:Connect(hookInside) end)
        if okDa and da then table.insert(extraConns, da) end
    end
    local conn
    local function cleanup()
        if conn then pcall(function() conn:Disconnect() end); conn = nil end
        for i = #extraConns, 1, -1 do
            pcall(function() extraConns[i]:Disconnect() end)
            extraConns[i] = nil
        end
    end
    conn = UIS.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        if (os.clock() - openedAt) < 0.14 then return end
        task.defer(function()
            if not (popup and popup.Parent) then
                cleanup()
                return
            end
            if (os.clock() - insidePressAt) < 0.18 then return end
            local pos = input.Position
            local sg = popup:FindFirstAncestorOfClass("ScreenGui")
            if sg and sg.IgnoreGuiInset then
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    local okMl, ml = pcall(function() return UIS:GetMouseLocation() end)
                    if okMl and typeof(ml) == "Vector2" then
                        pos = ml
                    else
                        local okGi, gi = pcall(function() return GuiSvc:GetGuiInset() end)
                        if okGi and gi then pos = Vector2.new(pos.X + gi.X, pos.Y + gi.Y) end
                    end
                elseif input.UserInputType == Enum.UserInputType.Touch then
                    local okGi, gi = pcall(function() return GuiSvc:GetGuiInset() end)
                    if okGi and gi then pos = Vector2.new(pos.X + gi.X, pos.Y + gi.Y) end
                end
            end
            local function hit(g)
                if not (g and g.Parent) then return false end
                local p, s = g.AbsolutePosition, g.AbsoluteSize
                return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
            end
            if not hit(popup) and not hit(ownerInst) then
                if windowObj and windowObj._closeActivePopup then windowObj:_closeActivePopup() end
            end
        end)
    end)
    return cleanup
end

--============================================================
-- FULL COLOR PICKER POPUP (SV Square + Hue Bar + HEX + RGB + Presets + Reset)
--============================================================
local function openFullColorPickerPopup(ctx, windowObj, anchorInst, currentColor, defaultColor, onSelect)
    if windowObj._activePopup and windowObj._activePopupOwner == anchorInst and windowObj._closeActivePopup then
        windowObj:_closeActivePopup()
        return
    end
    if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens
    local win   = windowObj.Frame
    local sc    = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1

    local abs = (anchorInst.AbsolutePosition - win.AbsolutePosition) / sc
    local ancW = anchorInst.AbsoluteSize.X / sc
    local ancH = anchorInst.AbsoluteSize.Y / sc
    local winW = win.AbsoluteSize.X / sc
    local winH = win.AbsoluteSize.Y / sc

    local pw, ph = 246, 286
    local px = math.clamp(abs.X + ancW - pw, 10, math.max(10, winW - pw - 10))
    local py = abs.Y + ancH + 6
    if py + ph > winH - 10 then
        py = math.max(10, abs.Y - ph - 6)
    end

    local h, s, v = Color3.toHSV(currentColor or Color3.fromRGB(225, 29, 54))
    local defCol  = defaultColor or Color3.fromRGB(225, 29, 54)

    local popup = ui.Create("Frame", {
        Name = "ObsidianColorPickerPopup",
        Size = UDim2.fromOffset(pw, ph),
        Position = UDim2.fromOffset(px, py),
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        ZIndex = 160,
        ClipsDescendants = true,
    }, win)
    ui.Corner(popup, 8)
    ui.Stroke(popup, T.BorderStrong or Color3.fromRGB(56, 56, 64), 1, 0)

    local svBox = ui.Create("TextButton", {
        Size = UDim2.fromOffset(pw - 20, 116),
        Position = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 161,
        ClipsDescendants = true,
    }, popup)
    ui.Corner(svBox, 6)
    ui.Stroke(svBox, T.BorderSubtle, 1, 0.90)

    local whiteLayer = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 162,
    }, svBox)
    local wg = Instance.new("UIGradient")
    wg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
    wg.Parent = whiteLayer

    local blackLayer = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 163,
    }, svBox)
    local bg = Instance.new("UIGradient")
    bg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
    bg.Rotation = 90
    bg.Parent = blackLayer

    local svKnob = ui.Create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(s, 0, 1 - v, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 165,
    }, svBox)
    ui.Corner(svKnob, 6)
    ui.Stroke(svKnob, Color3.new(0, 0, 0), 1.5, 0.15)

    local hueBar = ui.Create("TextButton", {
        Size = UDim2.fromOffset(pw - 20, 13),
        Position = UDim2.fromOffset(10, 133),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 161,
    }, popup)
    ui.Corner(hueBar, 6)
    local hg = Instance.new("UIGradient")
    hg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
    })
    hg.Parent = hueBar

    local hueKnob = ui.Create("Frame", {
        Size = UDim2.fromOffset(10, 15),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(h, 0, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
        ZIndex = 164,
    }, hueBar)
    ui.Corner(hueKnob, 4)
    ui.Stroke(hueKnob, Color3.new(0, 0, 0), 1, 0.2)

    local valBar = ui.Create("TextButton", {
        Size = UDim2.fromOffset(pw - 20, 13),
        Position = UDim2.fromOffset(10, 152),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 161,
    }, popup)
    ui.Corner(valBar, 6)
    local vg = Instance.new("UIGradient")
    vg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
        ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
    })
    vg.Parent = valBar

    local valKnob = ui.Create("Frame", {
        Size = UDim2.fromOffset(10, 15),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(v, 0, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
        ZIndex = 164,
    }, valBar)
    ui.Corner(valKnob, 4)
    ui.Stroke(valKnob, Color3.new(0, 0, 0), 1, 0.2)

    local preview = ui.Create("Frame", {
        Size = UDim2.fromOffset(28, 26),
        Position = UDim2.fromOffset(10, 173),
        BackgroundColor3 = Color3.fromHSV(h, s, v),
        BorderSizePixel = 0,
        ZIndex = 161,
    }, popup)
    ui.Corner(preview, 6)
    ui.Stroke(preview, T.BorderSubtle, 1, 0.72)

    local hexBox = ui.Create("TextBox", {
        Size = UDim2.fromOffset(90, 26),
        Position = UDim2.fromOffset(44, 173),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = colorToHex(Color3.fromHSV(h, s, v)),
        ClearTextOnFocus = false,
        ZIndex = 161,
    }, popup)
    ui.Corner(hexBox, 6)
    ui.Stroke(hexBox, T.BorderSubtle, 1, 0.90)

    local rgbLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(92, 26),
        Position = UDim2.fromOffset(142, 173),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "",
        ZIndex = 161,
    }, popup)

    local function applyHSV(fire)
        local col = Color3.fromHSV(h, s, v)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
        hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
        valKnob.Position = UDim2.new(v, 0, 0.5, 0)
        vg.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromHSV(h, s, 1)),
        })
        preview.BackgroundColor3 = col
        hexBox.Text = colorToHex(col)
        rgbLbl.Text = string.format("%d,%d,%d",
            math.floor(col.R * 255 + 0.5),
            math.floor(col.G * 255 + 0.5),
            math.floor(col.B * 255 + 0.5))
        if fire and onSelect then onSelect(col) end
    end
    applyHSV(false)

    local function updateSV(pos)
        local rx = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
        local ry = math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
        s = rx; v = 1 - ry
        applyHSV(true)
    end
    svBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateSV(input.Position)
            inp:BeginDrag(function(m) updateSV(m.Position) end)
        end
    end)

    local function updateHue(pos)
        h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
        applyHSV(true)
    end
    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateHue(input.Position)
            inp:BeginDrag(function(m) updateHue(m.Position) end)
        end
    end)

    local function updateVal(pos)
        v = math.clamp((pos.X - valBar.AbsolutePosition.X) / math.max(valBar.AbsoluteSize.X, 1), 0, 1)
        applyHSV(true)
    end
    valBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateVal(input.Position)
            inp:BeginDrag(function(m) updateVal(m.Position) end)
        end
    end)

    hexBox.FocusLost:Connect(function()
        local parsed = hexToColor(hexBox.Text)
        if parsed then
            h, s, v = Color3.toHSV(parsed)
            applyHSV(true)
        else
            applyHSV(false)
        end
    end)

    local presets = {
        Color3.fromRGB(215, 25, 50),
        Color3.fromRGB(255, 48, 72),
        Color3.fromRGB(245, 145, 50),
        Color3.fromRGB(245, 210, 60),
        Color3.fromRGB(52, 211, 132),
        Color3.fromRGB(64, 224, 255),
        Color3.fromRGB(165, 95, 245),
        Color3.fromRGB(242, 242, 242),
    }
    local presetRow = ui.Create("Frame", {
        Size = UDim2.fromOffset(pw - 20, 22),
        Position = UDim2.fromOffset(10, 208),
        BackgroundTransparency = 1,
        ZIndex = 161,
    }, popup)
    ui.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, presetRow)

    for _, pcol in ipairs(presets) do
        local sw = ui.Create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = pcol,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 162,
        }, presetRow)
        ui.Corner(sw, 5)
        local swStk = ui.Stroke(sw, T.BorderSubtle, 1, 0.72)
        sw.MouseEnter:Connect(function()
            anim.Tween(swStk, { Color = Color3.new(1, 1, 1), Transparency = 0.15 }, "Hover")
        end)
        sw.MouseLeave:Connect(function()
            anim.Tween(swStk, { Color = T.BorderSubtle, Transparency = 0.72 }, "Hover")
        end)
        sw.MouseButton1Click:Connect(function()
            h, s, v = Color3.toHSV(pcol)
            applyHSV(true)
        end)
    end

    local resetBtn = ui.Create("TextButton", {
        Size = UDim2.fromOffset(138, 28),
        Position = UDim2.fromOffset(10, 244),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = "Reset Color",
        AutoButtonColor = false,
        ZIndex = 162,
    }, popup)
    ui.Corner(resetBtn, 6)
    local rstStk = ui.Stroke(resetBtn, T.BorderSubtle, 1, 0.90)
    resetBtn.MouseEnter:Connect(function()
        anim.Tween(resetBtn, { BackgroundColor3 = T.SurfaceHover }, "Hover")
        anim.Tween(rstStk, { Transparency = 0.35 }, "Hover")
    end)
    resetBtn.MouseLeave:Connect(function()
        anim.Tween(resetBtn, { BackgroundColor3 = T.SurfaceElevated }, "Hover")
        anim.Tween(rstStk, { Transparency = 0.90 }, "Hover")
    end)
    resetBtn.MouseButton1Click:Connect(function()
        h, s, v = Color3.toHSV(defCol)
        applyHSV(true)
    end)

    local doneBtn = ui.Create("TextButton", {
        Size = UDim2.fromOffset(80, 28),
        Position = UDim2.fromOffset(156, 244),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        Text = "Done",
        AutoButtonColor = false,
        ZIndex = 162,
    }, popup)
    ui.Corner(doneBtn, 6)
    doneBtn.MouseEnter:Connect(function()
        anim.Tween(doneBtn, { BackgroundColor3 = T.AccentBright }, "Hover")
    end)
    doneBtn.MouseLeave:Connect(function()
        anim.Tween(doneBtn, { BackgroundColor3 = T.Accent }, "Hover")
    end)
    doneBtn.MouseButton1Click:Connect(function()
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end
    end)

    popup.Size = UDim2.fromOffset(pw, 0)
    anim.Tween(popup, { Size = UDim2.fromOffset(pw, ph) }, "Dropdown")

    local unbindOutside = bindPopupOutsideDismiss(windowObj, popup, anchorInst)
    windowObj._activePopup = popup
    windowObj._activePopupOwner = anchorInst
    windowObj._closeActivePopup = function()
        if unbindOutside then unbindOutside(); unbindOutside = nil end
        local p = popup
        popup = nil
        if p and p.Parent then
            anim.Tween(p, { Size = UDim2.fromOffset(pw, 0) }, 0.13, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, function()
                if p and p.Parent then pcall(function() p:Destroy() end) end
            end)
        end
        windowObj._activePopup = nil
        windowObj._activePopupOwner = nil
        windowObj._closeActivePopup = nil
    end
end
Controls.OpenColorPicker = openFullColorPickerPopup

--============================================================
-- INLINE KEYBIND BOX (sleek compact badge matching reference [ F1 ])
--============================================================
local function attachInlineKeybind(ctx, parentRow, bindId, defaultKey, rightOffset, onTriggered, onBindChanged)
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local km    = ctx.KeybindManager
    local T     = theme.Tokens

    local btn = ui.Create("TextButton", {
        Name = "InlineKeybind",
        Size = UDim2.fromOffset(48, 24),
        Position = UDim2.new(1, -(rightOffset + 48), 0.5, -12),
        BackgroundColor3 = T.InputBg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextMuted,
        Text = "NONE",
        AutoButtonColor = false,
        ZIndex = 12,
    }, parentRow)
    ui.Corner(btn, 6)
    local bStroke = ui.Stroke(btn, T.BorderSubtle, 1, 0)

    local kbObj = {
        Value = tostring(defaultKey or "NONE"),
        CurrentKeybind = tostring(defaultKey or "NONE"),
        Callback = onTriggered,
    }
    local isListening = false

    local function paint(animated)
        isListening = false
        local isEmpty = (kbObj.Value == "" or kbObj.Value == "NONE")
        btn.Text = isEmpty and "NONE" or (km.FormatKey and km.FormatKey(kbObj.Value) or tostring(kbObj.Value))
        local tgtTxtCol = isEmpty and T.TextMuted or T.TextPrimary
        local tgtStkCol = isEmpty and T.BorderSubtle or T.Accent
        local tgtStkTr  = isEmpty and 0 or 0.35
        if animated ~= false then
            anim.Tween(btn, { TextColor3 = tgtTxtCol, BackgroundColor3 = T.InputBg }, "Hover")
            anim.Tween(bStroke, { Color = tgtStkCol, Transparency = tgtStkTr }, "Hover")
        else
            btn.TextColor3 = tgtTxtCol
            btn.BackgroundColor3 = T.InputBg
            bStroke.Color = tgtStkCol
            bStroke.Transparency = tgtStkTr
        end
    end

    km:Register(bindId, kbObj.Value, onTriggered, function(newKey)
        kbObj.Value = newKey
        kbObj.CurrentKeybind = newKey
        paint(true)
        if onBindChanged then pcall(onBindChanged, newKey) end
    end)

    function kbObj:Set(v, silent)
        local resolved = km:Reassign(bindId, v, silent)
        kbObj.Value = resolved
        kbObj.CurrentKeybind = resolved
        paint(not silent)
    end

    btn.MouseEnter:Connect(function()
        if isListening then return end
        local isEmpty = (kbObj.Value == "" or kbObj.Value == "NONE")
        anim.Tween(btn, { BackgroundColor3 = T.SurfaceElevated, TextColor3 = T.TextPrimary }, "Hover")
        anim.Tween(bStroke, { Color = isEmpty and (T.BorderStrong or T.BorderSubtle) or T.AccentBright, Transparency = isEmpty and 0 or 0.15 }, "Hover")
    end)
    btn.MouseLeave:Connect(function()
        if isListening then return end
        local isEmpty = (kbObj.Value == "" or kbObj.Value == "NONE")
        anim.Tween(btn, { BackgroundColor3 = T.InputBg, TextColor3 = isEmpty and T.TextMuted or T.TextPrimary }, "Hover")
        anim.Tween(bStroke, { Color = isEmpty and T.BorderSubtle or T.Accent, Transparency = isEmpty and 0 or 0.35 }, "Hover")
    end)
    btn.MouseButton1Down:Connect(function()
        anim.Tween(btn, { Size = UDim2.fromOffset(44, 22), Position = UDim2.new(1, -(rightOffset + 46), 0.5, -11) }, "Press")
    end)
    btn.MouseButton1Up:Connect(function()
        anim.Tween(btn, { Size = UDim2.fromOffset(48, 24), Position = UDim2.new(1, -(rightOffset + 48), 0.5, -12) }, 0.14, Enum.EasingStyle.Back)
    end)

    btn.MouseButton1Click:Connect(function()
        if isListening then
            km:CancelCapture(bindId)
            kbObj:Set("NONE")
            return
        end
        isListening = true
        btn.Text = "..."
        anim.Tween(btn, { BackgroundColor3 = T.AccentDark, TextColor3 = T.AccentBright }, "Press")
        anim.Tween(bStroke, { Color = T.AccentBright, Transparency = 0.08 }, "Press")
        km:BeginCapture(bindId, function(capturedKey)
            kbObj:Set(capturedKey, false)
        end, function() paint(true) end)
    end)

    theme:OnChange(function()
        if not isListening then paint(false) end
    end)

    paint(false)
    return kbObj
end

--============================================================
-- TOGGLE (Sleek Obsidian row + hairline divider + Blood-Red pill + inline [KEY])
--============================================================
function Controls.Toggle(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Toggle")
    local descStr  = opts.Description or opts.Desc
    local val      = (opts.Default == true) or (opts.CurrentValue == true) or (opts.Value == true)
    local hasDesc  = type(descStr) == "string" and #descStr > 0
    local rowH     = hasDesc and 52 or 40

    local row = ui.Create("TextButton", {
        Name = "Toggle_" .. titleStr,
        Size = UDim2.new(1, 0, 0, rowH),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 6)
    addBottomDivider(ui, row)

    local rightUsed = 6
    local obj = { Value = val }

    -- Inline Keybind box (far right)
    if opts.Keybind ~= false and (opts.Keybind ~= nil or opts.WithKeybind) then
        local bindId = opts.KeybindId or titleStr
        local kbObj = attachInlineKeybind(ctx, row, bindId, opts.Keybind or "NONE", rightUsed, function(key)
            if opts.KeybindCallback then
                opts.KeybindCallback(key, obj)
            else
                obj:Set(not val)
            end
        end, opts.OnBindChanged)
        obj.Keybind = kbObj
        rightUsed = rightUsed + 56
    end

    -- Glowing Blood-Red Pill Switch
    local pillW, pillH = 40, 21
    local pill = ui.Create("Frame", {
        Size = UDim2.fromOffset(pillW, pillH),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(1, -(rightUsed + pillW), 0.5, 0),
        BackgroundColor3 = val and T.Accent or T.TrackOff,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 11)
    local pillStroke = ui.Stroke(pill, val and T.AccentBright or (T.BorderStrong or T.BorderSubtle), 1, val and 0.25 or 0)

    local knob = ui.Create("Frame", {
        Size = UDim2.fromOffset(15, 15),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = val and UDim2.new(0, 29, 0.5, 0) or UDim2.new(0, 10, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
    }, pill)
    ui.Corner(knob, 8)
    rightUsed = rightUsed + pillW + 10

    -- Optional inline Color Swatch
    if opts.Color ~= nil then
        local curCol = opts.Color
        local defCol = opts.Color
        local swatch = ui.Create("TextButton", {
            Size = UDim2.fromOffset(20, 18),
            Position = UDim2.new(1, -(rightUsed + 20), 0.5, -9),
            BackgroundColor3 = curCol,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 12,
        }, row)
        ui.Corner(swatch, 5)
        ui.Stroke(swatch, T.TextPrimary, 1, 0.55)

        local cpObj = { Value = curCol }
        function cpObj:Set(col, silent)
            curCol = col; cpObj.Value = col
            anim.Tween(swatch, { BackgroundColor3 = col }, silent and 0 or "Hover")
            if not silent and opts.ColorCallback then task.spawn(opts.ColorCallback, col) end
        end
        swatch.MouseEnter:Connect(function()
            anim.Tween(swatch, { Size = UDim2.fromOffset(22, 20), Position = UDim2.new(1, -(rightUsed - 28 + 21), 0.5, -10) }, "Hover", Enum.EasingStyle.Back)
        end)
        swatch.MouseLeave:Connect(function()
            anim.Tween(swatch, { Size = UDim2.fromOffset(20, 18), Position = UDim2.new(1, -(rightUsed - 28 + 20), 0.5, -9) }, "Hover")
        end)
        swatch.MouseButton1Click:Connect(function()
            openFullColorPickerPopup(ctx, windowObj, swatch, curCol, defCol, function(c) cpObj:Set(c, false) end)
        end)
        obj.ColorPicker = cpObj
        rightUsed = rightUsed + 28
    end

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -(rightUsed + 14), 0, 18),
        Position = UDim2.new(0, 10, 0, hasDesc and 7 or 11),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -(rightUsed + 14), 0, 15),
            Position = UDim2.new(0, 10, 0, 27),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = T.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = descStr,
        }, row)
    end

    local renderGen = 0
    local function renderState(animated)
        renderGen = renderGen + 1
        local myGen = renderGen
        local dur = animated and "Toggle" or 0
        anim.Tween(pill, { BackgroundColor3 = val and T.Accent or T.TrackOff }, dur)
        anim.Tween(knob, { Position = val and UDim2.new(0, 29, 0.5, 0) or UDim2.new(0, 10, 0.5, 0) }, dur, Enum.EasingStyle.Back)
        anim.Tween(pillStroke, {
            Color = val and T.AccentBright or (T.BorderStrong or T.BorderSubtle),
            Transparency = val and 0.25 or 0,
        }, dur)
        if animated and anim.Enabled ~= false then
            anim.Tween(knob, { Size = UDim2.fromOffset(18, 13) }, 0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
                if myGen == renderGen and knob.Parent then
                    anim.Tween(knob, { Size = UDim2.fromOffset(15, 15) }, 0.14, Enum.EasingStyle.Back)
                end
            end)
        else
            knob.Size = UDim2.fromOffset(15, 15)
        end
    end

    function obj:Set(v, silent)
        val = (v == true)
        obj.Value = val
        renderState(not silent)
        if not silent and opts.Callback then task.spawn(opts.Callback, val) end
    end

    theme:OnChange(function() renderState(false) end)

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.45 }, "Hover")
        anim.Tween(pillStroke, { Transparency = val and 0.1 or 0 }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
        anim.Tween(pillStroke, { Transparency = val and 0.25 or 0 }, "Hover")
        if knob.Size ~= UDim2.fromOffset(15, 15) then
            anim.Tween(knob, { Size = UDim2.fromOffset(15, 15) }, "Hover")
        end
    end)
    row.MouseButton1Down:Connect(function()
        anim.Tween(knob, { Size = UDim2.fromOffset(17, 14) }, "Press")
    end)
    row.MouseButton1Click:Connect(function() obj:Set(not val) end)

    renderState(false)
    return obj
end

--============================================================
-- CHECKBOX
--============================================================
function Controls.Checkbox(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local rawName  = tostring(opts.Name or opts.Title or "Checkbox")
    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Checkbox")
    local descStr  = opts.Description or opts.Desc
    local hasDesc  = (type(descStr) == "string" and descStr ~= "")
    local val      = (opts.Default == true) or (opts.CurrentValue == true)
    local rowH     = hasDesc and 50 or 38

    local row = ui.Create("TextButton", {
        Name = "Checkbox_" .. rawName,
        Size = UDim2.new(1, 0, 0, rowH),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr .. " " .. rawName .. (hasDesc and (" " .. tostring(descStr)) or ""))
    ui.Corner(row, 6)
    addBottomDivider(ui, row)

    local box = ui.Create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 16.5, 0.5, 0),
        BackgroundColor3 = val and T.Accent or T.InputBg,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(box, 5)
    local boxStroke = ui.Stroke(box, val and T.AccentBright or (T.BorderStrong or T.BorderSubtle), 1, val and 0.25 or 0.1)

    local mark = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        TextTransparency = val and 0 or 1,
        Text = "✓",
    }, box)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 18),
        Position = UDim2.new(0, 34, 0, hasDesc and 6 or math.floor((rowH - 18) * 0.5)),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -40, 0, 15),
            Position = UDim2.new(0, 34, 0, 26),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = T.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(descStr),
        }, row)
    end

    local obj = { Value = val, Row = row }
    local cbGen = 0
    local function paint(animated)
        cbGen = cbGen + 1
        local myGen = cbGen
        local dur = animated and "Toggle" or 0
        anim.Tween(box, { BackgroundColor3 = val and T.Accent or T.InputBg }, dur)
        anim.Tween(mark, { TextTransparency = val and 0 or 1 }, animated and 0.14 or 0)
        anim.Tween(boxStroke, {
            Color = val and T.AccentBright or (T.BorderStrong or T.BorderSubtle),
            Transparency = val and 0.25 or 0.1,
        }, dur)
        if animated and anim.Enabled ~= false then
            anim.Tween(box, { Size = val and UDim2.fromOffset(19, 19) or UDim2.fromOffset(15, 15) }, 0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
                if myGen == cbGen and box.Parent then
                    anim.Tween(box, { Size = UDim2.fromOffset(17, 17) }, 0.14, Enum.EasingStyle.Back)
                end
            end)
        else
            box.Size = UDim2.fromOffset(17, 17)
        end
    end

    function obj:Set(v, silent)
        val = (v == true); obj.Value = val; paint(not silent)
        if not silent and opts.Callback then task.spawn(opts.Callback, val) end
    end

    theme:OnChange(function() paint(false) end)
    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.45 }, "Hover")
        if not val then anim.Tween(boxStroke, { Color = T.Accent, Transparency = 0.45 }, "Hover") end
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
        anim.Tween(boxStroke, { Color = val and T.AccentBright or (T.BorderStrong or T.BorderSubtle), Transparency = val and 0.25 or 0.1 }, "Hover")
        if box.Size ~= UDim2.fromOffset(17, 17) then
            anim.Tween(box, { Size = UDim2.fromOffset(17, 17) }, "Hover")
        end
    end)
    row.MouseButton1Down:Connect(function()
        anim.Tween(box, { Size = UDim2.fromOffset(15, 15) }, "Press")
    end)
    row.MouseButton1Click:Connect(function() obj:Set(not val) end)
    return obj
end

--============================================================
-- SLIDER (Slim Blood-Red Track + Glowing White Thumb + Readout)
--============================================================
function Controls.Slider(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Slider")
    local vtbl     = type(opts.Value) == "table" and opts.Value or {}
    local mn       = tonumber(opts.Min or vtbl.Min) or 0
    local mx       = tonumber(opts.Max or vtbl.Max) or 100
    local step     = tonumber(opts.Step or opts.Increment) or 1
    if step <= 0 then step = 1 end
    local suffix   = tostring(opts.Suffix or "")
    local cur      = tonumber(opts.Default or vtbl.Default) or mn

    local row = ui.Create("Frame", {
        Name = "Slider_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -130, 0, 18),
        Position = UDim2.new(0, 8, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local valLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(66, 18),
        Position = UDim2.new(1, -122, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "",
    }, row)

    local function makeStepBtn(txt, offX)
        local b = ui.Create("TextButton", {
            Size = UDim2.fromOffset(20, 18),
            Position = UDim2.new(1, offX, 0, 6),
            BackgroundColor3 = T.SurfaceElevated,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = T.TextSecondary,
            Text = txt,
            AutoButtonColor = false,
        }, row)
        ui.Corner(b, 5)
        local sbStroke = ui.Stroke(b, T.BorderSubtle, 1, 0)
        b.MouseEnter:Connect(function()
            anim.Tween(b, { BackgroundColor3 = T.SurfaceHover, TextColor3 = T.TextPrimary }, "Hover")
            anim.Tween(sbStroke, { Color = T.BorderStrong or T.BorderSubtle }, "Hover")
        end)
        b.MouseLeave:Connect(function()
            anim.Tween(b, { BackgroundColor3 = T.SurfaceElevated, TextColor3 = T.TextSecondary, Size = UDim2.fromOffset(20, 18), Position = UDim2.new(1, offX, 0, 6) }, "Hover")
            anim.Tween(sbStroke, { Color = T.BorderSubtle }, "Hover")
        end)
        b.MouseButton1Down:Connect(function()
            anim.Tween(b, { Size = UDim2.fromOffset(18, 16), Position = UDim2.new(1, offX + 1, 0, 7), BackgroundColor3 = T.AccentDark }, "Press")
        end)
        b.MouseButton1Up:Connect(function()
            anim.Tween(b, { Size = UDim2.fromOffset(20, 18), Position = UDim2.new(1, offX, 0, 6), BackgroundColor3 = T.SurfaceHover }, 0.14, Enum.EasingStyle.Back)
        end)
        return b
    end
    local minusBtn = makeStepBtn("-", -48)
    local plusBtn  = makeStepBtn("+", -24)

    local trackHit = ui.Create("TextButton", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.new(0, 8, 0, 26),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)

    local track = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0.5, -2),
        BackgroundColor3 = T.TrackOff,
        BorderSizePixel = 0,
    }, trackHit)
    ui.Corner(track, 3)

    local fill = ui.Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
    }, track)
    ui.Corner(fill, 3)
    theme:Bind(fill, "BackgroundColor3", "AccentBright")

    local thumb = ui.Create("Frame", {
        Size = UDim2.fromOffset(13, 13),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
    }, track)
    ui.Corner(thumb, 8)
    local thumbStroke = ui.Stroke(thumb, T.Accent, 1.5, 0.15)
    theme:Bind(thumbStroke, "Color", "Accent")

    local function fmt(v)
        if step < 1 then return string.format("%.2f%s", v, suffix) end
        return tostring(math.floor(v + 0.5)) .. suffix
    end

    local obj = { Value = cur }
    function obj:Set(v, silent)
        v = tonumber(v) or mn
        v = math.clamp(math.floor((v - mn) / step + 0.5) * step + mn, mn, mx)
        if obj._initSet and math.abs(v - cur) < 1e-6 then return end
        obj._initSet = true
        cur = v; obj.Value = cur
        local pct = mx == mn and 0 or math.clamp((cur - mn) / (mx - mn), 0, 1)
        anim.Tween(fill, { Size = UDim2.new(pct, 0, 1, 0) }, silent and 0 or "Slider", Enum.EasingStyle.Quad)
        anim.Tween(thumb, { Position = UDim2.new(pct, 0, 0.5, 0) }, silent and 0 or "Slider", Enum.EasingStyle.Quad)
        valLbl.Text = fmt(cur)
        if not silent and opts.Callback then task.spawn(opts.Callback, cur) end
    end

    local function setFromX(px)
        local w = math.max(track.AbsoluteSize.X, 1)
        local pct = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
        obj:Set(mn + pct * (mx - mn))
    end

    local draggingSlider = false
    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.55 }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        if not draggingSlider then anim.Tween(row, { BackgroundTransparency = 1 }, "Hover") end
    end)
    trackHit.MouseEnter:Connect(function()
        anim.Tween(thumb, { Size = UDim2.fromOffset(16, 16) }, "Hover", Enum.EasingStyle.Back)
        anim.Tween(track, { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3) }, "Hover")
        anim.Tween(thumbStroke, { Transparency = 0 }, "Hover")
        anim.Tween(valLbl, { TextColor3 = T.AccentBright }, "Hover")
    end)
    trackHit.MouseLeave:Connect(function()
        if draggingSlider then return end
        anim.Tween(thumb, { Size = UDim2.fromOffset(13, 13) }, "Hover")
        anim.Tween(track, { Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2) }, "Hover")
        anim.Tween(thumbStroke, { Transparency = 0.15 }, "Hover")
        anim.Tween(valLbl, { TextColor3 = T.TextPrimary }, "Hover")
    end)
    trackHit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            anim.Tween(thumb, { Size = UDim2.fromOffset(18, 18) }, "Press", Enum.EasingStyle.Back)
            anim.Tween(track, { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.new(0, 0, 0.5, -3) }, "Press")
            anim.Tween(valLbl, { TextColor3 = T.AccentBright }, "Press")
            setFromX(input.Position.X)
            inp:BeginDrag(function(m) setFromX(m.Position.X) end, function()
                draggingSlider = false
                anim.Tween(thumb, { Size = UDim2.fromOffset(13, 13) }, "Hover")
                anim.Tween(track, { Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 0.5, -2) }, "Hover")
                anim.Tween(thumbStroke, { Transparency = 0.15 }, "Hover")
                anim.Tween(valLbl, { TextColor3 = T.TextPrimary }, "Hover")
                anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
            end)
        end
    end)

    minusBtn.MouseButton1Click:Connect(function() obj:Set(cur - step) end)
    plusBtn.MouseButton1Click:Connect(function() obj:Set(cur + step) end)

    obj:Set(cur, true)
    return obj
end

--============================================================
-- DROPDOWN (scrollable popup, optional search when >6 items)
--============================================================
function Controls.Dropdown(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Dropdown")
    local values   = opts.Options or opts.Values or {}
    local selected = opts.Default or opts.Value
    if type(selected) == "table" then selected = selected[1] end
    selected = selected or values[1] or "None"

    local row = ui.Create("TextButton", {
        Name = "Dropdown_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 6)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(0.46, -8, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local pill = ui.Create("Frame", {
        Size = UDim2.new(0.52, -8, 0, 26),
        Position = UDim2.new(0.48, 2, 0.5, -13),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 6)
    local pillStroke = ui.Stroke(pill, T.BorderSubtle, 1, 0)

    local valLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(selected),
    }, pill)

    local chevBox = ui.Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        BackgroundTransparency = 1,
    }, pill)
    local chevL1 = ui.Create("Frame", {
        Size = UDim2.fromOffset(6, 1.8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(6, 8),
        BackgroundColor3 = T.TextSecondary,
        BorderSizePixel = 0,
        Rotation = 42,
    }, chevBox)
    ui.Corner(chevL1, 1)
    local chevL2 = ui.Create("Frame", {
        Size = UDim2.fromOffset(6, 1.8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(10, 8),
        BackgroundColor3 = T.TextSecondary,
        BorderSizePixel = 0,
        Rotation = -42,
    }, chevBox)
    ui.Corner(chevL2, 1)

    local obj = { Value = selected }
    function obj:Set(v, silent)
        local sv = type(v) == "table" and v[1] or v
        if sv == nil then return end
        selected = tostring(sv); obj.Value = selected; valLbl.Text = selected
        if not silent and opts.Callback then task.spawn(opts.Callback, selected) end
    end
    function obj:SetOptions(newOpts)
        if type(newOpts) ~= "table" then return end
        values = newOpts
        if windowObj._activePopup and windowObj._activePopupOwner == row and windowObj._closeActivePopup then
            windowObj:_closeActivePopup()
        end
        if not table.find(values, selected) and #values > 0 then
            selected = tostring(values[1])
            obj.Value = selected
            valLbl.Text = selected
        end
    end

    local function openPopup()
        if windowObj._activePopup and windowObj._activePopupOwner == row then
            windowObj:_closeActivePopup()
            return
        end
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

        local win  = windowObj.Frame
        local sc   = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1
        local abs  = (row.AbsolutePosition - win.AbsolutePosition) / sc
        local rowW = row.AbsoluteSize.X / sc
        local rowH = row.AbsoluteSize.Y / sc
        local winH = win.AbsoluteSize.Y / sc

        local showSearch = (#values > 6)
        local searchH = showSearch and 32 or 0
        local listH   = math.min(#values * 28 + 8, 176)
        local totalH  = listH + searchH + 6
        local pw      = math.max(190, math.floor(rowW * 0.58))
        local px      = abs.X + rowW - pw
        local py      = abs.Y + rowH + 4
        if py + totalH > winH - 10 then py = math.max(10, abs.Y - totalH - 4) end

        local popup = ui.Create("Frame", {
            Name = "ObsidianDropdownPopup",
            Size = UDim2.fromOffset(pw, 0),
            Position = UDim2.fromOffset(px, py),
            BackgroundColor3 = T.Surface,
            BorderSizePixel = 0,
            ZIndex = 140,
            ClipsDescendants = true,
        }, win)
        ui.Corner(popup, 8)
        ui.Stroke(popup, T.BorderStrong or Color3.fromRGB(56, 56, 64), 1, 0)

        local searchBox = nil
        if showSearch then
            searchBox = ui.Create("TextBox", {
                Size = UDim2.new(1, -12, 0, 24),
                Position = UDim2.fromOffset(6, 6),
                BackgroundColor3 = T.SurfaceElevated,
                BorderSizePixel = 0,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = T.TextPrimary,
                PlaceholderText = "Filter options...",
                PlaceholderColor3 = T.TextMuted,
                Text = "",
                ClearTextOnFocus = false,
                ZIndex = 142,
            }, popup)
            ui.Corner(searchBox, 5)
            ui.Padding(searchBox, 0, 0, 8, 8)
        end

        local scroll = ui.Create("ScrollingFrame", {
            Size = UDim2.new(1, -8, 1, -(searchH + 8)),
            Position = UDim2.fromOffset(4, searchH + 4),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 141,
        }, popup)
        ui.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

        local optBtns = {}
        for _, optVal in ipairs(values) do
            local sVal = tostring(optVal)
            local isSel = (sVal == tostring(selected))
            local b = ui.Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 26),
                BackgroundColor3 = isSel and T.AccentDark or T.Surface,
                BorderSizePixel = 0,
                Font = isSel and Enum.Font.GothamSemibold or Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = isSel and T.TextPrimary or T.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "  " .. sVal,
                AutoButtonColor = false,
                ZIndex = 142,
            }, scroll)
            ui.Corner(b, 5)
            b.MouseEnter:Connect(function()
                if sVal ~= tostring(selected) then anim.Tween(b, { BackgroundColor3 = T.SurfaceHover, TextColor3 = T.TextPrimary }, "Hover") end
            end)
            b.MouseLeave:Connect(function()
                if sVal ~= tostring(selected) then anim.Tween(b, { BackgroundColor3 = T.Surface, TextColor3 = T.TextSecondary }, "Hover") end
            end)
            b.MouseButton1Down:Connect(function()
                anim.Tween(b, { BackgroundColor3 = T.AccentDark, TextColor3 = T.TextPrimary }, "Press")
            end)
            b.MouseButton1Click:Connect(function()
                obj:Set(sVal)
                if windowObj._closeActivePopup then windowObj:_closeActivePopup() end
            end)
            table.insert(optBtns, { btn = b, key = sVal:lower() })
        end

        if searchBox then
            searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                local q = searchBox.Text:lower()
                for _, item in ipairs(optBtns) do
                    item.btn.Visible = (q == "" or item.key:find(q, 1, true) ~= nil)
                end
            end)
        end

        anim.Tween(chevBox, { Rotation = 180 }, "Dropdown")
        anim.Tween(chevL1, { BackgroundColor3 = T.AccentBright }, "Hover")
        anim.Tween(chevL2, { BackgroundColor3 = T.AccentBright }, "Hover")
        anim.Tween(pillStroke, { Color = T.Accent, Transparency = 0.25 }, "Hover")
        anim.Tween(popup, { Size = UDim2.fromOffset(pw, totalH) }, "Dropdown")

        local unbindOutside = bindPopupOutsideDismiss(windowObj, popup, row)
        windowObj._activePopup = popup
        windowObj._activePopupOwner = row
        windowObj._closeActivePopup = function()
            if unbindOutside then unbindOutside(); unbindOutside = nil end
            anim.Tween(chevBox, { Rotation = 0 }, "Dropdown")
            anim.Tween(chevL1, { BackgroundColor3 = T.TextSecondary }, "Hover")
            anim.Tween(chevL2, { BackgroundColor3 = T.TextSecondary }, "Hover")
            anim.Tween(pillStroke, { Color = T.BorderSubtle, Transparency = 0 }, "Hover")
            local p = popup
            popup = nil
            if p and p.Parent then
                anim.Tween(p, { Size = UDim2.fromOffset(pw, 0) }, 0.13, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, function()
                    if p and p.Parent then pcall(function() p:Destroy() end) end
                end)
            end
            windowObj._activePopup = nil
            windowObj._activePopupOwner = nil
            windowObj._closeActivePopup = nil
        end
    end

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.45 }, "Hover")
        anim.Tween(pill, { BackgroundColor3 = T.SurfaceHover }, "Hover")
        anim.Tween(pillStroke, { Color = T.BorderStrong or T.BorderSubtle }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
        anim.Tween(pill, { BackgroundColor3 = T.SurfaceElevated }, "Hover")
        anim.Tween(pillStroke, { Color = (windowObj._activePopupOwner == row) and T.Accent or T.BorderSubtle }, "Hover")
    end)
    row.MouseButton1Click:Connect(openPopup)
    return obj
end

--============================================================
-- MULTI-DROPDOWN
--============================================================
function Controls.MultiDropdown(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Multi Select")
    local values   = opts.Options or opts.Values or {}
    local selected = {}
    if type(opts.Default) == "table" then
        for _, v in ipairs(opts.Default) do selected[tostring(v)] = true end
    end

    local row = ui.Create("TextButton", {
        Name = "MultiDropdown_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 6)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(0.45, -8, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local pill = ui.Create("Frame", {
        Size = UDim2.new(0.53, -8, 0, 26),
        Position = UDim2.new(0.47, 2, 0.5, -13),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 6)
    local mdPillStroke = ui.Stroke(pill, T.BorderSubtle, 1, 0)

    local summaryLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "None",
    }, pill)

    local mdChevBox = ui.Create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        BackgroundTransparency = 1,
    }, pill)
    local mdChevL1 = ui.Create("Frame", {
        Size = UDim2.fromOffset(6, 1.8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(6, 8),
        BackgroundColor3 = T.TextSecondary,
        BorderSizePixel = 0,
        Rotation = 42,
    }, mdChevBox)
    ui.Corner(mdChevL1, 1)
    local mdChevL2 = ui.Create("Frame", {
        Size = UDim2.fromOffset(6, 1.8),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(10, 8),
        BackgroundColor3 = T.TextSecondary,
        BorderSizePixel = 0,
        Rotation = -42,
    }, mdChevBox)
    ui.Corner(mdChevL2, 1)

    local function getSelectedList()
        local out = {}
        for _, v in ipairs(values) do
            if selected[tostring(v)] then table.insert(out, tostring(v)) end
        end
        return out
    end

    local function updateSummary()
        local list = getSelectedList()
        summaryLbl.Text = #list == 0 and "None" or table.concat(list, ", ")
        summaryLbl.TextColor3 = #list == 0 and T.TextMuted or T.TextPrimary
    end
    updateSummary()

    local obj = { Value = getSelectedList() }
    function obj:Set(list, silent)
        table.clear(selected)
        if type(list) == "table" then
            for _, v in ipairs(list) do selected[tostring(v)] = true end
        end
        obj.Value = getSelectedList()
        updateSummary()
        if not silent and opts.Callback then task.spawn(opts.Callback, obj.Value) end
    end

    row.MouseButton1Click:Connect(function()
        if windowObj._activePopup and windowObj._activePopupOwner == row then
            windowObj:_closeActivePopup(); return
        end
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

        local win  = windowObj.Frame
        local sc   = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1
        local abs  = (row.AbsolutePosition - win.AbsolutePosition) / sc
        local rowW = row.AbsoluteSize.X / sc
        local rowH = row.AbsoluteSize.Y / sc
        local winH = win.AbsoluteSize.Y / sc

        local pw = math.max(210, math.floor(rowW * 0.6))
        local ph = math.min(#values * 28 + 68, 224)
        local px = abs.X + rowW - pw
        local py = abs.Y + rowH + 4
        if py + ph > winH - 10 then py = math.max(10, abs.Y - ph - 4) end

        local popup = ui.Create("Frame", {
            Name = "ObsidianMultiDropdownPopup",
            Size = UDim2.fromOffset(pw, 0),
            Position = UDim2.fromOffset(px, py),
            BackgroundColor3 = T.Surface,
            BorderSizePixel = 0,
            ZIndex = 140,
            ClipsDescendants = true,
        }, win)
        ui.Corner(popup, 8)
        ui.Stroke(popup, T.BorderStrong or Color3.fromRGB(56, 56, 64), 1, 0)

        local searchBox = ui.Create("TextBox", {
            Size = UDim2.new(1, -68, 0, 24),
            Position = UDim2.fromOffset(6, 6),
            BackgroundColor3 = T.SurfaceElevated,
            BorderSizePixel = 0,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = T.TextPrimary,
            PlaceholderText = "Search...",
            PlaceholderColor3 = T.TextMuted,
            Text = "",
            ClearTextOnFocus = false,
            ZIndex = 142,
        }, popup)
        ui.Corner(searchBox, 5)
        ui.Padding(searchBox, 0, 0, 8, 8)

        local clearBtn = ui.Create("TextButton", {
            Size = UDim2.fromOffset(52, 24),
            Position = UDim2.new(1, -58, 0, 6),
            BackgroundColor3 = T.AccentDark,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = T.TextPrimary,
            Text = "Clear",
            AutoButtonColor = false,
            ZIndex = 142,
        }, popup)
        ui.Corner(clearBtn, 5)

        local scroll = ui.Create("ScrollingFrame", {
            Size = UDim2.new(1, -8, 1, -40),
            Position = UDim2.fromOffset(4, 36),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 141,
        }, popup)
        ui.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

        local items = {}
        local function paintBtn(btn, key, animate)
            local on = selected[key] == true
            btn.Text = (on and "  ✓ " or "    ") .. key
            if animate then
                anim.Tween(btn, { BackgroundColor3 = on and T.AccentDark or T.Surface, TextColor3 = on and T.TextPrimary or T.TextSecondary }, "Hover")
            else
                btn.BackgroundColor3 = on and T.AccentDark or T.Surface
                btn.TextColor3 = on and T.TextPrimary or T.TextSecondary
            end
        end

        for _, optVal in ipairs(values) do
            local key = tostring(optVal)
            local b = ui.Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 26),
                BackgroundColor3 = T.Surface,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 142,
            }, scroll)
            ui.Corner(b, 5)
            paintBtn(b, key, false)
            b.MouseEnter:Connect(function()
                if not selected[key] then anim.Tween(b, { BackgroundColor3 = T.SurfaceHover, TextColor3 = T.TextPrimary }, "Hover") end
            end)
            b.MouseLeave:Connect(function()
                if not selected[key] then anim.Tween(b, { BackgroundColor3 = T.Surface, TextColor3 = T.TextSecondary }, "Hover") end
            end)
            b.MouseButton1Click:Connect(function()
                selected[key] = not selected[key]
                paintBtn(b, key, true)
                obj.Value = getSelectedList()
                updateSummary()
                if opts.Callback then task.spawn(opts.Callback, obj.Value) end
            end)
            table.insert(items, { btn = b, key = key, lower = key:lower() })
        end

        clearBtn.MouseEnter:Connect(function() anim.Tween(clearBtn, { BackgroundColor3 = T.Accent }, "Hover") end)
        clearBtn.MouseLeave:Connect(function() anim.Tween(clearBtn, { BackgroundColor3 = T.AccentDark }, "Hover") end)
        clearBtn.MouseButton1Click:Connect(function()
            table.clear(selected)
            for _, it in ipairs(items) do paintBtn(it.btn, it.key, true) end
            obj.Value = {}
            updateSummary()
            if opts.Callback then task.spawn(opts.Callback, obj.Value) end
        end)

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local q = searchBox.Text:lower()
            for _, it in ipairs(items) do
                it.btn.Visible = (q == "" or it.lower:find(q, 1, true) ~= nil)
            end
        end)

        anim.Tween(mdChevBox, { Rotation = 180 }, "Dropdown")
        anim.Tween(mdChevL1, { BackgroundColor3 = T.AccentBright }, "Hover")
        anim.Tween(mdChevL2, { BackgroundColor3 = T.AccentBright }, "Hover")
        anim.Tween(mdPillStroke, { Color = T.Accent, Transparency = 0.25 }, "Hover")
        anim.Tween(popup, { Size = UDim2.fromOffset(pw, ph) }, "Dropdown")
        local unbindOutside = bindPopupOutsideDismiss(windowObj, popup, row)
        windowObj._activePopup = popup
        windowObj._activePopupOwner = row
        windowObj._closeActivePopup = function()
            if unbindOutside then unbindOutside(); unbindOutside = nil end
            anim.Tween(mdChevBox, { Rotation = 0 }, "Dropdown")
            anim.Tween(mdChevL1, { BackgroundColor3 = T.TextSecondary }, "Hover")
            anim.Tween(mdChevL2, { BackgroundColor3 = T.TextSecondary }, "Hover")
            anim.Tween(mdPillStroke, { Color = T.BorderSubtle, Transparency = 0 }, "Hover")
            local p = popup
            popup = nil
            if p and p.Parent then
                anim.Tween(p, { Size = UDim2.fromOffset(pw, 0) }, 0.13, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, function()
                    if p and p.Parent then pcall(function() p:Destroy() end) end
                end)
            end
            windowObj._activePopup = nil
            windowObj._activePopupOwner = nil
            windowObj._closeActivePopup = nil
        end
    end)

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.45 }, "Hover")
        anim.Tween(pill, { BackgroundColor3 = T.SurfaceHover }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
        anim.Tween(pill, { BackgroundColor3 = T.SurfaceElevated }, "Hover")
    end)

    return obj
end

--============================================================
-- STANDALONE COLOR PICKER ROW
--============================================================
function Controls.ColorPicker(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Color")
    local current  = opts.Default or opts.Color or T.Accent
    local default  = current

    local row = ui.Create("TextButton", {
        Name = "ColorPicker_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 6)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    local hexLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(62, 18),
        Position = UDim2.new(1, -104, 0.5, -9),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 12,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = colorToHex(current),
    }, row)

    local swatch = ui.Create("Frame", {
        Size = UDim2.fromOffset(24, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = current,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(swatch, 5)
    local swColStroke = ui.Stroke(swatch, T.TextPrimary, 1, 0.55)

    local obj = { Value = current }
    function obj:Set(col, silent)
        current = col; obj.Value = col
        anim.Tween(swatch, { BackgroundColor3 = col }, silent and 0 or "Hover")
        hexLbl.Text = colorToHex(col)
        if not silent and opts.Callback then task.spawn(opts.Callback, col) end
    end

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 0.45 }, "Hover")
        anim.Tween(swatch, { Size = UDim2.fromOffset(27, 20), Position = UDim2.new(1, -35.5, 0.5, -10) }, "Hover", Enum.EasingStyle.Back)
        anim.Tween(swColStroke, { Transparency = 0.2 }, "Hover")
        anim.Tween(hexLbl, { TextColor3 = T.TextPrimary }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundTransparency = 1 }, "Hover")
        anim.Tween(swatch, { Size = UDim2.fromOffset(24, 18), Position = UDim2.new(1, -34, 0.5, -9) }, "Hover")
        anim.Tween(swColStroke, { Transparency = 0.55 }, "Hover")
        anim.Tween(hexLbl, { TextColor3 = T.TextSecondary }, "Hover")
    end)
    row.MouseButton1Click:Connect(function()
        openFullColorPickerPopup(ctx, windowObj, row, current, default, function(c) obj:Set(c, false) end)
    end)
    return obj
end

--============================================================
-- STANDALONE KEYBIND ROW
--============================================================
function Controls.Keybind(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Keybind")
    local row = ui.Create("Frame", {
        Name = "Keybind_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -76, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    return attachInlineKeybind(ctx, row, opts.Id or titleStr, opts.Value or opts.Default or "NONE", 6, opts.Callback, opts.OnBindChanged)
end

--============================================================
-- BUTTON
--============================================================
function Controls.Button(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Button")
    local descStr  = opts.Description or opts.Desc
    local hasDesc  = type(descStr) == "string" and #descStr > 0
    local isAccent = opts.Variant == "Accent" or opts.Accent == true

    local wrap = ui.Create("Frame", {
        Name = "ButtonWrap_" .. titleStr,
        Size = UDim2.new(1, 0, 0, hasDesc and 54 or 40),
        BackgroundTransparency = 1,
    }, parent)
    wrap:SetAttribute("SearchKey", titleStr)

    local row = ui.Create("TextButton", {
        Name = "Button_" .. titleStr,
        Size = UDim2.new(1, 0, 1, -4),
        Position = UDim2.fromOffset(0, 2),
        BackgroundColor3 = isAccent and T.AccentDark or T.SurfaceElevated,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, wrap)
    ui.Corner(row, 6)
    local bStroke = ui.Stroke(row, isAccent and T.Accent or T.BorderSubtle, 1, isAccent and 0.35 or 0)

    local titleRightPad = opts.Keybind and -76 or -36
    ui.Create("TextLabel", {
        Size = UDim2.new(1, titleRightPad, 0, 18),
        Position = UDim2.new(0, 12, 0, hasDesc and 7 or 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, titleRightPad, 0, 15),
            Position = UDim2.new(0, 12, 0, 27),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = T.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = descStr,
        }, row)
    end

    local chev = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -24, 0.5, -9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = T.AccentBright,
        Text = "",
    }, row)
    theme:Bind(chev, "TextColor3", "AccentBright")

    local btnObj = { Instance = row }
    if opts.Keybind then
        local rightUsed = 12
        local kbObj = attachInlineKeybind(ctx, row, opts.KeybindId or titleStr, opts.Keybind, rightUsed, function(k)
            if opts.Callback then task.spawn(opts.Callback) end
        end, opts.OnBindChanged)
        btnObj.Keybind = kbObj
        chev.Visible = false
    end

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundColor3 = isAccent and T.Accent or T.SurfaceHover }, "Hover")
        anim.Tween(bStroke, { Color = isAccent and T.AccentBright or (T.BorderStrong or T.BorderSubtle), Transparency = 0 }, "Hover")
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundColor3 = isAccent and T.AccentDark or T.SurfaceElevated }, "Hover")
        anim.Tween(bStroke, { Color = isAccent and T.Accent or T.BorderSubtle, Transparency = isAccent and 0.35 or 0 }, "Hover")
    end)
    row.MouseButton1Down:Connect(function()
        anim.Tween(row, { Size = UDim2.new(1, -4, 1, -6), Position = UDim2.fromOffset(2, 3) }, "Press")
    end)
    row.MouseButton1Up:Connect(function()
        anim.Tween(row, { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.fromOffset(0, 2) }, 0.14, Enum.EasingStyle.Back)
    end)
    row.MouseButton1Click:Connect(function()
        if opts.Callback then task.spawn(opts.Callback) end
    end)
    return btnObj
end

--============================================================
-- INPUT
--============================================================
function Controls.Input(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui   = ctx.Backend.Instance
    local anim = ctx.Animation
    local T    = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Input")
    local row = ui.Create("Frame", {
        Name = "Input_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.new(0, 8, 0, 4),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    local box = ui.Create("TextBox", {
        Size = UDim2.new(1, -16, 0, 28),
        Position = UDim2.new(0, 8, 0, 22),
        BackgroundColor3 = T.InputBg,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        PlaceholderText = tostring(opts.Placeholder or "Enter value..."),
        PlaceholderColor3 = T.TextMuted,
        Text = tostring(opts.CurrentValue or opts.Default or ""),
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    ui.Corner(box, 6)
    ui.Padding(box, 0, 0, 8, 8)
    local bStroke = ui.Stroke(box, T.BorderSubtle, 1, 0)

    local isFocused = false
    box.MouseEnter:Connect(function()
        if not isFocused then anim.Tween(bStroke, { Color = T.BorderStrong or T.BorderSubtle }, "Hover") end
    end)
    box.MouseLeave:Connect(function()
        if not isFocused then anim.Tween(bStroke, { Color = T.BorderSubtle }, "Hover") end
    end)
    box.Focused:Connect(function()
        isFocused = true
        anim.Tween(bStroke, { Color = T.Accent, Transparency = 0.2 }, "Hover")
        anim.Tween(box, { BackgroundColor3 = T.Surface }, "Hover")
    end)
    box.FocusLost:Connect(function(enterPressed)
        isFocused = false
        anim.Tween(bStroke, { Color = T.BorderSubtle, Transparency = 0 }, "Hover")
        anim.Tween(box, { BackgroundColor3 = T.InputBg }, "Hover")
        if opts.Callback then task.spawn(opts.Callback, box.Text, enterPressed) end
    end)

    local obj = { TextBox = box }
    function obj:Set(v) box.Text = tostring(v or "") end
    function obj:Get() return box.Text end
    return obj
end

--============================================================
-- PARAGRAPH / INFO CARD
--============================================================
function Controls.Paragraph(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Information")
    local bodyStr  = tostring(opts.Content or opts.Desc or opts.Description or "")

    local card = ui.Create("Frame", {
        Name = "Paragraph_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, parent)
    card:SetAttribute("SearchKey", titleStr)
    ui.Corner(card, 6)
    ui.Stroke(card, T.BorderSubtle, 1, 0)
    ui.Padding(card, 10, 10, 10, 10)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, card)

    local titleLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
        LayoutOrder = 1,
    }, card)

    local bodyLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Text = bodyStr,
        LayoutOrder = 2,
    }, card)

    return {
        Instance = card,
        SetTitle = function(_, t) titleLbl.Text = tostring(t) end,
        SetContent = function(_, c) bodyLbl.Text = tostring(c) end,
    }
end

--============================================================
-- METRIC STRIP (3-column telemetry bar matching Match Information card)
--============================================================
function Controls.MetricStrip(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens
    local items = opts.Items or {}
    local count = math.max(#items, 1)

    local strip = ui.Create("Frame", {
        Name = "MetricStrip",
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, parent)
    ui.Corner(strip, 6)
    ui.Stroke(strip, T.BorderSubtle, 1, 0)

    local valLabels = {}
    for i, it in ipairs(items) do
        local cell = ui.Create("Frame", {
            Size = UDim2.new(1 / count, 0, 1, 0),
            Position = UDim2.new((i - 1) / count, 0, 0, 0),
            BackgroundTransparency = 1,
        }, strip)
        if i > 1 then
            ui.Create("Frame", {
                Size = UDim2.new(0, 1, 0, 32),
                Position = UDim2.new(0, 0, 0.5, -16),
                BackgroundColor3 = T.BorderSubtle,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
            }, cell)
        end
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 14),
            Position = UDim2.fromOffset(12, 10),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = T.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tostring(it.Label or ""),
        }, cell)
        local vLbl = ui.Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 22),
            Position = UDim2.fromOffset(12, 25),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextColor3 = it.Accent and T.AccentBright or T.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(it.Value or "--"),
        }, cell)
        valLabels[it.Key or i] = vLbl
    end

    return {
        Instance = strip,
        SetValue = function(_, key, val)
            if valLabels[key] then valLabels[key].Text = tostring(val) end
        end,
    }
end

--============================================================
-- KEYBINDS OVERVIEW WIDGET
--============================================================
function Controls.KeybindsOverview(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local km = ctx.KeybindManager
    local T  = ctx.ThemeManager.Tokens

    local box = ui.Create("Frame", {
        Name = "KeybindsOverview",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, parent)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, box)

    local chipGrid = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
    }, box)
    ui.Create("UIGridLayout", {
        CellSize = UDim2.new(0.5, -3, 0, 38),
        CellPadding = UDim2.fromOffset(6, 5),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, chipGrid)

    local function rebuild()
        for _, c in ipairs(chipGrid:GetChildren()) do
            if not c:IsA("UIGridLayout") then c:Destroy() end
        end
        local list = km:GetAll()
        if #list == 0 then
            local emptyChip = ui.Create("Frame", {
                BackgroundColor3 = T.SurfaceElevated,
                BorderSizePixel = 0,
            }, chipGrid)
            ui.Corner(emptyChip, 6)
            ui.Stroke(emptyChip, T.BorderSubtle, 1, 0)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.fromOffset(4, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = T.TextMuted,
                Text = "Menu: " .. km:GetMenuToggleKey(),
            }, emptyChip)
            return
        end
        for i = 1, math.min(#list, 8) do
            local entry = list[i]
            local chip = ui.Create("Frame", {
                BackgroundColor3 = T.SurfaceElevated,
                BorderSizePixel = 0,
            }, chipGrid)
            ui.Corner(chip, 6)
            ui.Stroke(chip, T.BorderSubtle, 1, 0)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -12, 0, 14),
                Position = UDim2.fromOffset(6, 4),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = T.TextSecondary,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(entry.Id),
            }, chip)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -12, 0, 15),
                Position = UDim2.fromOffset(6, 19),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = T.AccentBright,
                Text = km.FormatKey and km.FormatKey(entry.Key) or tostring(entry.Key),
            }, chip)
        end
    end

    local btnRow = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, box)

    local refBtn = ui.Create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        Text = "Refresh Keybinds",
        AutoButtonColor = false,
    }, btnRow)
    ui.Corner(refBtn, 6)
    local refStk = ui.Stroke(refBtn, T.BorderSubtle, 1, 0)
    refBtn.MouseEnter:Connect(function()
        ctx.Animation.Tween(refBtn, { BackgroundColor3 = T.SurfaceHover }, "Hover")
        ctx.Animation.Tween(refStk, { Color = T.BorderStrong or T.BorderSubtle }, "Hover")
    end)
    refBtn.MouseLeave:Connect(function()
        ctx.Animation.Tween(refBtn, { BackgroundColor3 = T.SurfaceElevated }, "Hover")
        ctx.Animation.Tween(refStk, { Color = T.BorderSubtle }, "Hover")
    end)
    refBtn.MouseButton1Click:Connect(rebuild)

    local clearBtn = ui.Create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        Position = UDim2.new(0.52, 0, 0, 0),
        BackgroundColor3 = T.AccentDark,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        Text = "Reset All Keybinds",
        AutoButtonColor = false,
    }, btnRow)
    ui.Corner(clearBtn, 6)
    local clrStk = ui.Stroke(clearBtn, T.Accent, 1, 0.35)
    clearBtn.MouseEnter:Connect(function()
        ctx.Animation.Tween(clearBtn, { BackgroundColor3 = T.Accent }, "Hover")
        ctx.Animation.Tween(clrStk, { Transparency = 0.1 }, "Hover")
    end)
    clearBtn.MouseLeave:Connect(function()
        ctx.Animation.Tween(clearBtn, { BackgroundColor3 = T.AccentDark }, "Hover")
        ctx.Animation.Tween(clrStk, { Transparency = 0.35 }, "Hover")
    end)
    clearBtn.MouseButton1Click:Connect(function()
        if opts.OnResetAll then pcall(opts.OnResetAll) end
        rebuild()
    end)

    rebuild()
    return { Refresh = rebuild }
end

return Controls
    end)()
    __DwagUIModules.Section = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe v5.0
-- Module: UI/Components/Section.lua
-- Editorial Obsidian Card — ZERO AI-slop boxed icon clutter,
-- crisp typographic header + subtle crimson left accent tick
--============================================================

local Section = {}
Section.__index = Section

function Section.new(ctx, windowObj, parentColumn, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Section")
    local descStr  = opts.Description or opts.Desc
    local hasDesc  = type(descStr) == "string" and #descStr > 0

    local card = ui.Create("Frame", {
        Name = "Section_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, parentColumn)
    card:SetAttribute("IsSection", true)
    card:SetAttribute("SearchKey", titleStr)
    ui.Corner(card, 10)

    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)

    local headerH = hasDesc and 46 or 36
    local header = ui.Create("Frame", {
        Name = "CardHeader",
        Size = UDim2.new(1, 0, 0, headerH),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = 0,
    }, card)
    local headerClip = ui.Create("Frame", {
        Name = "CardHeaderClip",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, header)
    local headerFill = ui.Create("Frame", {
        Name = "CardHeaderFill",
        Size = UDim2.new(1, 0, 1, 10),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, headerClip)
    ui.Corner(headerFill, 10)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, hasDesc and 6 or 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, header)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 15),
            Position = UDim2.new(0, 14, 0, 25),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            TextColor3 = T.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(descStr),
        }, header)
    end

    -- Hairline divider
    ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Color3.fromRGB(38, 38, 44),
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, card)

    local body = ui.Create("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, card)
    ui.Padding(body, 6, 8, 10, 10)
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    return setmetatable({
        _ctx    = ctx,
        _window = windowObj,
        Card    = card,
        Body    = body,
    }, Section)
end

function Section:CreateToggle(opts)           return self._ctx.Controls.Toggle(self._ctx, self._window, self.Body, opts) end
function Section:CreateCheckbox(opts)         return self._ctx.Controls.Checkbox(self._ctx, self._window, self.Body, opts) end
function Section:CreateSlider(opts)           return self._ctx.Controls.Slider(self._ctx, self._window, self.Body, opts) end
function Section:CreateDropdown(opts)         return self._ctx.Controls.Dropdown(self._ctx, self._window, self.Body, opts) end
function Section:CreateMultiDropdown(opts)    return self._ctx.Controls.MultiDropdown(self._ctx, self._window, self.Body, opts) end
function Section:CreateColorPicker(opts)      return self._ctx.Controls.ColorPicker(self._ctx, self._window, self.Body, opts) end
function Section:CreateKeybind(opts)          return self._ctx.Controls.Keybind(self._ctx, self._window, self.Body, opts) end
function Section:CreateButton(opts)           return self._ctx.Controls.Button(self._ctx, self._window, self.Body, opts) end
function Section:CreateInput(opts)            return self._ctx.Controls.Input(self._ctx, self._window, self.Body, opts) end
function Section:CreateParagraph(opts)        return self._ctx.Controls.Paragraph(self._ctx, self._window, self.Body, opts) end
function Section:CreateLabel(opts)            return self._ctx.Controls.Paragraph(self._ctx, self._window, self.Body, opts) end
function Section:CreateMetricStrip(opts)      return self._ctx.Controls.MetricStrip(self._ctx, self._window, self.Body, opts) end
function Section:CreateKeybindsOverview(opts) return self._ctx.Controls.KeybindsOverview(self._ctx, self._window, self.Body, opts) end

Section.Toggle      = Section.CreateToggle
Section.Checkbox    = Section.CreateCheckbox
Section.Slider      = Section.CreateSlider
Section.Dropdown    = Section.CreateDropdown
Section.Colorpicker = Section.CreateColorPicker
Section.Keybind     = Section.CreateKeybind
Section.Button      = Section.CreateButton
Section.Input       = Section.CreateInput
Section.Paragraph   = Section.CreateParagraph

return Section
    end)()
    __DwagUIModules.Window = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe v6.0
-- Module: UI/Components/Window.lua
-- Floating Inset-Card Obsidian Architecture (Arc/Raycast-inspired):
-- Soft 9-slice DropShadow, 16px smooth outer corners with 10px inner
-- margin (ZERO sharp 90-deg corner poke-through!), all 11 tabs fit
-- cleanly without clipping, UIScale completely detached at 100%
--============================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Window = {}
Window.__index = Window

local TAB = {}
TAB.__index = TAB

function Window._CalcAutoScale(baseSz, isMob)
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if not vp or vp.X < 100 or vp.Y < 100 then
        vp = isMob and Vector2.new(840, 390) or Vector2.new(1280, 720)
    end
    local minDim = math.min(vp.X, vp.Y)
    local smallScreen = isMob or vp.X < 900 or vp.Y < 600
    local wRatio = smallScreen and 0.86 or 0.90
    local hRatio = smallScreen and 0.80 or 0.88
    local maxScale = 1.15
    if isMob then
        maxScale = (minDim < 620) and 0.80 or 0.90
    elseif vp.X < 900 or vp.Y < 600 then
        maxScale = 0.95
    end
    local bw = (baseSz and baseSz.X and baseSz.X.Offset > 0) and baseSz.X.Offset or 800
    local bh = (baseSz and baseSz.Y and baseSz.Y.Offset > 0) and baseSz.Y.Offset or 504
    local sx = (vp.X * wRatio) / bw
    local sy = (vp.Y * hRatio) / bh
    local raw = math.clamp(math.min(sx, sy), 0.45, maxScale)
    return math.floor(raw * 20 + 0.5) / 20, maxScale
end

function Window.new(ctx, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens
    local _isMobile = (ctx.Backend.IsMobile and ctx.Backend.IsMobile()) == true

    local parent = ctx.Backend.ResolveGuiParent()
    local old = parent and parent:FindFirstChild("DwagUI_Main")
    if old then pcall(function() old:Destroy() end) end
    local oldLauncher = parent and parent:FindFirstChild("DwagUI_Launcher")
    if oldLauncher then pcall(function() oldLauncher:Destroy() end) end

    local dpiCfg = opts.DPIConfig or {
        Mode = "Auto (Device Fit)",
        Scale = 1.0,
        HudScale = 1.0,
        CompactMobile = false,
        AlwaysShowLauncher = _isMobile,
    }
    -- Fits natively 1:1 on windowed 960x600+ without fractional UIScale blur
    local baseSize = opts.Size or UDim2.fromOffset(800, 504)

    local gui = ui.Create("ScreenGui", {
        Name = "DwagUI_Main",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 500,
    }, parent)
    ctx.Cleanup:AddInstance(gui)

    local launcherGui = ui.Create("ScreenGui", {
        Name = "DwagUI_Launcher",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 505,
    }, parent)
    ctx.Cleanup:AddInstance(launcherGui)

    local scaleRoot = ui.Create("Frame", {
        Name = "ScaleRoot",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, gui)

    -- Default scale: Auto (Device Fit) untuk mobile agar pas di layar, 1.15 untuk PC
    local autoScale, maxMobScale = Window._CalcAutoScale(baseSize, _isMobile)
    local initScale = tonumber(dpiCfg.Scale)
    if not initScale or dpiCfg.Mode == "Auto (Device Fit)" or (_isMobile and initScale > maxMobScale + 0.05) then
        initScale = autoScale
        dpiCfg.Scale = initScale
        dpiCfg.Mode = "Auto (Device Fit)"
    end

    dpiCfg.Scale = initScale
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = initScale

    -- Outer Floating Shadow Host (unclipped so 9-slice DropShadow softens edges smoothly!)
    -- Parent UIScale to shadowHost + AnchorPoint(0.5,0.5) so window stays dead-center on mobile at any scale!
    local shadowHost = ui.Create("Frame", {
        Name = "WindowShadowHost",
        Size = baseSize,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, scaleRoot)
    uiScale.Parent = shadowHost
    -- Ambient drop shadow disabled per clean flat UI spec

    -- Smooth 18px-Rounded Obsidian Shell (with 8px inset -> 10px inner cards = exact concentric geometry)
    local main = ui.Create("Frame", {
        Name = "WindowFrame",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = T.Background,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shadowHost)
    ui.Corner(main, 18)
    ui.Stroke(main, Color3.fromRGB(46, 46, 54), 1, 0)

    --========================================================
    -- INSET FLOATING SIDEBAR CARD (172px wide, 10px rounded = 18 - 8)
    --========================================================
    local sideW = dpiCfg.CompactMobile and 56 or 172
    local sidebar = ui.Create("Frame", {
        Name = "FloatingSidebar",
        Size = UDim2.new(0, sideW, 1, -16),
        Position = UDim2.fromOffset(8, 8),
        BackgroundColor3 = T.Sidebar or T.Surface,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, main)
    ui.Corner(sidebar, 10)
    ui.Stroke(sidebar, T.BorderSubtle, 1, 0)

    -- Compact Brand Header
    local brandBox = ui.Create("Frame", {
        Name = "BrandHeader",
        Size = UDim2.new(1, -16, 0, 44),
        Position = UDim2.fromOffset(8, 8),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, sidebar)

    if opts.LogoAsset and tostring(opts.LogoAsset) ~= "" then
        ui.Create("ImageLabel", {
            Size = UDim2.fromOffset(24, 24),
            Position = UDim2.fromOffset(4, 10),
            BackgroundTransparency = 1,
            Image = tostring(opts.LogoAsset),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 6,
        }, brandBox)
    else
        ui.Create("TextLabel", {
            Size = UDim2.fromOffset(24, 24),
            Position = UDim2.fromOffset(4, 10),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 18,
            TextColor3 = T.AccentBright,
            Text = "D",
            ZIndex = 6,
        }, brandBox)
    end

    local subInit = (type(opts.Subtitle) == "string") and opts.Subtitle or ""
    local brandTitle = ui.Create("TextLabel", {
        Name = "BrandTitle",
        Size = UDim2.new(1, -54, 0, 17),
        Position = UDim2.fromOffset(32, subInit ~= "" and 6 or 13),
        BackgroundTransparency = 1,
        RichText = true,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = 'dwag<font color="#FF3048">community</font>',
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 6,
    }, brandBox)

    local brandSub = ui.Create("TextLabel", {
        Name = "BrandSub",
        Size = UDim2.new(1, -54, 0, 14),
        Position = UDim2.fromOffset(32, 23),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = subInit,
        Visible = (not dpiCfg.CompactMobile) and (subInit ~= ""),
        ZIndex = 6,
    }, brandBox)

    local discordBtn = ui.Create("TextButton", {
        Name = "DiscordInviteBtn",
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(1, -20, 0, 5),
        BackgroundColor3 = Color3.fromRGB(24, 24, 34),
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 7,
    }, brandBox)
    ui.Corner(discordBtn, 6)
    local discordStroke = ui.Stroke(discordBtn, Color3.fromRGB(88, 101, 242), 1, 0.45)

    local dcGlyph = ui.Create("Frame", {
        Size = UDim2.fromOffset(12, 10),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 8,
    }, discordBtn)
    local dcBody = ui.Create("Frame", {
        Size = UDim2.fromOffset(12, 8),
        Position = UDim2.fromOffset(0, 1),
        BackgroundColor3 = Color3.fromRGB(126, 138, 255),
        BorderSizePixel = 0,
        ZIndex = 8,
    }, dcGlyph)
    ui.Corner(dcBody, 4)
    local dcEarL = ui.Create("Frame", {
        Size = UDim2.fromOffset(3, 3),
        Position = UDim2.fromOffset(1, 0),
        BackgroundColor3 = Color3.fromRGB(126, 138, 255),
        BorderSizePixel = 0,
        ZIndex = 8,
    }, dcGlyph)
    ui.Corner(dcEarL, 1)
    local dcEarR = ui.Create("Frame", {
        Size = UDim2.fromOffset(3, 3),
        Position = UDim2.fromOffset(8, 0),
        BackgroundColor3 = Color3.fromRGB(126, 138, 255),
        BorderSizePixel = 0,
        ZIndex = 8,
    }, dcGlyph)
    ui.Corner(dcEarR, 1)
    for _, ex in ipairs({3, 7}) do
        local eye = ui.Create("Frame", {
            Size = UDim2.fromOffset(2, 3),
            Position = UDim2.fromOffset(ex, 3),
            BackgroundColor3 = Color3.fromRGB(18, 18, 24),
            BorderSizePixel = 0,
            ZIndex = 9,
        }, dcBody)
        ui.Corner(eye, 1)
    end
    local dcNotch = ui.Create("Frame", {
        Size = UDim2.fromOffset(4, 2),
        Position = UDim2.fromOffset(4, 7),
        BackgroundColor3 = Color3.fromRGB(18, 18, 24),
        BorderSizePixel = 0,
        ZIndex = 9,
    }, dcBody)
    discordBtn.MouseEnter:Connect(function()
        anim.Tween(discordBtn, { BackgroundColor3 = Color3.fromRGB(88, 101, 242), BackgroundTransparency = 0.05 }, "Hover")
        anim.Tween(discordStroke, { Transparency = 0.1 }, "Hover")
        for _, p in ipairs({dcBody, dcEarL, dcEarR}) do
            p.BackgroundColor3 = Color3.new(1, 1, 1)
        end
    end)
    discordBtn.MouseLeave:Connect(function()
        anim.Tween(discordBtn, { BackgroundColor3 = Color3.fromRGB(24, 24, 34), BackgroundTransparency = 0.15 }, "Hover")
        anim.Tween(discordStroke, { Transparency = 0.45 }, "Hover")
        for _, p in ipairs({dcBody, dcEarL, dcEarR}) do
            p.BackgroundColor3 = Color3.fromRGB(126, 138, 255)
        end
    end)
    discordBtn.MouseButton1Click:Connect(function()
        local copyFn = setclipboard or toclipboard or set_clipboard
        if type(copyFn) == "function" then
            pcall(copyFn, "https://discord.gg/X2drRQh6gn")
        end
        if ctx.Notification and ctx.Notification.Push then
            pcall(function()
                ctx.Notification:Push({ Title = "Discord", Content = "Discord link copied: https://discord.gg/X2drRQh6gn", Duration = 3 })
            end)
        end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "dwagcommunity",
                Text = "Discord link copied!",
                Duration = 3,
            })
        end)
    end)

    -- Sidebar Navigation List
    local tabScroll = ui.Create("ScrollingFrame", {
        Size = UDim2.new(1, -8, 1, -104),
        Position = UDim2.fromOffset(4, 54),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
    }, sidebar)
    theme:Bind(tabScroll, "ScrollBarImageColor3", "Accent")
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabScroll)

    -- Compact Bottom User Pill (radius 6 = 10 - 4)
    local statusCard = ui.Create("Frame", {
        Name = "StatusFooter",
        Size = UDim2.new(1, -8, 0, 38),
        Position = UDim2.new(0, 4, 1, -42),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 5,
    }, sidebar)
    ui.Corner(statusCard, 6)
    ui.Stroke(statusCard, T.BorderSubtle, 1, 0)

    local statusDot = ui.Create("Frame", {
        Size = UDim2.fromOffset(7, 7),
        Position = UDim2.fromOffset(10, 15),
        BackgroundColor3 = T.Success,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, statusCard)
    ui.Corner(statusDot, 4)

    local lp = Players.LocalPlayer
    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 16),
        Position = UDim2.fromOffset(22, 4),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring((lp and lp.Name) or "dwag"),
        ZIndex = 6,
    }, statusCard)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 14),
        Position = UDim2.fromOffset(22, 20),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = tostring(opts.StatusText or ("v" .. tostring(ctx.Version or "4.0"))),
        ZIndex = 6,
    }, statusCard)

    --========================================================
    -- RIGHT FLOATING WORKSPACE (Command Pill Bar + 2-Column Bento Cards)
    --========================================================
    local rightHost = ui.Create("Frame", {
        Name = "RightHost",
        Size = UDim2.new(1, -(sideW + 24), 1, -16),
        Position = UDim2.fromOffset(sideW + 16, 8),
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, main)

    -- Floating Command Bar (44px tall, 10px rounded = 18 - 8)
    local header = ui.Create("Frame", {
        Name = "CommandBar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = T.Header or T.Surface,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, rightHost)
    ui.Corner(header, 10)
    ui.Stroke(header, T.BorderSubtle, 1, 0)

    local activeTabTitle = ui.Create("TextLabel", {
        Size = UDim2.new(0.45, 0, 0, 19),
        Position = UDim2.fromOffset(14, 12),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Main",
        ZIndex = 7,
    }, header)

    local activeTabDesc = ui.Create("TextLabel", {
        Size = UDim2.new(0.48, 0, 0, 15),
        Position = UDim2.fromOffset(14, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "",
        Visible = false,
        ZIndex = 7,
    }, header)
    activeTabDesc:GetPropertyChangedSignal("Visible"):Connect(function()
        local curPos = activeTabTitle.Position
        local wantY = activeTabDesc.Visible and 5 or 12
        if curPos.Y.Offset ~= wantY then
            activeTabTitle.Position = UDim2.new(curPos.X.Scale, curPos.X.Offset, 0, wantY)
        end
    end)

    local searchBox = ui.Create("TextBox", {
        Size = UDim2.fromOffset(152, 28),
        Position = UDim2.new(1, -250, 0.5, -14),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        PlaceholderText = "Search...",
        PlaceholderColor3 = T.TextMuted,
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
    }, header)
    ui.Corner(searchBox, 7)
    ui.Padding(searchBox, 0, 0, 10, 24)
    local searchStroke = ui.Stroke(searchBox, T.BorderSubtle, 1, 0)
    searchBox.Focused:Connect(function() anim.Tween(searchStroke, { Color = T.Accent, Transparency = 0.25 }, "Hover") end)
    searchBox.FocusLost:Connect(function() anim.Tween(searchStroke, { Color = T.BorderSubtle, Transparency = 0 }, "Hover") end)

    local clearSearchBtn = ui.Create("TextButton", {
        Name = "ClearSearchBtn",
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -120, 0.5, -9),
        BackgroundColor3 = T.SurfaceHover,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        Text = "×",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 10,
    }, header)
    ui.Corner(clearSearchBtn, 5)
    clearSearchBtn.MouseButton1Click:Connect(function()
        searchBox.Text = ""
    end)

    local self = setmetatable({
        _ctx            = ctx,
        Gui             = gui,
        LauncherGui     = launcherGui,
        ScaleRoot       = scaleRoot,
        UIScale         = uiScale,
        ShadowHost      = shadowHost,
        Frame           = main,
        Sidebar         = sidebar,
        RightHost       = rightHost,
        TabScroll       = tabScroll,
        Closed          = false,
        _destroyed      = false,
        _tabs           = {},
        _active         = nil,
        _dpiCfg         = dpiCfg,
        _baseSize       = baseSize,
        _defaultSize     = baseSize,
        _isMobile        = _isMobile,
        _launcherBasePx  = 36,
        _onVisChanged    = opts.OnVisibilityChanged,
        _onAutoScale     = opts.OnAutoScale,
        _onCompactChanged = opts.OnCompactChanged,
        _onLauncherMoved = opts.OnLauncherMoved,
        _resolveIcon     = opts.ResolveIcon,
        _activeTabTitle = activeTabTitle,
        _activeTabDesc  = activeTabDesc,
        _brandTitle     = brandTitle,
        _brandSub       = brandSub,
        _discordBtn     = discordBtn,
        _statusCard     = statusCard,
        _savedPos       = shadowHost.Position,
    }, Window)

    -- Minimalist window buttons + vector swap icon + vector resize grip
    local function hdrBtn(lbl, xOff, hoverBg, cb)
        local b = ui.Create("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, xOff, 0.5, -13),
            BackgroundColor3 = T.SurfaceElevated,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = T.TextSecondary,
            Text = lbl,
            AutoButtonColor = false,
            ZIndex = 8,
        }, header)
        ui.Corner(b, 7)
        b.MouseEnter:Connect(function() anim.Tween(b, { BackgroundColor3 = hoverBg, TextColor3 = T.TextPrimary }, "Hover") end)
        b.MouseLeave:Connect(function() anim.Tween(b, { BackgroundColor3 = T.SurfaceElevated, TextColor3 = T.TextSecondary, Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xOff, 0.5, -13) }, "Hover") end)
        b.MouseButton1Down:Connect(function() anim.Tween(b, { Size = UDim2.fromOffset(23, 23), Position = UDim2.new(1, xOff + 1.5, 0.5, -11.5) }, "Press") end)
        b.MouseButton1Up:Connect(function() anim.Tween(b, { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, xOff, 0.5, -13) }, 0.14, Enum.EasingStyle.Back) end)
        b.MouseButton1Click:Connect(cb)
        return b
    end
    hdrBtn("–", -60, T.SurfaceHover, function() self:Close() end)
    hdrBtn("×", -30, T.Accent, function() self:Close() end)
    local compactBtn = ui.Create("TextButton", {
        Name = "CompactSidebarBtn",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -92, 0.5, -13),
        BackgroundColor3 = dpiCfg.CompactMobile and T.Accent or T.SurfaceElevated,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 8,
    }, header)
    ui.Corner(compactBtn, 7)
    compactBtn.MouseEnter:Connect(function()
        if not self._dpiCfg.CompactMobile then anim.Tween(compactBtn, { BackgroundColor3 = T.SurfaceHover }, "Hover") end
    end)
    compactBtn.MouseLeave:Connect(function()
        if not self._dpiCfg.CompactMobile then anim.Tween(compactBtn, { BackgroundColor3 = T.SurfaceElevated }, "Hover") end
    end)
    do
        local icCol = dpiCfg.CompactMobile and Color3.new(1, 1, 1) or T.TextSecondary
        local topBar = ui.Create("Frame", {
            Size = UDim2.fromOffset(10, 2),
            Position = UDim2.fromOffset(9, 9),
            BackgroundColor3 = icCol,
            BorderSizePixel = 0,
            ZIndex = 9,
        }, compactBtn)
        ui.Corner(topBar, 1)
        local botBar = ui.Create("Frame", {
            Size = UDim2.fromOffset(10, 2),
            Position = UDim2.fromOffset(7, 15),
            BackgroundColor3 = icCol,
            BorderSizePixel = 0,
            ZIndex = 9,
        }, compactBtn)
        ui.Corner(botBar, 1)
        self._compactIconBars = { topBar, botBar }
    end
    self._compactBtn = compactBtn
    compactBtn.MouseButton1Click:Connect(function()
        local nextC = not self._dpiCfg.CompactMobile
        self:SetCompactMode(nextC)
    end)

    local pageHost = ui.Create("Frame", {
        Name = "PageHost",
        Size = UDim2.new(1, 0, 1, -52),
        Position = UDim2.fromOffset(0, 52),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 5,
    }, rightHost)
    self.PageHost = pageHost

    -- Drag Window via Command Bar
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local startPos = input.Position
            local startFrame = shadowHost.Position
            local sc = (uiScale.Parent ~= nil) and math.max(uiScale.Scale, 0.5) or 1.0
            inp:BeginDrag(function(m)
                local delta = (m.Position - startPos) / sc
                shadowHost.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + delta.X, startFrame.Y.Scale, startFrame.Y.Offset + delta.Y)
                self._savedPos = shadowHost.Position
            end)
        end
    end)

    -- Viewport-Clamped Vector Resize Grip (2 subtle diagonal hairlines inside bottom-right corner)
    local grip = ui.Create("TextButton", {
        Name = "ResizeGrip",
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -20, 1, -20),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 20,
    }, main)
    do
        local g1 = ui.Create("Frame", {
            Size = UDim2.fromOffset(10, 1.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(10, 11),
            Rotation = -45,
            BackgroundColor3 = T.TextMuted,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, grip)
        local g2 = ui.Create("Frame", {
            Size = UDim2.fromOffset(6, 1.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(13, 13),
            Rotation = -45,
            BackgroundColor3 = T.TextMuted,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, grip)
        grip.MouseEnter:Connect(function()
            anim.Tween(g1, { BackgroundColor3 = T.TextPrimary }, "Hover")
            anim.Tween(g2, { BackgroundColor3 = T.TextPrimary }, "Hover")
        end)
        grip.MouseLeave:Connect(function()
            anim.Tween(g1, { BackgroundColor3 = T.TextMuted }, "Hover")
            anim.Tween(g2, { BackgroundColor3 = T.TextMuted }, "Hover")
        end)
    end
    grip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local startPos = input.Position
            local startSize = shadowHost.Size
            local sc = (uiScale.Parent ~= nil) and math.max(uiScale.Scale, 0.5) or 1.0
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
            local maxW = (vp and vp.X > 100) and math.clamp(math.floor(vp.X / sc) - 24, 660, 1200) or 1200
            local maxH = (vp and vp.Y > 100) and math.clamp(math.floor(vp.Y / sc) - 24, 420, 820) or 820
            inp:BeginDrag(function(m)
                local delta = (m.Position - startPos) / sc
                local nw = math.clamp(startSize.X.Offset + delta.X, 660, maxW)
                local nh = math.clamp(startSize.Y.Offset + delta.Y, 420, maxH)
                shadowHost.Size = UDim2.fromOffset(nw, nh)
            end)
        end
    end)

    -- Floating Bubble Launcher (isolated ScreenGui so DwagUI_Main.Enabled can go false on Close)
    local initLauncherScale = math.clamp(tonumber(dpiCfg.LauncherScale) or (_isMobile and 0.90 or 1.0), 0.60, 1.60)
    dpiCfg.LauncherScale = initLauncherScale
    local initLauncherPx = math.clamp(math.floor(36 * initLauncherScale + 0.5), 20, 64)
    local launcher = ui.Create("TextButton", {
        Name = "ObsidianLauncher",
        Size = UDim2.fromOffset(initLauncherPx, initLauncherPx),
        AnchorPoint = Vector2.new(0, 0),
        Position = UDim2.fromOffset(14, 14),
        BackgroundColor3 = T.Background,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = (_isMobile or dpiCfg.AlwaysShowLauncher) and true or false,
        ZIndex = 60,
    }, launcherGui)
    ui.Corner(launcher, 999)
    local launchStroke = ui.Stroke(launcher, T.Accent, 1.4, 0.25)
    theme:Bind(launchStroke, "Color", "Accent")

    if opts.LogoAsset and tostring(opts.LogoAsset) ~= "" then
        ui.Create("ImageLabel", {
            Size = UDim2.fromScale(0.72, 0.72),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = tostring(opts.LogoAsset),
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 61,
        }, launcher)
    else
        self._launcherText = ui.Create("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = math.clamp(math.floor(15 * initLauncherScale + 0.5), 10, 26),
            TextColor3 = T.AccentBright,
            Text = "D",
            ZIndex = 61,
        }, launcher)
    end

    launcher.MouseEnter:Connect(function()
        if _isMobile then return end
        local curPx = self:_GetLauncherPx()
        anim.Tween(launcher, { Size = UDim2.fromOffset(curPx + 4, curPx + 4) }, "Hover", Enum.EasingStyle.Back)
        anim.Tween(launchStroke, { Transparency = 0, Thickness = 1.8 }, "Hover")
    end)
    launcher.MouseLeave:Connect(function()
        local curPx = self:_GetLauncherPx()
        anim.Tween(launcher, { Size = UDim2.fromOffset(curPx, curPx) }, "Hover")
        anim.Tween(launchStroke, { Transparency = 0.25, Thickness = 1.4 }, "Hover")
    end)

    local movedLauncher = false
    local activeLaunchDrag = nil
    launcher.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if activeLaunchDrag then pcall(activeLaunchDrag); activeLaunchDrag = nil end
            movedLauncher = false
            local startPos = input.Position
            local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
            if not vp or vp.X < 100 or vp.Y < 100 then
                vp = _isMobile and Vector2.new(840, 390) or Vector2.new(1280, 720)
            end
            local curPx = self:_GetLauncherPx()
            local lp = launcher.Position
            local startPxX = (lp.X.Scale * vp.X) + lp.X.Offset
            local startPxY = (lp.Y.Scale * vp.Y) + lp.Y.Offset
            activeLaunchDrag = inp:BeginDrag(function(m)
                local d = m.Position - startPos
                if d.Magnitude > 6 then movedLauncher = true end
                if movedLauncher then
                    local vpNow = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
                    if not vpNow or vpNow.X < 100 or vpNow.Y < 100 then vpNow = vp end
                    local lPx = self:_GetLauncherPx()
                    local nx = math.clamp(startPxX + d.X, 4, math.max(4, vpNow.X - lPx - 4))
                    local ny = math.clamp(startPxY + d.Y, 4, math.max(4, vpNow.Y - lPx - 4))
                    launcher.Position = UDim2.fromOffset(math.floor(nx + 0.5), math.floor(ny + 0.5))
                end
            end, function()
                activeLaunchDrag = nil
                if movedLauncher then
                    local vpNow = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
                    if vpNow and vpNow.X > 100 and vpNow.Y > 100 then
                        local posNow = launcher.Position
                        local cx = (posNow.X.Scale * vpNow.X) + posNow.X.Offset
                        local cy = (posNow.Y.Scale * vpNow.Y) + posNow.Y.Offset
                        local rel = {
                            math.clamp(cx / vpNow.X, 0, 0.98),
                            0,
                            math.clamp(cy / vpNow.Y, 0, 0.98),
                            0,
                        }
                        self._dpiCfg.LauncherPos = rel
                        if self._onLauncherMoved then pcall(self._onLauncherMoved, rel) end
                    end
                end
            end, input)
        end
    end)
    launcher.MouseButton1Click:Connect(function()
        if not movedLauncher then self:Toggle() end
    end)
    self.Launcher = launcher
    if type(dpiCfg.LauncherPos) == "table" and #dpiCfg.LauncherPos >= 4 then
        self:SetLauncherPosition(dpiCfg.LauncherPos[1], dpiCfg.LauncherPos[2], dpiCfg.LauncherPos[3], dpiCfg.LauncherPos[4])
    else
        self:ResetLauncherPosition()
    end

    -- Dynamic Auto-Scale on screen resize / orientation change / camera replacement
    local vpConn = nil
    local function handleViewportChange()
        if self._destroyed then return end
        if self._dpiCfg.Mode == "Auto (Device Fit)" then
            local newScale = self:ComputeAutoScale()
            if math.abs(newScale - (self:GetScale() or 1)) > 0.005 then
                self:SetScale(newScale)
                if self._onAutoScale then pcall(self._onAutoScale, newScale) end
            end
        end
        self:_ClampLauncher()
    end
    local function bindViewportResize()
        if vpConn then pcall(function() vpConn:Disconnect() end); vpConn = nil end
        local camNow = workspace.CurrentCamera
        if not camNow then return end
        vpConn = camNow:GetPropertyChangedSignal("ViewportSize"):Connect(handleViewportChange)
        ctx.Cleanup:AddConnection(vpConn)
    end
    bindViewportResize()
    ctx.Cleanup:AddConnection(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        if self._destroyed then return end
        bindViewportResize()
        handleViewportChange()
    end))

    -- Unified Global Search Page inside PageHost (shows all matching panels in one view)
    local searchPage = ui.Create("ScrollingFrame", {
        Name = "Page_GlobalSearch",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 6,
    }, pageHost)
    theme:Bind(searchPage, "ScrollBarImageColor3", "Accent")
    ui.Padding(searchPage, 0, 10, 0, 6)

    local searchGrid = ui.Create("Frame", {
        Name = "SearchGrid",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, searchPage)

    local searchLeftCol = ui.Create("Frame", {
        Name = "SearchLeftCol",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    }, searchGrid)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, searchLeftCol)

    local searchRightCol = ui.Create("Frame", {
        Name = "SearchRightCol",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
    }, searchGrid)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, searchRightCol)

    local searchEmptyLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextMuted,
        Text = "No matching features found across any tab.",
        Visible = false,
    }, searchPage)

    local _origSearchSlots = {} -- [card] = { parent, layoutOrder, tab }

    local function stampColumnOrder(col)
        if not col or col:GetAttribute("_searchOrderStamped") then return end
        col:SetAttribute("_searchOrderStamped", true)
        for idx, ch in ipairs(col:GetChildren()) do
            if ch:IsA("GuiObject") and not ch:IsA("UIListLayout") and not ch:IsA("UIPadding") then
                ch.LayoutOrder = idx
            end
        end
    end

    local function attachSearchTabBadge(card, tabTitle)
        local tag = card:FindFirstChild("_SearchOriginTag")
        if not tag then
            tag = ui.Create("Frame", {
                Name = "_SearchOriginTag",
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundColor3 = Color3.fromRGB(22, 16, 19),
                BorderSizePixel = 0,
                LayoutOrder = -1,
            }, card)
            local lbl = ui.Create("TextLabel", {
                Name = "TagLbl",
                Size = UDim2.new(1, -16, 1, 0),
                Position = UDim2.fromOffset(10, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 9,
                TextColor3 = T.AccentBright,
                TextXAlignment = Enum.TextXAlignment.Left,
                Text = tostring(tabTitle):upper(),
            }, tag)
            theme:Bind(lbl, "TextColor3", "AccentBright")
        else
            local lbl = tag:FindFirstChild("TagLbl")
            if lbl then lbl.Text = tostring(tabTitle):upper() end
        end
    end

    local function restoreCardFromSearch(card, qReset)
        local tag = card:FindFirstChild("_SearchOriginTag")
        if tag then tag:Destroy() end
        local slot = _origSearchSlots[card]
        if slot then
            if slot.parent and slot.parent.Parent then
                card.Parent = slot.parent
                card.LayoutOrder = slot.layoutOrder
            end
            _origSearchSlots[card] = nil
        end
        if qReset then
            card.Visible = true
            local body = card:FindFirstChild("Body")
            if body then
                for _, ctrl in ipairs(body:GetChildren()) do
                    if ctrl:IsA("GuiObject") and not ctrl:IsA("UIListLayout") then
                        ctrl.Visible = true
                    end
                end
            end
        end
    end

    local function cardMatchesQuery(card, q)
        local body = card:FindFirstChild("Body")
        local hdrAttr = card:GetAttribute("HeaderSearchKey")
        local hdrKey = tostring(hdrAttr or card:GetAttribute("SearchKey") or card.Name):lower()
        local hdrMatch = (hdrKey:find(q, 1, true) ~= nil)
        local anyVis = false
        if body then
            for _, ctrl in ipairs(body:GetChildren()) do
                if ctrl:IsA("GuiObject") and not ctrl:IsA("UIListLayout") then
                    local k = tostring(ctrl:GetAttribute("SearchKey") or ctrl.Name):lower()
                    local match = hdrMatch or (k:find(q, 1, true) ~= nil)
                    ctrl.Visible = match
                    if match then anyVis = true end
                end
            end
        end
        return hdrMatch or anyVis
    end

    local function restoreAllSearchCards()
        local toRestore = {}
        for card in pairs(_origSearchSlots) do
            table.insert(toRestore, card)
        end
        for _, card in ipairs(toRestore) do
            restoreCardFromSearch(card, true)
        end
        for _, t in ipairs(self._tabs) do
            for _, col in ipairs({ t.LeftCol, t.RightCol, t.FullCol }) do
                if col then
                    for _, ch in ipairs(col:GetChildren()) do
                        if ch:IsA("GuiObject") and ch:GetAttribute("IsSection") then
                            restoreCardFromSearch(ch, true)
                        end
                    end
                end
            end
        end
    end

    local function applySearchFilter()
        local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
        clearSearchBtn.Visible = (q ~= "")
        self._searchActive = (q ~= "")

        if q == "" then
            restoreAllSearchCards()
            searchPage.Visible = false
            searchEmptyLbl.Visible = false
            for _, t in ipairs(self._tabs) do
                t.Page.Visible = (t == self._active)
            end
            if self._active then
                self._activeTabTitle.Text = self._active.Title
                local descTxt = tostring(self._active.Description or "")
                self._activeTabDesc.Text = descTxt
                self._activeTabDesc.Visible = (descTxt ~= "")
            end
            return
        end

        -- Stamp original layout orders once before moving any cards
        for _, t in ipairs(self._tabs) do
            stampColumnOrder(t.LeftCol)
            stampColumnOrder(t.RightCol)
            stampColumnOrder(t.FullCol)
            t.Page.Visible = false
        end

        -- Collect all sections in deterministic tab order (including ones already moved to SearchPage)
        local orderedCards = {}
        local seenCards = {}
        for _, t in ipairs(self._tabs) do
            for _, col in ipairs({ t.LeftCol, t.RightCol, t.FullCol }) do
                if col then
                    local kids = col:GetChildren()
                    table.sort(kids, function(a, b)
                        return (a:IsA("GuiObject") and a.LayoutOrder or 0) < (b:IsA("GuiObject") and b.LayoutOrder or 0)
                    end)
                    for _, ch in ipairs(kids) do
                        if ch:IsA("GuiObject") and ch:GetAttribute("IsSection") and not seenCards[ch] then
                            seenCards[ch] = true
                            table.insert(orderedCards, { card = ch, parent = col, lo = ch.LayoutOrder, tab = t })
                        end
                    end
                end
            end
        end
        for card, slot in pairs(_origSearchSlots) do
            if not seenCards[card] and slot and slot.tab then
                seenCards[card] = true
                table.insert(orderedCards, { card = card, parent = slot.parent, lo = slot.layoutOrder, tab = slot.tab })
            end
        end
        table.sort(orderedCards, function(a, b)
            local ai = table.find(self._tabs, a.tab) or 999
            local bi = table.find(self._tabs, b.tab) or 999
            if ai ~= bi then return ai < bi end
            return (a.lo or 0) < (b.lo or 0)
        end)

        local matchIdx = 0
        for _, entry in ipairs(orderedCards) do
            local card = entry.card
            if cardMatchesQuery(card, q) then
                matchIdx = matchIdx + 1
                if not _origSearchSlots[card] then
                    _origSearchSlots[card] = { parent = entry.parent, layoutOrder = entry.lo, tab = entry.tab }
                end
                card.Visible = true
                card.LayoutOrder = matchIdx
                card.Parent = (matchIdx % 2 == 1) and searchLeftCol or searchRightCol
                attachSearchTabBadge(card, entry.tab.Title)
            else
                restoreCardFromSearch(card, false)
            end
        end

        searchEmptyLbl.Visible = (matchIdx == 0)
        searchGrid.Visible = (matchIdx > 0)
        searchPage.Visible = true
        searchPage.CanvasPosition = Vector2.new(0, 0)
        self._activeTabTitle.Text = "Search Results"
        self._activeTabDesc.Visible = true
        if matchIdx > 0 then
            self._activeTabDesc.Text = string.format('Found %d matching features across all tabs for "%s"', matchIdx, searchBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))
        else
            self._activeTabDesc.Text = string.format('No matches found across tabs for "%s"', searchBox.Text:gsub("^%s+", ""):gsub("%s+$", ""))
        end
    end
    local searchSeq = 0
    ctx.Cleanup:AddConnection(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        searchSeq = searchSeq + 1
        local mySeq = searchSeq
        local txt = searchBox.Text or ""
        if txt:gsub("^%s+", ""):gsub("%s+$", "") == "" then
            applySearchFilter()
            return
        end
        task.delay(0.06, function()
            if mySeq == searchSeq and not self._destroyed then
                applySearchFilter()
            end
        end)
    end))
    self._applySearchFilter = applySearchFilter
    self._clearSearchAndSelect = function(targetTab)
        if searchBox.Text ~= "" then
            searchBox.Text = ""
        end
        self:_Select(targetTab)
    end

    ctx.KeybindManager:SetMenuToggle(opts.MenuKeybind or "RightAlt", function()
        self:Toggle()
    end)

    -- Smooth Entrance Glide
    local targetPos = shadowHost.Position
    shadowHost.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 18)
    anim.Tween(shadowHost, { Position = targetPos }, "Window", Enum.EasingStyle.Quint)

    if self._onVisChanged then pcall(self._onVisChanged, true) end
    return self
end

function Window:SetScale(scaleVal)
    local sc = math.clamp(tonumber(scaleVal) or 1.0, 0.45, 1.5)
    -- Prevent fractional scaling near 1.0 (keeps 100% razor-sharp native pixels)
    if sc >= 0.94 and sc <= 1.06 and self._dpiCfg.Mode ~= "Auto (Device Fit)" then sc = 1.0 end
    self._dpiCfg.Scale = sc
    self.UIScale.Parent = self.ShadowHost
    self._ctx.Animation.Tween(self.UIScale, { Scale = sc }, 0.16)
end

function Window:GetScale()
    return self._dpiCfg.Scale or 1.0
end

function Window:ComputeAutoScale()
    local isMob = self._isMobile
    if isMob == nil then
        isMob = (self._ctx and self._ctx.Backend and self._ctx.Backend.IsMobile and self._ctx.Backend.IsMobile()) == true
    end
    local sc = Window._CalcAutoScale(self._baseSize, isMob)
    return sc
end

function Window:SetHudScale(scaleVal)
    local sc = math.clamp(tonumber(scaleVal) or 1.0, 0.5, 1.5)
    self._dpiCfg.HudScale = sc
    if self._ctx.Notification then self._ctx.Notification:SetScale(sc) end
    if self._onHudScaleChanged then pcall(self._onHudScaleChanged, sc) end
end

function Window:SetCompactMode(isCompact)
    self._dpiCfg.CompactMobile = (isCompact == true)
    local sideW = isCompact and 56 or 172
    local anim = self._ctx.Animation
    anim.Tween(self.Sidebar, { Size = UDim2.new(0, sideW, 1, -16) }, "Tab")
    anim.Tween(self.RightHost, { Size = UDim2.new(1, -(sideW + 24), 1, -16), Position = UDim2.fromOffset(sideW + 16, 8) }, "Tab")
    self._brandTitle.Visible = not isCompact
    self._brandSub.Visible = (not isCompact) and (self._brandSub.Text ~= "")
    if self._discordBtn then self._discordBtn.Visible = not isCompact end
    self._statusCard.Visible = not isCompact
    if self._compactBtn then
        local T = self._ctx.ThemeManager.Tokens
        self._compactBtn.BackgroundColor3 = isCompact and T.Accent or T.SurfaceElevated
        if self._compactIconBars then
            local barCol = isCompact and Color3.new(1, 1, 1) or T.TextSecondary
            for _, b in ipairs(self._compactIconBars) do
                if b and b.Parent then b.BackgroundColor3 = barCol end
            end
        end
    end
    for _, t in ipairs(self._tabs) do
        if t.NameLbl then t.NameLbl.Visible = not isCompact end
    end
    if self._onCompactChanged then pcall(self._onCompactChanged, self._dpiCfg.CompactMobile) end
end

function Window:_GetLauncherPx()
    local sc = math.clamp(tonumber(self._dpiCfg and self._dpiCfg.LauncherScale) or (self._isMobile and 0.90 or 1.0), 0.60, 1.60)
    return math.clamp(math.floor((self._launcherBasePx or 36) * sc + 0.5), 20, 64), sc
end

function Window:_ClampLauncher(rawPxX, rawPxY)
    if not self.Launcher then return end
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if not vp or vp.X < 100 or vp.Y < 100 then
        vp = self._isMobile and Vector2.new(840, 390) or Vector2.new(1280, 720)
    end
    local px = self:_GetLauncherPx()
    local x, y = rawPxX, rawPxY
    if x == nil or y == nil then
        local saved = self._dpiCfg and self._dpiCfg.LauncherPos
        if type(saved) == "table" and #saved >= 4 then
            x = (tonumber(saved[1]) or 0) * vp.X + (tonumber(saved[2]) or 0)
            y = (tonumber(saved[3]) or 0) * vp.Y + (tonumber(saved[4]) or 0)
        else
            local p = self.Launcher.Position
            x = p.X.Scale * vp.X + p.X.Offset
            y = p.Y.Scale * vp.Y + p.Y.Offset
        end
    end
    local cx = math.clamp(x, 4, math.max(4, vp.X - px - 4))
    local cy = math.clamp(y, 4, math.max(4, vp.Y - px - 4))
    self.Launcher.AnchorPoint = Vector2.new(0, 0)
    self.Launcher.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(cy + 0.5))
end

function Window:SetLauncherScale(scaleVal)
    local sc = math.clamp(tonumber(scaleVal) or (self._isMobile and 0.90 or 1.0), 0.60, 1.60)
    self._dpiCfg.LauncherScale = sc
    local px = self:_GetLauncherPx()
    if self.Launcher then
        self.Launcher.Size = UDim2.fromOffset(px, px)
    end
    if self._launcherText then
        self._launcherText.TextSize = math.clamp(math.floor(15 * sc + 0.5), 10, 26)
    end
    self:_ClampLauncher()
end

function Window:GetLauncherScale()
    return self._dpiCfg.LauncherScale or (self._isMobile and 0.90 or 1.0)
end

function Window:SetLauncherPosition(xs, xo, ys, yo)
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if not vp or vp.X < 100 or vp.Y < 100 then
        vp = self._isMobile and Vector2.new(840, 390) or Vector2.new(1280, 720)
    end
    local rel = { tonumber(xs) or 0, tonumber(xo) or 0, tonumber(ys) or 0, tonumber(yo) or 0 }
    self._dpiCfg.LauncherPos = rel
    self:_ClampLauncher(rel[1] * vp.X + rel[2], rel[3] * vp.Y + rel[4])
end

function Window:ResetLauncherPosition()
    self._dpiCfg.LauncherPos = nil
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize
    if not vp or vp.X < 100 or vp.Y < 100 then
        vp = self._isMobile and Vector2.new(840, 390) or Vector2.new(1280, 720)
    end
    local px = self:_GetLauncherPx()
    if self._isMobile then
        self:_ClampLauncher(14, math.max(12, vp.Y - px - 16))
    else
        self:_ClampLauncher(18, math.max(12, math.floor(vp.Y * 0.5 - px * 0.5)))
    end
end

function Window:CenterWindow()
    local pos = UDim2.fromScale(0.5, 0.5)
    self.ShadowHost.AnchorPoint = Vector2.new(0.5, 0.5)
    self._savedPos = pos
    self._ctx.Animation.Tween(self.ShadowHost, { Size = self._baseSize, Position = pos }, "Window")
end

function Window:Open()
    if self._destroyed then return end
    local anim = self._ctx.Animation
    local targetPos = self._savedPos or self.ShadowHost.Position
    if self._dpiCfg.Mode == "Auto (Device Fit)" then
        local newScale = self:ComputeAutoScale()
        if math.abs(newScale - (self:GetScale() or 1)) > 0.005 then
            self:SetScale(newScale)
            if self._onAutoScale then pcall(self._onAutoScale, newScale) end
        end
    end
    local isMob = self._isMobile or (self._ctx and self._ctx.Backend and self._ctx.Backend.IsMobile and self._ctx.Backend.IsMobile())

    self.Closed = false
    if self.Gui then self.Gui.Enabled = true end
    self.ScaleRoot.Visible = true
    self.ShadowHost.Visible = true
    self.Launcher.Visible = (isMob or self._dpiCfg.AlwaysShowLauncher) and true or false

    self.ShadowHost.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 18)
    anim.Tween(self.ShadowHost, { Position = targetPos }, "Window", Enum.EasingStyle.Quint)
    if self._onVisChanged then pcall(self._onVisChanged, true) end
end

function Window:Close()
    if self._destroyed then return end
    if self._closeActivePopup then self._closeActivePopup() end
    local anim = self._ctx.Animation
    local basePos = self._savedPos or self.ShadowHost.Position
    local isMob = self._isMobile or (self._ctx and self._ctx.Backend and self._ctx.Backend.IsMobile and self._ctx.Backend.IsMobile())
    self._savedPos = basePos
    self.Closed = true
    self.Launcher.Visible = (isMob or self._dpiCfg.AlwaysShowLauncher) and true or false

    anim.Tween(self.ShadowHost, {
        Position = UDim2.new(basePos.X.Scale, basePos.X.Offset, basePos.Y.Scale, basePos.Y.Offset + 16)
    }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In, function()
        if self.Closed and not self._destroyed then
            self.ScaleRoot.Visible = false
            self.ShadowHost.Visible = false
            self.ShadowHost.Position = self._savedPos
            if self.Gui then self.Gui.Enabled = false end
        end
    end)
    if self._onVisChanged then pcall(self._onVisChanged, false) end
end

function Window:Toggle()
    if self.Closed then self:Open() else self:Close() end
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    self.Closed = true
    if self._onVisChanged then pcall(self._onVisChanged, false) end
    self._ctx.Cleanup:CleanAll()
end

function Window:_Select(tab)
    if self._closeActivePopup then self._closeActivePopup() end
    local anim = self._ctx.Animation
    local T    = self._ctx.ThemeManager.Tokens
    local ui   = self._ctx.Backend.Instance

    for _, t in ipairs(self._tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        anim.Tween(t.TabButton, {
            BackgroundColor3 = on and T.SurfaceElevated or (T.Sidebar or T.Surface),
            BackgroundTransparency = on and 0 or 1,
        }, "Tab")
        if t.IconImg then
            anim.Tween(t.IconImg, { ImageColor3 = on and T.AccentBright or T.TextMuted }, "Tab")
        end
        anim.Tween(t.NameLbl, { TextColor3 = on and T.TextPrimary or T.TextSecondary }, "Tab")
        ui.ApplyFont(t.NameLbl, on and Enum.Font.GothamSemibold or Enum.Font.GothamMedium)

        if on then
            t.Bar.Visible = true
            t.Bar.Size = UDim2.new(0, 3, 0, 4)
            t.Bar.Position = UDim2.new(0, 2, 0.5, -2)
            anim.Tween(t.Bar, { Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 2, 0.5, -8) }, "Tab", Enum.EasingStyle.Quint)
            t.Page.Position = UDim2.fromOffset(0, 12)
            anim.Tween(t.Page, { Position = UDim2.fromOffset(0, 0) }, "Tab", Enum.EasingStyle.Quint)
        else
            t.Bar.Visible = false
        end
    end

    self._active = tab
    self._activeTabTitle.Text = tab.Title
    local descTxt = tostring(tab.Description or "")
    self._activeTabDesc.Text = descTxt
    self._activeTabDesc.Visible = (not self._hideTabDesc) and (descTxt ~= "")
    local titleY = self._activeTabDesc.Visible and 5 or 12
    self._activeTabTitle.Position = UDim2.fromOffset(24, titleY)
    anim.Tween(self._activeTabTitle, { Position = UDim2.fromOffset(14, titleY) }, 0.20, Enum.EasingStyle.Quint)
    if self._applySearchFilter then pcall(self._applySearchFilter) end
end

--============================================================
-- TAB CREATION (Compact Nav Items + 2-Column Bento Grid)
--============================================================
function Window:CreateTab(opts)
    opts = opts or {}
    local ui    = self._ctx.Backend.Instance
    local theme = self._ctx.ThemeManager
    local anim  = self._ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Tab")
    local descStr  = opts.Description or opts.Desc or ""
    local iconAsset = (opts.Icon and self._resolveIcon) and self._resolveIcon(opts.Icon) or nil

    local btn = ui.Create("TextButton", {
        Name = "Tab_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 31),
        BackgroundColor3 = T.Sidebar or T.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, self.TabScroll)
    ui.Corner(btn, 6)

    local bar = ui.Create("Frame", {
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 8,
    }, btn)
    ui.Corner(bar, 2)
    theme:Bind(bar, "BackgroundColor3", "AccentBright")

    local iconImg = nil
    if iconAsset then
        iconImg = ui.Create("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 12, 0.5, -7),
            BackgroundTransparency = 1,
            Image = iconAsset,
            ImageColor3 = T.TextMuted,
            ZIndex = 7,
        }, btn)
    end

    local nameLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -36, 1, 0),
        Position = UDim2.new(0, 33, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
        Visible = not self._dpiCfg.CompactMobile,
        ZIndex = 7,
    }, btn)

    local page = ui.Create("ScrollingFrame", {
        Name = "Page_" .. titleStr,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 5,
    }, self.PageHost)
    theme:Bind(page, "ScrollBarImageColor3", "Accent")
    ui.Padding(page, 0, 10, 0, 6)
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    local fullCol = ui.Create("Frame", {
        Name = "FullColumn",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Visible = false,
    }, page)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, fullCol)

    local gridRow = ui.Create("Frame", {
        Name = "TwoColumnGrid",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, page)

    local leftCol = ui.Create("Frame", {
        Name = "LeftColumn",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    }, gridRow)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, leftCol)

    local rightCol = ui.Create("Frame", {
        Name = "RightColumn",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
    }, gridRow)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, rightCol)

    local tab = setmetatable({
        _ctx         = self._ctx,
        Window       = self,
        Title        = titleStr,
        Description  = descStr,
        IconAsset    = iconAsset,
        TabButton    = btn,
        IconImg      = iconImg,
        NameLbl      = nameLbl,
        Bar          = bar,
        Page         = page,
        FullCol      = fullCol,
        LeftCol      = leftCol,
        RightCol     = rightCol,
        _sectionCount = 0,
        _currSection = nil,
    }, TAB)

    btn.MouseEnter:Connect(function()
        if self._active ~= tab then
            anim.Tween(btn, { BackgroundColor3 = T.SurfaceElevated, BackgroundTransparency = 0 }, "Hover")
            anim.Tween(nameLbl, { Position = UDim2.new(0, 36, 0, 0), TextColor3 = T.TextPrimary }, "Hover")
        end
    end)
    btn.MouseLeave:Connect(function()
        if self._active ~= tab then
            anim.Tween(btn, { BackgroundTransparency = 1 }, "Hover")
            anim.Tween(nameLbl, { Position = UDim2.new(0, 33, 0, 0), TextColor3 = T.TextSecondary }, "Hover")
        end
    end)
    btn.MouseButton1Click:Connect(function()
        if self._clearSearchAndSelect then
            self._clearSearchAndSelect(tab)
        else
            self:_Select(tab)
        end
    end)

    table.insert(self._tabs, tab)
    if #self._tabs == 1 then self:_Select(tab) end
    return tab
end

Window.Tab = Window.CreateTab

function TAB:CreateSection(opts)
    opts = opts or {}
    self._sectionCount = self._sectionCount + 1
    local col = opts.Column
    local targetParent
    if col == "Full" then
        self.FullCol.Visible = true
        targetParent = self.FullCol
    elseif col == "Left" then
        targetParent = self.LeftCol
    elseif col == "Right" then
        targetParent = self.RightCol
    else
        targetParent = (self._sectionCount % 2 == 1) and self.LeftCol or self.RightCol
    end
    local sec = self._ctx.Section.new(self._ctx, self.Window, targetParent, opts)
    self._currSection = sec
    return sec
end

TAB.Section = TAB.CreateSection

function TAB:_targetParent()
    return (self._currSection and self._currSection.Body) or self.LeftCol
end

function TAB:CreateToggle(o)        return self._ctx.Controls.Toggle(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateCheckbox(o)      return self._ctx.Controls.Checkbox(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateSlider(o)        return self._ctx.Controls.Slider(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateDropdown(o)      return self._ctx.Controls.Dropdown(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateMultiDropdown(o) return self._ctx.Controls.MultiDropdown(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateColorPicker(o)   return self._ctx.Controls.ColorPicker(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateKeybind(o)       return self._ctx.Controls.Keybind(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateButton(o)        return self._ctx.Controls.Button(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateInput(o)         return self._ctx.Controls.Input(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateParagraph(o)     return self._ctx.Controls.Paragraph(self._ctx, self.Window, self:_targetParent(), o) end

TAB.Toggle      = TAB.CreateToggle
TAB.Checkbox    = TAB.CreateCheckbox
TAB.Slider      = TAB.CreateSlider
TAB.Dropdown    = TAB.CreateDropdown
TAB.Colorpicker = TAB.CreateColorPicker
TAB.Keybind     = TAB.CreateKeybind
TAB.Button      = TAB.CreateButton
TAB.Input       = TAB.CreateInput
TAB.Paragraph   = TAB.CreateParagraph

return Window
    end)()
    __DwagUIModules.Library = (function()
--============================================================
-- dwagcommunity UI — Obsidian Red Luxe
-- Module: UI/Library.lua
-- Reusable custom UI Library entry point & service orchestrator
--============================================================

local Library = {}
Library.__index = Library
Library.Version = "4.0.0"
Library.ThemeName = "Obsidian Red Luxe"

function Library.new(modules, externalState)
    local cleanup = modules.Cleanup.new()
    local themeManager = modules.ThemeManager.new(modules.Theme, modules.Animation)
    cleanup:AddCallback(function()
        if themeManager and themeManager.Clear then themeManager:Clear() end
    end)
    local inputManager = modules.InputManager.new(cleanup)
    local stateManager = modules.StateManager.new(externalState)

    local self = setmetatable({
        _modules       = modules,
        Cleanup        = cleanup,
        Theme          = modules.Theme,
        ThemeManager   = themeManager,
        Animation      = modules.Animation,
        Backend        = modules.UIBackend,
        InputManager   = inputManager,
        StateManager   = stateManager,
        Controls       = modules.Controls,
        Section        = modules.Section,
        Notification   = nil,
        KeybindManager = nil,
    }, Library)

    self.Notification = modules.Notification.new(self)
    self.KeybindManager = modules.KeybindManager.new(cleanup, inputManager, function(bindId, keyName, conflicts)
        self:Notify({
            Title = "Keybind Conflict",
            Content = string.format("[%s] assigned to %s (also bound to: %s)", keyName, tostring(bindId), table.concat(conflicts, ", ")),
            Duration = 4,
        })
    end)

    return self
end

function Library:CreateWindow(opts)
    opts = opts or {}
    if opts.Theme and self.Theme.Presets[opts.Theme] then
        self.ThemeManager:ApplyPreset(opts.Theme)
    end
    return self._modules.Window.new(self, opts)
end

function Library:Notify(opts)
    if self.Notification then
        self.Notification:Push(opts)
    end
end

function Library:SetAccentColor(color3)
    self.ThemeManager:SetAccent(color3)
end

function Library:OpenColorPicker(windowObj, anchorInst, currentColor, defaultColor, onSelect)
    return self.Controls.OpenColorPicker(self, windowObj, anchorInst, currentColor, defaultColor, onSelect)
end

function Library:SetTheme(presetName)
    return self.ThemeManager:ApplyPreset(presetName)
end

function Library:SetAnimationsEnabled(enabled)
    self.Animation.SetEnabled(enabled)
end

function Library:SetNotificationsEnabled(enabled)
    if self.Notification then self.Notification:SetEnabled(enabled) end
end

function Library:AddTheme(name, tokens)
    if type(name) == "string" and type(tokens) == "table" then
        self.Theme.Presets[name] = tokens
        return true
    end
    return false
end

function Library:GetCapabilities()
    return self.Backend.DetectCapabilities()
end

return Library
    end)()

return __DwagUIModules
