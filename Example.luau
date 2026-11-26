-- Solo Hub UI: commented example using the actual extracted API.
-- Based on animediceoutput.luau. Original library branding is preserved.
-- This example demonstrates UI only; it does not start game automation.
--
-- Hosted source: https://github.com/rayanne28/dnr
-- No local library file is needed: the loader downloads it from GitHub.
-- Run this example on the Roblox client after LocalPlayer and CurrentCamera exist.

assert(type(loadstring) == "function", "This example loader requires loadstring.")

-- Change main to a tag or commit SHA to pin the library version.
local Repo = "https://raw.githubusercontent.com/rayanne28/dnr/main/"

local function LoadRemote(FileName)
    local Url = Repo .. FileName
    local HttpRequest = request
        or http_request
        or httprequest
        or (syn and syn.request)
        or (http and http.request)
    local Source

    if type(HttpRequest) == "function" then
        local Response = HttpRequest({ Url = Url, Method = "GET" })
        assert(type(Response) == "table", "HTTP request returned no response: " .. FileName)
        local Status = tonumber(Response.StatusCode)
        assert(
            Response.Success ~= false and (Status == nil or (Status >= 200 and Status < 300)),
            "HTTP " .. tostring(Response.StatusCode or "error") .. " while loading " .. FileName
        )
        Source = Response.Body
    else
        Source = game:HttpGet(Url)
    end

    assert(type(Source) == "string" and #Source > 0, "Empty HTTP response: " .. FileName)
    local Chunk, CompileError = loadstring(Source, "@dnr/" .. FileName)
    assert(Chunk, CompileError)
    return Chunk()
end

-- Loading the library CREATES the window immediately.
-- There is no separate CreateWindow method in this source.
local Library = LoadRemote("Library.luau")

-- init changes the existing title, subtitle, version and accent.
-- It does not create another window.
Library.init({
    title = "Solo Hub",
    subtitle = "UI Library Example",
    version = "v1.0",
    accent = "Purple",
})

-- CALLBACK / STATE NOTES:
-- Native library methods use dot syntax: Library.notify(...).
-- Page methods use colon syntax: Page:Toggle(...).
-- Pass callbacks when creating controls. There is no built-in OnChanged API.
-- Shared values live in Library.Cfg; there are no Linoria Toggles/Options globals.
-- Seed defaults BEFORE creating controls, because missing config keys read as false.
local Config = Library.Cfg
Config.ExampleToggle = true
Config.BoundToggle = false
Config.ExampleSlider = 2.5
Config.ExampleDropdown = "First"
Config.ExampleMulti = { "First", "Third" }
Config.DynamicDropdown = "Alpha"
Config.RecordDropdown = "compact"
Config.AccentColor = "Purple"
Config.Keybinds.BoundToggle = "F6"

-- Keep any connections created by YOUR script so you can disconnect them on unload.
local Connections = {}
local Unloaded = false

local function Unload()
    if Unloaded then
        return
    end
    Unloaded = true
    for _, Connection in ipairs(Connections) do
        Connection:Disconnect()
    end
    table.clear(Connections)
    Library.destroy()
end

-- Library.group(text)
-- Adds a collapsible sidebar heading. Subsequent pages belong to this group.
Library.group("EXAMPLE")

-- Library.page(name, subtitle, icon)
-- Supported icon names: star, target, bars, swords, up, pin, eye.
-- Unknown icon names use the library's fallback drawing.
local Tabs = {
    Main = Library.page("Main", "Controls and callbacks", "star"),
    Advanced = Library.page("Advanced", "Dynamic values and tiles", "bars"),
}

-- Page:Section(title)
-- Creates a card and makes it the destination for subsequent controls on that page.
-- IMPORTANT: the returned card is a layout record, not a groupbox with methods.
-- Continue calling control methods on the PAGE.
Tabs.Main:Section("Basic controls")

-- Page:Toggle(label, flag, description?, callback?, showKeybind?)
-- Returns { label = string, Set = function }.
-- The current value is Config[flag], not Toggle.Value.
local MyToggle = Tabs.Main:Toggle(
    "Example toggle",
    "ExampleToggle",
    "A toggle with a predefined default",
    function(Value)
        print("ExampleToggle changed:", Value)
    end,
    false
)

-- Toggle:Set(value, silent?)
-- Updates the stored value and the visible switch.
-- silent=true skips the control callback, but still runs the save hook.
MyToggle:Set(false)
MyToggle:Set(true, true)
print("Current toggle:", Config.ExampleToggle)

-- Library.setToggle(flag, value) also updates an existing native toggle.
Library.setToggle("ExampleToggle", true)

-- A key picker is part of a toggle when the fifth argument is true.
-- Click its key button, then press a keyboard key to bind it.
-- Escape/Backspace clears the binding. RightShift is reserved for the menu.
-- This source supports keyboard toggle binds, not Linoria Hold/Always modes.
Tabs.Main:Toggle("Bound toggle", "BoundToggle", "Press F6 or choose another key", function(Value)
    print("BoundToggle:", Value)
end, true)

-- Change a binding programmatically using the KeyCode NAME as a string.
Config.Keybinds.BoundToggle = "F6"
Library.refresh()

-- Page:Slider(label, flag, min, max, step, suffix?, description?, callback?)
-- min must be less than max; step must be positive.
-- Step controls snapping; display precision is limited to 0, 1 or 2 decimals.
-- Returns nil: this native implementation does not return a slider object.
Tabs.Main:Slider("Example slider", "ExampleSlider", 0, 10, 0.5, " s", "Half-second steps", function(Value)
    print("ExampleSlider changed:", Value)
end)

-- Programmatic slider change: write config, then refresh its visible state.
-- This does not invoke the slider callback or save hook automatically.
Config.ExampleSlider = 3.5
Library.refresh()

-- Page:Dropdown(label, flag, values, multi?, description?, callback?)
-- values can be an array OR a function returning an array.
-- Defaults are actual stored values, not numeric indexes.
local MyDropdown = Tabs.Main:Dropdown(
    "Single dropdown",
    "ExampleDropdown",
    { "First", "Second", "Third" },
    false,
    "Choose one option",
    function(Value)
        print("Selected:", Value)
    end
)

-- The returned dropdown object only provides Refresh().
Config.ExampleDropdown = "Second"
MyDropdown.Refresh()

-- Multi-select dropdowns store an ORDERED ARRAY, not { First = true }.
local MyMultiDropdown = Tabs.Main:Dropdown(
    "Multi dropdown",
    "ExampleMulti",
    { "First", "Second", "Third" },
    true,
    "Choose several options",
    function(Values)
        -- The callback receives the live config table; copy it if you need a snapshot.
        for Index, Value in ipairs(Values) do
            print(Index, Value)
        end
    end
)

Config.ExampleMulti = { "Second", "Third" }
MyMultiDropdown.Refresh()

Tabs.Main:Section("Text and actions")

-- Page:Input(label, description?, placeholder?)
-- Returns the actual Roblox TextBox. It has no built-in config flag or callback.
local MyTextbox = Tabs.Main:Input("Text input", "Enter a display name", "Type here...")
MyTextbox.Text = "Example text"

-- For callbacks on every text edit, use GetPropertyChangedSignal("Text").
table.insert(
    Connections,
    MyTextbox:GetPropertyChangedSignal("Text"):Connect(function()
        print("Input edited:", MyTextbox.Text)
    end)
)

-- For submit/focus handling, use the TextBox's FocusLost event.
table.insert(
    Connections,
    MyTextbox.FocusLost:Connect(function(EnterPressed)
        if EnterPressed then
            print("Input submitted:", MyTextbox.Text)
        end
    end)
)

-- Page:Button(label, description?, buttonText?, callback)
-- Returns nil. There are no built-in sub-buttons or DoubleClick options.
Tabs.Main:Button("Example action", "Show a notification", "Run", function()
    Library.notify("Example", "You clicked the button.")
end)

-- Page:Info(text)
-- Supports wrapping and Roblox RichText.
-- Returns { Set = function, Label = TextLabel }.
local MyInfo = Tabs.Main:Info("<b>Information</b>\nThis label wraps automatically.")
MyInfo:Set("<b>Updated information</b>\nYou can replace this text later.")

-- The underlying TextLabel is available if you need direct styling.
-- MyInfo.Label.TextColor3 = Color3.fromRGB(200, 220, 255)

Tabs.Advanced:Section("Dynamic dropdowns")

local DynamicValues = { "Alpha", "Beta" }
local DynamicDropdown = Tabs.Advanced:Dropdown(
    "Dynamic values",
    "DynamicDropdown",
    function()
        -- Always return an array; nil is not a valid empty result in this source.
        return DynamicValues
    end,
    false,
    "Options are requested again when the list opens",
    function(Value)
        print("Dynamic selection:", Value)
    end
)

Tabs.Advanced:Button("Add an option", "Update the provider's source array", "Add", function()
    table.insert(DynamicValues, "Option " .. tostring(#DynamicValues + 1))
    DynamicDropdown.Refresh()
end)

-- Dropdown entries may also be { label = string, value = any } records.
-- Use lowercase label/value field names, as implemented in the source.
-- The closed dropdown displays tostring(value), not the entry's label.
Tabs.Advanced:Dropdown(
    "Record entries",
    "RecordDropdown",
    {
        { label = "Compact layout", value = "compact" },
        { label = "Comfortable layout", value = "comfortable" },
    },
    false,
    "Displayed labels can differ from stored values",
    function(Value)
        print("Stored record value:", Value)
    end
)

Tabs.Advanced:Section("Stat tiles")

-- Page:Tiles(names)
-- Returns a dictionary of actual TextLabels, keyed by the supplied tile names.
-- Titles should be unique strings. Layout is a two-column grid.
local Tiles = Tabs.Advanced:Tiles({ "Status", "Count", "Mode", "Version" })
Tiles.Status.Text = "Ready"
Tiles.Count.Text = "0"
Tiles.Mode.Text = "Demo"
Tiles.Version.Text = "v1.0"

local Count = 0
Tabs.Advanced:Button("Update tiles", "Change labels directly", "Update", function()
    Count += 1
    Tiles.Count.Text = tostring(Count)
end)

Library.group("SYSTEM")
Tabs.Settings = Library.page("UI Settings", "Appearance and lifecycle", "eye")
Tabs.Settings:Section("Theme")

-- Built-in accents: White, Red, Blue, Purple, Gold, Cyan, BloxFruits, Haki.
-- This is an accent selector, not a free-form color picker.
Tabs.Settings:Dropdown(
    "Accent",
    "AccentColor",
    {
        "White",
        "Red",
        "Blue",
        "Purple",
        "Gold",
        "Cyan",
        "BloxFruits",
        "Haki",
    },
    false,
    "Apply a built-in accent",
    function(Value)
        Library.setAccent(Value)
    end
)

-- Library.setAccent(name) applies the accent and refreshes themed controls.
-- It does not itself update Config.AccentColor when called directly.
Config.AccentColor = "Purple"
Library.setAccent(Config.AccentColor)

Tabs.Settings:Section("Menu")
Tabs.Settings:Info("RightShift toggles the window. Minimize shows a floating reopen button.")

Tabs.Settings:Button("Hide menu", "Use RightShift or the floating button to reopen", "Hide", function()
    Library.setVisible(false)
end)

Tabs.Settings:Button("Unload UI", "Disconnect example listeners and destroy the GUI", "Unload", Unload)

-- Library.setStatus(text) and Library.setStatusDot(color?) update the sidebar footer.
Library.setStatus("Example ready")
Library.setStatusDot(Library.theme.good)

-- Library.save(callback) registers ONE change hook; it does not write files.
-- The hook receives no arguments. Read Config from its enclosing scope.
-- Native toggles, slider drags and dropdown clicks call it.
-- Inputs and direct config assignments do not call it automatically.
Library.save(function()
    print("A UI setting changed; save your Config here if wanted.")
end)

-- Select a page explicitly: newly created pages start hidden.
Library.select(Tabs.Main)
Library.setVisible(true)
Library.notify("Solo Hub UI", "Example loaded. Press RightShift to toggle the menu.")

-- SOURCE LIMITATION:
-- Library.destroy() cleans tracked connections and destroys the ScreenGui,
-- but the original library also contains an untracked two-second stats task.
-- That source task is preserved in this extraction; see README.md.

return {
    Library = Library,
    Tabs = Tabs,
    Config = Config,
    Unload = Unload,
}
