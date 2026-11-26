# Neptune UI

Standalone library with built-in settings, configs and autoload. Only four files are needed: the library, its documented example, this guide, and the Neptune PNG.

## Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Example.luau"))()
```

## Basic setup

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Library.luau"))()
Library.init({ title = "Neptune", accent = "Cyan", menuKeybind = "RightShift" })

local Tabs = {
    Main = Library.page("Main"),
    Settings = Library.page("Settings"),
}
Tabs.Main:Section("Controls")
Tabs.Main:Toggle({ Name = "Enabled", Default = false, Keybind = "F6", Callback = print })

local Manager = Tabs.Settings:LoadSetting({ Folder = "Neptune/MyScript" })
```

Create all your controls before calling `LoadSetting`. It adds the settings UI to **the tab you call it on**, and automatically loads the selected autoload config after setup. Calling it again on the same tab returns the existing manager.

## Settings and config manager

```lua
local Manager = Tabs.Settings:LoadSetting({
    Folder = "Neptune/MyScript", -- relative executor-workspace folder
    AutoLoad = true,            -- default: true
    IgnoreFlags = { "Temporary" },
})
```

The settings page includes a menu-key picker, keybind-list visibility, accent selection, config name input, saved-config dropdown, and Unload. Config buttons are grouped into two compact rows: **Config actions: Save / Load / Delete** and **Autoload: Use selected / Clear**. Actions use the Config name field; choosing a saved config fills that field.

To enable autoload, **save a named config**, then click **Use selected** in the Autoload row. That config loads on future runs when `LoadSetting()` is called. Saving a config alone does not enable autoload. Configs are saved explicitly, not automatically rewritten after every control change.

| Method | Result |
| --- | --- |
| `Manager:Save("Name")` | Saves control values, toggle shortcuts, menu shortcut, accent, and keybind-list visibility. |
| `Manager:Load("Name")` | Restores values and visuals, then dispatches each restored control's callback once. |
| `Manager:List()` | Sorted array of saved config names. |
| `Manager:SetAutoload("Name")` | Selects an existing saved config for future runs. |
| `Manager:GetAutoload()` | Selected config name, or nil. |
| `Manager:LoadAutoload()` | Loads the selected config immediately. |
| `Manager:ClearAutoload()` | Disables future autoload. |
| `Manager:Delete("Name")` | Deletes a saved config; also clears autoload if it selected that config. |
| `Library.LoadAutoloadConfig()` | Calls `LoadAutoload()` on the current `Library.ConfigManager`. |

Save/Load/Delete/SetAutoload/ClearAutoload/LoadAutoload return `success, message`; they report errors without crashing the menu. `Manager.Available` reports basic filesystem support, `Manager.LastLoaded` holds the last loaded name, and `Manager.CurrentConfig` follows the current saved/loaded selection.

Files are stored as `Folder/Configs/Name.json` and `Folder/Autoload.json`. Basic storage needs `readfile`, `writefile`, `isfolder`, and `makefolder`; `listfiles` enables discovery in the saved-config dropdown, and `delfile` enables deletion. If storage is unsupported, the UI explains the limitation and appearance/menu controls remain usable.

Use unique, stable `Flag` strings for settings you want to restore across script changes. Omitted flags default to `Name`. A control with `Save = false`, or a flag listed in `IgnoreFlags`, keeps its current value and shortcut when loading, unless that shortcut conflicts with the restored menu key (the menu key takes priority). Internal config-management controls are excluded automatically. Unknown flags in older files are ignored; an invalid file is rejected before applying its stored control values. Supported saved values are booleans, finite numbers, strings, and arrays of those primitive values; empty single-select dropdowns are preserved too.

## Controls

`Example.luau` is a complete runnable reference you can copy into future AI prompts. It demonstrates every main control, dropdown variants, temporary/ignored flags, tracked connections, cleanup, and config actions, with a commented API reference. `AutoLoad = true` is explicit. Click **Save Default + enable autoload** on its Reference tab once to create and select a config; future runs restore it. All controls accept an options table; the original positional calls remain supported.

| Method | Options / return |
| --- | --- |
| `Tab:Section(title)` | Starts a full-width card for subsequent controls. Returns a layout record; continue calling controls on the tab. |
| `Tab:Toggle(options)` | `Name`, `Flag`, `Description`, `Default`, `Keybind`, `Save`, `Callback`. Returns `Get()`, `Set(value, silent?)`, `SetKeybind(key)`. |
| `Tab:Slider(options)` | `Name`, `Flag`, `Description`, `Default`, `Min`, `Max`, `Step`, `Suffix`, `Save`, `Callback`. Returns `Get()`, `Set(value, silent?)`. Defaults: Min=0, Max=100, Step=1. |
| `Tab:Dropdown(options)` | `Name`, `Flag`, `Description`, `Values`, `Default`, `Multi`, `Save`, `Callback`. Returns `Get()`, `Set(value, silent?)`, `Refresh()`. |
| `Tab:Input(options)` | `Name`, `Flag`, `Description`, `Default`, `Placeholder`, `Finished`, `Save`, `Callback`. Returns the Roblox TextBox. |
| `Tab:Button(options)` | `Name`, `Description`, `ButtonText`, `Callback` (or `Func`). Returns the Roblox TextButton. |
| `Tab:Info(text)` | Wrapped RichText label. Returned handle supports `Set(text)` and exposes `Label`. |
| `Tab:Tiles(names, options?)` | Two-column grid; returns TextLabels keyed by the supplied unique names. Use `{ Standalone = true }` to omit the section card and heading. |
| `Tab:MenuKeybind(label?)` | Menu-key picker. Returns `Get()`, `Set(key)`, and its `Button`. |
| `Tab:LoadSetting(options?)` | Adds the integrated settings UI; returns its config manager. |

`Name` is required for meaningful labels. `Description`, `Flag`, and most options are optional; `Save` defaults to true. `Set(value, true)` suppresses the control callback. `Library.Cfg[flag]` exposes stored values and `Library.controls[flag]` contains registered control handles, including input persistence handles.

Dropdown defaults are **stored values**, not numeric indexes. Multi dropdowns use ordered arrays such as `{ "One", "Two" }`. `Values` may be an array, a function returning an array, or an array of `{ label = "Displayed", value = "stored" }` records. The collapsed text displays the stored value. `Dropdown.Refresh()` rebuilds an open list or updates the collapsed text.

Sliders require `Max > Min` and `Step > 0`; display precision is capped at two decimal places. Inputs with `Finished = true` call back on focus loss; otherwise they call back as text changes. TextBox defaults and config persistence are automatic. Information-label searches index their initial text; changing displayed text with `Set` does not reindex it.

For a Home tab containing only information tiles, use `Home:Tiles({ "Total executions", "Time remaining" }, { Standalone = true })`. This renders the tiles directly on the tab without creating a section or section heading. Existing `Tiles(names)` calls retain their original section layout.

## UI locking

Lock tabs, sections, or individual controls with a rounded, dimmed overlay and lock icon. Clicking a locked item displays your message. This is a reusable UI interaction system; it contains no premium verification or game-specific logic.

```lua
local Section = Tabs.Main:Section("Extra controls")
local Feature = Tabs.Main:Toggle({
    Name = "Example feature",
    Flag = "ExampleFeature",
    Keybind = "K",
    Locked = true,
    LockMessage = "This control is currently unavailable.",
})

Feature:Unlock()
Section:Lock("This section is currently unavailable.")
Section:Unlock()
Tabs.Main:Lock("This tab is currently unavailable.")
Tabs.Main:Unlock()
print(Feature:IsLocked()) -- includes locks inherited from its section/tab

-- Input and Button return Roblox instances; use these helpers for those:
-- Library.lock(MyTextbox, "Editing is disabled.")
-- Library.unlock(MyTextbox)
-- print(Library.isLocked(MyTextbox))
```

Tabs, sections, toggle/slider/dropdown handles, input persistence handles, and menu-key picker handles expose `:Lock(message?)`, `:Unlock()`, and `:IsLocked()`. `Library.lock(target, message?)`, `Library.unlock(target)`, and `Library.isLocked(target)` also accept these targets and the instances returned by Input/Button. Toggle/Slider/Dropdown/Input/Button accept `Locked` and `LockMessage` creation options.

A tab lock blocks tab selection and its controls; if the tab is already selected, its controls become locked in place. A section lock applies to its existing and future controls. Unlocking a parent preserves any locks set on individual children. Locks close dropdowns, cancel affected key capture, release focused inputs, and block toggle shortcuts. The menu shortcut remains available.

Lock state is never stored in configs. Programmatic setters and config callbacks still work while the UI is locked. Locking does not stop actions already running and is not an authorization or code-protection mechanism. The example includes a locked section, an unlock switch, and an individually locked button.

## Keybind behavior

- RightShift is the default menu shortcut. Menu shortcuts work even if Roblox marks the key as already handled, but never while typing into a TextBox.
- Toggle shortcuts skip input Roblox has already handled. Reserved keys such as F7 may therefore bind successfully without activating the toggle; choose an available key such as K instead.
- Click a displayed key and press its replacement. Escape cancels; Backspace clears. A key being captured never activates its shortcut during assignment.
- `Keybind = "F6"` gives a toggle a picker and default shortcut; `Keybind = true` gives it an empty picker.
- Menu and toggle shortcuts use separate keys. Assigning a menu key removes conflicting toggle shortcuts; assigning an already-used toggle key moves it to the new toggle.
- The keybind panel uses the menu's card style, rounded key pills, accent indicators, and live toggle states. Drag its header to move it.
- Minimize/close leaves the floating Neptune logo available to reopen the menu, even with no menu key assigned.

## Library API

Library functions use dot syntax; tab and returned control/manager methods use colon syntax.

| Function | Purpose |
| --- | --- |
| `Library.init(options)` | Updates title, subtitle, version, accent, menuKeybind, showKeybinds, or logoUrl; returns Library. |
| `Library.page(name, subtitle?, icon?)` | Creates a tab; the first tab opens automatically. |
| `Library.group(text)` | Sidebar group heading for subsequently created tabs. |
| `Library.select(tab)` | Selects a tab. |
| `Library.setVisible(boolean)` | Shows/hides the main window and inversely shows/hides its floating logo. |
| `Library.setMenuKeybind(key)` / `getMenuKeybind()` | Sets/gets the menu key. Key names and Enum.KeyCode values are accepted; nil clears it. |
| `Library.setKeybind(flag, key)` | Changes a toggle's keyboard shortcut. |
| `Library.setToggle(flag, value)` | Changes a toggle's state, visuals, and callback. |
| `Library.setKeybindListVisible(boolean)` | Shows/hides the shortcut panel. |
| `Library.setAccent(name)` | Applies a built-in accent. |
| `Library.setLogo(urlOrAssetId)` | Changes header and floating logo. Returns success boolean. |
| `Library.notify(title, message)` | Displays a toast with a smooth slide/fade entrance and exit, with a fixed duration. |
| `Library.setStatus(text)` / `setStatusDot(color?)` | Updates the sidebar footer. |
| `Library.connect(signal, callback)` | Tracks an extra listener for cleanup. |
| `Library.onUnload(callback)` | Registers cleanup code. |
| `Library.destroy()` | Disconnects tracked listeners and destroys the UI; safe to call more than once. |
| `Library.save(callback)` | Registers a setting-change hook; **does not write a config file**. Use Manager:Save for that. |
| `Library.refresh()` / `filter()` | Refreshes themed controls / reapplies the current search. |
| `Library.httpGet(url)` | Built-in executor-request / HttpGet helper. |
| `Library.LoadAutoloadConfig()` | Manually loads the current manager's selected autoload config. |

Accents: White, Red, Blue, Purple, Gold, Cyan, BloxFruits, Haki. Icons: star, target, bars, swords, up, pin, eye. State/accessors include `Cfg`, `controls`, `pages`, `theme`, `screen`, `KeybindFrame`, `ConfigManager`, and `Unloaded`.

Loading a new library instance automatically unloads the previous Neptune instance. PNG URLs require executor support for `writefile` and `getcustomasset` (or `getsynasset`); download/cache handling is built in. The default uploaded PNG is used in both logo locations, with cache file `NeptuneUI-logo.png`. An unsupported image loader leaves a usable fallback icon and a console warning.

## Testing and cached downloads

The library and example compile with the Luau compiler. Mock regression tests cover handled RightShift input, key capture, rounded styling, config callbacks and exclusions, corrupt files, autoload, missing filesystem support, and cleanup. Real MCP testing also verified the published library in a connected Roblox client: native RightShift hide/show, toggle key assignment and activation, the typing guard, filesystem save/load, and autoload after a fresh library load. The Neptune logo, rounded sidebar, and styled keybind panel were inspected in a window capture.

Some clients cache `game:HttpGet` responses across script runs. If an updated URL still shows old branding or lacks `LoadSetting`, use a fresh client session or pin both the example download and its internal library download to the desired Git commit instead of `main`. Loading only a pinned example can still load a cached library if its internal URL points to `main`.
