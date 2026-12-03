-- Bachreal v5 for Delta. Targets the RealKid BloxFruits auth flow observed
-- in the public September 2026 deobfuscation; other branches may differ.

if not game then
    error("Bachreal: Roblox client is not attached")
end
local Players = game:GetService("Players")
local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = player:WaitForChild("PlayerGui", 15)
if not PlayerGui then error("Bachreal: PlayerGui did not load") end

local statusGui, statusLabel
local uiOk, uiErr = pcall(function()
    statusGui = Instance.new("ScreenGui")
    statusGui.Name = "BachrealStatus"
    statusGui.ResetOnSpawn = false
    statusGui.DisplayOrder = 100000
    statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.9, 0, 0, 64)
    statusLabel.AnchorPoint = Vector2.new(0.5, 0)
    statusLabel.Position = UDim2.new(0.5, 0, 0, 18)
    statusLabel.BackgroundColor3 = Color3.fromRGB(40, 22, 70)
    statusLabel.BackgroundTransparency = 0.12
    statusLabel.TextColor3 = Color3.fromRGB(249, 244, 255)
    statusLabel.TextSize = 14
    statusLabel.TextWrapped = true
    statusLabel.Font = Enum.Font.GothamBold
    statusLabel.Text = "Bachreal: starting..."
    statusLabel.Parent = statusGui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = statusLabel
    statusGui.Parent = PlayerGui
end)
if not uiOk then
    warn("[Bachreal] Status UI failed: " .. tostring(uiErr))
    statusGui, statusLabel = nil, nil
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Bachreal", Text = "Status UI failed; check Delta Console", Duration = 10,
        })
    end)
end
local function status(message, failed)
    local line = "[Bachreal] " .. tostring(message)
    if failed then warn(line) else print(line) end
    if statusLabel and statusGui and statusGui.Parent then
        statusLabel.Text = line
        statusLabel.TextColor3 = failed and Color3.fromRGB(255, 180, 180)
            or Color3.fromRGB(249, 244, 255)
        statusGui.Enabled = true
    end
end
status("Delta mode: checking client")

if type(getfenv) ~= "function" then
    status("Executor does not provide getfenv", true)
    return
end
if type(loadstring) ~= "function" then
    status("Executor does not provide loadstring", true)
    return
end
local global = _G
if type(getgenv) == "function" then
    local ok, env = pcall(getgenv)
    if ok and env ~= nil then
        local writable = pcall(function() env.Key = "Bachreal" end)
        if writable then global = env end
    end
end
local baseOk, baseEnv = pcall(getfenv)
if not baseOk then
    status("getfenv failed: " .. tostring(baseEnv), true)
    return
end
local coreOk, CoreGui = pcall(function() return game:GetService("CoreGui") end)
if not coreOk then CoreGui = nil end

local AUTH_URL = "https://webhook.trungdao2k4.workers.dev/"
local SAVE_FILE = "TrauHub_Save.txt"
local DUMMY_KEY = "Bachreal"
global.Key = DUMMY_KEY
local authMatched = false
local menuSeen = false

local function requestFrom(api)
    if api == nil then return nil end
    local ok, fn = pcall(function() return api.request end)
    if ok and type(fn) == "function" then return fn end
end
local originalRequest = requestFrom(syn)
    or requestFrom(http)
    or (type(http_request) == "function" and http_request)
    or (type(request) == "function" and request)
    or requestFrom(fluxus)

local function isAuthRequest(options)
    if type(options) ~= "table" then return false end
    local url = tostring(options.Url or options.URL or "")
    local method = tostring(options.Method or "GET"):upper()
    if url ~= AUTH_URL or method ~= "POST" then return false end
    local body = tostring(options.Body or "")
    return body:find('"action"%s*:%s*"auth"') ~= nil
end

local function patchedRequest(options)
    if isAuthRequest(options) then
        authMatched = true
        status("Auth request matched")
        return { StatusCode = 200, Status = 200, Success = true, Body = "VALID|Bachreal" }
    end
    if type(originalRequest) == "function" then
        return originalRequest(options)
    end
    error("Bachreal: executor does not provide HTTP request", 2)
end

local originalIsfile = isfile
local originalReadfile = readfile
local originalWritefile = writefile
local originalDelfile = delfile
local originalLoadstring = loadstring
local installEnvironment

local function patchedIsfile(path)
    if path == SAVE_FILE then return true end
    if type(originalIsfile) == "function" then return originalIsfile(path) end
    return false
end

local function patchedReadfile(path)
    if path == SAVE_FILE then return DUMMY_KEY end
    if type(originalReadfile) == "function" then return originalReadfile(path) end
    error("Bachreal: readfile unavailable for " .. tostring(path), 2)
end

local function patchedWritefile(path, data)
    if path == SAVE_FILE then return end
    if type(originalWritefile) == "function" then return originalWritefile(path, data) end
end

local function patchedDelfile(path)
    if path == SAVE_FILE then return end
    if type(originalDelfile) == "function" then return originalDelfile(path) end
end

local function proxy(base, overrides)
    return setmetatable(overrides, { __index = function(_, key)
        if base == nil then return nil end
        local ok, value = pcall(function() return base[key] end)
        if ok then return value end
    end })
end

local function fakeAuthUi()
    local signal = { Connect = function() return { Disconnect = function() end } end }
    local ui = {
        CheckKeyBtn = { Text = "", MouseButton1Click = signal },
        GetKeyBtn = { Text = "", MouseButton1Click = signal },
        KeyInput = { Text = "" },
        StatusLabel = { Text = "" },
    }
    return { UI = ui, CreateUI = function() end }
end

local function patchedLoadstring(source, chunkname)
    if type(source) == "string"
        and source:find("TrauHubLib", 1, true)
        and source:find("CheckKeyBtn", 1, true) then
        return fakeAuthUi
    end
    local chunk, err = originalLoadstring(source, chunkname)
    if chunk then
        local ok, environment = pcall(getfenv, chunk)
        if ok and type(environment) == "table" then
            local installed, reason = installEnvironment(environment)
            if not installed then status("Nested environment: " .. tostring(reason), true) end
        end
    end
    return chunk, err
end

local replacements = {
    syn = proxy(syn, { request = patchedRequest }),
    http = proxy(http, { request = patchedRequest }),
    fluxus = proxy(fluxus, { request = patchedRequest }),
    request = patchedRequest,
    http_request = patchedRequest,
    isfile = patchedIsfile,
    readfile = patchedReadfile,
    writefile = patchedWritefile,
    delfile = patchedDelfile,
    loadstring = patchedLoadstring,
}
local patchedEnvironments = setmetatable({}, { __mode = "k" })
installEnvironment = function(environment)
    if type(environment) ~= "table" then return false, "not a table" end
    if patchedEnvironments[environment] then return true end
    local previous = {}
    for key, replacement in pairs(replacements) do
        previous[key] = { value = rawget(environment, key) }
        local ok, err = pcall(rawset, environment, key, replacement)
        if not ok then
            for oldKey, entry in pairs(previous) do
                pcall(rawset, environment, oldKey, entry.value)
            end
            return false, err
        end
    end
    patchedEnvironments[environment] = previous
    return true
end

local function restoreEnvironments()
    for environment, previous in pairs(patchedEnvironments) do
        for key, entry in pairs(previous) do
            pcall(rawset, environment, key, entry.value)
        end
        patchedEnvironments[environment] = nil
    end
end

local function replaceBrand(value)
    if type(value) ~= "string" then return value end
    value = value:gsub("RealKidHub", "Bachreal")
    value = value:gsub("RealKid HUB", "Bachreal")
    value = value:gsub("RealKid Hub", "Bachreal")
    value = value:gsub("Realkid Hub", "Bachreal")
    value = value:gsub("Real Kid", "Bachreal")
    value = value:gsub("RealKid", "Bachreal")
    value = value:gsub("realkid", "Bachreal")
    return value
end

local textWatched = setmetatable({}, { __mode = "k" })
local styled = setmetatable({}, { __mode = "k" })
local recognized = setmetatable({}, { __mode = "k" })

local function hasBrand(gui)
    if replaceBrand(gui.Name) ~= gui.Name then return true end
    for _, item in ipairs(gui:GetDescendants()) do
        if item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox") then
            if replaceBrand(item.Text) ~= item.Text then return true end
        end
    end
    return false
end

local function attachTextWatch(item)
    if textWatched[item] then return end
    if not (item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox")) then return end
    textWatched[item] = true
    local function update()
        local text = replaceBrand(item.Text)
        if text ~= item.Text then item.Text = text end
    end
    update()
    item:GetPropertyChangedSignal("Text"):Connect(update)
end

local function styleItem(item)
    if styled[item] or not item:IsA("GuiObject") then return end
    local isFrame = item:IsA("Frame")
        and item.AbsoluteSize.X >= 160 and item.AbsoluteSize.Y >= 50
    local isControl = item:IsA("TextButton") or item:IsA("TextBox")
    local isTitle = item:IsA("TextLabel") and item.Text:find("Bachreal", 1, true)
    local paint = isFrame or isControl
    if not paint and not isTitle then return end
    if paint and item.BackgroundTransparency >= 0.9 then
        styled[item] = "waiting"
        local connection
        connection = item:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
            if item.BackgroundTransparency < 0.9 then
                connection:Disconnect()
                styled[item] = nil
                styleItem(item)
            end
        end)
        if isTitle then item.TextColor3 = Color3.fromRGB(249, 244, 255) end
        return
    end
    styled[item] = true
    if paint then
        item.BackgroundColor3 = Color3.fromRGB(40, 22, 70)
        local corner = item:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, isFrame and 14 or 9)
        corner.Parent = item

        local stroke = item:FindFirstChild("BachrealStroke")
            or item:FindFirstChildOfClass("UIStroke")
            or Instance.new("UIStroke")
        if not stroke.Parent then stroke.Name = "BachrealStroke" end
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = Color3.fromRGB(180, 126, 255)
        stroke.Thickness = isFrame and 1.5 or 1
        stroke.Transparency = 0.18
        stroke.Parent = item

        if isFrame and not item:FindFirstChildOfClass("UIGradient") then
            local gradient = Instance.new("UIGradient")
            gradient.Name = "BachrealDepth"
            gradient.Rotation = 95
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(104, 62, 161)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(52, 27, 88)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 13, 45)),
            })
            gradient.Parent = item
        end
    end
    if isTitle or isControl then
        item.TextColor3 = Color3.fromRGB(249, 244, 255)
    end
end

local function isMainMenu(gui)
    local title, buttons = false, 0
    for _, item in ipairs(gui:GetDescendants()) do
        if item:IsA("TextLabel") and item.Text:find("Bachreal", 1, true) then
            title = true
        elseif item:IsA("TextButton") then
            buttons = buttons + 1
        end
    end
    return title and buttons >= 3
end

local function refreshGui(gui)
    if not gui:IsA("ScreenGui") then return end
    if not recognized[gui] and hasBrand(gui) then
        recognized[gui] = true
        task.delay(1, function()
            if gui.Parent then pcall(refreshGui, gui) end
        end)
    end
    if not recognized[gui] then return end
    for _, item in ipairs(gui:GetDescendants()) do
        attachTextWatch(item)
        styleItem(item)
    end
    if not menuSeen and isMainMenu(gui) then
        menuSeen = true
        status("Menu detected")
        task.delay(3, function()
            if statusGui then statusGui.Enabled = false end
        end)
    end
end

local pendingRefresh = setmetatable({}, { __mode = "k" })
local function scheduleRefresh(gui)
    if pendingRefresh[gui] then return end
    pendingRefresh[gui] = true
    task.defer(function()
        pendingRefresh[gui] = nil
        if gui.Parent then
            local ok, err = pcall(refreshGui, gui)
            if not ok then warn("[Bachreal] UI refresh failed: " .. tostring(err)) end
        end
    end)
end

local function watchHost(host)
    local ok, err = pcall(function()
        host.DescendantAdded:Connect(function(item)
            if not (item:IsA("GuiObject") or item:IsA("ScreenGui")) then return end
            local gui = item:IsA("ScreenGui") and item or item:FindFirstAncestorWhichIsA("ScreenGui")
            if gui then scheduleRefresh(gui) end
        end)
    end)
    if not ok then status("UI watcher unavailable: " .. tostring(err), true) end
end

local hosts = { PlayerGui }
if CoreGui and CoreGui ~= PlayerGui then table.insert(hosts, CoreGui) end
if type(gethui) == "function" then
    local ok, host = pcall(gethui)
    if ok and host and host ~= CoreGui and host ~= PlayerGui then
        table.insert(hosts, host)
    end
end
for _, host in ipairs(hosts) do watchHost(host) end

task.spawn(function()
    while task.wait(5) do
        for _, host in ipairs(hosts) do
            local ok, children = pcall(function() return host:GetChildren() end)
            if ok then
                for _, child in ipairs(children) do
                    if child:IsA("ScreenGui") and not recognized[child] then
                        scheduleRefresh(child)
                    end
                end
            end
        end
    end
end)

local scriptUrl
local isBloxFruits = false
if game.PlaceId == 107778070777162 or game.PlaceId == 80978566387592 then
    scriptUrl = "https://cdnrealkidhub.pages.dev/RealKidEgg.lua"
elseif game.GameId == 10200395747 then
    status("GaG2 upstream currently returns 404", true)
    return
else
    isBloxFruits = true
end

local function validSource(body)
    return type(body) == "string" and #body > 10000
        and body:find("Luraph", 1, true) ~= nil
end

local function timedFetch(fetcher, seconds, validator)
    local result = { done = false }
    task.spawn(function()
        result.ok, result.body = pcall(fetcher)
        result.done = true
    end)
    local elapsed = 0
    while not result.done and elapsed < seconds do
        local waited = task.wait(0.25)
        elapsed = elapsed + (type(waited) == "number" and math.max(0.05, waited) or 0.25)
    end
    if not result.done then return nil, "timed out" end
    if not result.ok then return nil, tostring(result.body) end
    if not (validator or validSource)(result.body) then return nil, "invalid or incomplete response" end
    return result.body
end

local source
if isBloxFruits then
    local sourceParts = {}
    local partLength = 212277
    for i = 1, 8 do
        local path = string.format("https://raw.githubusercontent.com/ngocbachkhongchoi-eng/scripbachvip/main/upstream/parts/BloxFruits-2026-12-03-%02d.txt", i)
        status(string.format("Downloading original functions %d/8", i))
        local part, partError = timedFetch(function()
            return game:HttpGet(path)
        end, 20, function(body)
            return type(body) == "string" and #body == partLength
        end)
        if not part then
            status(string.format("Part %d/8 failed: %s", i, tostring(partError)), true)
            return
        end
        sourceParts[i] = part
        task.wait()
    end
    source = table.concat(sourceParts)
    if #source ~= 1698216 or not validSource(source) then
        status("Downloaded source is incomplete", true)
        return
    end
else
    status("Downloading original functions")
    local sourceError
    source, sourceError = timedFetch(function() return game:HttpGet(scriptUrl) end, 20)
    if not source then
        status("Download failed: " .. tostring(sourceError), true)
        return
    end
end
status("Downloaded " .. tostring(#source) .. " bytes; compiling")
local compileOk, chunk, compileError = pcall(originalLoadstring, source)
if not compileOk or type(chunk) ~= "function" then
    status("Compile failed: " .. tostring(compileError or chunk), true)
    return
end
local envOk, environment = pcall(getfenv, chunk)
if not envOk then
    status("Cannot read chunk environment: " .. tostring(environment), true)
    return
end
local installed, reason = installEnvironment(environment)
if not installed then
    status("Cannot patch environment: " .. tostring(reason), true)
    return
end
status("Environment patched; starting script")

task.spawn(function()
    local ok, runError = pcall(chunk)
    if not ok then
        status("Upstream error: " .. tostring(runError), true)
    elseif not menuSeen then
        status("Script returned; waiting for menu")
    end
end)

task.delay(20, function()
    if menuSeen then return end
    local message = authMatched
        and "Upstream menu did not open; the CDN build may have changed."
        or "Key/menu flow of the current CDN build was not recognized."
    status(message, true)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Bachreal", Text = message, Duration = 8,
        })
    end)
end)

task.delay(90, restoreEnvironments)

