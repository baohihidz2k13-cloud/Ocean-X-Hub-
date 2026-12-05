--============================================================
-- OCEAN X HUB | FIRE EDITION | V2.0
-- Roblox Studio LocalScript for an experience you own
-- UI + lightweight diagnostics + local progress checklists
-- No exploit APIs, executor functions, or third-party automation.
-- Place in StarterPlayer > StarterPlayerScripts.
--============================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    Name = "OCEAN X HUB",
    Version = "3.0",
    Theme = Color3.fromRGB(255, 91, 42),
    ThemeDark = Color3.fromRGB(125, 42, 29),
    Background = Color3.fromRGB(13, 13, 17),
    Panel = Color3.fromRGB(23, 22, 28),
    Panel2 = Color3.fromRGB(32, 29, 35),
    Text = Color3.fromRGB(242, 237, 235),
    Muted = Color3.fromRGB(166, 157, 158),
    DefaultAIMode = "BACKGROUND", -- BACKGROUND / LOG / OFF
    Effects = true,
    LowPerformance = false,
    MaxLogs = 60,
}

-- Clean up an older copy if this LocalScript is run again.
local oldGui = playerGui:FindFirstChild("OceanXHub")
if oldGui then oldGui:Destroy() end

--============================================================
-- CONNECTION CLEANUP
--============================================================
local connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function disconnectAll()
    for _, connection in ipairs(connections) do
        if connection.Connected then connection:Disconnect() end
    end
    table.clear(connections)
end

--============================================================
-- SPIDER AI: bounded logging + opt-in recovery for known tasks
--============================================================
local updateMiniLog -- UI callback assigned after the log widget is created

local SpiderAI = {
    Mode = CONFIG.DefaultAIMode,
    Logs = {},
}

function SpiderAI:Log(level, message)
    local entry = {
        Time = os.date("%H:%M:%S"),
        Level = level,
        Message = tostring(message),
    }
    table.insert(self.Logs, entry)
    while #self.Logs > CONFIG.MaxLogs do
        table.remove(self.Logs, 1)
    end
    warn(string.format("[OceanX/%s] %s", level, entry.Message))
    if updateMiniLog then updateMiniLog(entry) end
end

function SpiderAI:SetMode(mode)
    if mode ~= "BACKGROUND" and mode ~= "LOG" and mode ~= "OFF" then
        return false
    end
    local previous = self.Mode
    self.Mode = mode
    self:Log("INFO", "Spider AI mode: " .. tostring(previous) .. " -> " .. mode)
    return true
end

-- LOG: records errors only. BACKGROUND: may run the supplied recovery once.
-- OFF: task wrapper does not run or log anything.
function SpiderAI:Run(label, callback, recovery)
    if self.Mode == "OFF" then return false, "AI is OFF" end
    if type(callback) ~= "function" then
        self:Log("ERROR", label .. ": callback is not a function")
        return false, "Invalid callback"
    end

    local ok, result = xpcall(callback, debug.traceback)
    if ok then return true, result end

    self:Log("ERROR", tostring(label) .. ": " .. tostring(result))
    if self.Mode == "BACKGROUND" and type(recovery) == "function" then
        local recovered, recoveryResult = xpcall(recovery, debug.traceback)
        if recovered then
            self:Log("INFO", tostring(label) .. ": recovery callback completed")
            return true, recoveryResult
        end
        self:Log("ERROR", tostring(label) .. " recovery failed: " .. tostring(recoveryResult))
        return false, recoveryResult
    end
    return false, result
end

--============================================================
-- GUI HELPERS
--============================================================
local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or CONFIG.Theme
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function makeLabel(parent, text, size, color, font)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = text or ""
    label.TextColor3 = color or CONFIG.Text
    label.TextSize = size or 14
    label.Font = font or Enum.Font.Gotham
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

local function makeButton(parent, text, height)
    local button = Instance.new("TextButton")
    button.AutoButtonColor = true
    button.Size = UDim2.new(1, 0, 0, height or 38)
    button.BackgroundColor3 = CONFIG.Panel2
    button.Text = text
    button.TextColor3 = CONFIG.Text
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.Parent = parent
    corner(button, 8)
    return button
end

local gui = Instance.new("ScreenGui")
gui.Name = "OceanXHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(720, 470)
main.BackgroundColor3 = CONFIG.Background
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 14)
stroke(main, CONFIG.Theme, 1.4, 0.12)

local scale = Instance.new("UIScale")
scale.Parent = main

local top = Instance.new("Frame")
top.Name = "Topbar"
top.Size = UDim2.new(1, 0, 0, 54)
top.BackgroundColor3 = CONFIG.Panel
top.BorderSizePixel = 0
top.Parent = main

local title = makeLabel(top, CONFIG.Name .. "  |  FIRE EDITION", 16, CONFIG.Theme, Enum.Font.GothamBold)
title.Position = UDim2.fromOffset(18, 0)
title.Size = UDim2.new(1, -150, 1, 0)

local version = makeLabel(top, "V" .. CONFIG.Version, 10, CONFIG.Muted)
version.TextXAlignment = Enum.TextXAlignment.Right
version.Size = UDim2.fromOffset(55, 20)
version.Position = UDim2.new(1, -145, 0, 17)

local minimize = makeButton(top, "—", 30)
minimize.Size = UDim2.fromOffset(34, 30)
minimize.Position = UDim2.new(1, -80, 0, 12)
minimize.TextSize = 17

local close = makeButton(top, "×", 30)
close.Size = UDim2.fromOffset(34, 30)
close.Position = UDim2.new(1, -40, 0, 12)
close.BackgroundColor3 = Color3.fromRGB(104, 39, 35)
close.TextSize = 20

local accent = Instance.new("Frame")
accent.Name = "AccentLine"
accent.Size = UDim2.new(1, 0, 0, 2)
accent.Position = UDim2.fromOffset(0, 53)
accent.BackgroundColor3 = CONFIG.Theme
accent.BorderSizePixel = 0
accent.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Position = UDim2.fromOffset(0, 56)
sidebar.Size = UDim2.new(0, 158, 1, -56)
sidebar.BackgroundColor3 = CONFIG.Panel
sidebar.BorderSizePixel = 0
sidebar.Parent = main

local sidePadding = Instance.new("UIPadding")
sidePadding.PaddingTop = UDim.new(0, 14)
sidePadding.PaddingLeft = UDim.new(0, 10)
sidePadding.PaddingRight = UDim.new(0, 10)
sidePadding.Parent = sidebar

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 8)
sideLayout.SortOrder = Enum.SortOrder.LayoutOrder
sideLayout.Parent = sidebar

local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Position = UDim2.fromOffset(170, 68)
content.Size = UDim2.new(1, -182, 1, -80)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = CONFIG.Theme
content.CanvasSize = UDim2.new()
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = main

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 3)
contentPadding.PaddingBottom = UDim.new(0, 12)
contentPadding.PaddingLeft = UDim.new(0, 3)
contentPadding.PaddingRight = UDim.new(0, 8)
contentPadding.Parent = content

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 9)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = content

--============================================================
-- RESPONSIVE SCALE
--============================================================
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local availableX = math.max(280, viewport.X - 24)
    local availableY = math.max(220, viewport.Y - 24)
    scale.Scale = math.clamp(math.min(availableX / 720, availableY / 470), 0.48, 1)
end

local cameraConnection
local function bindCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then
        cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
        table.insert(connections, cameraConnection)
    end
    updateScale()
end
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), bindCamera)
bindCamera()

--============================================================
-- DRAGGING: one input connection, supports mouse and touch
--============================================================
local dragging = false
local dragInput
local dragStart
local startPosition

connect(top.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragInput = input
        dragStart = input.Position
        startPosition = main.Position
    end
end)

connect(UIS.InputChanged, function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

connect(UIS.InputEnded, function(input)
    if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
        dragInput = nil
    end
end)

--============================================================
-- PAGE CONTENT
--============================================================
local pages = {"Home", "Farm", "Raid", "Fruit", "PvP", "Server", "Settings", "Logs"}
local pageButtons = {}
local currentPage = "Home"
local minimized = false
local savedSize = main.Size

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child ~= contentPadding and child ~= contentLayout then
            child:Destroy()
        end
    end
end

local function addHeader(text, subtitle)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, subtitle and 66 or 42)
    wrap.BackgroundTransparency = 1
    wrap.Parent = content
    local h = makeLabel(wrap, text, 20, CONFIG.Theme, Enum.Font.GothamBold)
    h.Size = UDim2.new(1, 0, 0, 32)
    if subtitle then
        local sub = makeLabel(wrap, subtitle, 12, CONFIG.Muted)
        sub.Position = UDim2.fromOffset(0, 34)
        sub.Size = UDim2.new(1, 0, 0, 26)
    end
end

local function addInfo(text, height)
    local label = makeLabel(content, text, 13, CONFIG.Text)
    label.BackgroundColor3 = CONFIG.Panel
    label.BackgroundTransparency = 0
    label.Size = UDim2.new(1, 0, 0, height or 42)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.Position = UDim2.new()
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = label
    corner(label, 8)
    return label
end

local function addAction(text, callback)
    local button = makeButton(content, text, 40)
    connect(button.MouseButton1Click, callback)
    return button
end

local function addChecklist(items)
    local state = {}
    for _, item in ipairs(items) do
        state[item] = false
        local button = makeButton(content, "□  " .. item, 38)
        connect(button.MouseButton1Click, function()
            state[item] = not state[item]
            button.Text = (state[item] and "✓  " or "□  ") .. item
            button.BackgroundColor3 = state[item] and CONFIG.ThemeDark or CONFIG.Panel2
        end)
    end
end

local logFilter = "ALL"

local function refreshLogs()
    local counts = {INFO = 0, WARN = 0, ERROR = 0}
    for _, entry in ipairs(SpiderAI.Logs) do
        counts[entry.Level] = (counts[entry.Level] or 0) + 1
    end

    addInfo(string.format("Total: %d   |   Errors: %d   |   Warnings: %d   |   Info: %d",
        #SpiderAI.Logs, counts.ERROR, counts.WARN, counts.INFO), 44)

    local filterRow = Instance.new("Frame")
    filterRow.Size = UDim2.new(1, 0, 0, 36)
    filterRow.BackgroundTransparency = 1
    filterRow.Parent = content
    local filterLayout = Instance.new("UIListLayout")
    filterLayout.FillDirection = Enum.FillDirection.Horizontal
    filterLayout.Padding = UDim.new(0, 6)
    filterLayout.Parent = filterRow

    for _, filterName in ipairs({"ALL", "ERROR", "WARN", "INFO"}) do
        local b = makeButton(filterRow, filterName, 32)
        b.Size = UDim2.new(0.25, -5, 1, 0)
        b.TextSize = 11
        b.BackgroundColor3 = logFilter == filterName and CONFIG.ThemeDark or CONFIG.Panel2
        connect(b.MouseButton1Click, function()
            logFilter = filterName
            showPage("Logs")
        end)
    end

    local shown = 0
    -- Newest entries first; cap visible rows to keep the page lightweight.
    for i = #SpiderAI.Logs, 1, -1 do
        local entry = SpiderAI.Logs[i]
        if logFilter == "ALL" or entry.Level == logFilter then
            local colorTag = entry.Level == "ERROR" and "[!]" or (entry.Level == "WARN" and "[~]" or "[i]")
            local row = addInfo(string.format("%s [%s] %s  %s", entry.Time, entry.Level, colorTag, entry.Message), 48)
            row.TextSize = 11
            row.TextYAlignment = Enum.TextYAlignment.Center
            shown += 1
            if shown >= 30 then break end
        end
    end
    if shown == 0 then addInfo("No entries for this filter.") end
end

local function showPage(name)
    if currentPage ~= name then
        SpiderAI:Log("INFO", "Opened page: " .. tostring(name))
    end
    currentPage = name
    clearContent()

    if name == "Home" then
        addHeader("Welcome to Ocean X Hub", "Fire Edition • PC and mobile responsive interface")
        addInfo("Spider AI mode: " .. SpiderAI.Mode)
        addInfo("Performance profile: " .. (CONFIG.LowPerformance and "LOW" or "NORMAL"))
        addInfo("This is a Studio UI foundation for your own Roblox experience.", 54)
        addInfo("Build status: interface and local checklists ready.", 42)

    elseif name == "Farm" then
        addHeader("Farm Center", "Progress checklist only — no third-party game automation")
        addChecklist({"Check current level", "Review quest objective", "Prepare equipment", "Track reward progress", "Save progress notes"})

    elseif name == "Raid" then
        addHeader("Raid Center", "Preparation checklist for your own experience")
        addChecklist({"Party ready", "Required items checked", "Objective reviewed", "Reward claimed"})

    elseif name == "Fruit" then
        addHeader("Fruit Collection", "Track your own game's collection data")
        addInfo("Connect this page to your own server-side inventory system to show real fruit data.", 62)

    elseif name == "PvP" then
        addHeader("PvP Center", "Practice and combat status for your own experience")
        addChecklist({"Practice session ready", "Controls checked", "Training objective complete"})

    elseif name == "Server" then
        addHeader("Server Diagnostics", "Local client status")
        addInfo("Player: " .. player.Name)
        addInfo("Platform: " .. (UIS.TouchEnabled and "Touch device" or "Keyboard / mouse"))
        addInfo("Current AI mode: " .. SpiderAI.Mode)
        addInfo("Logged events: " .. tostring(#SpiderAI.Logs))

    elseif name == "Settings" then
        addHeader("Settings", "Choose one AI operating mode")
        addInfo("Current mode: " .. SpiderAI.Mode)
        addAction("Set BACKGROUND — log + known recovery", function()
            SpiderAI:SetMode("BACKGROUND")
            showPage("Settings")
        end)
        addAction("Set LOG ONLY — record errors, no recovery", function()
            SpiderAI:SetMode("LOG")
            showPage("Settings")
        end)
        addAction("Set OFF — disable task wrapper", function()
            SpiderAI:SetMode("OFF")
            showPage("Settings")
        end)
        addAction("Toggle low-performance profile", function()
            CONFIG.LowPerformance = not CONFIG.LowPerformance
            CONFIG.Effects = not CONFIG.LowPerformance
            if CONFIG.LowPerformance then
                accent.BackgroundTransparency = 0
            end
            showPage("Settings")
        end)
        addInfo("Low profile: " .. (CONFIG.LowPerformance and "ON" or "OFF"))

    elseif name == "Logs" then
        addHeader("Spider AI Logs", "Live local diagnostics • newest entries shown first")
        addAction("Refresh logs", function() showPage("Logs") end)
        addAction("Clear logs", function()
            table.clear(SpiderAI.Logs)
            SpiderAI:Log("INFO", "Log history cleared")
            showPage("Logs")
        end)
        refreshLogs()
    end

    for pageName, button in pairs(pageButtons) do
        button.BackgroundColor3 = pageName == name and CONFIG.ThemeDark or CONFIG.Panel2
    end
end

for index, name in ipairs(pages) do
    local button = makeButton(sidebar, name, 38)
    button.LayoutOrder = index
    pageButtons[name] = button
    connect(button.MouseButton1Click, function() showPage(name) end)
end

--============================================================
-- FLOATING MINI LOG: collapsible pill + animated detail panel
--============================================================
local miniLogExpanded = false
local miniLogPanel = Instance.new("Frame")
miniLogPanel.Name = "MiniLogPanel"
miniLogPanel.AnchorPoint = Vector2.new(1, 1)
miniLogPanel.Position = UDim2.new(1, -18, 1, -18)
miniLogPanel.Size = UDim2.fromOffset(270, 48)
miniLogPanel.BackgroundColor3 = CONFIG.Background
miniLogPanel.BorderSizePixel = 0
miniLogPanel.ClipsDescendants = true
miniLogPanel.Visible = true
miniLogPanel.ZIndex = 20
miniLogPanel.Parent = gui
corner(miniLogPanel, 12)
stroke(miniLogPanel, CONFIG.Theme, 1.3, 0.08)

local miniLogTop = Instance.new("Frame")
miniLogTop.Size = UDim2.new(1, 0, 0, 48)
miniLogTop.BackgroundColor3 = CONFIG.Panel
miniLogTop.BorderSizePixel = 0
miniLogTop.ZIndex = 21
miniLogTop.Parent = miniLogPanel
corner(miniLogTop, 10)

local miniLogTitle = makeLabel(miniLogTop, "◉  SPIDER LOG", 12, CONFIG.Theme, Enum.Font.GothamBold)
miniLogTitle.Position = UDim2.fromOffset(12, 0)
miniLogTitle.Size = UDim2.new(1, -100, 1, 0)
miniLogTitle.ZIndex = 22

local miniLogCount = makeLabel(miniLogTop, "0", 11, CONFIG.Muted, Enum.Font.GothamSemibold)
miniLogCount.TextXAlignment = Enum.TextXAlignment.Right
miniLogCount.Position = UDim2.new(1, -92, 0, 0)
miniLogCount.Size = UDim2.fromOffset(28, 48)
miniLogCount.ZIndex = 22

local miniLogToggle = Instance.new("TextButton")
miniLogToggle.Size = UDim2.fromOffset(34, 30)
miniLogToggle.Position = UDim2.new(1, -43, 0, 9)
miniLogToggle.BackgroundColor3 = CONFIG.ThemeDark
miniLogToggle.Text = "⌃"
miniLogToggle.TextColor3 = CONFIG.Text
miniLogToggle.TextSize = 17
miniLogToggle.Font = Enum.Font.GothamBold
miniLogToggle.ZIndex = 23
miniLogToggle.Parent = miniLogTop
corner(miniLogToggle, 8)

local miniLogLatest = makeLabel(miniLogPanel, "Waiting for activity...", 11, CONFIG.Text)
miniLogLatest.Position = UDim2.fromOffset(12, 55)
miniLogLatest.Size = UDim2.new(1, -24, 0, 42)
miniLogLatest.TextYAlignment = Enum.TextYAlignment.Top
miniLogLatest.ZIndex = 21

local miniLogOpenPage = Instance.new("TextButton")
miniLogOpenPage.Size = UDim2.new(1, -24, 0, 32)
miniLogOpenPage.Position = UDim2.fromOffset(12, 105)
miniLogOpenPage.BackgroundColor3 = CONFIG.ThemeDark
miniLogOpenPage.Text = "OPEN FULL LOGS  →"
miniLogOpenPage.TextColor3 = CONFIG.Text
miniLogOpenPage.TextSize = 11
miniLogOpenPage.Font = Enum.Font.GothamBold
miniLogOpenPage.ZIndex = 21
miniLogOpenPage.Parent = miniLogPanel
corner(miniLogOpenPage, 8)

updateMiniLog = function(entry)
    miniLogCount.Text = tostring(#SpiderAI.Logs)
    if entry then
        local prefix = entry.Level == "ERROR" and "✖" or (entry.Level == "WARN" and "!" or "✓")
        miniLogLatest.Text = string.format("%s  %s  %s", prefix, entry.Time, entry.Message)
    end
end
updateMiniLog()

local function setMiniLogExpanded(expanded)
    miniLogExpanded = expanded
    miniLogToggle.Text = expanded and "⌄" or "⌃"
    local targetSize = expanded and UDim2.fromOffset(270, 150) or UDim2.fromOffset(270, 48)
    TweenService:Create(miniLogPanel,
        TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        {Size = targetSize}
    ):Play()
end

connect(miniLogToggle.MouseButton1Click, function()
    setMiniLogExpanded(not miniLogExpanded)
end)
connect(miniLogOpenPage.MouseButton1Click, function()
    showPage("Logs")
    if not main.Visible then main.Visible = true end
end)

-- A small independent tab can restore the mini log after hiding it.
local miniLogRestore = Instance.new("TextButton")
miniLogRestore.Name = "MiniLogRestore"
miniLogRestore.AnchorPoint = Vector2.new(1, 1)
miniLogRestore.Position = UDim2.new(1, -18, 1, -18)
miniLogRestore.Size = UDim2.fromOffset(74, 34)
miniLogRestore.BackgroundColor3 = CONFIG.ThemeDark
miniLogRestore.Text = "◉ LOG"
miniLogRestore.TextColor3 = CONFIG.Text
miniLogRestore.TextSize = 11
miniLogRestore.Font = Enum.Font.GothamBold
miniLogRestore.Visible = false
miniLogRestore.ZIndex = 20
miniLogRestore.Parent = gui
corner(miniLogRestore, 10)
stroke(miniLogRestore, CONFIG.Theme, 1)
connect(miniLogRestore.MouseButton1Click, function()
    miniLogRestore.Visible = false
    miniLogPanel.Visible = true
    miniLogPanel.Size = UDim2.fromOffset(0, 0)
    TweenService:Create(miniLogPanel,
        TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
        {Size = UDim2.fromOffset(270, miniLogExpanded and 150 or 48)}
    ):Play()
end)

-- Right-click/tap the title strip to fold the widget into a compact LOG chip.
local miniLogHide = Instance.new("TextButton")
miniLogHide.Size = UDim2.fromOffset(24, 24)
miniLogHide.Position = UDim2.new(1, -75, 0, 12)
miniLogHide.BackgroundTransparency = 1
miniLogHide.Text = "×"
miniLogHide.TextColor3 = CONFIG.Muted
miniLogHide.TextSize = 18
miniLogHide.ZIndex = 23
miniLogHide.Parent = miniLogTop
connect(miniLogHide.MouseButton1Click, function()
    miniLogPanel.Visible = false
    miniLogRestore.Visible = true
end)

connect(miniLogRestore.MouseButton1Click, function()
    miniLogRestore.Visible = false
    miniLogPanel.Visible = true
end)

--============================================================
-- WINDOW CONTROLS + MOBILE FLOATING BUTTON
--============================================================
connect(minimize.MouseButton1Click, function()
    minimized = not minimized
    if minimized then
        savedSize = main.Size
        main.Size = UDim2.fromOffset(720, 54)
        sidebar.Visible = false
        content.Visible = false
        accent.Visible = false
    else
        main.Size = savedSize
        sidebar.Visible = true
        content.Visible = true
        accent.Visible = true
    end
    updateScale()
end)

local floating = makeButton(gui, "OX", 48)
floating.Name = "FloatingOpenButton"
floating.Size = UDim2.fromOffset(52, 52)
floating.Position = UDim2.new(0, 14, 0.5, -26)
floating.BackgroundColor3 = CONFIG.ThemeDark
floating.Visible = UIS.TouchEnabled
floating.TextSize = 16
corner(floating, 26)
stroke(floating, CONFIG.Theme, 1.2)
connect(floating.MouseButton1Click, function()
    main.Visible = not main.Visible
end)

connect(close.MouseButton1Click, function()
    SpiderAI:Log("INFO", "Hub closed by user")
    disconnectAll()
    if gui then gui:Destroy() end
end)

--============================================================
-- SUBTLE EFFECT: one tween, no particle spam or RenderStepped loop
--============================================================
if CONFIG.Effects and not CONFIG.LowPerformance then
    local pulse = TweenService:Create(
        accent,
        TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {BackgroundTransparency = 0.58}
    )
    pulse:Play()
end

-- Initial diagnostics
SpiderAI:Log("INFO", "Ocean X Hub initialized")
SpiderAI:Log("INFO", "Platform: " .. (UIS.TouchEnabled and "Touch" or "Keyboard/Mouse"))
SpiderAI:Log("INFO", "Performance profile: " .. (CONFIG.LowPerformance and "LOW" or "NORMAL"))
showPage("Home")
print(string.format("[%s] V%s loaded.", CONFIG.Name, CONFIG.Version))
