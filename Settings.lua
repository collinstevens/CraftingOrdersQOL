local addonName, addon = ...

EventUtil.ContinueOnAddOnLoaded(addonName, function()
    local category, layout = Settings.RegisterVerticalLayoutCategory("Crafting Orders QOL")

    -- Frame Width checkbox+slider
    do
        local cbSetting = Settings.RegisterAddOnSetting(category,
            "COQOL_FRAME_WIDTH_ENABLED", "frameWidthEnabled", CraftingOrdersQOLDB,
            Settings.VarType.Boolean, "Frame Width", addon.DEFAULTS.frameWidthEnabled)

        local sliderSetting = Settings.RegisterAddOnSetting(category,
            "COQOL_FRAME_WIDTH", "frameWidth", CraftingOrdersQOLDB,
            Settings.VarType.Number, "Frame Width", addon.DEFAULTS.frameWidth)

        cbSetting:SetValueChangedCallback(function()
            addon:ApplyCategoriesWidth()
        end)

        sliderSetting:SetValueChangedCallback(function()
            addon:ApplyCategoriesWidth()
        end)

        local options = Settings.CreateSliderOptions(addon.DEFAULT_FRAME_WIDTH, 1400, 10)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            return tostring(math.floor(value))
        end)

        local initializer = CreateSettingsCheckboxSliderInitializer(
            cbSetting, "Frame Width", "Enable or disable custom Crafting Orders frame width.",
            sliderSetting, options, "Frame Width", "Set the total width of the Crafting Orders frame. Default Blizzard width is 825.")
        layout:AddInitializer(initializer)
    end

    local autoFiltersSetting = Settings.RegisterAddOnSetting(category,
        "COQOL_AUTOMATIC_FILTERS", "automaticFilters", CraftingOrdersQOLDB,
        Settings.VarType.Boolean, "Automatic Filters", addon.DEFAULTS.automaticFilters)

    local autoFiltersInitializer = Settings.CreateCheckbox(category, autoFiltersSetting,
        "Automatically apply your preferred filters every time the Crafting Orders filter is reset. " ..
        "When enabled, the filters below are used as your defaults instead of Blizzard's defaults.")

    local function AutoFiltersModifiable()
        return autoFiltersSetting:GetValue()
    end

    local filterSettings = {
        { key = "uncollectedOnly", variable = "COQOL_FILTER_UNCOLLECTED", name = "Uncollected Only", tooltip = "Only show items you haven't collected." },
        { key = "usableOnly", variable = "COQOL_FILTER_USABLE", name = "Usable Only", tooltip = "Only show items your character can use." },
        { key = "currentExpansionOnly", variable = "COQOL_FILTER_CURRENT_EXPANSION", name = "Current Expansion Only", tooltip = "Only show items from the current expansion." },
        { key = "upgradesOnly", variable = "COQOL_FILTER_UPGRADES", name = "Upgrades Only", tooltip = "Only show items that are upgrades for your character." },
        { key = "poorQuality", variable = "COQOL_FILTER_POOR", name = "Poor", tooltip = "Include Poor (gray) quality items in results." },
        { key = "commonQuality", variable = "COQOL_FILTER_COMMON", name = "Common", tooltip = "Include Common (white) quality items in results." },
        { key = "uncommonQuality", variable = "COQOL_FILTER_UNCOMMON", name = "Uncommon", tooltip = "Include Uncommon (green) quality items in results." },
        { key = "rareQuality", variable = "COQOL_FILTER_RARE", name = "Rare", tooltip = "Include Rare (blue) quality items in results." },
        { key = "epicQuality", variable = "COQOL_FILTER_EPIC", name = "Epic", tooltip = "Include Epic (purple) quality items in results." },
        { key = "legendaryQuality", variable = "COQOL_FILTER_LEGENDARY", name = "Legendary", tooltip = "Include Legendary (orange) quality items in results." },
        { key = "artifactQuality", variable = "COQOL_FILTER_ARTIFACT", name = "Artifact", tooltip = "Include Artifact quality items in results." },
    }

    for _, def in ipairs(filterSettings) do
        local setting = Settings.RegisterAddOnSetting(category,
            def.variable, def.key, CraftingOrdersQOLDB.filters,
            Settings.VarType.Boolean, def.name, addon.DEFAULTS.filters[def.key])
        local initializer = Settings.CreateCheckbox(category, setting, def.tooltip)
        initializer:SetParentInitializer(autoFiltersInitializer, AutoFiltersModifiable)
    end

    do
        local setting = Settings.RegisterAddOnSetting(category,
            "COQOL_FILTER_MIN_LEVEL", "minLevel", CraftingOrdersQOLDB.filters,
            Settings.VarType.Number, "Minimum Level", addon.DEFAULTS.filters.minLevel)

        local options = Settings.CreateSliderOptions(0, 80, 1)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            if value == 0 then return "None" end
            return tostring(math.floor(value))
        end)

        local initializer = Settings.CreateSlider(category, setting, options,
            "Default minimum level filter. 0 means no minimum level filter.")
        initializer:SetParentInitializer(autoFiltersInitializer, AutoFiltersModifiable)
    end

    do
        local setting = Settings.RegisterAddOnSetting(category,
            "COQOL_FILTER_MAX_LEVEL", "maxLevel", CraftingOrdersQOLDB.filters,
            Settings.VarType.Number, "Maximum Level", addon.DEFAULTS.filters.maxLevel)

        local options = Settings.CreateSliderOptions(0, 80, 1)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            if value == 0 then return "None" end
            return tostring(math.floor(value))
        end)

        local initializer = Settings.CreateSlider(category, setting, options,
            "Default maximum level filter. 0 means no maximum level filter.")
        initializer:SetParentInitializer(autoFiltersInitializer, AutoFiltersModifiable)
    end

    Settings.RegisterAddOnCategory(category)

    SLASH_CRAFTINGORDERSQOL1 = "/coqol"
    SlashCmdList["CRAFTINGORDERSQOL"] = function()
        Settings.OpenToCategory(category:GetID())
    end
end)
