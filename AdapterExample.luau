-- Optional example for the higher-level wrapper found in the same source file.
-- Prefer Example.luau for the native API and complete feature coverage.
-- Both dependencies are downloaded from this GitHub repository.

assert(type(loadstring) == "function", "This example loader requires loadstring.")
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

local Library = LoadRemote("Library.luau")
Library.init({ title = "Solo Hub", subtitle = "Wrapper Example", version = "v1.0", accent = "Blue" })

-- This wrapper's missing-value tests compare against nil, but Library.Cfg
-- returns false for absent flags. Seed defaults explicitly before adding controls.
Library.Cfg.Enabled = true
Library.Cfg.Amount = 25
Library.Cfg.Choice = "First"
Library.Cfg.Many = { "First" }

local CreateWindow = LoadRemote("WindowAdapter.luau")
local Window = CreateWindow(Library)

local Tab = Window:Tab("Example", "star")
local Card = Tab:Card("Controls")

local Toggle = Card:Toggle({
    Name = "Enabled",
    Flag = "Enabled",
    Description = "Use Get() for the current value",
    Default = true,
    Callback = function(Value)
        print("Enabled:", Value)
    end,
})

Toggle:Set(false, true)
print(Toggle:Get())

local Slider = Card:Slider({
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

-- Wrapper Slider:Set writes config but does not update the visual by itself.
Slider:Set(50, true)
Library.refresh()

local Dropdown = Card:Dropdown({
    Name = "Choice",
    Flag = "Choice",
    Values = { "First", "Second", "Third" },
    Default = "First",
    Multi = false,
    Callback = function(Value)
        print("Choice:", Value)
    end,
})

Dropdown:Set("Second", true)
-- Dropdown:Refresh(...) is an empty stub in the original wrapper.
-- For refreshed provider values, use Dropdown._raw.Refresh() or the native API.

Card:Dropdown({
    Name = "Several choices",
    Flag = "Many",
    Values = { "First", "Second", "Third" },
    Multi = true,
})

local Input = Card:Input({
    Name = "Text",
    Flag = "Text",
    Placeholder = "Type here...",
})
-- The wrapper does not apply Input.Default to the TextBox or connect a Callback.
Input:Set("Example")
print(Input:Get())

local Paragraph = Card:Paragraph({ Content = "A paragraph can be updated." })
Paragraph:Set({ Content = "Updated paragraph." })
Card:Label("This wrapper label has no returned handle.")

Card:Button({
    Name = "Notify",
    Callback = function()
        Window:Notify("Example", "Wrapper button clicked.")
    end,
})

-- Window.Flags[flag] stores control handles; use :Get() rather than .Value.
print(Window.Flags.Enabled:Get())

Card:Button({
    Name = "Unload",
    Callback = function()
        Window:Destroy()
    end,
})

-- LoadConfig() BUILDS Settings, Theme and Credits pages; it does not auto-load.
-- These pages retain the original hard-coded paths, links and unload global.
-- It is intentionally not called in this neutral demonstration.
Library.select(Tab._page)
Library.setVisible(true)

return { Library = Library, Window = Window }
