--[[

        Neptune StatusBar
        \ Live run tracker for autofarms - companion to Neptune UI (LibraryV2)
        / Same palette, fonts and card style as the main library.

        Standalone: works with or without LibraryV2 loaded.
        When LibraryV2 (getgenv().Library) is present it:
            - reuses its Inter fonts
            - follows its theme presets / colour pickers
            - is destroyed automatically by Library:Unload()

        Docs: README.md next to this file.

    ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local NewUDim2 = UDim2.new
local NewUDim = UDim.new
local FromOffset = UDim2.fromOffset
local FromScale = UDim2.fromScale
local NewVector2 = Vector2.new
local Hex = Color3.fromHex
local MathFloor = math.floor
local MathCeil = math.ceil
local MathMax = math.max
local MathMin = math.min
local MathAbs = math.abs
local MathClamp = math.clamp
local MathRad = math.rad
local MathSin = math.sin
local Insert = table.insert
local Remove = table.remove
local Format = string.format

local Now = tick or os.clock

local genv = (getgenv and getgenv()) or _G

----------------------------------------------------------------------------------------------------
-- Module
----------------------------------------------------------------------------------------------------

local StatusBar = {
	Version = "1.0.0",
	Bars = {},
	MaxEvents = 3,
	EventWidth = 420,
	RenderRate = 0.1, -- seconds between UI refreshes (setters are free, the UI catches up at this rate)

	-- Palette: identical keys/values to LibraryV2's Palette.Default, plus status colours.
	Theme = {
		Background = Hex("0F1014"),
		SubBackground = Hex("12141A"),
		TabBackground = Hex("171821"),
		Divider = Hex("1B1E28"),
		SubText = Hex("4A4C57"),
		Accent = Hex("70D5D4"),
		AccentTwo = Hex("437C82"),
		AccentBright = Hex("B5F0EF"),
		Text = Hex("FFFFFF"),
		Muted = Hex("8B8E9A"),
		Track = Hex("1E2029"),
		Success = Hex("7ED382"),
		Warning = Hex("E8B857"),
		Error = Hex("E8575C"),
	},

	_Themed = {},
	_Spinners = {},
	_Events = {},
	_Gui = nil,
	_EventHost = nil,
	_Heartbeat = nil,
	_Accum = 0,
	_Fonts = nil,
	_Bridged = nil,
}

-- Kind / state names -> theme keys. Anything not listed is treated as a theme key or a Color3.
local KindAliases = {
	idle = "Muted", stopped = "Muted", off = "Muted", muted = "Muted", paused = "Muted",
	running = "Success", success = "Success", good = "Success", on = "Success",
	waiting = "Warning", warning = "Warning", warn = "Warning", busy = "Warning",
	error = "Error", bad = "Error", danger = "Error", failed = "Error",
	info = "Accent", accent = "Accent",
	text = "Text", subtext = "SubText",
}
local PulsingKinds = { running = true, busy = true, waiting = true }

local LIBRARY_KEYS = { "Background", "SubBackground", "TabBackground", "Divider", "SubText", "Accent", "AccentTwo", "AccentBright" }

local function ColorOf(key)
	if typeof(key) == "Color3" then return key end
	if type(key) == "string" then
		local alias = KindAliases[string.lower(key)]
		return StatusBar.Theme[alias or key] or StatusBar.Theme.Accent
	end
	return StatusBar.Theme.Accent
end

local function Opts(o)
	return type(o) == "table" and o or {}
end

----------------------------------------------------------------------------------------------------
-- Formatting helpers (exposed as StatusBar.Format)
----------------------------------------------------------------------------------------------------

local Fmt = {}

function Fmt.Number(n)
	if type(n) ~= "number" then return tostring(n) end
	if n ~= n then return "0" end
	local neg = n < 0
	n = MathAbs(n)
	local s
	if n % 1 ~= 0 and n < 1000 then
		s = Format("%.1f", n)
	else
		s = Format("%.0f", n)
	end
	local int, rest = s:match("^(%d+)(.*)$")
	if not int then return s end
	int = int:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	int = (int:gsub("^,", ""))
	return (neg and "-" or "") .. int .. rest
end

local CompactUnits = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
function Fmt.Compact(n)
	if type(n) ~= "number" then return tostring(n) end
	local a = MathAbs(n)
	for _, u in ipairs(CompactUnits) do
		if a >= u[1] then
			return (Format("%.1f", n / u[1]):gsub("%.0$", "")) .. u[2]
		end
	end
	return Fmt.Number(n)
end

function Fmt.Duration(sec)
	sec = MathMax(0, MathFloor(tonumber(sec) or 0))
	if sec < 60 then return sec .. "s" end
	if sec < 3600 then return Format("%dm %02ds", sec // 60, sec % 60) end
	return Format("%dh %02dm", sec // 3600, (sec % 3600) // 60)
end

function Fmt.Clock(sec)
	sec = MathMax(0, MathFloor(tonumber(sec) or 0))
	if sec < 3600 then return Format("%d:%02d", sec // 60, sec % 60) end
	return Format("%d:%02d:%02d", sec // 3600, (sec % 3600) // 60, sec % 60)
end

function Fmt.Percent(n)
	return Fmt.Number(MathFloor((tonumber(n) or 0) + 0.5)) .. "%"
end

-- "{cur} / {max}" style templates. Unknown tokens are left as-is.
function Fmt.Fill(template, map)
	return (string.gsub(tostring(template), "{(%w+)}", function(k)
		local v = map[k]
		if v == nil then return nil end
		return tostring(v)
	end))
end

local NamedFormats = {
	number = Fmt.Number,
	compact = Fmt.Compact,
	time = Fmt.Duration,
	duration = Fmt.Duration,
	clock = Fmt.Clock,
	percent = Fmt.Percent,
	raw = tostring,
}

local function ApplyFormat(value, format, prefix, suffix)
	local out
	if type(value) ~= "number" then
		out = tostring(value == nil and "-" or value)
	elseif type(format) == "function" then
		local ok, r = pcall(format, value)
		out = ok and tostring(r) or tostring(value)
	else
		out = (NamedFormats[format or "number"] or Fmt.Number)(value)
	end
	return (prefix or "") .. out .. (suffix or "")
end

StatusBar.Format = Fmt

----------------------------------------------------------------------------------------------------
-- Instance helpers
----------------------------------------------------------------------------------------------------

local function Themed(inst, prop, key)
	inst[prop] = ColorOf(key)
	Insert(StatusBar._Themed, { inst, prop, key })
end

-- New(ClassName, props, themeMap) : themeMap = { BackgroundColor3 = "Background", ... }
local function New(class, props, theme)
	local inst = Instance.new(class)
	local parent
	for k, v in next, props or {} do
		if k == "Parent" then parent = v else inst[k] = v end
	end
	if theme then
		for prop, key in next, theme do Themed(inst, prop, key) end
	end
	if parent then inst.Parent = parent end
	return inst
end

local function Corner(parent, r)
	return New("UICorner", { CornerRadius = NewUDim(0, r or 8), Parent = parent })
end

local function Stroke(parent, key, thickness)
	return New("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent }, { Color = key or "Divider" })
end

local function Padding(parent, t, r, b, l)
	return New("UIPadding", {
		PaddingTop = NewUDim(0, t or 0), PaddingRight = NewUDim(0, r or 0),
		PaddingBottom = NewUDim(0, b or 0), PaddingLeft = NewUDim(0, l or 0),
		Parent = parent,
	})
end

local function List(parent, gap, horizontal, extra)
	local p = {
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = NewUDim(0, gap or 0),
		Parent = parent,
	}
	for k, v in next, extra or {} do p[k] = v end
	return New("UIListLayout", p)
end

local function Box(parent, props, theme)
	local p = { BackgroundTransparency = 1, BorderSizePixel = 0, Size = NewUDim2(1, 0, 0, 0), Parent = parent }
	for k, v in next, props or {} do p[k] = v end
	return New("Frame", p, theme)
end

local function Fonts()
	return StatusBar._Fonts
end

-- Text label. `colorKey` themes the colour; leave nil when the colour is set at render time.
local function Text(parent, props, colorKey)
	local p = {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		FontFace = Fonts().Regular,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		RichText = false, -- game strings (enemy names, logs) must never be parsed as markup
		Text = "",
		Parent = parent,
	}
	for k, v in next, props or {} do p[k] = v end
	return New("TextLabel", p, colorKey and { TextColor3 = colorKey } or nil)
end

local TweenFast = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenTrail = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.2)
local TweenFlash = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function Tween(inst, info, props)
	local t = TweenService:Create(inst, info, props)
	t:Play()
	return t
end

-- Progress bar with a lagging "damage trail" (the grey chip after a hit in the reference shot).
local function NewBar(parent, height, trackKey, order)
	local track = Box(parent, { Name = "Bar", Size = NewUDim2(1, 0, 0, height or 6), BackgroundTransparency = 0, ClipsDescendants = true, LayoutOrder = order or 0 }, { BackgroundColor3 = trackKey or "Track" })
	Corner(track, 99)
	local trail = Box(track, { Name = "Trail", Size = FromScale(0, 1), BackgroundTransparency = 0.55, ZIndex = 2 }, { BackgroundColor3 = "Muted" })
	Corner(trail, 99)
	local fill = Box(track, { Name = "Fill", Size = FromScale(0, 1), BackgroundTransparency = 0, ZIndex = 3 })
	Corner(fill, 99)
	return { Track = track, Trail = trail, Fill = fill, Value = nil }
end

local function ResolveBarColor(color, ratio)
	if color == "auto" then
		if ratio > 0.5 then return ColorOf("Success") end
		if ratio > 0.25 then return ColorOf("Warning") end
		return ColorOf("Error")
	end
	return ColorOf(color)
end

local function SetBar(bar, ratio, color)
	ratio = MathClamp(tonumber(ratio) or 0, 0, 1)
	bar.Fill.BackgroundColor3 = color
	local prev = bar.Value
	if prev == ratio then return end
	bar.Value = ratio
	local size = FromScale(ratio, 1)
	if prev == nil then
		bar.Fill.Size = size
		bar.Trail.Size = size
		return
	end
	Tween(bar.Fill, TweenFast, { Size = size })
	if ratio < prev then
		Tween(bar.Trail, TweenTrail, { Size = size })
	else
		bar.Trail.Size = size
	end
end

----------------------------------------------------------------------------------------------------
-- Fonts / GUI host / LibraryV2 bridge
----------------------------------------------------------------------------------------------------

local function RegisterFont(name, url)
	local dir = "Erm/Fonts" -- same cache folder as LibraryV2, so the .ttf is downloaded once for both
	if not isfolder("Erm") then makefolder("Erm") end
	if not isfolder(dir) then makefolder(dir) end
	local ttf = dir .. "/" .. name .. ".ttf"
	local desc = dir .. "/" .. name .. ".font"
	if not isfile(ttf) then writefile(ttf, game:HttpGet(url)) end
	writefile(desc, HttpService:JSONEncode({
		name = name,
		faces = { { name = "Regular", weight = 200, style = "Normal", assetId = getcustomasset(ttf) } },
	}))
	return getcustomasset(desc)
end

local function ResolveFonts()
	if StatusBar._Fonts then return StatusBar._Fonts end
	local Lib = genv.Library
	local fonts
	if type(Lib) == "table" and type(Lib.Fonts) == "table" and Lib.Fonts.Regular and Lib.Fonts.SemiBold then
		fonts = { Regular = Lib.Fonts.Regular, SemiBold = Lib.Fonts.SemiBold }
	else
		local ok, result = pcall(function()
			return {
				Regular = Font.new(RegisterFont("InterMedium", "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/Inter_28pt-Medium.ttf"), Enum.FontWeight.Regular, Enum.FontStyle.Normal),
				SemiBold = Font.new(RegisterFont("InterSemiBold", "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/Inter_28pt-SemiBold.ttf"), Enum.FontWeight.Regular, Enum.FontStyle.Normal),
			}
		end)
		fonts = ok and result or {
			Regular = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium),
			SemiBold = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold),
		}
	end
	fonts.Mono = Font.fromEnum(Enum.Font.RobotoMono)
	StatusBar._Fonts = fonts
	return fonts
end

local function ParentGui(gui)
	local ok = pcall(function()
		local h = gethui and gethui()
		assert(h)
		gui.Parent = h
	end)
	if ok and gui.Parent then return end
	ok = pcall(function() gui.Parent = CoreGui end)
	if ok and gui.Parent then return end
	local lp = Players.LocalPlayer
	gui.Parent = lp and lp:WaitForChild("PlayerGui")
end

function StatusBar:_ApplyTheme()
	local list = self._Themed
	local i, n = 1, #list
	while i <= n do
		local e = list[i]
		if not e[1] or not e[1].Parent then
			list[i] = list[n]; list[n] = nil; n = n - 1
		else
			pcall(function() e[1][e[2]] = ColorOf(e[3]) end)
			i = i + 1
		end
	end
	for _, bar in ipairs(self.Bars) do bar:_Invalidate() end
end

-- Merge colours into the theme and repaint everything. Keys: see StatusBar.Theme.
function StatusBar:SetTheme(colors)
	for k, v in next, Opts(colors) do
		if typeof(v) == "Color3" then self.Theme[k] = v end
	end
	self:_ApplyTheme()
	return self
end

-- Hook into LibraryV2: unload together, and mirror its palette (presets + colour pickers).
function StatusBar:AttachLibrary(Lib)
	Lib = Lib or genv.Library
	if type(Lib) ~= "table" or self._Bridged == Lib or not self._Gui then return self end
	self._Bridged = Lib
	if type(Lib.OnUnload) == "function" then
		pcall(Lib.OnUnload, Lib, function() StatusBar:DestroyAll() end)
	end
	if type(Lib.RegisterThemeProperty) == "function" and type(Lib.RegisterThemeRenderer) == "function" then
		-- Invisible probe frames: the library recolours them on every theme change,
		-- and our renderer reads the new colours back from them.
		local folder = New("Folder", { Name = "ThemeProbe", Parent = self._Gui })
		local probes = {}
		for _, key in ipairs(LIBRARY_KEYS) do
			local f = New("Frame", { Visible = false, BackgroundColor3 = self.Theme[key], Parent = folder })
			probes[key] = f
			pcall(Lib.RegisterThemeProperty, Lib, f, "BackgroundColor3", key)
		end
		pcall(Lib.RegisterThemeRenderer, Lib, function()
			local changed = false
			for key, f in next, probes do
				if f.Parent and f.BackgroundColor3 ~= StatusBar.Theme[key] then
					StatusBar.Theme[key] = f.BackgroundColor3
					changed = true
				end
			end
			if changed then StatusBar:_ApplyTheme() end
		end)
		if type(Lib.RefreshPalette) == "function" then pcall(Lib.RefreshPalette, Lib) end
	end
	return self
end

local function Step(dt)
	for owner, s in next, StatusBar._Spinners do
		if not s.Camera.Parent then
			StatusBar._Spinners[owner] = nil
		else
			s.Angle = s.Angle + dt * s.Speed
			local dir = CFrame.Angles(0, s.Angle, 0):VectorToWorldSpace(s.Dir)
			s.Camera.CFrame = CFrame.lookAt(s.Center + dir * s.Dist + Vector3.new(0, s.Lift, 0), s.Center)
		end
	end
	-- drop theme entries of destroyed instances (event cards, removed chips) every few seconds
	StatusBar._PruneAccum = (StatusBar._PruneAccum or 0) + dt
	if StatusBar._PruneAccum >= 5 then
		StatusBar._PruneAccum = 0
		local list = StatusBar._Themed
		local i, n = 1, #list
		while i <= n do
			local inst = list[i][1]
			if not inst or not inst.Parent then
				list[i] = list[n]; list[n] = nil; n = n - 1
			else
				i = i + 1
			end
		end
	end
	StatusBar._Accum = StatusBar._Accum + dt
	if StatusBar._Accum < StatusBar.RenderRate then return end
	StatusBar._Accum = 0
	for _, bar in ipairs(StatusBar.Bars) do
		bar:_Step()
	end
end

local function EnsureGui()
	ResolveFonts()
	if StatusBar._Gui and StatusBar._Gui.Parent then
		StatusBar:AttachLibrary()
		return StatusBar._Gui
	end
	local gui = New("ScreenGui", {
		Name = "\0",
		DisplayOrder = 997, -- under LibraryV2 notifications (1000) and keybind list (998)
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	ParentGui(gui)
	StatusBar._Gui = gui
	StatusBar._Bridged = nil

	local host = Box(gui, {
		Name = "Events",
		AnchorPoint = NewVector2(0.5, 0),
		Position = NewUDim2(0.5, 0, 0, 60), -- clear of the topbar, same offset as LibraryV2 notifications
		Size = NewUDim2(0, StatusBar.EventWidth, 1, -84),
		ZIndex = 10, -- always above the status cards
	})
	List(host, 10, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
	StatusBar._EventHost = host

	if not StatusBar._Heartbeat then
		StatusBar._Heartbeat = RunService.Heartbeat:Connect(Step)
	end
	StatusBar:AttachLibrary()
	return gui
end

----------------------------------------------------------------------------------------------------
-- Bar
----------------------------------------------------------------------------------------------------

local Bar = {}
Bar.__index = Bar

local function IsMobile()
	local Lib = genv.Library
	if type(Lib) == "table" and type(Lib.IsMobileMode) == "function" then
		local ok, r = pcall(Lib.IsMobileMode, Lib)
		if ok then return r end
	end
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function ToImage(id)
	if id == nil or id == false then return nil end
	if type(id) == "number" then return "rbxassetid://" .. id end
	id = tostring(id)
	if id:match("^%d+$") then return "rbxassetid://" .. id end
	return id
end

--[[
	StatusBar.new({
		Title = "Auto Farm",      -- header title
		Level = nil,              -- small grey text after the title ("Lv 5")
		State = "Idle",           -- status line under the title
		Kind = "idle",            -- state colour: idle | running | waiting | success | error | info | <theme key> | Color3
		Icon = nil,               -- asset id for the header icon (default: a status dot)
		Width = 300,
		Position = UDim2,         -- default: top-left, next to existing bars
		Scale = nil,              -- UIScale (default 0.85 on mobile, 1 otherwise)
		Minimized = false,
		Draggable = true,
		Visible = true,
	})
]]
function StatusBar.new(opts)
	opts = Opts(opts)
	local gui = EnsureGui()
	local self = setmetatable({
		Components = {},
		_conns = {},
		_order = 0,
		_title = tostring(opts.Title or "Auto Farm"),
		_level = opts.Level and tostring(opts.Level) or "",
		_state = tostring(opts.State or "Idle"),
		_kind = opts.Kind or "idle",
		_minimized = opts.Minimized == true,
		_dirty = true,
		Destroyed = false,
	}, Bar)
	self.Width = tonumber(opts.Width) or 300

	local index = #StatusBar.Bars
	local root = New("Frame", {
		Name = "StatusBar",
		Size = FromOffset(self.Width, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = opts.Position or FromOffset(20 + index * (self.Width + 12), 100),
		BorderSizePixel = 0,
		Active = true,
		Visible = opts.Visible ~= false,
		Parent = gui,
	}, { BackgroundColor3 = "Background" })
	Corner(root, 8)
	Stroke(root, "Divider")
	New("UIScale", { Scale = tonumber(opts.Scale) or (IsMobile() and 0.85 or 1), Parent = root })
	List(root, 0)
	self.Root = root

	-- Header ------------------------------------------------------------------
	local header = Box(root, { Name = "Header", Size = NewUDim2(1, 0, 0, 54), LayoutOrder = 1, Active = true })
	self.Header = header

	local iconBox = Box(header, {
		Name = "Icon", AnchorPoint = NewVector2(0, 0.5), Position = NewUDim2(0, 14, 0.5, 0),
		Size = FromOffset(28, 28), BackgroundTransparency = 0,
	}, { BackgroundColor3 = "TabBackground" })
	Corner(iconBox, 7)
	local ring = Box(iconBox, { AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(8, 8), BackgroundTransparency = 0.5, Visible = false })
	Corner(ring, 99)
	local dot = Box(iconBox, { AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(8, 8), BackgroundTransparency = 0, ZIndex = 2 })
	Corner(dot, 99)
	local iconImg = New("ImageLabel", {
		AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(16, 16),
		BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false, ZIndex = 2, Parent = iconBox,
	})
	TweenService:Create(ring, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1), {
		Size = FromOffset(22, 22), BackgroundTransparency = 1,
	}):Play()
	self._dot, self._ring, self._iconImg = dot, ring, iconImg
	self:SetIcon(opts.Icon)

	local titleRow = Box(header, { Name = "TitleRow", Position = NewUDim2(0, 52, 0, 9), Size = NewUDim2(1, -96, 0, 20) })
	List(titleRow, 7, true, { VerticalAlignment = Enum.VerticalAlignment.Center })
	self._titleLbl = Text(titleRow, {
		Size = NewUDim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Fonts().SemiBold, TextSize = 15, LayoutOrder = 1,
	}, "Text")
	New("UISizeConstraint", { MaxSize = NewVector2(self.Width - 150, 20), Parent = self._titleLbl })
	self._levelLbl = Text(titleRow, {
		Size = NewUDim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextSize = 13, LayoutOrder = 2,
	}, "Muted")
	self._stateLbl = Text(header, { Position = NewUDim2(0, 52, 0, 29), Size = NewUDim2(1, -96, 0, 16) })

	local minBtn = New("TextButton", {
		Name = "Minimize", AnchorPoint = NewVector2(1, 0.5), Position = NewUDim2(1, -10, 0.5, 0),
		Size = FromOffset(26, 26), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = header,
	})
	local hLine = Box(minBtn, { AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(11, 2), BackgroundTransparency = 0 }, { BackgroundColor3 = "Muted" })
	Corner(hLine, 99)
	local vLine = Box(minBtn, { AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(2, 11), BackgroundTransparency = 0, Visible = false }, { BackgroundColor3 = "Muted" })
	Corner(vLine, 99)
	self._vLine = vLine
	self:_Conn(minBtn.MouseButton1Click, function() self:Minimize(not self._minimized) end)
	self:_Conn(minBtn.MouseEnter, function() Tween(hLine, TweenFast, { BackgroundColor3 = ColorOf("Text") }); Tween(vLine, TweenFast, { BackgroundColor3 = ColorOf("Text") }) end)
	self:_Conn(minBtn.MouseLeave, function() Tween(hLine, TweenFast, { BackgroundColor3 = ColorOf("Muted") }); Tween(vLine, TweenFast, { BackgroundColor3 = ColorOf("Muted") }) end)

	-- Body --------------------------------------------------------------------
	local body = Box(root, { Name = "Body", AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	Padding(body, 0, 14, 14, 14)
	List(body, 12)
	self.Body = body

	if opts.Draggable ~= false then self:_MakeDraggable() end

	Insert(StatusBar.Bars, self)
	self:_RenderHeader()
	self:Minimize(self._minimized)
	return self
end

function Bar:_Conn(signal, fn)
	local c = signal:Connect(fn)
	Insert(self._conns, c)
	return c
end

function Bar:_MakeDraggable()
	local root, handle = self.Root, self.Header
	local dragging, startInput, startPos
	self:_Conn(handle.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		dragging = true
		startInput = input.Position
		-- relative to the ScreenGui so the topbar inset convention never makes the card jump
		local origin = root.Parent and root.Parent:IsA("GuiBase2d") and root.Parent.AbsolutePosition or NewVector2(0, 0)
		startPos = root.AbsolutePosition - origin
		root.AnchorPoint = NewVector2(0, 0)
		root.Position = FromOffset(startPos.X, startPos.Y)
		local c
		c = input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
				c:Disconnect()
			end
		end)
	end)
	self:_Conn(UserInputService.InputChanged, function(input)
		if not dragging then return end
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseMovement and t ~= Enum.UserInputType.Touch then return end
		local delta = input.Position - startInput
		local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or NewVector2(1920, 1080)
		local size = root.AbsoluteSize
		local x = MathClamp(startPos.X + delta.X, 0, MathMax(0, vp.X - size.X))
		local y = MathClamp(startPos.Y + delta.Y, 0, MathMax(0, vp.Y - size.Y))
		root.Position = FromOffset(x, y)
	end)
	self:_Conn(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

function Bar:_RenderHeader()
	self._titleLbl.Text = self._title
	self._levelLbl.Text = self._level
	self._levelLbl.Visible = self._level ~= ""
	self._stateLbl.Text = self._state
	local c = ColorOf(self._kind)
	self._stateLbl.TextColor3 = c
	self._dot.BackgroundColor3 = c
	self._ring.BackgroundColor3 = c
	self._iconImg.ImageColor3 = c
	local pulse = type(self._kind) == "string" and PulsingKinds[string.lower(self._kind)] == true
	self._ring.Visible = pulse and not self._iconImg.Visible
end

-- Called by the shared render loop (RenderRate). Only dirty components redraw.
function Bar:_Step()
	if self.Destroyed then return end
	if self._dirty then
		self._dirty = false
		self:_RenderHeader()
	end
	for _, comp in ipairs(self.Components) do
		if comp._dirty then
			comp._dirty = false
			local ok, err = pcall(comp._Render, comp)
			if not ok then warn("[StatusBar] render error:", err) end
		end
		if comp._Tick then pcall(comp._Tick, comp) end
	end
end

function Bar:_Invalidate()
	self._dirty = true
	for _, comp in ipairs(self.Components) do comp._dirty = true end
end

function Bar:_Add(comp, frame)
	self._order = self._order + 1
	frame.LayoutOrder = self._order
	comp.Bar = self
	comp.Frame = frame
	comp._dirty = false
	Insert(self.Components, comp)
	self.Body.Visible = not self._minimized
	pcall(comp._Render, comp)
	return comp
end

---- Header API -------------------------------------------------------------------------------------

function Bar:SetTitle(title, level)
	self._title = tostring(title or "")
	if level ~= nil then self._level = tostring(level) end
	self._dirty = true
	return self
end

function Bar:SetLevel(level)
	self._level = level and tostring(level) or ""
	self._dirty = true
	return self
end

function Bar:SetState(text, kind)
	self._state = tostring(text or "")
	if kind ~= nil then self._kind = kind end
	self._dirty = true
	return self
end
Bar.SetStatus = Bar.SetState

function Bar:SetIcon(id)
	local img = ToImage(id)
	self._iconImg.Image = img or ""
	self._iconImg.Visible = img ~= nil
	self._dot.Visible = img == nil
	self._dirty = true
	return self
end

function Bar:Minimize(state)
	self._minimized = state == true
	self.Body.Visible = not self._minimized and #self.Components > 0
	self._vLine.Visible = self._minimized
	return self
end

function Bar:IsMinimized() return self._minimized end

function Bar:SetVisible(v)
	self.Root.Visible = v ~= false
	return self
end

function Bar:Toggle()
	self.Root.Visible = not self.Root.Visible
	return self
end

function Bar:SetPosition(udim2)
	self.Root.Position = udim2
	return self
end

function Bar:Reset()
	for _, comp in ipairs(self.Components) do
		if comp.Reset then pcall(comp.Reset, comp) end
	end
	return self
end

function Bar:Destroy()
	if self.Destroyed then return end
	self.Destroyed = true
	for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
	self._conns = {}
	for _, comp in ipairs(self.Components) do StatusBar._Spinners[comp] = nil end
	pcall(function() self.Root:Destroy() end)
	for i, b in ipairs(StatusBar.Bars) do
		if b == self then Remove(StatusBar.Bars, i) break end
	end
end

---- Shortcuts --------------------------------------------------------------------------------------

-- Push to the first log on this bar.
function Bar:Log(text, kind)
	for _, comp in ipairs(self.Components) do
		if comp.Push then comp:Push(text, kind) return self end
	end
	return self
end

-- Find a stat by name across every stats block on this bar.
function Bar:Stat(name)
	for _, comp in ipairs(self.Components) do
		if comp._stats and comp._stats[name] then return comp._stats[name] end
	end
	return nil
end

function Bar:Increment(name, amount)
	local s = self:Stat(name)
	if s and s.Increment then s:Increment(amount) end
	return self
end

function Bar:SetStat(name, value)
	local s = self:Stat(name)
	if s and s.Set then s:Set(value) end
	return self
end

----------------------------------------------------------------------------------------------------
-- Component: Target  (enemy / player card with 3D preview + health bar)
----------------------------------------------------------------------------------------------------

local Target = {}
Target.__index = Target

local StripClasses = { "LuaSourceContainer", "Sound", "ParticleEmitter", "Beam", "Trail", "BillboardGui", "SurfaceGui", "Light", "ForceField", "Fire", "Smoke", "Sparkles", "ProximityPrompt", "ClickDetector" }

local function CloneForViewport(model)
	if typeof(model) ~= "Instance" then return nil end
	local okCount, count = pcall(function() return #model:GetDescendants() end)
	if not okCount or count > 3000 then return nil end
	local wasArchivable
	pcall(function()
		wasArchivable = model.Archivable
		model.Archivable = true
	end)
	local ok, clone = pcall(function() return model:Clone() end)
	if wasArchivable == false then pcall(function() model.Archivable = false end) end
	if not ok or not clone then return nil end
	for _, d in ipairs(clone:GetDescendants()) do
		pcall(function()
			for _, cls in ipairs(StripClasses) do
				if d:IsA(cls) then d:Destroy() return end
			end
			if d:IsA("BasePart") then
				d.Anchored = true
			elseif d:IsA("Humanoid") then
				d.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end)
	end
	return clone
end

local function BoundsOf(inst)
	if inst:IsA("Model") then
		local cf, size = inst:GetBoundingBox()
		local pivot = inst:GetPivot()
		return cf, size, pivot.LookVector
	elseif inst:IsA("BasePart") then
		return inst.CFrame, inst.Size, inst.CFrame.LookVector
	end
	return nil
end

--[[
	Bar:AddTarget({
		Label = "Target",          -- top-left text of the panel
		Mode = "",                 -- top-right grey text ("Auto Play", "You")
		Icon = nil,                -- small icon before the label
		Preview = true,            -- show the 3D/image preview area
		PreviewHeight = 110,
		Spin = true,               -- slowly rotate the 3D preview
		Color = "Error",           -- health colour (theme key, kind, Color3 or "auto")
		HealthFormat = "{cur} / {max}",   -- tokens: {cur} {max} {pct}
		Health = nil, MaxHealth = nil,
		Model = nil, Image = nil,
		Placeholder = "No target",
	})
]]
function Bar:AddTarget(opts)
	opts = Opts(opts)
	local T = setmetatable({
		_label = tostring(opts.Label or opts.Name or "Target"),
		_mode = tostring(opts.Mode or ""),
		_cur = tonumber(opts.Health),
		_max = tonumber(opts.MaxHealth),
		_color = opts.Color or "Error",
		_format = opts.HealthFormat or "{cur} / {max}",
		_image = ToImage(opts.Image),
		_placeholder = tostring(opts.Placeholder or "No target"),
		_spin = opts.Spin ~= false,
		_modelDirty = true,
		_modelSource = opts.Model,
	}, Target)

	local panel = Box(nil, { Name = "Target", AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 0 }, { BackgroundColor3 = "TabBackground" })
	Corner(panel, 8)
	Stroke(panel, "Divider")
	local glow = Box(panel, { Name = "Glow", Size = NewUDim2(1, 0, 0, 56), BackgroundTransparency = 0 }, { BackgroundColor3 = "Accent" })
	Corner(glow, 8)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.9, 1), Parent = glow })

	local content = Box(panel, { Name = "Content", AutomaticSize = Enum.AutomaticSize.Y })
	Padding(content, 12, 12, 12, 12)
	List(content, 8)

	local top = Box(content, { Size = NewUDim2(1, 0, 0, 18), LayoutOrder = 1 })
	local labelX = 0
	if opts.Icon then
		New("ImageLabel", {
			AnchorPoint = NewVector2(0, 0.5), Position = NewUDim2(0, 0, 0.5, 0), Size = FromOffset(16, 16),
			BackgroundTransparency = 1, Image = ToImage(opts.Icon), ScaleType = Enum.ScaleType.Fit, Parent = top,
		}, { ImageColor3 = "Text" })
		labelX = 22
	end
	T._labelLbl = Text(top, { Position = NewUDim2(0, labelX, 0, 0), Size = NewUDim2(0.6, -labelX, 1, 0), FontFace = Fonts().SemiBold, TextSize = 13 }, "Text")
	T._modeLbl = Text(top, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right }, "Muted")

	local previewH = opts.Preview == false and 0 or (tonumber(opts.PreviewHeight) or 110)
	local preview = Box(content, { Name = "Preview", Size = NewUDim2(1, 0, 0, previewH), LayoutOrder = 2, Visible = previewH > 0 })
	local vp = New("ViewportFrame", {
		Size = FromScale(1, 1), BackgroundTransparency = 1, Visible = false,
		Ambient = Color3.fromRGB(175, 175, 180), LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(-1, -1.5, -1), Parent = preview,
	})
	local cam = New("Camera", { FieldOfView = 35, Parent = vp })
	vp.CurrentCamera = cam
	T._vp, T._cam = vp, cam
	T._img = New("ImageLabel", { Size = FromScale(1, 1), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Visible = false, Parent = preview })
	T._ph = Text(preview, { Size = FromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center }, "SubText")

	local hpRow = Box(content, { Size = NewUDim2(1, 0, 0, 16), LayoutOrder = 3 })
	T._hpLbl = Text(hpRow, { Size = NewUDim2(0.7, 0, 1, 0) }, "Text")
	T._pctLbl = Text(hpRow, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.3, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right }, "Muted")
	T._bar = NewBar(content, 6, "Background", 4)

	local footer = Box(content, { Size = NewUDim2(1, 0, 0, 16), LayoutOrder = 5, Visible = false })
	T._footL = Text(footer, { Size = NewUDim2(0.45, 0, 1, 0) }, "Muted")
	T._footR = Text(footer, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.55, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().SemiBold }, "Text")
	T._footer = footer

	panel.Parent = self.Body
	return self:_Add(T, panel)
end

function Target:_BuildModel()
	if self._clone then pcall(function() self._clone:Destroy() end) self._clone = nil end
	StatusBar._Spinners[self] = nil
	local clone = self._modelSource and CloneForViewport(self._modelSource)
	if clone then
		clone.Parent = self._vp
		local ok, cf, size, look = pcall(BoundsOf, clone)
		if ok and cf then
			local center = cf.Position
			local radius = MathMax(size.Magnitude * 0.5, 0.5) * 0.92
			local dist = radius / MathSin(MathRad(self._cam.FieldOfView * 0.5))
			local flat = Vector3.new(look.X, 0, look.Z)
			flat = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
			local dir = CFrame.Angles(0, MathRad(28), 0):VectorToWorldSpace(flat)
			local lift = radius * 0.2
			self._cam.CFrame = CFrame.lookAt(center + dir * dist + Vector3.new(0, lift, 0), center)
			if self._spin then
				StatusBar._Spinners[self] = { Camera = self._cam, Center = center, Dir = dir, Dist = dist, Lift = lift, Angle = 0, Speed = 0.45 }
			end
		end
		self._clone = clone
		self._vp.Visible = true
		self._img.Visible = false
		self._ph.Visible = false
	else
		self._vp.Visible = false
		self._img.Image = self._image or ""
		self._img.Visible = self._image ~= nil
		self._ph.Visible = self._image == nil
		self._ph.Text = self._placeholder
	end
end

function Target:_Render()
	self._labelLbl.Text = self._label
	self._modeLbl.Text = self._mode
	local cur, max = self._cur, self._max
	local ratio = 0
	if cur and max and max > 0 then
		ratio = MathClamp(cur / max, 0, 1)
		local shown = cur > 0 and MathCeil(cur) or 0
		local pct = MathFloor(ratio * 100 + 0.5)
		self._hpLbl.Text = Fmt.Fill(self._format, { cur = Fmt.Number(shown), max = Fmt.Number(MathCeil(max)), pct = pct })
		self._pctLbl.Text = pct .. "%"
	else
		self._hpLbl.Text = cur and Fmt.Number(cur) or "-"
		self._pctLbl.Text = ""
	end
	SetBar(self._bar, ratio, ResolveBarColor(self._color, ratio))
	local hasFooter = self._footLText ~= nil or self._footRText ~= nil
	self._footer.Visible = hasFooter
	if hasFooter then
		self._footL.Text = self._footLText or ""
		self._footR.Text = self._footRText or ""
	end
	if self._modelDirty then
		self._modelDirty = false
		self:_BuildModel()
	end
end

local function Mark(comp)
	comp._dirty = true
	return comp
end

function Target:SetLabel(text) self._label = tostring(text or "") return Mark(self) end
Target.SetName = Target.SetLabel
function Target:SetMode(text) self._mode = tostring(text or "") return Mark(self) end
function Target:SetColor(color) self._color = color return Mark(self) end

function Target:SetHealth(cur, max)
	self._cur = tonumber(cur)
	if max ~= nil then self._max = tonumber(max) end
	return Mark(self)
end

-- Pass a Model or BasePart (cloned into a ViewportFrame once per change), or nil to clear.
function Target:SetModel(model)
	if model == self._modelSource then return self end
	self._modelSource = model
	self._modelDirty = true
	return Mark(self)
end

function Target:SetImage(id)
	self._image = ToImage(id)
	self._modelSource = nil
	self._modelDirty = true
	return Mark(self)
end

function Target:SetAvatar(userId)
	return self:SetImage("rbxthumb://type=AvatarHeadShot&id=" .. tostring(userId) .. "&w=150&h=150")
end

function Target:SetFooter(left, right)
	self._footLText = left ~= nil and tostring(left) or nil
	self._footRText = right ~= nil and tostring(right) or nil
	return Mark(self)
end

-- Bulk update: { Label, Mode, Health, MaxHealth, Model, Image, Color }
function Target:Set(t)
	t = Opts(t)
	if t.Label or t.Name then self:SetLabel(t.Label or t.Name) end
	if t.Mode then self:SetMode(t.Mode) end
	if t.Health or t.MaxHealth then self:SetHealth(t.Health or self._cur, t.MaxHealth) end
	if t.Color then self:SetColor(t.Color) end
	if t.Model ~= nil then self:SetModel(t.Model) end
	if t.Image ~= nil then self:SetImage(t.Image) end
	return self
end

function Target:Clear()
	self._cur, self._max = nil, nil
	self._modelSource = nil
	self._image = nil
	self._modelDirty = true
	self._bar.Value = nil
	return Mark(self)
end

----------------------------------------------------------------------------------------------------
-- Component: Meter  ("You · Lv 7        159 / 206 · 77%"  + bar)
----------------------------------------------------------------------------------------------------

local Meter = {}
Meter.__index = Meter

--[[
	Bar:AddMeter({
		Label = "Progress",
		Value = 0, Max = 100,
		Color = "Success",                      -- theme key, kind, Color3 or "auto"
		Format = "{cur} / {max} · {pct}%",      -- tokens: {cur} {max} {pct}
		Height = 6,
	})
]]
function Bar:AddMeter(opts)
	opts = Opts(opts)
	local M = setmetatable({
		_label = tostring(opts.Label or opts.Name or "Progress"),
		_cur = tonumber(opts.Value) or 0,
		_max = tonumber(opts.Max) or 100,
		_color = opts.Color or "Success",
		_format = opts.Format or "{cur} / {max} · {pct}%",
	}, Meter)
	local frame = Box(nil, { Name = "Meter", AutomaticSize = Enum.AutomaticSize.Y })
	List(frame, 8)
	local row = Box(frame, { Size = NewUDim2(1, 0, 0, 18), LayoutOrder = 1 })
	M._labelLbl = Text(row, { Size = NewUDim2(0.5, 0, 1, 0), FontFace = Fonts().SemiBold, TextSize = 13 }, "Text")
	M._valueLbl = Text(row, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.5, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right }, "Muted")
	M._bar = NewBar(frame, tonumber(opts.Height) or 6, "Track", 2)
	frame.Parent = self.Body
	return self:_Add(M, frame)
end

function Meter:_Render()
	local max = self._max or 0
	local ratio = max > 0 and MathClamp(self._cur / max, 0, 1) or 0
	local pct = MathFloor(ratio * 100 + 0.5)
	self._labelLbl.Text = self._label
	self._valueLbl.Text = self._text or Fmt.Fill(self._format, { cur = Fmt.Number(self._cur), max = Fmt.Number(max), pct = pct })
	SetBar(self._bar, ratio, ResolveBarColor(self._color, ratio))
end

function Meter:Set(cur, max)
	self._cur = tonumber(cur) or 0
	if max ~= nil then self._max = tonumber(max) or self._max end
	return Mark(self)
end
function Meter:SetLabel(text) self._label = tostring(text or "") return Mark(self) end
function Meter:SetColor(color) self._color = color return Mark(self) end
-- Override the right-hand text; pass nil to go back to Format.
function Meter:SetText(text) self._text = text ~= nil and tostring(text) or nil return Mark(self) end
function Meter:Get() return self._cur, self._max end

----------------------------------------------------------------------------------------------------
-- Component: Log  (last N events, newest at the bottom, older lines fade)
----------------------------------------------------------------------------------------------------

local Log = {}
Log.__index = Log

--[[
	Bar:AddLog({
		Lines = 3,
		Placeholder = "",        -- shown when empty
		Collapse = true,         -- repeated line -> "Parried Forest Stag ×3"
		Time = false,            -- prefix lines with the run clock
	})
]]
function Bar:AddLog(opts)
	opts = Opts(opts)
	local lines = MathClamp(tonumber(opts.Lines) or 3, 1, 12)
	local L = setmetatable({
		_max = lines,
		_entries = {},
		_placeholder = tostring(opts.Placeholder or ""),
		_collapse = opts.Collapse ~= false,
		_time = opts.Time == true,
		_born = Now(),
		_labels = {},
	}, Log)
	local frame = Box(nil, { Name = "Log", Size = NewUDim2(1, 0, 0, lines * 20) })
	List(frame, 0, false, { VerticalAlignment = Enum.VerticalAlignment.Bottom })
	for i = 1, lines do
		L._labels[i] = Text(frame, { Size = NewUDim2(1, 0, 0, 20), LayoutOrder = i, TextSize = 12 })
	end
	frame.Parent = self.Body
	return self:_Add(L, frame)
end

function Log:_Render()
	local entries = self._entries
	local n = #entries
	local labels = self._labels
	for i = 1, self._max do
		local lbl = labels[i]
		-- bottom-aligned: label i shows entry (n - max + i)
		local e = entries[n - self._max + i]
		if e then
			local age = n - (n - self._max + i) -- 0 = newest
			local text = e.Text
			if e.Count > 1 then text = text .. "  ×" .. e.Count end
			if e.Stamp then text = e.Stamp .. "  " .. text end
			lbl.Text = text
			lbl.TextColor3 = ColorOf(e.Kind)
			lbl.TextTransparency = age == 0 and 0 or (age == 1 and 0.3 or 0.5)
		elseif i == self._max and n == 0 and self._placeholder ~= "" then
			lbl.Text = self._placeholder
			lbl.TextColor3 = ColorOf("SubText")
			lbl.TextTransparency = 0
		else
			lbl.Text = ""
		end
	end
end

-- kind: info (grey) | good/success | bad/error | warn | accent | <theme key> | Color3
function Log:Push(text, kind)
	text = tostring(text or "")
	kind = kind or "Muted"
	if kind == "info" then kind = "Muted" end
	local last = self._entries[#self._entries]
	if self._collapse and last and last.Text == text and last.Kind == kind then
		last.Count = last.Count + 1
	else
		local stamp
		if self._time then stamp = Fmt.Clock(Now() - self._born) end
		Insert(self._entries, { Text = text, Kind = kind, Count = 1, Stamp = stamp })
		while #self._entries > self._max do Remove(self._entries, 1) end
	end
	return Mark(self)
end
Log.Add = Log.Push

function Log:Clear()
	self._entries = {}
	self._born = Now()
	return Mark(self)
end
Log.Reset = Log.Clear

----------------------------------------------------------------------------------------------------
-- Component: Stats  ("This Run" grid + run timer + per-hour rates)
----------------------------------------------------------------------------------------------------

local Stats = {}
Stats.__index = Stats
local Stat = {}
Stat.__index = Stat

--[[
	Bar:AddStats({
		Title = "This Run",      -- false to hide the title (timer still shows if enabled)
		Timer = true,            -- run clock on the right of the title
		AutoStart = true,        -- start the clock immediately
		Columns = 2,
		Gap = 20,
	})
]]
function Bar:AddStats(opts)
	opts = Opts(opts)
	local cols = MathClamp(tonumber(opts.Columns) or 2, 1, 4)
	local gap = tonumber(opts.Gap) or 20
	local S = setmetatable({
		_title = opts.Title == false and "" or tostring(opts.Title or "This Run"),
		_timer = opts.Timer ~= false,
		_stats = {},
		_list = {},
		_accum = 0,
		_started = nil,
		_lastSecond = -1,
	}, Stats)
	local frame = Box(nil, { Name = "Stats", AutomaticSize = Enum.AutomaticSize.Y })
	List(frame, 10)
	local head = Box(frame, { Size = NewUDim2(1, 0, 0, 18), LayoutOrder = 1, Visible = S._title ~= "" or S._timer })
	S._titleLbl = Text(head, { Size = NewUDim2(0.65, 0, 1, 0), FontFace = Fonts().SemiBold, TextSize = 13, Text = S._title }, "Text")
	S._timerLbl = Text(head, {
		AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.35, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().Mono, TextSize = 13, Visible = S._timer,
	}, "Muted")
	local grid = Box(frame, { Name = "Grid", AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	New("UIGridLayout", {
		CellSize = NewUDim2(1 / cols, -gap * (cols - 1) / cols - 1, 0, 20), -- 1px slack: UIScale rounding must not wrap the last column
		CellPadding = FromOffset(gap, 6),
		FillDirectionMaxCells = cols,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	S._grid = grid
	frame.Parent = self.Body
	self:_Add(S, frame)
	if opts.AutoStart ~= false then S:Start() end
	return S
end

function Stats:GetElapsed()
	if self._started then return self._accum + (Now() - self._started) end
	return self._accum
end

function Stats:Start()
	if not self._started then self._started = Now() end
	return Mark(self)
end
Stats.Resume = Stats.Start

function Stats:Pause()
	if self._started then
		self._accum = self._accum + (Now() - self._started)
		self._started = nil
	end
	return Mark(self)
end

function Stats:IsRunning() return self._started ~= nil end

-- Reset values to their defaults and restart the clock (keepTimer = true to leave the clock alone).
function Stats:Reset(keepTimer)
	for _, s in ipairs(self._list) do
		if not s._rate then s.Value = s.Default end
		s._dirty = true
	end
	if not keepTimer then
		local running = self._started ~= nil
		self._accum = 0
		self._started = running and Now() or nil
	end
	self._lastSecond = -1
	return Mark(self)
end

function Stats:_NewCell(name, opts)
	local s = setmetatable({
		Name = name,
		Parent = self,
		Format = opts.Format,
		Prefix = opts.Prefix,
		Suffix = opts.Suffix,
		_color = opts.Color or "Text",
		_dirty = true,
	}, Stat)
	local cell = Box(self._grid, { Size = FromScale(1, 1), LayoutOrder = #self._list + 1 })
	s._nameLbl = Text(cell, { Size = NewUDim2(0.6, 0, 1, 0), Text = tostring(opts.Label or name) }, "Muted")
	s._valueLbl = Text(cell, {
		AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.4, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().SemiBold, TextSize = 13,
	})
	s._valueLbl.TextTruncate = Enum.TextTruncate.None
	s._valueLbl.AutomaticSize = Enum.AutomaticSize.X
	s._valueLbl.Size = NewUDim2(0, 0, 1, 0)
	self._stats[name] = s
	Insert(self._list, s)
	Mark(self)
	return s
end

--[[
	Stats:Add(name, default, {
		Format = "number",   -- number | compact | time | clock | percent | raw | function(v) -> string
		Prefix = "", Suffix = "",
		Color = "Text",
		Label = name,        -- display text if different from the lookup name
		Flash = true,        -- tint the value briefly when it goes up
	})
	Values can be numbers or strings ("Special Grade").
]]
function Stats:Add(name, default, opts)
	opts = Opts(opts)
	name = tostring(name)
	if self._stats[name] then return self._stats[name] end
	local s = self:_NewCell(name, opts)
	s.Default = default == nil and 0 or default
	s.Value = s.Default
	s._flash = opts.Flash ~= false
	return s
end

--[[
	Stats:AddRate(name, source, {
		Per = 3600,         -- 3600 = per hour, 60 = per minute
		Warmup = 10,        -- seconds before showing a rate (avoids silly early numbers)
		Format = "number",
	})
	source = a Stat object or the name of one in this block.
]]
function Stats:AddRate(name, source, opts)
	opts = Opts(opts)
	name = tostring(name)
	local s = self:_NewCell(name, opts)
	s._rate = {
		Source = source,
		Per = tonumber(opts.Per) or 3600,
		Warmup = tonumber(opts.Warmup) or 10,
	}
	s.Default = 0
	s.Value = 0
	s._flash = false
	return s
end

function Stats:Get(name) return self._stats[tostring(name)] end

function Stats:Set(name, value)
	local s = self._stats[tostring(name)]
	if s then s:Set(value) end
	return self
end

function Stats:Increment(name, amount)
	local s = self._stats[tostring(name)]
	if s then s:Increment(amount) end
	return self
end

function Stats:SetTitle(text)
	self._title = tostring(text or "")
	return Mark(self)
end

function Stats:_UpdateRates(elapsed)
	for _, s in ipairs(self._list) do
		local r = s._rate
		if r then
			local src = type(r.Source) == "table" and r.Source or self._stats[tostring(r.Source)]
			local v = src and tonumber(src.Value) or 0
			local value = 0
			if elapsed >= r.Warmup and elapsed > 0 then
				value = MathFloor(v / elapsed * r.Per + 0.5)
			end
			if value ~= s.Value then
				s.Value = value
				s._dirty = true
			end
		end
	end
end

function Stats:_Render()
	self._titleLbl.Text = self._title
	local elapsed = self:GetElapsed()
	self._timerLbl.Text = Fmt.Clock(elapsed)
	self:_UpdateRates(elapsed)
	for _, s in ipairs(self._list) do
		s._dirty = true
		s:_Render()
	end
end

function Stats:_Tick()
	local elapsed = self:GetElapsed()
	local second = MathFloor(elapsed)
	if second ~= self._lastSecond then
		self._lastSecond = second
		self._timerLbl.Text = Fmt.Clock(elapsed)
		self:_UpdateRates(elapsed)
	end
	for _, s in ipairs(self._list) do
		if s._dirty then s:_Render() end
	end
end

function Stat:_Render()
	self._dirty = false
	local lbl = self._valueLbl
	local text = ApplyFormat(self.Value, self.Format, self.Prefix, self.Suffix)
	local base = ColorOf(self._color)
	local num = tonumber(self.Value)
	if self._flash and num and self._shown and num > self._shown and lbl.Text ~= text then
		lbl.TextColor3 = ColorOf("Accent")
		Tween(lbl, TweenFlash, { TextColor3 = base })
	elseif not self._flashing then
		lbl.TextColor3 = base
	end
	self._shown = num
	lbl.Text = text
end

function Stat:Set(v)
	if v == self.Value then return self end
	self.Value = v
	self._dirty = true
	return self
end

function Stat:Increment(n)
	self.Value = (tonumber(self.Value) or 0) + (tonumber(n) or 1)
	self._dirty = true
	return self
end
Stat.Add = Stat.Increment

function Stat:Get() return self.Value end
function Stat:SetColor(color) self._color = color self._dirty = true return self end
function Stat:SetLabel(text) self._nameLbl.Text = tostring(text or "") return self end

----------------------------------------------------------------------------------------------------
-- Component: Row  (single key / value line: "Yen        373,268, level 60")
----------------------------------------------------------------------------------------------------

local Row = {}
Row.__index = Row

function Bar:AddRow(key, value, opts)
	opts = Opts(opts)
	local R = setmetatable({ _key = tostring(key or ""), _value = value, _color = opts.Color or "Text", _format = opts.Format }, Row)
	local frame = Box(nil, { Name = "Row", Size = NewUDim2(1, 0, 0, 18) })
	R._keyLbl = Text(frame, { Size = NewUDim2(0.45, 0, 1, 0) }, "Muted")
	R._valueLbl = Text(frame, {
		AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.55, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().SemiBold,
	})
	frame.Parent = self.Body
	return self:_Add(R, frame)
end

function Row:_Render()
	self._keyLbl.Text = self._key
	self._valueLbl.Text = ApplyFormat(self._value, self._format)
	self._valueLbl.TextColor3 = ColorOf(self._color)
end

function Row:Set(value, color)
	self._value = value
	if color ~= nil then self._color = color end
	return Mark(self)
end
function Row:SetKey(key) self._key = tostring(key or "") return Mark(self) end
function Row:SetColor(color) self._color = color return Mark(self) end

----------------------------------------------------------------------------------------------------
-- Component: Text / Divider / Chips
----------------------------------------------------------------------------------------------------

local TextComp = {}
TextComp.__index = TextComp

function Bar:AddText(text, opts)
	opts = Opts(opts)
	local C = setmetatable({ _text = tostring(text or ""), _color = opts.Color or "Muted" }, TextComp)
	local lbl = Text(nil, {
		Name = "Text", Size = NewUDim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
		TextXAlignment = opts.Center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
		TextSize = tonumber(opts.Size) or 12,
	})
	C._lbl = lbl
	lbl.Parent = self.Body
	return self:_Add(C, lbl)
end

function TextComp:_Render()
	self._lbl.Text = self._text
	self._lbl.TextColor3 = ColorOf(self._color)
end
function TextComp:Set(text, color)
	self._text = tostring(text or "")
	if color ~= nil then self._color = color end
	return Mark(self)
end

local DividerComp = { _Render = function() end }
DividerComp.__index = DividerComp

function Bar:AddDivider()
	local d = setmetatable({}, DividerComp)
	local f = Box(nil, { Name = "Divider", Size = NewUDim2(1, 0, 0, 1), BackgroundTransparency = 0 }, { BackgroundColor3 = "Divider" })
	f.Parent = self.Body
	return self:_Add(d, f)
end

local Chips = {}
Chips.__index = Chips

local function NewChip(parent, order)
	local chip = Box(parent, {
		Size = NewUDim2(0, 0, 0, 22), AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0, LayoutOrder = order or 0,
	}, { BackgroundColor3 = "TabBackground" })
	Corner(chip, 6)
	Stroke(chip, "Divider")
	Padding(chip, 0, 8, 0, 8)
	local lbl = Text(chip, {
		Size = NewUDim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
		FontFace = Fonts().SemiBold, TextSize = 11, TextTruncate = Enum.TextTruncate.None,
	})
	return chip, lbl
end

local function WrapList(parent, gap)
	local layout = List(parent, gap or 6, true)
	pcall(function() layout.Wraps = true end)
	return layout
end

function Bar:AddChips()
	local C = setmetatable({ _items = {}, _order = 0 }, Chips)
	local frame = Box(nil, { Name = "Chips", AutomaticSize = Enum.AutomaticSize.Y })
	WrapList(frame, 6)
	C._holder = frame
	frame.Parent = self.Body
	return self:_Add(C, frame)
end

function Chips:_Render()
	for _, item in next, self._items do
		item.Label.Text = item.Text
		item.Label.TextColor3 = ColorOf(item.Kind)
	end
end

-- Create or update a chip by id.
function Chips:Set(id, text, kind)
	id = tostring(id)
	local item = self._items[id]
	if not item then
		self._order = self._order + 1
		local chip, lbl = NewChip(self._holder, self._order)
		item = { Frame = chip, Label = lbl }
		self._items[id] = item
	end
	item.Text = tostring(text == nil and id or text)
	item.Kind = kind or item.Kind or "Muted"
	return Mark(self)
end

function Chips:Remove(id)
	local item = self._items[tostring(id)]
	if item then item.Frame:Destroy() self._items[tostring(id)] = nil end
	return self
end

function Chips:Clear()
	for id in next, self._items do self:Remove(id) end
	return self
end

----------------------------------------------------------------------------------------------------
-- Event cards  (big "Mission complete" / "Promoted" / "You died" style toasts)
----------------------------------------------------------------------------------------------------

local EventSegmentColors = { "Muted", "Accent", "Warning", "Error", "Success" }

local function Caps(s) return string.upper(tostring(s or "")) end

local function EventRows(parent, rows, order)
	local holder = Box(parent, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
	List(holder, 4)
	for i, r in ipairs(rows) do
		local kind = r[3] or r.Kind
		local line = Box(holder, { Size = NewUDim2(1, 0, 0, 18), LayoutOrder = i })
		local l = Text(line, { Size = NewUDim2(0.4, 0, 1, 0), Text = tostring(r[1] or r.Key or "") })
		l.TextColor3 = kind and ColorOf(kind) or ColorOf("Muted")
		local v = Text(line, {
			AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = NewUDim2(0.6, 0, 1, 0),
			TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().SemiBold, Text = tostring(r[2] or r.Value or ""),
		})
		v.TextColor3 = kind and ColorOf(kind) or ColorOf("Text")
	end
end

local function EventTiles(parent, tiles, cols, order)
	cols = MathClamp(cols or MathMin(#tiles, 4), 1, 6)
	local grid = Box(parent, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
	New("UIGridLayout", {
		CellSize = NewUDim2(1 / cols, -6 * (cols - 1) / cols - 1, 0, 44), -- 1px slack: UIScale rounding must not wrap the last column
		CellPadding = FromOffset(6, 6),
		FillDirectionMaxCells = cols,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	for i, t in ipairs(tiles) do
		local kind = t[3] or t.Kind
		local tile = Box(grid, { BackgroundTransparency = 0, LayoutOrder = i }, { BackgroundColor3 = "TabBackground" })
		Corner(tile, 6)
		Stroke(tile, "Divider")
		Padding(tile, 6, 8, 6, 8)
		Text(tile, { Size = NewUDim2(1, 0, 0, 12), Text = Caps(t[1] or t.Label), TextSize = 10 }, "Muted")
		local v = Text(tile, { Position = NewUDim2(0, 0, 0, 14), Size = NewUDim2(1, 0, 0, 18), Text = tostring(t[2] or t.Value or ""), FontFace = Fonts().SemiBold, TextSize = 14 })
		v.TextColor3 = kind and ColorOf(kind) or ColorOf("Text")
	end
end

local function EventDrops(parent, drops, order)
	local holder = Box(parent, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
	WrapList(holder, 8)
	for i, d in ipairs(drops) do
		local cell = Box(holder, { Size = NewUDim2(0, 46, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i })
		List(cell, 3, false, { HorizontalAlignment = Enum.HorizontalAlignment.Center })
		local box = Box(cell, { Size = FromOffset(42, 42), BackgroundTransparency = 0, LayoutOrder = 1 }, { BackgroundColor3 = "TabBackground" })
		Corner(box, 6)
		Stroke(box, d.Kind or "Divider")
		New("ImageLabel", {
			AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(30, 30),
			BackgroundTransparency = 1, Image = ToImage(d.Image) or "", ScaleType = Enum.ScaleType.Fit, Parent = box,
		})
		if d.Count and tonumber(d.Count) and tonumber(d.Count) > 1 then
			Text(box, {
				AnchorPoint = NewVector2(1, 1), Position = NewUDim2(1, -3, 1, -1), Size = FromOffset(36, 12),
				TextXAlignment = Enum.TextXAlignment.Right, FontFace = Fonts().SemiBold, TextSize = 10,
				Text = "×" .. tostring(d.Count), ZIndex = 2,
			}, "Text")
		end
		if d.Name then
			Text(cell, { Size = NewUDim2(1, 6, 0, 12), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 9, Text = tostring(d.Name), LayoutOrder = 2 }, "Muted")
		end
	end
end

local function EventSteps(parent, steps, kind, order)
	local items = steps.Items or steps
	local n = #items
	if n == 0 then return end
	local current = MathClamp(tonumber(steps.Current) or 1, 1, n)
	local captions = steps.Captions
	local holder = Box(parent, { Size = NewUDim2(1, 0, 0, captions and 44 or 28), LayoutOrder = order })
	local lineY = 13
	Box(holder, { Position = NewUDim2(0.5 / n, 0, 0, lineY), Size = NewUDim2(1 - 1 / n, 0, 0, 1), BackgroundTransparency = 0 }, { BackgroundColor3 = "Divider" })
	if current > 1 then
		local done = Box(holder, { Position = NewUDim2(0.5 / n, 0, 0, lineY), Size = NewUDim2((current - 1) / n, 0, 0, 1), BackgroundTransparency = 0 })
		done.BackgroundColor3 = ColorOf(kind)
	end
	for i, label in ipairs(items) do
		local col = Box(holder, { Position = NewUDim2((i - 1) / n, 0, 0, 0), Size = NewUDim2(1 / n, 0, 1, 0) })
		local b = Box(col, { AnchorPoint = NewVector2(0.5, 0), Position = NewUDim2(0.5, 0, 0, 0), Size = FromOffset(34, 26), BackgroundTransparency = 0, ZIndex = 2 }, { BackgroundColor3 = "TabBackground" })
		Corner(b, 5)
		local st = New("UIStroke", { Thickness = i == current and 1.5 or 1, Parent = b })
		st.Color = i == current and ColorOf(kind) or ColorOf("Divider")
		local t = Text(b, { Size = FromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Fonts().SemiBold, Text = tostring(label), ZIndex = 3 })
		t.TextColor3 = i == current and ColorOf(kind) or (i < current and ColorOf("Text") or ColorOf("SubText"))
		if captions and captions[i] then
			local c = Text(col, { Position = NewUDim2(0, 0, 0, 30), Size = NewUDim2(1, 0, 0, 12), TextXAlignment = Enum.TextXAlignment.Center, TextSize = 9, Text = tostring(captions[i]) })
			c.TextColor3 = i == current and ColorOf(kind) or ColorOf("Muted")
		end
	end
end

local function EventOdds(parent, odds, order)
	local segs = odds.Segments or odds
	local total = 0
	for _, s in ipairs(segs) do total = total + (tonumber(s.Weight or s[2]) or 0) end
	if total <= 0 then return end
	local holder = Box(parent, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = order })
	List(holder, 6)
	local wrap = Box(holder, { Size = NewUDim2(1, 0, 0, 14), LayoutOrder = 1 })
	local track = Box(wrap, { AnchorPoint = NewVector2(0, 0.5), Position = NewUDim2(0, 0, 0.5, 0), Size = NewUDim2(1, 0, 0, 6), BackgroundTransparency = 0, ClipsDescendants = true }, { BackgroundColor3 = "Track" })
	Corner(track, 99)
	local legend = Box(holder, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 })
	WrapList(legend, 12)
	local x = 0
	for i, s in ipairs(segs) do
		local w = (tonumber(s.Weight or s[2]) or 0) / total
		local color = ColorOf(s.Color or s[3] or EventSegmentColors[(i - 1) % #EventSegmentColors + 1])
		local seg = Box(track, { Position = NewUDim2(x, 0, 0, 0), Size = NewUDim2(w, i < #segs and -2 or 0, 1, 0), BackgroundTransparency = 0 })
		seg.BackgroundColor3 = color
		x = x + w
		local l = Text(legend, {
			Size = NewUDim2(0, 0, 0, 12), AutomaticSize = Enum.AutomaticSize.X, TextSize = 10, LayoutOrder = i,
			TextTruncate = Enum.TextTruncate.None,
			Text = Caps(s.Name or s[1]) .. "  " .. Fmt.Percent(w * 100),
		})
		l.TextColor3 = color
	end
	if odds.Marker then
		Box(wrap, { AnchorPoint = NewVector2(0.5, 0.5), Position = NewUDim2(MathClamp(tonumber(odds.Marker) or 0, 0, 1), 0, 0.5, 0), Size = FromOffset(2, 14), BackgroundTransparency = 0, ZIndex = 3 }, { BackgroundColor3 = "Text" })
	end
end

local function EventLives(parent, lives, order)
	local max = tonumber(lives.Max) or 3
	local cur = tonumber(lives.Current) or max
	local holder = Box(parent, { Size = NewUDim2(1, 0, 0, 14), LayoutOrder = order })
	List(holder, 6, true, { VerticalAlignment = Enum.VerticalAlignment.Center })
	Text(holder, { Size = NewUDim2(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextSize = 10, Text = Caps(lives.Label or "Lives"), TextTruncate = Enum.TextTruncate.None, LayoutOrder = 0 }, "Muted")
	for i = 1, max do
		local d = Box(holder, { Size = FromOffset(10, 10), BackgroundTransparency = 0, LayoutOrder = i })
		Corner(d, 99)
		d.BackgroundColor3 = i <= cur and ColorOf(lives.Kind or "Error") or ColorOf("Track")
	end
end

--[[
	StatusBar:Event({
		Kind = "success",           -- colour of kicker / badge / glow / steps
		Kicker = "Gymnasium",       -- small uppercase line above the title
		Title = "Mission complete",
		Subtitle = "5 curses exorcised",
		Icon = nil,                 -- asset id, square on the left of the title
		Badge = "A",                -- big letter/number on the right
		BadgeCaption = "Grade x1.3",
		Rows = { {"Curses exorcised x4", "+600"}, {"Civilian hurt", "-120", "error"} },
		Tiles = { {"Score", "1,510"}, {"EXP", "1,240"} },  TileColumns = 4,
		Drops = { {Image = 123, Count = 12, Name = "Volcano heart"} },
		Steps = { Items = {"4","3","2","S1","1","SP"}, Current = 4, Captions = {...} },
		Odds = { Segments = { {Name="Common", Weight=50}, {Name="Rare", Weight=35, Color="Accent"} }, Marker = 0.62 },
		Lives = { Max = 3, Current = 2 },
		Chips = { "Bonus +214 EXP", {"Session 1h 12m", "accent"} },
		Note = "Auto Boss · mist gate",
		Duration = 6,               -- seconds; 0 = stays until clicked
	})
	Returns { Close = function, Frame = Frame }
]]
function StatusBar:Event(opts)
	opts = Opts(opts)
	EnsureGui()
	local host = self._EventHost
	local kind = opts.Kind or "accent"
	local accent = ColorOf(kind)
	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or NewVector2(1920, 1080)
	host.Size = NewUDim2(0, MathMin(self.EventWidth, vp.X - 40), 1, -84)

	self._EventCounter = (self._EventCounter or 0) + 1
	-- plain Frame, not CanvasGroup: a CanvasGroup rasterises its text and looks blurry at low graphics quality
	local card = New("Frame", {
		Name = "Event", Size = NewUDim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BorderSizePixel = 0, Active = true, LayoutOrder = -self._EventCounter,
	}, { BackgroundColor3 = "SubBackground" })
	Corner(card, 8)
	Stroke(card, "Divider")
	local scale = New("UIScale", { Scale = 0.85, Parent = card })

	local glow = Box(card, { Size = NewUDim2(1, 0, 0, 70), BackgroundTransparency = 0 })
	glow.BackgroundColor3 = accent
	Corner(glow, 8)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.85, 1), Parent = glow })

	local content = Box(card, { AutomaticSize = Enum.AutomaticSize.Y })
	Padding(content, 16, 16, 18, 16)
	List(content, 12)

	-- head: [icon] kicker/title/subtitle [badge]
	local head = Box(content, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
	local left, right = 0, 0
	if opts.Icon then
		local ib = Box(head, { Size = FromOffset(48, 48), BackgroundTransparency = 0 }, { BackgroundColor3 = "TabBackground" })
		Corner(ib, 8)
		local s = New("UIStroke", { Parent = ib }); s.Color = accent
		New("ImageLabel", { AnchorPoint = NewVector2(0.5, 0.5), Position = FromScale(0.5, 0.5), Size = FromOffset(36, 36), BackgroundTransparency = 1, Image = ToImage(opts.Icon) or "", ScaleType = Enum.ScaleType.Fit, Parent = ib })
		left = 60
	end
	if opts.Badge then
		local bb = Box(head, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 0), Size = FromOffset(52, 52), BackgroundTransparency = 0 }, { BackgroundColor3 = "TabBackground" })
		Corner(bb, 8)
		local s = New("UIStroke", { Thickness = 1.5, Parent = bb }); s.Color = accent
		local t = Text(bb, { Size = FromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, FontFace = Fonts().SemiBold, TextSize = 26, Text = tostring(opts.Badge) })
		t.TextColor3 = accent
		if opts.BadgeCaption then
			Text(head, { AnchorPoint = NewVector2(1, 0), Position = NewUDim2(1, 0, 0, 56), Size = FromOffset(80, 12), TextXAlignment = Enum.TextXAlignment.Right, TextSize = 9, Text = Caps(opts.BadgeCaption) }, "Muted")
		end
		right = 64
	end
	local col = Box(head, { Position = NewUDim2(0, left, 0, 0), Size = NewUDim2(1, -(left + right), 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
	List(col, 2)
	if opts.Kicker then
		local k = Text(col, { Size = NewUDim2(1, 0, 0, 14), FontFace = Fonts().SemiBold, TextSize = 11, Text = Caps(opts.Kicker), LayoutOrder = 1 })
		k.TextColor3 = accent
	end
	Text(col, {
		Size = NewUDim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
		FontFace = Fonts().SemiBold, TextSize = 22, Text = tostring(opts.Title or ""), LayoutOrder = 2,
	}, "Text")
	if opts.Subtitle then
		Text(col, {
			Size = NewUDim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
			Text = tostring(opts.Subtitle), LayoutOrder = 3,
		}, "Muted")
	end

	local order = 1
	local function nextOrder() order = order + 1 return order end
	if type(opts.Steps) == "table" then EventSteps(content, opts.Steps, kind, nextOrder()) end
	if type(opts.Odds) == "table" then EventOdds(content, opts.Odds, nextOrder()) end
	if type(opts.Rows) == "table" and #opts.Rows > 0 then EventRows(content, opts.Rows, nextOrder()) end
	if type(opts.Tiles) == "table" and #opts.Tiles > 0 then EventTiles(content, opts.Tiles, tonumber(opts.TileColumns), nextOrder()) end
	if type(opts.Drops) == "table" and #opts.Drops > 0 then EventDrops(content, opts.Drops, nextOrder()) end
	if type(opts.Lives) == "table" then EventLives(content, opts.Lives, nextOrder()) end
	if type(opts.Chips) == "table" and #opts.Chips > 0 then
		local holder = Box(content, { AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder() })
		WrapList(holder, 6)
		for i, c in ipairs(opts.Chips) do
			local text, ck = c, "Muted"
			if type(c) == "table" then text, ck = c[1] or c.Text, c[2] or c.Kind or "Muted" end
			local _, lbl = NewChip(holder, i)
			lbl.Text = Caps(text)
			lbl.TextColor3 = ColorOf(ck)
		end
	end
	if opts.Note then
		Text(content, {
			Size = NewUDim2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None,
			TextXAlignment = Enum.TextXAlignment.Center, TextSize = 11, Text = tostring(opts.Note), LayoutOrder = nextOrder(),
		}, "Muted")
	end

	local duration = tonumber(opts.Duration) or 6
	local timerBar
	if duration > 0 then
		timerBar = Box(card, { AnchorPoint = NewVector2(0, 1), Position = NewUDim2(0, 8, 1, 0), Size = NewUDim2(1, -16, 0, 2), BackgroundTransparency = 0.2, ZIndex = 5 })
		timerBar.BackgroundColor3 = accent
	end

	card.Parent = host
	local entry = { Frame = card }
	Insert(self._Events, entry)

	local closed = false
	local function close()
		if closed then return end
		closed = true
		for i, e in ipairs(StatusBar._Events) do
			if e == entry then Remove(StatusBar._Events, i) break end
		end
		if card.Parent then
			Tween(scale, TweenFast, { Scale = 0 })
			task.delay(0.27, function() pcall(function() card:Destroy() end) end)
		end
	end
	entry.Close = close

	Tween(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
	if timerBar then
		Tween(timerBar, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = NewUDim2(0, 0, 0, 2) })
		task.delay(duration, close)
	end
	card.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then close() end
	end)

	while #self._Events > MathMax(1, self.MaxEvents) do
		self._Events[1].Close()
	end
	return { Close = close, Frame = card }
end

function Bar:Event(opts)
	return StatusBar:Event(opts)
end

-- Move the event stack (default: top centre).
function StatusBar:SetEventPosition(position, anchor)
	EnsureGui()
	self._EventHost.Position = position or NewUDim2(0.5, 0, 0, 60)
	self._EventHost.AnchorPoint = anchor or NewVector2(0.5, 0)
	return self
end

function StatusBar:ClearEvents()
	for i = #self._Events, 1, -1 do
		local e = self._Events[i]
		if e and e.Close then e.Close() end
	end
	return self
end

----------------------------------------------------------------------------------------------------
-- Teardown / re-execution guard
----------------------------------------------------------------------------------------------------

function StatusBar:DestroyAll()
	for i = #self.Bars, 1, -1 do
		pcall(self.Bars[i].Destroy, self.Bars[i])
	end
	self._Events = {}
	self._Spinners = {}
	self._Themed = {}
	if self._Heartbeat then pcall(function() self._Heartbeat:Disconnect() end) self._Heartbeat = nil end
	if self._Gui then pcall(function() self._Gui:Destroy() end) self._Gui = nil end
	self._EventHost = nil
	self._Bridged = nil
end

local previous = rawget(genv, "__NeptuneStatusBar")
if type(previous) == "table" and type(previous.DestroyAll) == "function" then
	pcall(previous.DestroyAll, previous)
end
genv.__NeptuneStatusBar = StatusBar

return StatusBar
