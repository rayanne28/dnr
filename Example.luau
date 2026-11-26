local Library =
    loadstring(game:HttpGet("https://raw.githubusercontent.com/rayanne28/dnr/main/Library.luau"))()

Library.init({
    title = "Neptune Hub",
    subtitle = "Example",
    accent = "Cyan",
    menuKeybind = "RightShift",
})

local Main = Library.page("Main", "", "star")
Main:Section("Controls")

local Toggle = Main:Toggle({
    Name = "Enabled",
    Default = false,
    Keybind = "F6",
    Callback = function(Value)
        print("Enabled:", Value)
    end,
})

Main:Slider({
    Name = "Amount",
    Min = 0,
    Max = 100,
    Default = 25,
    Callback = function(Value)
        print("Amount:", Value)
    end,
})

Main:Dropdown({
    Name = "Mode",
    Values = { "First", "Second", "Third" },
    Default = "First",
    Callback = function(Value)
        print("Mode:", Value)
    end,
})

Main:Input({
    Name = "Text",
    Placeholder = "Type here...",
    Finished = true,
    Callback = function(Value)
        print("Text:", Value)
    end,
})

Main:Button({
    Name = "Notify",
    Callback = function()
        Library.notify("Neptune", "Hello!")
    end,
})

local Settings = Library.page("Settings", "", "eye")
Settings:Section("Interface")
Settings:MenuKeybind()
Settings:Toggle({ Name = "Show keybinds", Callback = Library.setKeybindListVisible })
Settings:Button({ Name = "Unload", ButtonText = "Unload", Callback = Library.destroy })

-- Toggle:Set(true), Toggle:Get(), Toggle:SetKeybind("F7")
