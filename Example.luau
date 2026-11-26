local Library =
    loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Library.luau"))()

-- init(options): title, subtitle, version, accent, menuKeybind, showKeybinds, logoUrl.
Library.init({ title = "Neptune", subtitle = "Example", accent = "Cyan", menuKeybind = "RightShift" })

-- page(name, subtitle?, icon?) -> Tab. The first tab opens automatically.
-- Icons: star, target, bars, swords, up, pin, eye.
local Tabs = {
    Main = Library.page("Main", "Control examples", "star"),
    Settings = Library.page("Settings", "Appearance and configs", "eye"),
}

-- Section(title) groups the controls added after it.
Tabs.Main:Section("Controls")

-- Toggle: Name, Flag?, Description?, Default?, Keybind?, Save?, Callback?.
-- Keybind = true shows an empty picker; a key name sets its default.
-- Toggle shortcuts ignore Roblox-handled input; avoid reserved keys such as F7.
local Toggle = Tabs.Main:Toggle({
    Name = "Enabled",
    Flag = "Enabled",
    Default = false,
    Keybind = "F6",
    Callback = function(Value)
        print("Enabled:", Value)
    end,
})

-- Slider: Name, Flag?, Default?, Min?, Max?, Step?, Suffix?, Description?, Save?, Callback?.
local Amount = Tabs.Main:Slider({
    Name = "Amount",
    Flag = "Amount",
    Min = 0,
    Max = 100,
    Step = 1,
    Default = 25,
    Suffix = "%",
    Callback = function(Value)
        print("Amount:", Value)
    end,
})

-- Dropdown: Name, Flag?, Values, Default?, Multi?, Description?, Save?, Callback?.
-- Values can also be function() return { "One", "Two" } end.
-- Entries may be { label = "Display name", value = "stored value" }.
local Mode = Tabs.Main:Dropdown({
    Name = "Mode",
    Flag = "Mode",
    Values = { "First", "Second", "Third" },
    Default = "First",
    Callback = function(Value)
        print("Mode:", Value)
    end,
})

-- Multi dropdowns store an array, not a boolean map.
Tabs.Main:Dropdown({
    Name = "Multiple",
    Flag = "Multiple",
    Values = { "One", "Two", "Three" },
    Multi = true,
    Default = { "One" },
    Callback = function(Values)
        print("Selected:", table.concat(Values, ", "))
    end,
})

-- Input: Name, Flag?, Default?, Placeholder?, Finished?, Description?, Save?, Callback?.
-- Finished = true calls back on focus loss; false calls back while typing.
-- Returns the Roblox TextBox. Defaults and config persistence are automatic.
local Textbox = Tabs.Main:Input({
    Name = "Text",
    Flag = "Text",
    Default = "Hello",
    Placeholder = "Type here...",
    Finished = true,
    Callback = function(Value)
        print("Text:", Value)
    end,
})

-- Button: Name, ButtonText?, Description?, Callback (or Func).
Tabs.Main:Button({
    Name = "Notify",
    Callback = function()
        Library.notify("Neptune", "Hello!")
    end,
})

Tabs.Main:Section("Information")
-- Info(text) supports wrapped RichText; :Set(text) replaces it.
local Info = Tabs.Main:Info("<b>Neptune UI</b>\nRightShift shows or hides the menu.")
-- Tiles(names) returns TextLabels keyed by each unique name.
local Tiles = Tabs.Main:Tiles({ "Status", "Version" })
Tiles.Status.Text = "Ready"
Tiles.Version.Text = "v1.0"

-- LoadSetting(options?) adds appearance, menu key, config save/load/delete, autoload and unload.
-- Call it AFTER creating your controls. AutoLoad defaults to true.
local Manager = Tabs.Settings:LoadSetting({ Folder = "Neptune/Example", AutoLoad = true })

-- CONTROL HANDLES (examples; uncomment when needed):
-- Toggle:Set(true)                  -- Set(value, silent?) updates value and visuals.
-- Toggle:Get()                     -- Current value. silent=true skips the callback.
-- Toggle:SetKeybind("K")
-- Amount:Set(50)
-- Mode:Set("Second")
-- Mode.Refresh()                   -- Refresh a dynamic dropdown's choices/display.
-- Textbox.Text = "New text"
-- Info:Set("Updated information")
-- Library.Cfg.Enabled              -- Stored flag value; flags default to Name.

-- CONFIG MANAGER (all mutating calls return success, message):
-- Manager:Save("Default")
-- Manager:Load("Default")           -- Updates visuals and calls each restored control callback.
-- Manager:List()                    -- Sorted array of saved names.
-- Manager:SetAutoload("Default")    -- Save it first; loaded on future runs automatically.
-- Manager:GetAutoload()             -- Selected name, or nil.
-- Manager:LoadAutoload()            -- Load the selected config manually.
-- Manager:ClearAutoload()
-- Manager:Delete("Default")
-- Manager.Available                -- Whether basic executor filesystem support exists.
-- Manager.Folder                   -- Config root; files live in Folder/Configs/Name.json.
-- Manager.CurrentConfig            -- Most recently saved/loaded config selection.
-- Manager.LastLoaded               -- Most recently loaded config name.
-- Library.LoadAutoloadConfig()      -- Shortcut to the current manager's LoadAutoload().
-- Save=false on a control, or IgnoreFlags={"Flag"} in LoadSetting, excludes its value/key.
-- AutoLoad=false in LoadSetting disables automatic loading for that run.

-- MENU / APPEARANCE:
-- Tabs.Main:MenuKeybind("Menu key")  -- Add a separate menu-key picker anywhere.
-- Library.setMenuKeybind("Insert")  -- Key names or Enum.KeyCode values are accepted.
-- Library.getMenuKeybind()
-- Library.setKeybind("Enabled", "K")
-- Library.setToggle("Enabled", true)
-- Library.setKeybindListVisible(true)
-- Library.setVisible(false)         -- Floating logo remains available to reopen.
-- Library.select(Tabs.Settings)
-- Library.group("Another group")    -- Sidebar heading for subsequently created pages.
-- Library.setAccent("Purple")       -- White, Red, Blue, Purple, Gold, Cyan, BloxFruits, Haki.
-- Library.setLogo("rbxassetid://123") -- Or an HTTPS PNG; download/cache handled internally.
-- Library.setStatus("Ready")
-- Library.setStatusDot(Library.theme.good)

-- LIFECYCLE / HELPERS:
-- Library.connect(signal, callback) -- Track your own connection for automatic cleanup.
-- Library.onUnload(function() end)
-- Library.save(function() end)      -- Optional change hook; does not write a config file.
-- Library.refresh()                -- Refresh themed controls after direct config edits.
-- Library.filter()                 -- Reapply the current search query.
-- Library.httpGet(url)              -- Internal request / HttpGet helper.
-- Library.destroy()                -- Unload; loading a new library copy also unloads the old one.
