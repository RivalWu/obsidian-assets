do
    if not game:IsLoaded() then
        pcall(function() game.Loaded:Wait() end)
    end

    local LOADER_URL  = "https://flowauth.net/v1/loaders/dwagcommunity_vd.lua"
    local GET_KEY_URL = "https://flowauth.net/reward/94322ab14131105e073c84ccdbb7fd01"
    local DISCORD_URL = "https://discord.gg/X2drRQh6gn"
    local KEY_FILE    = "dwagcommunity_flowauth_key.txt"
    local PEND_FILE   = "dwagcommunity_flowauth_pending.txt"
    local CACHE_MIGR_FLAG = "dwag_legacy_migr_v1.flag"

    -- Prevent overlapping duplicate executions while downloading / authenticating
    do
        local g = (type(getgenv) == "function" and getgenv()) or _G
        local nowClk = os.clock()
        if g.__dwag_loader_busy and (nowClk - (g.__dwag_loader_busy_at or 0)) < 45 then
            pcall(function()
                warn("[dwagcommunity] Loader is already running. Please wait...")
                game:GetService("StarterGui"):SetCore("SendNotification", {
                    Title = "dwagcommunity",
                    Text = "Loader is already running, please wait...",
                    Duration = 4,
                })
            end)
            return
        end
        g.__dwag_loader_busy = true
        g.__dwag_loader_busy_at = nowClk
    end

    local function releaseLoaderLock()
        pcall(function()
            local g = (type(getgenv) == "function" and getgenv()) or _G
            g.__dwag_loader_busy = false
        end)
    end

    local function freeLoaderBuffers()
        pcall(function()
            _G._bsdata0 = nil
            if type(getgenv) == "function" then
                local g = getgenv()
                if type(g) == "table" then g._bsdata0 = nil end
            end
        end)
    end

    local function sweepScriptGarbage()
        pcall(function()
            local g = (type(getgenv) == "function" and getgenv()) or _G
            local prevCleanup = (type(_G.__dwag_cleanup) == "function" and _G.__dwag_cleanup)
                or (type(g) == "table" and type(g.__dwag_cleanup) == "function" and g.__dwag_cleanup)
            if prevCleanup then pcall(prevCleanup) end
            _G.__dwag_session_id = nil
            if type(g) == "table" then g.__dwag_session_id = nil end
        end)
        freeLoaderBuffers()
        pcall(function()
            local clearDraw = cleardrawcache or (type(getgenv) == "function" and getgenv().cleardrawcache)
            if type(clearDraw) == "function" then pcall(clearDraw) end
        end)
        local function isDwagName(n)
            if type(n) ~= "string" then return false end
            return n:sub(1, 4) == "Dwag" or n:sub(1, 4) == "dwag" or n == "CursorGui"
        end
        local containers = {}
        pcall(function() if type(gethui) == "function" then local h = gethui(); if h then containers[#containers + 1] = h end end end)
        pcall(function() local cg = game:GetService("CoreGui"); if cg then containers[#containers + 1] = cg end end)
        pcall(function()
            local lp = game:GetService("Players").LocalPlayer
            local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
            if pg then containers[#containers + 1] = pg end
        end)
        for _, c in ipairs(containers) do
            pcall(function()
                for _, ch in ipairs(c:GetChildren()) do
                    if isDwagName(ch.Name) then pcall(function() ch:Destroy() end) end
                end
            end)
        end
        pcall(function()
            for _, ch in ipairs(workspace:GetChildren()) do
                if isDwagName(ch.Name) then pcall(function() ch:Destroy() end) end
            end
        end)
        pcall(function()
            for _, ch in ipairs(game:GetService("Lighting"):GetChildren()) do
                if isDwagName(ch.Name) then pcall(function() ch:Destroy() end) end
            end
        end)
    end

    sweepScriptGarbage()

    local function trim(s)
        if type(s) ~= "string" then return "" end
        return (s:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function safeRead(p)
        if type(isfile) == "function" and type(readfile) == "function" then
            local okE, ex = pcall(isfile, p)
            if okE and ex then
                local okR, data = pcall(readfile, p)
                if okR and type(data) == "string" then return trim(data) end
            end
        end
        return ""
    end

    local function safeWrite(p, content)
        if type(writefile) == "function" then
            pcall(writefile, p, tostring(content or ""))
        end
    end

    local function safeDelete(p)
        if type(isfile) == "function" then
            local okE, ex = pcall(isfile, p)
            if not (okE and ex) then return end
        end
        if type(delfile) == "function" then
            pcall(delfile, p)
        elseif type(writefile) == "function" then
            pcall(writefile, p, "")
        end
    end

    local function nowSec()
        local okT, t = pcall(os.time)
        return (okT and type(t) == "number") and t or math.floor(os.clock())
    end

    local function isExplicitAuthReject(errMsg)
        local s = tostring(errMsg or ""):lower()
        return (s:find("invalid") or s:find("expired") or s:find("revoked")
            or s:find("blacklist") or s:find("banned")) and true or false
    end

    local function httpGetWithRetry(url, attempts)
        local tries = attempts or 3
        local reqFn = http_request or request or (http and http.request) or (syn and syn.request)
        local lastErr = "HTTP failed"
        local hasSpawn = (type(task) == "table" and type(task.spawn) == "function" and type(task.wait) == "function")
        for i = 1, tries do
            if hasSpawn and type(reqFn) == "function" then
                -- Staggered race: try reqFn first (avoids double-hitting FlowAuth Free plan); fall back to game:HttpGet only if reqFn fails or stalls >1.5s
                local doneFlag, winnerBody, errMsg, fallbackStarted = false, nil, nil, false
                local function finish(ok, body, err)
                    if doneFlag then return end
                    if ok and type(body) == "string" and #body > 0 then
                        doneFlag = true
                        winnerBody = body
                    elseif err then
                        errMsg = err
                    end
                end
                local function startHttpGet()
                    if doneFlag or fallbackStarted then return end
                    fallbackStarted = true
                    task.spawn(function()
                        local okG, body = pcall(function() return game:HttpGet(url) end)
                        if okG and type(body) == "string" and #body > 0 then
                            finish(true, body)
                        elseif not okG then
                            finish(false, nil, tostring(body))
                        end
                    end)
                end
                task.spawn(function()
                    local okR, res = pcall(reqFn, { Url = url, Method = "GET", Headers = { ["User-Agent"] = "Roblox/WinInet" } })
                    if okR and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
                        local sc = tonumber(res.StatusCode or res.status or 200)
                        if not sc or (sc >= 200 and sc < 300) then
                            finish(true, res.Body)
                            return
                        end
                        finish(false, nil, "HTTP " .. tostring(sc))
                    elseif not okR then
                        finish(false, nil, tostring(res))
                    end
                    startHttpGet()
                end)
                local startClk = os.clock()
                local deadline = startClk + 12
                while not doneFlag and os.clock() < deadline do
                    if (not fallbackStarted) and (os.clock() - startClk) >= 1.5 then
                        startHttpGet()
                    end
                    task.wait(0.05)
                end
                if doneFlag and type(winnerBody) == "string" and #winnerBody > 0 then
                    return true, winnerBody
                end
                lastErr = errMsg or "Request timed out"
            else
                if type(reqFn) == "function" then
                    local okR, res = pcall(reqFn, { Url = url, Method = "GET", Headers = { ["User-Agent"] = "Roblox/WinInet" } })
                    if okR and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
                        local sc = tonumber(res.StatusCode or res.status or 200)
                        if not sc or (sc >= 200 and sc < 300) then
                            return true, res.Body
                        end
                        lastErr = "HTTP " .. tostring(sc)
                    elseif not okR then
                        lastErr = tostring(res)
                    end
                end
                local okG, body = pcall(function() return game:HttpGet(url) end)
                if okG and type(body) == "string" and #body > 0 then
                    return true, body
                elseif not okG then
                    lastErr = tostring(body)
                end
            end
            if i < tries then
                pcall(function() task.wait(0.5 * i) end)
            end
        end
        return false, lastErr
    end

    local function runFlowAuthProject(key, nextPendStr)
        key = trim(key)
        if key ~= "" then
            safeWrite(KEY_FILE, key)
            safeWrite(PEND_FILE, nextPendStr or ("1|" .. tostring(nowSec())))
        else
            safeDelete(PEND_FILE)
        end
        pcall(function()
            local keyVal = (key ~= "" and key or nil)
            if type(getgenv) == "function" then getgenv().script_key = keyVal end
            script_key = keyVal
        end)
        if type(isfile) == "function" and type(delfile) == "function" and safeRead(CACHE_MIGR_FLAG) == "" then
            pcall(function()
                if isfile("ui_atlas_cache.bin") then delfile("ui_atlas_cache.bin") end
            end)
            safeWrite(CACHE_MIGR_FLAG, "1")
        end
        local okFetch, src = httpGetWithRetry(LOADER_URL, 3)
        if not okFetch or type(src) ~= "string" or src == "" then
            safeDelete(PEND_FILE)
            return false, "Failed to download FlowAuth loader (" .. tostring(src) .. ")"
        end
        if key == "" then
            -- Bail out before executing FlowAuth runtime when Keyless is disabled so
            -- non-keyed users open the Key Box immediately without triggering `premium_required`.
            if src:find("local%s+keyless%s*=%s*false") or not src:find("local%s+keyless%s*=%s*true") then
                src = nil
                safeDelete(PEND_FILE)
                return false, "Key required"
            end
        end
        local fn, compErr = loadstring(src)
        src = nil
        if type(fn) ~= "function" then
            safeDelete(PEND_FILE)
            return false, "Failed to compile loader: " .. tostring(compErr)
        end
        local passArg = (key ~= "" and key or nil)
        local okRun, runErr = pcall(fn, passArg)
        fn = nil
        freeLoaderBuffers()
        if not okRun then
            local errStr = tostring(runErr)
            safeDelete(PEND_FILE)
            if key ~= "" and (isExplicitAuthReject(errStr) or errStr:lower():find("hwid")) then
                safeDelete(KEY_FILE)
                pcall(function()
                    if type(getgenv) == "function" then getgenv().script_key = nil end
                    script_key = nil
                end)
            end
            return false, errStr
        end
        safeDelete(PEND_FILE)
        return true, nil
    end

    local resetNotice = false
    local forceReset = false
    pcall(function()
        forceReset = (type(getgenv) == "function" and getgenv().DWAG_RESET_KEY == true) or (_G.DWAG_RESET_KEY == true)
        if forceReset then
            if type(getgenv) == "function" then
                getgenv().DWAG_RESET_KEY = false
                getgenv().script_key = nil
            end
            _G.DWAG_RESET_KEY = false
            script_key = nil
            safeDelete(KEY_FILE)
            safeDelete(PEND_FILE)
            resetNotice = true
        end
    end)

    -- 1. Cek jika user sudah isi script_key manual sebelum menjalankan loader
    local envKey = ""
    if not forceReset then
        pcall(function()
            local gk = (type(getgenv) == "function" and getgenv().script_key) or script_key
            envKey = trim(gk)
        end)
    end
    local function notifyLegacyMoved()
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "DWAGCOMMUNITY Migrated!",
                Text = "Get the NEW script (+ 16h Free Trial) in Discord: discord.gg/X2drRQh6gn",
                Duration = 10,
            })
        end)
    end

    if envKey ~= "" and #envKey <= 512 then
        local okRun = runFlowAuthProject(envKey)
        if okRun then notifyLegacyMoved(); releaseLoaderLock(); return end
    end

    -- 2. Check saved key directly, or auto-probe Keyless mode when no key is available.
    -- KEY_FILE is only cleared when FlowAuth explicitly rejects the key (invalid/expired/revoked/banned/hwid).
    local expiredNotice = false
    local networkErrNotice = nil
    local rawPend = safeRead(PEND_FILE)
    if rawPend ~= "" then
        safeDelete(PEND_FILE)
    end
    local savedKey = safeRead(KEY_FILE)
    if (not forceReset) and savedKey ~= "" and #savedKey >= 6 and #savedKey <= 512 then
        local okRun, runErr = runFlowAuthProject(savedKey, "1|" .. tostring(nowSec()))
        if okRun then notifyLegacyMoved(); releaseLoaderLock(); return end
        local eLow = tostring(runErr or ""):lower()
        if isExplicitAuthReject(runErr) or eLow:find("hwid") then
            expiredNotice = true
            savedKey = ""
            -- If FlowAuth switched to Keyless while user had an old expired key, still let them in automatically:
            local okKeyless = runFlowAuthProject("")
            if okKeyless then notifyLegacyMoved(); releaseLoaderLock(); return end
        else
            networkErrNotice = tostring(runErr or "Connection / compile failed")
        end
    elseif not forceReset then
        -- Auto-detect Keyless mode from FlowAuth without popping up Key Box first:
        local okKeyless, klErr = runFlowAuthProject("")
        if okKeyless then notifyLegacyMoved(); releaseLoaderLock(); return end
        local klLow = tostring(klErr or ""):lower()
        if klLow:find("download") or klLow:find("timed out") or klLow:find("http") or klLow:find("compile") then
            networkErrNotice = tostring(klErr)
        end
    end

    -- 3. Tampilkan Key Box (Obsidian Red Luxe)
    local Players = game:GetService("Players")
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")

    local FONTS = {
        Title = Enum.Font.GothamBlack,
        Bold  = Enum.Font.GothamBold,
        Semi  = Enum.Font.GothamSemibold,
        Body  = Enum.Font.Gotham,
        Quote = Enum.Font.SourceSansItalic,
    }

    local THEME = {
        Bg          = Color3.fromRGB(10, 7, 9),
        BgElevated  = Color3.fromRGB(18, 11, 14),
        BgHeader    = Color3.fromRGB(15, 9, 12),
        InputBg     = Color3.fromRGB(22, 14, 17),
        InputFocus  = Color3.fromRGB(28, 16, 20),
        Stroke      = Color3.fromRGB(95, 18, 26),
        StrokeDim   = Color3.fromRGB(52, 22, 28),
        Accent      = Color3.fromRGB(190, 18, 34),
        AccentDark  = Color3.fromRGB(125, 12, 24),
        AccentHi    = Color3.fromRGB(255, 46, 62),
        Text        = Color3.fromRGB(242, 236, 238),
        TextMuted   = Color3.fromRGB(165, 145, 150),
        TextDim     = Color3.fromRGB(115, 96, 102),
        Success     = Color3.fromRGB(88, 224, 132),
        Warning     = Color3.fromRGB(245, 190, 80),
    }

    local function make(class, props, parent)
        local inst = Instance.new(class)
        for k, v in pairs(props) do inst[k] = v end
        inst.Parent = parent
        return inst
    end

    local function tween(inst, duration, props, style, dir)
        local t = TweenService:Create(inst, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
        t:Play()
        return t
    end

    local targetParent = nil
    pcall(function() if type(gethui) == "function" then targetParent = gethui() end end)
    if not targetParent and syn and syn.protect_gui then
        pcall(function() targetParent = game:GetService("CoreGui") end)
    end
    if not targetParent then
        pcall(function()
            local cg = game:GetService("CoreGui")
            local probe = Instance.new("Folder"); probe.Parent = cg; probe:Destroy()
            targetParent = cg
        end)
    end
    if not targetParent then
        local lp = Players.LocalPlayer or Players.PlayerAdded:Wait()
        targetParent = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 10))
    end
    if not targetParent then releaseLoaderLock(); return end

    local gui = make("ScreenGui", {
        Name = "RobloxGuiPrompt_" .. tostring(math.random(1000, 9999)),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
    gui.Parent = targetParent

    local backdrop = make("Frame", {
        Name = "Backdrop",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(4, 2, 3),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, gui)

    local main = make("Frame", {
        Name = "MainCard",
        Size = UDim2.fromOffset(420, 368),
        Position = UDim2.new(0.5, 0, 0.5, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = THEME.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    make("UICorner", { CornerRadius = UDim.new(0, 16) }, main)
    local mainScale = make("UIScale", { Scale = 0.92 }, main)

    make("UIGradient", {
        Rotation = 135,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 12, 16)),
            ColorSequenceKeypoint.new(0.45, THEME.Bg),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 8, 11)),
        }),
    }, main)

    local mainStroke = make("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = 1.4,
        Transparency = 0.15,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, main)
    make("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.AccentHi),
            ColorSequenceKeypoint.new(0.4, THEME.Stroke),
            ColorSequenceKeypoint.new(1, THEME.StrokeDim),
        }),
    }, mainStroke)

    local topGlow = make("Frame", {
        Name = "TopGlow",
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, main)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Bg),
            ColorSequenceKeypoint.new(0.25, THEME.Accent),
            ColorSequenceKeypoint.new(0.5, THEME.AccentHi),
            ColorSequenceKeypoint.new(0.75, THEME.Accent),
            ColorSequenceKeypoint.new(1, THEME.Bg),
        }),
    }, topGlow)

    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 42),
        Position = UDim2.fromOffset(0, 2),
        BackgroundColor3 = THEME.BgHeader,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, main)

    local badge = make("Frame", {
        Size = UDim2.fromOffset(124, 22),
        Position = UDim2.new(0, 22, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = THEME.BgElevated,
        BorderSizePixel = 0,
    }, header)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, badge)
    make("UIStroke", { Color = THEME.StrokeDim, Thickness = 1 }, badge)

    local badgeDot = make("Frame", {
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 9, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = THEME.AccentHi,
        BorderSizePixel = 0,
    }, badge)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, badgeDot)

    make("TextLabel", {
        Size = UDim2.new(1, -22, 1, 0),
        Position = UDim2.fromOffset(20, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Semi,
        Text = "PRIVATE ACCESS",
        TextSize = 10,
        TextColor3 = THEME.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, badge)

    local closeBtn = make("TextButton", {
        Name = "CloseButton",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -20, 0.5, 0),
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundColor3 = THEME.BgElevated,
        BackgroundTransparency = 0.3,
        Font = FONTS.Bold,
        Text = "X",
        TextSize = 12,
        TextColor3 = THEME.TextDim,
        AutoButtonColor = false,
    }, header)
    make("UICorner", { CornerRadius = UDim.new(0, 7) }, closeBtn)
    local closeStroke = make("UIStroke", { Color = THEME.StrokeDim, Thickness = 1 }, closeBtn)

    make("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = THEME.StrokeDim,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, header)

    local titleLabel = make("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -44, 0, 32),
        Position = UDim2.fromOffset(22, 56),
        BackgroundTransparency = 1,
        Font = FONTS.Title,
        Text = "DWAGCOMMUNITY",
        TextSize = 21,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, main)
    make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Text),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 190, 196)),
            ColorSequenceKeypoint.new(1, THEME.AccentHi),
        }),
    }, titleLabel)

    local quoteBox = make("Frame", {
        Name = "QuoteBox",
        Size = UDim2.new(1, -44, 0, 24),
        Position = UDim2.fromOffset(22, 92),
        BackgroundTransparency = 1,
    }, main)

    local quoteBar = make("Frame", {
        Size = UDim2.new(0, 2, 0, 16),
        Position = UDim2.new(0, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = THEME.Accent,
        BorderSizePixel = 0,
    }, quoteBox)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, quoteBar)

    make("TextLabel", {
        Name = "Quote",
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Quote,
        Text = '"became a yin in a world of yang\'s"',
        TextSize = 15,
        TextColor3 = THEME.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, quoteBox)

    local divider = make("Frame", {
        Size = UDim2.new(1, -44, 0, 1),
        Position = UDim2.fromOffset(22, 128),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
    }, main)
    make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, THEME.Accent),
            ColorSequenceKeypoint.new(0.45, THEME.StrokeDim),
            ColorSequenceKeypoint.new(1, THEME.Bg),
        }),
    }, divider)

    local migrBanner = make("TextButton", {
        Name = "MigrationBanner",
        Size = UDim2.new(1, -44, 0, 36),
        Position = UDim2.fromOffset(22, 138),
        BackgroundColor3 = Color3.fromRGB(28, 22, 46),
        Text = "",
        AutoButtonColor = false,
        ZIndex = 5,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 9) }, migrBanner)
    make("UIStroke", { Color = Color3.fromRGB(88, 101, 242), Thickness = 1.2, Transparency = 0.2 }, migrBanner)
    make("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(10, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Bold,
        Text = "MOVED! Tap to join Discord for NEW Script + 16h Free Trial",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(190, 200, 255),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
    }, migrBanner)

    make("TextLabel", {
        Size = UDim2.new(0.5, -22, 0, 16),
        Position = UDim2.fromOffset(22, 184),
        BackgroundTransparency = 1,
        Font = FONTS.Semi,
        Text = "LEGACY ACCESS KEY",
        TextSize = 11,
        TextColor3 = THEME.TextDim,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, main)

    make("TextLabel", {
        Size = UDim2.new(0.5, -22, 0, 16),
        Position = UDim2.new(0.5, 0, 0, 184),
        BackgroundTransparency = 1,
        Font = FONTS.Body,
        Text = "UPDATED IN DISCORD",
        TextSize = 10,
        TextColor3 = THEME.Warning,
        TextTransparency = 0.15,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, main)

    local inputBasePos = UDim2.fromOffset(22, 204)
    local inputWrap = make("Frame", {
        Name = "InputWrapper",
        Size = UDim2.new(1, -44, 0, 42),
        Position = inputBasePos,
        BackgroundColor3 = THEME.InputBg,
        BorderSizePixel = 0,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 10) }, inputWrap)
    local inputStroke = make("UIStroke", {
        Color = THEME.StrokeDim,
        Thickness = 1.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inputWrap)

    local keyPrefix = make("TextLabel", {
        Size = UDim2.fromOffset(30, 42),
        Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Bold,
        Text = ">",
        TextSize = 14,
        TextColor3 = THEME.Accent,
    }, inputWrap)

    local input = make("TextBox", {
        Name = "KeyInput",
        Size = UDim2.new(1, -46, 1, 0),
        Position = UDim2.fromOffset(36, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Bold,
        Text = "",
        PlaceholderText = "Enter your access key...",
        PlaceholderColor3 = THEME.TextDim,
        TextColor3 = THEME.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
    }, inputWrap)
    make("UIPadding", { PaddingRight = UDim.new(0, 10) }, input)

    local statusRow = make("Frame", {
        Name = "StatusRow",
        Size = UDim2.new(1, -44, 0, 18),
        Position = UDim2.fromOffset(22, 254),
        BackgroundTransparency = 1,
    }, main)

    local statusDot = make("Frame", {
        Size = UDim2.fromOffset(6, 6),
        Position = UDim2.new(0, 2, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = THEME.TextDim,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, statusRow)
    make("UICorner", { CornerRadius = UDim.new(1, 0) }, statusDot)

    local status = make("TextLabel", {
        Name = "StatusLabel",
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Font = FONTS.Body,
        Text = "",
        TextSize = 12,
        TextColor3 = THEME.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, statusRow)

    local function setStatus(msg, color)
        status.Text = msg
        if msg == "" then
            statusDot.BackgroundTransparency = 1
        else
            statusDot.BackgroundTransparency = 0
            statusDot.BackgroundColor3 = color or THEME.TextMuted
            status.TextColor3 = color or THEME.TextMuted
        end
    end

    if resetNotice then
        setStatus("Previous key cleared! Join Discord for new script.", THEME.Success)
    elseif expiredNotice then
        setStatus("Saved key expired. Join Discord for NEW script + 16h trial!", THEME.AccentHi)
    elseif networkErrNotice then
        input.Text = savedKey
        setStatus("Connection/FlowAuth failed (tap REDEEM): " .. networkErrNotice:sub(1, 36), THEME.Warning)
    else
        setStatus("Legacy version! Join Discord for full updated script.", THEME.Warning)
    end

    local btn = make("TextButton", {
        Name = "AuthButton",
        Size = UDim2.fromOffset(132, 44),
        Position = UDim2.fromOffset(22, 280),
        BackgroundColor3 = THEME.AccentDark,
        Font = FONTS.Bold,
        Text = "",
        TextSize = 13,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        AutoButtonColor = false,
        ZIndex = 5,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 10) }, btn)

    local btnLabel = make("TextLabel", {
        Name = "Label",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Font = FONTS.Bold,
        Text = "REDEEM KEY",
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        ZIndex = 6,
    }, btn)

    make("UIGradient", {
        Rotation = 45,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 16, 32)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(225, 29, 72)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 10, 24)),
        }),
    }, btn)

    local btnStroke = make("UIStroke", {
        Color = THEME.AccentHi,
        Thickness = 1.2,
        Transparency = 0.3,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, btn)
    local btnScale = make("UIScale", { Scale = 1 }, btn)

    local discordBtn = make("TextButton", {
        Name = "DiscordButton",
        Size = UDim2.fromOffset(86, 44),
        Position = UDim2.fromOffset(162, 280),
        BackgroundColor3 = Color3.fromRGB(48, 56, 138),
        Font = FONTS.Bold,
        Text = "DISCORD",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(240, 242, 255),
        AutoButtonColor = false,
        ZIndex = 5,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 10) }, discordBtn)
    make("UIStroke", {
        Color = Color3.fromRGB(115, 130, 255),
        Thickness = 1.2,
        Transparency = 0.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, discordBtn)

    local getKeyBtn = make("TextButton", {
        Name = "GetKeyButton",
        Size = UDim2.fromOffset(74, 44),
        Position = UDim2.fromOffset(256, 280),
        BackgroundColor3 = THEME.BgElevated,
        Font = FONTS.Bold,
        Text = "OLD KEY",
        TextSize = 11,
        TextColor3 = Color3.fromRGB(250, 204, 21),
        AutoButtonColor = false,
        ZIndex = 5,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 10) }, getKeyBtn)
    make("UIStroke", {
        Color = Color3.fromRGB(250, 204, 21),
        Thickness = 1.2,
        Transparency = 0.35,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, getKeyBtn)

    local resetKeyBtn = make("TextButton", {
        Name = "ResetKeyButton",
        Size = UDim2.fromOffset(60, 44),
        Position = UDim2.fromOffset(338, 280),
        BackgroundColor3 = THEME.BgElevated,
        Font = FONTS.Bold,
        Text = "RESET",
        TextSize = 11,
        TextColor3 = THEME.AccentHi,
        AutoButtonColor = false,
        ZIndex = 5,
    }, main)
    make("UICorner", { CornerRadius = UDim.new(0, 10) }, resetKeyBtn)
    make("UIStroke", {
        Color = THEME.Accent,
        Thickness = 1.2,
        Transparency = 0.35,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, resetKeyBtn)

    make("TextLabel", {
        Size = UDim2.new(0.5, -22, 0, 14),
        Position = UDim2.fromOffset(22, 338),
        BackgroundTransparency = 1,
        Font = FONTS.Semi,
        Text = "DWAGCOMMUNITY",
        TextSize = 10,
        TextColor3 = THEME.TextDim,
        TextTransparency = 0.35,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, main)

    make("TextLabel", {
        Size = UDim2.new(0.5, -22, 0, 14),
        Position = UDim2.new(0.5, 0, 0, 338),
        BackgroundTransparency = 1,
        Font = FONTS.Body,
        Text = "LEGACY • NEW VERSION IN DISCORD",
        TextSize = 10,
        TextColor3 = THEME.TextDim,
        TextTransparency = 0.45,
        TextXAlignment = Enum.TextXAlignment.Right,
    }, main)

    tween(backdrop, 0.3, { BackgroundTransparency = 0.42 })
    tween(mainScale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    tween(main, 0.35, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    local connections = {}
    local isBusy = false

    local function closeGui()
        releaseLoaderLock()
        for _, conn in ipairs(connections) do
            if conn.Connected then pcall(function() conn:Disconnect() end) end
        end
        pcall(function()
            if gui and gui.Parent then
                gui.Enabled = false
                gui:Destroy()
            end
        end)
    end

    local dragging, dragStart, startPos = false, nil, nil
    table.insert(connections, header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = inp.Position; startPos = main.Position
        end
    end))
    table.insert(connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    table.insert(connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    closeBtn.MouseEnter:Connect(function()
        tween(closeBtn, 0.15, { BackgroundColor3 = THEME.Accent, BackgroundTransparency = 0, TextColor3 = Color3.new(1, 1, 1) })
        tween(closeStroke, 0.15, { Color = THEME.AccentHi })
    end)
    closeBtn.MouseLeave:Connect(function()
        tween(closeBtn, 0.15, { BackgroundColor3 = THEME.BgElevated, BackgroundTransparency = 0.3, TextColor3 = THEME.TextDim })
        tween(closeStroke, 0.15, { Color = THEME.StrokeDim })
    end)
    closeBtn.MouseButton1Click:Connect(closeGui)

    input.Focused:Connect(function()
        tween(inputWrap, 0.18, { BackgroundColor3 = THEME.InputFocus })
        tween(inputStroke, 0.18, { Color = THEME.AccentHi, Thickness = 1.5 })
        tween(keyPrefix, 0.18, { TextColor3 = THEME.AccentHi })
    end)
    input.FocusLost:Connect(function()
        tween(inputWrap, 0.18, { BackgroundColor3 = THEME.InputBg })
        tween(inputStroke, 0.18, { Color = THEME.StrokeDim, Thickness = 1.2 })
        tween(keyPrefix, 0.18, { TextColor3 = THEME.Accent })
    end)

    btn.MouseEnter:Connect(function()
        if isBusy then return end
        tween(btnStroke, 0.15, { Transparency = 0.1 })
        tween(btnScale, 0.15, { Scale = 1.015 })
    end)
    btn.MouseLeave:Connect(function()
        tween(btnStroke, 0.15, { Transparency = 0.3 })
        tween(btnScale, 0.15, { Scale = 1 })
    end)
    btn.MouseButton1Down:Connect(function()
        if isBusy then return end
        tween(btnScale, 0.08, { Scale = 0.98 })
    end)
    btn.MouseButton1Up:Connect(function()
        if isBusy then return end
        tween(btnScale, 0.12, { Scale = 1.015 })
    end)

    local function shakeInput()
        local offsets = { -6, 6, -4, 4, -2, 0 }
        for _, dx in ipairs(offsets) do
            tween(inputWrap, 0.04, { Position = UDim2.fromOffset(inputBasePos.X.Offset + dx, inputBasePos.Y.Offset) }, Enum.EasingStyle.Sine)
            task.wait(0.04)
        end
    end

    local function copyDiscordInvite()
        local setclip = setclipboard or toclipboard or (Clipboard and Clipboard.set) or (syn and syn.write_clipboard)
        if setclip then pcall(setclip, DISCORD_URL) end
        local openUrlFn = openurl or (syn and syn.openurl) or (identifyexecutor and getgenv and getgenv().openurl)
        if openUrlFn then pcall(openUrlFn, DISCORD_URL) end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Discord Invite Copied!",
                Text = "Join Discord to get the NEW script (+ 16h Free Trial): " .. DISCORD_URL,
                Duration = 9,
            })
        end)
        setStatus("Discord invite copied! Join Discord for NEW script.", Color3.fromRGB(160, 175, 255))
    end
    migrBanner.MouseButton1Click:Connect(copyDiscordInvite)
    discordBtn.MouseButton1Click:Connect(copyDiscordInvite)

    getKeyBtn.MouseButton1Click:Connect(function()
        local setclip = setclipboard or toclipboard or (Clipboard and Clipboard.set) or (syn and syn.write_clipboard)
        if setclip then pcall(setclip, GET_KEY_URL) end
        local openUrlFn = openurl or (syn and syn.openurl) or (identifyexecutor and getgenv and getgenv().openurl)
        if openUrlFn then pcall(openUrlFn, GET_KEY_URL) end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Legacy FlowAuth Key",
                Text = "Old key link copied. Note: new features moved to Discord!",
                Duration = 7,
            })
        end)
        setStatus("Old key link copied (join Discord for new version!).", THEME.Success)
    end)

    resetKeyBtn.MouseButton1Click:Connect(function()
        if isBusy then return end
        safeDelete(KEY_FILE)
        safeDelete(PEND_FILE)
        pcall(function()
            if type(getgenv) == "function" then
                getgenv().script_key = nil
                getgenv().DWAG_RESET_KEY = false
            end
            script_key = nil
        end)
        input.Text = ""
        savedKey = ""
        setStatus("Saved key cleared! Please enter a new key.", THEME.Success)
    end)

    local function submitNow()
        if isBusy then return end
        local k = trim(input.Text)
        if k == "" then
            setStatus("Please enter an access key first.", THEME.Warning)
            task.spawn(shakeInput)
            return
        end
        if #k > 512 then
            setStatus("Key too long (max 512 characters).", THEME.AccentHi)
            task.spawn(shakeInput)
            return
        end
        isBusy = true
        btnLabel.Text = "VERIFYING..."
        setStatus("Connecting & verifying key...", THEME.Warning)
        task.spawn(function()
            local okRun, errMsg = runFlowAuthProject(k)
            if okRun then
                setStatus("Key accepted! Loading script...", THEME.Success)
                task.wait(0.25)
                closeGui()
            else
                isBusy = false
                btnLabel.Text = "REDEEM KEY"
                setStatus("Key rejected / expired: " .. tostring(errMsg):sub(1, 55), THEME.AccentHi)
                task.spawn(shakeInput)
            end
        end)
    end

    btn.MouseButton1Click:Connect(submitNow)
    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then submitNow() end
    end)
end
