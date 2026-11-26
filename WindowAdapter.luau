-- Extracted adapter from animediceoutput.luau, original lines 2201-2641.
-- Kept for compatibility; it retains the original game-specific globals and paths.
-- Prefer the native API demonstrated in Example.luau for new UI scripts.
local t = getgenv()

return function(Library)
    local http = game:GetService("HttpService")

    local Window = {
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
            pcall(Library.destroy)
        end,
        Notify = function(self, s, s2, n)
            if self:IsAlive() then
                Library.notify(tostring(s or "Solo Hub"), tostring(s2 or ""))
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

                if Library.Cfg[t6.Flag] == v then
                    Library.Cfg[t6.Flag] = if t6.Default then true else false
                end

                local raw = page:Toggle(t6.Name, t6.Flag, t6.Description, t6.Callback)

                local t7 = {
                    Kind = "Toggle",
                    Flag = t6.Flag,
                    _raw = raw,
                    Value = Library.Cfg[t6.Flag],
                    Get = function(t8)
                        if Library.Cfg[t8.Flag] then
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
                    Window.Flags[t6.Flag] = t7
                end

                table.insert(Window.Controls, t7)
                return t7
            end,
            Slider = function(self, t6)
                local v
                fn()

                if Library.Cfg[t6.Flag] == v then
                    Library.Cfg[t6.Flag] = t6.Default or t6.Min or 0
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
                    Value = Library.Cfg[t6.Flag],
                    Get = function(t8)
                        return Library.Cfg[t8.Flag]
                    end,
                    Set = function(t8, v2, v3)
                        Library.Cfg[t8.Flag] = v2

                        if not v3 and t6.Callback then
                            pcall(t6.Callback, v2)
                        end
                    end,
                }

                if t6.Flag then
                    Window.Flags[t6.Flag] = t7
                end

                table.insert(Window.Controls, t7)
                return t7
            end,
            Dropdown = function(self, t6)
                fn()

                if Library.Cfg[t6.Flag] == nil then
                    Library.Cfg[t6.Flag] = t6.Default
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
                    Value = Library.Cfg[t6.Flag],
                    Get = function(t8)
                        return Library.Cfg[t8.Flag]
                    end,
                    Set = function(t8, v, v2)
                        Library.Cfg[t8.Flag] = v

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
                    Window.Flags[t6.Flag] = t7
                end

                table.insert(Window.Controls, t7)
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
                    Window.Flags[t6.Flag] = t7
                end

                table.insert(Window.Controls, t7)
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
                table.insert(Window.Controls, t7)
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

                table.insert(Window.Controls, t7)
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

    local t5 =
        { bot = "star", ["trending-up"] = "up", ["flask-conical"] = "target", coins = "bars", heart = "eye" }

    local function tab2(t6, v, v2)
        local s = v2
        if t6.Tabs[v] then
            return t6.Tabs[v]
        end
        local text2 = texts[v]

        if text2 and text2 ~= text then
            text = text2
            Library.group(text2)
        end

        local s2 = t5[s]

        if s2 then
            s = s2
        elseif not s then
            s = "star"
        end

        local page = Library.page(v, "", s)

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

    Window.Tab = tab2

    function Window:LoadConfig()
        if self.Finished then
            return
        end

        if not self:IsAlive() then
            return
        end
        local setclip
        self.Finished = true
        Library.group("SYSTEM")
        local t6 = Library.page("Settings", "Save configs & keybinds", "eye")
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

                        writefile("SoloHub/AnimeDice/Default.json", http:JSONEncode(Library.Cfg))
                    end)

                    Library.notify("Config", "Saved.")
                    return
                end

                Library.notify("Config", "writefile not supported on this executor.")
            end
        )

        t6:Button("Load config", "Apply settings from SoloHub/AnimeDice/Default.json", "Load", function()
            if readfile then
                local ok = pcall(function()
                    for k, v in pairs((http:JSONDecode(readfile("SoloHub/AnimeDice/Default.json")))) do
                        Library.Cfg[k] = v
                    end
                end)

                Library.notify("Config", if ok then "Loaded." else "No saved config found.")
                return
            end

            Library.notify("Config", "readfile not supported on this executor.")
        end)

        t6:Section("Hub")

        t6:Button("Unload hub", "Stop all automation and close the window", "Unload", function()
            if type(t.SoloHub_AnimeDice_Unload) == "function" then
                pcall(t.SoloHub_AnimeDice_Unload)
            end
        end)

        local t7 = Library.page("Theme", "Colour the hub your way", "star")
        t7:Section("Accent")

        t7:Dropdown(
            "Accent colour",
            "AccentColor",
            { "White", "Red", "Blue", "Purple", "Gold" },
            false,
            "Toggles, sliders, buttons and the top bar",
            function(v)
                Library.setAccent(v)
            end
        )

        local t8 = Library.page("Credits", "Solo Hub socials", "eye")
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
            Library.notify("Credits", "Link copied!")
        end)

        t8:Button("Discord server", nil, "Copy", function()
            setclip("https://discord.gg/solohub")
            Library.notify("Credits", "Link copied!")
        end)

        t8:Button("YouTube \xc2\xb7 @YUREVIXSCRIPTS", nil, "Copy", function()
            setclip("https://www.youtube.com/@YUREVIXSCRIPTS")
            Library.notify("Credits", "Link copied!")
        end)
        Library.select(Library.pages[1])
    end

    return Window
end
