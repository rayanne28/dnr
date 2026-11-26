# Neptune UI

Standalone UI library. The repo contains only the library, its example, this guide, and the Neptune PNG.

## Run

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Example.luau"))()
```

## Build your menu

```lua
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Library.luau"))()

Library.init({ title = "Neptune Hub", accent = "Cyan", menuKeybind = "RightShift" })

local Main = Library.page("Main")
Main:Section("Settings")
Main:Toggle({ Name = "Enabled", Default = true, Keybind = "F6", Callback = print })
Main:Slider({ Name = "Amount", Min = 0, Max = 100, Default = 25, Callback = print })
Main:Dropdown({ Name = "Mode", Values = { "One", "Two" }, Default = "One", Callback = print })
Main:MenuKeybind()
```

The first page opens automatically. Defaults, control state, HTTP image loading, and connection cleanup are handled inside the library. Loading a new copy unloads the previous Neptune instance.

## Controls

Controls accept an options table. Use `Name` for the label and optional `Flag` for a unique stored key; without `Flag`, the name is used. `Description` is optional.

| Call | Options |
| --- | --- |
| `Page:Toggle({...})` | `Name`, `Flag`, `Default`, `Keybind`, `Callback` |
| `Page:Slider({...})` | `Name`, `Flag`, `Default`, `Min`, `Max`, `Step`, `Suffix`, `Callback` |
| `Page:Dropdown({...})` | `Name`, `Flag`, `Default`, `Values`, `Multi`, `Callback` |
| `Page:Input({...})` | `Name`, `Flag`, `Default`, `Placeholder`, `Finished`, `Callback` |
| `Page:Button({...})` | `Name`, `ButtonText`, `Callback` |
| `Page:Info("Text")` | Wrapped text / RichText; returned handle supports `:Set("New text")`. |
| `Page:Tiles({"Status", "Count"})` | Returns TextLabels keyed by name; set `Tiles.Status.Text`. |
| `Page:MenuKeybind()` | Adds a clickable picker for the key that shows/hides the menu. |

Toggles, sliders and dropdowns return handles with `:Get()` and `:Set(value, silent?)`. Toggles also support `:SetKeybind("F7")`. Inputs return the Roblox TextBox. Multi dropdowns use arrays such as `{ "One", "Two" }`. Use `Finished = true` to run an input callback on focus loss; otherwise it runs as the text changes.

Existing positional control calls still work. See `Example.luau` for one short example of each main control.

## Keybinds

- Click the key beside a toggle, then press the new key. `Keybind = "F6"` sets an initial binding; `Keybind = true` shows an unassigned picker.
- Click the **Menu keybind** button to change the menu shortcut. It defaults to RightShift and changes immediately.
- Escape cancels a pending edit. Backspace clears a binding. A key being assigned never also activates its shortcut.
- Menu and toggle shortcuts use separate keys. Reusing a toggle key moves it to the new toggle.
- The example's **Show keybinds** toggle displays the current menu and control shortcuts in a small panel.
- Typing in a TextBox does not activate shortcuts. Minimizing or closing the menu leaves the floating Neptune button available to reopen it, even if the menu shortcut is cleared.

You can also call:

```lua
Library.setMenuKeybind("Insert")
Library.setKeybind("Enabled", "F7")
Library.setKeybindListVisible(true)
Library.setVisible(false)
```

## Appearance and cleanup

```lua
Library.setAccent("Purple")
Library.setLogo("rbxassetid://YOUR_IMAGE_ID") -- or an HTTPS PNG URL
Library.notify("Title", "Message")
Library.setStatus("Ready")
Library.onUnload(function() print("Unloaded") end)
Library.destroy()
```

Accents: White, Red, Blue, Purple, Gold, Cyan, BloxFruits, Haki.

The uploaded `NeptuneHubV2Logo-NoBG.png` is the default for both the header and floating button. HTTP PNGs require executor support for `writefile` and `getcustomasset` (or `getsynasset`); image loading and HTTP request selection are built in. If unavailable, a fallback icon remains usable and the library warns in the console. The library writes only its image cache, `NeptuneUI-logo.png`.

For extra listeners, use `Library.connect(signal, callback)` to include them in automatic cleanup. `Library.httpGet(url)` provides the internal request / HttpGet helper. No separate adapter, managers, manual defaults table, or cleanup wrapper is needed.
