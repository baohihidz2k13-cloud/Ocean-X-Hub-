--[[
 OCEAN X HUB V5.0 - GOJO WHITE ICE ULTIMATE
 Roblox Studio LocalScript
 Install: StarterPlayer > StarterPlayerScripts
 This is a legitimate in-experience UI/test panel for a Roblox experience you own.
 It is NOT an executor script and does not inject into Blox Fruits or other games.

 Included:
 - Gojo-inspired icy UI (use your own permitted image asset ID in BANNER_IMAGE)
 - Collapsible banner and compact window
 - Normal / Ultra / Lite visual profiles (UI-only effects profile)
 - Farm page with honest integration status and readable Farm Log
 - Spider AI V5 local diagnostics, safe retry hooks, error reporting
 - Draggable window, minimize/restore, responsive sizing
 Server-authoritative farming/rewards/NPC actions must be implemented in server scripts.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local LogService = game:GetService("LogService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local CONFIG = {
    BANNER_IMAGE = "rbxassetid://0", -- Replace with your own uploaded/authorized Gojo-style banner asset ID.
    START_SIZE = UDim2.fromOffset(900, 590),
    MIN_SIZE = Vector2.new(650, 430),
    FARM_REMOTE_FOLDER = "OceanXRemotes",
    FARM_REMOTE_NAME = "FarmStatus",
    MAX_LOGS = 100,
}

local COLORS = {
    bg = Color3.fromRGB(5, 13, 29),
    panel = Color3.fromRGB(10, 27, 51),
    panel2 = Color3.fromRGB(14, 43, 76),
    panel3 = Color3.fromRGB(18, 58, 98),
    ice = Color3.fromRGB(105, 218, 255),
    ice2 = Color3.fromRGB(190, 244, 255),
    white = Color3.fromRGB(242, 251, 255),
    muted = Color3.fromRGB(157, 194, 214),
    green = Color3.fromRGB(83, 235, 161),
    yellow = Color3.fromRGB(255, 207, 91),
    red = Color3.fromRGB(255, 112, 133),
}

local oldGui = playerGui:FindFirstChild("OceanXHubV50")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "OceanXHubV50"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function addStroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.ice
    s.Transparency = transparency or 0.35
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

local function makeLabel(parent, text, size, color, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text or ""
    l.TextSize = size or 13
    l.TextColor3 = color or COLORS.white
    l.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.TextWrapped = false
    l.Parent = parent
    return l
end

local function makeButton(parent, text, height)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, height or 34)
    b.BackgroundColor3 = COLORS.panel2
    b.Text = text
    b.TextColor3 = COLORS.white
    b.TextSize = 13
    b.Font = Enum.Font.GothamSemibold
    b.AutoButtonColor = false
    b.Parent = parent
    addCorner(b, 8)
    addStroke(b, COLORS.ice, 0.68, 1)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.panel3}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = COLORS.panel2}):Play()
    end)
    return b
end

local function makePanel(parent, name, size, position)
    local f = Instance.new("Frame")
    f.Name = name
    f.Size = size
    f.Position = position
    f.BackgroundColor3 = COLORS.panel
    f.Parent = parent
    addCorner(f, 12)
    addStroke(f, COLORS.ice, 0.48, 1)
    return f
end

local function makeSection(parent, text)
    local l = makeLabel(parent, text, 14, COLORS.ice2, true)
    l.Size = UDim2.new(1, -12, 0, 25)
    l.Position = UDim2.fromOffset(6, 0)
    return l
end

local function makeInfo(parent, text, height)
    local l = makeLabel(parent, text, 12, COLORS.muted, false)
    l.Size = UDim2.new(1, -12, 0, height or 36)
    l.Position = UDim2.fromOffset(6, 0)
    l.TextWrapped = true
    l.TextYAlignment = Enum.TextYAlignment.Top
    return l
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = CONFIG.START_SIZE
main.Position = UDim2.new(0.5, -450, 0.5, -295)
main.BackgroundColor3 = COLORS.bg
main.Parent = gui
addCorner(main, 16)
addStroke(main, COLORS.ice, 0.16, 1.5)

local top = Instance.new("Frame")
top.Name = "TopBar"
top.Size = UDim2.new(1, 0, 0, 54)
top.BackgroundColor3 = COLORS.panel
top.Parent = main
addCorner(top, 16)

local title = makeLabel(top, "❄  OCEAN X HUB  |  V5.0 – GOJO WHITE ICE ULTIMATE", 18, COLORS.white, true)
title.Position = UDim2.fromOffset(16, 4)
title.Size = UDim2.new(1, -180, 0, 26)

local subtitle = makeLabel(top, "Be the strongest!  •  Studio Edition", 10, COLORS.ice, true)
subtitle.Position = UDim2.fromOffset(18, 30)
subtitle.Size = UDim2.new(1, -180, 0, 16)

local closeButton = makeButton(top, "×", 30)
closeButton.Size = UDim2.fromOffset(32, 30)
closeButton.Position = UDim2.new(1, -42, 0, 12)
closeButton.TextSize = 20

local minimizeButton = makeButton(top, "—", 30)
minimizeButton.Size = UDim2.fromOffset(32, 30)
minimizeButton.Position = UDim2.new(1, -80, 0, 12)

local sidebar = makePanel(main, "Sidebar", UDim2.new(0, 150, 1, -70), UDim2.fromOffset(10, 60))
local navPadding = Instance.new("UIPadding")
navPadding.PaddingTop = UDim.new(0, 8)
navPadding.PaddingLeft = UDim.new(0, 8)
navPadding.PaddingRight = UDim.new(0, 8)
navPadding.Parent = sidebar
local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 5)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = sidebar

local content = makePanel(main, "Content", UDim2.new(1, -174, 1, -70), UDim2.fromOffset(164, 60))
content.BackgroundColor3 = COLORS.bg

local pages = {}
local navButtons = {}
local currentPage = "Home"

local function createPage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, -16, 1, -16)
    page.Position = UDim2.fromOffset(8, 8)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = COLORS.ice
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new()
    page.Visible = false
    page.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local home = createPage("Home")
local homeHeader = makePanel(home, "GojoBanner", UDim2.new(1, 0, 0, 170), UDim2.new())
homeHeader.LayoutOrder = 1
local banner = Instance.new("ImageLabel")
banner.Name = "GojoBannerImage"
banner.Size = UDim2.new(1, 0, 1, 0)
banner.BackgroundColor3 = COLORS.panel2
banner.BackgroundTransparency = 0
banner.Image = CONFIG.BANNER_IMAGE
banner.ScaleType = Enum.ScaleType.Crop
banner.Parent = homeHeader
addCorner(banner, 12)
local bannerFallback = makeLabel(banner, "五条悟  •  GOJO SATORU\nWHITE ICE / INFINITY", 22, COLORS.white, true)
bannerFallback.Size = UDim2.new(1, -24, 1, -20)
bannerFallback.Position = UDim2.fromOffset(12, 10)
bannerFallback.TextXAlignment = Enum.TextXAlignment.Center
bannerFallback.TextYAlignment = Enum.TextYAlignment.Center
bannerFallback.TextWrapped = true
bannerFallback.Visible = CONFIG.BANNER_IMAGE == "rbxassetid://0"

local bannerToggle = makeButton(home, "Thu gọn hình banner", 32)
bannerToggle.LayoutOrder = 2
local homeInfo = makeInfo(home, "Ocean X Hub V5.0 • Giao diện kiểm thử cho trải nghiệm Roblox do bạn phát triển.", 34)
homeInfo.LayoutOrder = 3

local farm = createPage("Farm")
makeSection(farm, "FARM CONTROL CENTER")
makeInfo(farm, "Farm chỉ hoạt động khi game của bạn cung cấp API phía Server. Bảng này không tự tạo nhiệm vụ, NPC hay phần thưởng.", 42)
local farmStatus = makeLabel(farm, "Trạng thái Farm: CHƯA KẾT NỐI", 13, COLORS.yellow, true)
farmStatus.Size = UDim2.new(1, -12, 0, 28)
farmStatus.Position = UDim2.fromOffset(6, 0)
local farmConnectInfo = makeInfo(farm, "Cần: ReplicatedStorage/OceanXRemotes/FarmStatus (RemoteFunction) do bạn tạo và xác thực ở Server.", 44)
local farmRefresh = makeButton(farm, "Kiểm tra kết nối Farm", 36)
local farmLogHeader = makeSection(farm, "FARM LOG")
local farmLogFrame = makePanel(farm, "FarmLogFrame", UDim2.new(1, 0, 0, 190), UDim2.new())
farmLogFrame.LayoutOrder = 10
local farmLog = Instance.new("ScrollingFrame")
farmLog.Size = UDim2.new(1, -12, 1, -12)
farmLog.Position = UDim2.fromOffset(6, 6)
farmLog.BackgroundTransparency = 1
farmLog.BorderSizePixel = 0
farmLog.ScrollBarThickness = 4
farmLog.ScrollBarImageColor3 = COLORS.ice
farmLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
farmLog.CanvasSize = UDim2.new()
farmLog.Parent = farmLogFrame
local farmLogLayout = Instance.new("UIListLayout")
farmLogLayout.Padding = UDim.new(0, 3)
farmLogLayout.Parent = farmLog
local farmLogPadding = Instance.new("UIPadding")
farmLogPadding.PaddingTop = UDim.new(0, 4)
farmLogPadding.PaddingLeft = UDim.new(0, 4)
farmLogPadding.Parent = farmLog

local spider = createPage("Spider AI")
makeSection(spider, "SPIDER AI V5 • LOCAL DIAGNOSTICS")
makeInfo(spider, "Giám sát các thành phần UI phía client, ghi nhận lỗi và kiểm tra kết nối. Không tự sửa mã nguồn hoặc tự cấp quyền.", 42)
local spiderStatus = makeLabel(spider, "● MONITORING", 14, COLORS.green, true)
spiderStatus.Size = UDim2.new(1, -12, 0, 28)
spiderStatus.Position = UDim2.fromOffset(6, 0)
local diagnostics = makePanel(spider, "Diagnostics", UDim2.new(1, 0, 0, 170), UDim2.new())
diagnostics.LayoutOrder = 10
local diagText = makeLabel(diagnostics, "Player UI: OK\nFarm: Chờ kết nối\nCombat: Chưa tích hợp\nRaid: Chưa tích hợp\nServer: Chưa kiểm tra", 13, COLORS.white, false)
diagText.Position = UDim2.fromOffset(12, 10)
diagText.Size = UDim2.new(1, -24, 1, -20)
diagText.TextYAlignment = Enum.TextYAlignment.Top
diagText.TextWrapped = true

local logsPage = createPage("Logs")
makeSection(logsPage, "SYSTEM LOG")
makeInfo(logsPage, "Nhật ký gần nhất của Ocean X Hub. Lỗi và cảnh báo được ghi ở đây.", 32)
local systemLogFrame = makePanel(logsPage, "SystemLogFrame", UDim2.new(1, 0, 0, 300), UDim2.new())
systemLogFrame.LayoutOrder = 10
local systemLog = Instance.new("ScrollingFrame")
systemLog.Size = UDim2.new(1, -12, 1, -12)
systemLog.Position = UDim2.fromOffset(6, 6)
systemLog.BackgroundTransparency = 1
systemLog.BorderSizePixel = 0
systemLog.ScrollBarThickness = 4
systemLog.ScrollBarImageColor3 = COLORS.ice
systemLog.AutomaticCanvasSize = Enum.AutomaticSize.Y
systemLog.CanvasSize = UDim2.new()
systemLog.Parent = systemLogFrame
local systemLayout = Instance.new("UIListLayout")
systemLayout.Padding = UDim.new(0, 3)
systemLayout.Parent = systemLog
local systemPadding = Instance.new("UIPadding")
systemPadding.PaddingTop = UDim.new(0, 4)
systemPadding.PaddingLeft = UDim.new(0, 4)
systemPadding.Parent = systemLog

local settings = createPage("Settings")
makeSection(settings, "VISUAL PROFILE")
local profileStatus = makeLabel(settings, "Đang dùng: NORMAL ICE", 13, COLORS.green, true)
profileStatus.Size = UDim2.new(1, -12, 0, 26)
profileStatus.Position = UDim2.fromOffset(6, 0)
local currentProfile = "NORMAL ICE"

local function addLog(target, text, severity)
    local colors = {INFO = COLORS.muted, WARN = COLORS.yellow, ERROR = COLORS.red, OK = COLORS.green}
    local row = makeLabel(target, os.date("%H:%M:%S") .. "  [" .. severity .. "]  " .. text, 11, colors[severity] or COLORS.white, false)
    row.Size = UDim2.new(1, -8, 0, 20)
    row.TextTruncate = Enum.TextTruncate.AtEnd
    local count = 0
    for _, child in ipairs(target:GetChildren()) do
        if child:IsA("TextLabel") then count += 1 end
    end
    while count > CONFIG.MAX_LOGS do
        local first
        for _, child in ipairs(target:GetChildren()) do
            if child:IsA("TextLabel") then first = child break end
        end
        if not first then break end
        first:Destroy()
        count -= 1
    end
    task.defer(function()
        target.CanvasPosition = Vector2.new(0, math.max(0, target.AbsoluteCanvasSize.Y))
    end)
end

local function log(text, severity)
    addLog(systemLog, text, severity or "INFO")
    addLog(farmLog, text, severity or "INFO")
end

local function setPage(name)
    if not pages[name] then return end
    currentPage = name
    for pageName, page in pairs(pages) do page.Visible = pageName == name end
    for pageName, b in pairs(navButtons) do
        b.BackgroundColor3 = pageName == name and COLORS.panel3 or COLORS.panel2
    end
end

local navNames = {"Home", "Farm", "Spider AI", "Logs", "Settings"}
for index, name in ipairs(navNames) do
    local b = makeButton(sidebar, name, 38)
    b.LayoutOrder = index
    navButtons[name] = b
    b.MouseButton1Click:Connect(function() setPage(name) end)
end

local bannerCollapsed = false
bannerToggle.MouseButton1Click:Connect(function()
    bannerCollapsed = not bannerCollapsed
    homeHeader.Visible = not bannerCollapsed
    bannerToggle.Text = bannerCollapsed and "Mở rộng hình banner" or "Thu gọn hình banner"
    log(bannerCollapsed and "Gojo banner collapsed" or "Gojo banner expanded", "INFO")
end)

local function checkFarmConnection()
    farmStatus.Text = "Trạng thái Farm: ĐANG KIỂM TRA..."
    farmStatus.TextColor3 = COLORS.yellow
    local folder = ReplicatedStorage:FindFirstChild(CONFIG.FARM_REMOTE_FOLDER)
    local remote = folder and folder:FindFirstChild(CONFIG.FARM_REMOTE_NAME)
    if not remote or not remote:IsA("RemoteFunction") then
        farmStatus.Text = "Trạng thái Farm: CHƯA KẾT NỐI"
        farmStatus.TextColor3 = COLORS.yellow
        log("Farm chưa kết nối: thiếu RemoteFunction OceanXRemotes/FarmStatus ở ReplicatedStorage.", "WARN")
        return
    end

    local ok, result = pcall(function()
        return remote:InvokeServer()
    end)
    if not ok then
        farmStatus.Text = "Trạng thái Farm: LỖI KẾT NỐI"
        farmStatus.TextColor3 = COLORS.red
        log("FarmStatus InvokeServer thất bại: " .. tostring(result), "ERROR")
        return
    end
    if typeof(result) == "table" and result.ready == true then
        farmStatus.Text = "Trạng thái Farm: ĐÃ KẾT NỐI"
        farmStatus.TextColor3 = COLORS.green
        log("Farm server báo sẵn sàng.", "OK")
    else
        farmStatus.Text = "Trạng thái Farm: SERVER CHƯA SẴN SÀNG"
        farmStatus.TextColor3 = COLORS.yellow
        log("Server Farm phản hồi nhưng chưa sẵn sàng hoặc dữ liệu không hợp lệ.", "WARN")
    end
end
farmRefresh.MouseButton1Click:Connect(checkFarmConnection)

local function setProfile(profile)
    currentProfile = profile
    profileStatus.Text = "Đang dùng: " .. profile
    profileStatus.TextColor3 = profile == "ULTRA ICE" and COLORS.ice or profile == "LITE ICE" and COLORS.green or COLORS.yellow
    local mainStroke = main:FindFirstChildWhichIsA("UIStroke")
    if mainStroke then
        mainStroke.Transparency = profile == "ULTRA ICE" and 0.05 or profile == "LITE ICE" and 0.55 or 0.22
        mainStroke.Thickness = profile == "ULTRA ICE" and 2 or 1.5
    end
    log("Visual profile changed to " .. profile, "INFO")
end

for _, profile in ipairs({"NORMAL ICE", "ULTRA ICE", "LITE ICE"}) do
    local b = makeButton(settings, profile, 36)
    b.MouseButton1Click:Connect(function() setProfile(profile) end)
end

local restoreButton = makeButton(gui, "OCEAN X", 42)
restoreButton.Size = UDim2.fromOffset(110, 42)
restoreButton.Position = UDim2.new(0, 18, 0.5, -21)
restoreButton.Visible = false
restoreButton.BackgroundColor3 = COLORS.panel

minimizeButton.MouseButton1Click:Connect(function()
    main.Visible = false
    restoreButton.Visible = true
end)
closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)
restoreButton.MouseButton1Click:Connect(function()
    main.Visible = true
    restoreButton.Visible = false
end)

-- Drag the main window from its title bar.
local dragging = false
local dragInput, dragStart, startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

-- Basic client diagnostics. This does not claim to inspect server internals.
local function refreshDiagnostics()
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local playerState = humanoid and "OK" or "Character/Humanoid chưa sẵn sàng"
    local folder = ReplicatedStorage:FindFirstChild(CONFIG.FARM_REMOTE_FOLDER)
    local remote = folder and folder:FindFirstChild(CONFIG.FARM_REMOTE_NAME)
    local farmState = remote and remote:IsA("RemoteFunction") and "RemoteFunction có mặt" or "Chờ kết nối"
    diagText.Text = "Player: " .. playerState ..
        "\nFarm: " .. farmState ..
        "\nCombat: Chưa tích hợp" ..
        "\nRaid: Chưa tích hợp" ..
        "\nServer: Client không thể xác minh toàn bộ server"
end

player.CharacterAdded:Connect(function()
    task.wait(0.4)
    refreshDiagnostics()
    log("Nhân vật đã hồi sinh.", "INFO")
end)

local errorConnection = LogService.MessageOut:Connect(function(message, messageType)
    if messageType == Enum.MessageType.MessageError then
        log("Client error: " .. tostring(message), "ERROR")
    end
end)

task.spawn(function()
    while gui.Parent do
        refreshDiagnostics()
        task.wait(5)
    end
end)

-- Responsive scale for smaller screens.
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local scale = math.min(1, viewport.X / 940, viewport.Y / 640)
    local uiScale = main:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
    uiScale.Scale = math.max(0.68, scale)
    uiScale.Parent = main
end
updateScale()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

setPage("Home")
setProfile("NORMAL ICE")
log("Ocean X Hub V5.0 initialized. Studio UI ready.", "OK")
log("Farm requires a server-owned FarmStatus RemoteFunction.", "WARN")
