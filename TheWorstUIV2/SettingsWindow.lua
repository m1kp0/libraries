getgenv().SettingsWindow = {}
SettingsWindow.__index = SettingsWindow

getgenv().SettingsWindowLoaded = false

-- Services
    local HttpService = game:GetService("HttpService")

-- Local Functions
    _isfolder = function(...) return isfolder(table.concat({...}, "/")) end
    _makefolder = function(...) makefolder(table.concat({...}, "/")) end
    _readfile = function(...) return readfile(table.concat({...}, "/")) end
    _writefile = function(File, Content) writefile(table.concat(File, "/"), Content) end
    _listfiles = function(...) return listfiles(table.concat({...}, "/")) end
    _getcustomasset = function(...) return getcustomasset(table.concat({...}, "/")) end
    _isfile = function(...) return isfile(table.concat({...}, "/")) end

    local function JSONDecode(Data) 
        if typeof(Data) == "table" then return HttpService:JSONDecode(Data) end
        if not _isfile(Data) then return nil end
        if readfile(Data) == "" then return nil end

        return HttpService:JSONDecode(readfile(Data))
    end

    local function JSONEncode(Data) 
        return HttpService:JSONEncode(Data) 
    end

    local function LoadPhotoFromUrl(Url)
        if Url == "" or Url == nil then return nil end
        
        local FileName = string.format("customasset_%s", tostring(math.random(1, 99999)))
        _writefile({FileName}, game:HttpGet(Url))
        task.delay(10, delfile, FileName)

        return getcustomasset(FileName)
    end

    local GetConfigs, LoadConfig, SaveConfig, DeleteConfig, MakeConfigAutoload, CheckAllFiles

function SettingsWindow:CreateWindow(FilesConfig: { Folder: string, GameName: string }) 
    local UI = getgenv().UI
    local Taskbar = UI and UI.Taskbar
    if not Taskbar then
        error("[TheWorstUI V2]: Missing UI / Taskbar")
        return
    end

    local SelectedConfig, ConfigName, ConfigToImport = "", "", ""
    local SelectedTheme, ThemeName, ThemeToImport = "", "", ""
    local SelectedBackground, BackgroundName, ImageLink = "", "", "", "", "", ""
    local MouseWasUnlocked = false

    -- Config Functions
        CheckAllFiles = function()
            if not _isfolder("TheWorstUIV2") then _makefolder("TheWorstUIV2") end
            if not _isfolder(FilesConfig.Folder) then _makefolder(FilesConfig.Folder) end
            if not _isfolder(FilesConfig.Folder, FilesConfig.GameName) then _makefolder(FilesConfig.Folder, FilesConfig.GameName) end
            if not _isfolder(FilesConfig.Folder, FilesConfig.GameName, "Configurations/Config") then _makefolder(FilesConfig.Folder, FilesConfig.GameName, "Configurations/Config") end
            if not _isfile(FilesConfig.Folder, FilesConfig.GameName, "Configurations/PinnedWindows.json") then _writefile({FilesConfig.Folder, FilesConfig.GameName, "Configurations/PinnedWindows.json"}, "{}") end
            
            for _, FolderName in { 
                "Themes", "Backgrounds", "Backgrounds/Images",
                "Autoload", "SizesAndPositions"
            } do if not _isfolder("TheWorstUIV2", FolderName) then 
                _makefolder("TheWorstUIV2", FolderName) 
            end end

            for _, FileName in {
                "SizesAndPositions/Windows.json",
                "Autoload/Autoload.json",
                "Backgrounds/Config.json"
            } do if not _isfile("TheWorstUIV2", FileName) then 
                _writefile({"TheWorstUIV2", FileName}, "") 
            end end
        end; CheckAllFiles()

        GetConfigs = function(Type) CheckAllFiles()
            local Folder = _isfolder(FilesConfig.Folder)
            local ConfigFolder, ConfigList

            if Type == "Config" then ConfigList = _listfiles(FilesConfig.Folder, FilesConfig.GameName, "Configurations/Config")
            elseif Type == "Theme" then ConfigList = _listfiles("TheWorstUIV2/Themes")
            elseif Type == "Background" then ConfigList = _listfiles("TheWorstUIV2/Backgrounds/Images")
            end

            local Data = {}
            for i = 1, #ConfigList do
                local Position
                for _, Extension in {".json", ".png", ".jpg", ".jpeg", ".webp"} do
                    Position = ConfigList[i]:find(Extension, 1, true)
                    if Position then break end
                end
                if Position then
                    local StartPosition = Position
                    local Char = ConfigList[i]:sub(Position, Position)
                    while Char ~= "/" and Char ~= "\\" and Char ~= "" do
                        Position -= 1
                        Char = ConfigList[i]:sub(Position, Position)
                    end
                    if Char == "/" or Char == "\\" then
                        local FileName = ConfigList[i]:sub(Position + 1, StartPosition - 1)
                        if FileName ~= "" then Data[#Data+1] = FileName end
                    end
                end
            end
            return Data
        end

        GetBackgroundFile = function(Name)
            for _, Extension in {".png", ".jpg", ".jpeg", ".webp"} do
                local FileName = "TheWorstUIV2/Backgrounds/Images/" .. Name .. Extension
                if isfile(FileName) then return FileName end
            end
            return nil
        end

        LoadConfig = function(Name, Type, Autoload) CheckAllFiles()
            local FlagsLoadOnly = {
                "MainColorColorpickerSettingsFrame", "SecondColorColorpickerSettingsFrame", "ThirdColorColorpickerSettingsFrame",
                "SectionsColorColorpickerSettingsFrame", "MainFontDropdopwnSettingsFrame", "MainFontColorColorpickerSettingsFrame",
                "LittleFontDropdownSettingsFrame", "LittleFontColorColorpickerSettingsFrame",
                "NoiseTransparencySliderSettingsWindow", "NoiseSizeSliderSettingsWindow",
                "VingetteTransparencySliderSettingsWindow", "EnRuToggle"
            }

			if Type == "Config" then
				local Data, ConfigFileName = nil, string.format("%s/%s/Configurations/Config/%s.json", FilesConfig.Folder, FilesConfig.GameName, Name)

				Data = JSONDecode(ConfigFileName)
				if not Data then return end

                for Element, Value in Data do task.spawn(function()
                    if Element == "MainWindowTWUIV2_WindowBind" then
                        while not UI.Flags[Element] do task.wait() end
                        task.wait(.1)
                    end

                    if UI.Flags[Element] then
                        if Value.Type == "Bind" and (Value.Value == "" or Value.Value == nil) then return end

                        if Element == "ModeDropdown" then 
                            while not getgenv().TheWorstUIV2Loaded do task.wait() end
                            task.wait(.1)
                        end

                        if Value.Type == "Colorpicker" then
                            pcall(function() UI.Flags[Element]:Set(Color3.fromHex(Value.Value), Value.TransparencyValue or 0) end)
                        else
                            pcall(function() UI.Flags[Element]:Set(Value.Value) end)
                        end
                    end
                end) end
			elseif Type == "Theme" then
				local Data, ConfigFileName = nil, string.format("TheWorstUIV2/Themes/%s.json", Name)

				Data = JSONDecode(ConfigFileName)
				if not Data then return end

                for Element, Value in Data do if UI.Flags[Element] then task.spawn(function()
                    if table.find(FlagsLoadOnly, Value.Name) then return end
                    if Value.Name == "English/Русский" then return end
                    if Value.Type == "Colorpicker" then
                        pcall(function() UI.Flags[Element]:Set(Color3.fromHex(Value.Value), Value.TransparencyValue or 0) end)
                    else
                        pcall(function() UI.Flags[Element]:Set(Value.Value) end)
                    end
                end) end end
			elseif Type == "Background" then
                local Config = JSONDecode("TheWorstUIV2/Backgrounds/Config.json")
                local FileName = GetBackgroundFile(Name)

                Taskbar:SetBackground({ 
                    Image = isfile(FileName) and getcustomasset(FileName) or "",
                    Transparency = Config and Config.Transparency or nil
                })
			end
		end

        SaveConfig = function(Name, Type) CheckAllFiles()
			if Type == "Config" then
				local Data = {}

                for Element, Value in UI.Flags do 
                    if table.find({ "Window", "Tab", "Section", "Label", "Button" }, Value.Type) then continue end
                    
                    local ValueData = {}; for Index, Item in Value do
                        if typeof(Item) == "Color3" then
                            ValueData[Index] = Color3.new(Item.R, Item.G, Item.B):ToHex()
                        elseif typeof(Item) ~= "function" then 
                            ValueData[Index] = Item
                        end
                    end

                    Data[Element] = ValueData
                end
                
				writefile(string.format(
                    "%s/%s/Configurations/Config/%s.json", FilesConfig.Folder, FilesConfig.GameName, Name
                ), tostring(JSONEncode(Data)))
			elseif Type == "Theme" then
                local FlagsSaveOnly = {
                    "MainColorColorpickerSettingsFrame", "SecondColorColorpickerSettingsFrame", "ThirdColorColorpickerSettingsFrame",
                    "SectionsColorColorpickerSettingsFrame", "MainFontDropdopwnSettingsFrame", "MainFontColorColorpickerSettingsFrame",
                    "LittleFontDropdownSettingsFrame", "LittleFontColorColorpickerSettingsFrame",
                    "NoiseTransparencySliderSettingsWindow", "NoiseSizeSliderSettingsWindow",
                    "VingetteTransparencySliderSettingsWindow"
                }

				local Data = {}

				for Element, Value in UI.Flags do 
                    if not table.find(FlagsSaveOnly, Element) then continue end

                    local ValueData = {}; for Index, Item in Value do
                        if typeof(Item) == "Color3" then
                            ValueData[Index] = Color3.new(Item.R, Item.G, Item.B):ToHex()
                        elseif typeof(Item) ~= "function" then 
                            ValueData[Index] = Item
                        end
                    end

                    Data[Element] = ValueData
                end

                writefile(string.format("TheWorstUIV2/Themes/%s.json", Name), tostring(JSONEncode(Data)))
			elseif Type == "Background" then
                local FileName = GetBackgroundFile(Name) or ""
                local Config = JSONDecode("TheWorstUIV2/Backgrounds/Config.json")
                local LoadedImage = game:HttpGet(ImageLink)

				writefile(FileName, LoadedImage)

                Taskbar:SetBackground({ Image = getcustomasset(FileName), Transparency = Config and Config.Transparency or nil })
			end
		end

        DeleteConfig = function(Name, Type) CheckAllFiles()
            local FileString = ""

            if Type == "Config" then 
                FileString = string.format("%s/%s/Configurations/Config/%s.json", FilesConfig.Folder, FilesConfig.GameName, Name)
            elseif Type == "Theme" then
                FileString = string.format("TheWorstUIV2/Themes/%s.json", Name)
            elseif Type == "Background" then
                FileString = GetBackgroundFile(Name) or ""
            end

            if isfile(FileString) then delfile(FileString) end
        end

        MakeConfigAutoload = function(Name, Type, Remove) CheckAllFiles()
            local TableAutoload = JSONDecode("TheWorstUIV2/Autoload/Autoload.json") or {}

            if not Remove then
                if Type == "Config" then
                    TableAutoload.Configs = TableAutoload.Configs or {}
                    TableAutoload.Configs[tostring(game.PlaceId)] = Name
                elseif Type == "Theme" then
                    TableAutoload["Theme"] = Name
                else
                    TableAutoload["Background"] = Name
                end
            else
                if Type == "Config" then
                    TableAutoload.Configs = TableAutoload.Configs or {}
                    TableAutoload.Configs[tostring(game.PlaceId)] = nil
                elseif Type == "Theme" then
                    TableAutoload["Theme"] = nil
                else
                    TableAutoload["Background"] = nil
                end
            end

            writefile("TheWorstUIV2/Autoload/Autoload.json", JSONEncode(TableAutoload))
        end

    -- Load Themes & Backgrounds
        task.spawn(function()
            local Themes = loadstring(game:HttpGet("https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Themes.lua"))()
            for ThemeName, ThemeConfig in Themes or {} do
                _writefile(
                    { "TheWorstUIV2", "Themes", ThemeName .. ".json" },
                    JSONEncode(ThemeConfig)
                )
            end
        end)

        task.spawn(function()
            local BackgroundImages = {
                ["4k_landscape.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/4k_landscape.jpg",
                ["Wallpaper4k_house.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/Wallpaper4k_house.jpg",
                ["landscape2.jpeg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/landscape2.jpeg",
                ["snow.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/snow.jpg",
                ["cat.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/cat.jpg",
                ["forest.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/forest.jpg",
                ["hill.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/hill.jpg",
                ["landscape3.webp"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/landscape3.webp",
                ["red.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/red.png",
                ["flower1.jpg"] = "https://gitlab.com/m1kp0/libraries/-/raw/main/TheWorstUIV2/Images/flower1.jpg",
            }
            for FileName, Url in BackgroundImages do
                local Path = "TheWorstUIV2/Backgrounds/Images/" .. FileName
                if not isfile(Path) then
                    local Success, Data = pcall(function() return game:HttpGet(Url) end)
                    if Success and Data then
                        writefile(Path, Data)
                    end
                end
            end
        end)

    -- Elements
        local Elements = {
            Window = nil,
            Tabs = {},
            Sections = {},
            Dropdowns = {},
            Labels = {},
            Sliders = {},
            Toggles = {}
        }

        local SelectedNotifications = {}
        local SelectedWindows = {}
        local MouseUnlockConnection

        local FontsList = {
            "Legacy", "Arial", "ArialBold", "SourceSans", "SourceSansBold", "SourceSansLight", "SourceSansItalic", "Bodoni", 
            "Garamond", "Cartoon", "Code", "Highway", "SciFi", "Arcade", "Fantasy", "Antique", "SourceSansSemibold", "Gotham", 
            "GothamMedium", "GothamBold", "GothamBlack", "AmaticSC", "Bangers", "Creepster", "DenkOne", "Fondamento", "FredokaOne",
            "GrenzeGotisch", "IndieFlower", "JosefinSans", "Jura", "Kalam", "LuckiestGuy", "Merriweather", "Michroma", "Nunito",
            "Oswald", "PatrickHand", "PermanentMarker", "Roboto", "RobotoCondensed", "RobotoMono", "Sarpanch", "SpecialElite",
            "TitilliumWeb", "Ubuntu", "BuilderSans", "BuilderSansMedium", "BuilderSansBold", "BuilderSansExtraBold", "Arimo", "ArimoBold"
        }

        Elements.Window = Taskbar:CreateWindow({ 
            Name = "Settings",
            Icon = "settings",
            Description = "UI Theme and Configuration settings",
            Pinned = false,
            Flag = "SettingsWindowTheWorstUIV2"
        })

        Elements.Tabs.ConfigTab = Elements.Window:CreateTab({ Name = "Config", Flag = "ConfigTab" })
            Elements.Sections.ConfigSavingSection = Elements.Tabs.ConfigTab:CreateSection({ Name = "Save", Side = "Right", Group = "SaveImportConfig", Flag = "ConfigSavingSection"  })
                Elements.Sections.ConfigSavingSection:CreateDividier()

                Elements.Dropdowns.ConfigListSave = Elements.Sections.ConfigSavingSection:CreateDropdown({
                    Name = "Config List",
                    Flag = "ConfigListSaveDropdown",
                    Options = GetConfigs("Config"),
                    Callback = function(Option) 
                        SelectedConfig = Option
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateTextbox({
                    Name = "Config Name",
                    Flag = "ConfigNameTextbox",
                    Callback = function(Text)
                        Text = Text:gsub(" ", "_")
                        ConfigName = Text
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateDividier()

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Load",
                    Flag = "ConfigLoadButton",
                    Callback = function()
                        if SelectedConfig == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Config", Description = "Use 'Config List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        local ConfigToLoad = SelectedConfig
                        LoadConfig(SelectedConfig, "Config", false)
                        Taskbar:CreateNotification({ Name = "Loaded Config", Description = ConfigToLoad, Group = "LoadConfigNotify" })
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Save",
                    Flag = "ConfigSaveButton",
                    DoubleTap = true,
                    Callback = function()
                        if ConfigName == "" then 
                            Taskbar:CreateNotification({ Name = "Enter a Name", Description = "Use 'Config Name'", Group = "EnterANameNotify" })
                            return 
                        end

                        SaveConfig(ConfigName, "Config")
                        Taskbar:CreateNotification({ Name = "Saved Config", Description = ConfigName, Group = "SaveConfigNotify" })

                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Overwrite",
                    Flag = "ConfigOverwriteButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedConfig == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Config", Description = "Use 'Config List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        SaveConfig(SelectedConfig, "Config")
                        Taskbar:CreateNotification({ Name = "Overwrited Config", Description = SelectedConfig, Group = "OverwriteConfigNotify" })

                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Rename",
                    Flag = "ConfigRenameButton",
                    DoubleTap = true,
                    Callback = function()
                        if ConfigName == "" then 
                            Taskbar:CreateNotification({ Name = "Enter a Name", Description = "Use 'Config Name'", Group = "EnterANameNotify" })
                            return 
                        end

                        if SelectedConfig == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Config", Description = "Use 'Config List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        DeleteConfig(SelectedConfig, "Config")
                        SaveConfig(ConfigName, "Config")

                        Taskbar:CreateNotification({ 
                            Name = "Renamed Config", 
                            Description = string.format("%s --> %s", SelectedConfig, ConfigName), 
                            Group = "RenameConfigNotify" 
                        })

                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Delete",
                    Flag = "ConfigDeleteButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedConfig == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Config", Description = "Use 'Config List'", Group = "SelectAConfigNotify" })
                        end

                        DeleteConfig(SelectedConfig, "Config")
                        Taskbar:CreateNotification({ Name = "Deleted Config", Description = SelectedConfig, Group = "DeleteAConfigNotify" })

                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateDividier()

                Elements.Labels.ConfigAutoloadLabel = Elements.Sections.ConfigSavingSection:CreateLabel({
                    Name = string.format(
                        "Autoload: %s", 
                        ((JSONDecode("TheWorstUIV2/Autoload/Autoload.json") or {}).Configs or {})[tostring(game.PlaceId)] or "None"
                    ),
                    Flag = "ConfigAutoloadLabel"
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Add To Autoload",
                    Flag = "ConfigAddAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedConfig, "Config", false)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ConfigAutoloadLabel:Set(string.format("Autoload: %s", tostring(SelectedConfig)))
                        else
                            Elements.Labels.ConfigAutoloadLabel:Set(string.format("автозагрузка: %s", tostring(SelectedConfig)))
                        end
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Remove Autoload",
                    Flag = "ConfigRemoveAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedConfig, "Config", true)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ConfigAutoloadLabel:Set("Autoload: None")
                        else
                            Elements.Labels.ConfigAutoloadLabel:Set("автозагрузка: нет")
                        end
                    end
                })

                Elements.Sections.ConfigSavingSection:CreateDividier()

                Elements.Sections.ConfigSavingSection:CreateButton({
                    Name = "Refresh List",
                    Flag = "ConfigRefreshButton",
                    Callback = function()
                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

            Elements.Sections.ConfigImportSection = Elements.Tabs.ConfigTab:CreateSection({ Name = "Export & Import", Side = "Right", Group = "SaveImportConfig", Flag = "ConfigImportSection"  })
                Elements.Sections.ConfigImportSection:CreateDividier()

                Elements.Dropdowns.ConfigListImport = Elements.Sections.ConfigImportSection:CreateDropdown({
                    Name = "Config List",
                    Flag = "ConfigListImportDropdown",
                    Options = GetConfigs("Config"),
                    Callback = function(Option) 
                        SelectedConfig = Option
                    end
                })

                Elements.Sections.ConfigImportSection:CreateTextbox({
                    Name = "Config Name",
                    Flag = "ConfigImportNameTextbox",
                    Callback = function(Text)
                        Text = Text:gsub(" ", "_")
                        ConfigName = Text
                    end
                })

                Elements.Sections.ConfigImportSection:CreateTextbox({
                    Name = "Config (Import)",
                    Flag = "ConfigImportTextbox",
                    Callback = function(Text)
                        ConfigToImport = Text
                    end
                })

                Elements.Sections.ConfigImportSection:CreateDividier()

                Elements.Sections.ConfigImportSection:CreateButton({
                    Name = "Import",
                    Flag = "ConfigImportButton",
                    DoubleTap = true,
                    Callback = function()
                        if ConfigToImport == "" then
                            Taskbar:CreateNotification({ Name = "Enter a Config", Description = "Use 'Config (Import)'", Group = "EnterAConfigNotify" }) 
                            return
                        end

                        writefile(
                            string.format("%s/%s/Configurations/Config/%s.json", FilesConfig.Folder, FilesConfig.GameName, ConfigName), 
                            ConfigToImport
                        )

                        Taskbar:CreateNotification({ Name = "Imported", Description = ConfigName, Group = "ImportedConfigNotify" })

                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

                Elements.Sections.ConfigImportSection:CreateButton({
                    Name = "Export",
                    Flag = "ConfigExportButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedConfig == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Config", Description = "Use 'Config List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        local ConfigString = readfile(string.format(
                            "%s/%s/Configurations/Config/%s.json", FilesConfig.Folder, FilesConfig.GameName, SelectedConfig
                        )); setclipboard(ConfigString)

                        Taskbar:CreateNotification({ Name = "Exported", Description = "To your clipboard.", Group = "ExportedConfigNotify" })
                    end
                })

                Elements.Sections.ConfigImportSection:CreateDividier()

                Elements.Sections.ConfigImportSection:CreateButton({
                    Name = "Refresh List",
                    Flag = "ConfigImportRefreshButton",
                    Callback = function()
                        Elements.Dropdowns.ConfigListImport:Refresh(GetConfigs("Config"))
                        Elements.Dropdowns.ConfigListSave:Refresh(GetConfigs("Config"))
                    end
                })

            Elements.Sections.NotifySection = Elements.Tabs.ConfigTab:CreateSection({ Name = "Notifications", Side = "Left", Flag = "NotifySection"  })
                Elements.Sections.NotifySection:CreateDividier()

                Elements.Sections.NotifySection:CreateToggle({
                    Name = "Enable Notifications",
                    Flag = "GlobalNotificationsToggleSettingsWindow",
                    Default = true,
                    Callback = function(Bool)
                        Taskbar:ConfigNotifications({ Enabled = Bool })
                    end
                })

                Elements.Sections.NotifySection:CreateSlider({
                    Name = "Sounds Volume",
                    Min = 0, 
                    Max = 5,
                    Default = 1,
                    Flag = "GlobalSoundsVolumeSettingsWindow",
                    Callback = function(Value)
                        Taskbar:ConfigNotifications({ Volume = Value })
                    end
                })

                Elements.Sections.NotifySection:CreateDropdown({
                    Name = "Sounds List",
                    Flag = "SoundsListDropdown",
                    Options = {
                        "TheWorst ((default))", "Neverlose", 
                        "CS:GO Headshot", "Half-life button", 
                        "Smack", "EZ", 
                        "Steam notification", "Steam notification ((2))",
                        "Pizza scream", "Skeleton roar"
                    },
                    Default = "TheWorst ((default))",
                    Callback = function(Option) 
                        local Sounds = {
                            ["TheWorst ((default))"] = "96867813755421",
                            ["Neverlose"] = "97643101798871",
                            ["CS:GO Headshot"] = "5764885315",
                            ["Half-life button"] = "8470808181",
                            ["Smack"] = "6509749580",
                            ["EZ"] = "18603736229",
                            ["Steam notification"] = "195868961",
                            ["Steam notification 2"] = "18317665126",
                            ["Pizza scream"] = "154157563",
                            ["Skeleton roar"] = "139143665558961",
                        }

                        Taskbar:ConfigNotifications({ Sound = Sounds[Option] or "" })
                    end
                })

            Elements.Sections.TaskbarSettingsSection = Elements.Tabs.ConfigTab:CreateSection({ Name = "Taskbar", Side = "Left", Flag = "TaskbarSettingsSection"  })
                Elements.Sections.TaskbarSettingsSection:CreateDividier()

                Elements.Sections.TaskbarSettingsSection:CreateToggle({
                    Name = "Auto Close",
                    Flag = "AutoCloseTaskbarToggle",
                    Callback = function(Bool)
                        Taskbar:ToggleAutoClose(Bool)
                    end
                })

                Elements.Sections.TaskbarSettingsSection:CreateSlider({
                    Name = "Speed",
                    Min = 0, 
                    Max = 2,
                    Default = 0.3,
                    Increment = 0.1,
                    Flag = "CloseSpeedSliderSettingsWindow",
                    Callback = function(Value)
                        Taskbar:ConfigAutoClose({ Speed = Value })
                    end
                })

                Elements.Sections.TaskbarSettingsSection:CreateSlider({
                    Name = "Delay",
                    Min = 0, 
                    Max = 1,
                    Default = 0.2,
                    Increment = 0.1,
                    Flag = "CloseDelaySliderSettingsWindow",
                    Callback = function(Value)
                        Taskbar:ConfigAutoClose({ Delay = Value })
                    end
                })

                Elements.Sections.TaskbarSettingsSection:CreateDividier()

                Elements.Sections.TaskbarSettingsSection:CreateDropdown({
                    Name = "Watermark Config",
                    Flag = "WatermarkConfigDropdown",
                    Options = {"Enabled", "Script", "Name", "FPS", "Ping"},
                    Multi = true,
                    Default = {"Enabled", "Script", "FPS", "Ping"},
                    Callback = function(Options)
                        local ConfigSet = {
                            Enabled = false,
                            ShowScript = false,
                            ShowName = false,
                            ShowFPS = false,
                            ShowPing = false
                        }

                        local TableConfig = {
                            ["Enabled"] = "Enabled",
                            ["Script"] = "ShowScript",
                            ["Name"] = "ShowName",
                            ["FPS"] = "ShowFPS",
                            ["Ping"] = "ShowPing"
                        }

                        if typeof(Options) == "table" then for _, Option in Options do
                            ConfigSet[TableConfig[Option]] = true
                        end end

                        Taskbar:ConfigWatermark(ConfigSet)
                    end
                })

                Elements.Sections.TaskbarSettingsSection:CreateDividier()

                Elements.Sections.TaskbarSettingsSection:CreateDropdown({
                    Name = "Mode",
                    Flag = "ModeDropdown",
                    Options = {"Windows", "OneWindow"},
                    Default = "Windows",
                    Callback = function(Option)
                        Taskbar:SetMode(Option)
                    end
                })

            Elements.Sections.OtherSection = Elements.Tabs.ConfigTab:CreateSection({ Name = "Mouse", Side = "Left", Flag = "OtherSection"  })
                Elements.Sections.OtherSection:CreateDividier()

                Elements.Sections.OtherSection:CreateToggle({
                    Name = "Unlock Mouse",
                    Flag = "UnlockMouseToggle",
                    Callback = function(Bool)
                        local RunService = game:GetService("RunService")
                        local UserInputService = game:GetService("UserInputService")

                        if Bool then
                            MouseWasUnlocked = true
                            MouseUnlockConnection = RunService.RenderStepped:Connect(function()
                                if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end
                                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                                UserInputService.MouseIconEnabled = true
                            end)
                        else
                            if MouseWasUnlocked then 
                                if MouseUnlockConnection then
                                    MouseUnlockConnection:Disconnect(); MouseUnlockConnection = nil
                                end
                                UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                                UserInputService.MouseIconEnabled = false
                            end
                        end
                    end
                }):CreateBind({Flag = "UnlockMouseBind"})

                Elements.Sections.OtherSection:CreateToggle({
                    Name = "Auto Unlock Mouse",
                    Flag = "AutoUnlockMouseToggle",
                    Callback = function(Bool)
                        Taskbar:SetAutoUnlockMouse(Bool)
                    end
                })

        Elements.Tabs.ThemeTab = Elements.Window:CreateTab({ Name = "Theme", Flag = "ThemeTab"  })
            Elements.Sections.ThemeSavingSection = Elements.Tabs.ThemeTab:CreateSection({ Name = "Save", Side = "Right", Group = "SaveImportTheme", Flag = "ThemeSavingSection"  })
                Elements.Sections.ThemeSavingSection:CreateDividier()

                Elements.Dropdowns.ThemesListSave = Elements.Sections.ThemeSavingSection:CreateDropdown({
                    Name = "Themes List",
                    Flag = "ThemesListSaveDropdown",
                    Options = GetConfigs("Theme"),
                    Callback = function(Option) 
                        SelectedTheme = Option
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateTextbox({
                    Name = "Theme Name",
                    Flag = "ThemeNameTextbox",
                    Callback = function(Text)
                        Text = Text:gsub(" ", "_")
                        ThemeName = Text
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateDividier()

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Load",
                    Flag = "ThemeLoadButton",
                    Callback = function()
                        if SelectedTheme == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Theme", Description = "Use 'Themes List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        local ConfigToLoad = SelectedTheme
                        LoadConfig(SelectedTheme, "Theme", false)
                        Taskbar:CreateNotification({ Name = "Loaded Theme", Description = ConfigToLoad, Group = "LoadConfigNotify" })
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Save",
                    Flag = "ThemeSaveButton",
                    DoubleTap = true,
                    Callback = function()
                        if ThemeName == "" then 
                            Taskbar:CreateNotification({ Name = "Enter a Name", Description = "Use 'Theme Name'", Group = "EnterANameNotify" })
                            return 
                        end

                        SaveConfig(ThemeName, "Theme")
                        Taskbar:CreateNotification({ Name = "Saved Theme", Description = ThemeName, Group = "SaveConfigNotify" })

                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Overwrite",
                    Flag = "ThemeOverwriteButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedTheme == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Theme", Description = "Use 'Themes List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        SaveConfig(SelectedTheme, "Theme")
                        Taskbar:CreateNotification({ Name = "Overwrited Theme", Description = SelectedTheme, Group = "OverwriteConfigNotify" })

                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Rename",
                    Flag = "ThemeRenameButton",
                    DoubleTap = true,
                    Callback = function()
                        if ThemeName == "" then 
                            Taskbar:CreateNotification({ Name = "Enter a Name", Description = "Use 'Theme Name'", Group = "EnterANameNotify" })
                            return 
                        end

                        if SelectedTheme == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Theme", Description = "Use 'Themes List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        DeleteConfig(SelectedTheme, "Theme")
                        SaveConfig(ThemeName, "Theme")

                        Taskbar:CreateNotification({ 
                            Name = "Renamed Theme", 
                            Description = string.format("%s --> %s", SelectedTheme, ThemeName), 
                            Group = "RenameConfigNotify" 
                        })

                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Delete",
                    Flag = "ThemeDeleteButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedTheme == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Theme", Description = "Use 'Themes List'", Group = "SelectAConfigNotify" })
                        end

                        DeleteConfig(SelectedTheme, "Theme")
                        Taskbar:CreateNotification({ Name = "Deleted Theme", Description = SelectedTheme, Group = "DeleteAConfigNotify" })

                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateDividier()

                Elements.Labels.ThemeAutoloadLabel = Elements.Sections.ThemeSavingSection:CreateLabel({
                    Name = string.format(
                        "Autoload: %s", 
                        ((JSONDecode("TheWorstUIV2/Autoload/Autoload.json") or {}).Theme) or "None"
                    ),
                    Flag = "ThemeAutoloadLabel"
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Add To Autoload",
                    Flag = "ThemeAddAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedTheme, "Theme", false)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ThemeAutoloadLabel:Set(string.format("Autoload: %s", SelectedTheme))
                        else
                            Elements.Labels.ThemeAutoloadLabel:Set(string.format("автозагрузка: %s", SelectedTheme))
                        end
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Remove Autoload",
                    Flag = "ThemeRemoveAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedTheme, "Theme", true)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ThemeAutoloadLabel:Set("Autoload: None")
                        else
                            Elements.Labels.ThemeAutoloadLabel:Set("автозагрузка: нет")
                        end
                    end
                })

                Elements.Sections.ThemeSavingSection:CreateDividier()

                Elements.Sections.ThemeSavingSection:CreateButton({
                    Name = "Refresh List",
                    Flag = "ThemeRefreshButton",
                    Callback = function()
                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

            Elements.Sections.ThemeImportSection = Elements.Tabs.ThemeTab:CreateSection({ Name = "Export & Import", Side = "Right", Group = "SaveImportTheme", Flag = "ThemeImportSection"  })
                Elements.Sections.ThemeImportSection:CreateDividier()

                Elements.Dropdowns.ThemesListImport = Elements.Sections.ThemeImportSection:CreateDropdown({
                    Name = "Theme List",
                    Flag = "ThemesListImportDropdown",
                    Options = GetConfigs("Theme"),
                    Callback = function(Option) 
                        SelectedTheme = Option
                    end
                })

                Elements.Sections.ThemeImportSection:CreateTextbox({
                    Name = "Theme Name",
                    Flag = "ThemeImportNameTextbox",
                    Callback = function(Text)
                        Text = Text:gsub(" ", "_")
                        ThemeName = Text
                    end
                })

                Elements.Sections.ThemeImportSection:CreateTextbox({
                    Name = "Theme (Import)",
                    Flag = "ThemeImportTextbox",
                    Callback = function(Text)
                        ThemeToImport = Text
                    end
                })

                Elements.Sections.ThemeImportSection:CreateDividier()

                Elements.Sections.ThemeImportSection:CreateButton({
                    Name = "Import",
                    Flag = "ThemeImportButton",
                    DoubleTap = true,
                    Callback = function()
                        if ThemeToImport == "" then
                            Taskbar:CreateNotification({ Name = "Enter a Theme", Description = "Use 'Theme (Import)'", Group = "EnterAConfigNotify" }) 
                            return
                        end

                        writefile(
                            string.format("TheWorstUIV2/Themes/%s.json", ThemeName), 
                            ThemeToImport
                        )

                        Taskbar:CreateNotification({ Name = "Imported", Description = ThemeName, Group = "ImportedConfigNotify" })

                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

                Elements.Sections.ThemeImportSection:CreateButton({
                    Name = "Export",
                    Flag = "ThemeExportButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedTheme == "" then 
                            Taskbar:CreateNotification({ Name = "Select a Theme", Description = "Use 'Themes List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        local ThemeString = readfile(string.format(
                            "TheWorstUIV2/Themes/%s.json", SelectedTheme
                        )); setclipboard(ThemeString)

                        Taskbar:CreateNotification({ Name = "Exported", Description = "To your clipboard.", Group = "ExportedConfigNotify" })
                    end
                })

                Elements.Sections.ThemeImportSection:CreateDividier()

                Elements.Sections.ThemeImportSection:CreateButton({
                    Name = "Refresh List",
                    Flag = "ThemeImportRefreshButton",
                    Callback = function()
                        Elements.Dropdowns.ThemesListImport:Refresh(GetConfigs("Theme"))
                        Elements.Dropdowns.ThemesListSave:Refresh(GetConfigs("Theme"))
                    end
                })

            Elements.Sections.ThemeEditSection = Elements.Tabs.ThemeTab:CreateSection({ Name = "General", Side = "Left", Flag = "ThemeEditSection"  })
                Elements.Sections.ThemeEditSection:CreateDividier()

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Main Color",
                    DefaultColor = Color3.fromRGB(20, 20, 20),
                    DefaultTransparency = 0.4,
                    Flag = "MainColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetWindowsColor(Color, Transparency, "Main")
                    end
                })

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Second Color",
                    DefaultColor = Color3.fromRGB(240, 240, 240),
                    DefaultTransparency = 0.5,
                    Flag = "SecondColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetWindowsColor(Color, Transparency, "Second")
                    end
                })

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Third Color",
                    DefaultColor = Color3.fromRGB(0, 0, 0),
                    DefaultTransparency = 0.7,
                    Flag = "ThirdColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetWindowsColor(Color, Transparency, "Third")
                    end
                })

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Sections Color",
                    DefaultColor = Color3.fromRGB(0, 0, 0),
                    DefaultTransparency = 0.85,
                    Flag = "SectionsColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetWindowsColor(Color, Transparency, "Sections")
                    end
                })

                Elements.Sections.ThemeEditSection:CreateDividier()

                Elements.Sections.ThemeEditSection:CreateDropdown({
                    Name = "Main Font Face",
                    Options = FontsList,
                    Default = "Code",
                    Flag = "MainFontDropdopwnSettingsFrame",
                    Callback = function(Option) 
                        if not getgenv().SettingsWindowLoaded then return end
                        if Option == "" then return end
                        Taskbar:SetFont({ Font = Option, Type = "Main" })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Main Font Color",
                    DefaultColor = Color3.fromRGB(240, 240, 240),
                    DefaultTransparency = 0,
                    Flag = "MainFontColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetFont({ Color = Color, Transparency = Transparency, Type = "Main" })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateDropdown({
                    Name = "Little Font Face",
                    Options = FontsList,
                    Default = "Code",
                    Flag = "LittleFontDropdownSettingsFrame",
                    Callback = function(Option) 
                        if not getgenv().SettingsWindowLoaded then return end
                        if Option == "" then return end
                        Taskbar:SetFont({ Font = Option, Type = "Little" })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateColorpicker({
                    Name = "Little Font Color",
                    DefaultColor = Color3.fromRGB(240, 240, 240),
                    DefaultTransparency = 0.5,
                    Flag = "LittleFontColorColorpickerSettingsFrame",
                    Callback = function(Color, Transparency)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetFont({ Color = Color, Transparency = Transparency, Type = "Little" })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateDividier()

                Elements.Sections.ThemeEditSection:CreateSlider({
                    Name = "Noise Transparency",
                    Min = 0, 
                    Max = 1,
                    Default = 0.8,
                    Increment = 0.01,
                    Flag = "NoiseTransparencySliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetNoise({ Transparency = Value })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateSlider({
                    Name = "Noise Size",
                    Min = 0.1, 
                    Max = 10,
                    Default = 1,
                    Increment = 0.1,
                    Flag = "NoiseSizeSliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetNoise({ Size = Value })
                    end
                })

                Elements.Sections.ThemeEditSection:CreateDividier()

                Elements.Sections.ThemeEditSection:CreateSlider({
                    Name = "Vingette Transparency",
                    Min = 0, 
                    Max = 1,
                    Default = 0,
                    Increment = 0.01,
                    Flag = "VingetteTransparencySliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetVingette({ Transparency = Value })
                    end
                })

        Elements.Tabs.BackgroundTab = Elements.Window:CreateTab({ Name = "Background", Flag = "BackgroundTab"  })
            Elements.Sections.SavingBackgroundSection = Elements.Tabs.BackgroundTab:CreateSection({ Name = "Save", Side = "Right", Flag = "SavingBackgroundSection"  })
                Elements.Sections.SavingBackgroundSection:CreateDividier()

                Elements.Dropdowns.BackgroundsListSave = Elements.Sections.SavingBackgroundSection:CreateDropdown({
                    Name = "Images List",
                    Flag = "BackgroundsListSaveDropdown",
                    Options = GetConfigs("Background"),
                    Callback = function(Option) 
                        SelectedBackground = Option
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateTextbox({
                    Name = "Image Name",
                    Flag = "BackgroundNameTextbox",
                    Callback = function(Text)
                        Text = Text:gsub(" ", "_")
                        BackgroundName = Text
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateTextbox({
                    Name = "Image Link",
                    Flag = "BackgroundImageLinkTextbox",
                    Callback = function(Text)
                        ImageLink = Text
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateDividier()

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Load",
                    Flag = "BackgroundLoadButton",
                    Callback = function()
                        if SelectedBackground == "" then 
                            Taskbar:CreateNotification({ Name = "Select an Image", Description = "Use 'Images List'", Group = "SelectAConfigNotify" })
                            return 
                        end

                        local ConfigToLoad = SelectedBackground
                        LoadConfig(SelectedBackground, "Background", false)
                        Taskbar:CreateNotification({ Name = "Loaded Image", Description = ConfigToLoad, Group = "LoadConfigNotify" })
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Save",
                    Flag = "BackgroundSaveButton",
                    DoubleTap = true,
                    Callback = function()
                        if BackgroundName == "" then 
                            Taskbar:CreateNotification({ Name = "Enter a Name", Description = "Use 'Image Name'", Group = "EnterANameNotify" })
                            return 
                        end

                        SaveConfig(BackgroundName, "Background")
                        Taskbar:CreateNotification({ Name = "Saved Image", Description = BackgroundName, Group = "SaveConfigNotify" })

                        Elements.Dropdowns.BackgroundsListSave:Refresh(GetConfigs("Background"))
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Delete",
                    Flag = "BackgroundDeleteButton",
                    DoubleTap = true,
                    Callback = function()
                        if SelectedBackground == "" then 
                            Taskbar:CreateNotification({ Name = "Select an Image", Description = "Use 'Images List'", Group = "SelectAConfigNotify" })
                        end

                        DeleteConfig(SelectedBackground, "Background")
                        Taskbar:CreateNotification({ Name = "Deleted Image", Description = SelectedBackground, Group = "DeleteAConfigNotify" })

                        Elements.Dropdowns.BackgroundsListSave:Refresh(GetConfigs("Background"))
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateDividier()

                Elements.Labels.ConfigAutoloadLabel = Elements.Sections.SavingBackgroundSection:CreateLabel({
                    Name = string.format(
                        "Autoload: %s", 
                        ((JSONDecode("TheWorstUIV2/Autoload/Autoload.json") or {}).Background) or "None"
                    ),
                    Flag = "BackgroundAutoloadLabel"
                })

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Add To Autoload",
                    Flag = "BackgroundAddAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedBackground, "Background", false)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ConfigAutoloadLabel:Set(string.format("Autoload: %s", SelectedBackground))
                        else
                            Elements.Labels.ConfigAutoloadLabel:Set(string.format("автозагрузка: %s", SelectedBackground))
                        end
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Remove Autoload",
                    Flag = "BackgroundRemoveAutoloadButton",
                    DoubleTap = true,
                    Callback = function()
                        MakeConfigAutoload(SelectedBackground, "Background", true)
                        if not getgenv().TWRuLangEn then
                            Elements.Labels.ConfigAutoloadLabel:Set("Autoload: None")
                        else
                            Elements.Labels.ConfigAutoloadLabel:Set("автозагрузка: нет")
                        end
                    end
                })

                Elements.Sections.SavingBackgroundSection:CreateDividier()

                Elements.Sections.SavingBackgroundSection:CreateButton({
                    Name = "Refresh List",
                    Flag = "BackgroundRefreshButton",
                    Callback = function()
                        Elements.Dropdowns.BackgroundsListSave:Refresh(GetConfigs("Background"))
                    end
                })
            
            Elements.Sections.EditBackgroundSection = Elements.Tabs.BackgroundTab:CreateSection({ Name = "Edit Background", Side = "Left", Flag = "EditBackgroundSection"  })
                Elements.Sections.EditBackgroundSection:CreateDividier()

                Elements.Sliders.BackgroundTransparencySlider = Elements.Sections.EditBackgroundSection:CreateSlider({
                    Name = "Transparency",
                    Min = 0, 
                    Max = 1,
                    Default = 0.1,
                    Increment = 0.01,
                    Flag = "BackgroundTransparencySliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetBackground({ Transparency = Value })
                    end,
                    InputEndedCallback = function(Value)
                        local Config = {Transparency = Value}
                        writefile("TheWorstUIV2/Backgrounds/Config.json", JSONEncode(Config))
                        Taskbar:CreateNotification({ Name = "Saved Transparency", Description = tostring(Value), Group = "SaveConfigNotify" })
                    end
                })

                Elements.Toggles.SnowflakesToggle = Elements.Sections.EditBackgroundSection:CreateToggle({
                    Name = "Snowflakes",
                    Default = false,
                    Flag = "SnowflakesToggleSettingsWindow",
                    Callback = function(Bool)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({
                            Enabled = Bool,
                            Speed = UI.Flags.SnowflakesSpeedSliderSettingsWindow.Value,
                            Amount = UI.Flags.SnowflakesAmountSliderSettingsWindow.Value,
                            Size = UI.Flags.SnowflakesSizeSliderSettingsWindow.Value,
                            Transparency = UI.Flags.SnowflakesTransparencySliderSettingsWindow.Value
                        })
                    end
                })

                Elements.Toggles.SnowflakesToggle:CreateSlider({
                    Name = "Speed",
                    Min = 0.1,
                    Max = 5,
                    Default = 1,
                    Increment = 0.1,
                    Flag = "SnowflakesSpeedSliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({Enabled = UI.Flags.SnowflakesToggleSettingsWindow.Value, Speed = Value, Amount = UI.Flags.SnowflakesAmountSliderSettingsWindow.Value, Size = UI.Flags.SnowflakesSizeSliderSettingsWindow.Value, Transparency = UI.Flags.SnowflakesTransparencySliderSettingsWindow.Value})
                    end
                })

                Elements.Toggles.SnowflakesToggle:CreateSlider({
                    Name = "Amount",
                    Min = 1,
                    Max = 150,
                    Default = 30,
                    Increment = 1,
                    Flag = "SnowflakesAmountSliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({Enabled = UI.Flags.SnowflakesToggleSettingsWindow.Value, Speed = UI.Flags.SnowflakesSpeedSliderSettingsWindow.Value, Amount = Value, Size = UI.Flags.SnowflakesSizeSliderSettingsWindow.Value, Transparency = UI.Flags.SnowflakesTransparencySliderSettingsWindow.Value})
                    end
                })

                Elements.Toggles.SnowflakesToggle:CreateSlider({
                    Name = "Size",
                    Min = 2,
                    Max = 10,
                    Default = 4,
                    Increment = 1,
                    Flag = "SnowflakesSizeSliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({Enabled = UI.Flags.SnowflakesToggleSettingsWindow.Value, Speed = UI.Flags.SnowflakesSpeedSliderSettingsWindow.Value, Amount = UI.Flags.SnowflakesAmountSliderSettingsWindow.Value, Size = Value, Transparency = UI.Flags.SnowflakesTransparencySliderSettingsWindow.Value})
                    end
                })

                Elements.Toggles.SnowflakesToggle:CreateSlider({
                    Name = "Transparency",
                    Min = 0,
                    Max = 1,
                    Default = 0.3,
                    Increment = 0.01,
                    Flag = "SnowflakesTransparencySliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({Enabled = UI.Flags.SnowflakesToggleSettingsWindow.Value, Speed = UI.Flags.SnowflakesSpeedSliderSettingsWindow.Value, Amount = UI.Flags.SnowflakesAmountSliderSettingsWindow.Value, Size = UI.Flags.SnowflakesSizeSliderSettingsWindow.Value, Transparency = Value})
                    end
                })

                Elements.Toggles.SnowflakesToggle:CreateSlider({
                    Name = "Wobble",
                    Min = 0,
                    Max = 20,
                    Default = 8,
                    Increment = 0.5,
                    Flag = "SnowflakesWobbleSliderSettingsWindow",
                    Callback = function(Value)
                        if not getgenv().SettingsWindowLoaded then return end
                        Taskbar:SetSnowflakes({Enabled = UI.Flags.SnowflakesToggleSettingsWindow.Value, Speed = UI.Flags.SnowflakesSpeedSliderSettingsWindow.Value, Amount = UI.Flags.SnowflakesAmountSliderSettingsWindow.Value, Size = UI.Flags.SnowflakesSizeSliderSettingsWindow.Value, Transparency = UI.Flags.SnowflakesTransparencySliderSettingsWindow.Value, Wobble = Value})
                    end
                })

                do
                    local Config = JSONDecode("TheWorstUIV2/Backgrounds/Config.json")
                    Elements.Sliders.BackgroundTransparencySlider:Set(Config and Config.Transparency or 0.1)
                end


    getgenv().SettingsWindowLoaded = true
    return Elements
end

function SettingsWindow:LoadAutoloadConfigs() CheckAllFiles()
    local UI = getgenv().UI
    local Taskbar = UI and UI.Taskbar
    if not Taskbar then
        error("[TheWorstUI V2]: Missing UI / Taskbar")
        return
    end

    local TableAutoload = JSONDecode("TheWorstUIV2/Autoload/Autoload.json") or {}

    task.spawn(function()
        TableAutoload.Configs = TableAutoload.Configs or {}; if TableAutoload.Configs[tostring(game.PlaceId)] ~= nil then 
            task.spawn(LoadConfig, TableAutoload.Configs[tostring(game.PlaceId)], "Config")
        end

        if TableAutoload["Theme"] ~= nil then task.spawn(LoadConfig, TableAutoload.Theme, "Theme") end
        if TableAutoload["Background"] ~= nil then task.spawn(LoadConfig, TableAutoload.Background, "Background") end
    end)

    local SaveFile = "TheWorstUIV2/SizesAndPositions/Windows.json"
    if not isfile(SaveFile) then writefile(SaveFile, "{}") end

    local Data = JSONDecode(SaveFile) or {}
    if typeof(Data) ~= "table" then Data = {} end

    local PlaceId = tostring(game.PlaceId)
    Data[PlaceId] = Data[PlaceId] or {}

    local DataToSave = Data

    local SaveFile = "TheWorstUIV2/SizesAndPositions/Windows.json"
    local Data = JSONDecode(SaveFile) or {}
    local PlaceId = tostring(game.PlaceId)

    for _, Window in UI.Windows do
        Window.Frame:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if not Window.CanSaveSize then return end
            if Window.Frame.AbsoluteSize.X < 10 or Window.Frame.AbsoluteSize.Y < 10 then return end
            DataToSave[PlaceId] = DataToSave[PlaceId] or {}
            DataToSave[PlaceId][Window.WindowName] = DataToSave[PlaceId][Window.WindowName] or {}
            DataToSave[PlaceId][Window.WindowName].Position = { X = Window.Frame.AbsolutePosition.X, Y = Window.Frame.AbsolutePosition.Y }
        end)

        Window.Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not Window.CanSaveSize then return end
            if Window.Frame.AbsoluteSize.X < 10 or Window.Frame.AbsoluteSize.Y < 10 then return end
            DataToSave[PlaceId] = DataToSave[PlaceId] or {}
            DataToSave[PlaceId][Window.WindowName] = DataToSave[PlaceId][Window.WindowName] or {}
            DataToSave[PlaceId][Window.WindowName].Size = { X = Window.Frame.AbsoluteSize.X, Y = Window.Frame.AbsoluteSize.Y }
        end)

        Window.Frame.InputEnded:Connect(function()
            writefile(SaveFile, JSONEncode(DataToSave))
        end)

        local Saved = Data[PlaceId][Window.WindowName]
        if Saved then
            if Saved.Position ~= nil then Window.OldPosition = UDim2.new(0, Saved.Position.X, 0, Saved.Position.Y) end
            if Saved.Size ~= nil then Window.OldSize = UDim2.new(0, Saved.Size.X, 0, Saved.Size.Y) end
        end
    end

    local PinnedSaveFile = "TheWorstUIV2/SizesAndPositions/PinnedWindows.json"
    if not isfile(PinnedSaveFile) then writefile(PinnedSaveFile, "{}") end

    local PinnedData = JSONDecode(PinnedSaveFile) or {}
    if typeof(PinnedData) ~= "table" then PinnedData = {} end
    PinnedData[PlaceId] = PinnedData[PlaceId] or {}

    if not UI.PinnedWindowsParent or not UI.UnpinnedWindowsParent then return end

    for _, Icon in UI.WindowIcons do
        local Data = PinnedData[PlaceId][Icon.Name]

        if Data == nil then
            PinnedData[PlaceId][Icon.Name] = { Pinned = (Icon.Parent == UI.PinnedWindowsParent) }
        else
            local PinnedParent = Data.Pinned and UI.PinnedWindowsParent or UI.UnpinnedWindowsParent
            if Icon.Parent ~= PinnedParent then
                Icon.Parent = PinnedParent

                local ButtonPin = Icon:WaitForChild("ContextMenu", 9e9):WaitForChild("ButtonPin", 9e9)
                ButtonPin:WaitForChild("NameText", 9e9).Text = Data.Pinned and "Unpin" or "Pin"
                ButtonPin:WaitForChild("PressIcon", 9e9).Image = Data.Pinned and "rbxassetid://10734922180" or "rbxassetid://10734922324"
            end
        end
    end

    writefile(PinnedSaveFile, JSONEncode(PinnedData))

    getgenv().SavePinnedState = function(WindowName, Pinned)
        PinnedData[PlaceId][WindowName] = PinnedData[PlaceId][WindowName] or {}
        PinnedData[PlaceId][WindowName].Pinned = Pinned
        writefile(PinnedSaveFile, JSONEncode(PinnedData))
    end
end

return SettingsWindow
