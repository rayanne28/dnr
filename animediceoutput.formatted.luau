local t = getgenv()

for _, item in ipairs({ "SoloHub_AnimeDice_Unload", "zeohub_AnimeDice_Unload" }) do
    if type(t[item]) == "function" then
        pcall(t[item])
    end
end

local t2 = (function()
    local flag, n, n2
    local plrs = game:GetService("Players")
    local uis = game:GetService("UserInputService")
    local tween = game:GetService("TweenService")
    local run = game:GetService("RunService")
    local lplr = plrs.LocalPlayer

    local t2 = {
        title = "Solo Hub",
        subtitle = "UI LIBRARY",
        version = "v1.0",
        guiName = "SoloHubUI",
        accent = "White",
        logoPath = "Solo/logo.png",
    }

    local cfg = setmetatable({ Keybinds = {} }, {
        __index = function()
            return false
        end,
    })

    cfg.Keybinds = {}

    local function try()
        pcall(function()
            if setthreadidentity then
                setthreadidentity(8)
            end
        end)
    end

    local t3 = {}

    local function fn(v)
        t3[#t3 + 1] = v
    end

    local function fn2() end

    local accents = {
        White = { Color3.fromRGB(255, 255, 255), (Color3.fromRGB(226, 226, 236)) },
        Red = { Color3.fromRGB(238, 84, 84), (Color3.fromRGB(212, 66, 66)) },
        Blue = { Color3.fromRGB(88, 164, 255), (Color3.fromRGB(66, 138, 230)) },
        Purple = { Color3.fromRGB(172, 108, 255), (Color3.fromRGB(146, 86, 228)) },
        Gold = { Color3.fromRGB(255, 202, 72), (Color3.fromRGB(228, 176, 50)) },
        Cyan = { Color3.fromRGB(0, 230, 255), (Color3.fromRGB(0, 195, 220)) },
        BloxFruits = { Color3.fromRGB(0, 225, 255), (Color3.fromRGB(0, 185, 220)) },
        Haki = { Color3.fromRGB(255, 65, 95), (Color3.fromRGB(225, 45, 75)) },
    }

    local white = accents[cfg.AccentColor] or accents.White
    local white2 = accents[cfg.AccentColor] or accents.White
    local flag2
    local theme = {
        bg = Color3.fromRGB(4, 4, 5),
        rail = Color3.fromRGB(8, 8, 10),
        card = Color3.fromRGB(14, 14, 17),
        lift = Color3.fromRGB(24, 24, 29),
        fill = Color3.fromRGB(34, 34, 40),
        line = Color3.fromRGB(46, 46, 54),
        text = Color3.fromRGB(246, 246, 250),
        dim = Color3.fromRGB(148, 148, 160),
        mute = Color3.fromRGB(92, 92, 104),
        accent = white[1],
        accentHover = white2[2],
        ink = Color3.fromRGB(6, 6, 8),
        good = Color3.fromRGB(125, 226, 150),
        bad = Color3.fromRGB(238, 112, 112),
    }

    local fonts = {
        title = Enum.Font.BuilderSansBold,
        mid = Enum.Font.BuilderSansMedium,
        body = Enum.Font.BuilderSans,
        mono = Enum.Font.RobotoMono,
    }

    local tenabled = uis.TouchEnabled

    if tenabled then
        local flag3 = not uis.KeyboardEnabled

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

    local t4 = { themed = {} }

    function t4.themedBy(fn3)
        t4.themed[#t4.themed + 1] = fn3
        return fn3
    end

    function t4.refresh()
        try()

        for _, v in ipairs(t4.themed) do
            pcall(v)
        end
    end

    function t4.setAccent(v)
        local white3 = accents[v] or accents.White
        local accent = white3[1]
        local ahover = white3[2]
        theme.accent = accent
        theme.accentHover = ahover
        t4.refresh()
    end

    function t4.new(v, t5, t6)
        local parent = Instance.new(v)

        for k, v2 in pairs(t5 or {}) do
            parent[k] = v2
        end

        for _, t7 in ipairs(t6 or {}) do
            t7.Parent = parent
        end

        return parent
    end

    local new = t4.new

    function t4.corner(n3)
        return new("UICorner", { CornerRadius = UDim.new(0, n3 or 6) })
    end

    function t4.stroke(line, n3)
        return new("UIStroke", {
            Color = line or theme.line,
            Thickness = 1,
            Transparency = n3 or 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        })
    end

    function t4.tween(v, n3, t5)
        tween:Create(v, TweenInfo.new(n3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), t5):Play()
    end

    function t4.pad(n3, n4, n5, n6)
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

    function t4.text(t5)
        t5.BackgroundTransparency = 1
        t5.TextXAlignment = t5.TextXAlignment or Enum.TextXAlignment.Left
        return new("TextLabel", t5)
    end

    function t4.icon(parent, s, v, v2)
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
                t4.corner(n8).Parent = parent3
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
            local v3 = t4.corner(math.max(n5, n6))
            local t6 = table.pack(new("UIStroke", { Color = v, Thickness = 1.5 }))
            local t7 = { v3, table.unpack(t6, 1, t6.n) }

            new("Frame", t5, t7)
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

    function t4.paintIcon(obj, v)
        for _, desc in ipairs(obj:GetDescendants()) do
            if desc:IsA("UIStroke") then
                desc.Color = v
            elseif desc:IsA("Frame") then
                if desc.BackgroundTransparency < 1 then
                    desc.BackgroundColor3 = v
                end
            end
        end
    end

    local s = table.concat({
        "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",
    })

    pcall(function()
        local logopath = t2.logoPath

        if makefolder then
            if isfolder then
                if not isfolder("Solo") then
                    makefolder("Solo")
                end
            else
                makefolder("Solo")
            end
        end

        if writefile and not (isfile and isfile(logopath)) then
            local t5 = {}

            if crypt then
                t5[#t5 + 1] = crypt.base64decode
                t5[#t5 + 1] = crypt.base64_decode
            end

            if base64 and base64.decode then
                t5[#t5 + 1] = base64.decode
            end

            for _, v in ipairs(t5) do
                local ok, res = pcall(v, s)

                if ok and type(res) == "string" and #res > 64 then
                    writefile(logopath, res)
                    break
                end
            end
        end

        if getcustomasset and isfile and isfile(logopath) then
            t4.logo = getcustomasset(logopath)
        end
    end)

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
            coregui = lplr:WaitForChild("PlayerGui")
        end
    end

    for _, child in ipairs(coregui:GetChildren()) do
        if child.Name == "SoloS2" then
            pcall(function()
                child:Destroy()
            end)
        end
    end

    local obj = new("ScreenGui", {
        Name = t2.guiName,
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
            obj.Parent = lplr:WaitForChild("PlayerGui")
        end)
    end

    local vsize = workspace.CurrentCamera.ViewportSize
    local n3 = math.floor(math.clamp(vsize.X - 24, 360, 660))
    local n4 = math.floor(math.clamp(vsize.Y - 90, 300, 440))
    local n5 = math.floor(math.clamp(n3 * 0.28, 112, 156))

    local t5 = {
        Size = UDim2.fromOffset(n3, n4),
        Position = UDim2.new(0.5, -n3 / 2, 0.5, -n4 / 2),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        ClipsDescendants = true,
        Parent = obj,
    }

    local v = t4.corner(10)
    local v2 = t4.stroke(theme.line, 0.2)

    local t6 = table.pack(new("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(Color3.fromRGB(13, 13, 16), (Color3.fromRGB(2, 2, 3))),
    }))
    local parent = new("Frame", t5, { v, v2, table.unpack(t6, 1, t6.n) })

    local t7 = {
        Size = UDim2.new(1, -20, 0, 2),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundColor3 = theme.accent,
        BorderSizePixel = 0,
        ZIndex = 10,
        Parent = parent,
    }

    local v3 = t4.corner(1)
    local new2 = NumberSequence.new
    local v4 = NumberSequenceKeypoint.new(0, 1)
    local v5 = NumberSequenceKeypoint.new(0.5, 0)
    local t8 = table.pack(NumberSequenceKeypoint.new(1, 1))

    local t9 = table.pack(new("UIGradient", { Transparency = new2({ v4, v5, table.unpack(t8, 1, t8.n) }) }))
    local t10 = new("Frame", t7, { v3, table.unpack(t9, 1, t9.n) })

    t4.themedBy(function()
        t10.BackgroundColor3 = theme.accent
    end)

    local parent2 = new(
        "Frame",
        { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 60, Parent = parent }
    )
    local obj2 = Random.new()
    local t11 = {}

    for i = 1, 38 do
        local int = obj2:NextInteger(1, 3)

        local f = new("Frame", {
            Size = UDim2.fromOffset(int, int),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = obj2:NextNumber(0.45, 0.85),
            BorderSizePixel = 0,
            ZIndex = 60,
            Parent = parent2,
        }, { t4.corner(int) })

        local x = obj2:NextNumber()
        local y = obj2:NextNumber()
        local vy = obj2:NextNumber(0.03, 0.085)
        local drift = obj2:NextNumber(0.3, 1.3)

        t11[i] = { f = f, x = x, y = y, vy = vy, drift = drift, phase = obj2:NextNumber(0, 6.28) }
    end

    fn(run.RenderStepped:Connect(function(n6)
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
        Size = UDim2.new(0, n5, 1, 0),
        BackgroundColor3 = theme.rail,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Parent = parent,
    })

    new("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = theme.line,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Parent = parent3,
    })

    local parent4 =
        new("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, Parent = parent3 })

    if t4.logo then
        new("ImageLabel", {
            Size = UDim2.new(0, 28, 0, 28),
            Position = UDim2.new(0, 12, 0, 15),
            BackgroundTransparency = 1,
            Image = t4.logo,
            Parent = parent4,
        })
    else
        local v6 = t4.icon(parent4, "star", theme.accent, (UDim2.new(0, 19, 0, 22)))

        t4.themedBy(function()
            t4.paintIcon(v6, theme.accent)
        end)
    end

    local t12 = t4.text({
        Size = UDim2.new(1, -52, 0, 18),
        Position = UDim2.new(0, 46, 0, 14),
        Text = t2.title,
        Font = fonts.title,
        TextSize = 16,
        TextColor3 = theme.text,
        Parent = parent4,
    })

    local x2 = game:GetService("TextService"):GetTextSize(t2.title, 16, fonts.title, (Vector2.new(200, 20))).X

    local parent5 = new("Frame", {
        Size = UDim2.new(0, 30, 0, 14),
        Position = UDim2.fromOffset(46 + x2 + 6, 16),
        BackgroundColor3 = theme.accent,
        Parent = parent4,
    }, { t4.corner(4) })

    local t13 = t4.text({
        Size = UDim2.new(1, 0, 1, 0),
        Text = t2.version,
        Font = fonts.mid,
        TextSize = 10,
        TextColor3 = theme.ink,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = parent5,
    })

    t4.themedBy(function()
        parent5.BackgroundColor3 = theme.accent
    end)

    local t14 = t4.text({
        Size = UDim2.new(1, -52, 0, 12),
        Position = UDim2.new(0, 46, 0, 33),
        Text = t2.subtitle,
        Font = fonts.mono,
        TextSize = 9,
        TextColor3 = theme.mute,
        Parent = parent4,
    })

    local t15 = {
        Size = UDim2.new(1, 0, 1, -104),
        Position = UDim2.new(0, 0, 0, 58),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = parent3,
    }

    local v6 = new("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder })
    local t16 = table.pack(t4.pad(8, 8, 0, 6))
    local t17 = { v6, table.unpack(t16, 1, t16.n) }

    local parent6 = new("ScrollingFrame", t15, t17)

    local t18 = {
        Size = UDim2.new(1, -16, 0, 36),
        Position = UDim2.new(0, 8, 1, -42),
        BackgroundColor3 = theme.card,
        Parent = parent3,
    }

    local v7 = t4.corner(7)
    local t19 = table.pack(t4.stroke(theme.line, 0.4))
    local parent7 = new("Frame", t18, { v7, table.unpack(t19, 1, t19.n) })

    local t20 = new("Frame", {
        Size = UDim2.new(0, 6, 0, 6),
        Position = UDim2.new(0, 9, 0, 15),
        BackgroundColor3 = theme.mute,
        Parent = parent7,
    }, { t4.corner(3) })

    local t21 = t4.text({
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

    local t22 = t4.text({
        Size = UDim2.new(1, -250, 0, 20),
        Position = UDim2.new(0, 16, 0, 9),
        Text = "",
        Font = fonts.title,
        TextSize = 17,
        TextColor3 = theme.text,
        Parent = parent8,
    })

    local t23 = t4.text({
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

    local v8 = t4.corner(6)
    local v9 = t4.stroke(theme.line, 0.3)
    local t25 = table.pack(t4.pad(9, 9, 0, 0))
    local t26 = { v8, v9, table.unpack(t25, 1, t25.n) }

    local obj3 = new("TextBox", t24, t26)

    local t27 = {
        Size = UDim2.new(0, 180, 0, 26),
        Position = UDim2.new(1, -78 - math.clamp(n3 - n5 - 250, 90, 150) - 188, 0, 14),
        BackgroundColor3 = theme.card,
        Visible = false,
        Parent = parent8,
    }

    local v10 = t4.corner(6)
    local v11 = t4.stroke(theme.line, 0.3)
    local t28 = table.pack(t4.pad(8, 8, 0, 0))
    local t29 = { v10, v11, table.unpack(t28, 1, t28.n) }

    local parent9 = new("Frame", t27, t29)

    local t30 = t4.text({
        Size = UDim2.new(1, 0, 1, 0),
        Text = "\xe2\x9a\x93 LVL: ... \xe2\x80\xa2 \xf0\x9f\x92\xb0 $...",
        Font = fonts.mono,
        TextSize = 10,
        TextColor3 = theme.accent,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = parent9,
    })

    task.spawn(function()
        while true do
            pcall(function()
                local data = lplr:FindFirstChild("Data")

                if not data then
                    return
                end
                local n6 = if data:FindFirstChild("Level") then (data.Level.Value or 1) else 1
                local n7 = if data:FindFirstChild("Beli") then (data.Beli.Value or 0) else 0

                local function fn3(n8)
                    local s2
                    local s3 = tostring(math.floor(n8))
                    local cnt

                    while true do
                        s2, cnt = string.gsub(s3, "^(-?%d+)(%d%d%d)", "%1,%2")

                        if cnt == 0 then
                            break
                        end
                        s3 = s2
                    end

                    return s2
                end

                t30.Text = "\xe2\x9a\x93 LV." .. fn3(n6) .. " \xe2\x80\xa2 \xf0\x9f\x92\xb0 $" .. fn3(n7)
            end)

            task.wait(2)
        end
    end)

    local function fn3(n6, s2)
        local t31 = {
            Size = UDim2.new(0, 26, 0, 26),
            Position = UDim2.new(1, n6, 0, 14),
            BackgroundColor3 = theme.card,
            AutoButtonColor = false,
            Text = "",
            Parent = parent8,
        }

        local v6 = t4.corner(6)
        local t32 = table.pack(t4.stroke(theme.line, 0.3))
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
            t4.tween(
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
            t4.tween(parent10, 0.12, { BackgroundColor3 = theme.card })
            t34.BackgroundColor3 = theme.dim
            if t35 then
                t35.BackgroundColor3 = theme.dim
            end
        end)

        return parent10
    end

    local parent2 = fn3(-68, "min")
    local parent3 = fn3(-38, "x")

    local parent10 = new("Frame", {
        Size = UDim2.new(1, -n5, 1, -56),
        Position = UDim2.fromOffset(n5, 56),
        BackgroundTransparency = 1,
        Parent = parent,
    })

    function t4.draggable(t31, t32)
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

        fn(uis.InputChanged:Connect(function(t34)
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

        fn(uis.InputEnded:Connect(function(t34)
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

        fn(uis.WindowFocusReleased:Connect(function()
            t33 = nil
        end))
    end

    t4.draggable(parent4, parent)
    t4.draggable(parent8, parent)

    local logo = t4.logo or ""
    local t31 = {
        Size = UDim2.new(0, 46, 0, 46),
        Position = UDim2.new(0, 16, 0.5, -23),
        BackgroundColor3 = theme.bg,
        Image = logo,
        AutoButtonColor = false,
        Visible = false,
        Parent = obj,
    }
    local v12 = t4.corner(23)
    local t32 = table.pack(t4.stroke(theme.line, 0.1))
    local t33 = { v12, table.unpack(t32, 1, t32.n) }

    local t34 = new("ImageButton", t31, t33)

    if not t4.logo then
        local v13 = t4.icon(t34, "star", theme.accent, (UDim2.new(0, 16, 0, 16)))

        t4.themedBy(function()
            t4.paintIcon(v13, theme.accent)
        end)
    end

    t4.draggable(t34, t34)

    function t4.setVisible(visible)
        parent.Visible = visible
        t34.Visible = not visible
    end

    parent2.MouseButton1Click:Connect(function()
        t4.setVisible(false)
    end)

    parent3.MouseButton1Click:Connect(function()
        parent.Visible = false
        t34.Visible = false
        t4.notify("Solo Hub", "Interface closed. Press RightShift to reopen.")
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
            t4.setVisible(true)
        end

        pos = nil
    end)

    fn(uis.InputBegan:Connect(function(t35, v6)
        if not v6 and t35.KeyCode == Enum.KeyCode.RightShift then
            t4.setVisible(not parent.Visible)
        end
    end))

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

    function t4.notify(s2, s3)
        try()

        local parent12 = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = parent11,
        })

        local t37 = {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.card,
            BackgroundTransparency = 1,
            Parent = parent12,
        }

        local v6 = t4.corner(9)
        local t38 = table.pack(t4.stroke(theme.line, 0.15))
        local t39 = { v6, table.unpack(t38, 1, t38.n) }

        local parent13 = new("Frame", t37, t39)

        local v13 = new("Frame", {
            Size = UDim2.new(0, 3, 1, -8),
            Position = UDim2.new(0, 0, 0, 4),
            BackgroundColor3 = theme.accent,
            BackgroundTransparency = 1,
            Parent = parent13,
        }, { t4.corner(3) })

        local t40 = {
            Size = UDim2.new(1, -20, 0, 0),
            Position = UDim2.new(0, 14, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = parent13,
        }

        local v14 = new("UIListLayout", { Padding = UDim.new(0, 2) })
        local v15 = t4.pad(0, 8, 9, 9)

        local v16 = t4.text({
            Size = UDim2.new(1, 0, 0, 15),
            Text = tostring(s2),
            Font = fonts.mid,
            TextSize = 13,
            TextColor3 = theme.text,
        })

        local t41 = table.pack(t4.text({
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = tostring(s3),
            Font = fonts.body,
            TextSize = 12,
            TextWrapped = true,
            TextColor3 = theme.dim,
        }))
        local t42 = { v14, v15, v16, table.unpack(t41, 1, t41.n) }

        new("Frame", t40, t42)
        t4.tween(parent13, 0.18, { BackgroundTransparency = 0 })
        t4.tween(v13, 0.18, { BackgroundTransparency = 0 })

        task.delay(3.8, function()
            if not parent12.Parent then
                return
            end
            t4.tween(parent13, 0.22, { BackgroundTransparency = 1 })
            t4.tween(v13, 0.22, { BackgroundTransparency = 1 })
            task.wait(0.22)
            parent12:Destroy()
        end)
    end

    local pages = {}
    local t37 = {}
    local t38
    local lorder = 0
    local cls = {}
    cls.__index = cls
    local t39

    function t4.group(text)
        lorder += 1
        local parent12 = new("TextButton", {
            Size = UDim2.new(1, 0, 0, if flag then 30 else 26),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = lorder,
            Parent = parent6,
        })

        t4.text({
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

            t4.tween(parent13, 0.15, { Rotation = if t40.open then 0 else -90 })
        end)

        t39 = t40
    end

    function t4.page(v6, subtitle, s2)
        lorder += 1
        local t40 = new("TextButton", {
            Size = UDim2.new(1, 0, 0, if flag then 32 else 26),
            BackgroundColor3 = theme.card,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = lorder,
            Parent = parent6,
        }, { t4.corner(6) })

        if t39 then
            t39.items[#t39.items + 1] = t40
        end

        local ico = t4.icon(t40, s2, theme.mute, (UDim2.new(0, 12, 0.5, -7)))
        ico.Size = UDim2.new(0, 14, 0, 14)

        local lbl = t4.text({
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
        local t42 = table.pack(t4.pad(12, 14, 6, 14))
        local t43 = { v13, table.unpack(t42, 1, t42.n) }

        local obj4 = setmetatable({
            name = v6,
            subtitle = subtitle,
            scroll = new("ScrollingFrame", t41, t43),
            n = 0,
            cards = {},
            rows = {},
        }, cls)
        pages[#pages + 1] = obj4
        t37[obj4] = { btn = t40, lbl = lbl, ico = ico }

        t40.MouseEnter:Connect(function()
            if t38 == obj4 then
                return
            end
            t4.tween(t40, 0.12, { BackgroundTransparency = 0, BackgroundColor3 = theme.lift })
        end)

        t40.MouseLeave:Connect(function()
            if t38 ~= obj4 then
                t4.tween(t40, 0.12, { BackgroundTransparency = 1 })
            end
        end)

        t40.MouseButton1Click:Connect(function()
            t4.select(obj4)
        end)

        return obj4
    end

    function t4.filter()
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

    obj3:GetPropertyChangedSignal("Text"):Connect(t4.filter)

    function t4.select(t40)
        t38 = t40

        for k, t41 in pairs(t37) do
            local flag3 = k == t40

            if flag3 then
                if not k.scroll.Visible then
                    k.scroll.Visible = true
                    k.scroll.CanvasPosition = Vector2.zero
                    k.scroll.Position = UDim2.new(0, 0, 0, 6)

                    tween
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
            t4.paintIcon(t41.ico, if flag3 then (theme.accent or theme.mute) else theme.mute)

            if not t41.glow then
                t41.glow = new("Frame", {
                    Size = UDim2.new(0, 2, 0, 14),
                    Position = UDim2.new(0, 2, 0.5, -7),
                    BackgroundColor3 = theme.accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = t41.btn,
                }, { t4.corner(1) })
            end

            t41.glow.BackgroundColor3 = theme.accent
            t4.tween(t41.glow, 0.18, { BackgroundTransparency = if flag3 then 0 else 1 })
        end

        t22.Text = t40.name
        t23.Text = t40.subtitle or ""
        t4.filter()
    end

    function cls:Section(s2)
        self.n += 1

        local t40 = {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = theme.card,
            BorderSizePixel = 0,
            LayoutOrder = self.n,
            Parent = self.scroll,
        }

        local v6 = t4.corner(8)
        local v13 = t4.stroke(theme.line, 0.25)
        local v14 = new("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder })
        local t41 = table.pack(t4.pad(0, 0, 0, 4))
        local t42 = { v6, v13, v14, table.unpack(t41, 1, t41.n) }

        local v15 = new("Frame", t40, t42)

        local parent12 = new(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = 0, Parent = v15 }
        )

        local t43 = t4.icon(parent12, "star", theme.accent, (UDim2.new(0, 12, 0, 8)))
        t43.Size = UDim2.new(0, 14, 0, 14)

        t4.themedBy(function()
            t4.paintIcon(t43, theme.accent)
        end)

        t4.text({
            Size = UDim2.new(1, -40, 1, 0),
            Position = UDim2.new(0, 32, 0, 1),
            Text = string.upper(s2),
            Font = fonts.mono,
            TextSize = 10,
            TextColor3 = theme.dim,
            Parent = parent12,
        })

        local card = { inst = v15, rows = {}, n = 0, title = s2:lower() }
        self.cards[#self.cards + 1] = card
        self.card = card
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
            t4.tween(t40, 0.1, { BackgroundTransparency = 0, BackgroundColor3 = theme.lift })
        end)

        t40.MouseLeave:Connect(function()
            t4.tween(t40, 0.1, { BackgroundTransparency = 1 })
        end)

        local text2 = t4.text
        local n7 = if s2 then 8 else (n - 15) / 2
        text2({
            Size = UDim2.new(1, -(n6 + 30), 0, 15),
            Position = UDim2.fromOffset(14, n7),
            Text = text,
            Font = fonts.mid,
            TextSize = 13,
            TextColor3 = theme.text,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = t40,
        })

        if s2 then
            t4.text({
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
        local t41 = { inst = t40, q = (text .. " " .. (s2 or "")):lower(), card = card }
        card.rows[#card.rows + 1] = t41
        return t40, v6, t41
    end

    cls._row = row
    t4.toggles = {}
    t4.binding = nil

    local function fn4(keybind)
        if keybind then
            local s2 =
                keybind:gsub("^LeftShift$", "LShift"):gsub("^LeftControl$", "LCtrl"):gsub("^LeftAlt$", "LAlt")
            if s2 then
                return s2
            end
        end

        return "None"
    end

    fn(uis.InputBegan:Connect(function(t40, v6)
        if t40.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local name = t40.KeyCode.Name

        if t4.binding then
            local binding = t4.binding
            t4.binding = nil

            if name == "Backspace" or name == "Escape" then
                local v13
                cfg.Keybinds[binding.flag] = v13
            elseif name ~= "RightShift" then
                for k, keybind in pairs(cfg.Keybinds) do
                    if keybind == name then
                        cfg.Keybinds[k] = nil
                    end
                end

                cfg.Keybinds[binding.flag] = name
            end

            fn2()
            t4.refresh()
        elseif not (v6 and uis:GetFocusedTextBox()) then
            local keybinds
            local v13 = cfg.Keybinds

            if type(v13) == "table" then
                v13 = cfg
                keybinds = v13.Keybinds or {}
            else
                keybinds = {}
            end

            for k, keybind in pairs(keybinds) do
                local flag3
                local flag4 = keybind == name

                if flag4 then
                    v13 = t4.toggles[k]
                    flag3 = v13
                else
                    flag3 = flag4
                end

                if flag3 then
                    v13:Set(not cfg[k])
                    local notify = t4.notify
                    local lbl = v13.label

                    if cfg[k] then
                        v13 = "On"
                    else
                        v13 = "Off"
                    end

                    notify(lbl, v13)
                end
            end
        end
    end))

    function cls:Toggle(lbl, flag3, desc, cb, v6)
        local set, t40
        local parent12, parent13 = self:_row(lbl, desc, if v6 then 92 else 38)

        if v6 then
            local t41 = {
                Size = UDim2.new(0, 48, 0, 20),
                Position = UDim2.new(0, 0, 0.5, -10),
                BackgroundColor3 = theme.lift,
                AutoButtonColor = false,
                Font = fonts.mono,
                TextSize = 10,
                TextColor3 = theme.dim,
                Text = "None",
                ZIndex = 4,
                Parent = parent13,
            }

            local v13 = t4.corner(5)
            local t42 = table.pack(t4.stroke(theme.line, 0.4))
            local t43 = { v13, table.unpack(t42, 1, t42.n) }

            local t44 = new("TextButton", t41, t43)
            local n6 = 247900244

            local function fn5()
                local text, mute
                local flag4 = t4.binding and t4.binding.flag == flag3

                if bit32.bxor(n6, 339252263) == 392385568 then
                    n6 = bit32.bxor(n6, 3836043155)

                    if flag4 then
                        text = "..."
                    else
                        text = fn4(cfg.Keybinds[flag3])
                    end
                elseif flag4 then
                    text = "..."
                else
                    text = fn4(cfg.Keybinds[flag3])
                end

                t44.Text = text

                if flag4 or cfg.Keybinds[flag3] then
                    local text2 = theme.text

                    if text2 then
                        mute = text2
                        t44.TextColor3 = mute
                        return
                    end
                end

                mute = theme.mute
                t44.TextColor3 = mute
            end

            n6 = 40323890
            fn5()
            t4.themedBy(fn5)

            t44.MouseButton1Click:Connect(function()
                t4.binding = { flag = flag3 }
                t4.refresh()
            end)

            local parent14 = new("Frame", {
                Size = UDim2.new(0, 36, 0, 20),
                Position = UDim2.new(1, -36, 0.5, -10),
                BackgroundColor3 = theme.fill,
                Parent = parent13,
            }, { t4.corner(10) })

            local u3_2 = new("Frame", {
                Size = UDim2.new(0, 14, 0, 14),
                Position = UDim2.new(0, 3, 0, 3),
                BackgroundColor3 = theme.dim,
                Parent = parent14,
            }, { t4.corner(7) })

            local function fn6(v14)
                local dim
                t4.tween(
                    parent14,
                    0.15,
                    { BackgroundColor3 = if v14 then (theme.accent or theme.fill) else theme.fill }
                )
                local tween2 = t4.tween
                local t45 = { Position = UDim2.fromOffset(if v14 then 19 else 3, 3) }

                if v14 then
                    local ink = theme.ink

                    if ink then
                        dim = ink
                        t45.BackgroundColor3 = dim
                        tween2(u3_2, 0.15, t45)
                        return
                    end
                end

                dim = theme.dim
                t45.BackgroundColor3 = dim
                tween2(u3_2, 0.15, t45)
            end

            fn6(cfg[flag3])

            t4.themedBy(function()
                fn6(cfg[flag3])
            end)

            set, t40 =
                function(v14, v15, v16)
                    cfg[flag3] = if v15 then true else false
                    fn6(cfg[flag3])
                    fn2()

                    if cb and not v16 then
                        task.spawn(cb, cfg[flag3])
                    end
                end, { label = lbl }
        else
            local parent14 = new("Frame", {
                Size = UDim2.new(0, 36, 0, 20),
                Position = UDim2.new(1, -36, 0.5, -10),
                BackgroundColor3 = theme.fill,
                Parent = parent13,
            }, { t4.corner(10) })

            local u3_2 = new("Frame", {
                Size = UDim2.new(0, 14, 0, 14),
                Position = UDim2.new(0, 3, 0, 3),
                BackgroundColor3 = theme.dim,
                Parent = parent14,
            }, { t4.corner(7) })

            local function fn5(v13)
                local dim
                t4.tween(
                    parent14,
                    0.15,
                    { BackgroundColor3 = if v13 then (theme.accent or theme.fill) else theme.fill }
                )
                local tween2 = t4.tween
                local t41 = { Position = UDim2.fromOffset(if v13 then 19 else 3, 3) }

                if v13 then
                    local ink = theme.ink

                    if ink then
                        dim = ink
                        t41.BackgroundColor3 = dim
                        tween2(u3_2, 0.15, t41)
                        return
                    end
                end

                dim = theme.dim
                t41.BackgroundColor3 = dim
                tween2(u3_2, 0.15, t41)
            end

            fn5(cfg[flag3])

            t4.themedBy(function()
                fn5(cfg[flag3])
            end)

            set, t40 =
                function(v13, v14, v15)
                    cfg[flag3] = if v14 then true else false
                    fn5(cfg[flag3])
                    fn2()

                    if cb and not v15 then
                        task.spawn(cb, cfg[flag3])
                    end
                end, { label = lbl }
        end

        t40.Set = set

        new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            ZIndex = 3,
            Parent = parent12,
        }).MouseButton1Click:Connect(function()
            t40:Set(not cfg[flag3])
        end)
        t4.toggles[flag3] = t40
        return t40
    end

    function t4.setToggle(v6, v13)
        if t4.toggles then
            local toggle = t4.toggles[v6]

            if toggle then
                if toggle.Set then
                    toggle:Set(if v13 then true else false)
                    return
                end

                cfg[v6] = if v13 then true else false
                return
            end
        end

        cfg[v6] = if v13 then true else false
    end

    function cls:Slider(v6, flag3, min, max, step, s2, desc, cb)
        local v13, parent12 = self:_row(v6, desc, 168)

        local t40 = t4.text({
            Size = UDim2.new(0, 56, 1, 0),
            Text = "",
            Font = fonts.mono,
            TextSize = 10,
            TextColor3 = theme.dim,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = parent12,
        })

        local parent13 = new("Frame", {
            Size = UDim2.new(1, -66, 0, 4),
            Position = UDim2.new(0, 66, 0.5, -2),
            BackgroundColor3 = theme.fill,
            Parent = parent12,
        }, { t4.corner(2) })

        local t41 = new(
            "Frame",
            { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = theme.accent, Parent = parent13 },
            { t4.corner(2) }
        )

        local t42 = new("Frame", {
            Size = UDim2.new(0, 12, 0, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            BackgroundColor3 = theme.accent,
            Parent = parent13,
        }, { t4.corner(6) })

        t4.themedBy(function()
            local accent = theme.accent
            local accent2 = theme.accent
            t41.BackgroundColor3 = accent
            t42.BackgroundColor3 = accent2
        end)

        local n6 = if step < 1 then if step < 0.1 then 2 else 1 else 0

        local function fn5(n7, flag4)
            local n8 = math.clamp((n7 - min) / (max - min), 0, 1)

            if flag4 then
                tween
                    :Create(
                        t41,
                        TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                        { Size = UDim2.fromScale(n8, 1) }
                    )
                    :Play()

                tween
                    :Create(
                        t42,
                        TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                        { Position = UDim2.fromScale(n8, 0.5) }
                    )
                    :Play()
            else
                t41.Size = UDim2.fromScale(n8, 1)
                t42.Position = UDim2.fromScale(n8, 0.5)
            end

            local s3 = string.format("%." .. n6 .. "f", n7)

            t40.Text = s3 .. (s2 or "")
        end

        local function fn6(x)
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
            if cfg[flag3] == num then
                return
            end
            cfg[flag3] = num
            fn5(num, false)
            fn2()

            if cb then
                task.spawn(cb, num)
            end
        end

        local n7 = tonumber(cfg[flag3]) or min
        cfg[flag3] = math.clamp(n7, min, max)
        fn5(min, false)

        task.defer(function()
            fn5(cfg[flag3], true)
        end)

        t4.themedBy(function()
            cfg[flag3] = math.clamp(tonumber(cfg[flag3]) or min, min, max)
            fn5(cfg[flag3], true)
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
            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 16, 0, 16) }
                )
                :Play()
        end)

        t44.MouseLeave:Connect(function()
            if t43 then
                return
            end

            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 12, 0, 12) }
                )
                :Play()
        end)

        t44.InputBegan:Connect(function(t45)
            if t45.UserInputType ~= Enum.UserInputType.MouseButton1 then
                if t45.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end
            end

            t43 = t45

            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 16, 0, 16) }
                )
                :Play()

            fn6(t45.Position.X)
        end)

        fn(uis.InputChanged:Connect(function(t45)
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
            if uis:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                fn6(t45.Position.X)
                return
            end
            t43 = nil

            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 12, 0, 12) }
                )
                :Play()
        end))

        fn(uis.InputEnded:Connect(function(t45)
            if t45 ~= t43 and t45.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end

            local v14
            t43 = v14

            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 12, 0, 12) }
                )
                :Play()
        end))

        fn(uis.WindowFocusReleased:Connect(function()
            t43 = nil

            tween
                :Create(
                    t42,
                    TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                    { Size = UDim2.new(0, 12, 0, 12) }
                )
                :Play()
        end))
    end

    function cls:Dropdown(v6, v13, t40, flag3, v14, v15)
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

        local v17 = t4.corner(6)
        local t43 = table.pack(t4.stroke(theme.line, 0.4))
        local t44 = { v17, table.unpack(t43, 1, t43.n) }

        local parent13 = new("TextButton", t42, t44)

        local t45 = t4.text({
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
        local t48 = { v18, t4.pad(14, 14, 2, 8) }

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

        local v19 = t4.corner(5)
        local v20 = t4.stroke(theme.line, 0.4)
        local t52 = { v19, v20, t4.pad(8, 8, 0, 0) }

        local obj4 = new("TextBox", t50, t52)

        if flag3 and type(cfg[v13]) ~= "table" then
            cfg[v13] = {}
        end

        local t53 = {}

        local function fn5()
            local t54 = if type(t40) == "function" then t40() or t40 else t40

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
                return cfg[v13] == val
            end
            for _, v21 in ipairs(cfg[v13]) do
                if v21 == val then
                    return true
                end
            end

            return false
        end

        local function fn6()
            if not flag3 then
                if cfg[v13] ~= nil and cfg[v13] ~= "" then
                    return (tostring(cfg[v13]))
                end

                return "Select..."
            end
            local t54 = cfg[v13]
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
                t54.box.BackgroundColor3 = if val then (theme.accent or theme.bg) else theme.bg
                t54.lbl.TextColor3 = if val then (theme.text or theme.dim) else theme.dim
                local text = ""

                if flag3 then
                    text = ""

                    if val then
                        local len = #cfg[v13]
                        text = ""

                        if len > 1 then
                            text = ""

                            for k, v21 in ipairs(cfg[v13]) do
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

        t4.themedBy(fn7)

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
                }, { t4.corner(5) })

                local t56 = {
                    Size = UDim2.new(0, 10, 0, 10),
                    Position = UDim2.new(0, 9, 0.5, -5),
                    BackgroundColor3 = theme.bg,
                    Parent = t55,
                }

                local corner = t4.corner
                local v21 = flag3

                if flag3 then
                    v21 = 2
                elseif not v21 then
                    v21 = 5
                end

                local v23 = corner(v21)
                local t58 = { v23, t4.stroke(theme.line, 0) }

                local t59 = {
                    btn = t55,
                    box = new("Frame", t56, t58),
                    lbl = t4.text({
                        Size = UDim2.new(1, -54, 1, 0),
                        Position = UDim2.new(0, 27, 0, 0),
                        Text = t54.label,
                        Font = fonts.body,
                        TextSize = 12,
                        TextColor3 = theme.dim,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = t55,
                    }),
                    idx = t4.text({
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
                    if flag3 then
                        local vals = cfg[v13]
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
                        cfg[v13] = t54.value
                        t49.Visible = false
                        t41.extraOpen = false
                    end

                    fn7()
                    local n7 = n6 + 156662800
                    fn2()
                    if v15 then
                        task.spawn(v15, cfg[v13])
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
            t41.extraOpen = not t41.extraOpen
            t49.Visible = t41.extraOpen
            if t41.extraOpen then
                fn8()
            end
        end)

        t45.Text = fn6()

        return {
            Refresh = function()
                if t41.extraOpen then
                    fn8()
                    return
                end
                t45.Text = fn6()
            end,
        }
    end

    function cls:Input(v6, desc, placehol)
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
        local v14 = t4.corner(6)
        local v15 = t4.stroke(theme.line, 0.4)
        local t41 = table.pack(t4.pad(9, 9, 0, 0))
        return new("TextBox", t40, { v14, v15, table.unpack(t41, 1, t41.n) })
    end

    function cls:Button(v6, v13, s2, fn5)
        local v14, parent12 = self:_row(v6, v13, 86)

        local text = s2 or "Run"
        local t40 = new("TextButton", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = theme.accent,
            AutoButtonColor = false,
            Text = text,
            Font = fonts.mid,
            TextSize = 12,
            TextColor3 = theme.ink,
            ZIndex = 3,
            Parent = parent12,
        }, { t4.corner(6) })

        t4.themedBy(function()
            t40.BackgroundColor3 = theme.accent
        end)

        t40.MouseEnter:Connect(function()
            t4.tween(t40, 0.1, { BackgroundColor3 = theme.accentHover })
        end)

        t40.MouseLeave:Connect(function()
            t4.tween(t40, 0.1, { BackgroundColor3 = theme.accent })
        end)

        t40.MouseButton1Click:Connect(function()
            task.spawn(function()
                local ok, res = pcall(fn5)
                if ok then
                    return
                end
                t4.notify("Error", tostring(res))
            end)
        end)
    end

    function cls:Info(s2)
        local card = self.card or self:Section(self.name)
        card.n += 2
        local text = t4.text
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

        t4.pad(14, 14, 6, 8).Parent = t40

        local rows = card.rows
        local n6 = #card.rows + 1
        local t41 = { inst = t40, q = tostring(s2 or ""):lower(), card = card }
        rows[n6] = t41

        return {
            Set = function(v6, v13)
                local v14 = v13
                try()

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

    function cls:Tiles(t40)
        local card = self.card or self:Section(self.name)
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

        local t42 = table.pack(t4.pad(12, 12, 2, 8))
        local t43 = { v6, table.unpack(t42, 1, t42.n) }

        local v13 = new("Frame", t41, t43)
        local t44 = {}

        for i, s2 in ipairs(t40) do
            local t45 = { BackgroundColor3 = theme.bg, LayoutOrder = i, Parent = v13 }
            local v14 = t4.corner(7)
            local t46 = table.pack(t4.stroke(theme.line, 0.5))
            local parent12 = new("Frame", t45, { v14, table.unpack(t46, 1, t46.n) })

            t4.text({
                Size = UDim2.new(1, -16, 0, 12),
                Position = UDim2.new(0, 10, 0, 7),
                Text = string.upper(s2),
                Font = fonts.mono,
                TextSize = 9,
                TextColor3 = theme.mute,
                Parent = parent12,
            })

            t44[s2] = t4.text({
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

    t4.Cfg = cfg
    t4.pages = pages
    t4.accents = accents
    t4.theme = theme
    t4.fonts = fonts
    t4.screen = obj

    function t4.save(value)
        if type(value) == "function" then
            fn2 = value
        end
    end

    function t4.setStatus(s2)
        try()
        if t21 then
            t21.Text = tostring(s2 or "")
        end
    end

    function t4.setStatusDot(v6)
        try()

        if t20 then
            t20.BackgroundColor3 = v6 or theme.mute
        end
    end

    function t4.destroy()
        for _, obj4 in ipairs(t3) do
            pcall(function()
                obj4:Disconnect()
            end)
        end

        t3 = {}

        pcall(function()
            obj:Destroy()
        end)
    end

    function t4.init(t40)
        for k, v6 in pairs(t40 or {}) do
            t2[k] = v6
        end

        if t40 and t40.accent then
            t4.setAccent(t40.accent)
        end

        if t12 then
            t12.Text = t2.title
        end

        if t14 then
            t14.Text = t2.subtitle
        end

        if t13 then
            t13.Text = t2.version
        end

        return t4
    end

    return t4
end)()

t2.init({ title = "Solo Hub", subtitle = "Anime Dice", version = "v1.0", accent = "White" })

local function mkfn()
    return function(t3)
        local http = game:GetService("HttpService")

        local t4 = {
            Alive = true,
            Tabs = {},
            Groups = {},
            Controls = {},
            Flags = {},
            Jobs = {},
            IsAlive = function(self)
                return self.Alive
            end,
            Spawn = function(self, fn, ...)
                if not self:IsAlive() then
                    return
                end
                local v

                v = task.spawn(function(...)
                    if self:IsAlive() then
                        local ok, res = pcall(fn, ...)

                        if not ok then
                            warn("[Solo Hub] " .. tostring(res))
                        end
                    end

                    if v then
                        self.Jobs[v] = nil
                    end
                end, ...)

                if type(v) ~= "thread" then
                    return v
                end
                if coroutine.status(v) == "dead" then
                    return v
                end
                self.Jobs[v] = true
                return v
            end,
            Cancel = function(self, v)
                if not v then
                    return
                end
                self.Jobs[v] = nil
                if v == coroutine.running() then
                    return
                end
                pcall(task.cancel, v)
            end,
            Destroy = function(self)
                if not self.Alive then
                    return
                end
                self.Alive = false

                if type(self.OnClose) == "function" then
                    pcall(self.OnClose)
                end

                local keys = {}

                for k in pairs(self.Jobs) do
                    table.insert(keys, k)
                end

                for _, key in ipairs(keys) do
                    self:Cancel(key)
                end

                t.SoloHubAnimeDiceWindow = nil
                pcall(t3.destroy)
            end,
            Notify = function(self, s, s2, n)
                if self:IsAlive() then
                    t3.notify(tostring(s or "Solo Hub"), tostring(s2 or ""))
                end
            end,
        }

        local function build(page, t5)
            local function fn()
                page.card = t5
            end

            return {
                _page = page,
                _section = t5,
                Toggle = function(self, t6)
                    local v
                    fn()

                    if t3.Cfg[t6.Flag] == v then
                        t3.Cfg[t6.Flag] = if t6.Default then true else false
                    end

                    local raw = page:Toggle(t6.Name, t6.Flag, t6.Description, t6.Callback)

                    local t7 = {
                        Kind = "Toggle",
                        Flag = t6.Flag,
                        _raw = raw,
                        Value = t3.Cfg[t6.Flag],
                        Get = function(t8)
                            if t3.Cfg[t8.Flag] then
                                return true
                            end
                            return false
                        end,
                        Set = function(t8, v2, v3)
                            if t8._raw and t8._raw.Set then
                                t8._raw:Set(v2, v3)
                            end
                        end,
                    }

                    if t6.Flag then
                        t4.Flags[t6.Flag] = t7
                    end

                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Slider = function(self, t6)
                    local v
                    fn()

                    if t3.Cfg[t6.Flag] == v then
                        t3.Cfg[t6.Flag] = t6.Default or t6.Min or 0
                    end

                    page:Slider(
                        t6.Name,
                        t6.Flag,
                        t6.Min or 0,
                        t6.Max or 100,
                        t6.Step or 1,
                        if t6.Suffix then " " .. t6.Suffix else "",
                        t6.Description,
                        t6.Callback
                    )

                    local t7 = {
                        Kind = "Slider",
                        Flag = t6.Flag,
                        Value = t3.Cfg[t6.Flag],
                        Get = function(t8)
                            return t3.Cfg[t8.Flag]
                        end,
                        Set = function(t8, v2, v3)
                            t3.Cfg[t8.Flag] = v2

                            if not v3 and t6.Callback then
                                pcall(t6.Callback, v2)
                            end
                        end,
                    }

                    if t6.Flag then
                        t4.Flags[t6.Flag] = t7
                    end

                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Dropdown = function(self, t6)
                    fn()

                    if t3.Cfg[t6.Flag] == nil then
                        t3.Cfg[t6.Flag] = t6.Default
                    end

                    local raw = page:Dropdown(
                        t6.Name,
                        t6.Flag,
                        t6.Values or t6.Options or {},
                        t6.Multi == true,
                        t6.Description,
                        t6.Callback
                    )

                    local t7 = {
                        Kind = "Dropdown",
                        Flag = t6.Flag,
                        _raw = raw,
                        Value = t3.Cfg[t6.Flag],
                        Get = function(t8)
                            return t3.Cfg[t8.Flag]
                        end,
                        Set = function(t8, v, v2)
                            t3.Cfg[t8.Flag] = v

                            if t8._raw and t8._raw.Refresh then
                                t8._raw.Refresh()
                            end

                            if not v2 and t6.Callback then
                                pcall(t6.Callback, v)
                            end
                        end,
                        Refresh = function(v, lbls) end,
                    }

                    if t6.Flag then
                        t4.Flags[t6.Flag] = t7
                    end

                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Input = function(self, t6)
                    fn()
                    local raw = page:Input(t6.Name, t6.Description, t6.Placeholder or "")

                    local t7 = {
                        Kind = "Input",
                        Flag = t6.Flag,
                        _raw = raw,
                        Value = t6.Default or "",
                        Get = function(t8)
                            if t8._raw then
                                local text = t8._raw.Text
                                if text then
                                    return text
                                end
                            end

                            return t8.Value
                        end,
                        Set = function(t8, s)
                            if t8._raw then
                                t8._raw.Text = tostring(s or "")
                            end
                        end,
                    }

                    if t6.Flag then
                        t4.Flags[t6.Flag] = t7
                    end

                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Button = function(self, t6)
                    fn()

                    page:Button(t6.Name, t6.Description, "Run", function()
                        if t6.Callback then
                            pcall(t6.Callback)
                        end
                    end)

                    local t7 = { Kind = "Button", Name = t6.Name }
                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Paragraph = function(self, t6)
                    fn()

                    local t7 = {
                        Kind = "Paragraph",
                        _raw = page:Info(t6.Content or t6.Title or ""),
                        Title = t6.Title or "",
                        Content = t6.Content or "",
                        Set = function(t8, v)
                            if type(v) == "table" then
                                local v2
                                if v.Content == v2 then
                                    return
                                end
                                t8.Content = v.Content

                                if t8._raw and t8._raw.Set then
                                    t8._raw:Set(tostring(v.Content))
                                end
                            elseif t8._raw then
                                if t8._raw.Set then
                                    t8._raw:Set(tostring(v or ""))
                                end
                            end
                        end,
                    }

                    table.insert(t4.Controls, t7)
                    return t7
                end,
                Label = function(self, s)
                    fn()
                    page:Info(tostring(s or ""))
                end,
            }
        end

        local items = {
            { tabs = { "Home" }, label = "HUB" },
            { tabs = { "Auto", "AutoHub" }, label = "FARMING" },
            { tabs = { "LevelUp", "Potions", "Auto Sell" }, label = "PROGRESSION" },
            { tabs = { "Misc" }, label = "UTILITY" },
        }
        local texts = {}

        for _, item in ipairs(items) do
            for _, tab in ipairs(item.tabs) do
                texts[tab] = item.label
            end
        end

        local text

        local t5 = {
            bot = "star",
            ["trending-up"] = "up",
            ["flask-conical"] = "target",
            coins = "bars",
            heart = "eye",
        }

        local function tab2(t6, v, v2)
            local s = v2
            if t6.Tabs[v] then
                return t6.Tabs[v]
            end
            local text2 = texts[v]

            if text2 and text2 ~= text then
                text = text2
                t3.group(text2)
            end

            local s2 = t5[s]

            if s2 then
                s = s2
            elseif not s then
                s = "star"
            end

            local page = t3.page(v, "", s)

            local t7 = {
                Name = v,
                _page = page,
                Card = function(self, v3, v4)
                    return build(page, (page:Section(v3)))
                end,
            }

            t6.Tabs[v] = t7
            table.insert(t6.Tabs, t7)
            return t7
        end

        t4.Tab = tab2

        function t4:LoadConfig()
            if self.Finished then
                return
            end

            if not self:IsAlive() then
                return
            end
            local setclip
            self.Finished = true
            t3.group("SYSTEM")
            local t6 = t3.page("Settings", "Save configs & keybinds", "eye")
            t6:Section("Config")
            t6:Info("Each run starts with everything off. Save here to restore a setup on your next run.")

            t6:Button(
                "Save config",
                "Write current settings to SoloHub/AnimeDice/Default.json",
                "Save",
                function()
                    if writefile then
                        pcall(function()
                            if not isfolder("SoloHub") then
                                makefolder("SoloHub")
                            end

                            if not isfolder("SoloHub/AnimeDice") then
                                makefolder("SoloHub/AnimeDice")
                            end

                            writefile("SoloHub/AnimeDice/Default.json", http:JSONEncode(t3.Cfg))
                        end)

                        t3.notify("Config", "Saved.")
                        return
                    end

                    t3.notify("Config", "writefile not supported on this executor.")
                end
            )

            t6:Button("Load config", "Apply settings from SoloHub/AnimeDice/Default.json", "Load", function()
                if readfile then
                    local ok = pcall(function()
                        for k, v in pairs((http:JSONDecode(readfile("SoloHub/AnimeDice/Default.json")))) do
                            t3.Cfg[k] = v
                        end
                    end)

                    t3.notify("Config", if ok then "Loaded." else "No saved config found.")
                    return
                end

                t3.notify("Config", "readfile not supported on this executor.")
            end)

            t6:Section("Hub")

            t6:Button("Unload hub", "Stop all automation and close the window", "Unload", function()
                if type(t.SoloHub_AnimeDice_Unload) == "function" then
                    pcall(t.SoloHub_AnimeDice_Unload)
                end
            end)

            local t7 = t3.page("Theme", "Colour the hub your way", "star")
            t7:Section("Accent")

            t7:Dropdown(
                "Accent colour",
                "AccentColor",
                { "White", "Red", "Blue", "Purple", "Gold" },
                false,
                "Toggles, sliders, buttons and the top bar",
                function(v)
                    t3.setAccent(v)
                end
            )

            local t8 = t3.page("Credits", "Solo Hub socials", "eye")
            t8:Section("Links")

            if setclipboard then
                setclip = setclipboard
            else
                if toclipboard then
                    setclip = toclipboard
                else
                    setclip = function() end
                end
            end

            t8:Info("Click a button to copy the link to your clipboard.")

            t8:Button("Website \xc2\xb7 getsolohub.com", nil, "Copy", function()
                setclip("https://getsolohub.com")
                t3.notify("Credits", "Link copied!")
            end)

            t8:Button("Discord server", nil, "Copy", function()
                setclip("https://discord.gg/solohub")
                t3.notify("Credits", "Link copied!")
            end)

            t8:Button("YouTube \xc2\xb7 @YUREVIXSCRIPTS", nil, "Copy", function()
                setclip("https://www.youtube.com/@YUREVIXSCRIPTS")
                t3.notify("Credits", "Link copied!")
            end)
            t3.select(t3.pages[1])
        end

        return t4
    end
end

local obj = mkfn()(t2)
t.__VENXZ_ANIMEDICE_API = obj
t.SoloHubAnimeDiceWindow = { _destroyed = false }

obj:Spawn(function()
    local ok, res = xpcall(function()
        local obj2 = getgenv().__VENXZ_ANIMEDICE_API
        local t3 = getgenv()
        local plrs = game:GetService("Players")
        local rstr = game:GetService("ReplicatedStorage")
        local tp = game:GetService("TeleportService")
        local vimgr = game:GetService("VirtualInputManager")
        local lplr = plrs.LocalPlayer
        local obj3 = obj2:Tab("Home", "star")

        obj3:Card("Solo Hub \xc2\xb7 Anime Dice"):Paragraph({
            Title = "Welcome",
            Content = "Solo Hub for Anime Dice. Enable features from the tabs on the left. RightShift hides the window.",
        })

        local t4 = obj3:Card("Session Stats")
        local t5 = t4:Paragraph({ Title = "Rolls", Content = "0" })
        local t6 = t4:Paragraph({ Title = "Earned", Content = "$0" })
        local t7 = t4:Paragraph({ Title = "Uptime", Content = "0s" })

        obj3:Card("Quick Actions"):Button({
            Name = "Stop All Automation",
            Description = "Turns off every active loop",
            Callback = function()
                if stopAll then
                    stopAll()
                end

                notify("Solo Hub", "All automation stopped.")
            end,
        })

        local obj4 = obj2:Tab("Auto", "bot")
        local obj5 = obj2:Tab("AutoHub", "swords")
        local obj6 = obj2:Tab("LevelUp", "trending-up")
        local obj7 = obj2:Tab("Potions", "flask-conical")
        local obj8 = obj2:Tab("Auto Sell", "coins")
        local obj9 = obj2:Tab("Misc", "settings")
        local network = rstr:WaitForChild("Network")
        local framework = rstr:WaitForChild("Framework")
        local features = framework:WaitForChild("Features")

        local t8 = {
            RollDice = network.RollService.RF.RollDice,
            SellInventory = network.SellService.RF.SellInventory,
            CollectBalance = network.PlotService.RE.CollectBalance,
            EquipBest = network.PlotService.RE.EquipBest,
            LevelUpSlot = network.PlotService.RE.LevelUpSlot,
            BuyDice = network.DiceShopService.RE.BuyDice,
            EquipDice = network.DiceShopService.RE.EquipDice,
            Rebirth = network.RebirthService.RE.Rebirth,
            BuyUpgrade = network.RE.BuyUpgrade,
            ClaimQuest = network.QuestService.RE.Claim,
            PlayTower = network.Towers.RF.PlayTower,
            CompleteFloor = network.Towers.RF.CompleteTowerFloor,
            CancelTower = network.Towers.RF.CancelTower,
            EquipTowerTeam = network.Towers.RE.EquipBestTowerTeam,
            GradeRoll = network.GradeService.RE.Roll,
            TraitRoll = network.TraitService.RE.Roll,
            UseBoost = network.BoostService.RE.Use,
        }

        local opts = {
            "Common",
            "Uncommon",
            "Rare",
            "Epic",
            "Legendary",
            "Mythical",
            "Divine",
            "Exotic",
            "Celestial",
            "Exclusive",
            "Secret1",
            "Secret2",
        }

        local words = { "Silver", "Gold", "Emerald", "Diamond", "Ruby", "Rainbow" }

        local opts2 = {
            "Luck",
            "Fortune",
            "Roll Speed",
            "Unit Storage",
            "Money",
            "Sell",
            "Damage",
            "Health",
            "Walkspeed",
        }

        local t9 = {
            I = true,
            II = true,
            III = true,
            IV = true,
            V = true,
            VI = true,
            VII = true,
            VIII = true,
            IX = true,
            X = true,
            XI = true,
            XII = true,
        }

        local flag = false
        local loops = {}
        local toggles = {}
        obj2.Loops = loops
        obj2.Toggles = toggles
        local obj10

        local function fn()
            local flag2
            local alive = obj2:IsAlive()

            if alive then
                local flag3 = flag

                if flag3 then
                    flag2 = not flag3
                else
                    return lplr.Parent ~= nil
                end
            else
                flag2 = alive
            end

            return flag2
        end

        local function try(v, v2)
            obj2:Spawn(function()
                pcall(function()
                    obj2:Notify(v, v2, 3)
                end)
            end)
        end

        local function try2(obj11, t10)
            if not obj11 then
                return
            end

            obj2:Spawn(function()
                pcall(function()
                    obj11:Set(t10)
                end)
            end)
        end

        local function fn2(value)
            local set = {}

            if type(value) == "table" then
                for _, v in ipairs(value) do
                    set[tostring(v)] = true
                end

                return set
            end

            if type(value) ~= "string" then
                return set
            end
            set[value] = true
            return set
        end

        local function fn3(value)
            if type(value) == "table" then
                return value[1]
            end
            return value
        end

        local function fn4(n)
            local n2 = tonumber(n) or 0
            local items = {
                { 1000000000000000, "Q" },
                { 1000000000000, "T" },
                { 1000000000, "B" },
                { 1000000, "M" },
                { 1000, "k" },
            }

            for _, item in ipairs(items) do
                local t10 = item
                if item[1] <= n2 then
                    local t11 = t10
                    return ("%.2f%s").format("%.2f%s", n2 / t11[1], t11[2])
                end
            end

            return tostring(math.floor(n2))
        end

        local words2 = { "k", "M", "B", "T", "Qd", "Qn", "Sx", "Sp", "Oc", "No", "Dc" }

        local function fn5(chance)
            local n = tonumber(chance) or 0

            local idx = 0

            if n >= 1000 then
                while true do
                    if idx < #words2 then
                        n /= 1000
                        idx += 1
                        if not (n >= 1000) then
                            break
                        end
                    else
                        break
                    end
                end
            end

            return (
                if n >= 100
                    then tostring(math.floor(n + 0.5))
                    else (if idx == 0
                        then tostring(math.floor(n + 0.5))
                        else ("%.1f").format("%.1f", n):gsub("%.0$", ""))
            ) .. (words2[idx] or "")
        end

        local t10 = {}

        local function try3(s, framework2)
            local fchild = framework2 or features

            for s2 in s:gmatch("[^%.]+") do
                if fchild then
                    fchild = fchild:FindFirstChild(s2)
                end
            end

            if not fchild then
                return nil
            end
            if t10[fchild] then
                return t10[fchild]
            end
            local ok2, res2 = pcall(require, fchild)

            if not (ok2 and res2) then
                return nil
            end
            t10[fchild] = res2
            return res2
        end

        local function try4(s)
            local t11 = try3("Data.DataController")
            if not t11 then
                return nil
            end

            local ok2, res2 = pcall(function()
                return t11[s]()
            end)

            if ok2 then
                return res2
            end
            return nil
        end

        local function try5(name)
            local t11 = try3("Inventory.EntryRegistry")

            if not t11 then
                return nil
            end
            local ok2, res2 = pcall(t11.getEntryConfig, name)

            if ok2 and res2 then
                return res2
            end

            return nil
        end

        local function try6(name, fn6, n, hidden)
            local v
            local cnt = 0
            local flag2 = false

            local t11 = {
                Name = name,
                Hidden = hidden,
                IsOn = function()
                    return flag2
                end,
                Set = function(v2)
                    flag2 = if v2 then true else false
                    cnt += 1

                    if v then
                        obj2:Cancel(v)
                        v = nil
                    end

                    if not flag2 then
                        return
                    end
                    local u1_3 = cnt

                    local function fn7()
                        local flag3 = flag2
                        local flag4 = flag2

                        if flag3 then
                            flag4 = u1_3 == cnt
                            if flag4 then
                                return (fn())
                            end
                        end

                        return flag4
                    end

                    v = obj2:Spawn(function()
                        while fn7() do
                            local ok2, res2 = pcall(fn6, fn7)
                            local n2 = res2

                            if ok2 then
                                if type(n2) == "number" then
                                    if not n2 then
                                        n2 = n
                                    end
                                else
                                    n2 = n
                                end
                            else
                                warn("[Venxz CSK] " .. name .. ": " .. tostring(n2))
                                n2 = n
                            end

                            task.wait(math.max(tonumber(n2) or 1, 0.1))
                        end
                    end)
                end,
            }

            loops[#loops + 1] = t11
            return t11
        end

        local function fn6(obj11, name, flag2, t11, fn7)
            local t12 = obj11:Toggle({
                Name = name,
                Flag = flag2,
                Callback = function(v)
                    local flag3 = t11.IsOn()
                    t11.Set(v)
                    if fn7 then
                        fn7(v, flag3)
                    end
                end,
            })

            toggles[#toggles + 1] = t12
        end

        local function try7()
            for _, toggle in ipairs(toggles) do
                pcall(function()
                    toggle:Set(false)
                end)
            end

            for _, loop in ipairs(loops) do
                loop.Set(false)
            end
        end

        local function try8()
            if flag then
                return
            end
            flag = true

            for _, loop in ipairs(loops) do
                loop.Set(false)
            end

            if obj10 then
                obj10:Disconnect()
                obj10 = nil
            end

            pcall(function()
                obj2:Destroy()
            end)

            t3.VenxzCSK_AnimeDice_Unload = nil
        end

        t3.VenxzCSK_AnimeDice_Unload = try8
        obj2.OnClose = try8
        local now = os.clock()
        local n = 0

        obj2:Spawn(function()
            local content

            while obj2:IsAlive() do
                local n3 = os.clock() - now
                local n4 = math.floor(n3 / 3600)
                local n5 = math.floor(n3 % 3600 / 60)
                local n2 = math.floor(n3 % 60)
                local flag2 = n4 > 0

                if flag2 then
                    content = ("%dh %dm").format("%dh %dm", n4, n5)
                    flag2 = content
                end

                if not flag2 then
                    content = n5 > 0
                    flag2 = content

                    if flag2 then
                        content = ("%dm %ds").format("%dm %ds", n5, n2)
                        flag2 = content
                    end
                end

                if not flag2 then
                    content = ("%ds").format("%ds", n2)
                end

                try2(t7, { Content = content })
                try2(t5, { Content = tostring(rollCount) })
                try2(t6, { Content = "$" .. fn4(n) })
                task.wait(2)
            end
        end)

        local t11 = obj4:Card("Roll")
        local n2 = 0
        local now2 = os.clock()
        local last = "\xe2\x80\x94"
        local t12 = t11:Paragraph({ Title = "Fast Roll", Content = "Idle." })

        local function try9()
            local t13 = try3("Buffs.BuffController")

            if not t13 then
                return 2.5
            end
            local ok2, res2 = pcall(t13.GetBuff, "Roll Duration")

            if ok2 and type(res2) == "number" then
                return math.max(res2, 0)
            end

            return 2.5
        end

        local function try10()
            local t13 = try3("Buffs.BuffController")
            local v = try4("Inventory")

            if not t13 then
                local v2
                return v2
            end
            local v2

            if type(v) == "table" then
                local cnt = 0

                for _, t14 in pairs(v) do
                    local name = try5(t14.name)

                    if name and name.kind == "Unit" then
                        cnt += 1
                    end
                end

                local ok2, res2 = pcall(t13.GetBuff, "Unit Storage")
                local ok3, res3 = pcall(t13.GetBuff, "Rolls")
                v2 = res3
                local n3 = (tonumber(res2) or 100) + (tonumber(v2) or 1)
                if n3 then
                    return cnt, n3 - 1
                end
            end

            return v2
        end

        local function fn7(s)
            local n3, n4 = try10()
            local n5 = os.clock() - now2
            local n6 = if n5 > 1 then (n2 / n5 * 60 or 0) else 0
            local buf = {
                (("Server cooldown: %.2fs").format("Server cooldown: %.2fs", try9())),
                (("Rolls: %d (%.1f/min)").format("Rolls: %d (%.1f/min)", n2, n6)),
                "Last: " .. last,
                if n3
                    then (("Inventory: %d/%d units").format("Inventory: %d/%d units", n3, n4) or "Inventory: ?")
                    else "Inventory: ?",
            }

            if n3 and n4 and n4 <= n3 then
                buf[#buf + 1] = "Inventory full \xe2\x80\x94 enable Auto Sell."
            end

            if s then
                buf[#buf + 1] = s
            end

            try2(t12, { Title = "Fast Roll", Content = table.concat(buf, "\n") })
        end

        local t13 = try6("Fast Roll", function()
            local ok2, res2 = pcall(function()
                return t8.RollDice:InvokeServer()
            end)

            if not (ok2 and type(res2) == "table" and #res2 > 0) then
                return 0.2
            end
            n2 = n2 + #res2
            local buf = {}

            for _, re in ipairs(res2) do
                local n3 = #buf + 1
                local s = if re.mutation
                    then re.mutation .. " " .. tostring(re.result)
                    else tostring(re.result)
                buf[n3] = s
            end

            last = table.concat(buf, ", ")

            if #last > 60 then
                last = last:sub(1, 57) .. "..."
            end

            return math.max(try9() - 0.25, 0.1)
        end, 0.2)

        local t14 = try6("Roll status", function()
            fn7()
            return 2
        end, 2, true)

        fn6(t11, "Fast Roll", "AnimeDiceFastRoll", t13, function(v)
            if v then
                local now3 = os.clock()
                n2 = 0
                now2 = now3
                t14.Set(true)
                return
            end

            t14.Set(false)
            fn7("Stopped.")
        end)

        t11:Button({
            Name = "Reset roll counter",
            Callback = function()
                local now3 = os.clock()
                n2 = 0
                now2 = now3
                last = "\xe2\x80\x94"
                fn7()
            end,
        })

        local t15 = obj4:Card("Plot")
        local n3 = 15
        local n4 = 10

        local function try9()
            local t16 = try3("Plot.PlotConfig")
            local v = try4("Slots")

            if not (t16 and type(v) == "table") then
                return {}, 0
            end
            local n5 = tonumber(try4("Rebirth")) or 0
            local ok2, res2 = pcall(t16.GetMaxSlots)
            local n6 = if ok2 then (tonumber(res2) or 13) else 13
            local t17 = {}
            local sum = 0

            for i = 1, n6 do
                local ok3, res3 = pcall(t16.GetSlotRebirthRequirement, i)

                if (if ok3 then (tonumber(res3) or 1 / 0) else (1 / 0)) <= n5 then
                    local t18 = v[tostring(i)]

                    if t18 then
                        local n7 = tonumber(t18.balance)

                        if n7 and n7 > 0 then
                            t17[#t17 + 1] = i
                            sum += n7
                        end
                    end
                end
            end

            return t17, sum
        end

        local function try10()
            local t16, n5 = try9()

            for _, v in ipairs(t16) do
                pcall(function()
                    t8.CollectBalance:FireServer(v)
                end)

                task.wait(0.05)
            end

            return #t16, n5
        end

        local t16 = try6("Auto Collect", function()
            try10()
            return n3
        end, 15)

        local t17 = try6("Auto Equip Best", function()
            pcall(function()
                t8.EquipBest:FireServer()
            end)

            return n4
        end, 10)

        fn6(t15, "Auto Collect", "AnimeDiceAutoCollect", t16)

        t15:Slider({
            Name = "Collect interval",
            Min = 1,
            Max = 60,
            Default = 15,
            Step = 1,
            Suffix = "s",
            Flag = "AnimeDiceCollectInterval",
            Callback = function(v)
                n3 = math.max(tonumber(v) or 15, 1)
            end,
        })

        fn6(t15, "Auto Equip Best", "AnimeDiceAutoEquipBest", t17)

        t15:Slider({
            Name = "Equip interval",
            Min = 2,
            Max = 120,
            Default = 10,
            Step = 1,
            Suffix = "s",
            Flag = "AnimeDiceEquipInterval",
            Callback = function(v)
                n4 = math.max(tonumber(v) or 10, 2)
            end,
        })

        t15:Button({
            Name = "Collect now",
            Callback = function()
                obj2:Spawn(function()
                    local n5, n6 = try10()

                    if n6 then
                        n = n + n6
                    end

                    if n5 > 0 then
                        try(
                            "Collect",
                            ("%d slots \xc2\xb7 +$%s").format("%d slots \xc2\xb7 +$%s", n5, fn4(n6))
                                or "Nothing to collect."
                        )
                        return
                    end

                    try("Collect", "Nothing to collect.")
                end)
            end,
        })

        local t18 = obj4:Card("Dice")

        local function try9()
            local t19 = try3("Rolling.Dice")

            if not t19 then
                return {}
            end
            local ok2, res2 = pcall(t19.GetAll)

            if not ok2 then
                return {}
            end
            if type(res2) ~= "table" then
                return {}
            end
            local t20 = {}

            for k, re in pairs(res2) do
                if type(re) == "table" and re.price then
                    t20[#t20 + 1] = { name = k, price = re.price, luck = re.luck or 0 }
                end
            end

            table.sort(t20, function(a, b)
                return a.price > b.price
            end)

            return t20
        end

        local function fn8()
            local v = try4("OwnedDice")
            local n5 = tonumber(try4("Money")) or 0
            local v2 = try4("Dice")

            if type(v) == "table" and v then
                return v, n5, v2
            end

            return {}, n5, v2
        end

        local function equipped()
            local t19, n5, v = fn8()
            local name
            local luck

            for _, t20 in ipairs(try9()) do
                if t19[t20.name] then
                    if luck then
                        if luck < t20.luck then
                            name = t20.name
                            luck = t20.luck
                        end
                    elseif not luck then
                        name = t20.name
                        luck = t20.luck
                    end
                end
            end

            if not (name and v ~= name) then
                return nil
            end
            pcall(function()
                t8.EquipDice:FireServer(name)
            end)

            return name
        end

        local function try10()
            local t19, n5 = fn8()
            local n6 = n5
            local cnt = 0

            for _, t20 in ipairs(try9()) do
                if not t19[t20.name] and t20.price <= n6 then
                    pcall(function()
                        t8.BuyDice:FireServer(t20.name)
                    end)

                    n6 -= t20.price
                    cnt += 1
                    task.wait(0.6)
                end
            end

            if cnt > 0 then
                task.wait(0.6)
                equipped()
            end
        end

        fn6(t18, "Auto Buy Dice", "AnimeDiceAutoBuyDice", (try6("Auto Buy Dice", function()
            try10()
            return 5
        end, 5)))

        t18:Button({
            Name = "Equip best owned dice",
            Callback = function()
                obj2:Spawn(function()
                    local name = equipped()
                    try("Dice", if name then "Equipped: " .. name else "Already the best.")
                end)
            end,
        })

        local t19 = obj4:Card("Upgrades")
        local t20 = fn2(opts2)

        local function fn9(v)
            local v2, s = tostring(v):match("^(.*)%s+(%S+)$")

            if v2 and t9[s] then
                return v2
            end

            return nil
        end

        local function try9(fn10)
            local v = try3("Upgrades.Upgrades")
            local t21 = try3("Upgrades.TreeStructure")
            local v2 = try4("Upgrades")

            if not v then
                return 0
            end
            if not t21 then
                return 0
            end
            if type(v2) ~= "table" then
                return 0
            end
            if type(v) ~= "table" then
                return 0
            end
            local n5 = tonumber(try4("Money")) or 0

            local set = {}

            for k, v3 in pairs(v2) do
                if v3 then
                    set[k] = true
                end
            end

            local t22 = {}

            for k, v3 in pairs(v) do
                local v4 = fn9(k)

                if v4 and t20[v4] and not set[k] and type(v3) == "table" and v3.price then
                    t22[#t22 + 1] = { name = k, price = v3.price }
                end
            end

            table.sort(t22, function(a, b)
                return a.price < b.price
            end)

            local cnt = 0

            while fn10() do
                local more = false

                for _, t23 in ipairs(t22) do
                    if not set[t23.name] and t23.price <= n5 then
                        local ok2, res2 = pcall(t21.GetParent, t23.name)

                        if not (ok2 and res2 and res2 ~= "Start" and not set[res2]) then
                            pcall(function()
                                t8.BuyUpgrade:FireServer(t23.name)
                            end)

                            set[t23.name] = true
                            n5 -= t23.price
                            cnt += 1
                            task.wait(0.1)
                            more = true
                        end
                    end
                end

                if not more then
                    break
                end
            end

            return cnt
        end

        fn6(t19, "Auto Upgrades", "AnimeDiceAutoUpgrades", (try6("Auto Upgrades", function(fn10)
            try9(fn10)
            return 5
        end, 5)))

        t19:Dropdown({
            Name = "Branches to upgrade",
            Options = opts2,
            Default = table.clone(opts2),
            Multi = true,
            Flag = "AnimeDiceUpgradeBranches",
            Callback = function(v)
                t20 = fn2(v)
            end,
        })

        t19:Button({
            Name = "Buy available upgrades",
            Callback = function()
                obj2:Spawn(function()
                    local s

                    local n5 = try9(function()
                        return true
                    end)

                    if n5 > 0 then
                        local v = ("%d upgrade(s) bought").format("%d upgrade(s) bought", n5)

                        if v then
                            s = v
                            try("Upgrades", s)
                            return
                        end
                    end

                    s = "Nothing affordable."
                    try("Upgrades", s)
                end)
            end,
        })

        local t21 = obj4:Card("Quests")

        local function try9()
            local t22 = try3("Data.DataController")
            local t23 = try3("Quests.QuestConfig")
            if not t22 then
                return 0
            end

            if not t23 then
                return 0
            end
            local periods = t23.Periods or {}
            local cnt = 0

            for _, item in ipairs({ "Daily", "Weekly" }) do
                local ok2, res2 = pcall(function()
                    return t22.Quests[item]()
                end)

                if ok2 and type(res2) == "table" then
                    local progress = res2.progress or {}
                    local claimed = res2.claimed or {}
                    local period = periods[item]

                    local quests = if period then period.quests or {} else {}

                    for _, quest in ipairs(quests) do
                        if quest.target <= (progress[quest.id] or 0) and not claimed[quest.id] then
                            pcall(function()
                                t8.ClaimQuest:FireServer(item, quest.id, res2.expiresAt)
                            end)

                            cnt += 1
                            task.wait(0.25)
                        end
                    end
                end
            end

            return cnt
        end

        fn6(t21, "Auto Claim Quests", "AnimeDiceAutoClaimQuests", (try6("Auto Claim Quests", function()
            try9()
            return 10
        end, 10)))

        t21:Button({
            Name = "Claim now",
            Callback = function()
                obj2:Spawn(function()
                    local s
                    local n5 = try9()

                    if n5 > 0 then
                        local v = ("%d quest(s) claimed").format("%d quest(s) claimed", n5)

                        if v then
                            s = v
                            try("Quests", s)
                            return
                        end
                    end

                    s = "Nothing to claim."
                    try("Quests", s)
                end)
            end,
        })

        local t22 = obj4:Card("Rebirth")

        local function try9()
            local t23 = try3("Rebirth.Rebirths")

            if not t23 then
                local v
                return v
            end
            local n5 = tonumber(try4("Rebirth")) or 0
            local n6 = tonumber(try4("Money")) or 0
            local ok2, res2 = pcall(t23.GetNext, n5)

            if ok2 and res2 then
                return n5, n6, res2
            end

            return n5, n6, nil
        end

        local function hasany()
            local n5, n6, t23 = try9()

            if not n5 then
                return false
            end
            if not t23 then
                return false
            end
            if n6 < t23.cost then
                return false
            end

            pcall(function()
                t8.Rebirth:FireServer()
            end)

            task.wait(1)
            local n7 = try9()

            if not (n7 and n5 < n7) then
                return false
            end
            local t24 = table.pack(
                ("Rebirth %d \xc2\xb7 luck x%s").format(
                    "Rebirth %d \xc2\xb7 luck x%s",
                    n7,
                    tostring(t23.luckMultiplier)
                )
            )
            try("Rebirth", table.unpack(t24, 1, t24.n))
            return true
        end

        fn6(t22, "Auto Rebirth", "AnimeDiceAutoRebirth", (try6("Auto Rebirth", function()
            hasany()
            return 3
        end, 3)))

        t22:Button({
            Name = "Rebirth now",
            Callback = function()
                obj2:Spawn(function()
                    local v, n5, t23 = try9()

                    if v then
                        if not t23 then
                            try("Rebirth", ("Max level reached (%d).").format("Max level reached (%d).", v))
                            return
                        end
                        if hasany() then
                            return
                        end

                        if t23.cost <= n5 then
                            try("Rebirth", "Rebirth did not go through.")
                            return
                        end
                        try("Rebirth", ("Missing $%s.").format("Missing $%s.", fn4(t23.cost - n5)))
                        return
                    end

                    try("Rebirth", "Game data not loaded yet.")
                end)
            end,
        })

        local t23 = obj6:Card("Auto Level Up")
        local t24 = obj6:Card("Settings")
        local s = "Common"
        local n5 = 10

        local function try9(fn10)
            local v = try3("Inventory.EntryRegistry")
            local t25 = try3("Other.Rarities", framework)
            local t26 = try3("Inventory.Kinds.Unit.UnitUtil")
            local v2 = try4("Slots")
            local v3 = try4("Inventory")

            if not v then
                return 0
            end
            if not t25 then
                return 0
            end

            if not t26 then
                return 0
            end
            if type(v2) ~= "table" then
                return 0
            end
            if type(v3) ~= "table" then
                return 0
            end
            local ok2, res2 = pcall(function()
                return t25.Get(s).sortOrder
            end)

            local n6 = res2

            if ok2 then
                if not n6 then
                    n6 = 0
                end
            else
                n6 = 0
            end

            local cnt = 0

            for k, t27 in pairs(v2) do
                local num = tonumber(k)

                if num and t27.unitId then
                    local t28 = v3[t27.unitId]

                    if t28 then
                        local name = try5(t28.name)

                        if name and name.kind == "Unit" then
                            local name2 = name

                            local ok3, res3 = pcall(function()
                                return t25.Get(name2.getRarity(t28.attributes or {})).sortOrder
                            end)

                            if ok3 and n6 <= res3 then
                                local n7 = nil
                                local n8 = 0

                                while fn10() do
                                    local v4 = try4("Inventory")

                                    if type(v4) == "table" then
                                        local t29 = v4[t27.unitId]

                                        if t29 then
                                            local n9 = tonumber((t29.attributes or {}).level) or 1

                                            if n5 <= n9 then
                                                break
                                            end
                                            if n9 == n7 then
                                                n8 += 1
                                                if n8 >= 8 then
                                                    break
                                                end
                                            else
                                                n8 = 0
                                            end

                                            local n10 = tonumber(try4("Money")) or 0
                                            local ok4, res4 =
                                                pcall(t26.GetLevelPrice, t29.name, t29.attributes)

                                            if ok4 then
                                                if type(res4) == "number" then
                                                    if n10 < res4 then
                                                        break
                                                    end
                                                    pcall(function()
                                                        t8.LevelUpSlot:FireServer(num)
                                                    end)

                                                    cnt += 1
                                                    task.wait(0.15)
                                                    n7 = n9
                                                else
                                                    break
                                                end
                                            else
                                                break
                                            end
                                        else
                                            break
                                        end
                                    else
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end

            return cnt
        end

        fn6(t23, "Auto Level Up", "AnimeDiceAutoLevelUp", (try6("Auto Level Up", function(fn10)
            try9(fn10)
            return 6
        end, 6)))

        t23:Button({
            Name = "Run a pass",
            Callback = function()
                obj2:Spawn(function()
                    local s2

                    local n6 = try9(function()
                        return true
                    end)

                    if n6 > 0 then
                        local v = ("%d level(s)").format("%d level(s)", n6)

                        if v then
                            s2 = v
                            try("Level Up", s2)
                            return
                        end
                    end

                    s2 = "Nothing to level."
                    try("Level Up", s2)
                end)
            end,
        })

        t24:Dropdown({
            Name = "Minimum rarity (plotted units)",
            Options = opts,
            Default = "Common",
            Flag = "AnimeDiceLevelUpRarity",
            Callback = function(v)
                s = fn3(v) or "Common"
            end,
        })

        t24:Input({
            Name = "Target level",
            Placeholder = "10",
            Default = "10",
            Flag = "AnimeDiceLevelUpTarget",
            Callback = function(v)
                local num = tonumber(v)

                if num then
                    if num >= 1 then
                        n5 = math.floor(num)
                        return
                    end
                    try("Level Up", "Invalid target level.")
                    return
                end

                try("Level Up", "Invalid target level.")
            end,
        })

        obj5:Card("Auto Hub"):Paragraph({
            Title = "Auto Hub",
            Content = "Automatically farms towers and rolls for units. Configure each section below and enable the toggles to start.",
        })

        local t25 = obj5:Card("Towers")
        local s2 = "Dragon Tower"
        local flag2 = true

        local function try9()
            local v, names, v2, v3
            local t26 = try3("Towers.Towers")
            local t27 = {}

            if t26 then
                local ok2, res2 = pcall(t26.GetAll)

                if ok2 then
                    if type(res2) == "table" then
                        for k, re in pairs(res2) do
                            local n6 = #t27 + 1

                            local order = if type(re) == "table" then re.order or 0 else 0

                            t27[n6] = { name = k, order = order }
                        end

                        table.sort(t27, function(a, b)
                            return a.order < b.order
                        end)

                        names = {}
                        local iter, state, ctl = ipairs(t27)
                        v2 = iter
                        v = state
                        v3 = ctl
                    else
                        names = {}
                        local iter, state, ctl = ipairs(t27)
                        v2 = iter
                        v = state
                        v3 = ctl
                    end
                else
                    names = {}
                    local iter, state, ctl = ipairs(t27)
                    v2 = iter
                    v = state
                    v3 = ctl
                end
            else
                names = {}
                local iter, state, ctl = ipairs(t27)
                v2 = iter
                v = state
                v3 = ctl
            end

            for _, t28 in v2, v, v3 do
                names[#names + 1] = t28.name
            end

            if #names == 0 then
                return { "Dragon Tower" }
            end

            return names
        end

        local function try10()
            local ok2, res2 = pcall(function()
                return t8.CompleteFloor:InvokeServer()
            end)

            if not ok2 then
                return nil
            end
            if type(res2) ~= "table" then
                return nil
            end
            for _, re in ipairs(res2) do
                if re.action == "ended" then
                    return "ended"
                end
            end

            return "running"
        end

        local function try11(fn10)
            while fn10() do
                if try10() == "running" then
                    task.wait(0.5)
                else
                    break
                end
            end

            if not fn10() then
                return
            end
            local ok2, res2 = pcall(function()
                return t8.PlayTower:InvokeServer(s2)
            end)

            if not ok2 then
                return
            end
            if not res2 then
                return
            end
            local now3 = os.clock()

            while fn10() do
                local name = try10()

                if name == "ended" then
                    return
                end
                if name == "running" then
                    now3 = os.clock()
                elseif os.clock() - now3 > 180 then
                    return
                end

                task.wait(0.5)
            end
        end

        fn6(
            t25,
            "Auto Tower",
            "AnimeDiceAutoTower",
            try6("Auto Tower", function(fn10)
                if flag2 then
                    pcall(function()
                        t8.EquipTowerTeam:FireServer()
                    end)

                    task.wait(1.1)
                end

                try11(fn10)
                return 3.1
            end, 3.1),
            function(v, v2)
                if not (not v and v2) then
                    return
                end
                obj2:Spawn(function()
                    pcall(function()
                        t8.CancelTower:InvokeServer()
                    end)
                end)
            end
        )

        t25.Dropdown(t25, {
            Name = "Difficulty",
            Options = try9(),
            Default = "Dragon Tower",
            Flag = "AnimeDiceTowerDifficulty",
            Callback = function(v)
                s2 = fn3(v) or "Dragon Tower"
            end,
        })

        t25:Toggle({
            Name = "Re-equip before each run",
            Default = true,
            Flag = "AnimeDiceTowerReEquip",
            Callback = function(v)
                flag2 = v
            end,
        })

        t25:Button({
            Name = "Equip best team",
            Callback = function()
                obj2:Spawn(function()
                    pcall(function()
                        t8.EquipTowerTeam:FireServer()
                    end)

                    task.wait(1.1)
                    try("Towers", "Team updated.")
                end)
            end,
        })

        local function try9(t26)
            local t27 = {}
            local dtgt = t26.defaultTarget
            local flag3 = false
            local t28 = obj5:Card(t26.name)

            local function fn10()
                local tpath = try3(t26.tiersPath)
                local t29 = {}

                if type(tpath) ~= "table" then
                    return t29
                end
                for k, t30 in pairs(tpath) do
                    t29[#t29 + 1] = { name = k, order = t30.order or 0, protected = t30.protected }
                end

                table.sort(t29, function(a, b)
                    return a.order < b.order
                end)

                return t29
            end

            local function try2()
                local v = try4("Inventory")

                if type(v) ~= "table" then
                    return {}
                end
                local t29 = {}

                for k, t30 in pairs(v) do
                    local name = try5(t30.name)

                    if name and name.kind == "Unit" then
                        local attrs = t30.attributes or {}
                        local ok2, res2 = pcall(name.chance, attrs)
                        local chance = if ok2 then (tonumber(res2) or 0) else 0
                        local lbl = ("1 in %s \xc2\xb7 %s%s").format(
                            "1 in %s \xc2\xb7 %s%s",
                            fn5(chance),
                            t30.name,
                            if attrs.mutation then " (" .. tostring(attrs.mutation) .. ")" else ""
                        )
                        t29[#t29 + 1] = { key = k, label = lbl, chance = chance }
                    end
                end

                table.sort(t29, function(a, b)
                    if a.chance == b.chance then
                        return a.label < b.label
                    end
                    return a.chance > b.chance
                end)

                return t29
            end

            local function getlbls()
                local lbls = {}
                local set = {}

                for _, t29 in ipairs(try2()) do
                    if not set[t29.label] then
                        set[t29.label] = true
                        lbls[#lbls + 1] = t29.label
                    end
                end

                return lbls
            end

            local function fn11(fn12)
                local tpath = try3(t26.tiersPath)
                local v = try4("Inventory")

                if type(tpath) == "table" and type(v) == "table" then
                    local t29 = v[t26.currency]

                    if t29 then
                        local n6 = tonumber(t29.amount)

                        if n6 and not (n6 <= 0) then
                            local order = (tpath[dtgt] or {}).order or 0
                            local cnt = 0

                            for _, t30 in ipairs(try2()) do
                                if n6 <= 0 then
                                    break
                                elseif fn12() then
                                    if t27[t30.label] and n6 > 0 and fn12() then
                                        local v2 = try4("Inventory")

                                        if type(v2) == "table" then
                                            local t31 = v2[t30.key]

                                            if t31 then
                                                local n7
                                                local attrs = t31.attributes

                                                if attrs then
                                                    attrs = t31.attributes[t26.attribute]

                                                    if attrs then
                                                        attrs = tpath[attrs]

                                                        if attrs then
                                                            local order2 = attrs.order

                                                            if order2 then
                                                                n7 = order2
                                                            else
                                                                n7 = 0
                                                            end
                                                        else
                                                            n7 = 0
                                                        end
                                                    else
                                                        n7 = 0
                                                    end
                                                else
                                                    n7 = 0
                                                end

                                                if not (order <= n7) then
                                                    if not (attrs and attrs.protected and not flag3) then
                                                        local fn13 = pcall

                                                        local fn14 = function()
                                                            t26.remote:FireServer(t30.key, flag3)
                                                        end

                                                        while true do
                                                            fn13(fn14)
                                                            n6 -= 1
                                                            cnt += 1
                                                            task.wait(0.3)

                                                            if n6 > 0 then
                                                                if fn12() then
                                                                    local v3 = try4("Inventory")

                                                                    if type(v3) == "table" then
                                                                        local t32 = v3[t30.key]

                                                                        if t32 then
                                                                            local n8
                                                                            local attrs2 = t32.attributes

                                                                            if attrs2 then
                                                                                attrs2 =
                                                                                    t32.attributes[t26.attribute]

                                                                                if attrs2 then
                                                                                    attrs2 = tpath[attrs2]

                                                                                    if attrs2 then
                                                                                        local order2 =
                                                                                            attrs2.order

                                                                                        if order2 then
                                                                                            n8 = order2
                                                                                        else
                                                                                            n8 = 0
                                                                                        end
                                                                                    else
                                                                                        n8 = 0
                                                                                    end
                                                                                else
                                                                                    n8 = 0
                                                                                end
                                                                            else
                                                                                n8 = 0
                                                                            end

                                                                            if order <= n8 then
                                                                                break
                                                                            end
                                                                            if attrs2 then
                                                                                if attrs2.protected then
                                                                                    if not flag3 then
                                                                                        break
                                                                                    end
                                                                                end
                                                                            end

                                                                            fn13 = pcall

                                                                            fn14 = function()
                                                                                t26.remote:FireServer(
                                                                                    t30.key,
                                                                                    flag3
                                                                                )
                                                                            end
                                                                        else
                                                                            break
                                                                        end
                                                                    else
                                                                        break
                                                                    end
                                                                else
                                                                    break
                                                                end
                                                            else
                                                                break
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                else
                                    break
                                end
                            end

                            return cnt
                        end
                    end
                end

                return 0
            end

            local t29 = try6("Auto " .. t26.name, function(fn12)
                fn11(fn12)
                return 6
            end, 6)

            fn6(t28, "Auto " .. t26.name, t26.flags.enabled, t29)

            local t30 = t28.Dropdown(t28, {
                Name = "Units to " .. t26.name:lower() .. " (rarest first)",
                Options = getlbls(),
                Default = {},
                Multi = true,
                Flag = t26.flags.units,
                Callback = function(v)
                    t27 = fn2(v)
                end,
            })

            t28:Button({
                Name = "Refresh unit list",
                Callback = function()
                    local try

                    do
                        local lbls = getlbls()

                        try = function()
                            pcall(function()
                                t30:Refresh(lbls)
                            end)
                        end
                    end

                    obj2:Spawn(try)
                end,
            })

            local opts3 = {}
            local name = "?"

            for _, t31 in ipairs((fn10())) do
                opts3[#opts3 + 1] = t31.name

                if t31.protected and name == "?" then
                    name = t31.name
                end
            end

            t28.Dropdown(t28, {
                Name = "Minimum " .. t26.name:lower(),
                Options = opts3,
                Default = t26.defaultTarget,
                Flag = t26.flags.target,
                Callback = function(v)
                    dtgt = fn3(v) or t26.defaultTarget
                end,
            })

            t28.Toggle(t28, {
                Name = ("Overwrite protected (%s+)").format("Overwrite protected (%s+)", name),
                Flag = t26.flags.overwrite,
                Callback = function(v)
                    flag3 = v
                end,
            })

            t28:Button({
                Name = "Run a pass",
                Callback = function()
                    obj2:Spawn(function()
                        local s3

                        local n6 = fn11(function()
                            return fn()
                        end)

                        local name2 = t26.name

                        if n6 > 0 then
                            local v = ("%d roll(s)").format("%d roll(s)", n6)

                            if v then
                                s3 = v
                                try(name2, s3)
                                return
                            end
                        end

                        s3 = "Nothing to roll."
                        try(name2, s3)
                    end)
                end,
            })
        end

        try9({
            name = "Grade",
            attribute = "grade",
            currency = "Gems",
            remote = t8.GradeRoll,
            tiersPath = "Grades.Grades",
            defaultTarget = "S",
            flags = {
                enabled = "AnimeDiceAutoGrade",
                units = "AnimeDiceGradeUnits",
                target = "AnimeDiceGradeTarget",
                overwrite = "AnimeDiceGradeOverwrite",
            },
        })

        try9({
            name = "Trait",
            attribute = "trait",
            currency = "Trait Reroll",
            remote = t8.TraitRoll,
            tiersPath = "Traits.Traits",
            defaultTarget = "Damage I",
            flags = {
                enabled = "AnimeDiceAutoTrait",
                units = "AnimeDiceTraitUnits",
                target = "AnimeDiceTraitTarget",
                overwrite = "AnimeDiceTraitOverwrite",
            },
        })

        local t26 = obj7:Card("Auto Use")
        local t27 = obj7:Card("Potion Types")
        local words2 = { "Normal", "Dragon", "Cursed", "Pirate", "Leaf" }
        local t28 = { Luck = "Luck", Money = "Income", Damage = "Damage" }
        local t29 = { Luck = {}, Money = {}, Damage = {} }
        local t30 = {}
        local n6 = 0

        local function fn10()
            local set = {}

            for name, t31 in pairs(t29) do
                local s4 = t28[name]

                for k in pairs(t31) do
                    local s3 = if k == "Normal" then s4 or k .. " " .. s4 else k .. " " .. s4

                    set[s3] = true
                end
            end

            t30 = set
        end

        local t31 = table.clone(words2)

        pcall(function()
            local t32 = try3("Inventory.EntryRegistry")
            local set = fn2(words2)
            local t33 = {}

            for k in pairs(t32.entriesOfKind("Boost")) do
                local ecfg = t32.getEntryConfig(k)

                if ecfg and ecfg.category then
                    local v = ecfg.category:match("^(.+) %a+$")

                    if v and not set[v] then
                        set[v] = true
                        t33[#t33 + 1] = v
                    end
                end
            end

            table.sort(t33)

            for _, v2 in ipairs(t33) do
                t31[#t31 + 1] = v2
            end
        end)

        local function try3(flag3)
            local v = try4("Inventory")

            if type(v) ~= "table" then
                return 0
            end
            local t32 = try4("ActiveEntries")

            if type(t32) ~= "table" then
                t32 = {}
            end

            local stnow = workspace:GetServerTimeNow()
            local t33 = {}

            for _, t34 in pairs(t32) do
                local name = try5(t34.name)

                if name and name.kind == "Boost" then
                    local n7 = tonumber(t34.remaining) or 0

                    if type(t34.startedAt) == "number" then
                        local n8 = n7 - (stnow - t34.startedAt)

                        if n8 > 0 then
                            t33[name.category] = (t33[name.category] or 0) + n8
                        end
                    elseif n7 > 0 then
                        t33[name.category] = (t33[name.category] or 0) + n7
                    end
                end
            end

            local t34 = {}

            for k, t35 in pairs(v) do
                local name = try5(t35.name)

                if name and name.kind == "Boost" then
                    local amt = t35.amount

                    if amt and amt > 0 and t30[name.category] then
                        local t36 = t34[name.category] or {}
                        local n7 = #t36 + 1
                        local dur = tonumber(name.duration) or 0
                        t36[n7] = { key = k, tier = name.tier or 0, duration = dur, amount = t35.amount }
                        t34[name.category] = t36
                    end
                end
            end

            local n7 = math.max(n6 * 60, 1)
            local cnt = 0
            local n8

            for k, t35 in pairs(t34) do
                table.sort(t35, function(a, b)
                    return a.tier > b.tier
                end)

                local n9 = t33[k] or 0

                for _, t36 in ipairs(t35) do
                    while t36.amount > 0 do
                        if not flag3 and not (n9 < n7) then
                            break
                        end

                        n8 = 143412031

                        pcall(function()
                            local n7 = n8 + 498081830
                            t8.UseBoost:FireServer(t36.key)
                        end)

                        t36.amount -= 1

                        local dur2 = if t36.duration > 0 then t36.duration or n7 else n7

                        n9 += dur2
                        cnt += 1
                        task.wait(0.15)
                    end
                end
            end

            return cnt
        end

        fn6(t26, "Auto Use Potions", "AnimeDiceAutoPotions", (try6("Auto Use Potions", function()
            try3(false)
            return 5
        end, 5)))

        t26:Slider({
            Name = "Keep stacked per type",
            Min = 0,
            Max = 180,
            Default = 0,
            Step = 5,
            Suffix = "min",
            Flag = "AnimeDicePotionStackMinutes",
            Callback = function(v)
                n6 = tonumber(v) or 0
            end,
        })

        t26:Button({
            Name = "Use potions now",
            Callback = function()
                obj2:Spawn(function()
                    local s3
                    local n7 = try3(false)

                    if n7 > 0 then
                        local v = ("%d potion(s) used").format("%d potion(s) used", n7)

                        if v then
                            s3 = v
                            try("Potions", s3)
                            return
                        end
                    end

                    s3 = "Nothing to use."
                    try("Potions", s3)
                end)
            end,
        })

        t26:Button({
            Name = "Use ALL selected (stack everything)",
            Callback = function()
                obj2:Spawn(function()
                    local s3
                    local n7 = try3(true)

                    if n7 > 0 then
                        local v = ("%d potion(s) used").format("%d potion(s) used", n7)

                        if v then
                            s3 = v
                            try("Potions", s3)
                            return
                        end
                    end

                    s3 = "Nothing to use."
                    try("Potions", s3)
                end)
            end,
        })

        for _, item in ipairs({ "Luck", "Money", "Damage" }) do
            t27:Dropdown({
                Name = item .. " potions",
                Options = table.clone(t31),
                Default = {},
                Multi = true,
                Flag = "AnimeDicePotion" .. item,
                Callback = function(v)
                    t29[item] = fn2(v)
                    fn10()
                end,
            })
        end

        local t32 = obj8:Card("Auto Sell")
        local t33 = obj8:Card("Sell whole rarity")
        local t34 = obj8:Card("Sell by mutation")
        local t35 = {}
        local t36 = {}
        local t37 = {}
        local n7 = 5

        local function try3()
            local v = try4("Inventory")
            local v2 = try4("Slots")
            if type(v) ~= "table" then
                return {}
            end

            if type(v2) ~= "table" then
                return {}
            end
            local set = {}

            for _, t38 in pairs(v2) do
                if t38.unitId then
                    set[t38.unitId] = true
                end
            end

            local keys = {}

            for k, t38 in pairs(v) do
                local name = try5(t38.name)

                if name and name.kind == "Unit" and (t38.amount or 0) > 0 and not set[k] then
                    local attrs = t38.attributes or {}

                    if not attrs.locked then
                        local ok2, res2 = pcall(function()
                            return name.getRarity(attrs)
                        end)

                        local rarity = res2

                        if ok2 then
                            if not rarity then
                                rarity = name.rarity
                            end
                        else
                            rarity = name.rarity
                        end

                        local s3 = tostring(rarity)
                        local s4 = if attrs.mutation then tostring(attrs.mutation) else "No mutation"

                        if t35[s3] then
                            keys[#keys + 1] = k
                        elseif t36[s3] then
                            if t37[s4] then
                                keys[#keys + 1] = k
                            end
                        end
                    end
                end
            end

            return keys
        end

        local function try4()
            local t38 = try3()
            if #t38 == 0 then
                return 0, 0
            end

            local ok2, res2, res3 = pcall(function()
                return t8.SellInventory:InvokeServer(t38)
            end)

            if not ok2 then
                return 0, 0
            end
            local n8 = tonumber(res2) or 0
            local num = tonumber(res3)
            if num then
                return n8, num
            end
            return n8, 0
        end

        fn6(t32, "Auto Sell", "AnimeDiceAutoSell", (try6("Auto Sell", function()
            try4()
            return n7
        end, 5)))

        t32:Slider({
            Name = "Interval",
            Min = 1,
            Max = 30,
            Default = 5,
            Step = 1,
            Suffix = "s",
            Flag = "AnimeDiceSellInterval",
            Callback = function(v)
                n7 = math.max(tonumber(v) or 5, 1)
            end,
        })

        t32:Button({
            Name = "Sell now",
            Callback = function()
                obj2:Spawn(function()
                    local s3
                    local n8, n9 = try4()

                    if n9 > 0 then
                        local v = ("%d units \xc2\xb7 +$%s").format("%d units \xc2\xb7 +$%s", n9, fn4(n8))

                        if v then
                            s3 = v
                            try("Sell", s3)
                            return
                        end
                    end

                    s3 = "Nothing to sell."
                    try("Sell", s3)
                end)
            end,
        })

        t33:Dropdown({
            Name = "Rarities to sell (any mutation)",
            Options = opts,
            Default = {},
            Multi = true,
            Flag = "AnimeDiceSellRaritiesAll",
            Callback = function(v)
                t35 = fn2(v)
            end,
        })

        t34:Dropdown({
            Name = "Rarities",
            Options = opts,
            Default = {},
            Multi = true,
            Flag = "AnimeDiceSellMutatedRarities",
            Callback = function(v)
                t36 = fn2(v)
            end,
        })

        local opts3 = { "No mutation" }

        for _, word in ipairs(words) do
            opts3[#opts3 + 1] = word
        end

        t34:Dropdown({
            Name = "Mutations to sell",
            Options = opts3,
            Default = {},
            Multi = true,
            Flag = "AnimeDiceSellMutations",
            Callback = function(v)
                t37 = fn2(v)
            end,
        })

        local t38 = obj9:Card("Utility")
        local t39 = obj9:Card("Script")

        local function try3()
            pcall(function()
                local vsize = workspace.CurrentCamera.ViewportSize
                vimgr:SendMouseMoveEvent(vsize.X / 2 + 2, vsize.Y / 2, game)
                task.wait(0.05)
                vimgr:SendMouseMoveEvent(vsize.X / 2, vsize.Y / 2, game)
                vimgr:SendKeyEvent(true, Enum.KeyCode.F13, false, game)
                task.wait(0.05)
                vimgr:SendKeyEvent(false, Enum.KeyCode.F13, false, game)
            end)
        end

        fn6(
            t38,
            "Anti-AFK",
            "AnimeDiceAntiAfk",
            try6("Anti-AFK", function()
                try3()
                return 60
            end, 60),
            function(v)
                if v then
                    if not obj10 then
                        obj10 = lplr.Idled:Connect(try3)
                    end
                elseif obj10 then
                    obj10:Disconnect()
                    obj10 = nil
                end
            end
        )

        t38:Label("Sends a virtual mouse move + key press every 60s (works with Roblox in background).")

        t38:Button({
            Name = "Rejoin server",
            Callback = function()
                pcall(function()
                    tp:TeleportToPlaceInstance(game.PlaceId, game.JobId, lplr)
                end)
            end,
        })

        local t40 = t39:Paragraph({ Title = "Running now", Content = "Nothing running." })

        t39:Button({
            Name = "Stop all automation",
            Callback = function()
                try7()
                try("Venxz CSK", "All automation stopped.")
            end,
        })

        t39:Button({ Name = "Unload script", Callback = try8 })

        t39:Label(
            "Toggle the menu with RightShift or the floating logo button. Change the key in Settings \xe2\x86\x92 Interface."
        )
        obj2:LoadConfig()

        obj2:Spawn(function()
            while fn() do
                local buf = {}

                for _, loop in ipairs(loops) do
                    if loop.IsOn() and not loop.Hidden then
                        buf[#buf + 1] = loop.Name
                    end
                end

                try2(t40, {
                    Title = "Running now",
                    Content = if #buf > 0 then table.concat(buf, "\n") else "Nothing running.",
                })
                task.wait(3)
            end
        end)

        obj2:Spawn(function()
            task.wait(1)
            fn7()
        end)

        try("Venxz CSK", "Anime-Dice loaded.")
    end, debug.traceback)

    if not (not ok and obj:IsAlive()) then
        return
    end
    warn("[Venxz CSK] " .. tostring(res))
    obj:Notify("Venxz CSK", "Initialization stopped: " .. tostring(res), 12)
    obj:Destroy()
end)
