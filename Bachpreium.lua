-- Bachpreium: VoidRift key gate and red UI skin for Blox Fruits.
-- The protected Blox Fruits code is fetched after the key is verified.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end
local global = type(getgenv) == "function" and getgenv() or _G
if type(global.BachpreiumCleanup) == "function" then
    pcall(global.BachpreiumCleanup)
end
local connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    connections[#connections + 1] = connection
    return connection
end

local VERIFY_URL = "https://voidrift-keys.ngocbachkhongny.workers.dev/api/verify"
local SESSION_FILE = "VoidRift_session.json" -- Reuse the same device and key as VoidRift.
local SOURCE_ROOT = "https://raw.githubusercontent.com/teddyhubdev/diepvy/refs/heads/main/"
local LOADER_URL = "https://raw.githubusercontent.com/ngocbachkhongchoi-eng/scripbachvip/main/Bachpreium.lua"
local sourceFile = "BloxFruits.lua"
if game.PlaceId == 107778070777162 then
    warn("Bachpreium chỉ hỗ trợ Blox Fruits")
    return
end

local old = playerGui:FindFirstChild("BachpreiumGate")
if old then old:Destroy() end

local RED = Color3.fromRGB(226, 39, 65)
local RED_DARK = Color3.fromRGB(73, 12, 25)
local RED_PALE = Color3.fromRGB(255, 228, 232)
local BG = Color3.fromRGB(17, 7, 12)
local PANEL = Color3.fromRGB(33, 8, 16)
local MUTED = Color3.fromRGB(194, 151, 160)
local ERROR = Color3.fromRGB(255, 122, 143)
local RED_GRADIENT = ColorSequence.new(Color3.fromRGB(127, 23, 40), RED_DARK)
local verifiedUntil
local activeKey

local function new(className, parent, props)
    local object = Instance.new(className)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    new("UICorner", object, { CornerRadius = UDim.new(0, radius) })
end
local function tween(object, seconds, props)
    local animation = TweenService:Create(object,
        TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    animation:Play()
end
local function notify(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = "bachpreium", Text = message, Duration = 5 })
    end)
end

local gui = new("ScreenGui", playerGui, {
    Name = "BachpreiumGate", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 100000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
global.BachpreiumCleanup = function()
    for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
    if gui and gui.Parent then gui:Destroy() end
end
local shade = new("Frame", gui, {
    Name = "Shade", Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4,
    BorderSizePixel = 0,
})
local shadow = new("Frame", gui, {
    Name = "Shadow", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 11, 0.5, 16), Size = UDim2.new(0.82, 0, 0, 305),
    BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.38,
    BorderSizePixel = 0,
})
new("UISizeConstraint", shadow, { MaxSize = Vector2.new(520, 305) })
round(shadow, 18)
local card = new("Frame", gui, {
    Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0.82, 0, 0, 305),
    BackgroundColor3 = BG, BorderSizePixel = 0, Active = true,
})
new("UISizeConstraint", card, { MaxSize = Vector2.new(520, 305) })
round(card, 18)
new("UIGradient", card, {
    Rotation = 125,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(70, 15, 28)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(29, 9, 17)),
        ColorSequenceKeypoint.new(1, BG),
    }),
})
new("UIStroke", card, { Color = RED, Thickness = 2, Transparency = 0.1 })
local scale = new("UIScale", card, { Scale = 0.86 })
local topLine = new("Frame", card, {
    Position = UDim2.new(0, 20, 0, 16), Size = UDim2.new(1, -40, 0, 4),
    BackgroundColor3 = RED, BorderSizePixel = 0,
})
round(topLine, 3)
new("UIGradient", topLine, {
    Color = ColorSequence.new(RED_PALE, RED), Rotation = 10,
})
local title = new("TextLabel", card, {
    Position = UDim2.new(0, 24, 0, 38), Size = UDim2.new(1, -80, 0, 36),
    BackgroundTransparency = 1, Text = "bachpreium", Font = Enum.Font.GothamBlack,
    TextSize = 28, TextColor3 = RED_PALE, TextXAlignment = Enum.TextXAlignment.Left,
})
local subtitle = new("TextLabel", card, {
    Position = UDim2.new(0, 25, 0, 80), Size = UDim2.new(1, -50, 0, 25),
    BackgroundTransparency = 1, Text = "BLOX FRUITS",
    Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = MUTED,
    TextXAlignment = Enum.TextXAlignment.Left,
})
local close = new("TextButton", card, {
    Position = UDim2.new(1, -54, 0, 35), Size = UDim2.fromOffset(30, 30),
    BackgroundColor3 = RED_DARK, Text = "X", Font = Enum.Font.GothamBold,
    TextSize = 16, TextColor3 = RED_PALE, BorderSizePixel = 0,
})
round(close, 8)
local keyBox = new("TextBox", card, {
    Position = UDim2.new(0, 24, 0, 119), Size = UDim2.new(1, -48, 0, 51),
    BackgroundColor3 = Color3.fromRGB(24, 7, 13), BorderSizePixel = 0,
    Text = "", PlaceholderText = "Vui lòng nhập key ở đây", ClearTextOnFocus = false,
    Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = RED_PALE,
    PlaceholderColor3 = MUTED, TextXAlignment = Enum.TextXAlignment.Left,
})
round(keyBox, 11)
new("UIStroke", keyBox, { Color = RED_DARK, Thickness = 1.5 })
new("UIPadding", keyBox, { PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13) })
local button = new("TextButton", card, {
    Position = UDim2.new(0, 24, 0, 185), Size = UDim2.new(1, -48, 0, 49),
    BackgroundColor3 = RED, BorderSizePixel = 0, Text = "CHECK KEY",
    Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = Color3.new(1, 1, 1),
})
round(button, 11)
new("UIGradient", button, { Color = ColorSequence.new(Color3.fromRGB(255, 78, 92), RED), Rotation = 90 })
local status = new("TextLabel", card, {
    Position = UDim2.new(0, 25, 0, 246), Size = UDim2.new(1, -50, 0, 43),
    BackgroundTransparency = 1, Text = "Nhập key VoidRift để mở Blox Fruits",
    Font = Enum.Font.Gotham, TextSize = 13, TextColor3 = MUTED,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
})
local bubble = new("TextButton", gui, {
    Name = "OpenKey", Position = UDim2.new(0, 22, 0.25, 0), Size = UDim2.fromOffset(49, 49),
    BackgroundColor3 = RED_DARK, BorderSizePixel = 0, Text = "KEY",
    Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = RED_PALE,
    Visible = false, Active = true,
})
round(bubble, 25)
new("UIStroke", bubble, { Color = RED, Thickness = 2 })

local function showCard(visible)
    shade.Visible = visible
    shadow.Visible = visible
    card.Visible = visible
    bubble.Visible = not visible
    if visible then
        scale.Scale = 0.86
        tween(scale, 0.3, { Scale = 1 })
    end
end
local function hideGate()
    shade.Visible = false
    shadow.Visible = false
    card.Visible = false
    bubble.Visible = false
end
connect(close.Activated, function() showCard(false) end)
connect(bubble.Activated, function() showCard(true) end)
showCard(true)

-- Drag the card by its title; this also works with touch screens.
local dragging, dragStart, cardStart
connect(title.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or
       input.UserInputType == Enum.UserInputType.Touch then
        dragging = input
        dragStart = input.Position
        cardStart = card.Position
    end
end)
connect(UserInputService.InputChanged, function(input)
    if dragging and (input == dragging or
       (dragging.UserInputType == Enum.UserInputType.MouseButton1 and
        input.UserInputType == Enum.UserInputType.MouseMovement)) then
        local delta = input.Position - dragStart
        local pos = UDim2.new(cardStart.X.Scale, cardStart.X.Offset + delta.X,
            cardStart.Y.Scale, cardStart.Y.Offset + delta.Y)
        card.Position = pos
        shadow.Position = UDim2.new(pos.X.Scale, pos.X.Offset + 11,
            pos.Y.Scale, pos.Y.Offset + 16)
    end
end)
connect(UserInputService.InputEnded, function(input)
    if input == dragging then dragging = nil end
end)

local function requestApi()
    if type(request) == "function" then return request end
    if type(http_request) == "function" then return http_request end
    if syn and type(syn.request) == "function" then return syn.request end
    if http and type(http.request) == "function" then return http.request end
    if fluxus and type(fluxus.request) == "function" then return fluxus.request end
end
local function validDeviceId(id)
    return type(id) == "string" and id:match(
        "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") ~= nil
end
local deviceId, savedKey
local function saveSession(key)
    if type(writefile) ~= "function" or type(readfile) ~= "function" or not deviceId then
        return false
    end
    local content = HttpService:JSONEncode({ deviceId = deviceId, key = key or "", userId = player.UserId })
    local ok, stored = pcall(function()
        writefile(SESSION_FILE, content)
        return readfile(SESSION_FILE) == content
    end)
    if ok and stored then savedKey = key; return true end
    return false
end
local function loadSession()
    if type(writefile) ~= "function" or type(readfile) ~= "function" then return false end
    local ok, text = pcall(readfile, SESSION_FILE)
    if ok and type(text) == "string" then
        local decoded, data = pcall(function() return HttpService:JSONDecode(text) end)
        if decoded and type(data) == "table" then
            if validDeviceId(data.deviceId) then deviceId = data.deviceId:lower() end
            if data.userId == player.UserId and type(data.key) == "string" then
                savedKey = data.key
            end
        end
    end
    if not deviceId then
        deviceId = HttpService:GenerateGUID(false):lower()
        if not saveSession(nil) then deviceId = nil; return false end
    end
    return true
end

-- The original files are protected. Rebrand only GUI instances they create;
-- avoid renaming Instance.Name because their own code may use those names.
local function replaceBrand(value)
    if type(value) ~= "string" then return value end
    local result = value:gsub("[Tt][Ee][Dd][Dd][Yy][%s_%-]*[Hh][Uu][Bb]", "bachpreium")
    result = result:gsub("[Tt][Ee][Dd][Dd][Yy]", "bachpreium")
    -- RichText font tags can retain purple even after TextColor3 changes.
    result = result:gsub("#(%x%x)(%x%x)(%x%x)", function(red, green, blue)
        local r, g, b = tonumber(red, 16), tonumber(green, 16), tonumber(blue, 16)
        if r and g and b and r > 65 and b > r * 0.85 and b > g * 1.2 then
            return "#E22741"
        end
        return "#" .. red .. green .. blue
    end)
    result = result:gsub('color%s*=%s*"[^"]+"', 'color="#E22741"')
    result = result:gsub("color%s*=%s*'[^']+'", "color='#E22741'")
    if result:lower():find("tap the logo", 1, true) then
        return "The menu starts hidden. Press Ctrl or tap MENU to open it."
    end
    return result
end
local timerLabels = setmetatable({}, { __mode = "k" })
local brandedRoots = setmetatable({}, { __mode = "k" })
local replacedImages = setmetatable({}, { __mode = "k" })
local logoAssets = {}
local watchedRoots = setmetatable({}, { __mode = "k" })
local freshGuis = setmetatable({}, { __mode = "k" })
local floatingMenus = setmetatable({}, { __mode = "k" })
local blankedShells = setmetatable({}, { __mode = "k" })
local sourceGuiWindow = false
local function logoContainers(root)
    local result, seen = {}, {}
    local function add(container)
        if container and not seen[container] then
            seen[container] = true
            result[#result + 1] = container
        end
    end
    add(root)
    add(playerGui)
    add(CoreGui)
    if type(gethui) == "function" then
        local ok, container = pcall(gethui)
        if ok and typeof(container) == "Instance" then add(container) end
    end
    return result
end
local function replaceLogoImage(image)
    if replacedImages[image] or not image.Parent then return end
    if not (image:IsA("ImageLabel") or image:IsA("ImageButton")) then return end
    if image.AbsoluteSize.X > 90 or image.AbsoluteSize.Y > 90 then return end
    replacedImages[image] = true
    image.ImageTransparency = 1
    image.BackgroundTransparency = 1
    connect(image:GetPropertyChangedSignal("ImageTransparency"), function()
        if image.Parent and image.ImageTransparency ~= 1 then image.ImageTransparency = 1 end
    end)
    connect(image:GetPropertyChangedSignal("BackgroundTransparency"), function()
        if image.Parent and image.BackgroundTransparency ~= 1 then
            image.BackgroundTransparency = 1
        end
    end)
    local old = image:FindFirstChild("BachpreiumCustomLogo")
    if old then old:Destroy() end
end
local function looksLikeFloatingLogo(image)
    if image.Image == "" then return false end
    local root = image:FindFirstAncestorOfClass("ScreenGui")
    if not root or root == gui or root.Name == "RobloxGui" then return false end
    -- An icon hidden by an earlier loader may already exist when this runs.
    if not (freshGuis[root] or watchedRoots[root]) and
       image.ImageTransparency < 0.98 then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local view, size, pos = camera.ViewportSize, image.AbsoluteSize, image.AbsolutePosition
    if view.X <= 0 or view.Y <= 0 or size.X < 32 or size.Y < 32 or
       size.X > 90 or size.Y > 90 or math.abs(size.X - size.Y) > 18 then
        return false
    end
    if pos.X < 0 or pos.X > view.X * 0.18 then return false end
    return (pos.Y >= view.Y * 0.88 and pos.Y <= view.Y) or
        (pos.Y >= view.Y * 0.08 and pos.Y <= view.Y * 0.28)
end
local function blankLogoShell(object)
    if blankedShells[object] then return end
    blankedShells[object] = true
    object.BackgroundTransparency = 1
    connect(object:GetPropertyChangedSignal("BackgroundTransparency"), function()
        if object.Parent and object.BackgroundTransparency ~= 1 then
            object.BackgroundTransparency = 1
        end
    end)
    if object:IsA("ImageLabel") or object:IsA("ImageButton") then
        object.ImageTransparency = 1
        connect(object:GetPropertyChangedSignal("ImageTransparency"), function()
            if object.Parent and object.ImageTransparency ~= 1 then
                object.ImageTransparency = 1
            end
        end)
    end
end
local function decorateFloatingMenu(image)
    local root = image:FindFirstAncestorOfClass("ScreenGui")
    if not root or (floatingMenus[root] and floatingMenus[root].Parent) then return end
    local shell = image
    local node = image.Parent
    for _ = 1, 3 do
        if not node or not node:IsA("GuiObject") then break end
        local size, pos = node.AbsoluteSize, node.AbsolutePosition
        if size.X > 110 or size.Y > 110 or size.X < 32 or size.Y < 32 or
           math.abs(pos.X - image.AbsolutePosition.X) > 22 or
           math.abs(pos.Y - image.AbsolutePosition.Y) > 22 then break end
        shell = node
        node = node.Parent
    end
    node = image
    while node and node:IsA("GuiObject") do
        blankLogoShell(node)
        if node == shell then break end
        node = node.Parent
    end
    local existing = shell:FindFirstChild("BachpreiumMenuText", true)
    if existing and existing:IsA("TextLabel") then
        floatingMenus[root] = existing
        return
    end
    local label = new("TextLabel", shell, {
        Name = "BachpreiumMenuText", Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = RED_DARK, BackgroundTransparency = 0,
        BorderSizePixel = 0, Text = "MENU", Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = RED_PALE, TextScaled = false,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Active = false, Selectable = false, ZIndex = shell.ZIndex + 2,
    })
    pcall(function() label.InputSink = Enum.InputSink.None end)
    round(label, 8)
    floatingMenus[root] = label
end
local function hideLogoIfPresent(image)
    if not image.Parent then return end
    local floating = (image:IsA("ImageLabel") or image:IsA("ImageButton")) and
        looksLikeFloatingLogo(image)
    if (image:IsA("ImageLabel") or image:IsA("ImageButton")) and
       (logoAssets[image.Image] or floating) then
        replaceLogoImage(image)
        if floating then decorateFloatingMenu(image) end
    end
end
local logoScanRunning, logoScanPending = false, false
local function scanForMatchingLogos()
    if logoScanRunning then
        logoScanPending = true
        return
    end
    logoScanRunning = true
    task.spawn(function()
        repeat
            logoScanPending = false
            for _, container in ipairs(logoContainers()) do
                local ok, descendants = pcall(function() return container:GetDescendants() end)
                if ok then
                    for index, image in ipairs(descendants) do
                        if image:IsA("ImageLabel") or image:IsA("ImageButton") then
                            hideLogoIfPresent(image)
                        end
                        if index % 70 == 0 then task.wait() end
                    end
                end
            end
        until not logoScanPending
        logoScanRunning = false
    end)
end
local function scanRootLogos(root)
    if not root.Parent then return end
    task.spawn(function()
        for index, image in ipairs(root:GetDescendants()) do
            if image:IsA("ImageLabel") or image:IsA("ImageButton") then
                hideLogoIfPresent(image)
            end
            if index % 70 == 0 then task.wait() end
        end
    end)
end
local function findOriginalLogo(root, titleLabel)
    local titlePosition = titleLabel.AbsolutePosition
    local best, bestScore
    for _, container in ipairs(logoContainers(titleLabel.Parent or root)) do
        local ok, descendants = pcall(function() return container:GetDescendants() end)
        if ok then
            for index, object in ipairs(descendants) do
                if (object:IsA("ImageLabel") or object:IsA("ImageButton")) and object.Image ~= "" then
                    local size, position = object.AbsoluteSize, object.AbsolutePosition
                    local dx, dy = position.X - titlePosition.X, position.Y - titlePosition.Y
                    if size.X >= 10 and size.X <= 70 and size.Y >= 10 and size.Y <= 70 and
                       dx >= -270 and dx <= 60 and math.abs(dy) <= 24 then
                        local score = math.abs(dy) + math.abs(dx + 18) * 0.04
                        if not bestScore or score < bestScore then
                            best, bestScore = object, score
                        end
                    end
                end
                if index % 70 == 0 then task.wait() end
            end
        end
        if bestScore and bestScore < 5 then break end
    end
    if not best then return false end
    local newlyFound = not logoAssets[best.Image]
    logoAssets[best.Image] = true
    replaceLogoImage(best)
    local fallback = titleLabel:FindFirstChild("BachpreiumMenuLogo")
    if fallback then fallback:Destroy() end
    if newlyFound then scanForMatchingLogos() end
    return true
end
local notificationLogoScans = setmetatable({}, { __mode = "k" })
local function scanNotificationLogo(label)
    if notificationLogoScans[label] then return end
    local plain = label.Text:gsub("<[^>]+>", ""):lower()
    if not plain:find("bachpreium notification", 1, true) then return end
    local root = label:FindFirstAncestorOfClass("ScreenGui")
    if not root then return end
    notificationLogoScans[label] = true
    task.defer(function()
        if label.Parent then findOriginalLogo(root, label) end
    end)
    for _, delaySeconds in ipairs({ 0.05, 0.2, 0.8, 2 }) do
        task.delay(delaySeconds, function()
            if label.Parent then findOriginalLogo(root, label) end
        end)
    end
end
local function remainingText()
    if verifiedUntil == -1 then return "KEY  VĨNH VIỄN" end
    local seconds = math.max(0, math.floor((verifiedUntil or 0) - os.time()))
    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds % 86400 / 3600)
    local minutes = math.floor(seconds % 3600 / 60)
    local rest = seconds % 60
    if days > 0 then
        return string.format("KEY  %dd %02d:%02d:%02d", days, hours, minutes, rest)
    end
    return string.format("KEY  %02d:%02d:%02d", hours, minutes, rest)
end
local function addMenuBrand(label)
    if not label:IsA("TextLabel") and not label:IsA("TextButton") then return end
    local value = label.Text:lower()
    if not value:find("bachpreium", 1, true) or
       not value:find("blox", 1, true) then return end
    local root = label:FindFirstAncestorOfClass("ScreenGui")
    if not root or brandedRoots[root] then return end
    brandedRoots[root] = true
    local oldLogo = label:FindFirstChild("BachpreiumMenuLogo")
    if oldLogo then oldLogo:Destroy() end
    local oldTimer = label:FindFirstChild("BachpreiumKeyTimer")
    if oldTimer then oldTimer:Destroy() end
    local timer = new("TextLabel", label, {
        Name = "BachpreiumKeyTimer", AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -4, 0, 0), Size = UDim2.fromOffset(145, 22),
        BackgroundColor3 = RED_DARK, BackgroundTransparency = 0.18,
        BorderSizePixel = 0, Text = remainingText(), Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = RED_PALE,
        TextXAlignment = Enum.TextXAlignment.Center, ZIndex = label.ZIndex + 2,
    })
    round(timer, 6)
    timerLabels[timer] = true
    for _, delaySeconds in ipairs({ 0.2, 0.8, 2 }) do
        task.delay(delaySeconds, function()
            if label.Parent then findOriginalLogo(root, label) end
        end)
    end
end
local hiddenInfo = setmetatable({}, { __mode = "k" })
local function hideInfoRow(object)
    local target = object
    local ancestor = object.Parent
    for _ = 1, 4 do
        if not ancestor or ancestor:IsA("ScreenGui") then break end
        if ancestor:IsA("GuiButton") then
            target = ancestor
            break
        end
        if ancestor:IsA("GuiObject") then
            local height = ancestor.AbsoluteSize.Y
            if height > 0 and height <= 65 and ancestor.AbsoluteSize.X <= 700 then
                target = ancestor
            elseif height > 65 then
                break
            end
        end
        ancestor = ancestor.Parent
    end
    if hiddenInfo[target] then return target end
    hiddenInfo[target] = true
    target.Visible = false
    if target ~= object or object:IsA("GuiButton") then
        target.Size = UDim2.fromOffset(0, 0)
        connect(target:GetPropertyChangedSignal("Size"), function()
            if target.Parent then
                local size = target.Size
                if size.X.Scale ~= 0 or size.X.Offset ~= 0 or
                   size.Y.Scale ~= 0 or size.Y.Offset ~= 0 then
                    target.Size = UDim2.fromOffset(0, 0)
                end
            end
        end)
    end
    connect(target:GetPropertyChangedSignal("Visible"), function()
        if target.Visible then target.Visible = false end
    end)
    return target
end
local function hideInfoTab(object)
    local text = object.Text:gsub("<[^>]+>", "")
    text = text:gsub("^%s+", ""):gsub("%s+$", ""):lower()
    if text ~= "info" and not text:find("^copy discord") then return false end
    local target = hideInfoRow(object)
    if target == object then
        task.delay(0.25, function()
            if object.Parent then hideInfoRow(object) end
        end)
    end
    return true
end
local themed = setmetatable({}, { __mode = "k" })
local accentBackground = setmetatable({}, { __mode = "k" })
local function isPurple(color)
    return color.R > 0.2 and color.B > 0.35 and
        color.B > color.G * 1.3 and color.R > color.G * 1.1
end
local function themeObject(object)
    if themed[object] then return end
    if object.Name == "BachpreiumMenuLogo" or object.Name == "BachpreiumMenuText" or
       object.Name == "BachpreiumKeyTimer" or
       object.Name == "BachpreiumCustomLogo" or
       object:FindFirstAncestor("BachpreiumMenuLogo") or
       object:FindFirstAncestor("BachpreiumMenuText") or
       object:FindFirstAncestor("BachpreiumCustomLogo") then return end
    themed[object] = true
    local function paint()
      pcall(function()
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            if hideInfoTab(object) then return end
            local changed = replaceBrand(object.Text)
            if object.Text ~= changed then object.Text = changed end
            if object.TextColor3 ~= RED_PALE then object.TextColor3 = RED_PALE end
            if object.TextStrokeColor3 ~= RED_DARK then object.TextStrokeColor3 = RED_DARK end
            addMenuBrand(object)
            scanNotificationLogo(object)
            if object:IsA("TextBox") then
                local placeholder = replaceBrand(object.PlaceholderText)
                if object.PlaceholderText ~= placeholder then object.PlaceholderText = placeholder end
                if object.PlaceholderColor3 ~= MUTED then object.PlaceholderColor3 = MUTED end
            end
        end
        if object:IsA("GuiObject") then
            local current = object.BackgroundColor3
            local accent = isPurple(current) or
                (accentBackground[object] and current == RED)
            accentBackground[object] = accent
            local base = (object:IsA("TextButton") or object:IsA("ImageButton"))
                and RED_DARK or PANEL
            local wanted = accent and RED or base
            if current ~= wanted then object.BackgroundColor3 = wanted end
            if object.BorderColor3 ~= RED then object.BorderColor3 = RED end
        end
        if object:IsA("ImageButton") or object:IsA("ImageLabel") then
            if logoAssets[object.Image] then
                replaceLogoImage(object)
            end
            if object.ImageColor3 ~= RED then object.ImageColor3 = RED end
        end
        if object:IsA("UIStroke") and object.Color ~= RED then object.Color = RED end
        if object:IsA("UIGradient") then
            if object.Color ~= RED_GRADIENT then object.Color = RED_GRADIENT end
        end
        if object:IsA("ScrollingFrame") and object.ScrollBarImageColor3 ~= RED then
            object.ScrollBarImageColor3 = RED
        end
      end)
    end
    paint()
    -- Protected menu code may set colors after parenting an object. Apply the
    -- red skin again when those visible properties change, without polling.
    local queued = false
    local function repaint()
        if queued then return end
        queued = true
        task.defer(function()
            queued = false
            if object.Parent then paint() end
        end)
    end
    pcall(function()
        if object:IsA("GuiObject") then
            connect(object:GetPropertyChangedSignal("BackgroundColor3"), repaint)
            connect(object:GetPropertyChangedSignal("BackgroundTransparency"), repaint)
            connect(object:GetPropertyChangedSignal("BorderColor3"), repaint)
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            connect(object:GetPropertyChangedSignal("Text"), repaint)
            connect(object:GetPropertyChangedSignal("TextColor3"), repaint)
            connect(object:GetPropertyChangedSignal("TextStrokeColor3"), repaint)
        end
        if object:IsA("UIStroke") or object:IsA("UIGradient") then
            connect(object:GetPropertyChangedSignal("Color"), repaint)
        end
        if object:IsA("ImageButton") or object:IsA("ImageLabel") then
            connect(object:GetPropertyChangedSignal("ImageColor3"), repaint)
        end
    end)
end
local function themeRoot(root)
    if watchedRoots[root] or root == gui then return end
    watchedRoots[root] = true
    connect(root.DescendantAdded, function(object) task.defer(themeObject, object) end)
    task.spawn(function()
        for index, object in ipairs(root:GetDescendants()) do
            themeObject(object)
            if index % 60 == 0 then task.wait() end
        end
    end)
end
local candidateRoots = setmetatable({}, { __mode = "k" })
local function watchCandidate(root)
    if candidateRoots[root] or root == gui then return end
    candidateRoots[root] = true
    local function inspect(object)
        if watchedRoots[root] or not root.Parent then return end
        local name = object.Name:lower()
        if name:find("teddy", 1, true) or name:find("bachpreium", 1, true) then
            themeRoot(root)
            return
        end
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            local function inspectText()
                if watchedRoots[root] then return end
                local value = object.Text:lower()
                if value:find("teddy", 1, true) or value:find("bachpreium", 1, true) then
                    themeRoot(root)
                end
            end
            inspectText()
            if not watchedRoots[root] then
                connect(object:GetPropertyChangedSignal("Text"), inspectText)
            end
        end
    end
    if root.Name:lower():find("teddy", 1, true) or
       root.Name:lower():find("bachpreium", 1, true) then
        themeRoot(root)
        return
    end
    connect(root.DescendantAdded, inspect)
    task.spawn(function()
        for index, object in ipairs(root:GetDescendants()) do
            inspect(object)
            if watchedRoots[root] then break end
            if index % 60 == 0 then task.wait() end
        end
    end)
end
local function watchNewGuis()
    local containers = { playerGui, CoreGui }
    if type(gethui) == "function" then
        local ok, container = pcall(gethui)
        if ok and typeof(container) == "Instance" then table.insert(containers, container) end
    end
    local seen = {}
    for _, container in ipairs(containers) do
        if not seen[container] then
            seen[container] = true
            pcall(function()
                for _, child in ipairs(container:GetChildren()) do
                    if child:IsA("ScreenGui") then watchCandidate(child) end
                end
                connect(container.DescendantAdded, function(child)
                    if child:IsA("ScreenGui") then
                        if sourceGuiWindow then freshGuis[child] = true end
                        watchCandidate(child)
                        for _, delaySeconds in ipairs({ 0.2, 1 }) do
                            task.delay(delaySeconds, scanRootLogos, child)
                        end
                    elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
                        task.defer(hideLogoIfPresent, child)
                        task.delay(0.15, hideLogoIfPresent, child)
                    end
                end)
            end)
        end
    end
end

local busy, verified, sourceLoaded = false, false, false
local verifyAttempt = 0
local function setStatus(message, color)
    status.Text = message
    status.TextColor3 = color or MUTED
end
local function launchSource()
    if sourceLoaded then
        for root in pairs(brandedRoots) do
            if root.Parent then root.Enabled = true end
        end
        return
    end
    sourceLoaded = true
    watchNewGuis()
    for _, delaySeconds in ipairs({ 0.2, 1, 3, 6 }) do
        task.delay(delaySeconds, scanForMatchingLogos)
    end
    local sessionTag = tostring(game.JobId) .. ":" .. sourceFile
    if global.BachpreiumOriginalLoaded == sessionTag then return end
    task.spawn(function()
        local ok, err = pcall(function()
            local source = game:HttpGet(SOURCE_ROOT .. sourceFile)
            if type(source) ~= "string" or #source < 100 then error("Không tải được mã gốc") end
            local run, compileError = loadstring(source)
            if not run then error(compileError or "Không biên dịch được mã gốc") end
            global.BachpreiumOriginalLoaded = sessionTag
            sourceGuiWindow = true
            task.delay(20, function() sourceGuiWindow = false end)
            run()
        end)
        if not ok then
            if global.BachpreiumOriginalLoaded == sessionTag then
                global.BachpreiumOriginalLoaded = nil
            end
            sourceLoaded = false
            showCard(true)
            setStatus("Mã gốc không mở được: " .. tostring(err), ERROR)
            button.Text = "THỬ MỞ LẠI"
            notify("Không mở được chức năng gốc")
        end
    end)
end
local startTimer
local function verify(optionalKey)
    if busy then return end
    if verified then launchSource(); return end
    local value = type(optionalKey) == "string" and optionalKey or keyBox.Text
    local key = value:gsub("^%s+", ""):gsub("%s+$", "")
    if #key ~= 32 or key:sub(1, 9) ~= "VoidRift-" then
        setStatus("Key cần có dạng VoidRift-XXXXX-XXXXX-XXXXX-XXXXX", ERROR)
        return
    end
    local send = requestApi()
    if not send then
        setStatus("Ứng dụng chạy script không hỗ trợ HTTP request", ERROR)
        return
    end
    if not loadSession() then
        setStatus("Cần quyền đọc và lưu tệp để gắn key với thiết bị này", ERROR)
        return
    end
    busy = true
    verifyAttempt += 1
    local thisAttempt = verifyAttempt
    button.Text = "ĐANG KIỂM TRA..."
    setStatus("Đang kiểm tra key VoidRift...")
    task.delay(15, function()
        if busy and verifyAttempt == thisAttempt then
            verifyAttempt += 1
            busy = false
            button.Text = "CHECK KEY"
            setStatus("Máy chủ key phản hồi quá lâu; hãy thử lại", ERROR)
        end
    end)
    task.spawn(function()
        local ok, result = pcall(function()
            local response = send({
                Url = VERIFY_URL, Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({ key = key, deviceId = deviceId }),
            })
            if type(response) ~= "table" then error("Phản hồi không hợp lệ") end
            local code = tonumber(response.StatusCode or response.Status or 0) or 0
            if code < 200 or code >= 300 then error("HTTP " .. tostring(code)) end
            return HttpService:JSONDecode(response.Body or response.body or "{}")
        end)
        if thisAttempt ~= verifyAttempt or not gui.Parent then return end
        busy = false
        button.Text = "CHECK KEY"
        if ok and type(result) == "table" and result.valid == true then
            local expiresAt = tonumber(result.expiresAt)
            if not expiresAt then
                setStatus("Máy chủ key không trả về thời hạn hợp lệ", ERROR)
                return
            end
            verified = true
            activeKey = key
            verifiedUntil = expiresAt
            if not saveSession(key) then
                setStatus("Key đúng nhưng chưa lưu được trên thiết bị", ERROR)
            end
            keyBox.Text = ""
            keyBox.PlaceholderText = "Key đã xác thực"
            keyBox.Visible = false
            button.Text = "MỞ CHỨC NĂNG"
            setStatus("Chào mừng ae thành công vô scrip", RED_PALE)
            notify("Chào mừng ae thành công vô scrip")
            hideGate()
            launchSource()
            startTimer()
        elseif ok and type(result) == "table" and result.reason == "device_bound" then
            setStatus("Key này đã gắn với thiết bị khác", ERROR)
        elseif ok then
            setStatus("Key sai, hết hạn hoặc đã bị thu hồi", ERROR)
        else
            setStatus("Không kết nối được máy chủ key: " .. tostring(result), ERROR)
        end
    end)
end
local timerStarted = false
local function expiredKey()
    if not verified then return end
    verified = false
    activeKey = nil
    verifiedUntil = nil
    saveSession("")
    for root in pairs(brandedRoots) do
        if root.Parent then root.Enabled = false end
    end
    keyBox.Visible = true
    keyBox.Text = ""
    keyBox.PlaceholderText = "Vui lòng nhập key ở đây"
    button.Text = "CHECK KEY"
    setStatus("Key đã hết hạn. Vui lòng nhập key mới.", ERROR)
    showCard(true)
    notify("Key Bachpreium đã hết hạn")

    -- A protected source can keep background tasks alive. Rejoin when the
    -- executor can queue this loader, so the old tasks stop and the red gate
    -- appears again in the new game session.
    local queue = type(queue_on_teleport) == "function" and queue_on_teleport or
        (syn and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
    if queue then
        local queued = pcall(queue, 'loadstring(game:HttpGet("' .. LOADER_URL .. '"))()')
        if queued then
            local teleported = pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
            if teleported then return end
        end
    end
    setStatus("Key hết hạn. Vào lại game để dừng hẳn chức năng cũ, rồi nhập key mới.", ERROR)
end
startTimer = function()
    if timerStarted then return end
    timerStarted = true
    task.spawn(function()
        while gui.Parent do
            if verified then
                local text = remainingText()
                for label in pairs(timerLabels) do
                    if label.Parent then label.Text = text end
                end
                if verifiedUntil and verifiedUntil ~= -1 and os.time() >= verifiedUntil then
                    expiredKey()
                end
            end
            task.wait(1)
        end
    end)
end
connect(button.Activated, function() verify() end)
connect(keyBox.FocusLost, function(enterPressed)
    if enterPressed then verify() end
end)
task.defer(function()
    if loadSession() and type(savedKey) == "string" and savedKey ~= "" then
        verify(savedKey)
    end
end)

