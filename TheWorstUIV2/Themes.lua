local Themes = {}
local Defaults = {
    NoiseSizeSliderSettingsWindow = {Value = 1, Type = "Slider", Name = "Noise Size"},
    VingetteTransparencySliderSettingsWindow = {Value = 0, Type = "Slider", Name = "Vingette Transparency"},
    NoiseTransparencySliderSettingsWindow = {Value = 0.2, Type = "Slider", Name = "Noise Transparency"},
    MainFontDropdopwnSettingsFrame = {Value = "Code", Type = "Dropdown", Name = "Main Font Face"},
    LittleFontDropdownSettingsFrame = {Value = "Code", Type = "Dropdown", Name = "Little Font Face"}
}
local Palettes = {
    Default = {"070505", "7f7171", "675555", "0f0f0f", "ffffff", "ffffff"},
    BBot = {"1e1e1e", "7e48a3", "7e48a3", "232323", "ffffff", "ffffff"},
    Fatality = {"1e1842", "c50754", "c50754", "191335", "ffffff", "ffffff"},
    Jester = {"242424", "db4467", "db4467", "1c1c1c", "ffffff", "ffffff"},
    Mint = {"242424", "3db488", "3db488", "1c1c1c", "ffffff", "ffffff"},
    TokyoNight = {"191925", "6759b3", "6759b3", "16161f", "ffffff", "ffffff"},
    Ubuntu = {"3e3e3e", "e2581e", "e2581e", "323232", "ffffff", "ffffff"},
    Quartz = {"232330", "426e87", "426e87", "1d1b26", "ffffff", "ffffff"},
    Nord = {"3b4252", "88c0d0", "88c0d0", "2e3440", "eceff4", "eceff4"},
    Dracula = {"44475a", "ff79c6", "ff79c6", "282a36", "f8f8f2", "f8f8f2"},
    Monokai = {"272822", "f92672", "f92672", "1e1f1c", "f8f8f2", "f8f8f2"},
    Gruvbox = {"3c3836", "fb4934", "fb4934", "282828", "ebdbb2", "ebdbb2"},
    Solarized = {"073642", "cb4b16", "cb4b16", "002b36", "839496", "839496"},
    Catppuccin = {"302d41", "f5c2e7", "f5c2e7", "1e1e2e", "d9e0ee", "d9e0ee"},
    OneDark = {"282c34", "c678dd", "c678dd", "21252b", "abb2bf", "abb2bf"},
    Cyberpunk = {"262335", "00ff9f", "00ff9f", "1a1a2e", "f9f9f9", "f9f9f9"},
    OceanicNext = {"1b2b34", "6699cc", "6699cc", "16232a", "d8dee9", "d8dee9"},
    Material = {"212121", "82aaff", "82aaff", "151515", "eeffff", "eeffff"},
    QwerxPopa = {"000000", "ff0000", "ff0000", "040404", "ffffff", "ffffff"},
}
local ColorFlags = {"MainColorColorpickerSettingsFrame", "SecondColorColorpickerSettingsFrame", "ThirdColorColorpickerSettingsFrame", "SectionsColorColorpickerSettingsFrame", "MainFontColorColorpickerSettingsFrame", "LittleFontColorColorpickerSettingsFrame"}
local ColorNames = {"Main Color", "Second Color", "Third Color", "Sections Color", "Main Font Color", "Little Font Color"}
local Transparencies = {
    Default = {0.2, 0.5, 0.699999988079071, 0.85, 0, 0.5},
    BBot = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Fatality = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Jester = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Mint = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    TokyoNight = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Ubuntu = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Quartz = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Nord = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Dracula = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Monokai = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Gruvbox = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Solarized = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Catppuccin = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    OneDark = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Cyberpunk = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    OceanicNext = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    Material = {0.2, 0.5, 0.7, 0.85, 0, 0.5},
    QwerxPopa = {1, 0.6961538195610046, 0.8192307949066162, 0.8884615302085877, 0, 0.5},
}
for ThemeName, Palette in Palettes do
    local Config = {}
    for Flag, Value in Defaults do
        Config[Flag] = table.clone(Value)
    end
    for Index, Flag in ColorFlags do
        Config[Flag] = {Value = Palette[Index], Type = "Colorpicker", Name = ColorNames[Index], TransparencyValue = Transparencies[ThemeName][Index]}
    end
    Themes[ThemeName] = Config
end
return Themes
