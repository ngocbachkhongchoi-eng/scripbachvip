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
local LANGUAGE_FILE = "Bachpreium_language.txt"
-- Pin the upstream file to a commit so branch edits cannot silently change
-- which file this loader downloads.
local SOURCE_ROOT = "https://raw.githubusercontent.com/teddyhubdev/diepvy/71af3849f93f5db71b9262f89578085e088ad2c9/"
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
local translateStatic
local sourceTextState

local function new(className, parent, props)
    local object = Instance.new(className)
    for key, value in pairs(props) do object[key] = value end
    object.Parent = parent
    return object
end
local function round(object, radius)
    new("UICorner", object, { CornerRadius = UDim.new(0, radius) })
end
local function addBLogo(parent, name, position, size, zIndex)
    local existing = parent:FindFirstChild(name)
    if existing and existing:IsA("TextLabel") then
        existing.Text = "B"
        existing.BackgroundColor3 = RED_DARK
        existing.BackgroundTransparency = 0
        existing.TextColor3 = RED_PALE
        existing.TextTransparency = 0
        existing.Visible = true
        existing.ZIndex = zIndex or (parent.ZIndex + 2)
        return existing
    end
    if existing then existing:Destroy() end
    local badge = new("TextLabel", parent, {
        Name = name, Position = position or UDim2.fromScale(0, 0),
        Size = size or UDim2.fromScale(1, 1),
        BackgroundColor3 = RED_DARK, BorderSizePixel = 0,
        Text = "B", Font = Enum.Font.GothamBlack, TextScaled = true,
        TextColor3 = RED_PALE, TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center, Active = false,
        Selectable = false, ZIndex = zIndex or (parent.ZIndex + 2),
    })
    round(badge, 100)
    new("UITextSizeConstraint", badge, { MinTextSize = 12, MaxTextSize = 30 })
    new("UIStroke", badge, { Color = RED, Thickness = 2 })
    pcall(function() badge.InputSink = Enum.InputSink.None end)
    return badge
end
local function tween(object, seconds, props)
    local animation = TweenService:Create(object,
        TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    animation:Play()
end
local function notify(message)
    pcall(function()
        StarterGui:SetCore("SendNotification", { Title = "bachpreium",
            Text = translateStatic and translateStatic(message) or message, Duration = 5 })
    end)
end

local gui = new("ScreenGui", playerGui, {
    Name = "BachpreiumGate", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 100000000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local gateContainer = CoreGui
if type(gethui) == "function" then
    local ok, container = pcall(gethui)
    if ok and typeof(container) == "Instance" then gateContainer = container end
end
pcall(function() gui.Parent = gateContainer end)
global.BachpreiumCleanup = function()
    for _, connection in ipairs(connections) do pcall(function() connection:Disconnect() end) end
    if sourceTextState then
        for object, state in pairs(sourceTextState) do
            if object.Parent and type(state) == "table" and type(state.original) == "string" and
               (object:IsA("TextLabel") or object:IsA("TextButton")) then
                pcall(function() object.Text = state.original end)
            end
        end
    end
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
    Position = UDim2.new(0, 72, 0, 38), Size = UDim2.new(1, -128, 0, 36),
    BackgroundTransparency = 1, Text = "bachpreium", Font = Enum.Font.GothamBlack,
    TextSize = 28, TextColor3 = RED_PALE, TextXAlignment = Enum.TextXAlignment.Left,
})
addBLogo(card, "BachpreiumKeyBLogo", UDim2.fromOffset(24, 37),
    UDim2.fromOffset(38, 38), card.ZIndex + 2)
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
    BackgroundColor3 = RED_DARK, BorderSizePixel = 0, Text = "B",
    Font = Enum.Font.GothamBlack, TextSize = 24, TextColor3 = RED_PALE,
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
        return "The menu starts hidden. Press Ctrl or tap B to open it."
    end
    return result
end
local language = "vi"
if type(readfile) == "function" then
    local ok, saved = pcall(readfile, LANGUAGE_FILE)
    if ok and (saved == "vi" or saved == "en" or saved == "th") then language = saved end
end
local translations = {
    ["CHECK KEY"] = { th = "ตรวจสอบคีย์" },
    ["ĐANG KIỂM TRA..."] = {
        en = "CHECKING...", th = "กำลังตรวจสอบ...",
    },
    ["MỞ CHỨC NĂNG"] = {
        en = "OPEN FEATURES", th = "เปิดฟังก์ชัน",
    },
    ["THỬ TẢI LẠI"] = { en = "RETRY DOWNLOAD", th = "ลองดาวน์โหลดอีกครั้ง" },
    ["THỬ MỞ LẠI"] = { en = "RETRY OPEN", th = "ลองเปิดอีกครั้ง" },
    ["QUÉT LẠI LOGO B"] = { en = "FIND B LOGO", th = "ค้นหาโลโก้ B" },
    ["Nhập key VoidRift để mở Blox Fruits"] = {
        en = "Enter a VoidRift key to open Blox Fruits",
        th = "กรอกคีย์ VoidRift เพื่อเปิด Blox Fruits",
    },
    ["Đang kiểm tra key VoidRift..."] = {
        en = "Checking your VoidRift key...", th = "กำลังตรวจสอบคีย์ VoidRift...",
    },
    ["Key cần có dạng VoidRift-XXXXX-XXXXX-XXXXX-XXXXX"] = {
        en = "Key format: VoidRift-XXXXX-XXXXX-XXXXX-XXXXX",
        th = "รูปแบบคีย์: VoidRift-XXXXX-XXXXX-XXXXX-XXXXX",
    },
    ["Ứng dụng chạy script không hỗ trợ HTTP request"] = {
        en = "Your script app does not support HTTP requests",
        th = "แอปสคริปต์ไม่รองรับคำขอ HTTP",
    },
    ["Máy chủ key phản hồi quá lâu; hãy thử lại"] = {
        en = "Key server timed out. Try again.", th = "เซิร์ฟเวอร์คีย์หมดเวลา ลองอีกครั้ง",
    },
    ["Cần quyền đọc và lưu tệp để gắn key với thiết bị này"] = {
        en = "File access is required to link this key to your device",
        th = "ต้องอนุญาตการเข้าถึงไฟล์เพื่อผูกคีย์กับอุปกรณ์",
    },
    ["Máy chủ key không trả về thời hạn hợp lệ"] = {
        en = "Key server returned an invalid expiry",
        th = "เซิร์ฟเวอร์คีย์ส่งวันหมดอายุไม่ถูกต้อง",
    },
    ["Key đúng nhưng chưa lưu được trên thiết bị"] = {
        en = "Key accepted, but could not be saved on this device",
        th = "คีย์ถูกต้อง แต่บันทึกบนอุปกรณ์ไม่ได้",
    },
    ["Key này đã gắn với thiết bị khác"] = {
        en = "This key is linked to another device",
        th = "คีย์นี้ผูกกับอุปกรณ์อื่นแล้ว",
    },
    ["Key sai, hết hạn hoặc đã bị thu hồi"] = {
        en = "Invalid, expired or revoked key",
        th = "คีย์ไม่ถูกต้อง หมดอายุ หรือถูกเพิกถอน",
    },
    ["Key đã hết hạn. Vui lòng nhập key mới."] = {
        en = "Key expired. Please enter a new key.",
        th = "คีย์หมดอายุ กรุณากรอกคีย์ใหม่",
    },
    ["Key đã bị thu hồi hoặc không còn hợp lệ. Vui lòng nhập key mới."] = {
        en = "Key revoked or invalid. Please enter a new key.",
        th = "คีย์ถูกเพิกถอนหรือไม่ถูกต้อง กรุณากรอกคีย์ใหม่",
    },
    ["Tải mã gốc quá lâu. Bấm thử tải lại."] = {
        en = "Source download timed out. Tap to retry.",
        th = "ดาวน์โหลดสคริปต์หมดเวลา แตะเพื่อลองอีกครั้ง",
    },
    ["Chưa tìm được nút logo B. Bấm quét lại hoặc vào lại game."] = {
        en = "B logo was not found. Scan again or rejoin the game.",
        th = "ไม่พบโลโก้ B ค้นหาอีกครั้งหรือเข้าเกมใหม่",
    },
    ["Chào mừng ae thành công vô scrip"] = {
        en = "Welcome to bachpreium!", th = "ยินดีต้อนรับสู่ bachpreium!",
    },
    ["Không mở được chức năng gốc"] = {
        en = "Could not open the original features",
        th = "เปิดฟังก์ชันเดิมไม่ได้",
    },
    ["Key Bachpreium đã hết hạn"] = {
        en = "Bachpreium key expired", th = "คีย์ Bachpreium หมดอายุ",
    },
    ["Menu chưa tự mở; chạm logo B để mở."] = {
        en = "Menu did not open automatically. Tap the B logo.",
        th = "เมนูไม่เปิดอัตโนมัติ แตะโลโก้ B",
    },
    ["Key hết hạn. Vào lại game để dừng hẳn chức năng cũ, rồi nhập key mới."] = {
        en = "Key expired. Rejoin to stop old features, then enter a new key.",
        th = "คีย์หมดอายุ เข้าเกมใหม่เพื่อหยุดฟังก์ชันเดิม แล้วกรอกคีย์ใหม่",
    },
    ["Shop"] = { vi = "Cửa hàng", th = "ร้านค้า" },
    ["Status And Server"] = { vi = "Trạng thái & máy chủ", th = "สถานะและเซิร์ฟเวอร์" },
    ["LocalPlayer"] = { vi = "Nhân vật", th = "ตัวละคร" },
    ["Setting Farm"] = { vi = "Cài đặt farm", th = "ตั้งค่าฟาร์ม" },
    ["Hold and Select Skill"] = { vi = "Giữ và chọn kỹ năng", th = "เลือกสกิล" },
    ["Farming"] = { vi = "Farm", th = "ฟาร์ม" },
    ["Stack Farming"] = { vi = "Gom quái", th = "รวมมอนสเตอร์" },
    ["Farming Other"] = { vi = "Farm khác", th = "ฟาร์มอื่น" },
    ["Hop"] = { vi = "Đổi máy chủ", th = "ย้ายเซิร์ฟเวอร์" },
    ["Select Method Farm"] = { vi = "Chọn kiểu farm", th = "เลือกวิธีฟาร์ม" },
    ["Ignore Attack Katakuri"] = {
        vi = "Bỏ qua đòn Katakuri", th = "หลบการโจมตีของคาตาคุริ",
    },
    ["Hop Find Katakuri"] = {
        vi = "Đổi máy chủ tìm Katakuri", th = "ย้ายเซิร์ฟเวอร์หาคาตาคุริ",
    },
    ["Search section or Fun"] = {
        vi = "Tìm chức năng", th = "ค้นหาฟังก์ชัน",
    },
    ["Distance Farm Aura"] = { vi = "Khoảng cách aura", th = "ระยะออร่า" },
    ["Auto Quest [Katakuri/Bone/Tyrant]"] = {
        vi = "Tự nhận nhiệm vụ [Katakuri/Bone/Tyrant]",
        th = "รับเควสอัตโนมัติ [Katakuri/Bone/Tyrant]",
    },
    ["Start Farm"] = { vi = "Bắt đầu farm", th = "เริ่มฟาร์ม" },
    ["Mastery Farm"] = { vi = "Farm thông thạo", th = "ฟาร์มความชำนาญ" },
    ["Upgrade Fruit"] = { vi = "Nâng cấp trái", th = "อัปเกรดผลปีศาจ" },
    ["Stack Farm"] = { vi = "Gom quái", th = "รวมมอนสเตอร์" },
    ["Other Farm"] = { vi = "Farm khác", th = "ฟาร์มอื่น" },
    ["Sub Farm"] = { vi = "Farm phụ", th = "ฟาร์มเสริม" },
    ["Sea Events"] = { vi = "Sự kiện biển", th = "กิจกรรมทะเล" },
    ["Mirage & Upgrade"] = { vi = "Đảo ảo & nâng cấp", th = "เกาะลวงตาและอัปเกรด" },
    ["Dragon Dojo"] = { vi = "Võ đường Rồng", th = "สำนักมังกร" },
    ["Fishing"] = { vi = "Câu cá", th = "ตกปลา" },
    ["Fighting Style"] = { vi = "Võ thuật", th = "วิชาต่อสู้" },
    ["Items Farm"] = { vi = "Farm vật phẩm", th = "ฟาร์มไอเทม" },
    ["Mirage & Race V4"] = { vi = "Đảo ảo & tộc V4", th = "เกาะลวงตาและเผ่า V4" },
    ["Auto Farm Level"] = { vi = "Tự farm cấp", th = "ฟาร์มเลเวลอัตโนมัติ" },
    ["Auto Travel Dressrosa"] = { vi = "Tự đến Dressrosa", th = "ไป Dressrosa อัตโนมัติ" },
    ["Auto Zou Quest"] = { vi = "Tự làm nhiệm vụ Zou", th = "ทำเควส Zou อัตโนมัติ" },
    ["Auto Farm Near"] = { vi = "Tự farm gần", th = "ฟาร์มใกล้ตัวอัตโนมัติ" },
    ["Auto Factory Raid"] = { vi = "Tự đánh nhà máy", th = "บุกโรงงานอัตโนมัติ" },
    ["Auto Farm Fishing"] = { vi = "Tự câu cá", th = "ตกปลาอัตโนมัติ" },
    ["Tyrant of the Skies"] = { vi = "Bạo chúa bầu trời", th = "จ้าวเวหา" },
    ["Auto Farm Mob"] = { vi = "Tự farm quái", th = "ฟาร์มมอนสเตอร์อัตโนมัติ" },
    ["Auto Farm Chest"] = { vi = "Tự farm rương", th = "ฟาร์มหีบอัตโนมัติ" },
    ["Auto Farm Boss"] = { vi = "Tự farm boss", th = "ฟาร์มบอสอัตโนมัติ" },
    ["Auto Farm Mastery"] = { vi = "Tự farm thông thạo", th = "ฟาร์มความชำนาญอัตโนมัติ" },
    ["Auto Farm Bones"] = { vi = "Tự farm xương", th = "ฟาร์มกระดูกอัตโนมัติ" },
    ["Auto Fishing"] = { vi = "Tự câu cá", th = "ตกปลาอัตโนมัติ" },
    ["Race Upgrade"] = { vi = "Nâng cấp tộc", th = "อัปเกรดเผ่า" },
    ["Fruit Features"] = { vi = "Chức năng trái", th = "ฟังก์ชันผลปีศาจ" },
    ["Teleport"] = { vi = "Dịch chuyển", th = "วาร์ป" },
    ["Raids"] = { vi = "Đột kích", th = "เรด" },
}
local canonicalText = {}
for original, variants in pairs(translations) do
    canonicalText[original] = original
    for _, translated in pairs(variants) do canonicalText[translated] = original end
end
local dynamicPrefixes = {
    ["Mã gốc không mở được: "] = {
        en = "Could not open the original source: ",
        th = "เปิดสคริปต์ต้นฉบับไม่ได้: ",
    },
    ["Không kết nối được máy chủ key: "] = {
        en = "Could not contact the key server: ",
        th = "เชื่อมต่อเซิร์ฟเวอร์คีย์ไม่ได้: ",
    },
}
translateStatic = function(value)
    local original = canonicalText[value]
    if original then return translations[original][language] or original end
    for prefix, variants in pairs(dynamicPrefixes) do
        if value:sub(1, #prefix) == prefix then
            return (variants[language] or prefix) .. value:sub(#prefix + 1)
        end
        for _, variant in pairs(variants) do
            if value:sub(1, #variant) == variant then
                return (variants[language] or prefix) .. value:sub(#variant + 1)
            end
        end
    end
    return value
end
local menuNouns = {
    Quest = { vi = "nhiệm vụ", th = "เควส" },
    Boss = { vi = "boss", th = "บอส" },
    Mob = { vi = "quái", th = "มอนสเตอร์" },
    Mobs = { vi = "quái", th = "มอนสเตอร์" },
    Fruit = { vi = "trái", th = "ผลปีศาจ" },
    Chest = { vi = "rương", th = "หีบ" },
    Server = { vi = "máy chủ", th = "เซิร์ฟเวอร์" },
    Skill = { vi = "kỹ năng", th = "สกิล" },
    Sword = { vi = "kiếm", th = "ดาบ" },
    Gun = { vi = "súng", th = "ปืน" },
    Material = { vi = "nguyên liệu", th = "วัตถุดิบ" },
    Level = { vi = "cấp", th = "เลเวล" },
    Mastery = { vi = "thông thạo", th = "ความชำนาญ" },
    Fishing = { vi = "câu cá", th = "ตกปลา" },
    Raid = { vi = "đột kích", th = "เรด" },
    Aura = { vi = "aura", th = "ออร่า" },
}
local menuPatterns = {
    { "^Auto Farm (.+)$", "Tự farm %s", "ฟาร์ม %s อัตโนมัติ" },
    { "^Auto Quest (.+)$", "Tự làm nhiệm vụ %s", "ทำเควส %s อัตโนมัติ" },
    { "^Auto (.+)$", "Tự động %s", "%s อัตโนมัติ" },
    { "^Select (.+)$", "Chọn %s", "เลือก %s" },
    { "^Farm (.+)$", "Farm %s", "ฟาร์ม %s" },
    { "^Teleport to (.+)$", "Đến %s", "วาร์ปไป %s" },
    { "^Teleport (.+)$", "Dịch chuyển %s", "วาร์ป %s" },
    { "^Buy (.+)$", "Mua %s", "ซื้อ %s" },
    { "^Bring (.+)$", "Gom %s", "รวม %s" },
    { "^Find (.+)$", "Tìm %s", "หา %s" },
    { "^Start (.+)$", "Bắt đầu %s", "เริ่ม %s" },
    { "^Ignore Attack (.+)$", "Bỏ qua đòn %s", "หลบการโจมตี %s" },
}
local function translateMenuText(value)
    local variants = translations[value]
    local exact = variants and (variants[language] or value) or value
    if exact ~= value or language == "en" or #value > 100 or
       value:find("<", 1, true) then return exact end
    local function translateTerms(words)
        for english, variants in pairs(menuNouns) do
            words = words:gsub("%f[%a]" .. english .. "%f[%A]", variants[language])
        end
        return words
    end
    for _, rule in ipairs(menuPatterns) do
        local suffix = value:match(rule[1])
        if suffix then
            return string.format(language == "vi" and rule[2] or rule[3],
                translateTerms(suffix))
        end
    end
    return value
end
sourceTextState = global.BachpreiumTextState
if type(sourceTextState) ~= "table" then
    sourceTextState = setmetatable({}, { __mode = "k" })
    global.BachpreiumTextState = sourceTextState
end
local function renderSourceText(object)
    local state = sourceTextState[object]
    local current = object.Text
    if not state then
        state = { original = current }
        sourceTextState[object] = state
    elseif current ~= state.rendered and current ~= state.original then
        state.original = current
    end
    local rendered = translateMenuText(replaceBrand(state.original))
    state.rendered = rendered
    if current ~= rendered then object.Text = rendered end
end
local languageWidgets = setmetatable({}, { __mode = "k" })
local setLanguage
local timerLabels = setmetatable({}, { __mode = "k" })
local brandedRoots = setmetatable({}, { __mode = "k" })
local replacedImages = setmetatable({}, { __mode = "k" })
local logoAssets = {}
local watchedRoots = setmetatable({}, { __mode = "k" })
local freshGuis = setmetatable({}, { __mode = "k" })
local floatingMenus = setmetatable({}, { __mode = "k" })
local blankedShells = setmetatable({}, { __mode = "k" })
local sourceGuiWindow = false
local sessionTag = tostring(game.JobId) .. ":" .. sourceFile
local priorSourceInSession = global.BachpreiumOriginalLoaded == sessionTag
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
local function sizeHint(object, depth)
    local actual = object.AbsoluteSize
    if actual.X > 0 and actual.Y > 0 then return actual end
    local width, height = object.Size.X.Offset, object.Size.Y.Offset
    local parent = object.Parent
    if (depth or 0) < 4 and parent and parent:IsA("GuiObject") then
        local parentSize = sizeHint(parent, (depth or 0) + 1)
        width += parentSize.X * object.Size.X.Scale
        height += parentSize.Y * object.Size.Y.Scale
    end
    return Vector2.new(width, height)
end
local function looksLikeFloatingLogo(image)
    if image.Image == "" then return false end
    local root = image:FindFirstAncestorOfClass("ScreenGui")
    if not root or root == gui or root.Name == "RobloxGui" then return false end
    -- An icon hidden by an earlier loader may already exist when this runs.
    local knownSourceImage = priorSourceInSession and
        (image.Image == global.BachpreiumFloatingAsset or
         image.Image == global.BachpreiumBrandAsset or
         logoAssets[image.Image])
    if not (freshGuis[root] or watchedRoots[root] or knownSourceImage) and
       image.ImageTransparency < 0.98 then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local view, size, pos = camera.ViewportSize, sizeHint(image), image.AbsolutePosition
    if (size.X < 32 or size.Y < 32) and image.Parent and
       image.Parent:IsA("GuiObject") then
        local parentSize = sizeHint(image.Parent)
        if parentSize.X >= 32 and parentSize.X <= 90 and
           parentSize.Y >= 32 and parentSize.Y <= 90 then
            size, pos = parentSize, image.Parent.AbsolutePosition
        end
    end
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
    global.BachpreiumFloatingAsset = image.Image
    local shell = image
    local node = image.Parent
    for _ = 1, 3 do
        if not node or not node:IsA("GuiObject") then break end
        local size, pos = sizeHint(node), node.AbsolutePosition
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
    for _, child in ipairs(shell:GetDescendants()) do
        if child:IsA("GuiObject") and child.Name ~= "BachpreiumBLogo" and
           child.Name ~= "BachpreiumMenuText" then
            local size = sizeHint(child)
            if size.X <= 110 and size.Y <= 110 then blankLogoShell(child) end
        end
    end
    local oldText = shell:FindFirstChild("BachpreiumMenuText", true)
    if oldText then oldText:Destroy() end
    floatingMenus[root] = addBLogo(shell, "BachpreiumBLogo")
end
local function hideLogoIfPresent(image)
    if not image.Parent then return end
    local floating = (image:IsA("ImageLabel") or image:IsA("ImageButton")) and
        looksLikeFloatingLogo(image)
    local root = image:FindFirstAncestorOfClass("ScreenGui")
    if root and root.Name == "RobloxGui" then return end
    local matched = root and (freshGuis[root] or watchedRoots[root]) and
        logoAssets[image.Image]
    if (image:IsA("ImageLabel") or image:IsA("ImageButton")) and
       (matched or floating) then
        replaceLogoImage(image)
        if floating then
            decorateFloatingMenu(image)
        elseif matched then
            addBLogo(image, "BachpreiumBLogo")
        end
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
local function brandSimpleFloatingRoot(root)
    local descendants = root:GetDescendants()
    if #descendants > 22 then return false end
    local candidate, count = nil, 0
    for _, child in ipairs(descendants) do
        if child:IsA("GuiObject") and child.BackgroundTransparency < 0.95 then
            local extent = sizeHint(child)
            if extent.X > 150 and extent.Y > 100 then return false end
        end
        if (child:IsA("ImageLabel") or child:IsA("ImageButton")) and child.Image ~= "" then
            local size = sizeHint(child)
            if size.X >= 32 and size.X <= 90 and size.Y >= 32 and size.Y <= 90 then
                count += 1
                if child:IsA("ImageButton") or not candidate then candidate = child end
            end
        end
    end
    if count == 0 or count > 3 or not candidate or
       not looksLikeFloatingLogo(candidate) then return false end
    replaceLogoImage(candidate)
    decorateFloatingMenu(candidate)
    return true
end
local function replaceLogoNearLabel(label)
    local titlePosition = label.AbsolutePosition
    local ancestor = label.Parent
    for _ = 1, 2 do
        if not ancestor or not ancestor:IsA("GuiObject") then break end
        local best, bestScore
        for _, object in ipairs(ancestor:GetDescendants()) do
            if (object:IsA("ImageLabel") or object:IsA("ImageButton")) and object.Image ~= "" then
                local size, pos = sizeHint(object), object.AbsolutePosition
                local dx, dy = pos.X - titlePosition.X, pos.Y - titlePosition.Y
                if size.X >= 10 and size.X <= 70 and size.Y >= 10 and size.Y <= 70 and
                   dx >= -270 and dx <= 60 and math.abs(dy) <= 24 then
                    local score = math.abs(dy) + math.abs(dx + 18) * 0.04
                    if not bestScore or score < bestScore then best, bestScore = object, score end
                end
            end
        end
        if best then
            local newAsset = not logoAssets[best.Image]
            logoAssets[best.Image] = true
            global.BachpreiumBrandAsset = best.Image
            replaceLogoImage(best)
            addBLogo(best, "BachpreiumBLogo")
            if newAsset then scanForMatchingLogos() end
            return true
        end
        ancestor = ancestor.Parent
    end
    return false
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
    if not best or not best.Parent or not titleLabel.Parent then return false end
    local newlyFound = not logoAssets[best.Image]
    logoAssets[best.Image] = true
    global.BachpreiumBrandAsset = best.Image
    replaceLogoImage(best)
    addBLogo(best, "BachpreiumBLogo")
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
    if replaceLogoNearLabel(label) then return end
    local found = false
    task.defer(function()
        if label.Parent then found = findOriginalLogo(root, label) end
    end)
    for _, delaySeconds in ipairs({ 0.2, 1 }) do
        task.delay(delaySeconds, function()
            if label.Parent and not found then
                found = findOriginalLogo(root, label)
            end
        end)
    end
end
local function remainingText()
    if verifiedUntil == -1 then
        if language == "en" then return "KEY  FOREVER" end
        if language == "th" then return "KEY  ถาวร" end
        return "KEY  VĨNH VIỄN"
    end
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
local function sourceTitleRendered(root, label)
    if not root.Parent or not root.Enabled or not label.Parent or
       label.TextTransparency >= 0.95 then return false end
    local node = label
    while node and node ~= root do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    if node ~= root then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local position, size, view = label.AbsolutePosition, label.AbsoluteSize, camera.ViewportSize
    return size.X >= 120 and position.X >= -size.X and position.Y >= -size.Y and
        position.X < view.X and position.Y < view.Y
end
local function sourceTitleVisible(root, label)
    return not shade.Visible and sourceTitleRendered(root, label)
end
local function createLanguageSettings(root, label)
    if languageWidgets[root] then return end
    local titleCaption = language == "vi" and "CHỈNH TIẾNG" or
        language == "th" and "เลือกภาษา" or "LANGUAGE"
    local toggle = new("TextButton", gui, {
        Name = "BachpreiumLanguageToggle", Size = UDim2.fromOffset(108, 25),
        BackgroundColor3 = RED_DARK, BorderSizePixel = 0,
        Text = titleCaption, Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = RED_PALE, ZIndex = 50, Visible = false,
    })
    round(toggle, 6)
    new("UIStroke", toggle, { Color = RED, Thickness = 1 })
    local panel = new("Frame", gui, {
        Name = "BachpreiumLanguagePanel", Size = UDim2.fromOffset(228, 174),
        BackgroundColor3 = BG, BorderSizePixel = 0, ZIndex = 51, Visible = false,
    })
    round(panel, 10)
    new("UIStroke", panel, { Color = RED, Thickness = 2 })
    local heading = new("TextLabel", panel, {
        Name = "BachpreiumLanguageHeading", Position = UDim2.fromOffset(13, 10),
        Size = UDim2.fromOffset(165, 25), BackgroundTransparency = 1,
        Text = titleCaption, Font = Enum.Font.GothamBold, TextSize = 16,
        TextColor3 = RED_PALE, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 52,
    })
    local closeSettings = new("TextButton", panel, {
        Name = "BachpreiumLanguageClose", Position = UDim2.fromOffset(192, 8),
        Size = UDim2.fromOffset(26, 26), BackgroundColor3 = RED_DARK,
        BorderSizePixel = 0, Text = "X", Font = Enum.Font.GothamBold,
        TextSize = 14, TextColor3 = RED_PALE, ZIndex = 52,
    })
    round(closeSettings, 6)
    local choices = {}
    for index, option in ipairs({ { "vi", "Tiếng Việt" },
        { "en", "English" }, { "th", "ไทย" } }) do
        local code, caption = option[1], option[2]
        local choice = new("TextButton", panel, {
            Name = "BachpreiumLanguage_" .. code,
            Position = UDim2.fromOffset(13, 39 + (index - 1) * 43),
            Size = UDim2.fromOffset(202, 37),
            BackgroundColor3 = code == language and RED or RED_DARK,
            BorderSizePixel = 0, Text = caption, Font = Enum.Font.GothamBold,
            TextSize = 14, TextColor3 = RED_PALE, ZIndex = 52,
        })
        round(choice, 7)
        choices[code] = choice
        connect(choice.Activated, function() if setLanguage then setLanguage(code) end end)
    end
    local widget = { toggle = toggle, panel = panel,
        heading = heading, choices = choices }
    languageWidgets[root] = widget
    connect(toggle.Activated, function() panel.Visible = not panel.Visible end)
    connect(closeSettings.Activated, function() panel.Visible = false end)
    task.spawn(function()
        while gui.Parent and root.Parent and label.Parent do
            local visible = sourceTitleVisible(root, label)
            toggle.Visible = visible
            if not visible then panel.Visible = false end
            if visible then
                local camera = workspace.CurrentCamera
                local view = camera and camera.ViewportSize or Vector2.new(1920, 1080)
                local pos, size = label.AbsolutePosition, label.AbsoluteSize
                local x = math.clamp(pos.X + size.X - 260, 5, math.max(5, view.X - 112))
                local y = math.clamp(pos.Y + 2, 5, math.max(5, view.Y - 30))
                toggle.Position = UDim2.fromOffset(x, y)
                panel.Position = UDim2.fromOffset(
                    math.clamp(x - 115, 5, math.max(5, view.X - 233)),
                    math.clamp(y + 29, 5, math.max(5, view.Y - 179)))
            end
            task.wait(0.15)
        end
        toggle:Destroy()
        panel:Destroy()
        if languageWidgets[root] == widget then languageWidgets[root] = nil end
    end)
end
local function addMenuBrand(label)
    if not label:IsA("TextLabel") and not label:IsA("TextButton") then return end
    local value = label.Text:gsub("<[^>]+>", ""):lower()
    if value:find("notification", 1, true) or #value > 80 or
       not value:find("bachpreium", 1, true) or
       not value:find("blox", 1, true) then return end
    local root = label:FindFirstAncestorOfClass("ScreenGui")
    if not root then return end
    local previous = brandedRoots[root]
    if previous and previous.Parent then return end
    if previous then
        local widget = languageWidgets[root]
        if widget then
            widget.toggle:Destroy()
            widget.panel:Destroy()
            languageWidgets[root] = nil
        end
    end
    brandedRoots[root] = label
    local foundLogo = replaceLogoNearLabel(label)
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
    createLanguageSettings(root, label)
    if not foundLogo then
        for _, delaySeconds in ipairs({ 0.3, 1 }) do
            task.delay(delaySeconds, function()
                if label.Parent and not foundLogo then
                    foundLogo = findOriginalLogo(root, label)
                end
            end)
        end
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
       object.Name == "BachpreiumBLogo" or
       object.Name == "BachpreiumKeyTimer" or
       object.Name == "BachpreiumCustomLogo" or
       object:FindFirstAncestor("BachpreiumMenuLogo") or
       object:FindFirstAncestor("BachpreiumMenuText") or
       object:FindFirstAncestor("BachpreiumBLogo") or
       object:FindFirstAncestor("BachpreiumCustomLogo") then return end
    themed[object] = true
    local function paint()
      pcall(function()
        if object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox") then
            if hideInfoTab(object) then return end
            if not object:IsA("TextBox") then renderSourceText(object) end
            if object.TextColor3 ~= RED_PALE then object.TextColor3 = RED_PALE end
            if object.TextStrokeColor3 ~= RED_DARK then object.TextStrokeColor3 = RED_DARK end
            addMenuBrand(object)
            scanNotificationLogo(object)
            if object:IsA("TextBox") then
                local placeholder = translateStatic(replaceBrand(object.PlaceholderText))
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
local languageRevision = 0
setLanguage = function(code)
    if code ~= "vi" and code ~= "en" and code ~= "th" then return end
    language = code
    if type(writefile) == "function" then pcall(writefile, LANGUAGE_FILE, code) end
    local titleText = code == "vi" and "CHỈNH TIẾNG" or
        code == "th" and "เลือกภาษา" or "LANGUAGE"
    for root, widget in pairs(languageWidgets) do
        if root.Parent and widget.toggle.Parent then
            widget.toggle.Text = titleText
            widget.heading.Text = titleText
            for choiceCode, choice in pairs(widget.choices) do
                choice.BackgroundColor3 = choiceCode == code and RED or RED_DARK
            end
        end
    end
    languageRevision += 1
    local revision = languageRevision
    task.spawn(function()
        local count = 0
        for object in pairs(themed) do
            if revision ~= languageRevision or not gui.Parent then return end
            if object.Parent and (object:IsA("TextLabel") or
                object:IsA("TextButton")) then
                pcall(renderSourceText, object)
            end
            count += 1
            if count % 40 == 0 then task.wait() end
        end
    end)
    local placeholders = {
        vi = "Vui lòng nhập key ở đây",
        en = "Enter your key here",
        th = "กรุณากรอกคีย์ที่นี่",
    }
    keyBox.PlaceholderText = placeholders[code]
    status.Text = translateStatic(status.Text)
    button.Text = translateStatic(button.Text)
    for timer in pairs(timerLabels) do
        if timer.Parent then timer.Text = remainingText() end
    end
end
local function themeRoot(root)
    if watchedRoots[root] or root == gui or root.Name == "RobloxGui" then return end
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
    if candidateRoots[root] or root == gui or root.Name == "RobloxGui" then return end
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
local preparedRoots = setmetatable({}, { __mode = "k" })
local function prepareSourceRoot(root)
    if preparedRoots[root] then return end
    preparedRoots[root] = true
    task.spawn(function()
        local started = os.clock()
        local deadline = started + 2
        local previousCount = -1
        repeat
            if not root.Parent then return end
            local hasB = false
            local descendants = root:GetDescendants()
            for _, object in ipairs(descendants) do
                if object.Name == "BachpreiumBLogo" then
                    hasB = true
                elseif object:IsA("ImageLabel") or object:IsA("ImageButton") then
                    hideLogoIfPresent(object)
                end
            end
            if root:FindFirstChild("BachpreiumBLogo", true) then hasB = true end
            if not hasB and not floatingMenus[root] and
               os.clock() - started >= 0.3 and #descendants == previousCount then
                brandSimpleFloatingRoot(root)
            end
            previousCount = #descendants
            if hasB or floatingMenus[root] then break end
            task.wait(0.1)
        until os.clock() >= deadline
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
                        if sourceGuiWindow then
                            freshGuis[child] = true
                            prepareSourceRoot(child)
                        end
                        watchCandidate(child)
                        for _, delaySeconds in ipairs({ 0.2, 1 }) do
                            task.delay(delaySeconds, scanRootLogos, child)
                        end
                    elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
                        hideLogoIfPresent(child)
                        connect(child:GetPropertyChangedSignal("Image"), function()
                            if child.Parent then hideLogoIfPresent(child) end
                        end)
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
local sourceAttempt = 0
local lastServerCheck, recheckAttempt = 0, 0
local function setStatus(message, color)
    status.Text = translateStatic(message)
    status.TextColor3 = color or MUTED
end
local loadingEpoch, loadingPercent, loadingGoal = 0, 0, 0
local function progressText(value)
    if language == "en" then return string.format("Loading %d%%", value) end
    if language == "th" then return string.format("กำลังโหลด %d%%", value) end
    return string.format("Đang tải %d%%", value)
end
local function stopLoading()
    loadingEpoch += 1
    loadingGoal = 0
end
local function beginLoading()
    stopLoading()
    local epoch = loadingEpoch
    loadingPercent, loadingGoal = 1, 25
    setStatus(progressText(loadingPercent), RED_PALE)
    task.spawn(function()
        while gui.Parent and verified and epoch == loadingEpoch and loadingPercent < 100 do
            if loadingPercent < loadingGoal then
                loadingPercent += 1
                setStatus(progressText(loadingPercent), RED_PALE)
            end
            task.wait(0.035)
        end
    end)
end
local function advanceLoading(target)
    loadingGoal = math.max(loadingGoal, target)
end
local function completeLoading(callback)
    local epoch = loadingEpoch
    advanceLoading(100)
    task.spawn(function()
        while gui.Parent and verified and epoch == loadingEpoch and loadingPercent < 100 do
            task.wait(0.04)
        end
        if gui.Parent and verified and epoch == loadingEpoch and loadingPercent == 100 then
            task.wait(0.15)
            if gui.Parent and verified and epoch == loadingEpoch then callback() end
        end
    end)
end
local function launchSource()
    if sourceLoaded then
        advanceLoading(90)
        for root in pairs(brandedRoots) do
            if root.Parent then root.Enabled = true end
        end
        return
    end
    sourceLoaded = true
    sourceAttempt += 1
    local thisSourceAttempt = sourceAttempt
    local fetched = false
    watchNewGuis()
    for _, delaySeconds in ipairs({ 0.2, 1, 3, 6 }) do
        task.delay(delaySeconds, scanForMatchingLogos)
    end
    if global.BachpreiumOriginalLoaded == sessionTag then
        priorSourceInSession = true
        advanceLoading(90)
        scanForMatchingLogos()
        return
    end
    task.delay(20, function()
        if gui.Parent and sourceLoaded and sourceAttempt == thisSourceAttempt and not fetched then
            sourceAttempt += 1
            sourceLoaded = false
            stopLoading()
            button.Visible = true
            button.Text = translateStatic("THỬ TẢI LẠI")
            setStatus("Tải mã gốc quá lâu. Bấm thử tải lại.", ERROR)
        end
    end)
    task.spawn(function()
        local ok, err = pcall(function()
            local source = game:HttpGet(SOURCE_ROOT .. sourceFile)
            if thisSourceAttempt ~= sourceAttempt then return end
            fetched = true
            advanceLoading(55)
            if type(source) ~= "string" or #source < 100 then error("Không tải được mã gốc") end
            local run, compileError = loadstring(source)
            if not run then error(compileError or "Không biên dịch được mã gốc") end
            advanceLoading(75)
            global.BachpreiumOriginalLoaded = sessionTag
            sourceGuiWindow = true
            advanceLoading(90)
            task.delay(20, function()
                if thisSourceAttempt == sourceAttempt then sourceGuiWindow = false end
            end)
            run()
            advanceLoading(95)
            task.delay(3, function()
                if thisSourceAttempt == sourceAttempt then sourceGuiWindow = false end
            end)
        end)
        if not ok and thisSourceAttempt == sourceAttempt then
            if global.BachpreiumOriginalLoaded == sessionTag then
                global.BachpreiumOriginalLoaded = nil
            end
            sourceLoaded = false
            sourceGuiWindow = false
            stopLoading()
            showCard(true)
            setStatus("Mã gốc không mở được: " .. tostring(err), ERROR)
            button.Text = translateStatic("THỬ MỞ LẠI")
            button.Visible = true
            notify("Không mở được chức năng gốc")
        end
    end)
end
local revealAttempt = 0
local function visibleBrand(root, label)
    if not root.Parent or not root.Enabled or not label.Parent or
       label.AbsoluteSize.X < 10 or label.AbsoluteSize.Y < 10 then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local pos, size, view = label.AbsolutePosition, label.AbsoluteSize, camera.ViewportSize
    if pos.X + size.X <= 0 or pos.Y + size.Y <= 0 or
       pos.X >= view.X or pos.Y >= view.Y then return false end
    local node = label
    while node and node ~= root do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    return node == root
end
local function menuTitleOpen()
    for root, label in pairs(brandedRoots) do
        if typeof(label) == "Instance" and sourceTitleRendered(root, label) then
            return true
        end
    end
    return false
end
local function openOriginalMenu(root, badge)
    if menuTitleOpen() then return true end
    local target = badge.Parent
    for _ = 1, 4 do
        if not target or target == root then break end
        if target:IsA("GuiButton") then break end
        target = target.Parent
    end
    local function waitForOpen()
        local deadline = os.clock() + 1.5
        repeat
            if menuTitleOpen() then return true end
            task.wait(0.1)
        until os.clock() >= deadline
        return menuTitleOpen()
    end
    if target and target:IsA("GuiButton") then
        if type(firesignal) == "function" then
            if pcall(firesignal, target.Activated) then return waitForOpen() end
        end
    end
    if type(keypress) == "function" and type(keyrelease) == "function" then
        local ok = pcall(function()
            keypress(0xA2)
            task.wait(0.05)
            keyrelease(0xA2)
        end)
        if ok then return waitForOpen() end
    end
    local ok = pcall(function()
        local input = game:GetService("VirtualInputManager")
        input:SendKeyEvent(true, Enum.KeyCode.LeftControl, false, game)
        task.wait(0.05)
        input:SendKeyEvent(false, Enum.KeyCode.LeftControl, false, game)
    end)
    if ok then return waitForOpen() end
    return false
end
local function waitForFloatingBrand()
    revealAttempt += 1
    local thisAttempt = revealAttempt
    task.spawn(function()
        local runningSince, readySince = nil, nil
        while gui.Parent and verified and thisAttempt == revealAttempt do
            local readyRoot, readyLabel
            for root, label in pairs(floatingMenus) do
                if visibleBrand(root, label) then
                    readyRoot, readyLabel = root, label
                    break
                end
            end
            if readyRoot then
                readySince = readySince or os.clock()
                if os.clock() - readySince >= 0.9 then
                    local completedEpoch = loadingEpoch
                    completeLoading(function()
                        if thisAttempt ~= revealAttempt or completedEpoch ~= loadingEpoch or
                           not verified or not gui.Parent then return end
                        if visibleBrand(readyRoot, readyLabel) then
                            local opened = openOriginalMenu(readyRoot, readyLabel)
                            if thisAttempt ~= revealAttempt or completedEpoch ~= loadingEpoch or
                               not verified or not gui.Parent then return end
                            if not visibleBrand(readyRoot, readyLabel) then
                                waitForFloatingBrand()
                                return
                            end
                            hideGate()
                            shade.BackgroundTransparency = 0.4
                            button.Visible = true
                            if not opened then notify("Menu chưa tự mở; chạm logo B để mở.") end
                        else
                            waitForFloatingBrand()
                        end
                    end)
                    return
                end
            else
                readySince = nil
            end
            if not sourceLoaded then return end
            if loadingGoal >= 90 then runningSince = runningSince or os.clock() end
            if runningSince and os.clock() - runningSince >= 12 then
                stopLoading()
                button.Visible = true
                button.Text = translateStatic("QUÉT LẠI LOGO B")
                setStatus("Chưa tìm được nút logo B. Bấm quét lại hoặc vào lại game.", ERROR)
                return
            end
            task.wait(0.15)
        end
    end)
end
local startTimer
local function verify(optionalKey)
    if busy then return end
    if verified then
        beginLoading()
        scanForMatchingLogos()
        launchSource()
        waitForFloatingBrand()
        return
    end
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
    button.Text = translateStatic("ĐANG KIỂM TRA...")
    setStatus("Đang kiểm tra key VoidRift...")
    task.delay(15, function()
        if busy and verifyAttempt == thisAttempt then
            verifyAttempt += 1
            busy = false
            button.Text = translateStatic("CHECK KEY")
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
        button.Text = translateStatic("CHECK KEY")
        if ok and type(result) == "table" and result.valid == true then
            local expiresAt = tonumber(result.expiresAt)
            if not expiresAt then
                setStatus("Máy chủ key không trả về thời hạn hợp lệ", ERROR)
                return
            end
            verified = true
            activeKey = key
            verifiedUntil = expiresAt
            lastServerCheck = os.clock()
            recheckAttempt += 1
            if not saveSession(key) then
                setStatus("Key đúng nhưng chưa lưu được trên thiết bị", ERROR)
            end
            keyBox.Text = ""
            keyBox.PlaceholderText = "Key đã xác thực"
            keyBox.Visible = false
            button.Text = translateStatic("MỞ CHỨC NĂNG")
            notify("Chào mừng ae thành công vô scrip")
            shade.BackgroundTransparency = 0
            shade.Visible = true
            shadow.Visible = true
            card.Visible = true
            bubble.Visible = false
            button.Visible = false
            beginLoading()
            launchSource()
            waitForFloatingBrand()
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
local function expiredKey(reason)
    if not verified then return end
    verified = false
    stopLoading()
    recheckAttempt += 1
    activeKey = nil
    verifiedUntil = nil
    saveSession("")
    for root in pairs(brandedRoots) do
        if root.Parent then root.Enabled = false end
    end
    keyBox.Visible = true
    button.Visible = true
    shade.BackgroundTransparency = 0.4
    keyBox.Text = ""
    keyBox.PlaceholderText = "Vui lòng nhập key ở đây"
    button.Text = translateStatic("CHECK KEY")
    setStatus(reason or "Key đã hết hạn. Vui lòng nhập key mới.", ERROR)
    showCard(true)
    setLanguage(language)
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
local function recheckKey()
    if not verified or not activeKey or not deviceId then return end
    local send = requestApi()
    if not send then return end
    local checkedKey, checkedDevice = activeKey, deviceId
    lastServerCheck = os.clock()
    recheckAttempt += 1
    local currentAttempt = recheckAttempt
    task.spawn(function()
        local ok, result = pcall(function()
            local response = send({
                Url = VERIFY_URL, Method = "POST",
                Headers = { ["Content-Type"] = "application/json" },
                Body = HttpService:JSONEncode({ key = checkedKey, deviceId = checkedDevice }),
            })
            if type(response) ~= "table" then error("Invalid response") end
            local code = tonumber(response.StatusCode or response.Status or 0) or 0
            if code < 200 or code >= 300 then error("HTTP " .. tostring(code)) end
            return HttpService:JSONDecode(response.Body or response.body or "{}")
        end)
        if currentAttempt ~= recheckAttempt or not gui.Parent or not verified or
           activeKey ~= checkedKey or deviceId ~= checkedDevice then return end
        if ok and type(result) == "table" and result.valid == true then
            local expiry = tonumber(result.expiresAt)
            if expiry then verifiedUntil = expiry end
        elseif ok and type(result) == "table" and result.valid == false then
            expiredKey("Key đã bị thu hồi hoặc không còn hợp lệ. Vui lòng nhập key mới.")
        else
            -- Retry a transient server/network failure in about 30 seconds.
            lastServerCheck = os.clock() - 270
        end
    end)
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
                elseif os.clock() - lastServerCheck >= 300 then
                    recheckKey()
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
setLanguage(language)
task.defer(function()
    if loadSession() and type(savedKey) == "string" and savedKey ~= "" then
        verify(savedKey)
    end
end)

