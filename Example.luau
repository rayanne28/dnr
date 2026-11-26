--[[
NEPTUNE UI - COMPLETE EXAMPLE / REFERENCE FOR FUTURE AI PROMPTS

This runnable example demonstrates every main control and documents the supported
application API. It only demonstrates UI; callbacks do not modify the game.
Library functions use DOT syntax. Tab/control/config methods use COLON syntax,
except Dropdown.Refresh(), which is a function on the returned handle.

AI INSTRUCTIONS WHEN ADAPTING THIS FILE:
- Use the real Neptune API shown here; do not invent methods or dependencies.
- Give every saved control a unique, stable Flag. Store by Flag, not layout order.
- Create ALL controls and callbacks before calling Tab:LoadSetting().
- Keep AutoLoad = true. Restore callbacks must safely apply the loaded value.
- Use Save = false or IgnoreFlags for temporary values and their toggle shortcuts.
- Track custom connections with Library.connect and cleanup with Library.onUnload.
- Inputs return a Roblox TextBox; other value controls return Get/Set handles.
- Do not add your own menu input listener: RightShift is built in.

AUTOLOAD IS ENABLED BELOW:
On first use, click "Save Default + enable autoload" on the Reference tab, or save
a config in Settings and click Autoload > "Use selected". Future runs restore it.
AutoLoad = true loads the selected config; it does NOT create a config, select one,
or save every change automatically. No saved selection on first run is normal.
The example never silently overwrites your saved configs.

Files: Neptune/Example/Configs/Name.json and Neptune/Example/Autoload.json.
Storage needs readfile/writefile/isfolder/makefolder; listfiles lists saved names;
delfile enables config deletion. Without filesystem support the UI still works.
]]

local Library =
    loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Library.luau"))()

-- All init options. Omit logoUrl to use the uploaded Neptune PNG automatically.
-- logoUrl also accepts an HTTPS PNG or rbxassetid:// asset string.
Library.init({
    title = "Neptune",
    subtitle = "Complete example",
    version = "v1.0",
    accent = "Cyan",
    menuKeybind = "RightShift", -- A key name or Enum.KeyCode.RightShift.
    showKeybinds = true,
    -- logoUrl = "https://raw.githubusercontent.com/rayanne28/dnr/main/NeptuneHubV2Logo-NoBG.png",
})

-- Accents: White, Red, Blue, Purple, Gold, Cyan, BloxFruits, Haki.
-- Icons: star, target, bars, swords, up, pin, eye, lock.
-- page(name, subtitle?, icon?) returns a tab. The first tab opens automatically.
local Tabs = {}
Library.group("Examples") -- Groups tabs created after this call in the sidebar.
Tabs.Main = Library.page("Main", "Core controls", "star")
Tabs.Choices = Library.page("Choices", "Dropdown variants", "bars")
Tabs.Reference = Library.page("Reference", "Helpers and config actions", "pin")
Library.group("Preferences")
Tabs.Settings = Library.page("Settings", "Appearance, configs and autoload", "eye")

-- Declare shared handles before callbacks that use them. LoadSetting is called LAST.
local Manager
local Controls = {}
local State = { Enabled = false, Amount = 25, Changes = 0 }

-- SECTION: starts a card for subsequent controls; keep adding controls on the tab.
Tabs.Main:Section("Toggles and keybinds")

-- TOGGLE options: Name, Flag, Description, Default, Keybind, Save, Callback.
-- Keybind = "F6": picker with a default key. true: empty picker. false/nil: no picker.
-- Picker: click then press a key; Escape cancels, Backspace clears.
-- Assignment never activates the shortcut. Toggle shortcuts skip handled input
-- and typing; Roblox-reserved keys such as F7 may not activate a toggle.
-- Menu shortcuts also skip typing, but work even when Roblox handles the input.
Controls.Enabled = Tabs.Main:Toggle({
    Name = "Enabled",
    Flag = "Enabled",
    Description = "Demonstration toggle; F6 changes its state.",
    Default = false,
    Keybind = "F6",
    Save = true, -- Default for value controls; shown explicitly for reference.
    Callback = function(Value)
        State.Enabled = Value
        print("Enabled:", Value)
    end,
})

Controls.Unassigned = Tabs.Main:Toggle({
    Name = "Pick your own key",
    Flag = "Unassigned",
    Keybind = true,
    Default = false,
    Callback = function(Value)
        print("Custom shortcut toggle:", Value)
    end,
})

Controls.Temporary = Tabs.Main:Toggle({
    Name = "Temporary toggle",
    Flag = "Temporary",
    Description = "Its value and shortcut are excluded from config files.",
    Default = false,
    Save = false,
})

Tabs.Main:Section("Slider and text inputs")

-- SLIDER options: Name, Flag, Description, Default, Min, Max, Step, Suffix, Save, Callback.
-- Defaults: Min=0, Max=100, Step=1. Require Max > Min and Step > 0.
-- Fractional steps work; displayed precision is capped at two decimal places.
Controls.Amount = Tabs.Main:Slider({
    Name = "Amount",
    Flag = "Amount",
    Description = "A persisted percentage.",
    Default = 25,
    Min = 0,
    Max = 100,
    Step = 1,
    Suffix = "%",
    Callback = function(Value)
        State.Amount = Value
        print("Amount:", Value)
    end,
})

Controls.Precision = Tabs.Main:Slider({
    Name = "Precision",
    Flag = "Precision",
    Default = 0.5,
    Min = 0,
    Max = 1,
    Step = 0.05,
    Suffix = "x",
})

-- INPUT options: Name, Flag, Description, Default, Placeholder, Finished, Save, Callback.
-- Returns the actual TextBox, NOT a control handle. Set its Text property to edit it.
-- Finished=true calls back on focus loss; false calls back as the text changes.
-- Config loads restore the text and dispatch its callback, even with Finished=true.
Controls.Textbox = Tabs.Main:Input({
    Name = "Text",
    Flag = "Text",
    Description = "Callback runs when editing finishes.",
    Default = "Hello",
    Placeholder = "Type here...",
    Finished = true,
    Callback = function(Value)
        print("Text:", Value)
    end,
})

Controls.LiveTextbox = Tabs.Main:Input({
    Name = "Live text",
    Flag = "LiveText",
    Default = "",
    Placeholder = "Callback while typing...",
    Finished = false,
    Callback = function(Value)
        print("Live text:", Value)
    end,
})

Controls.IgnoredTextbox = Tabs.Main:Input({
    Name = "Ignored by manager",
    Flag = "SessionNote",
    Description = "Excluded with IgnoreFlags in LoadSetting below.",
    Default = "Session only",
    Finished = true,
})

Tabs.Choices:Section("Dropdowns")

-- DROPDOWN options: Name, Flag, Description, Values, Default, Multi, Save, Callback.
-- Default and Set use stored VALUES, not numeric positions in the choices list.
-- Get() returns a value for single-select, or an array for multi-select.
Controls.Mode = Tabs.Choices:Dropdown({
    Name = "Mode",
    Flag = "Mode",
    Description = "Single selection.",
    Values = { "First", "Second", "Third" },
    Default = "First",
    Multi = false,
    Callback = function(Value)
        print("Mode:", Value)
    end,
})

Controls.Multiple = Tabs.Choices:Dropdown({
    Name = "Multiple",
    Flag = "Multiple",
    Values = { "One", "Two", "Three" },
    Default = { "One" }, -- Ordered array; do not use { One = true }.
    Multi = true,
    Callback = function(Values)
        print("Multiple:", table.concat(Values, ", "))
    end,
})

-- Records separate the displayed label from the saved value.
-- The collapsed dropdown text displays the stored value.
Controls.Labeled = Tabs.Choices:Dropdown({
    Name = "Labeled values",
    Flag = "Labeled",
    Values = {
        { label = "Low quality", value = "low" },
        { label = "High quality", value = "high" },
    },
    Default = "high",
    Callback = function(Value)
        print("Stored quality:", Value)
    end,
})

-- A function can supply fresh choices. Call handle.Refresh() after changing data.
local DynamicChoices = { "Alpha", "Beta" }
Controls.Dynamic = Tabs.Choices:Dropdown({
    Name = "Dynamic choices",
    Flag = "Dynamic",
    Values = function()
        return DynamicChoices
    end,
    Default = "Alpha",
})

-- BUTTON options: Name, Description, ButtonText, Callback (alias: Func).
Tabs.Choices:Button({
    Name = "Refresh choices",
    Description = "Adds Gamma once and refreshes the dropdown.",
    ButtonText = "Refresh",
    Callback = function()
        if not table.find(DynamicChoices, "Gamma") then
            table.insert(DynamicChoices, "Gamma")
        end
        Controls.Dynamic.Refresh()
    end,
})

-- UI LOCKS: presentation and interaction only; no key system or premium checks.
-- Tabs, sections and table control handles expose :Lock(message?), :Unlock(),
-- :IsLocked(). Library.lock/unlock/isLocked also accept the actual TextBox or
-- TextButton returned by Input/Button. A parent lock applies to its children.
-- Lock state is never saved/loaded. Programmatic Set/config callbacks still run;
-- a UI lock does not stop an already-running action or protect delivered code.
local LockedSection = Tabs.Choices:Section("Locked section demo")
Controls.LockedDemo = Tabs.Choices:Toggle({
    Name = "Locked shortcut",
    Flag = "LockedDemo",
    Keybind = "F8",
    Save = false,
    Callback = function(Value)
        print("Unlocked demo:", Value)
    end,
})
LockedSection:Lock("Unlock the demo section from the Reference tab.")

Tabs.Reference:Section("UI locking")
Tabs.Reference:Toggle({
    Name = "Unlock demo section",
    Flag = "UnlockSectionDemo",
    Save = false,
    Callback = function(Value)
        if Value then
            LockedSection:Unlock()
        else
            LockedSection:Lock("Unlock the demo section from the Reference tab.")
        end
    end,
})
Controls.LockedButton = Tabs.Reference:Button({
    Name = "Individually locked button",
    ButtonText = "Run",
    Locked = true,
    LockMessage = "This button demonstrates a UI lock.",
    Callback = function()
        Library.notify("Demo", "The button is unlocked.")
    end,
})
-- More examples, intentionally not executed:
-- Tabs.Choices:Lock("This tab is unavailable.")
-- Tabs.Choices:Unlock()
-- Controls.Enabled:Lock("Unavailable right now.")
-- Controls.Enabled:Unlock()
-- Library.lock(Controls.Textbox, "Read-only while locked.")
-- Library.unlock(Controls.Textbox)
-- Library.unlock(Controls.LockedButton)
-- print(Library.isLocked(Controls.LockedButton), LockedSection:IsLocked())
-- Locked/LockMessage creation options work on Toggle/Slider/Dropdown/Input/Button.

Tabs.Reference:Section("Information and helpers")

-- INFO supports wrapped RichText. The handle exposes Set(text) and Label.
-- Search indexes the original Info text; Set does not rebuild its search index.
local Info = Tabs.Reference:Info("<b>Neptune UI</b>\nRightShift shows or hides the menu.")

-- TILES returns TextLabels keyed by the supplied unique names.
-- For a Home tab with no section/card heading, use the second options argument:
-- local HomeTiles = Tabs.Home:Tiles({ "Total executions", "Time remaining" }, { Standalone = true })
local Tiles = Tabs.Reference:Tiles({ "Status", "Version" })
Tiles.Status.Text = "Ready"
Tiles.Version.Text = "v1.0"

Tabs.Reference:Button({
    Name = "Notification and status",
    ButtonText = "Show",
    Callback = function()
        Library.notify("Neptune", "This is a notification.") -- Fixed toast duration.
        Library.setStatus("Ready")
        Library.setStatusDot(Library.theme.good)
        Info:Set("<b>Updated</b>\nInformation text changed through its handle.")
    end,
})

-- Optional extra menu-key picker; Settings also contains one.
-- Its handle exposes Get(), Set(key), and Button. Clearing the menu shortcut is
-- safe: the floating Neptune logo can reopen a hidden window.
local MenuPicker = Tabs.Reference:MenuKeybind("Menu shortcut")

Tabs.Reference:Section("Config examples")
Tabs.Reference:Info(
    "<b>Autoload is on.</b>\nSave and select a config once; future runs restore it. "
        .. "Changes are saved only when you press Save."
)

-- Config actions return success, message. Handle failures rather than assuming
-- executor storage exists. This button requires an explicit click to save.
Tabs.Reference:Button({
    Name = "Save Default + enable autoload",
    ButtonText = "Save",
    Callback = function()
        local Success, Message = Manager:Save("Default")
        if Success then
            Success, Message = Manager:SetAutoload("Default")
        end
        Library.notify(if Success then "Config" else "Config error", Message)
    end,
})

Tabs.Reference:Button({
    Name = "Load selected autoload now",
    ButtonText = "Load",
    Callback = function()
        local Success, Message = Library.LoadAutoloadConfig()
        Library.notify(if Success then "Config" else "Config error", Message)
    end,
})

-- Track your own listeners so re-execution/unload disconnects them.
-- This property listener is only an example; it does not save a config.
Library.connect(Controls.Textbox:GetPropertyChangedSignal("Text"), function()
    Tiles.Status.Text = "Text edited"
end)
Library.onUnload(function()
    -- Stop your own tasks and release external resources here.
    print("Neptune example unloaded")
end)

-- Optional single setting-change hook. Re-registering replaces the previous hook.
-- It is NOT a config save operation. Use Manager:Save(name) to write a file.
Library.save(function()
    State.Changes += 1
end)

-- IMPORTANT: all persisted controls and callbacks above exist before autoload.
-- Call on ANY created tab: Tabs.TabICreated:LoadSetting({...}) is supported.
-- Adds appearance, menu key, configs, autoload selection/clearing and Unload.
-- Config actions are grouped into small Save/Load/Delete buttons, with a separate
-- Autoload group containing Use selected/Clear. Actions use the Config name field.
-- Calling again on the SAME tab returns its manager without duplicating the UI.
Manager = Tabs.Settings:LoadSetting({
    Folder = "Neptune/Example", -- Relative executor-workspace path; use your own app name.
    AutoLoad = true, -- ENABLED: restore the selected saved config on every script run.
    IgnoreFlags = { "SessionNote" }, -- Exclude these values and toggle shortcuts.
})

--[[
CONTROL HANDLE REFERENCE (examples; do not run all of these on startup):
Controls.Enabled:Get()                  -> boolean
Controls.Enabled:Set(true)              -> value/visuals/callback updated
Controls.Enabled:Set(false, true)       -> silent; skips the user callback
Controls.Enabled:SetKeybind("K")        -> key name or Enum.KeyCode.K; nil clears
Controls.Amount:Get()
Controls.Amount:Set(50, true)
Controls.Mode:Get()
Controls.Mode:Set("Second")
Controls.Mode:Set(nil)                  -> clears a single selection
Controls.Multiple:Get()                 -> array of stored values
Controls.Multiple:Set({ "Two", "Three" })
Controls.Dynamic.Refresh()             -> dot call; refresh choices/display
Controls.Textbox.Text = "Updated"       -> actual Roblox TextBox
Library.controls.Text:Set("Updated", true) -> registered persistence handle; silent
Info:Set("Updated information")
Info.Label                             -> underlying TextLabel
MenuPicker:Get()
MenuPicker:Set(Enum.KeyCode.Insert)
MenuPicker.Button                      -> picker TextButton
Library.Cfg.Enabled                    -> current stored value
Library.Cfg.Keybinds.Enabled            -> current toggle key name, or nil
Library.controls.Enabled               -> registered control handle

CONFIG MANAGER REFERENCE:
local Success, Message = Manager:Save("Default")
Manager:Load("Default")                 -> restores visuals and callbacks
Manager:List()                          -> sorted array of saved config names
Manager:SetAutoload("Default")          -> select an EXISTING config for future runs
Manager:GetAutoload()                   -> selected name, or nil
Manager:LoadAutoload()                  -> load selected config immediately
Manager:ClearAutoload()                 -> disable the selection; leaves configs intact
Manager:Delete("Default")               -> delete config; clear selection if it used it
Library.LoadAutoloadConfig()            -> current manager's LoadAutoload()
Manager.Available                      -> basic filesystem support boolean
Manager.Folder                         -> config root folder
Manager.CurrentConfig                  -> current saved/loaded selection
Manager.LastLoaded                     -> most recently loaded config name
Library.ConfigManager                  -> most recently created settings manager

Save/Load/SetAutoload/ClearAutoload/LoadAutoload/Delete return success, message.
Use names with 1-64 letters, numbers, spaces, underscores or hyphens.
Save=false and IgnoreFlags apply to saving AND loading values/shortcuts.
If an excluded shortcut conflicts with the restored menu key, the menu wins.
Unknown flags are ignored. Supported saved values: booleans, finite numbers,
strings, primitive arrays, and empty single-select dropdown selections.
Load restores all control values before dispatching restored callbacks once.
Defaults are initial values, not a promise that callbacks run when constructing
controls: initialize application state yourself, then use callbacks for changes.
AutoLoad=false skips automatic restoration for that run, but does not erase the
saved autoload selection. Do not call LoadAutoload again immediately after an
AutoLoad=true setup; it would repeat restoration and callback dispatch.

LIBRARY HELPERS:
Library.select(Tabs.Main)               -> select a tab
Library.setVisible(false)               -> hide menu; floating logo reopens it
Library.setMenuKeybind("RightShift")    -> key string or Enum.KeyCode; nil clears
Library.getMenuKeybind()                -> current key name, or nil
Library.setKeybind("Enabled", "K")      -> change a toggle shortcut
Library.setToggle("Enabled", true)      -> set toggle value/visuals/callback
Library.setKeybindListVisible(true)     -> show/hide draggable shortcut panel
Library.setAccent("Purple")            -> apply a built-in accent
Library.setLogo(urlOrAssetId)           -> returns success boolean
Library.setStatus("Ready")
Library.setStatusDot(Library.theme.good)
Library.notify("Title", "Message")      -> smooth slide/fade in and out
Library.connect(signal, callback)      -> returns tracked RBXScriptConnection
Library.onUnload(function() end)        -> register cleanup callback
Library.save(function() end)            -> setting-change hook, NOT a file save
Library.refresh()                      -> refresh themed controls
Library.filter()                       -> reapply current search text
Library.httpGet(url)                   -> internal HTTP helper
Library.destroy()                      -> unload; repeated calls are safe

State/accessors: Library.Cfg, controls, pages, theme, screen, KeybindFrame,
ConfigManager, Unloaded. Prefer control Set methods over direct Cfg edits so
values, callbacks and visuals stay in sync. Re-executing the library unloads
the previous Neptune instance automatically.

Menu/toggle shortcut conflicts: assigning the menu key clears conflicting toggle
shortcuts; assigning an occupied toggle key moves it to the new toggle. Assigning
the menu key through a toggle picker is rejected. TextBox focus blocks shortcuts.
HTTPS logos require writefile plus getcustomasset/getsynasset. A fallback icon
keeps the menu usable when image loading is unsupported.

HTTP CACHE: if a client still loads old Solo branding or lacks LoadSetting after
an update, use a fresh client session or pin BOTH this example's URL and its
internal Library.luau URL to the desired Git commit instead of main.
]]
