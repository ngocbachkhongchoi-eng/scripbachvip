-- Bachreal v11 for Delta. Targets the RealKid BloxFruits auth flow observed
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
    if type(source) == "string" then
        if source:find("cdnrealkidhub.pages.dev/BloxFruits.lua", 1, true) then
            status("Original loader fetching Blox Fruits functions")
        elseif #source > 100000 then
            status("Compiling original functions: " .. tostring(#source) .. " bytes")
        end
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
    if isFrame and item.BackgroundTransparency >= 0.9 then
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
        if isControl then item.BackgroundTransparency = 0.08 end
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

        if not item:FindFirstChildOfClass("UIGradient") then
            local gradient = Instance.new("UIGradient")
            gradient.Name = "BachrealDepth"
            gradient.Rotation = 95
            gradient.Color = ColorSequence.new(isFrame and {
                ColorSequenceKeypoint.new(0, Color3.fromRGB(104, 62, 161)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(52, 27, 88)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 13, 45)),
            } or {
                ColorSequenceKeypoint.new(0, Color3.fromRGB(145, 90, 213)),
                ColorSequenceKeypoint.new(0.46, Color3.fromRGB(82, 44, 134)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 21, 76)),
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

local unpackerSource = [========[
-- zzlib by Francois Galea (2016-2022), adapted for Bachreal; license: WTFPL v2.
-- zzlib-bit32 - zlib decompression in Lua - version using bit/bit32 libraries

-- Copyright (c) 2016-2022 Francois Galea <fgalea at free.fr>
-- This program is free software. It comes without any warranty, to
-- the extent permitted by applicable law. You can redistribute it
-- and/or modify it under the terms of the Do What The Fuck You Want
-- To Public License, Version 2, as published by Sam Hocevar. See
-- the COPYING file or http://www.wtfpl.net/ for more details.

local inflate = {}

export type BitStream = {
	buf: string,
	len: number,
	pos: number,
	b: number,
	n: number,
	flushb: (self: BitStream, number) -> (),
	peekb: (self: BitStream, number) -> (number),
	getb: (self: BitStream, number) -> (number),
	getv: (self: BitStream, { number }, number) -> (number),
}

function inflate.bitstream_init(input)
	local bs: BitStream = {
		buf = "", -- character buffer
		len = 0, -- length of character buffer
		pos = 1, -- position in char buffer
		b = 0, -- bit buffer
		n = 0, -- number of bits in buffer

		-- get rid of n first bits
		flushb = function(self, n)
			self.n = self.n - n
			self.b = bit32.rshift(self.b, n)
		end,

		-- peek a number of n bits from stream
		peekb = function(self, n)
			while self.n < n do
				if self.pos > self.len then
					self.len = self.buf:len()
					self.pos = 1
				end
				self.b = self.b + bit32.lshift(self.buf:byte(self.pos), self.n)
				self.pos = self.pos + 1
				self.n = self.n + 8
			end
			return bit32.band(self.b, bit32.lshift(1, n) - 1)
		end,

		-- get a number of n bits from stream
		getb = function(self, n)
			local ret = self:peekb(n)
			self.n = self.n - n
			self.b = bit32.rshift(self.b, n)
			return ret
		end,

		-- get next variable-size of maximum size=n element from stream, according to Huffman table
		getv = function(self, hufftable, n)
			local e = hufftable[self:peekb(n)]
			local len = bit32.band(e, 15)
			local ret = bit32.rshift(e, 4)
			self.n = self.n - len
			self.b = bit32.rshift(self.b, len)
			return ret
		end,
	}

	bs.buf = input
	bs.len = bs.buf:len()
	return bs
end

local function hufftable_create(depths: { number }): ({ number }, number)
	local nvalues = #depths
	local nbits = 1
	local bl_count = {}
	local next_code = {}
	for i = 1, nvalues do
		local d = depths[i]
		if d > nbits then
			nbits = d
		end
		bl_count[d] = (bl_count[d] or 0) + 1
	end
	local tab = {}
	local code = 0
	bl_count[0] = 0
	for i = 1, nbits do
		code = (code + (bl_count[i - 1] or 0)) * 2
		next_code[i] = code
	end
	for i = 1, nvalues do
		local len = depths[i] or 0
		if len > 0 then
			local e = (i - 1) * 16 + len
			local code2 = next_code[len]
			local rcode = 0
			for j = 1, len do
				rcode = rcode + bit32.lshift(bit32.band(1, bit32.rshift(code2, j - 1)), len - j)
			end
			for j = 0, 2 ^ nbits - 1, 2 ^ len do
				tab[j + rcode] = e
			end
			next_code[len] = next_code[len] + 1
		end
	end
	return tab, nbits
end

local function block_loop(
	out: { number },
	bs: BitStream,
	nlit: number,
	ndist: number,
	littable: { number },
	disttable: { number }
)
	local lit
	repeat
		lit = bs:getv(littable, nlit)
		if lit < 256 then
			table.insert(out, lit)
		elseif lit > 256 then
			local nbits = 0
			local size = 3
			local dist = 1
			if lit < 265 then
				size = size + lit - 257
			elseif lit < 285 then
				nbits = bit32.rshift(lit - 261, 2)
				size = size + bit32.lshift(bit32.band(lit - 261, 3) + 4, nbits)
			else
				size = 258
			end
			if nbits > 0 then
				size = size + bs:getb(nbits)
			end
			local v = bs:getv(disttable, ndist)
			if v < 4 then
				dist = dist + v
			else
				nbits = bit32.rshift(v - 2, 1)
				dist = dist + bit32.lshift(bit32.band(v, 1) + 2, nbits)
				dist = dist + bs:getb(nbits)
			end
			local p = #out - dist + 1
			while size > 0 do
				table.insert(out, out[p])
				p = p + 1
				size = size - 1
			end
		end
	until lit == 256
end

local function block_dynamic(out: { number }, bs: BitStream)
	local order = { 17, 18, 19, 1, 9, 8, 10, 7, 11, 6, 12, 5, 13, 4, 14, 3, 15, 2, 16 }
	local hlit = 257 + bs:getb(5)
	local hdist = 1 + bs:getb(5)
	local hclen = 4 + bs:getb(4)
	local depths = {}
	for i = 1, hclen do
		local v = bs:getb(3)
		depths[order[i]] = v
	end
	for i = hclen + 1, 19 do
		depths[order[i]] = 0
	end
	local lengthtable, nlen = hufftable_create(depths)
	local i = 1
	while i <= hlit + hdist do
		local v = bs:getv(lengthtable, nlen)
		if v < 16 then
			depths[i] = v
			i = i + 1
		elseif v < 19 then
			local nbt = { 2, 3, 7 }
			local nb = nbt[v - 15]
			local c = 0
			local n = 3 + bs:getb(nb)
			if v == 16 then
				c = depths[i - 1]
			elseif v == 18 then
				n = n + 8
			end
			for _ = 1, n do
				depths[i] = c
				i = i + 1
			end
		else
			error("wrong entry in depth table for literal/length alphabet: " .. v)
		end
	end
	local litdepths = {}
	for j = 1, hlit do
		table.insert(litdepths, depths[j])
	end
	local littable, nlit = hufftable_create(litdepths)
	local distdepths = {}
	for j = hlit + 1, #depths do
		table.insert(distdepths, depths[j])
	end
	local disttable, ndist = hufftable_create(distdepths)
	block_loop(out, bs, nlit, ndist, littable, disttable)
end

local function block_static(out: { number }, bs: BitStream)
	local cnt = { 144, 112, 24, 8 }
	local dpt = { 8, 9, 7, 8 }
	local depths = {}
	for i = 1, 4 do
		local d = dpt[i]
		for _ = 1, cnt[i] do
			table.insert(depths, d)
		end
	end
	local littable, nlit = hufftable_create(depths)
	depths = {}
	for i = 1, 32 do
		depths[i] = 5
	end
	local disttable, ndist = hufftable_create(depths)
	block_loop(out, bs, nlit, ndist, littable, disttable)
end

local function block_uncompressed(out: { number }, bs: BitStream)
	bs:flushb(bit32.band(bs.n, 7))
	local len = bs:getb(16)
	if bs.n > 0 then
		error("Unexpected.. should be zero remaining bits in buffer.")
	end
	local nlen = bs:getb(16)
	if bit32.bxor(len, nlen) ~= 65535 then
		error("LEN and NLEN don't match")
	end
	for i = bs.pos, bs.pos + len - 1 do
		table.insert(out, bs.buf:byte(i, i))
	end
	bs.pos = bs.pos + len
end

function inflate.main(bs: BitStream): { number }
	local last, type
	local output = {}
	repeat
		last = bs:getb(1)
		type = bs:getb(2)
		if type == 0 then
			block_uncompressed(output, bs)
		elseif type == 1 then
			block_static(output, bs)
		elseif type == 2 then
			block_dynamic(output, bs)
		else
			error("unsupported block type")
		end
	until last == 1
	bs:flushb(bit32.band(bs.n, 7))
	return output
end

local crc32_table: { [number]: number } = {}
function inflate.crc32(s: string): number
	if crc32_table[0] == nil then
		crc32_table = {}
		for i = 0, 255 do
			local r = i
			for _ = 1, 8 do
				r = bit32.bxor(
					bit32.rshift(r, 1),
					bit32.band(0xedb88320, bit32.bnot(bit32.band(r, 1) - 1))
				)
			end
			crc32_table[i] = r
		end
	end
	local crc = bit32.bnot(0)
	for i = 1, #s do
		local c = s:byte(i)
		crc = bit32.bxor(crc32_table[bit32.bxor(c, bit32.band(crc, 0xff))], bit32.rshift(crc, 8))
	end
	crc = bit32.bnot(crc)
	if crc < 0 then
		-- in Lua < 5.2, sign extension was performed
		crc = crc + 4294967296
	end
	return crc
end

local infl = inflate
-- zzlib - zlib decompression in Lua - Implementation-independent code

-- Copyright (c) 2016-2022 Francois Galea <fgalea at free.fr>
-- This program is free software. It comes without any warranty, to
-- the extent permitted by applicable law. You can redistribute it
-- and/or modify it under the terms of the Do What The Fuck You Want
-- To Public License, Version 2, as published by Sam Hocevar. See
-- the COPYING file or http://www.wtfpl.net/ for more details.

-- `infl` is supplied by the combined single-file module
type BitStream = infl.BitStream

local zzlib = {}

local function arraytostr(array: { number })
	local tmp = {}
	local size = #array
	local pos = 1
	local imax = 1
	while size > 0 do
		local bsize = size >= 2048 and 2048 or size
		local s = string.char(unpack(array, pos, pos + bsize - 1))
		pos = pos + bsize
		size = size - bsize
		local i = 1
		while tmp[i] do
			s = tmp[i] .. s
			tmp[i] = nil
			i = i + 1
		end
		if i > imax then
			imax = i
		end
		tmp[i] = s
	end
	local str = ""
	for i = 1, imax do
		if tmp[i] then
			str = tmp[i] .. str
		end
	end
	return str
end

local function inflate_gzip(bs: BitStream)
	local id1, id2, cm, flg = bs.buf:byte(1, 4)
	if id1 ~= 31 or id2 ~= 139 then
		error("invalid gzip header")
	end
	if cm ~= 8 then
		error("only deflate format is supported")
	end
	bs.pos = 11
	if bit32.band(flg, 4) ~= 0 then
		local xl1, xl2 = bs.buf:byte(bs.pos, bs.pos + 1)
		local xlen = xl2 * 256 + xl1
		bs.pos = bs.pos + xlen + 2
	end
	if bit32.band(flg, 8) ~= 0 then
		local pos = bs.buf:find("\0", bs.pos)
		bs.pos = pos + 1
	end
	if bit32.band(flg, 16) ~= 0 then
		local pos = bs.buf:find("\0", bs.pos)
		bs.pos = pos + 1
	end
	if bit32.band(flg, 2) ~= 0 then
		-- TODO: check header CRC16
		bs.pos = bs.pos + 2
	end
	local result = arraytostr(infl.main(bs))
	local crc = bs:getb(8) + 256 * (bs:getb(8) + 256 * (bs:getb(8) + 256 * bs:getb(8)))
	if crc ~= infl.crc32(result) then
		error("checksum verification failed")
	end
	return result
end

-- compute Adler-32 checksum
local function adler32(s: string)
	local s1 = 1
	local s2 = 0
	for i = 1, #s do
		local c = s:byte(i)
		s1 = (s1 + c) % 65521
		s2 = (s2 + s1) % 65521
	end
	return s2 * 65536 + s1
end

local function inflate_zlib(bs: BitStream)
	local cmf = bs.buf:byte(1)
	local flg = bs.buf:byte(2)
	if (cmf * 256 + flg) % 31 ~= 0 then
		error("zlib header check bits are incorrect")
	end
	if bit32.band(cmf, 15) ~= 8 then
		error("only deflate format is supported")
	end
	if bit32.rshift(cmf, 4) ~= 7 then
		error("unsupported window size")
	end
	if bit32.band(flg, 32) ~= 0 then
		error("preset dictionary not implemented")
	end
	bs.pos = 3
	local result = arraytostr(infl.main(bs))
	local adler = ((bs:getb(8) * 256 + bs:getb(8)) * 256 + bs:getb(8)) * 256 + bs:getb(8)
	if adler ~= adler32(result) then
		error("checksum verification failed")
	end
	return result
end

local function inflate_raw(buf: string, offset: number, crc: number?)
	local bs = infl.bitstream_init(buf)
	bs.pos = offset
	local result = arraytostr(infl.main(bs))
	if crc and crc ~= infl.crc32(result) then
		error("checksum verification failed")
	end
	return result
end

function zzlib.gunzip(str)
	return inflate_gzip(infl.bitstream_init(str))
end

function zzlib.inflate(str)
	return inflate_zlib(infl.bitstream_init(str))
end

local function int2le(str, pos)
	local a, b = str:byte(pos, pos + 1)
	return b * 256 + a
end

local function int4le(str, pos)
	local a, b, c, d = str:byte(pos, pos + 3)
	return ((d * 256 + c) * 256 + b) * 256 + a
end

local function nextfile(buf, p)
	if int4le(buf, p) ~= 0x02014b50 then
		-- end of central directory list
		return
	end
	-- local flag = int2le(buf,p+8)
	local packed = int2le(buf, p + 10) ~= 0
	local crc = int4le(buf, p + 16)
	local namelen = int2le(buf, p + 28)
	local name = buf:sub(p + 46, p + 45 + namelen)
	local offset = int4le(buf, p + 42) + 1
	p = p + 46 + namelen + int2le(buf, p + 30) + int2le(buf, p + 32)
	if int4le(buf, offset) ~= 0x04034b50 then
		error("invalid local header signature")
	end
	local size = int4le(buf, offset + 18)
	local extlen = int2le(buf, offset + 28)
	offset = offset + 30 + namelen + extlen
	return p, name, offset, size, packed, crc
end

function zzlib.files(buf: string)
	local p = #buf - 21
	if int4le(buf, p) ~= 0x06054b50 then
		-- not sure there is a reliable way to locate the end of central directory record
		-- if it has a variable sized comment field
		error(".ZIP file comments not supported")
	end
	local cdoffset = int4le(buf, p + 16) + 1
	return nextfile, buf, cdoffset
end

function zzlib.unzip(buf: string, arg1: (string | number), arg2: number?)
	if type(arg1) == "number" then
		-- mode 1: unpack data from specified position in zip file
		return inflate_raw(buf, arg1, arg2)
	else
		-- mode 2: search and unpack file from zip file
		local filename = arg1
		for _, name, offset, size, packed, crc in zzlib.files(buf) do
			if name == filename then
				local result
				if not packed then
					-- no compression
					result = buf:sub(offset, offset + size - 1)
				else
					-- DEFLATE compression
					result = inflate_raw(buf, offset, crc)
				end
				return result
			end
		end
		error("file '" .. filename .. "' not found in ZIP archive")
	end
end

return zzlib
]========]
if type(bit32) ~= "table" then
    status("Lua bit32 library is unavailable", true)
    return
end
local unpackCompileOk, unpackerChunk = pcall(originalLoadstring, unpackerSource)
if not unpackCompileOk or type(unpackerChunk) ~= "function" then
    status("Decompressor compile failed: " .. tostring(unpackerChunk), true)
    return
end
local unpackOk, unpacker = pcall(unpackerChunk)
if not unpackOk or type(unpacker) ~= "table" or type(unpacker.gunzip) ~= "function" then
    status("Decompressor init failed: " .. tostring(unpacker), true)
    return
end
local sourcePath = "https://raw.githubusercontent.com/ngocbachkhongchoi-eng/scripbachvip/6b4e93440904488f7ecbbb0361326fbe5efc28ee/upstream/compressed-text/BloxFruits-2026-12-03-%02d.txt"
local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local base64Values = {}
for i = 1, #alphabet do base64Values[alphabet:byte(i)] = i - 1 end
local function decodeBase64Part(encoded, expectedLength)
    local bytes = {}
    local value, bits = 0, 0
    for i = 1, #encoded do
        local digit = base64Values[encoded:byte(i)]
        if digit == nil then error("invalid base64 character") end
        value = value * 64 + digit
        bits = bits + 6
        if bits >= 8 then
            bits = bits - 8
            bytes[#bytes + 1] = string.char(math.floor(value / (2 ^ bits)) % 256)
            value = value % (2 ^ bits)
        end
    end
    local decoded = table.concat(bytes)
    if #decoded ~= expectedLength then error("decoded part length mismatch") end
    return decoded
end
local function timedPart(fetcher, seconds, expectedLength)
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
    if type(result.body) ~= "string" or #result.body ~= expectedLength then
        return nil, "incomplete response"
    end
    return result.body
end
local pieces = {}
for i = 1, 8 do
    local partUrl = string.format(sourcePath, i)
    local expectedTextLength = i == 8 and 210832 or 210816
    local expectedBinaryLength = i == 8 and 158124 or 158112
    status(string.format("Downloading compressed text %d/8", i))
    local encoded, fetchError = timedPart(function() return game:HttpGet(partUrl) end,
        15, expectedTextLength)
    if not encoded and type(originalRequest) == "function" then
        status(string.format("Trying Delta request for part %d/8", i))
        local requestError
        encoded, requestError = timedPart(function()
            local response = originalRequest({ Url = partUrl, Method = "GET" })
            if type(response) ~= "table" then error("no response table") end
            local code = tonumber(response.StatusCode or response.Status or 0) or 0
            if code ~= 0 and (code < 200 or code >= 300) then error("HTTP " .. tostring(code)) end
            return response.Body or response.body
        end, 15, expectedTextLength)
        if not encoded then fetchError = tostring(fetchError) .. " / " .. tostring(requestError) end
    end
    if not encoded then
        status(string.format("Part %d/8 failed: %s", i, tostring(fetchError)), true)
        return
    end
    local decodeOk, decoded = pcall(decodeBase64Part, encoded, expectedBinaryLength)
    encoded = nil
    if not decodeOk then
        status(string.format("Part %d/8 decode failed: %s", i, tostring(decoded)), true)
        return
    end
    pieces[i] = decoded
    task.wait()
end
status("Assembling compressed functions")
local packed = table.concat(pieces)
pieces = nil
if #packed ~= 1264908 or packed:byte(1) ~= 31 or packed:byte(2) ~= 139 then
    status("Compressed data is incomplete", true)
    return
end
status("Decompressing original functions")
local unzipOk, source = pcall(unpacker.gunzip, packed)
packed = nil
if not unzipOk or type(source) ~= "string" or #source ~= 1698216
    or not source:find("Luraph", 1, true) then
    status("Decompression failed: " .. tostring(source), true)
    return
end
status("Compiling original functions")
local compileOk, chunk, compileError = pcall(originalLoadstring, source)
source = nil
if not compileOk or type(chunk) ~= "function" then
    status("Compile failed: " .. tostring(compileError or chunk), true)
    return
end
local envOk, environment = pcall(getfenv, chunk)
if not envOk then
    status("Cannot read script environment: " .. tostring(environment), true)
    return
end
local installed, reason = installEnvironment(environment)
if not installed then
    status("Cannot patch script environment: " .. tostring(reason), true)
    return
end
status("Starting original functions")
task.spawn(function()
    local ok, runError = pcall(chunk)
    if not ok then
        status("Original script error: " .. tostring(runError), true)
    elseif not menuSeen then
        status("Original functions started; waiting for menu")
    end
end)
task.delay(25, function()
    if menuSeen then return end
    local message = authMatched
        and "Original functions started, but menu was not detected."
        or "Original key/menu flow was not recognized."
    status(message, true)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Bachreal", Text = message, Duration = 8,
        })
    end)
end)




