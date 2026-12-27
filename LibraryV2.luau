-- Neptune UI. Standalone library; no addons or local library files required.
return (function()
    local Environment = (getgenv and getgenv()) or _G
    local Previous = Environment.NeptuneUI
    if type(Previous) == "table" and type(Previous.destroy) == "function" then
        Previous.destroy()
    end

    local flag, n, n2
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    local Settings = {
        title = "Neptune Hub",
        subtitle = "UI LIBRARY",
        version = "v1.0",
        guiName = "NeptuneUI",
        accent = "Cyan",
        menuKeybind = "RightShift",
        logoUrl = "https://raw.githubusercontent.com/rayanne28/dnr/main/NeptuneHubV2Logo-NoBG.png",
    }
    local Config = { Keybinds = {} }
    local UnloadCallbacks = {}

    local function SetIdentity()
        pcall(function()
            if setthreadidentity then
                setthreadidentity(8)
            end
        end)
    end

    local Connections = {}

    local function TrackConnection(v)
        Connections[#Connections + 1] = v
    end

    local function SaveCallback() end

    local accents = {
        White = { Color3.fromRGB(255, 255, 255), (Color3.fromRGB(226, 226, 236)) },
        Red = { Color3.fromRGB(238, 84, 84), (Color3.fromRGB(212, 66, 66)) },
        Blue = { Color3.fromRGB(88, 164, 255), (Color3.fromRGB(66, 138, 230)) },
        Purple = { Color3.fromRGB(172, 108, 255), (Color3.fromRGB(146, 86, 228)) },
        Gold = { Color3.fromRGB(255, 202, 72), (Color3.fromRGB(228, 176, 50)) },
        Cyan = { Color3.fromRGB(52, 196, 226), (Color3.fromRGB(40, 172, 202)) },
        BloxFruits = { Color3.fromRGB(0, 225, 255), (Color3.fromRGB(0, 185, 220)) },
        Haki = { Color3.fromRGB(255, 65, 95), (Color3.fromRGB(225, 45, 75)) },
    }

    local white = accents[Settings.accent] or accents.White
    local white2 = accents[Settings.accent] or accents.White
    local flag2
    local theme = {
        -- One blue-black ramp matching the window's navy fade; each step is a
        -- small, even jump so surfaces blend instead of contrasting hard.
        bg = Color3.fromRGB(8, 10, 15),
        rail = Color3.fromRGB(10, 12, 18),
        card = Color3.fromRGB(13, 16, 23),
        lift = Color3.fromRGB(18, 22, 31),
        fill = Color3.fromRGB(25, 30, 41),
        line = Color3.fromRGB(30, 36, 48),
        text = Color3.fromRGB(230, 234, 242),
        dim = Color3.fromRGB(138, 146, 162),
        mute = Color3.fromRGB(88, 96, 112),
        accent = white[1],
        accentHover = white2[2],
        ink = Color3.fromRGB(6, 6, 8),
        good = Color3.fromRGB(125, 226, 150),
        bad = Color3.fromRGB(238, 112, 112),
        -- Softer cyan: used only for active states (checked, filled, selected).
        glow = Color3.fromRGB(52, 196, 226),
        glowSoft = Color3.fromRGB(96, 212, 236),
    }

    local fonts = {
        title = Enum.Font.BuilderSansBold,
        mid = Enum.Font.BuilderSansMedium,
        body = Enum.Font.BuilderSans,
        mono = Enum.Font.RobotoMono,
    }

    local tenabled = UserInputService.TouchEnabled

    if tenabled then
        local flag3 = not UserInputService.KeyboardEnabled

        if flag3 then
            flag, n, n2 = flag3, 44, 54
        else
            flag2 = flag3
            flag, n, n2 = flag2, 36, 46
        end
    else
        flag2 = tenabled
        flag, n, n2 = flag2, 36, 46
    end

    local Library = { themed = {}, controls = {} }

    local BindLockTarget
    local function Register(flag, control, options)
        control.Flag = flag
        control.Save = not options or options.Save ~= false
        Library.controls[flag] = control
        if control.Row then
            BindLockTarget(control, control.Row)
            if options and options.Locked then
                Library.lock(control, options.LockMessage)
            end
        end
        return control
    end

    function Library.themedBy(fn3)
        Library.themed[#Library.themed + 1] = fn3
        return fn3
    end

    function Library.refresh()
        SetIdentity()

        for _, v in ipairs(Library.themed) do
            pcall(v)
        end
    end

    function Library.setAccent(v)
        Settings.accent = if accents[v] then v else "White"
        Config.__NeptuneSettings_Accent = Settings.accent
        local white3 = accents[v] or accents.White
        local accent = white3[1]
        local ahover = white3[2]
        theme.accent = accent
        theme.accentHover = ahover
        Library.refresh()
    end

    function Library.new(v, t5, t6)
        local parent = Instance.new(v)
        if parent:IsA("GuiObject") then
            parent.BorderSizePixel = 0
        end

        for k, v2 in pairs(t5 or {}) do
            parent[k] = v2
        end

        for _, t7 in ipairs(t6 or {}) do
            t7.Parent = parent
        end

        return parent
    end

    local new = Library.new

    function Library.corner(n3)
        return new("UICorner", { CornerRadius = UDim.new(0, n3 or 6) })
    end

    function Library.stroke(line, n3)
        return new("UIStroke", {
            Color = line or theme.line,
            Thickness = 1,
            Transparency = n3 or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end

    function Library.tween(v, n3, t5)
        TweenService:Create(v, TweenInfo.new(n3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), t5):Play()
    end

    -- Cyan glow helpers. Every glow stroke registered here pulses together.
    Library.glowStrokes = {}
    Library.glowEnabled = true

    -- Full glow: the element's own fill shines cyan and pulses brighter.
    -- Active can be a boolean field or toggled later (Entry.Active = false).
    Library.glowFills = {}

    function Library.glowFill(Target)
        local Entry = { Target = Target, Active = true }
        Library.glowFills[#Library.glowFills + 1] = Entry
        return Entry
    end

    -- Bloom: soft cyan light spreading out around an element.
    -- Built from stacked rounded frames behind the target (no image assets).
    -- The layers are siblings of the target so they render underneath it,
    -- and they follow its position and size every frame.
    Library.glowBlooms = {}

    function Library.glowBloom(Target, Spread, Layers, Static, Corner)
        Spread = Spread or 8
        Layers = Layers or 5
        local Container = new("Frame", {
            Name = "GlowBloom",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            ZIndex = math.max(Target.ZIndex - 1, 0),
            Parent = Target.Parent,
        })
        local Rings = {}
        for i = 1, Layers do
            local Ring = new("Frame", {
                BackgroundColor3 = theme.glow,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                ZIndex = Container.ZIndex,
                Parent = Container,
            })
            local RingCorner = new("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Ring })
            Rings[i] = { Frame = Ring, Grow = Spread * i / Layers, Corner = RingCorner }
        end
        local Entry = { Target = Target, Container = Container, Rings = Rings, Active = true, Static = Static, Corner = Corner }
        Library.glowBlooms[#Library.glowBlooms + 1] = Entry
        return Entry
    end

    -- Turn the whole cyan glow theme on or off at runtime.
    function Library.setGlow(Enabled)
        Library.glowEnabled = Enabled ~= false
    end

    function Library.glowStroke(Thickness, Transparency)
        local Stroke = new("UIStroke", {
            Color = theme.glow,
            Thickness = Thickness or 1.5,
            Transparency = Transparency or 0.35,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
        local Entry = { Stroke = Stroke, Base = Transparency or 0.35, Active = true }
        Library.glowStrokes[#Library.glowStrokes + 1] = Entry
        return Stroke, Entry
    end

    function Library.pad(n3, n4, n5, n6)
        local n7 = n5
        local new2 = UDim.new
        local n8 = n4 or n3
        local paddings = {
            PaddingLeft = UDim.new(0, n3),
            PaddingRight = new2(0, n8),
            PaddingTop = UDim.new(0, if n7 then n7 else n3),
        }
        local new3 = UDim.new

        if n6 then
            n7 = n6
        elseif not n7 then
            n7 = n3
        end

        paddings.PaddingBottom = new3(0, n7)
        return new("UIPadding", paddings)
    end

    function Library.text(t5)
        t5.BackgroundTransparency = 1
        t5.TextXAlignment = t5.TextXAlignment or Enum.TextXAlignment.Left
        return new("TextLabel", t5)
    end

    -- "pack:name" icons, such as "lucide:house", come from Molto (github.com/notpoiu/Molto).
    -- Molto is fetched only when the first one is used; icons load one by one in the background.
    local LoadIcon
    do
        local Queue, Molto = {}, nil
        function LoadIcon(Holder, Pack, Name, Color)
            local Image = new("ImageLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ImageColor3 = Color,
                Parent = Holder,
            })
            table.insert(Queue, { Holder = Holder, Image = Image, Pack = Pack, Name = Name })
            if #Queue > 1 then
                return
            end
            task.defer(function()
                while Queue[1] and not Library.Unloaded do
                    local Icon = Queue[1]
                    local Ok, Error = pcall(function()
                        if Molto == nil then
                            Molto = false
                            Molto = loadstring(game:HttpGet("https://molto.pages.dev/source.lua"))()
                        end
                        assert(Molto, "Molto did not load")
                        local Asset = assert(Molto.GetAsset(Icon.Name, Icon.Pack), "unknown icon")
                        SetIdentity()
                        Icon.Image.ImageRectSize = Asset.ImageRectSize
                        Icon.Image.ImageRectOffset = Asset.ImageRectOffset
                        Icon.Image.Image = Asset.Url
                        for _, Drawn in ipairs(Icon.Holder:GetChildren()) do
                            if Drawn ~= Icon.Image then
                                Drawn:Destroy()
                            end
                        end
                    end)
                    if not Ok then
                        warn("[Neptune UI] Icon " .. Icon.Pack .. ":" .. Icon.Name .. ": " .. tostring(Error))
                    end
                    table.remove(Queue, 1)
                end
            end)
        end
    end

    function Library.icon(parent, s, v, v2)
        local pos = v2 or UDim2.new()
        local parent2 = new(
            "Frame",
            { Size = UDim2.new(0, 14, 0, 14), Position = pos, BackgroundTransparency = 1, Parent = parent }
        )

        local function fn3(n3, n4, n5, n6, n7, n8)
            local rotation = n7 or 0
            local parent3 = new("Frame", {
                Position = UDim2.fromOffset(n3, n4),
                Size = UDim2.fromOffset(n5, n6),
                Rotation = rotation,
                BackgroundColor3 = v,
                BorderSizePixel = 0,
                Parent = parent2,
            })

            if n8 then
                Library.corner(n8).Parent = parent3
            end
        end

        local function fn4(n3, n4, n5, n6, n7)
            local rotation = n7 or 0
            local t5 = {
                Position = UDim2.fromOffset(n3, n4),
                Size = UDim2.fromOffset(n5, n6),
                Rotation = rotation,
                BackgroundTransparency = 1,
                Parent = parent2,
            }
            local v3 = Library.corner(math.max(n5, n6))
            local t6 = table.pack(new("UIStroke", { Color = v, Thickness = 1.5 }))
            local t7 = { v3, table.unpack(t6, 1, t6.n) }

            new("Frame", t5, t7)
        end

        -- The plain icon at the end stays visible until the real one has loaded.
        local Pack, Name = tostring(s):match("^(%w+):(.+)$")
        if Pack then
            LoadIcon(parent2, Pack, Name, v)
        end

        if s == "lock" then
            fn4(4, 1, 6, 8)
            fn3(2, 6, 10, 8, 0, 2)
            return parent2
        end

        if s == "star" then
            fn3(6, 0, 2, 14)
            fn3(0, 6, 14, 2)
            fn3(4, 6, 6, 2, 45)
            fn3(4, 6, 6, 2, -45)
            return parent2
        end

        if s == "target" then
            fn4(1, 1, 12, 12)
            fn3(5, 5, 4, 4, 0, 2)
            return parent2
        end

        if s == "bars" then
            fn3(1, 2, 12, 2, 0, 1)
            fn3(1, 6, 12, 2, 0, 1)
            fn3(1, 10, 8, 2, 0, 1)
            return parent2
        end

        if s == "swords" then
            fn3(6, -1, 2, 16, 45, 1)
            fn3(6, -1, 2, 16, -45, 1)
            return parent2
        end

        if s == "up" then
            fn3(6, 3, 2, 10, 0, 1)
            fn3(2, 4, 7, 2, -45, 1)
            fn3(5, 4, 7, 2, 45, 1)
            return parent2
        end

        if s == "pin" then
            fn4(3, 3, 8, 8, 45)
            fn3(6, 6, 2, 2)
            return parent2
        end

        if s == "eye" then
            fn4(0, 3, 14, 8)
            fn3(5, 5, 4, 4, 0, 2)
            return parent2
        end

        fn4(2, 2, 10, 10)
        fn3(6, 0, 2, 3)
        fn3(6, 11, 2, 3)
        fn3(0, 6, 3, 2)
        fn3(11, 6, 3, 2)
        return parent2
    end

    function Library.paintIcon(obj, v)
        for _, desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("UIStroke") then
                desc.Color = v
            elseif desc:IsA("ImageLabel") then
                desc.ImageColor3 = v
            elseif desc:IsA("Frame") then
                if desc.BackgroundTransparency < 1 then
                    desc.BackgroundColor3 = v
                end
            end
        end
    end

    -- HTTP and image handling live here instead of in every example.
    function Library.httpGet(url)
        local Request = request
            or http_request
            or httprequest
            or (syn and syn.request)
            or (http and http.request)
        if type(Request) ~= "function" then
            return game:HttpGet(url)
        end
        local Response = Request({ Url = url, Method = "GET" })
        assert(type(Response) == "table", "No HTTP response")
        local Status = tonumber(Response.StatusCode)
        assert(
            Response.Success ~= false and (not Status or (Status >= 200 and Status < 300)),
            "HTTP " .. tostring(Response.StatusCode or "error")
        )
        assert(type(Response.Body) == "string" and #Response.Body > 0, "Empty HTTP response")
        return Response.Body
    end

    local LogoViews = {}
    local LogoFallbacks = {}

    function Library.setLogo(url)
        local Ok, Image = pcall(function()
            if url:match("^rbxasset") then
                return url
            end
            local CustomAsset = getcustomasset or getsynasset
            assert(
                type(CustomAsset) == "function" and type(writefile) == "function",
                "Custom PNGs require writefile and getcustomasset (or getsynasset)"
            )
            local Bytes = Library.httpGet(url)
            assert(Bytes:sub(1, 8) == "\137PNG\r\n\26\n", "Logo response is not a PNG")
            local FileName = "NeptuneUI-logo.png"
            writefile(FileName, Bytes)
            return CustomAsset(FileName)
        end)
        if not Ok then
            warn("[Neptune UI] Logo: " .. tostring(Image))
            return false
        end
        Library.logo = Image
        Library.LogoUrl = url
        Settings.logoUrl = url
        for _, View in ipairs(LogoViews) do
            View.Image = Image
        end
        for _, Fallback in ipairs(LogoFallbacks) do
            Fallback.Visible = false
        end
        return true
    end

    Library.setLogo(Settings.logoUrl)

    local protectgui2 = protectgui or protect_gui

    if not protectgui2 then
        if syn then
            protectgui2 = syn.protect_gui or function() end
        else
            protectgui2 = function() end
        end
    end

    local coregui

    pcall(function()
        if typeof(gethui) == "function" then
            coregui = gethui()
        end
    end)

    if not coregui then
        pcall(function()
            coregui = game:GetService("CoreGui")
        end)

        if not coregui then
            coregui = LocalPlayer:WaitForChild("PlayerGui")
        end
    end

    for _, child in ipairs(coregui:GetChildren()) do
        if child.Name == Settings.guiName then
            pcall(function()
                child:Destroy()
            end)
        end
    end

    local obj = new("ScreenGui", {
        Name = Settings.guiName,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 999999,
    })

    pcall(protectgui2, obj)

    pcall(function()
        obj.Parent = coregui
    end)

    if not obj.Parent then
        pcall(function()
            obj.Parent = LocalPlayer:WaitForChild("PlayerGui")
        end)
    end

    local vsize = workspace.CurrentCamera.ViewportSize
    local n3 = math.floor(math.clamp(vsize.X - 24, 360, 780))
    local n4 = math.floor(math.clamp(vsize.Y - 90, 300, 520))
    local n5 = math.floor(math.clamp(n3 * 0.24, 112, 176))

    local t5 = {
        Name = "Window",
        Size = UDim2.fromOffset(n3, n4),
        Position = UDim2.new(0.5, -n3 / 2, 0.5, -n4 / 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        ClipsDescendants = true,
        Parent = obj,
    }

    local v = Library.corner(10)
    local v2 = new("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1.5,
        Transparency = 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
    -- Running light: a bright cyan streak that travels around the border.
    local BorderGradient = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 60, 90)),
            ColorSequenceKeypoint.new(0.4, Color3.fromRGB(0, 140, 200)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(180, 250, 255)),
            ColorSequenceKeypoint.new(0.6, Color3.fromRGB(0, 140, 200)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 60, 90)),
        }),
        Parent = v2,
    })

    -- One dark-blue fade across the whole window, sidebar included.
    local t6 = table.pack(new("UIGradient", {
        Rotation = 35,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 17, 28)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 12, 18)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 9, 11)),
        }),
    }))
    local parent = new("Frame", t5, { v, v2, table.unpack(t6, 1, t6.n) })

    -- Soft outer halo. It sits behind the window (which clips its children)
    -- and follows the window's position, size and visibility every frame.
    local Halo = new("Frame", {
        Name = "GlowHalo",
        Size = parent.Size,
        Position = parent.Position,
        AnchorPoint = parent.AnchorPoint,
        BackgroundTransparency = 1,
        ZIndex = 0,
        Parent = obj,
    }, { Library.corner(12) })
    local HaloStroke = new("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 3,
        Transparency = 0.7,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Halo,
    })
    local HaloGradient = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 40, 70)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 225, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 40, 70)),
        }),
        Parent = HaloStroke,
    })

    local NextGlow = 0
    TrackConnection(RunService.RenderStepped:Connect(function()
        Halo.Visible = parent.Visible and Library.glowEnabled
        v2.Enabled = true
        BorderGradient.Enabled = Library.glowEnabled
        v2.Color = if Library.glowEnabled then Color3.fromRGB(255, 255, 255) else theme.line
        if not parent.Visible then
            return
        end
        Halo.Position = parent.Position
        Halo.Size = parent.Size
        Halo.AnchorPoint = parent.AnchorPoint

        local now = os.clock()
        local Rotation = (now * 90) % 360
        BorderGradient.Rotation = Rotation
        HaloGradient.Rotation = Rotation
        local Pulse = (math.sin(now * 2.4) + 1) / 2
        HaloStroke.Thickness = 2 + Pulse * 1.5
        HaloStroke.Transparency = 0.6 + (1 - Pulse) * 0.25

        -- The glow pulses slowly, so 30 updates a second look the same.
        if now < NextGlow then
            return
        end
        NextGlow = now + 1 / 30

        -- Pulse every full-glow fill between cyan and a bright cyan-white.
        local Fills = Library.glowFills
        local Bright = Color3.fromRGB(170, 248, 255)
        for i = #Fills, 1, -1 do
            local Entry = Fills[i]
            if not Entry.Target.Parent then
                table.remove(Fills, i)
            elseif Entry.Active then
                Entry.Target.BackgroundColor3 = if Library.glowEnabled
                    then theme.glow:Lerp(Bright, Pulse * 0.55)
                    else theme.glow
            end
        end

        -- Move and pulse every bloom around its target.
        local Blooms = Library.glowBlooms
        for i = #Blooms, 1, -1 do
            local Entry = Blooms[i]
            local Target, Container = Entry.Target, Entry.Container
            if not Target.Parent or not Container.Parent then
                Container:Destroy()
                table.remove(Blooms, i)
                continue
            end
            if Entry.Page == nil then
                Entry.Page = Target:FindFirstAncestorWhichIsA("ScrollingFrame") or false
            end
            -- Pages you cannot see cost nothing.
            if not Entry.Page or Entry.Page.Visible then
                local Shown = Entry.Active and Library.glowEnabled and Target.Visible
                Container.Visible = Shown
                if Shown then
                    local Offset = Target.AbsolutePosition - Container.Parent.AbsolutePosition
                    local Size = Target.AbsoluteSize
                    Container.Position = UDim2.fromOffset(Offset.X, Offset.Y)
                    Container.Size = UDim2.fromOffset(Size.X, Size.Y)
                    local Count = #Entry.Rings
                    -- Static blooms ignore the pulse so they stay calm.
                    local Wave = if Entry.Static then 0.5 else Pulse
                    for Index, Ring in ipairs(Entry.Rings) do
                        local Grow = Ring.Grow * (0.85 + Wave * 0.3)
                        Ring.Frame.Size = UDim2.new(1, Grow * 2, 1, Grow * 2)
                        if Entry.Corner then
                            -- Rounded-square targets keep their shape as the glow spreads.
                            Ring.Corner.CornerRadius = UDim.new(0, Entry.Corner + Grow)
                        end
                        Ring.Frame.BackgroundColor3 = theme.glow
                        -- Inner rings are brighter, outer rings fade out.
                        Ring.Frame.BackgroundTransparency = if Entry.Static
                            then 0.86 + 0.12 * (Index / Count)
                            else 0.7 + 0.28 * (Index / Count) - Wave * 0.08
                    end
                end
            end
        end

        -- Pulse every registered glow. Drop strokes whose control was destroyed.
        local Strokes = Library.glowStrokes
        for i = #Strokes, 1, -1 do
            local Entry = Strokes[i]
            if not Entry.Stroke.Parent then
                table.remove(Strokes, i)
            elseif not Library.glowEnabled then
                Entry.Stroke.Enabled = false
            else
                Entry.Stroke.Enabled = true
                if Entry.Active then
                    Entry.Stroke.Transparency = math.clamp(Entry.Base + (1 - Pulse) * 0.3, 0, 1)
                end
            end
        end
    end))

    local t7 = {
        Size = UDim2.new(1, -20, 0, 2),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundColor3 = theme.glow,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = parent,
    }

    local v3 = Library.corner(1)
    local new2 = NumberSequence.new
    local v4 = NumberSequenceKeypoint.new(0, 1)
    local v5 = NumberSequenceKeypoint.new(0.5, 0)
    local t8 = table.pack(NumberSequenceKeypoint.new(1, 1))

    local t9 = table.pack(new("UIGradient", { Transparency = new2({ v4, v5, table.unpack(t8, 1, t8.n) }) }))
    local t10 = new("Frame", t7, { v3, table.unpack(t9, 1, t9.n) })

    Library.themedBy(function()
        t10.BackgroundColor3 = theme.glow
    end)

    local parent2 = new(
        "Frame",
        { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 60, Parent = parent }
    )
    local obj2 = Random.new()
    local t11 = {}

    for i = 1, 14 do
        local int = obj2:NextInteger(1, 3)

        local f = new("Frame", {
            Size = UDim2.fromOffset(int, int),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = obj2:NextNumber(0.75, 0.92),
            BorderSizePixel = 0,
            ZIndex = 60,
            Parent = parent2,
        }, { Library.corner(int) })

        local x = obj2:NextNumber()
        local y = obj2:NextNumber()
        local vy = obj2:NextNumber(0.03, 0.085)
        local drift = obj2:NextNumber(0.3, 1.3)

        t11[i] = { f = f, x = x, y = y, vy = vy, drift = drift, phase = obj2:NextNumber(0, 6.28) }
    end

    TrackConnection(RunService.RenderStepped:Connect(function(n6)
        if not parent.Visible then
            return
        end
        local now = os.clock()

        for _, t12 in ipairs(t11) do
            t12.y += t12.vy * n6

            if t12.y > 1.02 then
                local x = obj2:NextNumber()
                t12.y = -0.02
                t12.x = x
            end

            t12.f.Position = UDim2.fromScale(t12.x + math.sin(now * t12.drift + t12.phase) * 0.008, t12.y)
        end
    end))

    local parent3 = new("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, n5, 1, 0),
        BackgroundColor3 = theme.rail,
        -- Transparent so the window's blue fade runs under the tabs too.
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = parent,
    }, { Library.corner(10) })

    new("Frame", {
        Size = UDim2.new(0, 1, 1, -20),
        Position = UDim2.new(1, -1, 0, 10),
        BackgroundColor3 = theme.line,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Parent = parent3,
    })

    local parent4 =
        new("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, Parent = parent3 })

    local HeaderLogo = new("ImageLabel", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.fromOffset(12, 14),
        BackgroundTransparency = 1,
        Image = Library.logo or "",
        ScaleType = Enum.ScaleType.Fit,
        Parent = parent4,
    })
    table.insert(LogoViews, HeaderLogo)
    if not Library.logo then
        local Fallback = Library.icon(parent4, "star", theme.accent, UDim2.fromOffset(19, 22))
        table.insert(LogoFallbacks, Fallback)
    end

    local t12 = Library.text({
        Size = UDim2.new(1, -52, 0, 18),
        Position = UDim2.new(0, 46, 0, 14),
        Text = Settings.title,
        Font = fonts.title,
        TextSize = 16,
        TextColor3 = theme.text,
        Parent = parent4,
    })

    local x2 = game:GetService("TextService")
        :GetTextSize(Settings.title, 16, fonts.title, (Vector2.new(200, 20))).X

    local parent5 = new("Frame", {
        Size = UDim2.new(0, 30, 0, 14),
        Position = UDim2.fromOffset(46 + x2 + 6, 16),
        BackgroundColor3 = theme.accent,
        Parent = parent4,
    }, { Library.corner(4) })

    local t13 = Library.text({
        Size = UDim2.new(1, 0, 1, 0),
        Text = Settings.version,
        Font = fonts.mid,
        TextSize = 10,
        TextColor3 = theme.ink,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = parent5,
    })

    Library.themedBy(function()
        parent5.BackgroundColor3 = theme.accent
    end)

    local t14 = Library.text({
        Size = UDim2.new(1, -52, 0, 12),
        Position = UDim2.new(0, 46, 0, 33),
        Text = Settings.subtitle,
        Font = fonts.mono,
        TextSize = 9,
        TextColor3 = theme.mute,
        Parent = parent4,
    })

    local t15 = {
        Size = UDim2.new(1, 0, 1, -116),
        Position = UDim2.new(0, 0, 0, 70),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = parent3,
    }

    local v6 = new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
    local t16 = table.pack(Library.pad(8, 8, 0, 6))
    local t17 = { v6, table.unpack(t16, 1, t16.n) }

    local parent6 = new("ScrollingFrame", t15, t17)

    local t18 = {
        Size = UDim2.new(1, -16, 0, 36),
        Position = UDim2.new(0, 8, 1, -42),
        BackgroundColor3 = theme.card,
        Parent = parent3,
    }

    local v7 = Library.corner(7)
    local t19 = table.pack(Library.stroke(theme.line, 0))
    local parent7 = new("Frame", t18, { v7, table.unpack(t19, 1, t19.n) })

    local t20 = new("Frame", {
        Size = UDim2.new(0, 6, 0, 6),
        Position = UDim2.new(0, 9, 0, 15),
        BackgroundColor3 = theme.mute,
        Parent = parent7,
    }, { Library.corner(3) })

    local t21 = Library.text({
        Size = UDim2.new(1, -24, 1, -6),
        Position = UDim2.new(0, 20, 0, 3),
        Text = "Idle",
        Font = fonts.mono,
        TextSize = 9,
        TextColor3 = theme.dim,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = parent7,
    })

    local parent8 = new("Frame", {
        Size = UDim2.new(1, -n5, 0, 54),
        Position = UDim2.fromOffset(n5, 0),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    local t22 = Library.text({
        Size = UDim2.new(1, -250, 0, 20),
        Position = UDim2.new(0, 16, 0, 9),
        Text = "",
        Font = fonts.title,
        TextSize = 17,
        TextColor3 = theme.text,
        Parent = parent8,
    })

    local t23 = Library.text({
        Size = UDim2.new(1, -250, 0, 14),
        Position = UDim2.new(0, 16, 0, 30),
        Text = "",
        Font = fonts.body,
        TextSize = 11,
        TextColor3 = theme.dim,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = parent8,
    })

    new("Frame", {
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.new(0, 12, 1, -1),
        BackgroundColor3 = theme.line,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        Parent = parent8,
    })

    local t24 = {
        Size = UDim2.fromOffset(math.clamp(n3 - n5 - 250, 90, 150), 26),
        Position = UDim2.new(1, -78 - math.clamp(n3 - n5 - 250, 90, 150), 0, 14),
        BackgroundColor3 = theme.card,
        PlaceholderText = "Search",
        PlaceholderColor3 = theme.mute,
        Text = "",
        ClearTextOnFocus = false,
        Font = fonts.body,
        TextSize = 12,
        TextColor3 = theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = parent8,
    }

    local v8 = Library.corner(6)
    local v9 = Library.stroke(theme.line, 0)
    local t25 = table.pack(Library.pad(9, 9, 0, 0))
    local t26 = { v8, v9, table.unpack(t25, 1, t25.n) }

    local obj3 = new("TextBox", t24, t26)

    local function fn3(n6, s2)
        local t31 = {
            Size = UDim2.new(0, 26, 0, 26),
            Position = UDim2.new(1, n6, 0, 14),
            BackgroundColor3 = theme.card,
            AutoButtonColor = false,
            Text = "",
            Parent = parent8,
        }

        local v6 = Library.corner(6)
        local t32 = table.pack(Library.stroke(theme.line, 0))
        local t33 = { v6, table.unpack(t32, 1, t32.n) }

        local parent10 = new("TextButton", t31, t33)

        local rotation = if s2 == "x" then 45 else 0
        local t34 = new("Frame", {
            Size = UDim2.new(0, 10, 0, 2),
            Position = UDim2.new(0.5, -5, 0.5, -1),
            BackgroundColor3 = theme.dim,
            BorderSizePixel = 0,
            Rotation = rotation,
            Parent = parent10,
        })

        local t35 = if s2 == "x"
            then new("Frame", {
                Size = UDim2.new(0, 10, 0, 2),
                Position = UDim2.new(0.5, -5, 0.5, -1),
                BackgroundColor3 = theme.dim,
                BorderSizePixel = 0,
                Rotation = -45,
                Parent = parent10,
            })
            else nil

        parent10.MouseEnter:Connect(function()
            Library.tween(
                parent10,
                0.12,
                { BackgroundColor3 = if s2 == "x" then Color3.fromRGB(200, 45, 55) else theme.lift }
            )
            t34.BackgroundColor3 = theme.text
            if t35 then
                t35.BackgroundColor3 = theme.text
            end
        end)

        parent10.MouseLeave:Connect(function()
            Library.tween(parent10, 0.12, { BackgroundColor3 = theme.card })
            t34.BackgroundColor3 = theme.dim
            if t35 then
                t35.BackgroundColor3 = theme.dim
            end
        end)

        return parent10
    end

    local parent2 = fn3(-68, "min")
    local parent3 = fn3(-38, "x")

    -- Content viewport stops 12px above the window's bottom edge, so cards
    -- scroll out of view inside it instead of being chopped by the window.
    local parent10 = new("Frame", {
        Size = UDim2.new(1, -n5, 1, -(56 + 12)),
        Position = UDim2.fromOffset(n5, 56),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = parent,
    })

    function Library.draggable(t31, t32)
        local t33, n6, n7

        t31.InputBegan:Connect(function(t34)
            if t34.UserInputType == Enum.UserInputType.MouseButton1 then
                local pos = t34.Position
                local pos2 = t32.Position
                t33 = t34
                n6 = pos
                n7 = pos2
                return
            end

            if t34.UserInputType ~= Enum.UserInputType.Touch then
                return
            end
            local pos = t34.Position
            local pos2 = t32.Position
            t33 = t34
            n6 = pos
            n7 = pos2
        end)

        TrackConnection(UserInputService.InputChanged:Connect(function(t34)
            if not t33 then
                return
            end
            if t34 ~= t33 then
                if t33.UserInputType == Enum.UserInputType.MouseButton1 then
                    if t34.UserInputType ~= Enum.UserInputType.MouseMovement then
                        return
                    end
                else
                    return
                end
            end

            local n8 = t34.Position - n6
            t32.Position = UDim2.new(n7.X.Scale, n7.X.Offset + n8.X, n7.Y.Scale, n7.Y.Offset + n8.Y)
        end))

        TrackConnection(UserInputService.InputEnded:Connect(function(t34)
            if t34 == t33 then
                t33 = nil
                return
            end

            if t34.UserInputType == Enum.UserInputType.MouseButton1 then
                t33 = nil
                return
            end

            if t34.UserInputType == Enum.UserInputType.Touch then
                t33 = nil
            end
        end))

        TrackConnection(UserInputService.WindowFocusReleased:Connect(function()
            t33 = nil
        end))
    end

    Library.draggable(parent4, parent)
    Library.draggable(parent8, parent)

    local logo = Library.logo or ""
    local t31 = {
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(0, 16, 0.5, -23),
        BackgroundColor3 = theme.bg,
        Image = logo,
        ScaleType = Enum.ScaleType.Fit,
        AutoButtonColor = false,
        Visible = false,
        Parent = obj,
    }
    local v12 = Library.corner(23)
    local t32 = table.pack(Library.stroke(theme.line, 0))
    local t33 = { v12, table.unpack(t32, 1, t32.n) }

    local t34 = new("ImageButton", t31, t33)
    table.insert(LogoViews, t34)

    if not Library.logo then
        local v13 = Library.icon(t34, "star", theme.accent, (UDim2.new(0, 16, 0, 16)))

        table.insert(LogoFallbacks, v13)
        Library.themedBy(function()
            Library.paintIcon(v13, theme.accent)
        end)
    end

    Library.draggable(t34, t34)

    function Library.setVisible(visible)
        parent.Visible = visible
        t34.Visible = not visible
    end

    parent2.MouseButton1Click:Connect(function()
        Library.setVisible(false)
    end)

    parent3.MouseButton1Click:Connect(function()
        Library.setVisible(false)
    end)

    local pos

    t34.InputBegan:Connect(function(t35)
        if t35.UserInputType == Enum.UserInputType.MouseButton1 then
            pos = t35.Position
            return
        end

        if t35.UserInputType == Enum.UserInputType.Touch then
            pos = t35.Position
        end
    end)

    t34.InputEnded:Connect(function(t35)
        if pos and (t35.Position - pos).Magnitude < 6 then
            Library.setVisible(true)
        end

        pos = nil
    end)

    local t35 = {
        Size = UDim2.new(0, 270, 1, -24),
        Position = UDim2.new(1, -282, 0, 12),
        BackgroundTransparency = 1,
        Parent = obj,
    }

    local t36 = {
        new("UIListLayout", {
            Padding = UDim.new(0, 6),
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
        }),
    }

    local parent11 = new("Frame", t35, t36)

    -- Modern toast: dark card, cyan dot with a soft static glow, title and
    -- message, and a thin cyan bar that drains while the toast is shown.
    -- The layout slot grows and shrinks smoothly so stacked toasts glide.
    -- Click a toast to dismiss it early. Duration is optional (seconds).
    function Library.notify(s2, s3, Duration)
        SetIdentity()
        Duration = tonumber(Duration) or 4

        local Slot = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            Parent = parent11,
        })

        local Toast = new("CanvasGroup", {
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.fromOffset(40, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.card,
            GroupTransparency = 1,
            Parent = Slot,
        }, { Library.corner(8), Library.stroke(theme.line, 0.1) })
        local Scale = new("UIScale", { Scale = 0.96, Parent = Toast })

        local Dot = new("Frame", {
            Size = UDim2.fromOffset(8, 8),
            Position = UDim2.fromOffset(14, 15),
            BackgroundColor3 = theme.glow,
            ZIndex = 3,
            Parent = Toast,
        }, { new("UICorner", { CornerRadius = UDim.new(1, 0) }) })
        Library.glowBloom(Dot, 5, 4, true)

        local Body = new("Frame", {
            Size = UDim2.new(1, -44, 0, 0),
            Position = UDim2.fromOffset(32, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = Toast,
        }, {
            new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
            Library.pad(0, 0, 10, 13),
        })

        Library.text({
            Size = UDim2.new(1, 0, 0, 15),
            Text = tostring(s2),
            Font = fonts.mid,
            TextSize = 13,
            TextColor3 = theme.text,
            LayoutOrder = 1,
            Parent = Body,
        })
        Library.text({
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = tostring(s3 or ""),
            Font = fonts.body,
            TextSize = 12,
            TextWrapped = true,
            TextColor3 = theme.dim,
            LayoutOrder = 2,
            Parent = Body,
        })

        -- Thin progress bar along the bottom edge.
        local Track = new("Frame", {
            Size = UDim2.new(1, -24, 0, 2),
            Position = UDim2.new(0, 12, 1, -5),
            BackgroundColor3 = theme.fill,
            ZIndex = 3,
            Parent = Toast,
        }, { Library.corner(1) })
        local Bar = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = theme.glow,
            BackgroundTransparency = 0.15,
            ZIndex = 4,
            Parent = Track,
        }, { Library.corner(1) })

        local Closing = false
        local function Close()
            if Closing or not Slot.Parent then
                return
            end
            Closing = true
            local Out = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
            TweenService:Create(Toast, Out, { Position = UDim2.fromOffset(40, 0), GroupTransparency = 1 }):Play()
            TweenService:Create(Scale, Out, { Scale = 0.96 }):Play()
            task.wait(0.22)
            -- Collapse the slot so the toasts above glide down into place.
            local Collapse = TweenService:Create(
                Slot,
                TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
                { Size = UDim2.new(1, 0, 0, 0) }
            )
            Collapse:Play()
            Collapse.Completed:Wait()
            Slot:Destroy()
        end

        local Hit = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 10,
            Parent = Toast,
        })
        Hit.Activated:Connect(function()
            task.spawn(Close)
        end)

        -- Animate on a separate thread so notify() never yields its caller.
        task.spawn(function()
            -- Wait one frame so AutomaticSize has measured the toast.
            RunService.Heartbeat:Wait()
            local Height = math.max(Toast.AbsoluteSize.Y / Scale.Scale, 40)

            local Smooth = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            TweenService:Create(Slot, Smooth, { Size = UDim2.new(1, 0, 0, Height) }):Play()
            TweenService:Create(Toast, Smooth, { Position = UDim2.fromOffset(0, 0), GroupTransparency = 0 }):Play()
            TweenService:Create(Scale, Smooth, { Scale = 1 }):Play()
            TweenService
                :Create(Bar, TweenInfo.new(Duration, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
                :Play()
            task.delay(Duration, Close)
        end)
    end

    local pages = {}
    local t37 = {}
    local t38
    local lorder = 0
    local Page = {}
    Page.__index = Page
    local t39

    function Library.group(text)
        lorder += 1
        local parent12 = new("TextButton", {
            Size = UDim2.new(1, 0, 0, if flag then 30 else 26),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = lorder,
            Parent = parent6,
        })

        Library.text({
            Size = UDim2.new(1, -26, 0, 14),
            Position = UDim2.new(0, 4, 1, -16),
            Text = text,
            Font = fonts.title,
            TextSize = 11,
            TextColor3 = theme.text,
            Parent = parent12,
        })

        local parent13 = new("Frame", {
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(1, -16, 1, -14),
            BackgroundTransparency = 1,
            Parent = parent12,
        })

        new("Frame", {
            Size = UDim2.new(0, 6, 0, 2),
            Position = UDim2.new(0, 0, 0, 4),
            Rotation = 45,
            BackgroundColor3 = theme.dim,
            BorderSizePixel = 0,
            Parent = parent13,
        })

        new("Frame", {
            Size = UDim2.new(0, 6, 0, 2),
            Position = UDim2.new(0, 4, 0, 4),
            Rotation = -45,
            BackgroundColor3 = theme.dim,
            BorderSizePixel = 0,
            Parent = parent13,
        })

        local t40 = { items = {}, open = true }

        parent12.MouseButton1Click:Connect(function()
            t40.open = not t40.open

            for _, item in ipairs(t40.items) do
                item.Visible = t40.open
            end

            Library.tween(parent13, 0.15, { Rotation = if t40.open then 0 else -90 })
        end)

        t39 = t40
    end

    -- UI locks only: never saved in configs and never used as an entitlement check.
    local LockTargets = {}
    local LockStates = {}

    local function LockedState(State)
        while State do
            if State.Locked then
                return State
            end
            State = State.Parent
        end
        return nil
    end

    function Library.isLocked(Target)
        return LockedState(LockTargets[Target]) ~= nil
    end

    local function LockNotice(Target)
        local State = LockedState(LockTargets[Target])
        if State then
            Library.notify("Locked", State.Message)
            return true
        end
        return false
    end

    local function RefreshLocks()
        SetIdentity()
        for _, State in ipairs(LockStates) do
            local Locked = LockedState(State)
            if Locked and not State.Overlay then
                -- Modern lock overlay: dark glass over the feature with the
                -- feature's own title kept readable, the reason underneath,
                -- and a small cyan "LOCKED" pill on the right.
                local Compact = State.Compact == true
                -- Rows get an inset so the overlay sits inside the section card
                -- with a gap between stacked locked rows; tabs fill their button.
                local Inset = if Compact or not State.Row then 0 else 8
                State.Overlay = new("TextButton", {
                    Name = "NeptuneLockOverlay",
                    Size = UDim2.new(1, -Inset * 2, 1, -(if Inset > 0 then 6 else 0)),
                    Position = UDim2.fromOffset(Inset, if Inset > 0 then 3 else 0),
                    BackgroundColor3 = theme.lift,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 100,
                    Parent = State.Frame,
                }, { Library.corner(6) })
                State.Stroke = new("UIStroke", {
                    Color = theme.glow,
                    Thickness = 1,
                    Transparency = 1,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Parent = State.Overlay,
                })
                local Badge = new("Frame", {
                    Size = UDim2.fromOffset(20, 20),
                    Position = UDim2.new(0, 8, 0.5, -10),
                    BackgroundColor3 = theme.fill,
                    ZIndex = 101,
                    Parent = State.Overlay,
                }, { Library.corner(5) })
                State.Icon = Library.icon(Badge, "lock", theme.glow, UDim2.new(0.5, -6, 0.5, -7))
                for _, Desc in ipairs(Badge:GetDescendants()) do
                    if Desc:IsA("GuiObject") then
                        Desc.ZIndex = 102
                    end
                end
                local Right = if Compact then 8 else 70
                State.Label = Library.text({
                    Size = UDim2.new(1, -(36 + Right), 0, 14),
                    Position = if Compact then UDim2.new(0, 36, 0.5, -7) else UDim2.new(0, 36, 0.5, -13),
                    Font = fonts.mid,
                    TextSize = 12,
                    TextColor3 = theme.text,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = "",
                    ZIndex = 101,
                    Parent = State.Overlay,
                })
                State.Reason = Library.text({
                    Size = UDim2.new(1, -(36 + Right), 0, 12),
                    Position = UDim2.new(0, 36, 0.5, 2),
                    Font = fonts.body,
                    TextSize = 10,
                    TextColor3 = theme.dim,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Text = "",
                    Visible = not Compact,
                    ZIndex = 101,
                    Parent = State.Overlay,
                })
                local Pill = new("Frame", {
                    Size = UDim2.fromOffset(54, 18),
                    Position = UDim2.new(1, -62, 0.5, -9),
                    BackgroundColor3 = theme.card,
                    Visible = not Compact,
                    ZIndex = 101,
                    Parent = State.Overlay,
                }, {
                    Library.corner(9),
                    new("UIStroke", {
                        Color = theme.glow,
                        Thickness = 1,
                        Transparency = 0.55,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    }),
                })
                Library.text({
                    Size = UDim2.fromScale(1, 1),
                    Text = "LOCKED",
                    Font = fonts.mono,
                    TextSize = 9,
                    TextColor3 = theme.glow,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 102,
                    Parent = Pill,
                })
                State.Overlay.MouseEnter:Connect(function()
                    Library.tween(State.Stroke, 0.15, { Transparency = 0.5 })
                end)
                State.Overlay.MouseLeave:Connect(function()
                    Library.tween(State.Stroke, 0.15, { Transparency = 0.85 })
                end)
                State.Overlay.Activated:Connect(function()
                    LockNotice(State.Target)
                end)
            end
            if State.Overlay then
                local WasVisible = State.Overlay.Visible and State.Shown
                State.Overlay.Visible = Locked ~= nil
                State.Shown = Locked ~= nil
                State.Label.Text = State.Title or "Locked feature"
                State.Reason.Text = if Locked then Locked.Message else ""
                Library.paintIcon(State.Icon, theme.glow)
                if Locked and not WasVisible then
                    -- Fade the glass in instead of snapping.
                    State.Overlay.BackgroundTransparency = 1
                    State.Stroke.Transparency = 1
                    Library.tween(State.Overlay, 0.2, { BackgroundTransparency = 0 })
                    Library.tween(State.Stroke, 0.2, { Transparency = 0.85 })
                end
            end
            if Locked and State.Row and State.Row.extra then
                State.Row.extraOpen = false
                State.Row.extra.Visible = false
            end
            if State.Textbox then
                State.Textbox.TextEditable = if Locked then false else State.TextEditable
                if Locked and State.Textbox:IsFocused() then
                    State.Textbox:ReleaseFocus()
                end
            end
        end
        local Binding = Library.binding
        if Binding and Binding.Target and Library.isLocked(Binding.Target) then
            Library.binding = nil
            Library.refresh()
        end
    end

    BindLockTarget = function(Target, Source)
        local State = assert(LockTargets[Source], "Unknown Neptune lock target")
        LockTargets[Target] = State
        if type(Target) == "table" then
            function Target:Lock(Message)
                Library.lock(self, Message)
                return self
            end
            function Target:Unlock()
                Library.unlock(self)
                return self
            end
            function Target:IsLocked()
                return Library.isLocked(self)
            end
        end
        return State
    end

    local function AddLockTarget(Target, Frame, ParentTarget, Title)
        local State = {
            Target = Target,
            Frame = Frame,
            Parent = LockTargets[ParentTarget],
            Title = Title,
            Locked = false,
            Message = "This feature is currently unavailable.",
        }
        LockTargets[Target] = State
        table.insert(LockStates, State)
        BindLockTarget(Target, Target)
        RefreshLocks()
        return State
    end

    function Library.lock(Target, Message)
        local State = assert(LockTargets[Target], "Expected a Neptune tab, section or control")
        State.Message = tostring(Message or "This feature is currently unavailable.")
        State.Locked = true
        RefreshLocks()
    end

    function Library.unlock(Target)
        local State = assert(LockTargets[Target], "Expected a Neptune tab, section or control")
        State.Locked = false
        RefreshLocks()
    end

    Library.themedBy(RefreshLocks)

    -- Groupboxes fill two columns on their own: left, right, left, right...
    -- A groupbox alone on its row, or a small window, keeps the full width.
    local Columns = {}

    local function Arrange(Group)
        local Space = Group.Scroll.AbsoluteSize.X - 28
        local Split = #Group > 1 and Space >= 520
        Group.Left.Size = UDim2.new(if Split then 0.5 else 1, if Split then -4 else 0, 0, 0)
        for Index, Card in ipairs(Group) do
            Card.inst.Parent = if Split and Index % 2 == 0 then Group.Right else Group.Left
            local Width = if Split then Space / 2 - 4 else nil
            if Card.width ~= Width then
                Card.width = Width
                for _, Fit in ipairs(Card.fits) do
                    Fit(Width)
                end
            end
        end
    end

    -- Full-width items call this, so the next groupbox starts on the left below them.
    local function EndColumns(Scroll)
        if Columns[Scroll] then
            Columns[Scroll] = {}
        end
    end

    local function AddToColumns(Page, Card)
        local Group = Columns[Page.scroll]
        if not Group then
            return -- The script gave the page its own container.
        end
        if not Group.Left then
            Group.Scroll = Page.scroll
            local Body = new("Frame", {
                Name = "Columns",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = Page.n,
                Parent = Page.scroll,
            })
            for _, Side in ipairs({ "Left", "Right" }) do
                Group[Side] = new("Frame", {
                    Name = Side,
                    Size = UDim2.new(0.5, -4, 0, 0),
                    Position = if Side == "Right" then UDim2.new(0.5, 4, 0, 0) else UDim2.new(),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Parent = Body,
                }, { new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
            end
            Page.scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                Arrange(Group)
            end)
        end
        Group[#Group + 1] = Card
        Arrange(Group)
    end

    function Library.page(v6, subtitle, s2)
        lorder += 1
        local t40 = new("TextButton", {
            Size = UDim2.new(1, 0, 0, if flag then 32 else 26),
            BackgroundColor3 = theme.card,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = lorder,
            Parent = parent6,
        }, { Library.corner(6) })

        if t39 then
            t39.items[#t39.items + 1] = t40
        end

        local ico = Library.icon(t40, s2, theme.mute, (UDim2.new(0, 12, 0.5, -7)))
        ico.Size = UDim2.new(0, 14, 0, 14)

        local lbl = Library.text({
            Size = UDim2.new(1, -38, 1, 0),
            Position = UDim2.new(0, 34, 0, 0),
            Text = v6,
            Font = fonts.body,
            TextSize = 12,
            TextColor3 = theme.dim,
            Parent = t40,
        })

        local sbthickness = if flag then 6 else 3
        local t41 = {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = sbthickness,
            ScrollBarImageColor3 = theme.line,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            Parent = parent10,
        }
        local v13 = new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
        local t42 = table.pack(Library.pad(12, 14, 6, 14))
        local t43 = { v13, table.unpack(t42, 1, t42.n) }

        local obj4 = setmetatable({
            name = v6,
            subtitle = subtitle,
            scroll = new("ScrollingFrame", t41, t43),
            n = 0,
            cards = {},
            rows = {},
        }, Page)
        -- AutomaticCanvasSize ignores bottom padding, so a last spacer keeps
        -- the final card clear of the window's bottom edge.
        new("Frame", {
            Name = "BottomSpacer",
            Size = UDim2.new(1, 0, 0, 6),
            BackgroundTransparency = 1,
            LayoutOrder = 1e6,
            Parent = obj4.scroll,
        })
        Columns[obj4.scroll] = {}
        pages[#pages + 1] = obj4
        t37[obj4] = { btn = t40, lbl = lbl, ico = ico }
        AddLockTarget(obj4, t40, nil, v6).Compact = true

        t40.MouseEnter:Connect(function()
            if t38 == obj4 then
                return
            end
            Library.tween(t40, 0.12, { BackgroundTransparency = 0, BackgroundColor3 = theme.lift })
        end)

        t40.MouseLeave:Connect(function()
            if t38 ~= obj4 then
                Library.tween(t40, 0.12, { BackgroundTransparency = 1 })
            end
        end)

        t40.MouseButton1Click:Connect(function()
            Library.select(obj4)
        end)

        if #pages == 1 then
            Library.select(obj4)
        end
        return obj4
    end

    function Library.filter()
        if not t38 then
            return
        end
        local lower = obj3.Text:lower()
        local cards = t38.cards
        local iter, state, ctl = ipairs(cards)

        if not cards then
            for _, card in iter, state, ctl do
                local visible = false

                for _, row in ipairs(card.rows) do
                    local visible2 = lower == "" or row.q:find(lower, 1, true) ~= nil
                    row.inst.Visible = visible2

                    if row.extra then
                        row.extra.Visible = visible2 and row.extraOpen == true
                    end

                    if not visible then
                        visible = visible2
                    end
                end

                local inst = card.inst

                if not visible then
                    visible = lower == ""
                end

                if not visible then
                    visible = card.title:find(lower, 1, true) ~= nil
                end

                inst.Visible = visible
            end

            return
        end

        for _, card in iter, state, ctl do
            local visible = false

            for _, row in ipairs(card.rows) do
                local visible2 = lower == "" or row.q:find(lower, 1, true) ~= nil
                row.inst.Visible = visible2

                if row.extra then
                    row.extra.Visible = visible2 and row.extraOpen == true
                end

                if not visible then
                    visible = visible2
                end
            end

            local inst = card.inst

            if not visible then
                visible = lower == ""
            end

            if not visible then
                visible = card.title:find(lower, 1, true) ~= nil
            end

            inst.Visible = visible
        end
    end

    obj3:GetPropertyChangedSignal("Text"):Connect(Library.filter)

    function Library.select(t40)
        if LockNotice(t40) then
            return
        end
        t38 = t40

        for k, t41 in pairs(t37) do
            local flag3 = k == t40

            if flag3 then
                if not k.scroll.Visible then
                    k.scroll.Visible = true
                    k.scroll.CanvasPosition = Vector2.zero
                    k.scroll.Position = UDim2.new(0, 0, 0, 6)

                    TweenService
                        :Create(
                            k.scroll,
                            TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                            { Position = UDim2.new(0, 0, 0, 0) }
                        )
                        :Play()
                end
            else
                k.scroll.Visible = false
            end

            t41.btn.BackgroundColor3 = if flag3 then (theme.card or theme.lift) else theme.lift
            t41.btn.BackgroundTransparency = if flag3 then 0 else 1
            t41.lbl.TextColor3 = if flag3 then (theme.text or theme.dim) else theme.dim
            t41.lbl.Font = if flag3 then (fonts.mid or fonts.body) else fonts.body
            Library.paintIcon(t41.ico, if flag3 then theme.glow else theme.mute)

            if not t41.glow then
                t41.glow = new("Frame", {
                    Size = UDim2.new(0, 2, 0, 14),
                    Position = UDim2.new(0, 2, 0.5, -7),
                    BackgroundColor3 = theme.accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = t41.btn,
                }, { Library.corner(1) })
            end

            t41.glow.BackgroundColor3 = theme.glow
            Library.tween(t41.glow, 0.18, { BackgroundTransparency = if flag3 then 0 else 1 })

        end

        t22.Text = t40.name
        t23.Text = t40.subtitle or ""
        Library.filter()
    end

    function Page:Section(s2, icon)
        self.n += 1

        local t40 = {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.card,
            BorderSizePixel = 0,
            LayoutOrder = self.n,
            Parent = self.scroll,
        }

        local v6 = Library.corner(8)
        local v13 = Library.stroke(theme.line, 0.25)
        local v14 = new("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder })
        local t41 = table.pack(Library.pad(0, 0, 0, 4))
        local t42 = { v6, v13, v14, table.unpack(t41, 1, t41.n) }

        local v15 = new("Frame", t40, t42)

        local parent12 = new(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 0, Parent = v15 }
        )

        local t43 = Library.icon(parent12, icon or "star", theme.accent, (UDim2.new(0, 12, 0, 8)))
        t43.Size = UDim2.new(0, 14, 0, 14)

        Library.themedBy(function()
            Library.paintIcon(t43, theme.accent)
        end)

        Library.text({
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 32, 0, 1),
            Text = string.upper(s2),
            Font = fonts.mono,
            TextSize = 10,
            TextColor3 = theme.dim,
            Parent = parent12,
        })

        local card = { inst = v15, rows = {}, fits = {}, n = 0, title = s2:lower() }
        self.cards[#self.cards + 1] = card
        self.card = card
        AddToColumns(self, card)
        AddLockTarget(card, parent12, self, s2)
        return card
    end

    local function row(obj4, text, s2, n6)
        local card = obj4.card or obj4:Section(obj4.name)
        card.n += 2
        local t40 = new("Frame", {
            Size = UDim2.new(1, 0, 0, if s2 then n2 else n),
            BackgroundColor3 = theme.card,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = card.n,
            Parent = card.inst,
        })

        new("Frame", {
            Size = UDim2.new(1, -28, 0, 1),
            Position = UDim2.new(0, 14, 0, 0),
            BackgroundColor3 = theme.line,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Visible = #card.rows > 0,
            Parent = t40,
        })

        t40.MouseEnter:Connect(function()
            Library.tween(t40, 0.1, { BackgroundTransparency = 0, BackgroundColor3 = theme.lift })
        end)

        t40.MouseLeave:Connect(function()
            Library.tween(t40, 0.1, { BackgroundTransparency = 1 })
        end)

        local text2 = Library.text
        local n7 = if s2 then 8 else (n - 15) / 2
        local Title = text2({
            Size = UDim2.new(1, -(n6 + 30), 0, 15),
            Position = UDim2.fromOffset(14, n7),
            Text = text,
            Font = fonts.mid,
            TextSize = 13,
            TextColor3 = theme.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = t40,
        })

        local Note
        if s2 then
            Note = Library.text({
                Size = UDim2.new(1, -(n6 + 30), 0, 14),
                Position = UDim2.new(0, 14, 0, 25),
                Text = s2,
                Font = fonts.body,
                TextSize = 11,
                TextColor3 = theme.dim,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = t40,
            })
        end

        local v6 = new("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(n6, if flag then 32 else 26),
            BackgroundTransparency = 1,
            Parent = t40,
        })
        -- In a narrow column wide controls sit under their label and long descriptions wrap.
        local function Fit(Width)
            local Under = Width ~= nil and Width - n6 < 160
            local Side = if Under then 28 else n6 + 30
            local High = if flag then 32 else 26
            local Extra = 0
            Title.Size = UDim2.new(1, -Side, 0, 15)
            if Note then
                if Width then
                    local Bounds = Vector2.new(Width - Side - 2, 1000)
                    local Text = game:GetService("TextService"):GetTextSize(s2, 11, fonts.body, Bounds)
                    Extra = math.max(math.ceil(Text.Y) - 14, 0)
                end
                Note.TextWrapped = Width ~= nil
                Note.Size = UDim2.new(1, -Side, 0, 14 + Extra)
            end
            t40.Size = UDim2.new(1, 0, 0, (if s2 then n2 else n) + Extra + (if Under then High + 8 else 0))
            v6.AnchorPoint = Vector2.new(1, if Under then 1 else 0.5)
            v6.Position = if Under then UDim2.new(1, -14, 1, -8) else UDim2.new(1, -12, 0.5, 0)
            v6.Size = if Under then UDim2.new(1, -28, 0, High) else UDim2.fromOffset(n6, High)
        end
        if card.fits then
            table.insert(card.fits, Fit)
            if card.width then
                Fit(card.width)
            end
        end
        local t41 = { inst = t40, q = (text .. " " .. (s2 or "")):lower(), card = card }
        card.rows[#card.rows + 1] = t41
        local State = AddLockTarget(t40, t40, card, text)
        State.Row = t41
        return t40, v6, t41
    end

    Page._row = row
    Library.toggles = {}
    Library.binding = nil

    local function KeyName(key)
        if key == nil or key == false or key == "None" or key == "" then
            return nil
        end
        local Name = if typeof(key) == "EnumItem" then key.Name else tostring(key)
        assert(Enum.KeyCode[Name] and Name ~= "Unknown", "Invalid keyboard key: " .. Name)
        return Name
    end

    local function DisplayKey(key)
        return key and key:gsub("^Left", "L"):gsub("^Right", "R") or "None"
    end

    function Library.setMenuKeybind(key)
        Settings.menuKeybind = KeyName(key)
        for Flag, Assigned in pairs(Config.Keybinds) do
            if Assigned == Settings.menuKeybind then
                Config.Keybinds[Flag] = nil
            end
        end
        Library.refresh()
        SaveCallback()
    end

    function Library.getMenuKeybind()
        return Settings.menuKeybind
    end

    function Library.setKeybind(flag, key)
        local Name = KeyName(key)
        assert(not Name or Name ~= Settings.menuKeybind, "That key is assigned to the menu")
        if Name then
            for Other, Assigned in pairs(Config.Keybinds) do
                if Other ~= flag and Assigned == Name then
                    Config.Keybinds[Other] = nil
                end
            end
        end
        Config.Keybinds[flag] = Name
        Library.refresh()
        SaveCallback()
    end

    local KeybindList = new("Frame", {
        Name = "Keybinds",
        Size = UDim2.fromOffset(224, 0),
        Position = UDim2.new(1, -240, 0, 16),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.card,
        Visible = false,
        ZIndex = 100,
        Parent = obj,
    }, {
        Library.corner(9),
        Library.stroke(theme.line, 0),
        Library.pad(10),
        new("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    local KeybindHeader = new("Frame", {
        Active = true,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        LayoutOrder = 0,
        ZIndex = 101,
        Parent = KeybindList,
    })
    local KeybindIcon = Library.icon(KeybindHeader, "target", theme.accent, UDim2.fromOffset(1, 4))
    Library.text({
        Size = UDim2.new(1, -26, 1, 0),
        Position = UDim2.fromOffset(25, 0),
        Text = "KEYBINDS",
        Font = fonts.mono,
        TextSize = 10,
        TextColor3 = theme.dim,
        ZIndex = 102,
        Parent = KeybindHeader,
    })
    local KeybindBody = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        ZIndex = 101,
        Parent = KeybindList,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local KeybindRows = {}
    Library.KeybindFrame = KeybindList
    Library.draggable(KeybindHeader, KeybindList)

    function Library.setKeybindListVisible(visible)
        KeybindList.Visible = visible == true
        Config.__NeptuneSettings_ShowKeybinds = KeybindList.Visible
        if Library.updateKeybindList then
            Library.updateKeybindList()
        end
    end

    function Library.updateKeybindList()
        local function Row(Id, Label, Key, Active, Order)
            local Item = KeybindRows[Id]
            if not Item then
                local Frame = new("Frame", {
                    Name = Id,
                    Size = UDim2.new(1, 0, 0, 26),
                    BackgroundTransparency = 1,
                    ZIndex = 102,
                    Parent = KeybindBody,
                })
                local Dot = new("Frame", {
                    Size = UDim2.fromOffset(5, 5),
                    Position = UDim2.new(0, 1, 0.5, -2),
                    ZIndex = 103,
                    Parent = Frame,
                }, { Library.corner(3) })
                local Text = Library.text({
                    Size = UDim2.new(1, -88, 1, 0),
                    Position = UDim2.fromOffset(15, 0),
                    Text = "",
                    Font = fonts.body,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ZIndex = 103,
                    Parent = Frame,
                })
                local Pill = new("Frame", {
                    Size = UDim2.fromOffset(68, 22),
                    Position = UDim2.new(1, -68, 0.5, -11),
                    BackgroundColor3 = theme.lift,
                    ZIndex = 103,
                    Parent = Frame,
                }, { Library.corner(5) })
                local KeyText = Library.text({
                    Size = UDim2.fromScale(1, 1),
                    Text = "",
                    Font = fonts.mono,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 104,
                    Parent = Pill,
                })
                Item = { Frame = Frame, Dot = Dot, Text = Text, Key = KeyText }
                KeybindRows[Id] = Item
            end
            Item.Frame.LayoutOrder = Order
            Item.Text.Text = Label
            Item.Text.TextColor3 = if Active then theme.text else theme.dim
            Item.Dot.BackgroundColor3 = if Active then theme.glow else theme.mute
            Item.Key.Text = DisplayKey(Key)
            Item.Key.TextColor3 = theme.text
        end
        local Present = { __menu = true }
        Row("__menu", "Menu", Settings.menuKeybind, Settings.menuKeybind ~= nil, 0)
        local Flags = {}
        for Flag in pairs(Config.Keybinds) do
            table.insert(Flags, Flag)
        end
        table.sort(Flags)
        for Index, Flag in ipairs(Flags) do
            Present[Flag] = true
            local Toggle = Library.toggles[Flag]
            Row(Flag, Toggle and Toggle.label or Flag, Config.Keybinds[Flag], Config[Flag] == true, Index)
        end
        for Id, Item in pairs(KeybindRows) do
            if not Present[Id] then
                Item.Frame:Destroy()
                KeybindRows[Id] = nil
            end
        end
        Library.paintIcon(KeybindIcon, theme.accent)
    end
    Library.themedBy(Library.updateKeybindList)

    -- Capture is handled before menu/toggle shortcuts, so assigning a key cannot trigger it.
    TrackConnection(UserInputService.InputBegan:Connect(function(Input, Processed)
        if Input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local Name = Input.KeyCode.Name
        if Library.binding then
            local Binding = Library.binding
            Library.binding = nil
            if Name ~= "Escape" and Name ~= "Unknown" then
                local Key = if Name == "Backspace" then nil else Name
                if Binding.menu then
                    Library.setMenuKeybind(Key)
                elseif Key and Key == Settings.menuKeybind then
                    Library.notify("Keybind", "Choose a different key; this one opens the menu.")
                else
                    Library.setKeybind(Binding.flag, Key)
                end
            end
            Library.refresh()
            return
        end
        if UserInputService:GetFocusedTextBox() then
            return
        end
        if Name == Settings.menuKeybind then
            Library.setVisible(not parent.Visible)
            return
        end
        if Processed then
            return
        end
        for Flag, Key in pairs(Config.Keybinds) do
            if Name == Key and Library.toggles[Flag] and not Library.isLocked(Library.toggles[Flag]) then
                Library.toggles[Flag]:Set(not Config[Flag])
            end
        end
    end))

    function Page:MenuKeybind(label)
        local Row, Holder = self:_row(label or "Menu keybind", "Click the key to change it", 100)
        local Button = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = theme.lift,
            Text = "",
            Font = fonts.mono,
            TextSize = 11,
            TextColor3 = theme.text,
            ZIndex = 5,
            Parent = Holder,
        }, { Library.corner(5) })
        Library.themedBy(function()
            Button.Text = if Library.binding and Library.binding.menu
                then "Press a key..."
                else DisplayKey(Settings.menuKeybind)
        end)
        Button.Activated:Connect(function()
            if LockNotice(Row) then
                return
            end
            Library.binding = { menu = true, Target = Row }
            Library.refresh()
        end)
        Library.refresh()
        local Control = {
            Set = function(_, Key)
                Library.setMenuKeybind(Key)
            end,
            Get = function()
                return Settings.menuKeybind
            end,
            Button = Button,
        }
        BindLockTarget(Control, Row)
        return Control
    end

    function Page:Toggle(label, flag, description, callback, showKeybind)
        local Options
        if type(label) == "table" then
            Options = label
            label = Options.Name or Options.Text or "Toggle"
            flag = Options.Flag or label
            description, callback = Options.Description, Options.Callback
            showKeybind = Options.Keybind ~= nil and Options.Keybind ~= false
            if rawget(Config, flag) == nil then
                Config[flag] = Options.Default == true
            end
            if showKeybind and Options.Keybind ~= true then
                Library.setKeybind(flag, Options.Keybind)
            end
        end
        assert(type(flag) == "string", "Toggle needs a flag")
        Config[flag] = Config[flag] == true
        local Width = if showKeybind then 116 else 38
        local Row, Holder = self:_row(label, description, Width)
        Holder.ZIndex = 4
        -- Checkbox: flat dark square when off, solid cyan with a check when on.
        local Switch = new("TextButton", {
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new(1, -16, 0.5, -8),
            BackgroundColor3 = theme.fill,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = Holder,
        }, { Library.corner(4) })
        local SwitchStroke = Library.stroke(theme.line, 0)
        SwitchStroke.Parent = Switch
        -- Static soft glow that fades out with distance; shown only when checked.
        local SwitchBloom = Library.glowBloom(Switch, 7, 6, true, 4)
        local Knob = new("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "\u{2713}",
            Font = fonts.title,
            TextSize = 13,
            TextColor3 = theme.ink,
            TextTransparency = 1,
            ZIndex = 6,
            Parent = Switch,
        })
        local Control = { label = label, Flag = flag, Kind = "Toggle", Callback = callback, Row = Row }
        local function Render()
            local Enabled = Config[flag]
            Control.Value = Enabled
            Switch.BackgroundColor3 = if Enabled then theme.glow else theme.fill
            SwitchStroke.Color = if Enabled then theme.glow else theme.line
            Knob.TextTransparency = if Enabled then 0 else 1
            SwitchBloom.Active = Enabled
        end
        function Control:Set(Value, Silent)
            Config[flag] = Value == true
            Render()
            Library.updateKeybindList()
            SaveCallback()
            if callback and not Silent then
                task.spawn(callback, Config[flag])
            end
        end
        function Control:Get()
            return Config[flag]
        end
        function Control:SetKeybind(Key)
            Library.setKeybind(flag, Key)
        end
        local function Click()
            if LockNotice(Row) then
                return
            end
            Control:Set(not Config[flag])
        end
        Switch.Activated:Connect(Click)
        -- The label hit area stops BEFORE the controls; it cannot cover the key button.
        local LabelHit = new("TextButton", {
            Size = UDim2.new(1, -(Width + 24), 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 2,
            Parent = Row,
        })
        LabelHit.Activated:Connect(Click)
        if showKeybind then
            local KeyButton = new("TextButton", {
                Size = UDim2.fromOffset(72, 20),
                Position = UDim2.new(0, 0, 0.5, -10),
                BackgroundColor3 = theme.lift,
                Text = "",
                Font = fonts.mono,
                TextSize = 10,
                TextColor3 = theme.text,
                ZIndex = 5,
                Parent = Holder,
            }, { Library.corner(5) })
            Library.themedBy(function()
                KeyButton.Text = if Library.binding and Library.binding.flag == flag
                    then "Press key"
                    else DisplayKey(Config.Keybinds[flag])
            end)
            KeyButton.Activated:Connect(function()
                if LockNotice(Row) then
                    return
                end
                Library.binding = { flag = flag, Target = Row }
                Library.refresh()
            end)
            Control.KeyButton = KeyButton
        end
        Library.toggles[flag] = Control
        Library.themedBy(Render)
        Library.refresh()
        return Register(flag, Control, Options)
    end

    function Library.setToggle(v6, v13)
        if Library.toggles then
            local toggle = Library.toggles[v6]

            if toggle then
                if toggle.Set then
                    toggle:Set(if v13 then true else false)
                    return
                end

                Config[v6] = if v13 then true else false
                return
            end
        end

        Config[v6] = if v13 then true else false
    end

    function Page:Slider(v6, flag3, min, max, step, s2, desc, cb)
        local Options
        if type(v6) == "table" then
            Options = v6
            v6, flag3 =
                Options.Name or Options.Text or "Slider",
                Options.Flag or Options.Name or Options.Text or "Slider"
            min, max, step = Options.Min or 0, Options.Max or 100, Options.Step or 1
            s2, desc, cb = Options.Suffix or "", Options.Description, Options.Callback
            if rawget(Config, flag3) == nil then
                Config[flag3] = Options.Default or min
            end
        end
        assert(max > min and step > 0, "Slider requires Max > Min and Step > 0")
        local v13, parent12 = self:_row(v6, desc, 168)

        local t40 = Library.text({
            Size = UDim2.new(0, 56, 1, 0),
            Text = "",
            Font = fonts.mono,
            TextSize = 10,
            TextColor3 = theme.dim,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = parent12,
        })

        local parent13 = new("Frame", {
            Size = UDim2.new(1, -66, 0, 3),
            Position = UDim2.new(0, 66, 0.5, -1),
            BackgroundColor3 = theme.fill,
            Parent = parent12,
        }, { Library.corner(2) })

        local t41 = new(
            "Frame",
            { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = theme.glow, Parent = parent13 },
            { Library.corner(2) }
        )

        local t42 = new("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = theme.glow,
            Parent = parent13,
        }, { Library.corner(6) })

        -- Flat look: solid cyan fill and knob on a thin dark track,
        -- with a static soft glow that fades out around both.
        Library.glowBloom(t41, 5, 5, true)
        Library.glowBloom(t42, 7, 6, true)
        Library.themedBy(function()
            t41.BackgroundColor3 = theme.glow
            t42.BackgroundColor3 = theme.glow
        end)

        local n6 = if step < 1 then if step < 0.1 then 2 else 1 else 0

        local function fn5(n7, flag4)
            local n8 = math.clamp((n7 - min) / (max - min), 0, 1)

            if flag4 then
                TweenService:Create(
                    t41,
                    TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.fromScale(n8, 1) }
                ):Play()

                TweenService:Create(
                    t42,
                    TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Position = UDim2.fromScale(n8, 0.5) }
                ):Play()
            else
                t41.Size = UDim2.fromScale(n8, 1)
                t42.Position = UDim2.fromScale(n8, 0.5)
            end

            local s3 = string.format("%." .. n6 .. "f", n7)

            t40.Text = s3 .. (s2 or "")
        end

        local function fn6(x)
            if Library.isLocked(v13) then
                return
            end
            local num = tonumber(
                string.format(
                    "%." .. n6 .. "f",
                    (
                        math.clamp(
                            math.floor(
                                (
                                    min
                                    + (max - min)
                                        * math.clamp(
                                            (x - parent13.AbsolutePosition.X)
                                                / math.max(parent13.AbsoluteSize.X, 1),
                                            0,
                                            1
                                        )
                                )
                                        / step
                                    + 0.5
                            ) * step,
                            min,
                            max
                        )
                    )
                )
            )
            if Config[flag3] == num then
                return
            end
            Config[flag3] = num
            fn5(num, false)
            SaveCallback()

            if cb then
                task.spawn(cb, num)
            end
        end

        local n7 = tonumber(Config[flag3]) or min
        Config[flag3] = math.clamp(n7, min, max)
        fn5(min, false)

        task.defer(function()
            fn5(Config[flag3], true)
        end)

        Library.themedBy(function()
            Config[flag3] = math.clamp(tonumber(Config[flag3]) or min, min, max)
            fn5(Config[flag3], true)
        end)

        local t43

        local t44 = new("TextButton", {
            Size = UDim2.new(1, -60, 1, 10),
            Position = UDim2.new(0, 60, 0, -5),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 3,
            Parent = parent12,
        })

        t44.MouseEnter:Connect(function()
            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 16, 0, 16) }
            ):Play()
        end)

        t44.MouseLeave:Connect(function()
            if t43 then
                return
            end

            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 12, 0, 12) }
            ):Play()
        end)

        t44.InputBegan:Connect(function(t45)
            if LockNotice(v13) then
                return
            end
            if t45.UserInputType ~= Enum.UserInputType.MouseButton1 then
                if t45.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
            end

            t43 = t45

            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 16, 0, 16) }
            ):Play()

            fn6(t45.Position.X)
        end)

        TrackConnection(UserInputService.InputChanged:Connect(function(t45)
            if not t43 then
                return
            end
            if t45 == t43 then
                fn6(t45.Position.X)
                return
            end

            if t43.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            if t45.UserInputType ~= Enum.UserInputType.MouseMovement then
                return
            end
            if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                fn6(t45.Position.X)
                return
            end
            t43 = nil

            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 12, 0, 12) }
            ):Play()
        end))

        TrackConnection(UserInputService.InputEnded:Connect(function(t45)
            if t45 ~= t43 and t45.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end

            local v14
            t43 = v14

            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 12, 0, 12) }
            ):Play()
        end))

        TrackConnection(UserInputService.WindowFocusReleased:Connect(function()
            t43 = nil

            TweenService:Create(
                t42,
                TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Size = UDim2.new(0, 12, 0, 12) }
            ):Play()
        end))
        return Register(flag3, {
            Kind = "Slider",
            Row = v13,
            Callback = cb,
            Get = function()
                return Config[flag3]
            end,
            Set = function(_, Value, Silent)
                Value = math.clamp(math.floor(Value / step + 0.5) * step, min, max)
                Config[flag3] = Value
                fn5(Value, true)
                SaveCallback()
                if cb and not Silent then
                    task.spawn(cb, Value)
                end
            end,
        }, Options)
    end

    function Page:Dropdown(v6, v13, t40, flag3, v14, v15)
        local Options
        if type(v6) == "table" then
            Options = v6
            v6, v13 =
                Options.Name or Options.Text or "Dropdown",
                Options.Flag or Options.Name or Options.Text or "Dropdown"
            t40, flag3, v14, v15 =
                Options.Values or {}, Options.Multi == true, Options.Description, Options.Callback
            if rawget(Config, v13) == nil then
                Config[v13] = Options.Default
            end
        end
        local v16, parent12, t41 = self:_row(v6, v14, 168)
        local card = t41.card

        local t42 = {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.lift,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 3,
            Parent = parent12,
        }

        local v17 = Library.corner(6)
        local t43 = table.pack(Library.stroke(theme.line, 0))
        local t44 = { v17, table.unpack(t43, 1, t43.n) }

        local parent13 = new("TextButton", t42, t44)

        local t45 = Library.text({
            Size = UDim2.new(1, -28, 1, 0),
            Position = UDim2.new(0, 9, 0, 0),
            Text = "",
            Font = fonts.body,
            TextSize = 12,
            TextColor3 = theme.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = parent13,
        })

        local parent14 = new("Frame", {
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(1, -18, 0.5, -5),
            BackgroundTransparency = 1,
            ZIndex = 3,
            Parent = parent13,
        })

        new("Frame", {
            Size = UDim2.new(0, 6, 0, 2),
            Position = UDim2.new(0, 0, 0, 4),
            Rotation = 45,
            BackgroundColor3 = theme.dim,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = parent14,
        })

        new("Frame", {
            Size = UDim2.new(0, 6, 0, 2),
            Position = UDim2.new(0, 4, 0, 4),
            Rotation = -45,
            BackgroundColor3 = theme.dim,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = parent14,
        })

        local t46 = {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = card.n + 1,
            Visible = false,
            Parent = card.inst,
        }

        local v18 = new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })
        local t48 = { v18, Library.pad(14, 14, 2, 8) }

        local t49 = new("Frame", t46, t48)
        t41.extra = t49

        local t50 = {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = theme.bg,
            PlaceholderText = "Filter...",
            PlaceholderColor3 = theme.mute,
            Text = "",
            ClearTextOnFocus = false,
            Font = fonts.body,
            TextSize = 12,
            TextColor3 = theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 0,
            Parent = t49,
        }

        local v19 = Library.corner(5)
        local v20 = Library.stroke(theme.line, 0)
        local t52 = { v19, v20, Library.pad(8, 8, 0, 0) }

        local obj4 = new("TextBox", t50, t52)

        if flag3 and type(Config[v13]) ~= "table" then
            Config[v13] = {}
        end

        local t53 = {}

        local function fn5()
            local t54 = if type(t40) == "function" then t40() or {} else t40

            local t55 = {}

            for _, v21 in ipairs(t54) do
                local n6 = #t55 + 1

                local t56 = if type(v21) == "table"
                    then v21 or { label = v21, value = v21 }
                    else { label = v21, value = v21 }

                t55[n6] = t56
            end

            return t55
        end

        local function hasany(val)
            if not flag3 then
                return Config[v13] == val
            end
            for _, v21 in ipairs(Config[v13]) do
                if v21 == val then
                    return true
                end
            end

            return false
        end

        local function fn6()
            if not flag3 then
                if Config[v13] ~= nil and Config[v13] ~= "" then
                    return (tostring(Config[v13]))
                end

                return "Select..."
            end
            local t54 = Config[v13]
            if #t54 == 0 then
                return "None"
            end

            if #t54 == 1 then
                local v21 = t54[1]
                if v21 then
                    return v21
                end
            end

            return #t54 .. " selected"
        end

        local function fn7()
            for _, t54 in ipairs(t53) do
                local val = hasany(t54.value)
                t54.box.BackgroundColor3 = if val then theme.glow else theme.bg
                t54.lbl.TextColor3 = if val then (theme.text or theme.dim) else theme.dim
                local text = ""

                if flag3 then
                    text = ""

                    if val then
                        local len = #Config[v13]
                        text = ""

                        if len > 1 then
                            text = ""

                            for k, v21 in ipairs(Config[v13]) do
                                if v21 == t54.value then
                                    text = tostring(k)
                                end
                            end
                        end
                    end
                end

                t54.idx.Text = text
            end

            t45.Text = fn6()
        end

        Library.themedBy(fn7)

        local function fn8()
            for _, t54 in ipairs(t53) do
                t54.btn:Destroy()
            end

            t53 = {}
            local n6

            for i, t54 in ipairs(fn5()) do
                local new3 = UDim2.new
                local v22 = flag

                if flag then
                    v22 = 32
                elseif not v22 then
                    v22 = 26
                end

                local t55 = new("TextButton", {
                    Size = new3(1, 0, 0, v22),
                    BackgroundColor3 = theme.lift,
                    BackgroundTransparency = 0.5,
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = i,
                    Parent = t49,
                }, { Library.corner(5) })

                local t56 = {
                    Size = UDim2.new(0, 10, 0, 10),
                    Position = UDim2.new(0, 9, 0.5, -5),
                    BackgroundColor3 = theme.bg,
                    Parent = t55,
                }

                local corner = Library.corner
                local v21 = flag3

                if flag3 then
                    v21 = 2
                elseif not v21 then
                    v21 = 5
                end

                local v23 = corner(v21)
                local t58 = { v23, Library.stroke(theme.line, 0) }

                local t59 = {
                    btn = t55,
                    box = new("Frame", t56, t58),
                    lbl = Library.text({
                        Size = UDim2.new(1, -54, 1, 0),
                        Position = UDim2.new(0, 27, 0, 0),
                        Text = t54.label,
                        Font = fonts.body,
                        TextSize = 12,
                        TextColor3 = theme.dim,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = t55,
                    }),
                    idx = Library.text({
                        Size = UDim2.new(0, 22, 1, 0),
                        Position = UDim2.new(1, -26, 0, 0),
                        Text = "",
                        Font = fonts.mono,
                        TextSize = 10,
                        TextColor3 = theme.mute,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Parent = t55,
                    }),
                    value = t54.value,
                    label = t54.label,
                }

                t53[#t53 + 1] = t59
                local mb1click = t55.MouseButton1Click
                n6 = 30711371

                mb1click:Connect(function()
                    if LockNotice(v16) then
                        return
                    end
                    if flag3 then
                        local vals = Config[v13]
                        local v24

                        for k, v25 in ipairs(vals) do
                            if v25 == t54.value then
                                v24 = k
                            end
                        end

                        if v24 then
                            table.remove(vals, v24)
                        else
                            vals[#vals + 1] = t54.value
                        end
                    else
                        Config[v13] = t54.value
                        t49.Visible = false
                        t41.extraOpen = false
                    end

                    fn7()
                    local n7 = n6 + 156662800
                    SaveCallback()
                    if v15 then
                        task.spawn(v15, Config[v13])
                    end
                end)
            end

            obj4.Visible = #t53 > 8
            fn7()
        end

        obj4:GetPropertyChangedSignal("Text"):Connect(function()
            local lower = obj4.Text:lower()

            for _, t54 in ipairs(t53) do
                local btn = t54.btn
                local visible = lower == "" or t54.label:lower():find(lower, 1, true) ~= nil

                btn.Visible = visible
            end
        end)

        parent13.MouseButton1Click:Connect(function()
            if LockNotice(v16) then
                return
            end
            t41.extraOpen = not t41.extraOpen
            t49.Visible = t41.extraOpen
            if t41.extraOpen then
                fn8()
            end
        end)

        t45.Text = fn6()

        local function Refresh()
            if t41.extraOpen then
                fn8()
                return
            end
            t45.Text = fn6()
        end
        return Register(v13, {
            Kind = "Dropdown",
            Row = v16,
            Multi = flag3,
            Callback = v15,
            Refresh = Refresh,
            Get = function()
                return Config[v13]
            end,
            Set = function(_, Value, Silent)
                Config[v13] = Value
                Refresh()
                SaveCallback()
                if v15 and not Silent then
                    task.spawn(v15, Value)
                end
            end,
        }, Options)
    end

    function Page:Input(v6, desc, placehol)
        local Options
        if type(v6) == "table" then
            Options = v6
            v6, desc, placehol =
                Options.Name or Options.Text or "Input", Options.Description, Options.Placeholder
        end
        local v13, parent12 = self:_row(v6, desc, 168)
        local ptext = placehol or ""
        local t40 = {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.lift,
            PlaceholderText = ptext,
            PlaceholderColor3 = theme.mute,
            Text = "",
            ClearTextOnFocus = false,
            Font = fonts.body,
            TextSize = 12,
            TextColor3 = theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = parent12,
        }
        local v14 = Library.corner(6)
        local v15 = Library.stroke(theme.line, 0)
        local t41 = table.pack(Library.pad(9, 9, 0, 0))
        local Textbox = new("TextBox", t40, { v14, v15, table.unpack(t41, 1, t41.n) })
        -- Grey border at rest; cyan only while typing.
        Textbox.Focused:Connect(function()
            Library.tween(v15, 0.12, { Color = theme.glow })
        end)
        Textbox.FocusLost:Connect(function()
            Library.tween(v15, 0.12, { Color = theme.line })
        end)
        local LockState = BindLockTarget(Textbox, v13)
        LockState.Textbox = Textbox
        LockState.TextEditable = Textbox.TextEditable
        RefreshLocks()
        if Options then
            local Flag = Options.Flag or Options.Name or Options.Text or "Input"
            Textbox.Text = tostring(Options.Default or "")
            Config[Flag] = Textbox.Text
            local Updating = false
            local LastText = Textbox.Text
            Register(Flag, {
                Kind = "Input",
                Row = v13,
                Callback = Options.Callback,
                Get = function()
                    return Textbox.Text
                end,
                Set = function(_, Value, Silent)
                    LastText = tostring(Value)
                    Updating = true
                    Textbox.Text = LastText
                    Updating = false
                    Config[Flag] = Textbox.Text
                    SaveCallback()
                    if Options.Callback and not Silent then
                        task.spawn(Options.Callback, Textbox.Text)
                    end
                end,
            }, Options)
            local function Changed()
                if Updating or Textbox.Text == LastText then
                    return
                end
                if Library.isLocked(Textbox) then
                    Updating = true
                    Textbox.Text = LastText
                    Updating = false
                    return
                end
                LastText = Textbox.Text
                Config[Flag] = Textbox.Text
                SaveCallback()
                if Options.Callback then
                    task.spawn(Options.Callback, Textbox.Text)
                end
            end
            if Options.Finished then
                TrackConnection(Textbox.FocusLost:Connect(Changed))
            else
                TrackConnection(Textbox:GetPropertyChangedSignal("Text"):Connect(Changed))
            end
        end
        return Textbox
    end

    local function ToColor(Value)
        if typeof(Value) == "Color3" then
            return Value
        end
        local Hex = type(Value) == "string" and Value:match("^%s*#?(%x%x%x%x%x%x)%s*$")
        return if Hex then Color3.fromHex(Hex) else nil
    end

    function Page:ColorPicker(Options)
        local Label = Options.Name or Options.Text or "Color"
        local Flag, Callback = Options.Flag or Label, Options.Callback
        local Row, Holder, Entry = self:_row(Label, Options.Description, 96)
        Config[Flag] = ToColor(Config[Flag]) or ToColor(Options.Default) or Color3.new(1, 1, 1)

        local Open = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = theme.lift,
            AutoButtonColor = false,
            Text = "",
            ZIndex = 3,
            Parent = Holder,
        }, { Library.corner(6), Library.stroke(theme.line, 0) })
        local Swatch = new("Frame", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 8, 0.5, -7),
            ZIndex = 3,
            Parent = Open,
        }, { Library.corner(4), Library.stroke(theme.line, 0) })
        local HexLabel = Library.text({
            Size = UDim2.new(1, -30, 1, 0),
            Position = UDim2.fromOffset(29, 0),
            Font = fonts.mono,
            TextSize = 11,
            TextColor3 = theme.text,
            ZIndex = 3,
            Parent = Open,
        })

        local Panel = new("Frame", {
            Size = UDim2.new(1, 0, 0, 146),
            BackgroundTransparency = 1,
            LayoutOrder = Entry.card.n + 1,
            Visible = false,
            Parent = Entry.card.inst,
        }, { Library.pad(14, 14, 4, 8) })
        Entry.extra = Panel

        local function Area(Size, Position)
            return new("TextButton", {
                Size = Size,
                Position = Position,
                BackgroundColor3 = Color3.new(1, 1, 1),
                AutoButtonColor = false,
                Text = "",
                Parent = Panel,
            }, { Library.corner(5) })
        end
        local function Shade(Parent, Color, Rotation, From, To)
            new("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color, Parent = Parent }, {
                Library.corner(5),
                new("UIGradient", { Rotation = Rotation, Transparency = NumberSequence.new(From, To) }),
            })
        end
        local Square = Area(UDim2.new(1, -26, 0, 100), UDim2.new())
        Shade(Square, Color3.new(1, 1, 1), 0, 0, 1)
        Shade(Square, Color3.new(0, 0, 0), 90, 1, 0)
        local Bar = Area(UDim2.fromOffset(16, 100), UDim2.new(1, -16, 0, 0))
        local Rainbow = {}
        for Index = 0, 6 do
            Rainbow[Index + 1] = ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV(Index / 6, 1, 1))
        end
        new("UIGradient", { Rotation = 90, Color = ColorSequence.new(Rainbow), Parent = Bar })
        local Dot = new("Frame", {
            Size = UDim2.fromOffset(10, 10),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = 2,
            Parent = Square,
        }, { Library.corner(5), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }) })
        local Mark = new("Frame", {
            Size = UDim2.new(1, 4, 0, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = Color3.new(1, 1, 1),
            ZIndex = 2,
            Parent = Bar,
        }, { Library.corner(2), new("UIStroke", { Color = theme.ink }) })
        local HexBox = new("TextBox", {
            Size = UDim2.new(1, 0, 0, 26),
            Position = UDim2.fromOffset(0, 108),
            BackgroundColor3 = theme.bg,
            PlaceholderText = "#FFFFFF",
            PlaceholderColor3 = theme.mute,
            ClearTextOnFocus = false,
            Font = fonts.mono,
            TextSize = 11,
            TextColor3 = theme.text,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Panel,
        }, { Library.corner(5), Library.stroke(theme.line, 0), Library.pad(8, 8, 0, 0) })

        local Hue, Sat, Val, Shown = 0, 0, 1, nil
        local function Render()
            local Color = Config[Flag]
            if Color ~= Shown then
                -- Greys have no hue and black has no saturation, so the markers stay where they are.
                local H, S, V = Color:ToHSV()
                Hue = if S > 0 and V > 0 then H else Hue
                Sat = if V > 0 then S else Sat
                Val, Shown = V, Color
            end
            Swatch.BackgroundColor3, Dot.BackgroundColor3 = Color, Color
            Square.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
            Dot.Position = UDim2.fromScale(Sat, 1 - Val)
            Mark.Position = UDim2.fromScale(0.5, Hue)
            HexLabel.Text = "#" .. Color:ToHex():upper()
            if not HexBox:IsFocused() then
                HexBox.Text = HexLabel.Text
            end
        end

        local Control = { Kind = "ColorPicker", Row = Row, Callback = Callback }
        function Control:Get()
            return Config[Flag]
        end
        function Control:Set(Value, Silent)
            Config[Flag] = assert(ToColor(Value), "Use a Color3 or a hex color")
            Render()
            SaveCallback()
            if Callback and not Silent then
                task.spawn(Callback, Config[Flag])
            end
        end

        local Drag, DragArea, Scroll
        local function Move(Input)
            if Library.isLocked(Row) then
                return
            end
            local Place = Vector2.new(Input.Position.X, Input.Position.Y) - DragArea.AbsolutePosition
            local X = math.clamp(Place.X / math.max(DragArea.AbsoluteSize.X, 1), 0, 1)
            local Y = math.clamp(Place.Y / math.max(DragArea.AbsoluteSize.Y, 1), 0, 1)
            if DragArea == Bar then
                Hue = Y
            else
                Sat, Val = X, 1 - Y
            end
            local Color = Color3.fromHSV(Hue, Sat, Val)
            Shown = Color
            if Color == Config[Flag] then
                Render()
            else
                Control:Set(Color)
            end
        end
        local function Stop()
            if Drag then
                Drag = nil
                if Scroll then
                    Scroll.ScrollingEnabled = true
                end
            end
        end
        for _, Target in ipairs({ Square, Bar }) do
            Target.InputBegan:Connect(function(Input)
                local Type = Input.UserInputType
                if Type ~= Enum.UserInputType.MouseButton1 and Type ~= Enum.UserInputType.Touch then
                    return
                end
                Drag, DragArea = Input, Target
                -- A finger on the picker must not scroll the page.
                Scroll = Panel:FindFirstAncestorWhichIsA("ScrollingFrame")
                if Scroll then
                    Scroll.ScrollingEnabled = false
                end
                Move(Input)
            end)
        end
        TrackConnection(UserInputService.InputChanged:Connect(function(Input)
            local Mouse = Drag and Drag.UserInputType == Enum.UserInputType.MouseButton1
            if Drag and (Input == Drag or Mouse and Input.UserInputType == Enum.UserInputType.MouseMovement) then
                Move(Input)
            end
        end))
        TrackConnection(UserInputService.InputEnded:Connect(function(Input)
            if Input == Drag or Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Stop()
            end
        end))
        TrackConnection(UserInputService.WindowFocusReleased:Connect(Stop))
        HexBox.FocusLost:Connect(function()
            local Color = ToColor(HexBox.Text)
            if Color and Color ~= Config[Flag] and not Library.isLocked(Row) then
                Control:Set(Color)
            else
                Render()
            end
        end)
        Open.Activated:Connect(function()
            if not LockNotice(Row) then
                Entry.extraOpen = not Entry.extraOpen
                Panel.Visible = Entry.extraOpen
            end
        end)
        Library.themedBy(Render)
        Render()
        return Register(Flag, Control, Options)
    end

    function Page:Button(v6, v13, s2, fn5)
        local Options
        if type(v6) == "table" then
            Options = v6
            v6, v13, s2, fn5 =
                Options.Name or Options.Text or "Button",
                Options.Description,
                Options.ButtonText or "Run",
                Options.Callback or Options.Func
        end
        local v14, parent12 = self:_row(v6, v13, 86)

        local text = s2 or "Run"
        local t40 = new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.glow,
            AutoButtonColor = false,
            Text = text,
            Font = fonts.mid,
            TextSize = 12,
            TextColor3 = theme.ink,
            ZIndex = 3,
            Parent = parent12,
        }, { Library.corner(6) })
        Library.themedBy(function()
            t40.BackgroundColor3 = theme.glow
        end)

        t40.MouseEnter:Connect(function()
            Library.tween(t40, 0.1, { BackgroundColor3 = theme.glowSoft })
        end)

        t40.MouseLeave:Connect(function()
            Library.tween(t40, 0.1, { BackgroundColor3 = theme.glow })
        end)

        t40.MouseButton1Click:Connect(function()
            if LockNotice(v14) then
                return
            end
            task.spawn(function()
                local ok, res = pcall(fn5)
                if ok then
                    return
                end
                Library.notify("Error", tostring(res))
            end)
        end)
        BindLockTarget(t40, v14)
        if Options and Options.Locked then
            Library.lock(t40, Options.LockMessage)
        end
        return t40
    end

    function Page:Info(s2)
        local card = self.card or self:Section(self.name)
        card.n += 2
        local text = Library.text
        local text2 = s2 or ""
        local t40 = text({
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = text2,
            RichText = true,
            TextWrapped = true,
            Font = fonts.body,
            TextSize = 12,
            LineHeight = 1.25,
            TextColor3 = theme.text,
            TextYAlignment = Enum.TextYAlignment.Top,
            LayoutOrder = card.n,
            Parent = card.inst,
        }, nil)

        Library.pad(14, 14, 6, 8).Parent = t40

        local rows = card.rows
        local n6 = #card.rows + 1
        local t41 = { inst = t40, q = tostring(s2 or ""):lower(), card = card }
        rows[n6] = t41

        return {
            Set = function(v6, v13)
                local v14 = v13
                SetIdentity()

                if v14 == nil or not v14 then
                    v14 = v6
                end

                if v14 ~= nil then
                    t40.Text = tostring(v14)
                end
            end,
            Label = t40,
        }
    end

    function Page:Tiles(t40, Options)
        local card
        if Options and Options.Standalone then
            EndColumns(self.scroll)
            self.n += 1
            card = {
                inst = new("Frame", {
                    Name = "StandaloneTiles",
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = self.n,
                    Parent = self.scroll,
                }, { new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) }),
                rows = {},
                n = 0,
                title = "",
            }
            self.cards[#self.cards + 1] = card
        else
            card = self.card or self:Section(self.name)
        end
        card.n += 2

        local t41 = {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = card.n,
            Parent = card.inst,
        }

        local v6 = new("UIGridLayout", {
            CellSize = UDim2.new(0.5, -6, 0, 46),
            CellPadding = UDim2.new(0, 8, 0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
        })

        local t42 = table.pack(Library.pad(12, 12, 2, 8))
        local t43 = { v6, table.unpack(t42, 1, t42.n) }

        local v13 = new("Frame", t41, t43)
        local t44 = {}

        for i, s2 in ipairs(t40) do
            local t45 = { BackgroundColor3 = theme.lift, LayoutOrder = i, Parent = v13 }
            local v14 = Library.corner(7)
            local t46 = table.pack(Library.stroke(theme.line, 0))
            local parent12 = new("Frame", t45, { v14, table.unpack(t46, 1, t46.n) })

            Library.text({
                Size = UDim2.new(1, -16, 0, 12),
                Position = UDim2.new(0, 10, 0, 7),
                Text = string.upper(s2),
                Font = fonts.mono,
                TextSize = 9,
                TextColor3 = theme.mute,
                Parent = parent12,
            })

            t44[s2] = Library.text({
                Size = UDim2.new(1, -16, 0, 18),
                Position = UDim2.new(0, 10, 0, 21),
                Text = "-",
                Font = fonts.title,
                TextSize = 15,
                TextColor3 = theme.text,
                TextTruncate = Enum.TextTruncate.AtEnd,
                RichText = true,
                Parent = parent12,
            })
        end

        card.rows[#card.rows + 1] = { inst = v13, q = table.concat(t40, " "):lower(), card = card }
        return t44
    end

    Library.Cfg = Config
    Library.pages = pages
    Library.accents = accents
    Library.theme = theme
    Library.fonts = fonts
    Library.screen = obj

    function Library.save(value)
        if type(value) == "function" then
            SaveCallback = value
        end
    end

    function Library.setStatus(s2)
        SetIdentity()
        if t21 then
            t21.Text = tostring(s2 or "")
        end
    end

    function Library.setStatusDot(v6)
        SetIdentity()

        if t20 then
            t20.BackgroundColor3 = v6 or theme.mute
        end
    end

    -- Configs are stored by explicit control flags, never by layout position.
    -- HOME TAB
    -- Builds a default Home page, the same way LoadSetting builds Settings:
    --   local Home = Library.page("Home", "Session overview", "star")
    --   local HomeView = Home:LoadHome({ Subtitle = "NEPTUNE HUB", Badge = "PREMIUM" })
    --   HomeView:Set("Level", 12) -- only for names listed in Options.Extra
    -- Options (all optional):
    --   GameName  override the game title (default: the place's name)
    --   Image     banner image (default: the place thumbnail)
    --   Subtitle  small text under the game name
    --   Badge     text in the pill under the player name (default: "MEMBER")
    --   Discord   invite code for the Join button (default: the Neptune server)
    --   ExtraTitle / Extra  a second tile section with your own stat names
    function Page:LoadHome(Options)
        if self.HomeView then
            return self.HomeView
        end
        Options = Options or {}
        local MarketplaceService = game:GetService("MarketplaceService")
        local StartedAt = os.clock()

        EndColumns(self.scroll)
        local function Order()
            self.n += 1
            return self.n
        end

        -- 1. Game banner: big image tile with the game name over a dark fade.
        local Banner = new("Frame", {
            Name = "HomeBanner",
            Size = UDim2.new(1, 0, 0, 132),
            BackgroundColor3 = theme.bg,
            ClipsDescendants = true,
            LayoutOrder = Order(),
            Parent = self.scroll,
        }, { Library.corner(8), Library.stroke(theme.line, 0.25) })
        local BannerImage = new("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = Options.Image or "",
            ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 0.15,
            Parent = Banner,
        }, { Library.corner(8) })
        if not Options.Image then
            -- The place itself often has no picture, so the game's own thumbnail is looked up.
            task.spawn(function()
                pcall(function()
                    local Url = "https://thumbnails.roblox.com/v1/games/multiget/thumbnails?countPerUniverse=1&defaults=true&size=768x432&format=Png&universeIds="
                    local Data = game:GetService("HttpService"):JSONDecode(game:HttpGet(Url .. game.GameId))
                    BannerImage.Image = "rbxassetid://" .. Data.data[1].thumbnails[1].targetId
                end)
            end)
        end
        new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 2,
            Parent = Banner,
        }, {
            Library.corner(8),
            new("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.85),
                    NumberSequenceKeypoint.new(0.55, 0.45),
                    NumberSequenceKeypoint.new(1, 0.05),
                }),
            }),
        })
        local GameIcon = new("ImageLabel", {
            Size = UDim2.fromOffset(34, 34),
            Position = UDim2.fromOffset(12, 12),
            BackgroundColor3 = theme.card,
            Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150",
            ZIndex = 3,
            Parent = Banner,
        }, { Library.corner(7), Library.stroke(theme.line, 0) })
        local GameTitle = Library.text({
            Size = UDim2.new(1, -24, 0, 26),
            Position = UDim2.new(0, 14, 1, -48),
            Text = Options.GameName or "Loading...",
            Font = fonts.title,
            TextSize = 22,
            TextColor3 = theme.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 3,
            Parent = Banner,
        })
        Library.text({
            Size = UDim2.new(1, -24, 0, 12),
            Position = UDim2.new(0, 15, 1, -22),
            Text = string.upper(Options.Subtitle or Settings.title or "Neptune"),
            Font = fonts.mono,
            TextSize = 9,
            TextColor3 = theme.glow,
            ZIndex = 3,
            Parent = Banner,
        })
        task.spawn(function()
            -- Prefer the current API; the legacy call is only a fallback.
            local Ok, Info = pcall(function()
                return MarketplaceService:GetProductInfoAsync(game.PlaceId, Enum.InfoType.Asset)
            end)
            if not Ok then
                Ok, Info = pcall(function()
                    return MarketplaceService:GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
                end)
            end
            if Library.Unloaded then
                return
            end
            if Ok and type(Info) == "table" then
                if not Options.GameName and Info.Name then
                    GameTitle.Text = Info.Name
                end
            elseif not Options.GameName then
                GameTitle.Text = "Unknown game"
            end
        end)

        -- 2. Player tile: avatar in a round bubble, names, badge and account info.
        local Player = new("Frame", {
            Name = "HomePlayer",
            Size = UDim2.new(1, 0, 0, 76),
            BackgroundColor3 = theme.card,
            LayoutOrder = Order(),
            Parent = self.scroll,
        }, {
            Library.corner(8),
            Library.stroke(theme.line, 0),
        })
        local Avatar = new("ImageLabel", {
            Size = UDim2.fromOffset(52, 52),
            Position = UDim2.new(0, 14, 0.5, -26),
            BackgroundColor3 = theme.bg,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150",
            ZIndex = 3,
            Parent = Player,
        }, {
            new("UICorner", { CornerRadius = UDim.new(1, 0) }),
            new("UIStroke", { Color = theme.glow, Thickness = 1, Transparency = 0.35 }),
        })
        Library.glowBloom(Avatar, 6, 5, true)
        Library.text({
            Size = UDim2.new(0.5, -80, 0, 18),
            Position = UDim2.fromOffset(78, 12),
            Text = LocalPlayer.DisplayName,
            Font = fonts.title,
            TextSize = 16,
            TextColor3 = theme.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = Player,
        })
        Library.text({
            Size = UDim2.new(0.5, -80, 0, 12),
            Position = UDim2.fromOffset(78, 31),
            Text = "@" .. LocalPlayer.Name,
            Font = fonts.body,
            TextSize = 11,
            TextColor3 = theme.dim,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = Player,
        })
        local Badge = new("Frame", {
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            Position = UDim2.fromOffset(78, 48),
            BackgroundColor3 = theme.lift,
            Parent = Player,
        }, {
            Library.corner(8),
            Library.pad(10, 10, 0, 0),
            new("UIStroke", {
                Color = theme.glow,
                Thickness = 1,
                Transparency = 0.5,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        })
        Library.text({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = string.upper(Options.Badge or "Member"),
            Font = fonts.mono,
            TextSize = 9,
            TextColor3 = theme.glow,
            Parent = Badge,
        })
        local function InfoLine(Label, Value, Y, Color)
            Library.text({
                Size = UDim2.new(0.5, -16, 0, 10),
                Position = UDim2.new(0.5, 0, 0, Y),
                Text = string.upper(Label),
                Font = fonts.mono,
                TextSize = 8,
                TextColor3 = theme.mute,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = Player,
            })
            return Library.text({
                Size = UDim2.new(0.5, -16, 0, 15),
                Position = UDim2.new(0.5, 0, 0, Y + 11),
                Text = Value,
                Font = fonts.mid,
                TextSize = 13,
                TextColor3 = Color or theme.text,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = Player,
            })
        end
        InfoLine("Account age", tostring(LocalPlayer.AccountAge) .. " days", 10)
        InfoLine("Status", "Active", 40, theme.glow)

        -- Discord tile. The button copies the invite and opens it in the Discord app if it is running.
        local Invite = Options.Discord or "neptune-hub"
        local Discord = new("Frame", {
            Name = "HomeDiscord",
            Size = UDim2.new(1, 0, 0, 50),
            BackgroundColor3 = theme.card,
            LayoutOrder = Order(),
            Parent = self.scroll,
        }, { Library.corner(8), Library.stroke(theme.line, 0) })
        new("ImageLabel", {
            Size = UDim2.fromOffset(20, 20),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = "rbxassetid://10367063073",
            ScaleType = Enum.ScaleType.Fit,
            Parent = new("Frame", {
                Name = "Icon",
                Size = UDim2.fromOffset(30, 30),
                Position = UDim2.fromOffset(12, 10),
                BackgroundColor3 = Color3.fromRGB(88, 101, 242),
                Parent = Discord,
            }, { Library.corner(7) }),
        })
        for Index, Line in ipairs({ "Discord", "Updates and support" }) do
            Library.text({
                Size = UDim2.new(1, -170, 0, 15),
                Position = UDim2.fromOffset(52, if Index == 1 then 10 else 26),
                Text = Line,
                Font = if Index == 1 then fonts.mid else fonts.body,
                TextSize = if Index == 1 then 13 else 11,
                TextColor3 = if Index == 1 then theme.text else theme.dim,
                Parent = Discord,
            })
        end
        local Join = new("TextButton", {
            Name = "Join",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.fromOffset(90, if flag then 32 else 26),
            BackgroundColor3 = Color3.fromRGB(88, 101, 242),
            Text = "Join",
            Font = fonts.mid,
            TextSize = 12,
            TextColor3 = Color3.new(1, 1, 1),
            Parent = Discord,
        }, { Library.corner(6) })
        Join.Activated:Connect(function()
            local Link = "https://discord.gg/" .. Invite
            local Copied = pcall(function()
                (setclipboard or toclipboard)(Link)
            end)
            Library.notify("Discord", if Copied then "Invite copied. Check your Discord app" else Link)
            local HttpService = game:GetService("HttpService")
            local Request = request or http_request or (syn and syn.request)
            for Port = 6463, 6472 do -- The Discord app listens on one of these.
                local Ok, Response = pcall(Request, {
                    Url = "http://127.0.0.1:" .. Port .. "/rpc?v=1",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                    Body = HttpService:JSONEncode({
                        cmd = "INVITE_BROWSER",
                        nonce = HttpService:GenerateGUID(false),
                        args = { code = Invite },
                    }),
                })
                if Ok and type(Response) == "table" and (Response.StatusCode or 0) > 0 then
                    break -- It answers once the invite popup is accepted or closed.
                end
            end
        end)

        -- 3. Session tiles with live values.
        self.card = nil
        self:Section("Session")
        local Stats = self:Tiles({ "Ping", "FPS", "Players", "Uptime", "Server age", "Executor" })

        local Executor = "Unknown"
        pcall(function()
            if identifyexecutor then
                Executor = tostring((identifyexecutor()))
            elseif getexecutorname then
                Executor = tostring((getexecutorname()))
            end
        end)
        Stats.Executor.Text = Executor

        local function Clock(Seconds)
            Seconds = math.floor(Seconds)
            local H, M, S = Seconds // 3600, (Seconds % 3600) // 60, Seconds % 60
            if H > 0 then
                return string.format("%dh %02dm %02ds", H, M, S)
            end
            return string.format("%dm %02ds", M, S)
        end

        local Frames, Elapsed = 0, 0
        TrackConnection(RunService.Heartbeat:Connect(function(Delta)
            Frames += 1
            Elapsed += Delta
            if Elapsed < 0.5 then
                return
            end
            local Fps = math.floor(Frames / Elapsed + 0.5)
            Frames, Elapsed = 0, 0
            local PingMs = 0
            pcall(function()
                PingMs = math.floor(LocalPlayer:GetNetworkPing() * 1000 + 0.5)
            end)
            Stats.Ping.Text = PingMs .. " ms"
            Stats.FPS.Text = tostring(Fps)
            Stats.Players.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
            Stats.Uptime.Text = Clock(os.clock() - StartedAt)
            Stats["Server age"].Text = Clock(workspace.DistributedGameTime)
        end))

        -- 4. Optional extra section for game-specific values.
        local Extra = {}
        if Options.Extra and #Options.Extra > 0 then
            self.card = nil
            self:Section(Options.ExtraTitle or "Character")
            Extra = self:Tiles(Options.Extra)
        end
        self.card = nil

        local View = { Stats = Stats, Extra = Extra, Banner = Banner, Player = Player }
        function View:Set(Name, Value)
            local Label = Extra[Name] or Stats[Name]
            if Label then
                Label.Text = tostring(Value)
            end
        end
        self.HomeView = View
        return View
    end

    function Page:LoadSetting(options)
        if self.SettingsManager then
            return self.SettingsManager
        end
        options = options or {}
        local HttpService = game:GetService("HttpService")
        local Folder = (options.Folder or "NeptuneUI"):gsub("\\", "/"):gsub("/+$", "")
        assert(
            #Folder > 0
                and #Folder <= 200
                and not Folder:find("..", 1, true)
                and not Folder:match("^/")
                and Folder:match("^[%w_ /%-]+$"),
            "Use a relative config folder"
        )
        local ConfigFolder = Folder .. "/Configs"
        local AutoloadPath = Folder .. "/Autoload.json"
        local Manager = {
            Folder = Folder,
            Available = type(readfile) == "function"
                and type(writefile) == "function"
                and type(isfolder) == "function"
                and type(makefolder) == "function",
        }
        self.SettingsManager = Manager
        Library.ConfigManager = Manager
        local Ignore = {}
        for _, Flag in ipairs(options.IgnoreFlags or {}) do
            Ignore[Flag] = true
        end

        local function Name(value)
            local Result = tostring(value or ""):match("^%s*(.-)%s*$"):gsub("%.json$", "")
            assert(
                #Result > 0 and #Result <= 64 and Result:match("^[%w_ %-]+$"),
                "Use 1-64 letters, numbers, spaces, underscores or hyphens for the config name"
            )
            return Result
        end
        local function FileExists(path)
            if type(isfile) == "function" then
                return isfile(path)
            end
            local Ok = pcall(readfile, path)
            return Ok
        end
        local function EnsureFolders()
            assert(Manager.Available, "Config files are not supported by this executor")
            local Current = ""
            for Part in (ConfigFolder .. "/"):gmatch("([^/]+)/") do
                Current = if Current == "" then Part else Current .. "/" .. Part
                if not isfolder(Current) then
                    makefolder(Current)
                end
            end
        end
        local function Run(callback)
            local Ok, Result = pcall(callback)
            if Ok then
                if Manager._RefreshUI then
                    Manager._RefreshUI()
                end
                return true, Result
            end
            return false, tostring(Result)
        end
        local function ConfigPath(name)
            return ConfigFolder .. "/" .. Name(name) .. ".json"
        end
        -- "Save text boxes" also keeps text boxes the script itself leaves out (Save = false).
        local SaveText = "__NeptuneSettings_SaveText"
        local function Included(flag, control, text)
            local Saved = control.Save ~= false or (text and control.Kind == "Input")
            return Saved and not Ignore[flag] and not flag:match("^__NeptuneSettings_")
        end
        local function Read(path)
            assert(Manager.Available, "Config files are not supported by this executor")
            assert(FileExists(path), "Config file not found")
            local Data = HttpService:JSONDecode(readfile(path))
            assert(type(Data) == "table", "Invalid config file")
            return Data
        end

        function Manager:List()
            if not self.Available or type(listfiles) ~= "function" or not isfolder(ConfigFolder) then
                return {}
            end
            local Ok, Files = pcall(listfiles, ConfigFolder)
            if not Ok or type(Files) ~= "table" then
                return {}
            end
            local Names, Seen = {}, {}
            for _, Path in ipairs(Files) do
                local Entry = Path:gsub("\\", "/"):match("([^/]+)%.json$")
                if Entry and not Seen[Entry] then
                    Seen[Entry] = true
                    table.insert(Names, Entry)
                end
            end
            table.sort(Names)
            return Names
        end

        function Manager:Save(name)
            return Run(function()
                local Path = ConfigPath(name)
                local Values, Keys, Unset = {}, {}, {}
                for Flag, Control in pairs(Library.controls) do
                    if Included(Flag, Control, Config[SaveText]) then
                        local Value = Control:Get()
                        if Control.Kind == "ColorPicker" then
                            Value = "#" .. Value:ToHex()
                        end
                        if Value == nil then
                            table.insert(Unset, Flag)
                        else
                            Values[Flag] = Value
                        end
                    end
                end
                for Flag, Key in pairs(Config.Keybinds) do
                    local Control = Library.controls[Flag]
                    if Control and Included(Flag, Control) then
                        Keys[Flag] = Key
                    end
                end
                local Encoded = HttpService:JSONEncode({
                    Version = 1,
                    Values = Values,
                    Unset = Unset,
                    Keybinds = Keys,
                    MenuKeybind = Settings.menuKeybind or false,
                    Accent = Settings.accent,
                    ShowKeybinds = KeybindList.Visible,
                    SaveText = Config[SaveText],
                })
                EnsureFolders()
                writefile(Path, Encoded)
                self.CurrentConfig = Name(name)
                return "Saved " .. Name(name)
            end)
        end

        function Manager:Load(name)
            return Run(function()
                local Data = Read(ConfigPath(name))
                assert(
                    Data.Version == 1 and type(Data.Values) == "table" and type(Data.Keybinds) == "table",
                    "Unsupported config format"
                )
                local MenuKey = KeyName(Data.MenuKeybind)
                assert(type(Data.Accent) == "string" and accents[Data.Accent], "Invalid config accent")
                assert(type(Data.ShowKeybinds) == "boolean", "Invalid keybind-list setting")
                -- Configs from before this setting keep the current choice.
                local Text = if Data.SaveText == nil then Config[SaveText] else Data.SaveText
                assert(type(Text) == "boolean", "Invalid text box setting")
                local Keys = {}
                for Flag, Key in pairs(Data.Keybinds) do
                    assert(type(Flag) == "string", "Invalid keybind flag")
                    Keys[Flag] = KeyName(Key)
                end
                local Pending = {}
                assert(Data.Unset == nil or type(Data.Unset) == "table", "Invalid empty-selection list")
                for _, Flag in ipairs(Data.Unset or {}) do
                    assert(type(Flag) == "string", "Invalid empty-selection flag")
                    local Control = Library.controls[Flag]
                    if
                        Control
                        and Included(Flag, Control)
                        and Control.Kind == "Dropdown"
                        and not Control.Multi
                    then
                        table.insert(Pending, { Control = Control })
                    end
                end
                for Flag, Value in pairs(Data.Values) do
                    local Control = Library.controls[Flag]
                    if Control and Included(Flag, Control, Text) then
                        if Control.Kind == "Toggle" then
                            assert(type(Value) == "boolean", "Invalid toggle value")
                        elseif Control.Kind == "Slider" then
                            assert(
                                type(Value) == "number" and Value == Value and math.abs(Value) < math.huge,
                                "Invalid slider value"
                            )
                        elseif Control.Kind == "Input" then
                            assert(type(Value) == "string", "Invalid input value")
                        elseif Control.Kind == "ColorPicker" then
                            Value = assert(ToColor(Value), "Invalid color value")
                        elseif Control.Multi then
                            assert(type(Value) == "table", "Invalid multi-dropdown value")
                            for Index, Entry in pairs(Value) do
                                assert(
                                    type(Index) == "number"
                                        and Index % 1 == 0
                                        and Index >= 1
                                        and Index <= #Value
                                        and (
                                            type(Entry) == "string"
                                            or type(Entry) == "number"
                                            or type(Entry) == "boolean"
                                        ),
                                    "Invalid multi-dropdown entry"
                                )
                            end
                        else
                            assert(
                                type(Value) == "string" or type(Value) == "number" or type(Value) == "boolean",
                                "Invalid dropdown value"
                            )
                        end
                        table.insert(Pending, { Control = Control, Value = Value })
                    end
                end
                Library.setToggle(SaveText, Text)
                -- Restore every value before dispatching user callbacks.
                for _, Entry in ipairs(Pending) do
                    Entry.Control:Set(Entry.Value, true)
                end
                for Flag, Control in pairs(Library.controls) do
                    if Included(Flag, Control) then
                        Config.Keybinds[Flag] = nil
                    end
                end
                Library.setMenuKeybind(MenuKey)
                local Flags = {}
                for Flag in pairs(Keys) do
                    table.insert(Flags, Flag)
                end
                table.sort(Flags)
                for _, Flag in ipairs(Flags) do
                    local Control = Library.controls[Flag]
                    if Control and Included(Flag, Control) and Keys[Flag] ~= MenuKey then
                        Library.setKeybind(Flag, Keys[Flag])
                    end
                end
                Config.__NeptuneSettings_Accent = Data.Accent
                Library.setAccent(Data.Accent)
                Library.setKeybindListVisible(Data.ShowKeybinds)
                Library.refresh()
                self.LastLoaded = Name(name)
                self.CurrentConfig = self.LastLoaded
                for _, Entry in ipairs(Pending) do
                    if Entry.Control.Callback then
                        task.spawn(Entry.Control.Callback, Entry.Control:Get())
                    end
                end
                Library.setStatus("Loaded " .. self.LastLoaded)
                return "Loaded " .. self.LastLoaded
            end)
        end

        function Manager:GetAutoload()
            if not self.Available then
                return nil
            end
            local Ok, Data = pcall(Read, AutoloadPath)
            if not Ok then
                return nil
            end
            local Valid, Result = pcall(Name, Data.Name)
            return if Valid then Result else nil
        end

        function Manager:SetAutoload(name)
            return Run(function()
                local ValidName = Name(name)
                assert(
                    self.Available and FileExists(ConfigPath(ValidName)),
                    "Save this config before selecting autoload"
                )
                EnsureFolders()
                writefile(AutoloadPath, HttpService:JSONEncode({ Name = ValidName }))
                return "Autoload: " .. ValidName
            end)
        end

        function Manager:ClearAutoload()
            return Run(function()
                assert(self.Available, "Config files are not supported by this executor")
                -- A null marker works even when the executor has no delfile.
                EnsureFolders()
                writefile(AutoloadPath, HttpService:JSONEncode({ Disabled = true }))
                return "Autoload disabled"
            end)
        end

        function Manager:LoadAutoload()
            local Auto = self:GetAutoload()
            if not Auto then
                return false, "No autoload config selected"
            end
            return self:Load(Auto)
        end

        function Manager:Delete(name)
            return Run(function()
                local Path = ConfigPath(name)
                assert(self.Available and FileExists(Path), "Config file not found")
                assert(type(delfile) == "function", "Deleting configs is not supported by this executor")
                if self:GetAutoload() == Name(name) then
                    local Ok, Message = self:ClearAutoload()
                    assert(Ok, Message)
                end
                delfile(Path)
                if self.CurrentConfig == Name(name) then
                    self.CurrentConfig = nil
                end
                return "Deleted " .. Name(name)
            end)
        end

        self:Section("Interface")
        self:MenuKeybind()
        self:Toggle({
            Name = "Show keybinds",
            Flag = "__NeptuneSettings_ShowKeybinds",
            Save = false,
            Default = KeybindList.Visible,
            Callback = Library.setKeybindListVisible,
        })
        self:Dropdown({
            Name = "Accent",
            Flag = "__NeptuneSettings_Accent",
            Save = false,
            Default = Settings.accent,
            Values = { "White", "Red", "Blue", "Purple", "Gold", "Cyan", "BloxFruits", "Haki" },
            Callback = Library.setAccent,
        })
        self:Section("Configurations")
        local NameInput = self:Input({
            Name = "Config name",
            Flag = "__NeptuneSettings_Name",
            Default = "Default",
            Placeholder = "My config",
            Save = false,
        })
        local SavedDropdown = self:Dropdown({
            Name = "Saved configs",
            Flag = "__NeptuneSettings_Selected",
            Default = "",
            Values = function()
                return Manager:List()
            end,
            Save = false,
            Callback = function(Value)
                NameInput.Text = Value
            end,
        })
        self:Toggle({ Name = "Save text boxes", Flag = SaveText, Save = false })
        local Status = self:Info("")
        local DisplayedConfig
        local function UpdateStatus()
            if Manager.CurrentConfig ~= DisplayedConfig then
                DisplayedConfig = Manager.CurrentConfig
                if DisplayedConfig then
                    NameInput.Text = DisplayedConfig
                end
                SavedDropdown:Set(DisplayedConfig or "", true)
            end
            Status:Set(
                if Manager.Available
                    then "Autoload: " .. (Manager:GetAutoload() or "None")
                    else "This executor does not support config file storage."
            )
            SavedDropdown.Refresh()
        end
        Manager._RefreshUI = UpdateStatus
        local function Action(method)
            local Ok, Message = method(Manager, NameInput.Text)
            Library.notify(if Ok then "Config" else "Config error", Message)
            UpdateStatus()
        end
        -- Compact groups are local to settings; ordinary Tab:Button keeps its layout.
        local function ActionGroup(Label, Items)
            local _, Holder, SearchRow = self:_row(Label, nil, 228)
            for Index, Item in ipairs(Items) do
                local Method = Item[2]
                SearchRow.q ..= " " .. Item[1]:lower()
                local Button = new("TextButton", {
                    Name = Item[1]:gsub(" ", "") .. "ConfigAction",
                    Size = UDim2.new(1 / #Items, -6 * (#Items - 1) / #Items, 1, 0),
                    Position = UDim2.new((Index - 1) / #Items, 6 * (Index - 1) / #Items, 0, 0),
                    BackgroundColor3 = theme.fill,
                    AutoButtonColor = false,
                    Text = Item[1],
                    Font = fonts.mid,
                    TextSize = 11,
                    TextColor3 = theme.text,
                    ZIndex = 3,
                    Parent = Holder,
                }, { Library.corner(5) })
                Library.themedBy(function()
                    Button.BackgroundColor3 = theme.fill
                    Button.TextColor3 = theme.text
                end)
                Button.MouseEnter:Connect(function()
                    Library.tween(Button, 0.1, { BackgroundColor3 = theme.lift })
                end)
                Button.MouseLeave:Connect(function()
                    Library.tween(Button, 0.1, { BackgroundColor3 = theme.fill })
                end)
                Button.Activated:Connect(function()
                    if LockNotice(SearchRow.inst) then
                        return
                    end
                    Action(Method)
                end)
            end
        end
        ActionGroup("Config actions", {
            { "Save", Manager.Save },
            { "Load", Manager.Load },
            { "Delete", Manager.Delete },
        })
        ActionGroup("Autoload", {
            { "Use selected", Manager.SetAutoload },
            { "Clear", Manager.ClearAutoload },
        })
        self:Section("Library")
        self:Button({ Name = "Unload", ButtonText = "Unload", Callback = Library.destroy })
        UpdateStatus()
        if options.AutoLoad ~= false then
            task.defer(function()
                if Library.Unloaded then
                    return
                end
                local Selected = Manager:GetAutoload()
                if Selected then
                    local Ok, Message = Manager:Load(Selected)
                    Library.notify(if Ok then "Autoload" else "Autoload error", Message)
                    UpdateStatus()
                end
            end)
        end
        return Manager
    end

    function Library.LoadAutoloadConfig()
        if not Library.ConfigManager then
            return false, "Call Tab:LoadSetting() first"
        end
        return Library.ConfigManager:LoadAutoload()
    end

    function Library.connect(signal, callback)
        local Connection = signal:Connect(callback)
        TrackConnection(Connection)
        return Connection
    end

    function Library.onUnload(callback)
        table.insert(UnloadCallbacks, callback)
    end

    function Library.destroy()
        if Library.Unloaded then
            return
        end
        Library.Unloaded = true
        Library.binding = nil
        for _, Connection in ipairs(Connections) do
            pcall(function()
                Connection:Disconnect()
            end)
        end
        table.clear(Connections)
        for _, Callback in ipairs(UnloadCallbacks) do
            pcall(Callback)
        end
        table.clear(UnloadCallbacks)
        table.clear(Library.themed)
        table.clear(LockTargets)
        table.clear(LockStates)
        obj:Destroy()
        if Environment.NeptuneUI == Library then
            Environment.NeptuneUI = nil
        end
    end

    function Library.init(t40)
        for k, v6 in pairs(t40 or {}) do
            Settings[k] = v6
        end

        if t40 and t40.menuKeybind ~= nil then
            Library.setMenuKeybind(t40.menuKeybind)
        end
        if t40 and t40.showKeybinds ~= nil then
            Library.setKeybindListVisible(t40.showKeybinds)
        end
        if t40 and t40.logoUrl and t40.logoUrl ~= Library.LogoUrl then
            Library.setLogo(t40.logoUrl)
        end
        if t40 and t40.accent then
            Library.setAccent(t40.accent)
        end

        if t12 then
            t12.Text = Settings.title
            local Width = game:GetService("TextService")
                :GetTextSize(Settings.title, 16, fonts.title, Vector2.new(400, 20)).X
            parent5.Position = UDim2.fromOffset(46 + Width + 6, 16)
        end

        if t14 then
            t14.Text = Settings.subtitle
        end

        if t13 then
            t13.Text = Settings.version
        end

        return Library
    end

    Environment.NeptuneUI = Library
    Library.refresh()
    return Library
end)()
