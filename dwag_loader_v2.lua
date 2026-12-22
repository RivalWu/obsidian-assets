-- POLSEC CUSTOM OBSIDIAN LOADER (Keep FlowAuth loader untouched)
local POLSEC_PROJECT_ID = "b33bfa403cb27e79"
local POLSEC_MAIN_SCRIPT_ID = "9a900a5c0bd98c97"     -- Main (dwagcommunity)
local POLSEC_RANKED_SCRIPT_ID = "9a9f947afe0c2b9b" -- Ranked Lobby (dwagcommunity)
local KEY_URL = "https://polsec.net/ad/" .. POLSEC_MAIN_SCRIPT_ID
local KEY_FILE = "dwag_polsec_key.txt"
local KEY_FILE_ALT = "dwagcommunity_polsec_key.txt"
local RANKED_PLACE_ID = 9245727061

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local env = (type(getgenv) == "function" and getgenv()) or _G
local _is = (type(isfile) == "function" and isfile) or env.isfile
local _rd = (type(readfile) == "function" and readfile) or env.readfile
local _wr = (type(writefile) == "function" and writefile) or env.writefile
local _dl = (type(delfile) == "function" and delfile) or env.delfile
local _cp = (type(setclipboard) == "function" and setclipboard) or env.setclipboard or toclipboard
local _ls = (type(loadstring) == "function" and loadstring) or env.loadstring or load

local function trim(s)
    return type(s) == "string" and (s:gsub("^%s+", ""):gsub("%s+$", "")) or ""
end

local function mk(cls, props, par)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = par
    return o
end

local function clearKey()
    env.script_key, _G.script_key = nil, nil
    for _, fn in ipairs({ KEY_FILE, KEY_FILE_ALT }) do
        if _dl and _is and _is(fn) then pcall(_dl, fn)
        elseif _wr then pcall(_wr, fn, "") end
    end
end

local function saveKey(k)
    env.script_key, _G.script_key, script_key = k, k, k
    if _wr then
        pcall(_wr, KEY_FILE, k)
        pcall(_wr, KEY_FILE_ALT, k)
    end
end

local function savedKey()
    if env.DWAG_RESET_KEY == true then env.DWAG_RESET_KEY = nil; clearKey(); return "" end
    local k = trim(env.script_key or _G.script_key or script_key or "")
    if k ~= "" then return k end
    if _is and _rd then
        for _, fn in ipairs({ KEY_FILE, KEY_FILE_ALT }) do
            if _is(fn) then
                local ok, c = pcall(_rd, fn)
                if ok and trim(c) ~= "" then return trim(c) end
            end
        end
    end
    return ""
end

local function resolveScriptId()
    if game.PlaceId == RANKED_PLACE_ID and POLSEC_RANKED_SCRIPT_ID ~= "" and POLSEC_RANKED_SCRIPT_ID ~= "RANKED_SCRIPT_ID" then
        return POLSEC_RANKED_SCRIPT_ID
    end
    return POLSEC_MAIN_SCRIPT_ID
end

local _sdkLib = nil
local function getSdk()
    if _sdkLib then return _sdkLib end
    local okG, sdkSrc = pcall(function() return game:HttpGet("https://api.polsec.net/sdk", true) end)
    if not okG or type(sdkSrc) ~= "string" or #sdkSrc == 0 then return nil end
    if type(_ls) ~= "function" then return nil end
    local fn = _ls(sdkSrc, "=polsec_sdk")
    if type(fn) ~= "function" then return nil end
    local okR, lib = pcall(fn)
    if okR and type(lib) == "table" and type(lib.check_key) == "function" then
        _sdkLib = lib
        return lib
    end
    return nil
end

local STATUS_MSG = {
    invalid_key = "Invalid license key",
    key_expired = "Key expired — renew or get a new key",
    invalid_fingerprint = "HWID mismatch (Reset HWID in Discord Bot)",
    invalid_script_id = "PolSec Script ID invalid / not configured",
    key_blacklisted = "Key is blacklisted",
    error = "PolSec API check error",
}

local function _collectRoots()
    local roots = {}
    pcall(function() if type(gethui) == "function" then table.insert(roots, gethui()) end end)
    pcall(function()
        local cg = game:GetService("CoreGui")
        local t = Instance.new("Folder"); t.Parent = cg; t:Destroy()
        table.insert(roots, cg)
    end)
    pcall(function()
        local lp = Players.LocalPlayer
        local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
        if pg then table.insert(roots, pg) end
    end)
    return roots
end

local function _findMountedMainUi()
    for _, r in ipairs(_collectRoots()) do
        for _, nm in ipairs({ "DwagUI_Main", "Dwag_KeyExpiryWarn", "Dwag_RankedFarmHUD" }) do
            local obj = r:FindFirstChild(nm)
            if obj then return obj end
        end
    end
    return nil
end

local function _destroyExistingLoaders()
    for _, r in ipairs(_collectRoots()) do
        for _, ch in ipairs(r:GetChildren()) do
            if type(ch.Name) == "string" and (ch.Name:sub(1, 24) == "DwagObsidianLoaderPolSec" or ch.Name:sub(1, 18) == "DwagPolSecLoading_") then
                pcall(function() ch:Destroy() end)
            end
        end
    end
end

local function _createAnimatedSpinner(parent, pos, sz)
    local ring = mk("Frame", {
        Size = UDim2.fromOffset(sz, sz),
        Position = pos,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
    local track = mk("UIStroke", {
        Color = Color3.fromRGB(58, 22, 30),
        Thickness = 2.4,
        Transparency = 0.25,
    }, ring)
    local arc = mk("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, ring)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, arc)
    local arcStroke = mk("UIStroke", {
        Color = Color3.fromRGB(235, 36, 62),
        Thickness = 2.6,
    }, arc)
    local grad = mk("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.35, 0.15),
            NumberSequenceKeypoint.new(0.6, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, arcStroke)
    local coreDot = mk("Frame", {
        Size = UDim2.fromOffset(math.max(4, math.floor(sz * 0.28)), math.max(4, math.floor(sz * 0.28))),
        Position = UDim2.new(0.5, -math.floor(sz * 0.14), 0.5, -math.floor(sz * 0.14)),
        BackgroundColor3 = Color3.fromRGB(255, 64, 88),
        BorderSizePixel = 0,
    }, ring)
    mk("UICorner", { CornerRadius = UDim.new(1, 0) }, coreDot)
    return ring, grad, coreDot, track
end

local function _startLoadingPill(parGui)
    if not parGui then return nil end
    local startClk = os.clock()
    local lGui = mk("ScreenGui", {
        Name = "DwagPolSecLoading_" .. math.random(1000, 9999),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 150,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parGui)

    local pill = mk("Frame", {
        AnchorPoint = Vector2.new(0.5, 0),
        Size = UDim2.fromOffset(296, 56),
        Position = UDim2.new(0.5, 0, 0, 16),
        BackgroundColor3 = Color3.fromRGB(11, 8, 10),
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, lGui)
    mk("UICorner", { CornerRadius = UDim.new(0, 10) }, pill)
    mk("UIStroke", { Color = Color3.fromRGB(115, 22, 34), Thickness = 1.3 }, pill)

    local _, spinGrad, coreDot = _createAnimatedSpinner(pill, UDim2.fromOffset(14, 14), 24)
    local titleLbl = mk("TextLabel", {
        Size = UDim2.new(1, -108, 0, 16),
        Position = UDim2.fromOffset(48, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBlack,
        Text = "DWAGCOMMUNITY",
        TextColor3 = Color3.fromRGB(244, 238, 240),
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, pill)
    local timeLbl = mk("TextLabel", {
        Size = UDim2.fromOffset(52, 16),
        Position = UDim2.new(1, -62, 0, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        Text = "0.0s",
        TextColor3 = Color3.fromRGB(155, 136, 142),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, pill)
    local statusLbl = mk("TextLabel", {
        Size = UDim2.new(1, -60, 0, 15),
        Position = UDim2.fromOffset(48, 27),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "Initializing loader...",
        TextColor3 = Color3.fromRGB(224, 194, 200),
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, pill)

    local progBg = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 3),
        Position = UDim2.new(0, 0, 1, -3),
        BackgroundColor3 = Color3.fromRGB(28, 16, 20),
        BorderSizePixel = 0,
    }, pill)
    local progFill = mk("Frame", {
        Size = UDim2.new(0.15, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(225, 28, 52),
        BorderSizePixel = 0,
    }, progBg)

    local alive = true
    local rot = 0
    local spinConn = RunService.RenderStepped:Connect(function(dt)
        if not alive or not lGui.Parent then return end
        rot = (rot + (dt or 0.016) * 320) % 360
        spinGrad.Rotation = rot
        timeLbl.Text = string.format("%.1fs", math.max(0, os.clock() - startClk))
        local pulse = 0.5 + 0.5 * math.sin(os.clock() * 6)
        coreDot.BackgroundTransparency = 0.15 + pulse * 0.45
    end)

    return {
        setStatus = function(txt, pct)
            if statusLbl and statusLbl.Parent and type(txt) == "string" then
                statusLbl.Text = txt
            end
            if type(pct) == "number" and progFill and progFill.Parent then
                pcall(function()
                    TweenService:Create(progFill, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(math.clamp(pct, 0.05, 1), 0, 1, 0),
                    }):Play()
                end)
            end
        end,
        finish = function(okTxt)
            if okTxt and statusLbl and statusLbl.Parent then
                statusLbl.Text = okTxt
                statusLbl.TextColor3 = Color3.fromRGB(108, 232, 152)
                if progFill and progFill.Parent then
                    pcall(function()
                        progFill.BackgroundColor3 = Color3.fromRGB(88, 224, 132)
                        progFill.Size = UDim2.new(1, 0, 1, 0)
                    end)
                end
                task.wait(0.22)
            end
            alive = false
            if spinConn then pcall(function() spinConn:Disconnect() end) end
            if lGui and lGui.Parent then pcall(function() lGui:Destroy() end) end
        end,
    }
end

local par = _collectRoots()[1]
_destroyExistingLoaders()

local function runLoader(k, onStatus)
    k = trim(k)
    if k == "" then return false, "Empty key" end
    local sid = resolveScriptId()
    if sid == "" or sid == "MAIN_SCRIPT_ID" or sid == "RANKED_SCRIPT_ID" then
        return false, "Set POLSEC_MAIN_SCRIPT_ID first"
    end

    if onStatus then pcall(onStatus, "Checking license key...", 0.22) end
    local lib = getSdk()
    if lib then
        lib.script_id = sid
        local okChk, res = pcall(lib.check_key, k)
        if okChk and type(res) == "table" then
            if res.status ~= "key_valid" then
                if res.status == "invalid_key" or res.status == "key_expired" or res.status == "key_blacklisted" then
                    clearKey()
                end
                local msg = STATUS_MSG[res.status] or tostring(res.status)
                if res.status == "key_blacklisted" and type(res.user) == "table" and res.user.blacklist_reason then
                    msg = msg .. ": " .. tostring(res.user.blacklist_reason)
                end
                return false, msg
            end
            if type(res.user) == "table" then
                env.DWAG_POLSEC_ADKEY = (res.user.ad_key == true)
                env.DWAG_POLSEC_NOTE = tostring(res.user.note or "")
                env.DWAG_POLSEC_EXPIRES = res.user.key_expires
                env.DWAG_POLSEC_KEY = k
            end
        end
    end

    saveKey(k)
    if onStatus then pcall(onStatus, "Downloading script runtime...", 0.45) end
    local loaderUrl = string.format("https://api.polsec.net/loader/%s/%s", POLSEC_PROJECT_ID, sid)
    local okG, body = pcall(function() return game:HttpGet(loaderUrl, true) end)
    if not okG or type(body) ~= "string" or #body == 0 then
        return false, "Failed to fetch PolSec loader"
    end
    if type(_ls) ~= "function" then return false, "No loadstring" end
    local fn, err = _ls(body, "=polsec_loader")
    if type(fn) ~= "function" then return false, tostring(err) end

    if onStatus then pcall(onStatus, "Authenticating with PolSec...", 0.68) end
    local prevSid = _G.__dwag_session_id
    local prevUi = _findMountedMainUi()
    local done, okRun, rErr = false, false, nil
    task.spawn(function()
        okRun, rErr = pcall(fn)
        done = true
    end)

    local handoffAt = nil
    local deadline = os.clock() + 30
    while os.clock() < deadline do
        if not handoffAt and _G.__dwag_session_id ~= nil and _G.__dwag_session_id ~= prevSid then
            handoffAt = os.clock()
            if onStatus then pcall(onStatus, "Loading dwagcommunity UI...", 0.88) end
        end
        if handoffAt then
            local curUi = _findMountedMainUi()
            if (curUi ~= nil and curUi ~= prevUi) or (os.clock() - handoffAt) >= 6.0 then
                return true
            end
        end
        if done then
            if okRun then
                return true
            end
            local sErr = tostring(rErr):lower()
            if sErr:find("key") or sErr:find("invalid") or sErr:find("expired") or sErr:find("hwid") or sErr:find("blacklist") then
                clearKey()
            end
            return false, tostring(rErr)
        end
        task.wait(0.08)
    end
    if handoffAt or (_G.__dwag_session_id ~= nil and _G.__dwag_session_id ~= prevSid) then
        return true
    end
    return false, "Loader timeout (PolSec did not start)"
end

local initErrMsg = nil
local k0 = savedKey()
if k0 ~= "" then
    local pill = _startLoadingPill(par)
    local okAuto, errAuto = runLoader(k0, function(msg, pct)
        if pill then pill.setStatus(msg, pct) end
    end)
    if okAuto then
        if pill then pill.finish("Ready!") end
        return
    end
    if pill then pill.finish(nil) end
    initErrMsg = tostring(errAuto or "Saved key invalid")
end

local gui = mk("ScreenGui", { Name = "DwagObsidianLoaderPolSec_" .. math.random(1000, 9999), ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, par)
mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0 }, gui)
local card = mk("Frame", { Size = UDim2.fromOffset(360, 212), Position = UDim2.new(0.5, -180, 0.5, -106), BackgroundColor3 = Color3.fromRGB(10, 7, 9), BorderSizePixel = 0, ClipsDescendants = true }, gui)
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
mk("UIStroke", { Color = Color3.fromRGB(95, 18, 26), Thickness = 1.4 }, card)

local hdr = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Color3.fromRGB(15, 9, 12), BorderSizePixel = 0 }, card)
mk("UICorner", { CornerRadius = UDim.new(0, 10) }, hdr)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Color3.fromRGB(52, 22, 28), BorderSizePixel = 0 }, hdr)
mk("TextLabel", { Size = UDim2.new(1, -50, 0, 22), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "DWAGCOMMUNITY", TextColor3 = Color3.fromRGB(242, 236, 238), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left }, hdr)
mk("TextLabel", { Size = UDim2.new(1, -50, 0, 14), Position = UDim2.fromOffset(14, 27), BackgroundTransparency = 1, Font = Enum.Font.SourceSansItalic, Text = "\"became a yin in a world of yang's\"", TextColor3 = Color3.fromRGB(165, 145, 150), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left }, hdr)

local cls = mk("TextButton", { Size = UDim2.fromOffset(26, 26), Position = UDim2.new(1, -36, 0, 11), BackgroundColor3 = Color3.fromRGB(18, 11, 14), Font = Enum.Font.GothamBold, Text = "X", TextColor3 = Color3.fromRGB(165, 145, 150), TextSize = 12, AutoButtonColor = false }, hdr)
mk("UICorner", { CornerRadius = UDim.new(0, 6) }, cls)

local spinRing, spinGrad, spinDot = _createAnimatedSpinner(hdr, UDim2.new(1, -66, 0, 14), 20)
spinRing.Visible = false

local st = mk("TextLabel", { Size = UDim2.new(1, -28, 0, 18), Position = UDim2.fromOffset(14, 58), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = initErrMsg or "Key Access Required", TextColor3 = initErrMsg and Color3.fromRGB(255, 68, 86) or Color3.fromRGB(165, 145, 150), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
local box = mk("TextBox", { Size = UDim2.new(1, -28, 0, 38), Position = UDim2.fromOffset(14, 84), BackgroundColor3 = Color3.fromRGB(22, 14, 17), Font = Enum.Font.GothamSemibold, PlaceholderText = "Paste license key...", PlaceholderColor3 = Color3.fromRGB(115, 96, 102), Text = "", TextColor3 = Color3.fromRGB(242, 236, 238), TextSize = 13, ClearTextOnFocus = false }, card)
mk("UICorner", { CornerRadius = UDim.new(0, 7) }, box)
mk("UIStroke", { Color = Color3.fromRGB(52, 22, 28), Thickness = 1 }, box)

local bGet = mk("TextButton", { Size = UDim2.new(0.46, -16, 0, 36), Position = UDim2.fromOffset(14, 134), BackgroundColor3 = Color3.fromRGB(18, 11, 14), Font = Enum.Font.GothamBold, Text = "Get Key", TextColor3 = Color3.fromRGB(242, 236, 238), TextSize = 12, AutoButtonColor = false }, card)
mk("UICorner", { CornerRadius = UDim.new(0, 7) }, bGet)
mk("UIStroke", { Color = Color3.fromRGB(95, 18, 26), Thickness = 1 }, bGet)

local bGo = mk("TextButton", { Size = UDim2.new(0.54, -18, 0, 36), Position = UDim2.new(0.46, 4, 0, 134), BackgroundColor3 = Color3.fromRGB(190, 18, 34), Font = Enum.Font.GothamBold, Text = "Verify & Load", TextColor3 = Color3.new(1, 1, 1), TextSize = 13, AutoButtonColor = false }, card)
mk("UICorner", { CornerRadius = UDim.new(0, 7) }, bGo)

mk("TextLabel", { Size = UDim2.new(1, -28, 0, 16), Position = UDim2.fromOffset(14, 182), BackgroundTransparency = 1, Font = Enum.Font.Gotham, Text = "Obsidian Red Luxe • PolSec", TextColor3 = Color3.fromRGB(115, 96, 102), TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, card)

local progTrack = mk("Frame", { Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3), BackgroundColor3 = Color3.fromRGB(26, 15, 19), BorderSizePixel = 0, Visible = false }, card)
local progFill = mk("Frame", { Size = UDim2.new(0.1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(220, 26, 48), BorderSizePixel = 0 }, progTrack)

local busy = false
local cardSpinConn = nil
local function setCardLoading(active)
    spinRing.Visible = active
    progTrack.Visible = active
    if active then
        local rot, startedAt = 0, os.clock()
        if cardSpinConn then pcall(function() cardSpinConn:Disconnect() end) end
        cardSpinConn = RunService.RenderStepped:Connect(function(dt)
            if not gui or not gui.Parent then
                if cardSpinConn then pcall(function() cardSpinConn:Disconnect() end); cardSpinConn = nil end
                return
            end
            rot = (rot + (dt or 0.016) * 320) % 360
            spinGrad.Rotation = rot
            spinDot.BackgroundTransparency = 0.15 + (0.5 + 0.5 * math.sin(os.clock() * 6)) * 0.45
            bGo.Text = string.format("Loading %.1fs", os.clock() - startedAt)
        end)
    else
        if cardSpinConn then pcall(function() cardSpinConn:Disconnect() end); cardSpinConn = nil end
    end
end

cls.MouseButton1Click:Connect(function()
    setCardLoading(false)
    gui:Destroy()
end)
bGet.MouseButton1Click:Connect(function()
    if type(_cp) == "function" then
        pcall(_cp, KEY_URL)
        st.Text, st.TextColor3 = "Copied key link", Color3.fromRGB(88, 224, 132)
    else
        st.Text, st.TextColor3 = KEY_URL, Color3.fromRGB(245, 190, 80)
    end
end)

bGo.MouseButton1Click:Connect(function()
    if busy then return end
    local k = trim(box.Text)
    if k == "" then st.Text, st.TextColor3 = "Enter key first", Color3.fromRGB(255, 46, 62); return end
    busy = true
    setCardLoading(true)
    st.Text, st.TextColor3 = "Authenticating...", Color3.fromRGB(245, 190, 80)
    task.spawn(function()
        local ok, err = runLoader(k, function(msg, pct)
            if st and st.Parent and type(msg) == "string" then
                st.Text = msg
            end
            if type(pct) == "number" and progFill and progFill.Parent then
                pcall(function()
                    TweenService:Create(progFill, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(math.clamp(pct, 0.05, 1), 0, 1, 0),
                    }):Play()
                end)
            end
        end)
        setCardLoading(false)
        if ok then
            if gui and gui.Parent then gui:Destroy() end
        else
            busy = false
            bGo.Text = "Verify & Load"
            st.Text, st.TextColor3 = tostring(err), Color3.fromRGB(255, 46, 62)
        end
    end)
end)

card.BackgroundTransparency = 0.2
TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { BackgroundTransparency = 0 }):Play()
