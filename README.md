# Anime Dice UI extraction

The complete UI implementation extracted from `animediceoutput.luau`, with a commented demonstration in the style of the supplied Linoria example. It uses the source library's own API; it does not depend on Linoria or pretend the two libraries share methods.

## Run from GitHub

Run the full commented native UI demonstration:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Example.luau"))()
```

Run the optional wrapper demonstration:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/AdapterExample.luau"))()
```

For an executor HTTP request function instead of `game:HttpGet`:

```lua
local HttpRequest = request or http_request or httprequest or (syn and syn.request) or (http and http.request)
assert(type(HttpRequest) == "function", "No supported HTTP request function is available")
local Response = HttpRequest({
    Url = "https://raw.githubusercontent.com/rayanne28/dnr/main/Example.luau",
    Method = "GET",
})
assert(type(Response) == "table", "No HTTP response")
local Status = tonumber(Response.StatusCode)
assert(Response.Success ~= false and (Status == nil or (Status >= 200 and Status < 300)), "Example download failed")
assert(type(Response.Body) == "string" and #Response.Body > 0, "Empty response body")
local Chunk, CompileError = loadstring(Response.Body)
assert(Chunk, CompileError)
return Chunk()
```

Both example files download their own dependencies from this repository. They prefer an available HTTP request function and otherwise use `game:HttpGet`. They validate HTTP responses and compilation errors before executing the downloaded source. Local `readfile` support is no longer needed for the examples.

Raw URLs must use `raw.githubusercontent.com`, not a GitHub repository page or `.git` clone URL. `main` tracks current code; replace it with a tag or commit SHA in the entry URL **and the example's `Repo` variable** to pin both the example and its dependencies.

## Files

| File | Purpose |
| --- | --- |
| `Library.luau` | Complete native UI library, including its embedded logo, layout, particles, search, themes, input handlers and controls. Returns the library object. |
| `Example.luau` | Commented native API demonstration covering every implemented control type and the main library methods. |
| `WindowAdapter.luau` | Complete optional higher-level wrapper extracted from the original, including its original settings, theme and credits pages. |
| `AdapterExample.luau` | Commented demonstration of the wrapper's table-based control API and its limitations. |
| `animediceoutput.formatted.luau` | The entire original supplied script, formatted, including its game automation. |
| `extract_ui.py` | Reproducible extraction script with boundary checks and token-aware descriptive renaming. |
| `extraction.json` | Original SHA-256, line count and extraction boundaries. |
| `validation.json` | Extraction checks: unchanged input, preserved method inventory, intact embedded logo and example coverage. |

The original input file is left untouched. The extracted library and wrapper retain their original behavior, including the limitations below. A few central identifiers have descriptive names; this is not a reconstruction of the author's original variable names.

## Loading

These files are client-side Roblox/Luau scripts. The demonstration loaders use executor-provided HTTP access and `loadstring`. Run either GitHub entry point above, or load just the library when building your own UI:

```lua
local Repo = "https://raw.githubusercontent.com/rayanne28/dnr/main/"
local Library = assert(loadstring(game:HttpGet(Repo .. "Library.luau")))()
Library.init({ title = "Example", subtitle = "My UI", version = "v1.0", accent = "Blue" })
Library.group("MAIN")
local Main = Library.page("Main", "Example page", "star")
Main:Section("Information")
Main:Info("Hello from the extracted library.")
Library.select(Main)
```

Loading the library immediately creates one GUI. `init` updates it; there is no `CreateWindow` method and no multiple-window factory. The library needs `Players.LocalPlayer` and `workspace.CurrentCamera` to exist when loaded. Loading `Library.luau` alone does not add demonstration controls; run `Example.luau` for the complete demo.

The library attempts to parent the GUI through `gethui`, then `CoreGui`, then `PlayerGui`. Optional executor functions support GUI protection, identity changes and the bundled logo. If the logo cannot be decoded/written/loaded, the source has a drawn star fallback. It attempts to write `Solo/logo.png` when the necessary functions are available.

## Native library API

Use **dot syntax** for these methods.

| Signature | Behavior / return |
| --- | --- |
| `Library.init(options)` | Updates `title`, `subtitle`, `version`, and optionally `accent`; returns `Library`. |
| `Library.group(text)` | Creates a collapsible sidebar group for subsequent pages; no return. |
| `Library.page(name, subtitle, icon)` | Creates and returns a page. Pages begin hidden. |
| `Library.select(page)` | Selects a page, updates the header and reapplies search. |
| `Library.filter()` | Reapplies the current search box text to rows on the selected page. |
| `Library.setVisible(boolean)` | Shows/hides the main window and inversely shows/hides its floating reopen button. |
| `Library.notify(title, content)` | Creates a toast; source delay is approximately 3.8 seconds before its fade-out. No duration option. |
| `Library.setAccent(name)` | Applies a named accent and refreshes registered theme callbacks. |
| `Library.refresh()` | Runs registered theme/UI refresh callbacks under `pcall`. |
| `Library.setToggle(flag, value)` | Sets a native toggle, if registered, and runs its callback/save hook; otherwise writes the config flag. |
| `Library.setStatus(text)` | Updates sidebar footer text. |
| `Library.setStatusDot(color?)` | Updates the footer dot; defaults to the muted theme color. |
| `Library.save(callback)` | Replaces the single no-argument setting-change hook. Does not itself save a file. |
| `Library.destroy()` | Disconnects tracked connections and destroys the GUI. See the cleanup limitation below. |

`init` also stores arbitrary option keys, but `guiName` and `logoPath` are already consumed during construction. Passing them to `init` does not rebuild the GUI or reload the logo. Title changes do not recalculate the version badge's original measured position. There are no implemented `Center`, `AutoShow`, `Size`, `Position`, or `MenuFadeTime` options.

Named accents: `White`, `Red`, `Blue`, `Purple`, `Gold`, `Cyan`, `BloxFruits`, `Haki`. Unknown names fall back to White. Calling `setAccent` directly does not set `Cfg.AccentColor`; set it explicitly if you want the selection stored.

Named icons: `star`, `target`, `bars`, `swords`, `up`, `pin`, `eye`. Any other name uses the fallback icon.

Exposed data: `Library.Cfg`, `pages`, `toggles`, `binding`, `accents`, `theme`, `fonts`, `screen`, and optional `logo`. `toggles[flag]` contains native toggle handles. `binding` is the current key-capture record, or nil.

Construction helpers also remain available: `themedBy(callback)`, `new(className, properties?, children?)`, `corner(radius?)`, `stroke(color?, transparency?)`, `tween(instance, duration, properties)`, `pad(left, right?, top?, bottom?)`, `text(properties)`, `icon(parent, name, color, position?)`, `paintIcon(instance, color)`, and `draggable(handle, target)`. These are implementation helpers; ordinary consumers can use the page API.

## Native page API

Use **colon syntax** for these methods. Arguments marked `?` can be nil.

### Sections

```lua
local Card = Page:Section("Controls")
```

Creates a full-width card and makes it the destination of later controls on that page. The returned object contains layout fields such as `inst`, `rows`, `n`, and `title`; it does not have control methods. Continue using `Page:Toggle(...)`, not `Card:Toggle(...)`. To target an earlier section, set `Page.card = Card` before adding more controls. Controls create an implicit section if none exists.

### Toggles and keybinds

```lua
Library.Cfg.Enabled = true
local Toggle = Page:Toggle("Enabled", "Enabled", "Description", function(Value)
    print(Value) -- boolean
end, true) -- include the keyboard-binding button

Toggle:Set(false)       -- updates config, visuals, save hook, callback
Toggle:Set(true, true)  -- skips the control callback, still runs save hook
print(Library.Cfg.Enabled)
```

The returned handle has `label` and `Set`. It has no `.Value`, `Get`, or `OnChanged` method. All toggle callbacks are registered at construction and dispatched using `task.spawn`.

Bindings live in `Library.Cfg.Keybinds[flag]` as `Enum.KeyCode` name strings such as `"F6"` or `"LeftAlt"`. Call `Library.refresh()` after changing a binding directly. The fifth argument controls whether the picker is displayed; the global handler can also act on an existing binding when no picker is visible.

Click the key button and press a key to assign it. Escape/Backspace clears it. Interactive assignment removes that same key from other flags. RightShift is reserved for window visibility. There are no mouse-button, hold, always-active, or standalone key-picker controls in this source.

### Sliders

```lua
Library.Cfg.Delay = 2.5
Page:Slider("Delay", "Delay", 0, 10, 0.5, " s", "Description", function(Value)
    print(Value) -- number
end)

Library.Cfg.Delay = 3.5
Library.refresh()
```

Signature: `Page:Slider(label, flag, min, max, step, suffix?, description?, callback?)`.

The native method returns nil. Dragging snaps to `step`, clamps to the bounds, calls the save hook and dispatches the callback. Direct config changes plus `refresh()` update the display and clamp values, but do not call the control callback or save hook. Keep `max > min` and `step > 0`.

Display precision is 0 decimals for `step >= 1`, 1 for `0.1 <= step < 1`, and 2 for smaller steps. This is not Linoria's configurable `Rounding` option; very small steps will still be displayed/rounded to two decimals. Suffixes are appended literally.

### Dropdowns

```lua
Library.Cfg.Choice = "One"
local Dropdown = Page:Dropdown("Choice", "Choice", { "One", "Two" }, false, nil, function(Value)
    print(Value)
end)
Library.Cfg.Choice = "Two"
Dropdown.Refresh()
```

Signature: `Page:Dropdown(label, flag, valuesOrProvider, multi?, description?, callback?)`.

The returned handle only has `Refresh`. Values are either an array or a function returning an array. A provider must return an array even when empty. Entries can be strings or records `{ label = "Displayed label", value = "stored value" }`. The collapsed single-selection text uses `tostring(storedValue)` rather than resolving the entry's display label.

Defaults are actual stored values. A number means a numeric stored value, not an index into the choices. Seed single-selection defaults explicitly, including `""` for an empty selection; the config metatable otherwise makes a missing flag read as `false`.

```lua
Library.Cfg.Many = { "One", "Three" }
local Multi = Page:Dropdown("Several", "Many", { "One", "Two", "Three" }, true, nil, function(Values)
    for Index, Value in ipairs(Values) do
        print(Index, Value)
    end
end)
Library.Cfg.Many = { "Two" }
Multi.Refresh()
```

Multi-select values are ordered arrays, not Linoria-style boolean maps. Clicking options mutates the same array in place; clone it if retaining a snapshot. A selected single value closes its list; a multi list stays open. More than eight options enables the list's filter box. Providers are reevaluated on opening, or by `Refresh()` while the list is open. When closed, `Refresh()` only updates the collapsed text. Direct config assignments and `Refresh()` do not dispatch selection callbacks or the save hook.

### Text inputs

```lua
local Textbox = Page:Input("Name", "Description", "Placeholder")
Textbox.Text = "Initial text"
local Connection = Textbox.FocusLost:Connect(function(EnterPressed)
    if EnterPressed then
        print(Textbox.Text)
    end
end)
-- Disconnect Connection during your script's cleanup.
```

Returns a real Roblox `TextBox`. No flag, default, callback, numeric restriction, maximum length, or config persistence is wired by the native input method. Use its native properties/events and manage those connections yourself.

### Buttons

```lua
Page:Button("Action", "Description", "Run", function()
    Library.notify("Action", "Clicked")
end)
```

Signature: `Page:Button(label, description?, buttonText?, callback)`; returns nil. Callbacks run asynchronously inside `pcall`; errors produce an error toast. No built-in button chaining, sub-buttons, or double-click confirmation exists.

### Information and tiles

```lua
local Info = Page:Info("<b>Heading</b>\nWrapped information.")
Info:Set("Replacement text")
print(Info.Label.Text)

local Tiles = Page:Tiles({ "Status", "Count" })
Tiles.Status.Text = "Ready"
Tiles.Count.Text = "42"
```

`Info` returns `{ Set, Label }`, with `Label` being the underlying TextLabel. It supports RichText and wrapping. Its search index is captured at creation; `Set` changes visible text without updating that index. `Tiles` returns TextLabels keyed by the supplied unique names and lays them out in two columns. Tile search indexes names rather than current displayed values.

## Optional wrapper API

```lua
local Repo = "https://raw.githubusercontent.com/rayanne28/dnr/main/"
local CreateWindow = assert(loadstring(game:HttpGet(Repo .. "WindowAdapter.luau")))()
local Window = CreateWindow(Library)
local Tab = Window:Tab("Main", "star")
local Card = Tab:Card("Controls")
local Toggle = Card:Toggle({ Name = "Enabled", Flag = "Enabled", Callback = print })
```

The wrapper provides colon-method calls with option tables:

| Method | Accepted fields / behavior |
| --- | --- |
| `Window:Tab(name, icon?)` | Creates or returns a cached tab. Some original game tab names also insert automatic sidebar groups. Icon aliases: `bot`, `trending-up`, `flask-conical`, `coins`, `heart`. |
| `Tab:Card(title, unused?)` | Returns a wrapper card that targets the correct native section for every call. |
| `Card:Toggle(options)` | `Name`, `Flag`, `Description`, `Default`, `Callback`. Returns `Get()` and `Set(value, silent?)`. Does not forward a key-picker option. |
| `Card:Slider(options)` | `Name`, `Flag`, `Description`, `Min`, `Max`, `Step`, `Default`, `Suffix`, `Callback`. `Get()`, `Set(value, silent?)`; call `Library.refresh()` after `Set`. |
| `Card:Dropdown(options)` | `Name`, `Flag`, `Description`, `Values` or `Options`, `Default`, `Multi`, `Callback`. `Get()`, `Set(value, silent?)`; `Refresh` is an empty stub. |
| `Card:Input(options)` | `Name`, `Flag`, `Description`, `Placeholder`, `Default`. `Get()` reads actual TextBox text; `Set(text)` writes it. Default is metadata only; callback is not connected. |
| `Card:Button(options)` | `Name`, `Description`, `Callback`. Button text is always `Run`. Returned object is metadata only. |
| `Card:Paragraph(options)` | `Content` or `Title` for initial displayed text. Returns `Set(text)` or `Set({ Content = text })`. Title is not a separate heading. |
| `Card:Label(text)` | Adds an info label; returns nil. |
| `Window:Notify(title, text, unusedDuration?)` | Delegates to the native fixed-duration notification. |
| `Window:IsAlive()` | Returns wrapper lifecycle state. |
| `Window:Spawn(fn, ...)` | Runs and tracks a task while the window is alive; returns its task handle where applicable. |
| `Window:Cancel(task)` | Removes and cancels a tracked task. |
| `Window:Destroy()` | Calls optional `OnClose`, cancels wrapper-tracked jobs, clears an original game global and destroys the native GUI. |
| `Window:LoadConfig()` | Once-only construction of original Settings, Theme, and Credits pages, then selects the first native page. It does not automatically read config from disk. |

`Window.Flags[flag]` stores control handles and `Window.Controls` stores them in creation order. `Window.Tabs` is both a keyed lookup and an array. `.Value` fields on wrapper controls are snapshots from creation, not maintained live; use `Get()` instead.

Important preserved wrapper limitations:

- Missing native config flags resolve to false via a metatable. Wrapper tests against nil therefore skip most `Default` values. Seed flags on `Library.Cfg` before creating controls.
- `Slider:Set` does not snap/clamp or update its visual by itself. Use valid values and refresh explicitly.
- `Dropdown:Refresh(newValues)` has no implementation. For dynamic lists use a provider closure and `_raw.Refresh()` or the native dropdown directly.
- Input `Default` does not populate the actual TextBox, and Input `Flag` is only a registry key. Input changes do not automatically update `Cfg` or invoke callbacks.
- The wrapper's save button uses the hard-coded `SoloHub/AnimeDice/Default.json` path and original filesystem helpers. The save confirmation can appear even when its protected write failed.
- The wrapper's load button copies JSON keys into `Cfg` but does not refresh the UI or dispatch callbacks; it also does not reapply the accent automatically.
- The generated unload button calls `getgenv().SoloHub_AnimeDice_Unload`, which the full game's bootstrap supplies; it is not registered by the extracted library or wrapper. Use your own `Window:Destroy()` button, as in `AdapterExample.luau`.
- Theme/Credits pages retain the original five-color list, source branding, links and clipboard helpers. They are preserved source content, not independently verified recommendations.

## Differences from the supplied Linoria example

This library has no built-in `AddLeftGroupbox`, `AddRightGroupbox`, tabboxes, divider control, dependency boxes, standalone key/color pickers, watermark API, `OnChanged`, `OnUnload`, ThemeManager or SaveManager addon. Use sections, callbacks, the built-in accent presets, native TextBox events and your own cleanup/config code. The example does not invent those missing features.

## Source and validation limits

- Native library extracted from original lines **10-2197**; wrapper from **2201-2641**. Game automation begins after those layers. The whole formatted original is a separate file and still contains all original game code.
- The source includes an always-running two-second task for a hidden player Level/Beli panel. `destroy()` does not stop that task. It also retains theme callbacks and related tables on the returned library object. These behaviors are preserved rather than silently patched.
- Loading a second copy does not automatically unload the first: construction only deletes a legacy GUI named `SoloS2`, while this GUI defaults to `SoloHubUI`. Track and destroy the previous instance yourself.
- The close X hides the main window and floating icon; RightShift can reopen it. Minimize uses `setVisible(false)` and shows the floating icon. Neither button performs a full unload.
- The library computes initial dimensions once, with minimum dimensions that may exceed very small viewports. Device-specific layouts and visual behavior still require Roblox testing.
- All five Luau files passed StyLua parsing and AST verification. The native library's 24 named library methods and eight page methods were preserved, all eight page methods have example coverage, and the complete 42,269-byte embedded PNG matches the original. The original input's SHA-256 was checked again after extraction. Static checks do not establish that every UI interaction works in Roblox. No game or executor code was executed during extraction.

To regenerate the extracted library, wrapper and formatted-original copy, pass the original **unformatted** input file. This does not overwrite the hosted examples:

```powershell
python .\extract_ui.py "path\to\animediceoutput.luau"
npx.cmd --yes @johnnymorganz/stylua-bin --syntax Luau --indent-type Spaces --indent-width 4 --column-width 110 --verify .\Library.luau .\WindowAdapter.luau .\Example.luau .\AdapterExample.luau .\animediceoutput.formatted.luau
```

For future updates from a checkout of this repository:

```powershell
git pull --ff-only
npx.cmd --yes @johnnymorganz/stylua-bin --check .
git add .
git commit -m "Update UI library and examples"
git push origin main
```

The full formatted original is included as a reference and contains the original game automation. The documented entry points run the UI demonstrations.
