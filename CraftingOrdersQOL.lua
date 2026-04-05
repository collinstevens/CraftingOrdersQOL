local addonName, addon = ...

addon.DEFAULT_FRAME_WIDTH = 825
addon.DEFAULT_CATEGORIES_WIDTH = 160
addon.CATEGORIES_WIDTH = 220

local DEFAULTS = {
    frameWidthEnabled = true,
    frameWidth = 1100,
    automaticFilters = true,
    filters = {
        uncollectedOnly = false,
        usableOnly = true,
        currentExpansionOnly = true,
        upgradesOnly = false,
        poorQuality = false,
        commonQuality = false,
        uncommonQuality = true,
        rareQuality = true,
        epicQuality = true,
        legendaryQuality = true,
        artifactQuality = true,
        minLevel = 0,
        maxLevel = 0,
    },
}

addon.DEFAULTS = DEFAULTS

addon.FILTER_MAP = {
    { key = "uncollectedOnly", enum = Enum.AuctionHouseFilter.UncollectedOnly },
    { key = "usableOnly", enum = Enum.AuctionHouseFilter.UsableOnly },
    { key = "currentExpansionOnly", enum = Enum.AuctionHouseFilter.CurrentExpansionOnly },
    { key = "upgradesOnly", enum = Enum.AuctionHouseFilter.UpgradesOnly },
    { key = "poorQuality", enum = Enum.AuctionHouseFilter.PoorQuality },
    { key = "commonQuality", enum = Enum.AuctionHouseFilter.CommonQuality },
    { key = "uncommonQuality", enum = Enum.AuctionHouseFilter.UncommonQuality },
    { key = "rareQuality", enum = Enum.AuctionHouseFilter.RareQuality },
    { key = "epicQuality", enum = Enum.AuctionHouseFilter.EpicQuality },
    { key = "legendaryQuality", enum = Enum.AuctionHouseFilter.LegendaryQuality },
    { key = "artifactQuality", enum = Enum.AuctionHouseFilter.ArtifactQuality },
}

local function InitDB()
    if not CraftingOrdersQOLDB then
        CraftingOrdersQOLDB = {}
    end
    for k, v in pairs(DEFAULTS) do
        if type(v) == "table" then
            if CraftingOrdersQOLDB[k] == nil then
                CraftingOrdersQOLDB[k] = {}
            end
            for subk, subv in pairs(v) do
                if CraftingOrdersQOLDB[k][subk] == nil then
                    CraftingOrdersQOLDB[k][subk] = subv
                end
            end
        elseif CraftingOrdersQOLDB[k] == nil then
            CraftingOrdersQOLDB[k] = v
        end
    end
end

local function ApplyCustomFilters(filterDropdown)
    if not CraftingOrdersQOLDB.automaticFilters then return end
    local filters = CraftingOrdersQOLDB.filters
    if not filters then return end

    for _, entry in ipairs(addon.FILTER_MAP) do
        local value = filters[entry.key]
        if value ~= nil then
            filterDropdown.filters[entry.enum] = value
        end
    end

    filterDropdown.minLevel = filters.minLevel or 0
    filterDropdown.maxLevel = filters.maxLevel or 0
end

function addon:ApplyFrameWidth()
    local frame = ProfessionsCustomerOrdersFrame
    if not frame then return end

    local db = CraftingOrdersQOLDB
    local baseWidth = db.frameWidthEnabled and db.frameWidth or self.DEFAULT_FRAME_WIDTH

    -- When frame resizing is enabled, categories are widened too,
    -- so ensure the frame is wide enough to compensate
    if db.frameWidthEnabled then
        local extraCategories = self.CATEGORIES_WIDTH - self.DEFAULT_CATEGORIES_WIDTH
        baseWidth = math.max(baseWidth, self.DEFAULT_FRAME_WIDTH + extraCategories)
    end

    frame:SetWidth(baseWidth)

    -- Resize pages to match frame width (they have fixed sizes by default)
    frame.BrowseOrders:SetWidth(baseWidth)
    frame.MyOrdersPage:SetWidth(baseWidth)

    -- Resize form width (anchored at TOPLEFT x=5, so subtract margins)
    frame.Form:SetWidth(baseWidth - 10)

    if frame:IsShown() then
        self:RefreshItemLists()
        UpdateUIPanelPositions(frame)
    end
end

function addon:RefreshItemLists()
    local frame = ProfessionsCustomerOrdersFrame

    -- Refresh browse page table builder
    local browseOrders = frame.BrowseOrders
    if browseOrders and browseOrders.tableBuilder and browseOrders:IsShown() then
        browseOrders.tableBuilder:SetTableWidth(browseOrders.RecipeList.ScrollBox:GetWidth())
        browseOrders.tableBuilder:Arrange()
    end

    -- Refresh my orders table builder
    local myOrders = frame.MyOrdersPage
    if myOrders and myOrders.tableBuilder and myOrders:IsShown() then
        myOrders.tableBuilder:SetTableWidth(myOrders.OrderList.ScrollBox:GetWidth())
        myOrders.tableBuilder:Arrange()
    end
end

function addon:ApplyCategoriesWidth()
    local frame = ProfessionsCustomerOrdersFrame
    if not frame then return end

    local db = CraftingOrdersQOLDB
    local width = db.frameWidthEnabled and self.CATEGORIES_WIDTH or self.DEFAULT_CATEGORIES_WIDTH
    local categoryList = frame.BrowseOrders.CategoryList

    categoryList:SetWidth(width)

    -- Stretch the categories background
    if categoryList.Background then
        categoryList.Background:ClearAllPoints()
        categoryList.Background:SetPoint("TOPLEFT", 3, -3)
        categoryList.Background:SetPoint("BOTTOMRIGHT", -3, 3)
    end

    if db.frameWidthEnabled then
        local searchBar = frame.BrowseOrders.SearchBar
        local favButton = searchBar.FavoritesSearchButton

        -- Position search bar, leaving room for favorites button on the left
        local favWidth = favButton:GetWidth()
        searchBar:ClearAllPoints()
        searchBar:SetPoint("TOPRIGHT", frame.BrowseOrders, "TOPRIGHT", -12, -29)
        searchBar:SetPoint("TOPLEFT", frame.BrowseOrders, "TOPLEFT", width + 8 + favWidth + 4, -29)

        -- Center favorites button vertically on search bar
        favButton:ClearAllPoints()
        favButton:SetPoint("RIGHT", searchBar, "LEFT", -4, 0)

        -- Stretch search box from left of search bar to filter button
        searchBar.SearchBox:ClearAllPoints()
        searchBar.SearchBox:SetPoint("LEFT", searchBar, "LEFT", 4, 0)
        searchBar.SearchBox:SetPoint("RIGHT", searchBar.FilterDropdown, "LEFT", -9, 0)
        searchBar.SearchBox:SetHeight(22)
    end

    self:ApplyFrameWidth()
end

EventUtil.ContinueOnAddOnLoaded(addonName, function()
    InitDB()

    EventUtil.ContinueOnAddOnLoaded("Blizzard_ProfessionsCustomerOrders", function()
        -- Apply initial layout
        addon:ApplyCategoriesWidth()

        -- Hook category button Init to resize textures when categories are wider
        hooksecurefunc(ProfessionsCustomerOrdersCategoryButtonMixin, "Init", function(self, categoryInfo, categoryFilters, isRecraftCategory, isSpacer)
            if not CraftingOrdersQOLDB.frameWidthEnabled then return end
            if isSpacer then return end

            local extraWidth = addon.CATEGORIES_WIDTH - addon.DEFAULT_CATEGORIES_WIDTH
            if extraWidth <= 0 then return end

            if isRecraftCategory or (categoryInfo and categoryInfo.type == Enum.CraftingOrderCustomerCategoryType.Primary) then
                self.NormalTexture:SetWidth(136 + extraWidth)
                self.SelectedTexture:SetWidth(132 + extraWidth)
                self.HighlightTexture:SetWidth(132 + extraWidth)
            elseif categoryInfo and categoryInfo.type == Enum.CraftingOrderCustomerCategoryType.Secondary then
                self.NormalTexture:SetWidth(133 + extraWidth)
                self.SelectedTexture:SetWidth(122 + extraWidth)
                self.HighlightTexture:SetWidth(122 + extraWidth)
            elseif categoryInfo and categoryInfo.type == Enum.CraftingOrderCustomerCategoryType.Tertiary then
                self.SelectedTexture:SetWidth(116 + extraWidth)
                self.HighlightTexture:SetWidth(116 + extraWidth)
            end
        end)

        local frame = ProfessionsCustomerOrdersFrame
        local browseOrders = frame.BrowseOrders

        -- Hook specific instances (mixin methods are copied to frames at creation,
        -- so hooking the mixin table doesn't affect already-created frames)

        -- Apply custom default filters when SetDefaultFilters is called (during Init)
        hooksecurefunc(browseOrders, "SetDefaultFilters", function(self)
            ApplyCustomFilters(self.SearchBar.FilterDropdown)
        end)

        -- Apply custom default filters when the dropdown is reset
        hooksecurefunc(browseOrders.SearchBar.FilterDropdown, "Reset", function(self)
            ApplyCustomFilters(self)
        end)

        -- Re-set table width after SetupTable re-arranges columns (e.g. after a search)
        hooksecurefunc(browseOrders, "SetupTable", function(self)
            if not CraftingOrdersQOLDB.frameWidthEnabled then return end
            self.tableBuilder:SetTableWidth(self.RecipeList.ScrollBox:GetWidth())
            self.tableBuilder:Arrange()
        end)

        -- Refresh item lists when switching tabs
        hooksecurefunc(frame, "SelectMode", function()
            addon:RefreshItemLists()
        end)

        -- Apply layout on show
        ProfessionsCustomerOrdersFrame:HookScript("OnShow", function()
            addon:ApplyCategoriesWidth()
        end)
    end)
end)
