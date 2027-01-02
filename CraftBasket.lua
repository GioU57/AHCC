local _, ns = ...

if not CraftBasketDB then
    CraftBasketDB = {}
end
if not CraftBasketDB.list then
    CraftBasketDB.list = {}
end
if not CraftBasketDB.names then
    CraftBasketDB.names = {}
end
if not CraftBasketDB.savedLists then
    CraftBasketDB.savedLists = {}
end
if not CraftBasketDB.prices then
    CraftBasketDB.prices = {}
end
if not CraftBasketDB.scanTime then
    CraftBasketDB.scanTime = 0
end
if not CraftBasketDB.promptedChars then
    CraftBasketDB.promptedChars = {}
end
if not CraftBasketDB.uiTheme then
    CraftBasketDB.uiTheme = "modern"
end
if not CraftBasketDB.pendingBoP then
    CraftBasketDB.pendingBoP = {}
end
local isClassic = (CraftBasketDB.uiTheme == "classic")
if CraftBasketDB.profAhCut == nil then
    CraftBasketDB.profAhCut = true
end
if CraftBasketDB.profSkipOwned == nil then
    CraftBasketDB.profSkipOwned = false
end
if CraftBasketDB.profKnownOnly == nil then
    CraftBasketDB.profKnownOnly = false
end
if not CraftBasketDB.lastProfession then
    CraftBasketDB.lastProfession = "Alchemy"
end
if not CraftBasketDB.lastProfByChar then
    CraftBasketDB.lastProfByChar = {}
end
if not CraftBasketDB.knownRecipes then
    CraftBasketDB.knownRecipes = {}
end
if not CraftBasketDB.scannedRecipes then
    CraftBasketDB.scannedRecipes = {}
end
if not CraftBasketDB.vendorPrices then
    CraftBasketDB.vendorPrices = {}
end
if not CraftBasketDB.vendorPricesByID then
    CraftBasketDB.vendorPricesByID = {}
end
if CraftBasketDB.profExpandSubs == nil then
    CraftBasketDB.profExpandSubs = true
end
if not CraftBasketDB.profQueue then
    CraftBasketDB.profQueue = {}
end
ns.Prof = ns.Prof or {}
local refreshProfessions
local refreshList
local refreshSavedLists
local ShowTab
local function findItem (itemID)
    for index, item in ipairs (CraftBasketDB.list) do
        if item.itemID == itemID then
            return index
        end
    end
end
local function nameMatches (name, typed)
    name = name:lower()
    typed = typed:lower()
    for word in typed:gmatch("%S+") do
        local found = name:find(word, 1, true)
        if not found then
            return false
        end
    end
    return true
end
-- Temporary tests, delete when they pass
print("CraftBasket test 1, should be true:", nameMatches("Copper Ore", "ore cop"))
print("CraftBasket test 2, should be true:", nameMatches("Copper Ore", "COPPER"))
print("CraftBasket test 3, should be false:", nameMatches("Copper Ore", "copper bar"))
local function rememberName (itemID)
    local name = C_Item.GetItemNameByID(itemID)
    if name then
        CraftBasketDB.names[itemID] = name
    end
end
local function rememberPrice (itemID, count, buyout)
    if itemID and count > 0 and buyout > 0 then
        buyout = math.floor(buyout/count)
        if CraftBasketDB.prices[itemID] == nil or CraftBasketDB.prices[itemID] > buyout then
            CraftBasketDB.prices[itemID] = buyout
        end
    end
end
-- Temporary tests with a made-up item, delete when they pass
rememberPrice(-1, 3, 250)
print("CraftBasket price test 1, should be 83:", CraftBasketDB.prices[-1])
rememberPrice(-1, 10, 400)
print("CraftBasket price test 2, should be 40:", CraftBasketDB.prices[-1])
rememberPrice(-1, 1, 90)
print("CraftBasket price test 3, should be 40:", CraftBasketDB.prices[-1])
CraftBasketDB.prices[-1] = nil
-- The game only knows items by name if you've had them since logging in, so check the remembered names too
local function findItemID (text)
    local itemID = C_Item.GetItemInfoInstant(tonumber(text) or text)
    if itemID then
        return itemID
    end
    for knownID, name in pairs(CraftBasketDB.names) do
        if name:lower() == text:lower() then
            return knownID
        end
    end
end
local browseWatcher = CreateFrame("Frame")
browseWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
browseWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
browseWatcher:SetScript("OnEvent", function (self, event)
    local results = C_AuctionHouse.GetBrowseResults()
    for index, result in ipairs(results) do
        local itemID = result.itemKey.itemID 
        rememberName(itemID)
    end
end)
local function addItem (itemID, qty)
    local index = findItem(itemID)
    qty = qty or 1
    if index then
        CraftBasketDB.list[index].qty = CraftBasketDB.list[index].qty + qty;
    else
        table.insert(CraftBasketDB.list, {itemID = itemID, qty = qty})
    end
    rememberName(itemID)
    refreshList()
end
local function removeItem (itemID) 
    local index = findItem(itemID)
    if index then
        table.remove(CraftBasketDB.list, index)
    end
    refreshList()
end
local function setQty (itemID, qty)
    local index = findItem(itemID)
    if index then
        CraftBasketDB.list[index].qty = math.max(1,qty)
    end
    refreshList()
end
local function copyList (list)
    local copy = {}
    for index, item in ipairs(list) do
        table.insert(copy, {itemID = item.itemID, qty = item.qty})
    end
    return copy
end
local function saveList (name)
    CraftBasketDB.savedLists[name] = copyList(CraftBasketDB.list)
    refreshSavedLists()
end
local function loadList (name)
    local saved = CraftBasketDB.savedLists[name]
    if saved then
        CraftBasketDB.list = copyList(saved)
        refreshList()
    end
end
local function deleteList (name)
    CraftBasketDB.savedLists[name] = nil
    if CraftBasketDB.autoList == name then
        CraftBasketDB.autoList = nil
    end
    refreshSavedLists()
end


StaticPopupDialogs["CRAFTBASKET_RELOAD_THEME"] = {
    text = "Reload UI to switch CraftBasket to the %s theme?",
    button1 = "Reload Now",
    button2 = "Later",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function ()
        ReloadUI()
    end,
}

local function switchTheme (targetTheme)
    local nextTheme = targetTheme or (CraftBasketDB.uiTheme == "classic" and "modern" or "classic")
    if nextTheme ~= "classic" and nextTheme ~= "modern" then
        return
    end
    CraftBasketDB.uiTheme = nextTheme
    local label = nextTheme == "classic" and "Classic" or "Modern"
    print("CraftBasket: Theme set to " .. label .. ". Reload UI to apply.")
    StaticPopup_Show("CRAFTBASKET_RELOAD_THEME", label)
end

local function applyBackdrop (frame, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
    if not frame.SetBackdrop then
        return
    end
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    frame:SetBackdropColor(bgR, bgG, bgB, bgA or 1)
    frame:SetBackdropBorderColor(borderR or 0.176, borderG or 0.196, borderB or 0.251, borderA or 1)
end

local function createBox (parent, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
    if isClassic then
        return CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    end
    local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    applyBackdrop(box, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
    return box
end

local function createFlatButton (parent, width, height, text, style)
    if isClassic then
        local btn = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        btn:SetSize(width, height)
        btn:SetText(text or "")
        btn.SetStyle = function () end
        return btn
    end
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(width, height)
    btn.style = style or "default"
    btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    btn.label:SetPoint("CENTER")
    btn.label:SetText(text or "")

    local function updateColors ()
        if not btn:IsEnabled() then
            btn:SetBackdropColor(0.10, 0.11, 0.15, 0.8)
            btn:SetBackdropBorderColor(0.16, 0.18, 0.23, 0.8)
            btn.label:SetTextColor(0.45, 0.48, 0.55)
        elseif btn.style == "primary" then
            if btn:IsMouseOver() then
                btn:SetBackdropColor(0.95, 0.78, 0.36, 1)
            else
                btn:SetBackdropColor(0.898, 0.722, 0.294, 1)
            end
            btn:SetBackdropBorderColor(0.95, 0.82, 0.45, 1)
            btn.label:SetTextColor(0.08, 0.09, 0.12)
            btn.label:SetShadowOffset(0, 0)
        elseif btn.style == "active" then
            btn:SetBackdropColor(0.16, 0.34, 0.22, 1)
            btn:SetBackdropBorderColor(0.28, 0.62, 0.38, 1)
            btn.label:SetTextColor(0.75, 0.98, 0.82)
            btn.label:SetShadowOffset(1, -1)
        else
            if btn:IsMouseOver() then
                btn:SetBackdropColor(0.18, 0.21, 0.28, 1)
                btn:SetBackdropBorderColor(0.32, 0.36, 0.46, 1)
            else
                btn:SetBackdropColor(0.12, 0.14, 0.19, 1)
                btn:SetBackdropBorderColor(0.20, 0.23, 0.30, 1)
            end
            btn.label:SetTextColor(0.90, 0.92, 0.96)
            btn.label:SetShadowOffset(1, -1)
        end
    end

    applyBackdrop(btn, 0.12, 0.14, 0.19, 1)
    updateColors()
    btn:SetScript("OnEnter", updateColors)
    btn:SetScript("OnLeave", updateColors)
    hooksecurefunc(btn, "SetEnabled", updateColors)
    btn.SetStyle = function (self, newStyle)
        self.style = newStyle
        updateColors()
    end
    btn.SetText = function (self, t)
        self.label:SetText(t)
    end
    btn.GetText = function (self)
        return self.label:GetText()
    end
    return btn
end

local function createFlatInput (parent, height, placeholder)
    if isClassic then
        local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
        box:SetHeight(math.min(20, height or 20))
        box:SetAutoFocus(false)
        if placeholder then
            box.placeholder = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            box.placeholder:SetPoint("LEFT", box, "LEFT", 6, 0)
            box.placeholder:SetPoint("RIGHT", box, "RIGHT", -6, 0)
            box.placeholder:SetJustifyH("LEFT")
            box.placeholder:SetWordWrap(false)
            box.placeholder:SetText(placeholder)
            box:HookScript("OnTextChanged", function (self)
                self.placeholder:SetShown(self:GetText() == "")
            end)
        end
        return box
    end
    local box = CreateFrame("EditBox", nil, parent, "BackdropTemplate")
    box:SetHeight(height or 24)
    box:SetFontObject("ChatFontNormal")
    box:SetTextInsets(8, 8, 0, 0)
    box:SetAutoFocus(false)
    applyBackdrop(box, 0.055, 0.063, 0.086, 1, 0.176, 0.196, 0.251, 1)
    if placeholder then
        box.placeholder = box:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        box.placeholder:SetPoint("LEFT", box, "LEFT", 8, 0)
        box.placeholder:SetPoint("RIGHT", box, "RIGHT", -8, 0)
        box.placeholder:SetJustifyH("LEFT")
        box.placeholder:SetWordWrap(false)
        box.placeholder:SetText(placeholder)
        box:HookScript("OnTextChanged", function (self)
            self.placeholder:SetShown(self:GetText() == "")
        end)
    end
    box:HookScript("OnEditFocusGained", function (self)
        self:SetBackdropBorderColor(0.898, 0.722, 0.294, 1)
    end)
    box:HookScript("OnEditFocusLost", function (self)
        self:SetBackdropBorderColor(0.176, 0.196, 0.251, 1)
    end)
    return box
end

local mainFrame
local headerBar, closeButton, tabBar, listPanel, footerBar, listLabel

if isClassic then
    mainFrame = CreateFrame("Frame", "CraftBasketFrame", UIParent, "BasicFrameTemplateWithInset")
    listPanel = CreateFrame("Frame", nil, mainFrame)
    listPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
    listPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
    listLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    listLabel:SetPoint("LEFT", listPanel, "TOPLEFT", 5, -12)
    listLabel:SetText("Shopping List")
else
    mainFrame = CreateFrame("Frame", "CraftBasketFrame", UIParent, "BackdropTemplate")
    applyBackdrop(mainFrame, 0.078, 0.086, 0.114, 0.96, 0.176, 0.196, 0.251, 1)

    headerBar = CreateFrame("Frame", nil, mainFrame, "BackdropTemplate")
    headerBar:SetHeight(32)
    headerBar:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 1, -1)
    headerBar:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -1, -1)
    applyBackdrop(headerBar, 0.095, 0.106, 0.141, 1, 0.176, 0.196, 0.251, 1)

    closeButton = createFlatButton(headerBar, 22, 22, "X")
    closeButton:SetPoint("RIGHT", headerBar, "RIGHT", -6, 0)
    closeButton:SetScript("OnClick", function ()
        mainFrame:Hide()
    end)

    tabBar = CreateFrame("Frame", nil, mainFrame, "BackdropTemplate")
    tabBar:SetHeight(26)
    tabBar:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 1, -33)
    tabBar:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", -1, -33)
    applyBackdrop(tabBar, 0.065, 0.073, 0.098, 1, 0.176, 0.196, 0.251, 1)

    listPanel = CreateFrame("Frame", nil, mainFrame)
    listPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -64)
    listPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
end

local scanButton = createFlatButton(listPanel, isClassic and 70 or 64, 22, "Scan AH")
if isClassic then
    scanButton:SetPoint("RIGHT", listPanel, "TOPRIGHT", -28, -12)
else
    scanButton:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -62, -28)
end
local scanWatcher = CreateFrame("Frame")
local function finishScan ()
    local priced = 0
    for itemID, price in pairs(CraftBasketDB.prices) do
        priced = priced + 1
    end
    print("CraftBasket: Scan finished, items with a price:", priced)
    refreshList() -- Show the new prices
    if refreshProfessions then
        refreshProfessions(true)
    end
end
local groupSize = 1000
local function readGroup (first, total)
    local last = math.min(first + groupSize - 1, total - 1)
    for index = first, last do
        local name, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = C_AuctionHouse.GetReplicateItemInfo(index)
        rememberPrice(itemID, count, buyout)
        if itemID and name and name ~= "" then
            CraftBasketDB.names[itemID] = name
        end
    end
    if last == total - 1 then
        finishScan()
        return
    else
        C_Timer.After(0, function (self)
            readGroup(last + 1, total)
        end)
    end
end
scanWatcher:SetScript("OnEvent", function (self, event)
    scanWatcher:UnregisterEvent("REPLICATE_ITEM_LIST_UPDATE") -- The game sends this event more than once
    local total = C_AuctionHouse.GetNumReplicateItems()
    if total == 0 then
        print("CraftBasket: The scan came back empty, try again later")
        return
    end
    print("CraftBasket: Reading listings:", total)
    CraftBasketDB.prices = {} -- Start empty, so prices from an older scan don't stay
    CraftBasketDB.scanTime = GetServerTime()
    readGroup(0, total)
end)
local scanWait = 15 * 60 -- 15 minutes, in seconds
-- Auctionator is another addon. If the player has it, its prices come first
local auctionator = Auctionator and Auctionator.API and Auctionator.API.v1
-- auto is true when the Auction House opens. Then it stays quiet if there's no need to scan, or it's too early
local function startScan (auto)
    if auctionator then
        if auto then
            return
        end
        print("CraftBasket: No need to scan, Auctionator's scans already give you prices. For newer ones, click Check Prices")
        return
    end
    local wait = CraftBasketDB.scanTime + scanWait - GetServerTime()
    if wait > 0 then
        if auto then
            return
        end
        print("CraftBasket: Minutes until you can scan again:", math.ceil(wait / 60))
        return
    end
    print("CraftBasket: Scanning, this can take a minute")
    scanWatcher:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
    C_AuctionHouse.ReplicateItems()
end
scanButton:SetScript("OnClick", function (self)
    startScan(false)
end)

-- Check Prices asks about only the items on your list, so it has no 15 minute limit
local priceSort = {{sortOrder = Enum.AuctionHouseSortOrder.Price, reverseSort = false}} -- Cheapest first
local checkedPrices = {} -- What Check Prices found, stored by item ID
local priceCheck -- The check that's running right now, or nil
local checkButton = createFlatButton(listPanel, isClassic and 94 or 84, 22, "Check Prices")
checkButton:SetPoint("RIGHT", scanButton, "LEFT", -4, 0)
local checkWatcher = CreateFrame("Frame")
local function finishCheck ()
    checkWatcher:UnregisterAllEvents()
    local found = 0
    for itemID, price in pairs(priceCheck.prices) do
        checkedPrices[itemID] = price
        CraftBasketDB.prices[itemID] = price
        found = found + 1
    end
    if found > 0 then
        CraftBasketDB.checkTime = GetServerTime()
    end
    print("CraftBasket: Checked your list, items with a price:", found, "of", #priceCheck.keys)
    priceCheck = nil
    checkButton:SetEnabled(true)
    refreshList()
    if refreshProfessions then
        refreshProfessions(true)
    end
end
local function sendCheck ()
    local thisCheck = priceCheck
    local try = thisCheck.try + 1
    thisCheck.try = try
    thisCheck.answered = false
    C_AuctionHouse.SearchForItemKeys(thisCheck.keys, priceSort)
    C_Timer.After(10, function ()
        if priceCheck == thisCheck and thisCheck.try == try then
            finishCheck() -- No answer, so stop with what it has
        end
    end)
end
checkWatcher:SetScript("OnEvent", function (self, event)
    local found = 0
    for index, result in ipairs(C_AuctionHouse.GetBrowseResults()) do
        local itemID = result.itemKey.itemID
        local old = priceCheck.prices[itemID]
        if priceCheck.wanted[itemID] and result.minPrice > 0 and (not old or result.minPrice < old) then
            priceCheck.prices[itemID] = result.minPrice
        end
    end
    for itemID in pairs(priceCheck.prices) do
        found = found + 1
    end
    if found == #priceCheck.keys then
        finishCheck()
    elseif not priceCheck.answered then -- The first answers are often empty, so ask up to 4 times
        priceCheck.answered = true
        local thisCheck = priceCheck
        C_Timer.After(1, function ()
            if priceCheck ~= thisCheck then
                return
            elseif thisCheck.try < 4 then
                sendCheck()
            else
                finishCheck()
            end
        end)
    end
end)
checkButton:SetScript("OnClick", function (self)
    local keys, wanted = {}, {}
    for index, item in ipairs(CraftBasketDB.list) do
        if index <= 100 then -- The game takes 100 items at a time
            table.insert(keys, C_AuctionHouse.MakeItemKey(item.itemID))
            wanted[item.itemID] = true
        end
    end
    if #keys == 0 then
        print("CraftBasket: Your list is empty")
        return
    end
    priceCheck = {keys = keys, wanted = wanted, prices = {}, try = 0}
    checkButton:SetEnabled(false)
    checkWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
    checkWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
    sendCheck()
end)

local function checkSpecificItemIDs (itemIDs)
    if priceCheck then
        print("CraftBasket: A price check is already running.")
        return
    end
    local keys, wanted = {}, {}
    local totalUnique = 0
    for _, itemID in ipairs(itemIDs) do
        if itemID and not wanted[itemID] then
            totalUnique = totalUnique + 1
            wanted[itemID] = true
            if #keys < 100 then
                table.insert(keys, C_AuctionHouse.MakeItemKey(itemID))
            end
        end
    end
    if #keys == 0 then
        print("CraftBasket: No known item IDs to check for this recipe.")
        return
    end
    priceCheck = {keys = keys, wanted = wanted, prices = {}, try = 0}
    checkButton:SetEnabled(false)
    checkWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
    checkWatcher:RegisterEvent("AUCTION_HOUSE_BROWSE_RESULTS_ADDED")
    sendCheck()
    if totalUnique > 100 then
        print("CraftBasket: Checking first 100 of " .. totalUnique .. " missing item(s)...")
    else
        print("CraftBasket: Checking prices for " .. #keys .. " item(s)...")
    end
end

local importCSV = createFlatButton(listPanel, isClassic and 24 or 58, 22, isClassic and "v" or "Import")
importCSV:SetPoint("LEFT", scanButton, "RIGHT", 4, 0)

local sortButton = createFlatButton(listPanel, 52, 22, "Sort")
sortButton:SetPoint("RIGHT", checkButton, "LEFT", -4, 0)

local addViewedButton = createFlatButton(listPanel, isClassic and 118 or 82, 22, isClassic and "Add Viewed Item" or "Add Viewed")
if not isClassic then
    addViewedButton:SetPoint("RIGHT", sortButton, "LEFT", -4, 0)
end

local addItemButton = createFlatButton(listPanel, isClassic and 70 or 52, 22, isClassic and "Add Item" or "Add")
local textEntryBox = createFlatInput(listPanel, 22, isClassic and "Search item..." or "Search item, paste link, or enter ID...")
if isClassic then
    addItemButton:SetPoint("RIGHT", sortButton, "LEFT", -4, 0)
    textEntryBox:SetPoint("LEFT", listLabel, "RIGHT", 12, 0)
    textEntryBox:SetPoint("RIGHT", addItemButton, "LEFT", -8, 0)
else
    addItemButton:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", 0, 0)
    textEntryBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 0, 0)
    textEntryBox:SetPoint("RIGHT", addItemButton, "LEFT", -6, 0)
end

local dropdown = createBox(listPanel, 0.08, 0.09, 0.12, 0.98, 0.25, 0.28, 0.36, 1)
dropdown:SetPoint("TOPLEFT", textEntryBox, "BOTTOMLEFT", isClassic and -5 or 0, -2)
dropdown:SetHeight(120)
dropdown:SetFrameStrata("DIALOG")
dropdown:SetFixedFrameStrata(true) -- Keeps it in front when the main window changes layer
dropdown:Hide()

local function findMatches (typed)
    local matches = {}
    if typed == "" then
        return {}
    end
    for itemID, name in pairs(CraftBasketDB.names) do
        if nameMatches(name, typed) then
            table.insert(matches, {itemID = itemID, name = name})
        end
    end
    return matches
end
local matchRows = {}
local function createMatchRow (index)
    local row = CreateFrame("Button", nil, dropdown)
    row:SetHeight(22)
    row:SetPoint("TOPLEFT", dropdown, "TOPLEFT", 4, -5 - (index - 1) * 22)
    row:SetPoint("RIGHT", dropdown, "RIGHT", -4, 0)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(18, 18)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.icon:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row:SetScript("OnEnter", function (self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.itemID)
        GameTooltip:Show()
    end)
    local function hideTooltip (self)
        if GameTooltip:IsOwned(self) then -- Leave other tooltips alone
            GameTooltip:Hide()
        end
    end
    row:SetScript("OnLeave", hideTooltip)
    row:SetScript("OnHide", hideTooltip)
    row:SetScript("OnClick", function (self)
        addItem(row.itemID)
        textEntryBox:SetText("")
        textEntryBox:ClearFocus()
    end)

    matchRows[index] = row
    return row
end
local function showMatches ()
    local matches = findMatches(textEntryBox:GetText())
    dropdown:SetShown(#matches > 0)
    local count = math.min(#matches, 5)
    local widest = 0
    for index = 1, count do
        local row = matchRows[index] or createMatchRow(index)
        row.name:SetText(matches[index].name)
        row.itemID = matches[index].itemID
        row.icon:SetTexture(C_Item.GetItemIconByID(row.itemID))
        widest = math.max(widest, row.name:GetStringWidth())
        row:Show()
        if GameTooltip:IsOwned(row) then
            GameTooltip:SetItemByID(row.itemID) -- The row under the mouse has a new item now
        end
    end
    dropdown:SetWidth(widest + 46) -- 46 is the icon and the space around it
    for index = count + 1, #matchRows do
        matchRows[index]:Hide()
    end
end
textEntryBox:HookScript("OnTextChanged", function (self)
    showMatches()
end)
-- Adds the item in the search box. Gives back its ID, or nil if the game doesn't know it
local function addTyped ()
    local text = textEntryBox:GetText()
    local itemID = findItemID(text)
    if itemID then
        addItem(itemID)
        textEntryBox:SetText("")
    end
    return itemID
end
-- Searches on the Auction House's own page
local function searchAH (text)
    local searchBar = AuctionHouseFrame and AuctionHouseFrame.SearchBar
    if text ~= "" and searchBar then
        searchBar:SetSearchText(text)
        searchBar:StartSearch()
    end
end
textEntryBox:SetScript("OnEnterPressed", function (self)
    local text = self:GetText()
    local itemID = text ~= "" and addTyped()
    if itemID then
        text = C_Item.GetItemNameByID(itemID) or text -- So an ID or a link searches by name
    elseif text ~= "" then
        print("CraftBasket: Only searched, no exact match to add for:", text)
    end
    searchAH(text)
    self:ClearFocus()
end)

addItemButton:SetScript("OnClick", function (self)
    if not addTyped() then
        print("CraftBasket: Item was not found")
    end
end)
hooksecurefunc(ChatFrameUtil, "InsertLink", function (link)
        if textEntryBox:HasFocus() then
            textEntryBox:SetText(link)
            searchAH(link:match("%[(.-)%]") or "") -- The name is between the [ ] in a link
        end
end)

textEntryBox:SetScript("OnReceiveDrag", function (self)
    local kind, itemID = GetCursorInfo()
    if kind == "item" then
        addItem(itemID)
        ClearCursor()
    end
end)

local listBox = createBox(listPanel, 0.063, 0.075, 0.102, 1, 0.176, 0.196, 0.251, 1)
if isClassic then
    listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
    listBox:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -4, 30)
else
    listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 0, -56)
    listBox:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", 0, 44)
    footerBar = CreateFrame("Frame", nil, listPanel, "BackdropTemplate")
    footerBar:SetHeight(40)
    footerBar:SetPoint("BOTTOMLEFT", listPanel, "BOTTOMLEFT", 0, 0)
    footerBar:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", 0, 0)
    applyBackdrop(footerBar, 0.095, 0.106, 0.141, 1, 0.176, 0.196, 0.251, 1)
end

local importScrollFrame = CreateFrame("ScrollFrame", nil, listBox, "UIPanelScrollFrameTemplate")
importScrollFrame:SetPoint("TOPLEFT", listBox, "TOPLEFT", isClassic and 3 or 4, isClassic and -6 or -4)
importScrollFrame:SetPoint("BOTTOMRIGHT", listBox, "BOTTOMRIGHT", isClassic and -31 or -26, isClassic and 6 or 4)

local rowWidth = isClassic and 530 or 465
local rowHeight = isClassic and 24 or 28
local listContent = CreateFrame("Frame", nil, importScrollFrame)
listContent:SetSize(rowWidth, 1)
importScrollFrame:SetScrollChild(listContent)
local function getPrice (itemID)
    if checkedPrices[itemID] then
        return checkedPrices[itemID]
    end
    local price = auctionator and auctionator.GetAuctionPriceByItemID("CraftBasket", itemID)
    return price or CraftBasketDB.prices[itemID]
end
local rows = {}
local function createRow (index) 
    local row = CreateFrame("Frame", nil, listContent, isClassic and nil or "BackdropTemplate")
    row:SetSize(rowWidth, rowHeight)
    row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(index - 1) * rowHeight)
    if not isClassic then
        row.baseBg = (index % 2 == 0) and {0.095, 0.110, 0.150, 0.9} or {0.078, 0.090, 0.125, 0.9}
        applyBackdrop(row, row.baseBg[1], row.baseBg[2], row.baseBg[3], row.baseBg[4], 0, 0, 0, 0)

        row.iconFrame = CreateFrame("Frame", nil, row, "BackdropTemplate")
        row.iconFrame:SetSize(22, 22)
        row.iconFrame:SetPoint("LEFT", row, "LEFT", 6, 0)
        applyBackdrop(row.iconFrame, 0.05, 0.05, 0.07, 1, 0.28, 0.31, 0.40, 1)

        row.icon = row.iconFrame:CreateTexture(nil, "ARTWORK")
        row.icon:SetPoint("TOPLEFT", row.iconFrame, "TOPLEFT", 1, -1)
        row.icon:SetPoint("BOTTOMRIGHT", row.iconFrame, "BOTTOMRIGHT", -1, 1)
        row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        row.name:SetPoint("LEFT", row.iconFrame, "RIGHT", 7, 0)
    else
        row.icon = row:CreateTexture(nil, "ARTWORK")
        row.icon:SetSize(20, 20)
        row.icon:SetPoint("LEFT", row, "LEFT", 5, 0)
        row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    end
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row.remove = createFlatButton(row, isClassic and 20 or 18, isClassic and 20 or 18, isClassic and "X" or "x")
    row.remove:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.remove:SetScript("OnClick", function (self)
        removeItem(row.itemID)
    end)

    row.cost = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormal" or "GameFontHighlightSmall")
    row.cost:SetPoint("RIGHT", row.remove, "LEFT", -6, 0)
    row.cost:SetJustifyH("RIGHT")

    row.up = createFlatButton(row, isClassic and 20 or 18, isClassic and 20 or 18, isClassic and ">" or "+")
    row.up:SetPoint("RIGHT", row, "RIGHT", isClassic and -150 or -125, 0)
    row.up:SetScript("OnClick", function (self)
        setQty(row.itemID, row.qty:GetNumber() + 1)
    end)

    row.qty = createFlatInput(row, isClassic and 20 or 18)
    row.qty:SetSize(isClassic and 36 or 32, isClassic and 20 or 18)
    row.qty:SetPoint("RIGHT", row.up, "LEFT", isClassic and -4 or -2, 0)
    if not isClassic then
        row.qty:SetJustifyH("CENTER")
        row.qty:SetTextInsets(2, 2, 0, 0)
    end
    row.qty:SetNumeric(true)
    row.qty:SetScript("OnTextChanged", function (self, userInput)
        if userInput and self:GetNumber() > 0 then -- Only when you type, not when the addon fills it in
            setQty(row.itemID, self:GetNumber())
        end
    end)
    -- The game keeps the cursor in a text box when you click somewhere else, so watch for that click
    row.qty:SetScript("OnEditFocusGained", function (self)
        self:RegisterEvent("GLOBAL_MOUSE_DOWN")
    end)
    row.qty:SetScript("OnEvent", function (self, event)
        if not self:IsMouseOver() then
            self:ClearFocus()
        end
    end)
    row.qty:SetScript("OnEditFocusLost", function (self)
        self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
        self:SetText("") -- refreshList fills the amount back in, also if you left the box empty
        refreshList()
    end)
    row.qty:SetScript("OnEscapePressed", function (self)
        self:ClearFocus()
    end)
    local function saveAndNext (self)
        local nextRow = rows[index + 1]
        if nextRow and nextRow:IsShown() then
            nextRow.qty:SetFocus()
        else
            self:ClearFocus()
        end
    end
    row.qty:SetScript("OnEnterPressed", saveAndNext)
    row.qty:SetScript("OnTabPressed", saveAndNext)

    row.down = createFlatButton(row, isClassic and 20 or 18, isClassic and 20 or 18, isClassic and "<" or "-")
    row.down:SetPoint("RIGHT", row.qty, "LEFT", isClassic and -8 or -2, 0)
    row.down:SetScript("OnClick", function (self)
        setQty(row.itemID, row.qty:GetNumber() - 1)
    end)

    row.name:SetPoint("RIGHT", row.down, "LEFT", -6, 0)

    row:EnableMouse(true)
    local function updateRemove ()
        if row:IsMouseOver() then
            if not isClassic then
                row:SetBackdropColor(0.14, 0.17, 0.23, 1)
            end
            row.remove:Show()
        else
            if not isClassic then
                row:SetBackdropColor(row.baseBg[1], row.baseBg[2], row.baseBg[3], row.baseBg[4])
            end
            row.remove:Hide()
        end
    end

    local function showRowTooltip (self)
        if self.itemID then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetItemByID(self.itemID)
            local vp = ns.Prof and ns.Prof.getVendorPrice and ns.Prof.getVendorPrice(C_Item.GetItemNameByID(self.itemID) or CraftBasketDB.names[self.itemID], self.itemID)
            if vp then
                GameTooltip:AddLine(" ")
                GameTooltip:AddDoubleLine("Vendor Price (ea):", C_CurrencyInfo.GetCoinTextureString(vp), 0.38, 0.65, 0.98, 1, 1, 1)
                local ahUnit = getPrice(self.itemID)
                if ahUnit and ahUnit > vp then
                    GameTooltip:AddLine("Cheaper from a vendor than on the AH!", 1, 0.4, 0.4)
                end
            end
            GameTooltip:Show()
        end
    end
    local function hideRowTooltip (self)
        if GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end

    row:SetScript("OnEnter", function (self)
        updateRemove()
        showRowTooltip(self)
    end)
    row:SetScript("OnLeave", function (self)
        updateRemove()
        hideRowTooltip(self)
    end)
    row:SetScript("OnHide", hideRowTooltip)
    updateRemove()
    row.qty:HookScript("OnLeave", updateRemove)
    row.down:HookScript("OnLeave", updateRemove)
    row.up:HookScript("OnLeave", updateRemove)
    row.remove:HookScript("OnLeave", updateRemove)
    
    rows[index] = row
    return row
end
local totalLabel
local ageLabel
if isClassic then
    totalLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    totalLabel:SetPoint("RIGHT", listPanel, "BOTTOMRIGHT", -160, 15)
    ageLabel = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ageLabel:SetPoint("RIGHT", mainFrame, "TOPRIGHT", -30, -11)
else
    totalLabel = footerBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    totalLabel:SetPoint("LEFT", footerBar, "LEFT", 10, 0)
    ageLabel = headerBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ageLabel:SetPoint("RIGHT", closeButton, "LEFT", -10, 0)
end
local function showAge ()
    local newest = math.max(CraftBasketDB.scanTime, CraftBasketDB.checkTime or 0)
    local minutes = math.floor((GetServerTime() - newest) / 60)
    if auctionator then
        ageLabel:SetText("Prices from Auctionator")
    elseif newest == 0 then
        ageLabel:SetText("No prices yet")
    elseif minutes < 60 then
        ageLabel:SetText("Prices from " .. minutes .. " min ago")
    elseif minutes < 24 * 60 then
        ageLabel:SetText("Prices from " .. math.floor(minutes / 60) .. " h ago")
    else
        ageLabel:SetText("Prices from " .. math.floor(minutes / 60 / 24) .. " d ago")
    end
end
local function itemCost (item)
    local price = getPrice(item.itemID)
    if price then
        return price * item.qty
    end
end
local function listTotal ()
    local total, missing = 0, 0
    for index, item in ipairs(CraftBasketDB.list) do
        local cost = itemCost(item)
        if cost then
            total = total + cost
        else
            missing = missing + 1
        end
    end
    return total, missing
end
function refreshList () 
    for index, item in ipairs(CraftBasketDB.list) do
        rememberName(item.itemID) -- The name may not have been loaded yet when it was added
        local row = rows[index] or createRow(index)
        row.name:SetText(C_Item.GetItemNameByID(item.itemID) or CraftBasketDB.names[item.itemID] or item.itemID)
        if not isClassic then
            local quality = C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(item.itemID)
            if quality and C_Item.GetItemQualityColor then
                local r, g, b = C_Item.GetItemQualityColor(quality)
                row.name:SetTextColor(r, g, b)
                row.iconFrame:SetBackdropBorderColor(r, g, b, 0.85)
            else
                row.name:SetTextColor(0.90, 0.92, 0.96)
                row.iconFrame:SetBackdropBorderColor(0.28, 0.31, 0.40, 1)
            end
        end
        row.icon:SetTexture(C_Item.GetItemIconByID(item.itemID))
        if row.qty:GetNumber() ~= item.qty then -- Leave it alone while you type, or the cursor jumps
            row.qty:SetText(item.qty)
        end
        row.itemID = item.itemID
        if GameTooltip:IsOwned(row) then
            GameTooltip:SetItemByID(row.itemID)
        end
        local itemName = C_Item.GetItemNameByID(item.itemID) or CraftBasketDB.names[item.itemID]
        local vp = ns.Prof and ns.Prof.getVendorPrice and ns.Prof.getVendorPrice(itemName, item.itemID)
        local cost = itemCost(item)
        if cost then
            local prefix = ""
            if vp then
                local ahUnit = cost / math.max(1, item.qty)
                prefix = (ahUnit > vp) and "|cffff5555[V!]|r " or "|cff60a5fa[V]|r "
            end
            row.cost:SetText(prefix .. C_CurrencyInfo.GetCoinTextureString(cost))
        elseif vp then
            row.cost:SetText("|cff60a5fa[V]|r no AH")
        else
            row.cost:SetText("no price")
        end
        row:Show()
    end
    local first = #CraftBasketDB.list + 1
    local last = #rows
    for index = first, last do 
        rows[index]:Hide()
    end
    listContent:SetHeight(math.max(1, #CraftBasketDB.list * rowHeight))

    local total, missing = listTotal()
    local text = "Total: " .. C_CurrencyInfo.GetCoinTextureString(total)
    if missing > 0 then
        text = text .. " Missing: " .. missing
    end
    totalLabel:SetText(text)
    showAge()
end
refreshList()

-- Sorts by the cost shown on each row. Items without a price always go last
local function sortList (highFirst)
    table.sort(CraftBasketDB.list, function (a, b)
        local costA, costB = itemCost(a), itemCost(b)
        if costA == costB then
            return a.itemID < b.itemID -- Same cost, so keep them in a fixed order
        elseif not costA or not costB then
            return costA ~= nil
        elseif highFirst then
            return costA > costB
        else
            return costA < costB
        end
    end)
    refreshList()
end
local sortHighFirst = false -- The first click puts the lowest cost at the top
sortButton:SetScript("OnClick", function (self)
    sortList(sortHighFirst)
    sortHighFirst = not sortHighFirst -- The next click sorts the other way
end)
if auctionator then
    auctionator.RegisterForDBUpdate("CraftBasket", function ()
        checkedPrices = {} -- Auctionator has new prices, so use those
        refreshList()
        if refreshProfessions then
            refreshProfessions(true)
        end
    end)
end

local importPanel = createBox(listPanel, 0.055, 0.063, 0.086, 1, 0.176, 0.196, 0.251, 1)
if isClassic then
    importPanel:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
    importPanel:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -4, -30)
    importPanel:SetHeight(120)
    listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -180)
    importCSV:SetText("^")
else
    importPanel:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 0, -56)
    importPanel:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", 0, -56)
    importPanel:SetHeight(110)
    importPanel:Hide()
end

local importButton = createFlatButton(importPanel, 70, 22, "Import", "primary")
importButton:SetPoint("TOPRIGHT", importPanel, "BOTTOMRIGHT", 0, -4)

local scrollWheel1 = CreateFrame("ScrollFrame", nil, importPanel, "UIPanelScrollFrameTemplate")
scrollWheel1:SetPoint("BOTTOMRIGHT", importPanel, "BOTTOMRIGHT", -31, 6)
scrollWheel1:SetPoint("TOPLEFT", importPanel, "TOPLEFT", 3, -6)

local pasteBox = CreateFrame("EditBox", nil, scrollWheel1)
pasteBox:SetFontObject("ChatFontNormal")
pasteBox:SetAutoFocus(false)
pasteBox:SetWidth(430)
pasteBox:SetScript("OnEscapePressed", function (self)
    pasteBox:ClearFocus()
end)
pasteBox:SetMultiLine(true)
scrollWheel1:SetScrollChild(pasteBox)
local pasteHint = scrollWheel1:CreateFontString(nil, "OVERLAY", "GameFontDisable")
pasteHint:SetPoint("TOPLEFT", scrollWheel1, "TOPLEFT", 4, -2)
pasteHint:SetJustifyH("LEFT")
pasteHint:SetText(isClassic and "Paste Auctionator export or item list here\n\nClick the ^ button at the top right to hide this panel" or "Paste Auctionator export or item list here\n\nClick Hide above to close this panel")
pasteBox:SetScript("OnTextChanged", function (self)
    pasteHint:SetShown(self:GetText() == "") -- Only show the hint while the box is empty
end)
scrollWheel1:EnableMouse(true)
scrollWheel1:SetScript("OnMouseDown", function (self)
    pasteBox:SetFocus()
end)
importCSV:SetScript("OnClick", function (self)
    if importPanel:IsShown() then
        importPanel:Hide()
        if isClassic then
            listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
            importCSV:SetText("v")
        else
            listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 0, -56)
            importCSV:SetText("Import")
            importCSV:SetStyle("default")
        end
    else
        importPanel:Show()
        if isClassic then
            listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -180)
            importCSV:SetText("^")
        else
            listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 0, -198)
            importCSV:SetText("Hide")
            importCSV:SetStyle("active")
        end
    end
end)

local function findBestItemID (text)
    local exact = findItemID(text)
    if exact then
        return exact
    end
    local bestID, bestLen
    for knownID, knownName in pairs(CraftBasketDB.names) do
        if nameMatches(knownName, text) then
            if not bestLen or #knownName < bestLen then
                bestID = knownID
                bestLen = #knownName
            end
        end
    end
    return bestID
end

-- Reads one line of Auctionator's shopping list export: list name^item^item
-- An item is just a name, or 14 parts with ; between them. The name is part 1 and the amount is part 14
local function readNamedList (line)
    local parts = {strsplit("^", line)}
    local listName = strtrim(parts[1])
    local items, places, missing = {}, {}, {}
    for index = 2, #parts do
        local fields = {strsplit(";", parts[index])}
        local name = strtrim(fields[1]):gsub('^"(.*)"$', "%1") -- Quotes mean an exact search
        local qty = math.max(1, tonumber(fields[14]) or 1)
        local itemID = name ~= "" and findBestItemID(name)
        if itemID and places[itemID] then -- It's in the list twice, so add the amounts together
            items[places[itemID]].qty = items[places[itemID]].qty + qty
        elseif itemID then
            table.insert(items, {itemID = itemID, qty = qty})
            places[itemID] = #items
        elseif name ~= "" then
            table.insert(missing, name)
        end
    end
    return listName, items, missing
end
local function saveImported (lists)
    for name, items in pairs(lists) do
        CraftBasketDB.savedLists[name] = items
        print("CraftBasket: Imported to Saved Lists:", name, "- items:", #items)
    end
    refreshSavedLists()
    if next(lists) then
        ShowTab(3) -- Go to Saved Lists, so you can see it and click Load
    end
end
StaticPopupDialogs["CRAFTBASKET_IMPORT_LISTS"] = {
    text = "You already have these saved lists:\n\n%s\n\nReplace them with the imported ones?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function (self, data)
        saveImported(data)
    end
}
local function importNamedLists (lines)
    local newLists, usedLists, usedNames = {}, {}, {}
    for index, line in ipairs(lines) do
        local name, items, missing = readNamedList(line)
        if #missing > 0 then
            print("CraftBasket: Not found for", name .. ":", table.concat(missing, ", ") .. ". Search for them on the Auction House, then import again")
        end
        if name == "" then
            print("CraftBasket: Left out a list with no name")
        elseif #items == 0 then
            print("CraftBasket: Nothing to import for", name)
        elseif CraftBasketDB.savedLists[name] then
            if not usedLists[name] then
                table.insert(usedNames, name)
            end
            usedLists[name] = items
        else
            newLists[name] = items
        end
    end
    saveImported(newLists)
    if #usedNames > 0 then
        StaticPopup_Show("CRAFTBASKET_IMPORT_LISTS", table.concat(usedNames, ", "), nil, usedLists)
    end
end

local function splitCSVLine (line)
    local cols = {}
    local i = 1
    local len = #line
    while i <= len do
        if line:sub(i, i) == '"' then
            local close = line:find('"', i + 1, true)
            if close then
                table.insert(cols, line:sub(i + 1, close - 1))
                i = close + 1
                if line:sub(i, i) == "," then
                    i = i + 1
                end
            else
                table.insert(cols, line:sub(i + 1))
                break
            end
        else
            local comma = line:find(",", i, true)
            if comma then
                table.insert(cols, line:sub(i, comma - 1))
                i = comma + 1
            else
                table.insert(cols, line:sub(i))
                break
            end
        end
    end
    return cols
end

importButton:SetScript("OnClick", function (self)
    local text = pasteBox:GetText()
    local namedLists = {}
    local csvNameCol = nil
    for line in text:gmatch("[^\r\n]+") do
        if line:find("^", 1, true) then -- Only named lists have a ^ in them
            table.insert(namedLists, line)
        elseif line:find(",", 1, true) and line:find('"Name"', 1, true) then
            local cols = splitCSVLine(line)
            for idx, col in ipairs(cols) do
                if col == "Name" then
                    csvNameCol = idx
                    break
                end
            end
        else
            local name
            if csvNameCol and line:find(",", 1, true) then
                local cols = splitCSVLine(line)
                name = cols[csvNameCol] or ""
            else
                -- Handles Auctionator CSV rows without header (e.g. 8075,"Mighty Rage Potion",51,"",552) or plain/quoted names
                name = line:match('^[^,]*,"(.-)"') or line:match('^%s*(.-)%s*$'):gsub('^"(.-)"$', "%1")
            end
            name = strtrim(name)
            local itemID = name ~= "" and findBestItemID(name)
            local qty = 1
            if not itemID and name ~= "" then
                local amount, rest = name:match("^(%d+)%s*x?%s+(.+)$") -- 10 Linen Cloth, or 10x Linen Cloth
                if amount then
                    qty = math.max(1, tonumber(amount))
                    name = strtrim(rest)
                    itemID = findBestItemID(name)
                end
            end
            if itemID then
                addItem(itemID, qty)
            elseif name ~= "" then
                print("CraftBasket: Item was not found:", name)
            end
        end
    end
    importNamedLists(namedLists)
end)

local professionPanel = CreateFrame("Frame", nil, mainFrame)
professionPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, isClassic and -30 or -64)
professionPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
professionPanel:Hide()

local PROFESSION_ORDER = {
    "Alchemy",
    "Blacksmithing",
    "Cooking",
    "Enchanting",
    "Engineering",
    "First Aid",
    "Fishing",
    "Leatherworking",
    "Tailoring",
}

local function formatCompactCopper (copper, signed)
    if copper == nil then
        return "|cff7c8294?|r"
    end
    local neg = copper < 0
    local absVal = math.floor(math.abs(copper) + 0.5)
    local g = math.floor(absVal / 10000)
    local s = math.floor((absVal % 10000) / 100)
    local c = absVal % 100
    local out
    if g > 0 then
        out = g .. "|cffffd100g|r " .. s .. "|cffc7c7cfs|r"
    elseif s > 0 then
        out = s .. "|cffc7c7cfs|r " .. c .. "|cffeda55fc|r"
    else
        out = c .. "|cffeda55fc|r"
    end
    if signed then
        if neg then
            return "|cffff5555-" .. out .. "|r"
        elseif absVal > 0 then
            return "|cff4ade80+" .. out .. "|r"
        end
    end
    return out
end

local profSortMode = "profit" -- "profit", "cost", "name"
local profProfitOnly = false
local profCraftQty = 1

local profDropBtn = createFlatButton(professionPanel, 120, 22, CraftBasketDB.lastProfession or "Alchemy")
profDropBtn:SetPoint("TOPLEFT", professionPanel, "TOPLEFT", isClassic and 4 or 0, 0)
local profDropArrow = profDropBtn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
profDropArrow:SetPoint("RIGHT", profDropBtn, "RIGHT", -6, 0)
profDropArrow:SetText("v")

local profCutBtn = createFlatButton(professionPanel, 64, 22, CraftBasketDB.profAhCut and "Cut: 5%" or "Cut: Off")
profCutBtn:SetPoint("TOPRIGHT", professionPanel, "TOPRIGHT", isClassic and -4 or 0, 0)
profCutBtn:SetStyle(CraftBasketDB.profAhCut and "active" or "default")

local profSortBtn = createFlatButton(professionPanel, 74, 22, "Sort: Profit")
profSortBtn:SetPoint("RIGHT", profCutBtn, "LEFT", -4, 0)

local profSearchBox = createFlatInput(professionPanel, 22, "Filter recipes...")
profSearchBox:SetPoint("LEFT", profDropBtn, "RIGHT", 4, 0)
profSearchBox:SetPoint("RIGHT", profSortBtn, "LEFT", -4, 0)

local profHeader = CreateFrame("Frame", nil, professionPanel)
profHeader:SetHeight(18)
profHeader:SetPoint("TOPLEFT", professionPanel, "TOPLEFT", isClassic and 4 or 0, -49)
profHeader:SetPoint("TOPRIGHT", professionPanel, "TOPRIGHT", isClassic and -31 or -26, -49)

local phRecipe = profHeader:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
phRecipe:SetPoint("LEFT", profHeader, "LEFT", 28, 0)
phRecipe:SetText("Recipe")

local phProfit = profHeader:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
phProfit:SetPoint("RIGHT", profHeader, "RIGHT", -102, 0)
phProfit:SetWidth(60)
phProfit:SetJustifyH("RIGHT")
phProfit:SetText("Profit")

local phSell = profHeader:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
phSell:SetPoint("RIGHT", phProfit, "LEFT", -4, 0)
phSell:SetWidth(54)
phSell:SetJustifyH("RIGHT")
phSell:SetText("Sell")

local phCost = profHeader:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
phCost:SetPoint("RIGHT", phSell, "LEFT", -4, 0)
phCost:SetWidth(54)
phCost:SetJustifyH("RIGHT")
phCost:SetText("Cost")

ns.Prof.queueBar = CreateFrame("Frame", nil, professionPanel)
ns.Prof.queueBar:SetHeight(20)
ns.Prof.queueBar:SetPoint("TOPLEFT", professionPanel, "TOPLEFT", isClassic and 4 or 0, -48)
ns.Prof.queueBar:SetPoint("TOPRIGHT", professionPanel, "TOPRIGHT", isClassic and -4 or 0, -48)
ns.Prof.queueBar:Hide()

ns.Prof.queueTitle = ns.Prof.queueBar:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
ns.Prof.queueTitle:SetPoint("LEFT", ns.Prof.queueBar, "LEFT", 4, 0)
ns.Prof.queueTitle:SetText("Craft Queue")

ns.Prof.queueLoadBtn = createFlatButton(ns.Prof.queueBar, 64, 18, "Load All", "primary")
ns.Prof.queueLoadBtn:SetPoint("RIGHT", ns.Prof.queueBar, "RIGHT", 0, 0)

ns.Prof.queueAddBtn = createFlatButton(ns.Prof.queueBar, 58, 18, "Add All")
ns.Prof.queueAddBtn:SetPoint("RIGHT", ns.Prof.queueLoadBtn, "LEFT", -4, 0)

ns.Prof.queueClearBtn = createFlatButton(ns.Prof.queueBar, 46, 18, "Clear")
ns.Prof.queueClearBtn:SetPoint("RIGHT", ns.Prof.queueAddBtn, "LEFT", -4, 0)

local profBox = createBox(professionPanel, 0.063, 0.075, 0.102, 1, 0.176, 0.196, 0.251, 1)
profBox:SetPoint("TOPLEFT", professionPanel, "TOPLEFT", isClassic and 4 or 0, -69)
profBox:SetPoint("BOTTOMRIGHT", professionPanel, "BOTTOMRIGHT", isClassic and -4 or 0, 30)

local profScroll = CreateFrame("ScrollFrame", nil, profBox, "UIPanelScrollFrameTemplate")
profScroll:SetPoint("TOPLEFT", profBox, "TOPLEFT", isClassic and 3 or 4, isClassic and -6 or -4)
profScroll:SetPoint("BOTTOMRIGHT", profBox, "BOTTOMRIGHT", isClassic and -31 or -26, isClassic and 6 or 4)

local profContent = CreateFrame("Frame", nil, profScroll)
profContent:SetSize(rowWidth, 1)
profScroll:SetScrollChild(profContent)

local profStatusLabel = professionPanel:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontDisableSmall")
profStatusLabel:SetPoint("BOTTOMLEFT", professionPanel, "BOTTOMLEFT", isClassic and 4 or 2, 6)
profStatusLabel:SetText("Select a profession")

local profQtyBox = createFlatInput(professionPanel, 20)
profQtyBox:SetSize(42, 20)
profQtyBox:SetPoint("BOTTOMRIGHT", professionPanel, "BOTTOMRIGHT", isClassic and -4 or 0, 2)
profQtyBox:SetNumeric(true)
profQtyBox:SetText("1")
if not isClassic then
    profQtyBox:SetJustifyH("CENTER")
    profQtyBox:SetTextInsets(2, 2, 0, 0)
end
profQtyBox:SetScript("OnTextChanged", function (self, userInput)
    if userInput then
        local n = self:GetNumber()
        local newQty = (n and n > 0) and n or 1
        if newQty ~= profCraftQty then
            profCraftQty = newQty
            if refreshProfessions then
                refreshProfessions(true)
            end
        end
    end
end)
profQtyBox:SetScript("OnEditFocusGained", function (self)
    self:RegisterEvent("GLOBAL_MOUSE_DOWN")
end)
profQtyBox:SetScript("OnEvent", function (self)
    if not self:IsMouseOver() then
        self:ClearFocus()
    end
end)
profQtyBox:SetScript("OnEditFocusLost", function (self)
    self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
    local n = self:GetNumber()
    profCraftQty = (n and n > 0) and n or 1
    self:SetText(tostring(profCraftQty))
    if refreshProfessions then
        refreshProfessions(true)
    end
end)
profQtyBox:SetScript("OnEscapePressed", function (self) self:ClearFocus() end)
profQtyBox:SetScript("OnEnterPressed", function (self) self:ClearFocus() end)

local profQtyLabel = professionPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
profQtyLabel:SetPoint("RIGHT", profQtyBox, "LEFT", -4, 0)
profQtyLabel:SetText("Craft x:")

local profKnownBtn = createFlatButton(professionPanel, 68, 20, CraftBasketDB.profKnownOnly and "Known: On" or "Known Only")
profKnownBtn:SetPoint("TOPLEFT", professionPanel, "TOPLEFT", isClassic and 4 or 0, -25)
profKnownBtn:SetStyle(CraftBasketDB.profKnownOnly and "active" or "default")
profKnownBtn:SetScript("OnClick", function ()
    CraftBasketDB.profKnownOnly = not CraftBasketDB.profKnownOnly
    profKnownBtn:SetText(CraftBasketDB.profKnownOnly and "Known: On" or "Known Only")
    profKnownBtn:SetStyle(CraftBasketDB.profKnownOnly and "active" or "default")
    if refreshProfessions then
        refreshProfessions(true)
    end
end)

local profSkipOwnedBtn = createFlatButton(professionPanel, 68, 20, CraftBasketDB.profSkipOwned and "Owned: Skip" or "Skip Owned")
profSkipOwnedBtn:SetPoint("LEFT", profKnownBtn, "RIGHT", 3, 0)
profSkipOwnedBtn:SetStyle(CraftBasketDB.profSkipOwned and "active" or "default")
profSkipOwnedBtn:SetScript("OnClick", function ()
    CraftBasketDB.profSkipOwned = not CraftBasketDB.profSkipOwned
    profSkipOwnedBtn:SetText(CraftBasketDB.profSkipOwned and "Owned: Skip" or "Skip Owned")
    profSkipOwnedBtn:SetStyle(CraftBasketDB.profSkipOwned and "active" or "default")
    if refreshProfessions then
        refreshProfessions(true)
    end
end)

local profProfitBtn = createFlatButton(professionPanel, 64, 20, "Profit Only")
profProfitBtn:SetPoint("LEFT", profSkipOwnedBtn, "RIGHT", 3, 0)

ns.Prof.subBtn = createFlatButton(professionPanel, 58, 20, CraftBasketDB.profExpandSubs and "Subs: On" or "Subs: Off")
ns.Prof.subBtn:SetPoint("LEFT", profProfitBtn, "RIGHT", 3, 0)
ns.Prof.subBtn:SetStyle(CraftBasketDB.profExpandSubs and "active" or "default")
ns.Prof.subBtn:SetScript("OnClick", function ()
    CraftBasketDB.profExpandSubs = not CraftBasketDB.profExpandSubs
    ns.Prof.subBtn:SetText(CraftBasketDB.profExpandSubs and "Subs: On" or "Subs: Off")
    ns.Prof.subBtn:SetStyle(CraftBasketDB.profExpandSubs and "active" or "default")
    if refreshProfessions then
        refreshProfessions(true)
    end
end)

ns.Prof.checkMissingBtn = createFlatButton(professionPanel, 56, 20, "Check ?")
ns.Prof.checkMissingBtn:SetPoint("LEFT", ns.Prof.subBtn, "RIGHT", 3, 0)

ns.Prof.queueToggleBtn = createFlatButton(professionPanel, 74, 20, "Queue (" .. #CraftBasketDB.profQueue .. ")")
ns.Prof.queueToggleBtn:SetPoint("TOPRIGHT", professionPanel, "TOPRIGHT", isClassic and -4 or 0, -25)

profStatusLabel:SetPoint("RIGHT", profQtyLabel, "LEFT", -8, 0)
profStatusLabel:SetJustifyH("LEFT")
profStatusLabel:SetWordWrap(false)

-- Profession dropdown menu
local profMenu = createBox(professionPanel, 0.07, 0.08, 0.11, 0.99, 0.28, 0.32, 0.42, 1)
profMenu:SetSize(160, 204)
profMenu:SetPoint("TOPLEFT", profDropBtn, "BOTTOMLEFT", 0, -2)
profMenu:SetFrameStrata("DIALOG")
profMenu:SetFixedFrameStrata(true)
profMenu:Hide()

local function getCharKey ()
    local name = UnitName("player")
    local realm = GetRealmName()
    if name and realm then
        return name .. "-" .. realm
    end
    return nil
end

local profMenuRows = {}
for idx, pName in ipairs(PROFESSION_ORDER) do
    local mRow = CreateFrame("Button", nil, profMenu)
    mRow:SetSize(152, 21)
    mRow:SetPoint("TOPLEFT", profMenu, "TOPLEFT", 4, -6 - (idx - 1) * 21)
    mRow:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    mRow.text = mRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    mRow.text:SetPoint("LEFT", mRow, "LEFT", 6, 0)
    mRow.text:SetJustifyH("LEFT")
    mRow:SetScript("OnClick", function ()
        local charKey = getCharKey()
        if charKey then
            CraftBasketDB.lastProfByChar[charKey] = pName
        end
        CraftBasketDB.lastProfession = pName
        profDropBtn:SetText(pName)
        profMenu:Hide()
        profScroll:SetVerticalScroll(0)
        refreshProfessions()
    end)
    profMenuRows[idx] = mRow
end

local function getLearnedProfessions ()
    local learned = {}
    local validSet = {}
    for _, p in ipairs(PROFESSION_ORDER) do
        validSet[p:lower()] = p
    end

    if GetProfessions and GetProfessionInfo then
        local indices = { GetProfessions() }
        for i = 1, 6 do
            local idx = indices[i]
            if idx then
                local name = GetProfessionInfo(idx)
                local canonical = name and validSet[name:lower()]
                if canonical then
                    learned[canonical] = true
                end
            end
        end
    end

    if not next(learned) and GetNumSkillLines and GetSkillLineInfo then
        for i = 1, GetNumSkillLines() do
            local skillName, isHeader = GetSkillLineInfo(i)
            if not isHeader and skillName then
                local canonical = validSet[skillName:lower()]
                if canonical then
                    learned[canonical] = true
                end
            end
        end
    end

    return learned
end

local function getKnownRecipesForProf (profName)
    local charKey = getCharKey()
    if not charKey or not CraftBasketDB.knownRecipes then
        return nil
    end
    local charData = CraftBasketDB.knownRecipes[charKey]
    return charData and charData[profName] or nil
end

local function normalizeProfName (rawName)
    if not rawName or rawName == "" then
        return nil
    end
    local lower = rawName:lower()
    for _, p in ipairs(PROFESSION_ORDER) do
        if lower == p:lower() then
            return p
        end
    end
    return nil
end

local VENDOR_PRICES = {
    -- Vials (unit price in copper)
    ["Empty Vial"] = 4,
    ["Leaded Vial"] = 40,
    ["Crystal Vial"] = 500,
    ["Imbued Vial"] = 6000,
    -- Threads & Bleach
    ["Coarse Thread"] = 10,
    ["Fine Thread"] = 100,
    ["Silken Thread"] = 500,
    ["Heavy Silken Thread"] = 2000,
    ["Rune Thread"] = 5000,
    ["Bleach"] = 25,
    -- Dyes
    ["Red Dye"] = 50,
    ["Blue Dye"] = 50,
    ["Green Dye"] = 100,
    ["Yellow Dye"] = 500,
    ["Black Dye"] = 1000,
    ["Orange Dye"] = 1000,
    ["Purple Dye"] = 2500,
    ["Cerulean Dye"] = 300,
    ["Magenta Dye"] = 1000,
    ["Viridian Dye"] = 1500,
    -- Blacksmithing / Enchanting / General Trade Vendors
    ["Weak Flux"] = 100,
    ["Strong Flux"] = 2000,
    ["Coal"] = 500,
    ["Elemental Flux"] = 150000,
    ["Simple Wood"] = 38,
    ["Star Wood"] = 4500,
    ["Salt"] = 50,
    ["Mote of Magic"] = 10,
    -- Cooking Vendors (unit price in copper)
    ["Mild Spices"] = 2,
    ["Holiday Spices"] = 2,
    ["Hot Spices"] = 40,
    ["Soothing Spices"] = 160,
    ["Simple Flour"] = 5,
    ["Refreshing Spring Water"] = 5,
    ["Ice Cold Milk"] = 25,
    ["Shiny Red Apple"] = 5,
}

local function itemIDFromLink (link)
    if type(link) == "string" then
        return tonumber(link:match("item:(%d+)"))
    end
    return nil
end

ns.Prof.getVendorPrice = function (name, itemID)
    if itemID and CraftBasketDB.vendorPricesByID and CraftBasketDB.vendorPricesByID[itemID] then
        return CraftBasketDB.vendorPricesByID[itemID]
    end
    if name and CraftBasketDB.vendorPrices and CraftBasketDB.vendorPrices[name] then
        return CraftBasketDB.vendorPrices[name]
    end
    if name and VENDOR_PRICES[name] then
        return VENDOR_PRICES[name]
    end
    return nil
end

ns.Prof.scanMerchant = function ()
    if not GetMerchantNumItems then
        return
    end
    local count = GetMerchantNumItems() or 0
    local learned = 0
    for i = 1, count do
        local name, price, stackCount, hasExtendedCost
        if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
            local info = C_MerchantFrame.GetItemInfo(i)
            if info then
                name = info.name
                price = info.price
                stackCount = info.stackCount
                hasExtendedCost = info.hasExtendedCost
            end
        elseif GetMerchantItemInfo then
            local n, _, p, qty, _, _, _, ext = GetMerchantItemInfo(i)
            name, price, stackCount, hasExtendedCost = n, p, qty, ext
        end
        if name and price and price > 0 and not hasExtendedCost then
            local unit = math.floor(price / math.max(1, stackCount or 1) + 0.5)
            CraftBasketDB.vendorPrices[name] = unit
            local link = GetMerchantItemLink and GetMerchantItemLink(i) or nil
            local mID = itemIDFromLink(link)
            if mID then
                CraftBasketDB.vendorPricesByID[mID] = unit
                if not CraftBasketDB.names[mID] then
                    CraftBasketDB.names[mID] = name
                end
            end
            learned = learned + 1
        end
    end
    if learned > 0 then
        refreshList()
        if refreshProfessions then
            refreshProfessions(true)
        end
    end
end

ns.Prof.merchantWatcher = CreateFrame("Frame")
pcall(ns.Prof.merchantWatcher.RegisterEvent, ns.Prof.merchantWatcher, "MERCHANT_SHOW")
ns.Prof.merchantWatcher:SetScript("OnEvent", function ()
    C_Timer.After(0.1, ns.Prof.scanMerchant)
end)

ns.Prof.difficultyKey = function (rel)
    if type(rel) == "string" then
        local s = rel:lower()
        if s == "optimal" or s == "medium" or s == "easy" or s == "trivial" then
            return s
        end
    elseif type(rel) == "number" then
        if rel == 0 then return "optimal"
        elseif rel == 1 then return "medium"
        elseif rel == 2 then return "easy"
        elseif rel == 3 then return "trivial"
        end
    end
    return nil
end

ns.Prof.difficultyDot = function (diff)
    if diff == "optimal" then return "|cffff8040•|r "
    elseif diff == "medium" then return "|cffffff00•|r "
    elseif diff == "easy" then return "|cff40bf40•|r "
    elseif diff == "trivial" then return "|cff808080•|r "
    end
    return ""
end

local function scanCurrentProfession ()
    local charKey = getCharKey()
    if not charKey then
        return
    end
    if not CraftBasketDB.knownRecipes then
        CraftBasketDB.knownRecipes = {}
    end
    if not CraftBasketDB.scannedRecipes then
        CraftBasketDB.scannedRecipes = {}
    end
    local profName = nil
    local found = {}
    local scanned = {}

    if C_TradeSkillUI and C_TradeSkillUI.GetAllRecipeIDs and C_TradeSkillUI.GetRecipeInfo then
        if C_TradeSkillUI.GetBaseProfessionInfo then
            local pInfo = C_TradeSkillUI.GetBaseProfessionInfo()
            profName = pInfo and normalizeProfName(pInfo.professionName)
        end
        if not profName and C_TradeSkillUI.GetTradeSkillLine then
            local _, displayName = C_TradeSkillUI.GetTradeSkillLine()
            profName = normalizeProfName(displayName)
        end
        if profName then
            local recipeIDs = C_TradeSkillUI.GetAllRecipeIDs()
            if recipeIDs then
                for _, rid in ipairs(recipeIDs) do
                    local info = C_TradeSkillUI.GetRecipeInfo(rid)
                    if info and info.learned and info.name then
                        local key = info.name:lower()
                        found[key] = true
                        if C_TradeSkillUI.GetRecipeSchematic then
                            local sch = C_TradeSkillUI.GetRecipeSchematic(rid, false)
                            if sch then
                                local outID = sch.outputItemID
                                local outQty = math.max(1, sch.quantityMin or 1)
                                if outID then
                                    CraftBasketDB.names[outID] = info.name
                                end
                                local mats = {}
                                if sch.reagentSlotSchematics then
                                    for _, slot in ipairs(sch.reagentSlotSchematics) do
                                        local rInfo = slot.required and slot.reagents and slot.reagents[1]
                                        if rInfo and rInfo.itemID then
                                            local rID = rInfo.itemID
                                            local rName = C_Item.GetItemNameByID(rID) or CraftBasketDB.names[rID]
                                            if rName then
                                                CraftBasketDB.names[rID] = rName
                                                table.insert(mats, {
                                                    name = rName,
                                                    qty = math.max(1, slot.quantityRequired or 1),
                                                    itemID = rID,
                                                })
                                            end
                                        end
                                    end
                                end
                                if #mats > 0 then
                                    local catName = nil
                                    if info.categoryID and C_TradeSkillUI.GetCategoryInfo then
                                        local cInfo = C_TradeSkillUI.GetCategoryInfo(info.categoryID)
                                        catName = cInfo and cInfo.name or nil
                                    end
                                    scanned[key] = {
                                        name = info.name,
                                        outputQty = outQty,
                                        outputID = outID,
                                        difficulty = ns.Prof.difficultyKey(info.relativeDifficulty),
                                        category = catName,
                                        mats = mats,
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if (not profName or not next(found)) and GetTradeSkillLine and GetNumTradeSkills and GetTradeSkillInfo then
        local lineName = GetTradeSkillLine()
        local canonical = normalizeProfName(lineName)
        if canonical then
            profName = canonical
            local currentHeader = nil
            for i = 1, GetNumTradeSkills() do
                local skillName, skillType = GetTradeSkillInfo(i)
                if skillType == "header" then
                    currentHeader = skillName
                elseif skillName then
                    local key = skillName:lower()
                    found[key] = true
                    local outID = GetTradeSkillItemLink and itemIDFromLink(GetTradeSkillItemLink(i)) or nil
                    if outID then
                        CraftBasketDB.names[outID] = skillName
                    end
                    local outQty = 1
                    if GetTradeSkillNumMade then
                        local minMade = GetTradeSkillNumMade(i)
                        if type(minMade) == "number" and minMade > 0 then
                            outQty = minMade
                        end
                    end
                    local mats = {}
                    if GetTradeSkillNumReagents and GetTradeSkillReagentInfo then
                        local numMats = GetTradeSkillNumReagents(i) or 0
                        for r = 1, numMats do
                            local rName, _, rCount = GetTradeSkillReagentInfo(i, r)
                            local rID = GetTradeSkillReagentItemLink and itemIDFromLink(GetTradeSkillReagentItemLink(i, r)) or nil
                            if rName and rName ~= "" then
                                if rID then
                                    CraftBasketDB.names[rID] = rName
                                end
                                table.insert(mats, {
                                    name = rName,
                                    qty = math.max(1, rCount or 1),
                                    itemID = rID,
                                })
                            end
                        end
                    end
                    if #mats > 0 then
                        scanned[key] = {
                            name = skillName,
                            outputQty = outQty,
                            outputID = outID,
                            difficulty = ns.Prof.difficultyKey(skillType),
                            category = currentHeader,
                            mats = mats,
                        }
                    end
                end
            end
        end
    end

    if (not profName or not next(found)) and GetCraftDisplaySkillLine and GetNumCrafts and GetCraftInfo then
        local lineName = GetCraftDisplaySkillLine()
        local canonical = normalizeProfName(lineName)
        if canonical then
            profName = canonical
            for i = 1, GetNumCrafts() do
                local craftName, _, craftType = GetCraftInfo(i)
                if craftType ~= "header" and craftName then
                    local key = craftName:lower()
                    found[key] = true
                    local outID = GetCraftItemLink and itemIDFromLink(GetCraftItemLink(i)) or nil
                    if outID then
                        CraftBasketDB.names[outID] = craftName
                    end
                    local mats = {}
                    if GetCraftNumReagents and GetCraftReagentInfo then
                        local numMats = GetCraftNumReagents(i) or 0
                        for r = 1, numMats do
                            local rName, _, rCount = GetCraftReagentInfo(i, r)
                            local rID = GetCraftReagentItemLink and itemIDFromLink(GetCraftReagentItemLink(i, r)) or nil
                            if rName and rName ~= "" then
                                if rID then
                                    CraftBasketDB.names[rID] = rName
                                end
                                table.insert(mats, {
                                    name = rName,
                                    qty = math.max(1, rCount or 1),
                                    itemID = rID,
                                })
                            end
                        end
                    end
                    if #mats > 0 then
                        scanned[key] = {
                            name = craftName,
                            outputQty = 1,
                            outputID = outID,
                            mats = mats,
                        }
                    end
                end
            end
        end
    end

    if profName and next(found) then
        CraftBasketDB.knownRecipes[charKey] = CraftBasketDB.knownRecipes[charKey] or {}
        CraftBasketDB.knownRecipes[charKey][profName] = found
        if next(scanned) then
            CraftBasketDB.scannedRecipes[charKey] = CraftBasketDB.scannedRecipes[charKey] or {}
            CraftBasketDB.scannedRecipes[charKey][profName] = scanned
        end
        if refreshProfessions then
            refreshProfessions(true)
        end
    end
end

local function getMergedRecipesForProf (profName)
    local charKey = getCharKey()
    local scanned = charKey and CraftBasketDB.scannedRecipes and CraftBasketDB.scannedRecipes[charKey] and CraftBasketDB.scannedRecipes[charKey][profName]
    local base = ns.recipesByProfession and ns.recipesByProfession[profName] or {}
    local merged = {}
    local seen = {}

    if scanned then
        for key, recipe in pairs(scanned) do
            table.insert(merged, recipe)
            seen[key] = true
        end
    end
    for _, recipe in ipairs(base) do
        local key = recipe.name:lower()
        if not seen[key] then
            table.insert(merged, recipe)
            seen[key] = true
        end
    end
    return merged
end

local profWatcher = CreateFrame("Frame")
for _, ev in ipairs({
    "TRADE_SKILL_SHOW",
    "TRADE_SKILL_LIST_UPDATE",
    "TRADE_SKILL_DATA_SOURCE_CHANGED",
    "NEW_RECIPE_LEARNED",
}) do
    pcall(profWatcher.RegisterEvent, profWatcher, ev)
end
profWatcher:SetScript("OnEvent", function ()
    C_Timer.After(0.1, scanCurrentProfession)
end)

local SECONDARY_PROFS = {
    ["Cooking"] = true,
    ["First Aid"] = true,
    ["Fishing"] = true,
}

local function getActiveProfession (learned)
    local charKey = getCharKey()
    local saved = charKey and CraftBasketDB.lastProfByChar and CraftBasketDB.lastProfByChar[charKey]
    if saved then
        return saved
    end
    learned = learned or getLearnedProfessions()
    -- Prefer the character's first learned primary profession
    for _, p in ipairs(PROFESSION_ORDER) do
        if learned[p] and not SECONDARY_PROFS[p] then
            return p
        end
    end
    -- Otherwise fall back to the first learned secondary profession
    for _, p in ipairs(PROFESSION_ORDER) do
        if learned[p] then
            return p
        end
    end
    return CraftBasketDB.lastProfession or "Alchemy"
end

profDropBtn:SetScript("OnClick", function ()
    if profMenu:IsShown() then
        profMenu:Hide()
        return
    end
    local learned = getLearnedProfessions()
    local activeProf = getActiveProfession(learned)
    local widest = 0
    for idx, pName in ipairs(PROFESSION_ORDER) do
        local list = getMergedRecipesForProf(pName)
        local cnt = #list
        local isLearned = learned[pName]
        local suffix = isLearned and (" (" .. cnt .. ")") or (" (" .. cnt .. " - unlearned)")
        profMenuRows[idx].text:SetText(pName .. suffix)
        if not isLearned then
            profMenuRows[idx].text:SetTextColor(0.45, 0.48, 0.54)
        elseif pName == activeProf then
            profMenuRows[idx].text:SetTextColor(0.898, 0.722, 0.294)
        else
            profMenuRows[idx].text:SetTextColor(0.88, 0.90, 0.95)
        end
        widest = math.max(widest, profMenuRows[idx].text:GetStringWidth())
    end
    local menuW = math.max(160, math.ceil(widest) + 24)
    profMenu:SetWidth(menuW)
    for idx = 1, #profMenuRows do
        profMenuRows[idx]:SetWidth(menuW - 8)
    end
    profMenu:Show()
end)

local function buildNameIndex ()
    local idx = {}
    for id, name in pairs(CraftBasketDB.names) do
        if type(name) == "string" and name ~= "" then
            local key = name:lower()
            if not idx[key] then
                idx[key] = id
            end
        end
    end
    return idx
end

local function lookupRecipeItemID (name, nameIndex)
    if not name or name == "" then
        return nil
    end
    local key = name:lower()
    if nameIndex[key] then
        return nameIndex[key]
    end
    local id = C_Item.GetItemInfoInstant(name)
    if id then
        nameIndex[key] = id
        return id
    end
    return nil
end

local function getOwnedItemCount (itemID)
    if not itemID then
        return 0
    end
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    end
    return 0
end

local function buildRecipeIndex (learnedProfs)
    local idx = {}
    for _, pName in ipairs(PROFESSION_ORDER) do
        local isLearned = learnedProfs and learnedProfs[pName]
        local recipes = getMergedRecipesForProf(pName)
        for _, r in ipairs(recipes) do
            if r.mats and #r.mats > 0 then
                local key = r.name:lower()
                if not idx[key] or (isLearned and not idx[key].isLearned) then
                    idx[key] = { recipe = r, prof = pName, isLearned = isLearned }
                end
            end
        end
    end
    return idx
end

local function evaluateRecipe (recipe, nameIndex, ahCut, recipeIndex, learnedProfs, visiting, depth)
    depth = depth or 0
    visiting = visiting or {}
    local selfKey = recipe.name:lower()
    visiting[selfKey] = true

    local outputQty = recipe.outputQty or 1
    local outputID = recipe.outputID or lookupRecipeItemID(recipe.name, nameIndex)
    local outputPrice = outputID and getPrice(outputID) or nil
    local grossSell = outputPrice and (outputPrice * outputQty) or nil
    local netSell = grossSell and math.floor(grossSell * (ahCut and 0.95 or 1.0) + 0.5) or nil

    local matCost = 0
    local totalSubSavings = 0
    local missingMats = 0
    local hasPricedMat = false
    local matDetails = {}
    local bopMissing = {}

    if recipe.mats then
        for _, mat in ipairs(recipe.mats) do
            local qty = mat.qty or 1
            local isBoP = ns.BoPReagents and ns.BoPReagents[mat.name]
            local mID = mat.itemID or lookupRecipeItemID(mat.name, nameIndex)
            local owned = mID and getOwnedItemCount(mID) or 0
            local ahPrice = (not isBoP and mID) and getPrice(mID) or nil
            local vendorPrice = (not isBoP) and ns.Prof.getVendorPrice(mat.name, mID) or nil
            local mPrice = nil
            local isVendor = false
            if vendorPrice and (not ahPrice or vendorPrice <= ahPrice) then
                mPrice = vendorPrice
                isVendor = true
            elseif ahPrice then
                mPrice = ahPrice
            end
            local mTotal = mPrice and (mPrice * qty) or nil

            -- Sub-craft vs. buy check (only for learned professions, max depth 3)
            local subCraftUnit, subCraftProf, subCraftSavings = nil, nil, nil
            local subMatDetails, subOutQty = nil, nil
            local matKey = mat.name:lower()
            if not isBoP and recipeIndex and depth < 3 and not visiting[matKey] then
                local subEntry = recipeIndex[matKey]
                if subEntry and subEntry.isLearned then
                    local subEval = evaluateRecipe(subEntry.recipe, nameIndex, ahCut, recipeIndex, learnedProfs, visiting, depth + 1)
                    if subEval.matCost then
                        local unitCost = subEval.matCost / math.max(1, subEval.outputQty)
                        if not mPrice or unitCost < mPrice then
                            subCraftUnit = unitCost
                            subCraftProf = subEntry.prof
                            subMatDetails = subEval.matDetails
                            subOutQty = subEval.outputQty
                            if mPrice then
                                subCraftSavings = (mPrice - unitCost) * qty
                                totalSubSavings = totalSubSavings + subCraftSavings
                            end
                        end
                    end
                end
            end

            if isBoP then
                table.insert(bopMissing, qty .. "x " .. mat.name)
            elseif mTotal then
                matCost = matCost + mTotal
                hasPricedMat = true
            else
                missingMats = missingMats + 1
            end
            table.insert(matDetails, {
                name = mat.name,
                qty = qty,
                itemID = mID,
                owned = owned,
                unitPrice = mPrice,
                lineTotal = mTotal,
                isBoP = isBoP,
                isVendor = isVendor,
                subCraftUnit = subCraftUnit,
                subCraftProf = subCraftProf,
                subCraftSavings = subCraftSavings,
                subMatDetails = subMatDetails,
                subOutQty = subOutQty,
            })
        end
    end

    visiting[selfKey] = nil

    local completeCost = (missingMats == 0 and hasPricedMat) and matCost or (missingMats == 0 and 0 or nil)
    local profit = (netSell and completeCost) and (netSell - completeCost) or nil
    local roi = (profit and completeCost and completeCost > 0) and (profit / completeCost * 100) or nil
    local costWithSubs = (completeCost and totalSubSavings > 0) and (completeCost - totalSubSavings) or nil
    local vendorSellEach = nil
    if outputID and C_Item and C_Item.GetItemInfo then
        local _, _, _, _, _, _, _, _, _, _, sellPrice = C_Item.GetItemInfo(outputID)
        if sellPrice and sellPrice > 0 then
            vendorSellEach = sellPrice
        end
    end
    local vendorSellTotal = vendorSellEach and (vendorSellEach * outputQty) or nil
    local vendorProfit = (vendorSellTotal and completeCost) and (vendorSellTotal - completeCost) or nil
    local deposit12h = vendorSellTotal and math.max(100, math.floor(vendorSellTotal * 0.15)) or nil
    local deposit48h = vendorSellTotal and math.max(100, math.floor(vendorSellTotal * 0.60)) or nil

    return {
        recipe = recipe,
        outputID = outputID,
        outputQty = outputQty,
        grossSell = grossSell,
        netSell = netSell,
        matCost = completeCost,
        costWithSubs = costWithSubs,
        totalSubSavings = totalSubSavings,
        vendorSellTotal = vendorSellTotal,
        vendorProfit = vendorProfit,
        deposit12h = deposit12h,
        deposit48h = deposit48h,
        partialCost = matCost,
        missingMats = missingMats,
        profit = profit,
        roi = roi,
        matDetails = matDetails,
        bopMissing = bopMissing,
    }
end

local profRows = {}
local profRowHeight = isClassic and 26 or 30

local function showRecipeTooltip (frame, data)
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    local mult = math.max(1, profCraftQty or 1)
    if data.outputID then
        GameTooltip:SetItemByID(data.outputID)
        local totalYield = data.outputQty * mult
        if totalYield > 1 then
            GameTooltip:AddLine("Yields: x" .. totalYield .. (mult > 1 and (" (" .. mult .. " crafts)") or ""), 0.85, 0.85, 0.85)
        end
    else
        local totalYield = data.outputQty * mult
        GameTooltip:SetText(data.recipe.name .. (totalYield > 1 and (" x" .. totalYield) or ""), 1, 0.82, 0)
    end
    if data.recipe.category and data.recipe.category ~= "" then
        GameTooltip:AddLine("Category: " .. data.recipe.category, 0.62, 0.68, 0.80)
    end
    if data.learnedState == "no_prof" then
        GameTooltip:AddLine("Profession not learned on this character", 1, 0.45, 0.45)
    elseif data.learnedState == "unknown" then
        GameTooltip:AddLine("Recipe not learned yet", 1, 0.45, 0.45)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(mult > 1 and ("Materials (x" .. mult .. " crafts):") or "Materials:", 0.90, 0.72, 0.29)
    for _, m in ipairs(data.matDetails) do
        local need = m.qty * mult
        local owned = m.itemID and getOwnedItemCount(m.itemID) or (m.owned or 0)
        local ownTag = ""
        if owned > 0 then
            local color = (owned >= need) and "|cff4ade80" or "|cfff59e0b"
            ownTag = " " .. color .. "(have " .. owned .. ")|r"
        end
        local left = "  " .. need .. "x " .. m.name .. ownTag
        local right
        if m.isBoP then
            right = "|cffff5555BoP|r"
        elseif m.lineTotal then
            right = formatCompactCopper(m.lineTotal * mult, false) .. (m.isVendor and " |cff60a5fa[V]|r" or "")
        else
            right = "|cffeda55fno price|r"
        end
        GameTooltip:AddDoubleLine(left, right, 0.9, 0.9, 0.9, 1, 1, 1)
        if m.subCraftUnit then
            local subTotal = m.subCraftUnit * need
            local subRight = formatCompactCopper(subTotal, false)
            if m.subCraftSavings and m.subCraftSavings > 0 then
                subRight = subRight .. " |cff4ade80(save " .. formatCompactCopper(m.subCraftSavings * mult, false) .. ")|r"
            end
            GameTooltip:AddDoubleLine("    -> Craft (" .. m.subCraftProf .. "):", subRight, 0.45, 0.85, 0.65, 1, 1, 1)
        end
    end
    GameTooltip:AddLine(" ")
    local costText = data.matCost and formatCompactCopper(data.matCost * mult, false) or (data.partialCost > 0 and ("~" .. formatCompactCopper(data.partialCost * mult, false) .. " (+" .. data.missingMats .. " missing)") or "|cff7c8294no price|r")
    GameTooltip:AddDoubleLine("Craft Cost:", costText, 0.75, 0.78, 0.85, 1, 1, 1)
    if data.costWithSubs then
        GameTooltip:AddDoubleLine("With Sub-Crafts:", formatCompactCopper(data.costWithSubs * mult, false), 0.45, 0.85, 0.65, 1, 1, 1)
    end
    if data.grossSell then
        GameTooltip:AddDoubleLine("AH Value:", formatCompactCopper(data.grossSell * mult, false), 0.75, 0.78, 0.85, 1, 1, 1)
        if CraftBasketDB.profAhCut then
            GameTooltip:AddDoubleLine("AH Cut (5%):", "-" .. formatCompactCopper((data.grossSell - data.netSell) * mult, false), 0.75, 0.78, 0.85, 1, 0.55, 0.45)
        end
    else
        GameTooltip:AddDoubleLine("AH Value:", "|cff7c8294no price|r", 0.75, 0.78, 0.85, 1, 1, 1)
    end
    if data.profit ~= nil then
        local profitText = formatCompactCopper(data.profit * mult, true)
        if data.roi ~= nil then
            local roiColor = (data.roi >= 0) and "|cff4ade80" or "|cffff5555"
            local sign = data.roi > 0 and "+" or ""
            profitText = profitText .. " " .. roiColor .. string.format("(%s%.0f%%)", sign, data.roi) .. "|r"
        end
        GameTooltip:AddDoubleLine("Net Profit:", profitText, 0.9, 0.9, 0.9, 1, 1, 1)
    end
    if data.vendorSellTotal then
        GameTooltip:AddDoubleLine("Vendor Sell:", formatCompactCopper(data.vendorSellTotal * mult, false), 0.75, 0.78, 0.85, 0.88, 0.90, 0.95)
        if data.vendorProfit and data.vendorProfit > 0 then
            GameTooltip:AddDoubleLine("Vendor Shuffle:", formatCompactCopper(data.vendorProfit * mult, true), 0.29, 0.87, 0.50, 1, 1, 1)
        end
    end
    if data.deposit12h and data.deposit48h then
        GameTooltip:AddDoubleLine("Est. Deposit (12h/48h):", formatCompactCopper(data.deposit12h * mult, false) .. " / " .. formatCompactCopper(data.deposit48h * mult, false), 0.65, 0.68, 0.76, 0.85, 0.88, 0.92)
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine("Q: queue • Add: append • Load: replace • Right-click: check", 0.6, 0.65, 0.75)
    GameTooltip:Show()
end

local function formatBoPLines (bopMap)
    local lines = {}
    for enchantName, bopList in pairs(bopMap) do
        table.insert(lines, enchantName .. ":\n  - " .. table.concat(bopList, "\n  - "))
    end
    table.sort(lines)
    return table.concat(lines, "\n\n")
end

StaticPopupDialogs["CRAFTBASKET_LOAD_RECIPE"] = {
    text = "Replace your current shopping list with materials for %s?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function (self, data)
        CraftBasketDB.list = data.items
        CraftBasketDB.pendingBoP = data.bopMap or {}
        refreshList()
        ShowTab(1)
        print("CraftBasket: Loaded mats for " .. data.label .. " into Shopping List.")
        if data.bopMap and next(data.bopMap) then
            StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines(data.bopMap))
        end
    end,
}

ns.Prof.collectExpandedMats = function (matDetails, mult, state, skipOwned, expandSubs, depth)
    for _, m in ipairs(matDetails) do
        local need = m.qty * mult
        local owned = m.itemID and getOwnedItemCount(m.itemID) or 0
        local toBuy = skipOwned and math.max(0, need - owned) or need
        if expandSubs and m.subMatDetails and m.subOutQty and toBuy > 0 and depth < 3 then
            local craftsNeeded = math.ceil(toBuy / math.max(1, m.subOutQty))
            state.expandedCount = state.expandedCount + 1
            ns.Prof.collectExpandedMats(m.subMatDetails, craftsNeeded, state, skipOwned, expandSubs, depth + 1)
        elseif m.isBoP then
            if toBuy > 0 then
                table.insert(state.bopLines, toBuy .. "x " .. m.name)
            end
        elseif m.itemID then
            if toBuy > 0 then
                if not CraftBasketDB.names[m.itemID] then
                    CraftBasketDB.names[m.itemID] = m.name
                end
                if state.byID[m.itemID] then
                    state.byID[m.itemID].qty = state.byID[m.itemID].qty + toBuy
                else
                    local entry = { itemID = m.itemID, qty = toBuy }
                    table.insert(state.items, entry)
                    state.byID[m.itemID] = entry
                end
            else
                state.skippedOwned = state.skippedOwned + 1
            end
        else
            print("CraftBasket: Material not found yet:", m.name)
        end
    end
end

local function buildRecipeMatItems (d, mult)
    local state = { items = {}, byID = {}, bopLines = {}, skippedOwned = 0, expandedCount = 0 }
    ns.Prof.collectExpandedMats(d.matDetails, mult, state, CraftBasketDB.profSkipOwned, CraftBasketDB.profExpandSubs, 0)
    return state.items, state.bopLines, state.skippedOwned, state.expandedCount
end

ns.Prof.updateQueueButton = function ()
    local n = #CraftBasketDB.profQueue
    ns.Prof.queueToggleBtn:SetText(ns.Prof.queueMode and ("Back (" .. n .. ")") or ("Queue (" .. n .. ")"))
    ns.Prof.queueToggleBtn:SetStyle(ns.Prof.queueMode and "active" or "default")
end

ns.Prof.addToQueue = function (profName, recipeName, qty)
    qty = math.max(1, qty or 1)
    for _, q in ipairs(CraftBasketDB.profQueue) do
        if q.prof == profName and q.name == recipeName then
            q.qty = q.qty + qty
            ns.Prof.updateQueueButton()
            print("CraftBasket: Queued +" .. qty .. "x " .. recipeName .. " (total " .. q.qty .. "x)")
            return
        end
    end
    table.insert(CraftBasketDB.profQueue, { prof = profName, name = recipeName, qty = qty })
    ns.Prof.updateQueueButton()
    print("CraftBasket: Queued " .. qty .. "x " .. recipeName)
end

ns.Prof.queueRows = {}

ns.Prof.buildQueueCombined = function ()
    local learnedProfs = getLearnedProfessions()
    local nameIndex = buildNameIndex()
    local recipeIndex = buildRecipeIndex(learnedProfs)
    local ahCut = CraftBasketDB.profAhCut
    local state = { items = {}, byID = {}, bopLines = {}, skippedOwned = 0, expandedCount = 0 }
    local bopMap = {}
    for _, q in ipairs(CraftBasketDB.profQueue) do
        local entry = recipeIndex[q.name:lower()]
        if entry then
            local eval = evaluateRecipe(entry.recipe, nameIndex, ahCut, recipeIndex, learnedProfs, {}, 0)
            local before = #state.bopLines
            ns.Prof.collectExpandedMats(eval.matDetails, q.qty, state, CraftBasketDB.profSkipOwned, CraftBasketDB.profExpandSubs, 0)
            if #state.bopLines > before then
                local bList = {}
                for i = before + 1, #state.bopLines do
                    table.insert(bList, state.bopLines[i])
                end
                bopMap[q.qty .. "x " .. q.name] = bList
            end
        end
    end
    return state.items, bopMap, state.skippedOwned, state.expandedCount
end

ns.Prof.createQueueRow = function (index)
    local row = CreateFrame("Frame", nil, profContent, isClassic and nil or "BackdropTemplate")
    row:SetSize(rowWidth, profRowHeight)
    row:SetPoint("TOPLEFT", profContent, "TOPLEFT", 0, -(index - 1) * profRowHeight)
    if not isClassic then
        row.baseBg = (index % 2 == 0) and {0.095, 0.110, 0.150, 0.9} or {0.078, 0.090, 0.125, 0.9}
        applyBackdrop(row, row.baseBg[1], row.baseBg[2], row.baseBg[3], row.baseBg[4], 0, 0, 0, 0)
    end
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.delBtn = createFlatButton(row, 20, 20, "x")
    row.delBtn:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.upBtn = createFlatButton(row, 20, 20, isClassic and ">" or "+")
    row.upBtn:SetPoint("RIGHT", row.delBtn, "LEFT", -3, 0)
    row.downBtn = createFlatButton(row, 20, 20, isClassic and "<" or "-")
    row.downBtn:SetPoint("RIGHT", row.upBtn, "LEFT", -2, 0)

    row.profit = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
    row.profit:SetPoint("RIGHT", row.downBtn, "LEFT", -6, 0)
    row.profit:SetWidth(64)
    row.profit:SetJustifyH("RIGHT")

    row.cost = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
    row.cost:SetPoint("RIGHT", row.profit, "LEFT", -4, 0)
    row.cost:SetWidth(60)
    row.cost:SetJustifyH("RIGHT")

    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.name:SetPoint("RIGHT", row.cost, "LEFT", -6, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row.delBtn:SetScript("OnClick", function ()
        if row.qIndex then
            table.remove(CraftBasketDB.profQueue, row.qIndex)
            ns.Prof.updateQueueButton()
            refreshProfessions()
        end
    end)
    row.upBtn:SetScript("OnClick", function ()
        if row.qIndex and CraftBasketDB.profQueue[row.qIndex] then
            CraftBasketDB.profQueue[row.qIndex].qty = CraftBasketDB.profQueue[row.qIndex].qty + 1
            refreshProfessions()
        end
    end)
    row.downBtn:SetScript("OnClick", function ()
        local q = row.qIndex and CraftBasketDB.profQueue[row.qIndex]
        if q then
            if q.qty <= 1 then
                table.remove(CraftBasketDB.profQueue, row.qIndex)
                ns.Prof.updateQueueButton()
            else
                q.qty = q.qty - 1
            end
            refreshProfessions()
        end
    end)

    ns.Prof.queueRows[index] = row
    return row
end

local function createProfRow (index)
    local row = CreateFrame("Frame", nil, profContent, isClassic and nil or "BackdropTemplate")
    row:SetSize(rowWidth, profRowHeight)
    row:SetPoint("TOPLEFT", profContent, "TOPLEFT", 0, -(index - 1) * profRowHeight)
    if not isClassic then
        row.baseBg = (index % 2 == 0) and {0.095, 0.110, 0.150, 0.9} or {0.078, 0.090, 0.125, 0.9}
        applyBackdrop(row, row.baseBg[1], row.baseBg[2], row.baseBg[3], row.baseBg[4], 0, 0, 0, 0)
    end

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", row, "LEFT", 6, 0)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.loadBtn = createFlatButton(row, 36, 20, "Load")
    row.loadBtn:SetPoint("RIGHT", row, "RIGHT", -6, 0)

    row.addBtn = createFlatButton(row, 32, 20, "Add")
    row.addBtn:SetPoint("RIGHT", row.loadBtn, "LEFT", -3, 0)

    row.queueBtn = createFlatButton(row, 18, 20, "Q")
    row.queueBtn:SetPoint("RIGHT", row.addBtn, "LEFT", -3, 0)

    row.profit = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
    row.profit:SetPoint("RIGHT", row.queueBtn, "LEFT", -4, 0)
    row.profit:SetWidth(60)
    row.profit:SetJustifyH("RIGHT")

    row.sell = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
    row.sell:SetPoint("RIGHT", row.profit, "LEFT", -4, 0)
    row.sell:SetWidth(54)
    row.sell:SetJustifyH("RIGHT")

    row.cost = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontHighlightSmall")
    row.cost:SetPoint("RIGHT", row.sell, "LEFT", -4, 0)
    row.cost:SetWidth(54)
    row.cost:SetJustifyH("RIGHT")

    row.name = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormalSmall" or "GameFontNormalSmall")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.name:SetPoint("RIGHT", row.cost, "LEFT", -5, 0)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row:EnableMouse(true)
    row:SetScript("OnEnter", function (self)
        if not isClassic then
            self:SetBackdropColor(0.14, 0.17, 0.23, 1)
        end
        if self.data then
            showRecipeTooltip(self, self.data)
        end
    end)
    row:SetScript("OnLeave", function (self)
        if not isClassic then
            self:SetBackdropColor(self.baseBg[1], self.baseBg[2], self.baseBg[3], self.baseBg[4])
        end
        if GameTooltip:IsOwned(self) then
            GameTooltip:Hide()
        end
    end)
    row:SetScript("OnMouseUp", function (self, button)
        if button == "RightButton" and self.data then
            local ids = {}
            if self.data.outputID then
                table.insert(ids, self.data.outputID)
            end
            for _, m in ipairs(self.data.matDetails) do
                if m.itemID and not m.isBoP and not m.isVendor then
                    table.insert(ids, m.itemID)
                end
            end
            checkSpecificItemIDs(ids)
        end
    end)

    row.queueBtn:SetScript("OnClick", function ()
        local d = row.data
        if not d then
            return
        end
        local mult = math.max(1, profCraftQty or 1)
        ns.Prof.addToQueue(d.profName or (CraftBasketDB.lastProfession or "Alchemy"), d.recipe.name, mult)
    end)

    row.addBtn:SetScript("OnClick", function ()
        local d = row.data
        if not d then
            return
        end
        local mult = math.max(1, profCraftQty or 1)
        local items, bopLines, skippedOwned, expandedCount = buildRecipeMatItems(d, mult)
        for _, it in ipairs(items) do
            addItem(it.itemID, it.qty)
        end
        if #items > 0 then
            local msg = "CraftBasket: Added mats for " .. mult .. "x " .. d.recipe.name .. " to Shopping List."
            if expandedCount > 0 then
                msg = msg .. " (Expanded " .. expandedCount .. " sub-craft)"
            end
            if skippedOwned > 0 then
                msg = msg .. " (Skipped " .. skippedOwned .. " owned)"
            end
            print(msg)
        elseif skippedOwned > 0 and #bopLines == 0 then
            print("CraftBasket: You already have all materials in bags/bank for " .. mult .. "x " .. d.recipe.name .. "!")
        end
        if #bopLines > 0 then
            CraftBasketDB.pendingBoP[d.recipe.name] = bopLines
            StaticPopup_Show("CRAFTBASKET_MISSING_BOP", d.recipe.name .. ":\n  - " .. table.concat(bopLines, "\n  - "))
        end
    end)

    row.loadBtn:SetScript("OnClick", function ()
        local d = row.data
        if not d then
            return
        end
        local mult = math.max(1, profCraftQty or 1)
        local items, bopLines, skippedOwned, expandedCount = buildRecipeMatItems(d, mult)
        if #items == 0 and #bopLines == 0 then
            if skippedOwned > 0 then
                print("CraftBasket: You already have all materials in bags/bank for " .. mult .. "x " .. d.recipe.name .. "!")
            else
                print("CraftBasket: No Auction House materials found yet for " .. d.recipe.name .. ".")
            end
            return
        end
        local bopMap = #bopLines > 0 and { [d.recipe.name] = bopLines } or {}
        local label = mult .. "x " .. d.recipe.name .. (expandedCount > 0 and " (sub-crafted)" or "")
        if #CraftBasketDB.list > 0 then
            StaticPopup_Show("CRAFTBASKET_LOAD_RECIPE", label, nil, { items = items, bopMap = bopMap, label = label })
        else
            CraftBasketDB.list = items
            CraftBasketDB.pendingBoP = bopMap
            refreshList()
            ShowTab(1)
            print("CraftBasket: Loaded mats for " .. label .. " into Shopping List.")
            if next(bopMap) then
                StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines(bopMap))
            end
        end
    end)

    profRows[index] = row
    return row
end

function refreshProfessions (onlyIfShown)
    if onlyIfShown and not professionPanel:IsShown() then
        return
    end
    local contentW = math.floor(profScroll:GetWidth() or 0)
    if contentW < 200 then
        contentW = rowWidth
    end
    profContent:SetWidth(contentW)
    ns.Prof.updateQueueButton()

    local learnedProfs = getLearnedProfessions()
    local nameIndex = buildNameIndex()
    local ahCut = CraftBasketDB.profAhCut
    local recipeIndex = buildRecipeIndex(learnedProfs)

    if ns.Prof.queueMode then
        profHeader:Hide()
        ns.Prof.queueBar:Show()
        for idx = 1, #profRows do
            profRows[idx]:Hide()
        end
        local totalCost, totalProfit, missingCost = 0, 0, 0
        for idx, q in ipairs(CraftBasketDB.profQueue) do
            local row = ns.Prof.queueRows[idx] or ns.Prof.createQueueRow(idx)
            row:SetWidth(contentW)
            row.qIndex = idx
            local entry = recipeIndex[q.name:lower()]
            local eval = entry and evaluateRecipe(entry.recipe, nameIndex, ahCut, recipeIndex, learnedProfs, {}, 0) or nil
            row.icon:SetTexture((eval and eval.outputID) and C_Item.GetItemIconByID(eval.outputID) or "Interface\\Icons\\INV_Misc_QuestionMark")
            row.name:SetText(q.qty .. "x " .. q.name)
            row.name:SetTextColor(0.90, 0.92, 0.96)
            if eval and eval.matCost then
                local c = eval.matCost * q.qty
                totalCost = totalCost + c
                row.cost:SetText(formatCompactCopper(c, false))
            else
                missingCost = missingCost + 1
                row.cost:SetText("|cff7c8294?|r")
            end
            if eval and eval.profit ~= nil then
                local p = eval.profit * q.qty
                totalProfit = totalProfit + p
                row.profit:SetText(formatCompactCopper(p, true))
            else
                row.profit:SetText("|cff7c8294?|r")
            end
            row:Show()
        end
        for idx = #CraftBasketDB.profQueue + 1, #ns.Prof.queueRows do
            ns.Prof.queueRows[idx]:Hide()
        end
        profContent:SetHeight(math.max(1, #CraftBasketDB.profQueue * profRowHeight))
        ns.Prof.queueTitle:SetText("Craft Queue (" .. #CraftBasketDB.profQueue .. ")")
        if #CraftBasketDB.profQueue == 0 then
            profStatusLabel:SetText("Queue empty — click Q on recipes")
        else
            local st = "Cost: " .. formatCompactCopper(totalCost, false) .. " | Profit: " .. formatCompactCopper(totalProfit, true)
            if missingCost > 0 then
                st = st .. " (" .. missingCost .. " ?)"
            end
            profStatusLabel:SetText(st)
        end
        return
    end

    profHeader:Show()
    ns.Prof.queueBar:Hide()
    for idx = 1, #ns.Prof.queueRows do
        ns.Prof.queueRows[idx]:Hide()
    end

    local profName = getActiveProfession(learnedProfs)
    profDropBtn:SetText(profName)
    local raw = getMergedRecipesForProf(profName)
    local filter = strtrim(profSearchBox:GetText() or ""):lower()

    local list = {}
    local totalCount = #raw
    local profitableCount = 0
    local isProfLearned = learnedProfs[profName]
    local knownSet = isProfLearned and getKnownRecipesForProf(profName) or nil
    local hasKnownScan = knownSet and next(knownSet) ~= nil

    for _, recipe in ipairs(raw) do
        if filter == "" or nameMatches(recipe.name, filter) then
            local data = evaluateRecipe(recipe, nameIndex, ahCut, recipeIndex, learnedProfs, {}, 0)
            data.profName = profName
            if not isProfLearned then
                data.learnedState = "no_prof"
            elseif hasKnownScan then
                data.learnedState = knownSet[recipe.name:lower()] and "known" or "unknown"
            else
                data.learnedState = "unscanned"
            end
            if data.profit and data.profit > 0 then
                profitableCount = profitableCount + 1
            end
            local hideByProfit = profProfitOnly and not (data.profit and data.profit > 0)
            local hideByKnown = CraftBasketDB.profKnownOnly and (data.learnedState == "unknown" or data.learnedState == "no_prof")
            if not hideByProfit and not hideByKnown then
                table.insert(list, data)
            end
        end
    end
    ns.Prof.lastList = list

    table.sort(list, function (a, b)
        local aLearned = (a.learnedState ~= "unknown" and a.learnedState ~= "no_prof")
        local bLearned = (b.learnedState ~= "unknown" and b.learnedState ~= "no_prof")
        if aLearned ~= bLearned then
            return aLearned
        end
        if profSortMode == "profit" then
            if (a.profit ~= nil) ~= (b.profit ~= nil) then
                return a.profit ~= nil
            end
            if a.profit and b.profit and a.profit ~= b.profit then
                return a.profit > b.profit
            end
        elseif profSortMode == "roi" then
            if (a.roi ~= nil) ~= (b.roi ~= nil) then
                return a.roi ~= nil
            end
            if a.roi and b.roi and a.roi ~= b.roi then
                return a.roi > b.roi
            end
        elseif profSortMode == "cost" then
            if (a.matCost ~= nil) ~= (b.matCost ~= nil) then
                return a.matCost ~= nil
            end
            if a.matCost and b.matCost and a.matCost ~= b.matCost then
                return a.matCost < b.matCost
            end
        elseif profSortMode == "cat" then
            local ac = a.recipe.category or "zzz"
            local bc = b.recipe.category or "zzz"
            if ac ~= bc then
                return ac < bc
            end
        end
        return a.recipe.name < b.recipe.name
    end)

    local mult = math.max(1, profCraftQty or 1)
    for idx, data in ipairs(list) do
        local row = profRows[idx] or createProfRow(idx)
        row:SetWidth(contentW)
        local isDimmed = (data.learnedState == "no_prof" or data.learnedState == "unknown")
        row.data = data
        row.icon:SetTexture(data.outputID and C_Item.GetItemIconByID(data.outputID) or "Interface\\Icons\\INV_Misc_QuestionMark")
        row.icon:SetDesaturated(isDimmed)
        row.icon:SetAlpha(isDimmed and 0.45 or 1)
        local totalYield = data.outputQty * mult
        local dot = (not isDimmed) and ns.Prof.difficultyDot(data.recipe.difficulty) or ""
        local vsBadge = (data.vendorProfit and data.vendorProfit > 0) and " |cff4ade80[VS]|r" or ""
        row.name:SetText(dot .. data.recipe.name .. (totalYield > 1 and (" x" .. totalYield) or "") .. vsBadge)
        if isDimmed then
            row.name:SetTextColor(0.45, 0.48, 0.54)
        elseif not isClassic then
            local q = data.outputID and C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(data.outputID)
            if q and C_Item.GetItemQualityColor then
                row.name:SetTextColor(C_Item.GetItemQualityColor(q))
            else
                row.name:SetTextColor(0.90, 0.92, 0.96)
            end
        else
            row.name:SetTextColor(1, 0.82, 0)
        end
        if data.matCost then
            row.cost:SetText(formatCompactCopper(data.matCost * mult, false))
        elseif data.partialCost > 0 then
            row.cost:SetText("|cff7c8294~|r" .. formatCompactCopper(data.partialCost * mult, false))
        else
            row.cost:SetText("|cff7c8294?|r")
        end
        row.sell:SetText(data.netSell and formatCompactCopper(data.netSell * mult, false) or "|cff7c8294?|r")
        row.profit:SetText(formatCompactCopper(data.profit and (data.profit * mult) or nil, true))
        row.cost:SetAlpha(isDimmed and 0.55 or 1)
        row.sell:SetAlpha(isDimmed and 0.55 or 1)
        row.profit:SetAlpha(isDimmed and 0.55 or 1)
        row.addBtn:SetStyle((not isDimmed and data.profit and data.profit > 0) and "primary" or "default")
        row:Show()
    end
    for idx = #list + 1, #profRows do
        profRows[idx]:Hide()
    end
    profContent:SetHeight(math.max(1, #list * profRowHeight))
    local statusText = profitableCount .. "/" .. totalCount .. " prof."
    if not isProfLearned then
        statusText = statusText .. " (unlearned)"
    elseif not hasKnownScan then
        statusText = statusText .. " (open once)"
    end
    profStatusLabel:SetText(statusText)
end

ns.Prof.checkMissingBtn:SetScript("OnClick", function ()
    local list = ns.Prof.lastList or {}
    local ids, seen = {}, {}
    for _, data in ipairs(list) do
        if data.outputID and not getPrice(data.outputID) and not seen[data.outputID] then
            seen[data.outputID] = true
            table.insert(ids, data.outputID)
        end
        for _, m in ipairs(data.matDetails) do
            if m.itemID and not m.isBoP and not m.isVendor and not getPrice(m.itemID) and not seen[m.itemID] then
                seen[m.itemID] = true
                table.insert(ids, m.itemID)
            end
        end
    end
    if #ids == 0 then
        print("CraftBasket: All prices for this profession view are already known.")
        return
    end
    checkSpecificItemIDs(ids)
end)

ns.Prof.queueToggleBtn:SetScript("OnClick", function ()
    ns.Prof.queueMode = not ns.Prof.queueMode
    refreshProfessions()
end)

ns.Prof.queueClearBtn:SetScript("OnClick", function ()
    CraftBasketDB.profQueue = {}
    ns.Prof.updateQueueButton()
    refreshProfessions()
end)

ns.Prof.queueAddBtn:SetScript("OnClick", function ()
    if #CraftBasketDB.profQueue == 0 then
        return
    end
    local items, bopMap, skippedOwned, expandedCount = ns.Prof.buildQueueCombined()
    for _, it in ipairs(items) do
        addItem(it.itemID, it.qty)
    end
    if #items > 0 then
        local msg = "CraftBasket: Added combined mats for " .. #CraftBasketDB.profQueue .. " queued recipe(s)."
        if expandedCount > 0 then
            msg = msg .. " (Expanded " .. expandedCount .. " sub-craft)"
        end
        if skippedOwned > 0 then
            msg = msg .. " (Skipped " .. skippedOwned .. " owned)"
        end
        print(msg)
    elseif skippedOwned > 0 and not next(bopMap) then
        print("CraftBasket: You already own all materials for your Craft Queue!")
    end
    if next(bopMap) then
        for k, v in pairs(bopMap) do
            CraftBasketDB.pendingBoP[k] = v
        end
        StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines(bopMap))
    end
end)

ns.Prof.queueLoadBtn:SetScript("OnClick", function ()
    if #CraftBasketDB.profQueue == 0 then
        return
    end
    local items, bopMap, skippedOwned = ns.Prof.buildQueueCombined()
    if #items == 0 and not next(bopMap) then
        if skippedOwned > 0 then
            print("CraftBasket: You already own all materials for your Craft Queue!")
        else
            print("CraftBasket: No Auction House materials found for your Craft Queue.")
        end
        return
    end
    local label = #CraftBasketDB.profQueue .. " queued recipe(s)"
    if #CraftBasketDB.list > 0 then
        StaticPopup_Show("CRAFTBASKET_LOAD_RECIPE", label, nil, { items = items, bopMap = bopMap, label = label })
    else
        CraftBasketDB.list = items
        CraftBasketDB.pendingBoP = bopMap
        refreshList()
        ShowTab(1)
        print("CraftBasket: Loaded mats for " .. label .. " into Shopping List.")
        if next(bopMap) then
            StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines(bopMap))
        end
    end
end)

profSearchBox:HookScript("OnTextChanged", function ()
    refreshProfessions()
end)
profSearchBox:SetScript("OnEscapePressed", function (self) self:ClearFocus() end)

profSortBtn:SetScript("OnClick", function ()
    if profSortMode == "profit" then
        profSortMode = "roi"
        profSortBtn:SetText("Sort: ROI%")
    elseif profSortMode == "roi" then
        profSortMode = "cost"
        profSortBtn:SetText("Sort: Cost")
    elseif profSortMode == "cost" then
        profSortMode = "cat"
        profSortBtn:SetText("Sort: Cat")
    elseif profSortMode == "cat" then
        profSortMode = "name"
        profSortBtn:SetText("Sort: Name")
    else
        profSortMode = "profit"
        profSortBtn:SetText("Sort: Profit")
    end
    refreshProfessions()
end)

profCutBtn:SetScript("OnClick", function ()
    CraftBasketDB.profAhCut = not CraftBasketDB.profAhCut
    profCutBtn:SetText(CraftBasketDB.profAhCut and "Cut: 5%" or "Cut: Off")
    profCutBtn:SetStyle(CraftBasketDB.profAhCut and "active" or "default")
    refreshProfessions()
end)

profProfitBtn:SetScript("OnClick", function ()
    profProfitOnly = not profProfitOnly
    profProfitBtn:SetText(profProfitOnly and "Profit: On" or "Profit Only")
    profProfitBtn:SetStyle(profProfitOnly and "active" or "default")
    refreshProfessions()
end)

professionPanel:SetScript("OnShow", refreshProfessions)
professionPanel:SetScript("OnHide", function ()
    profMenu:Hide()
end)

local savedPanel = CreateFrame("Frame", nil, mainFrame)
savedPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, isClassic and -30 or -64)
savedPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)

local enchantsPanel = CreateFrame("Frame", nil, mainFrame)
enchantsPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, isClassic and -30 or -64)
enchantsPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
enchantsPanel:Hide()

local listNameBox
local saveButton = createFlatButton(savedPanel, isClassic and 70 or 64, 22, "Save", "primary")
if isClassic then
    local savedLabel = savedPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    savedLabel:SetPoint("LEFT", savedPanel, "TOPLEFT", 5, -12)
    savedLabel:SetText("Saved Lists")
    saveButton:SetPoint("RIGHT", savedPanel, "TOPRIGHT", -4, -12)
    listNameBox = createFlatInput(savedPanel, 20, "Enter a name for your list")
    listNameBox:SetPoint("LEFT", savedLabel, "RIGHT", 12, 0)
    listNameBox:SetPoint("RIGHT", saveButton, "LEFT", -8, 0)
else
    saveButton:SetPoint("TOPRIGHT", savedPanel, "TOPRIGHT", 0, 0)
    listNameBox = createFlatInput(savedPanel, 22, "Enter a name for your list")
    listNameBox:SetPoint("TOPLEFT", savedPanel, "TOPLEFT", 0, 0)
    listNameBox:SetPoint("RIGHT", saveButton, "LEFT", -6, 0)
end

StaticPopupDialogs["CRAFTBASKET_OVERWRITE_LIST"] = {
    text = "You already have a saved list called \"%s\". Save over it?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function (self, data)
        saveList(data)
        listNameBox:SetText("")
        listNameBox:ClearFocus()
        print("CraftBasket: Saved list:", data)
    end
}

saveButton:SetScript("OnClick", function (self)
    local name = listNameBox:GetText()
    if name ~= "" then 
        if CraftBasketDB.savedLists[name] then
            StaticPopup_Show("CRAFTBASKET_OVERWRITE_LIST", name, nil, name)
        else
            saveList(name)
            listNameBox:SetText("")
            listNameBox:ClearFocus()
            print("CraftBasket: Saved list:", name)
        end
    else
        print("CraftBasket: Type a name for the list first")
    end
end)

if isClassic then
    local title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    title:SetPoint("TOPLEFT", mainFrame.TitleBg, "TOPLEFT", 5, -3)
    title:SetText("CraftBasket")

    local tabButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
    tabButton:SetPoint("TOP", mainFrame, "TOP", 30, -2)
    tabButton:SetSize(120, 18)
    tabButton:SetText("Professions")

    function ShowTab (tabNumber)
        listPanel:SetShown(tabNumber == 1)
        professionPanel:SetShown(tabNumber == 2)
        savedPanel:SetShown(tabNumber == 3)
        enchantsPanel:SetShown(tabNumber == 4)
        if tabNumber == 1 then
            tabButton:SetText("Professions")
        else
            tabButton:SetText("Shopping List")
        end
    end
    tabButton:SetScript("OnClick", function ()
        if listPanel:IsShown() then
            ShowTab(2)
        else
            ShowTab(1)
        end
    end)

    local savedListsButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
    savedListsButton:SetSize(90, 22)
    savedListsButton:SetPoint("BOTTOMLEFT", listPanel, "BOTTOMLEFT", 4, 4)
    savedListsButton:SetText("Saved Lists")
    savedListsButton:SetScript("OnClick", function ()
        ShowTab(3)
        if not CraftBasketDB.seenSavedHelp then
            CraftBasketDB.seenSavedHelp = true
            StaticPopup_Show("CRAFTBASKET_SAVED_HELP")
        end
    end)
    addViewedButton:SetPoint("LEFT", savedListsButton, "RIGHT", 4, 0)

    local enchantsButton = createFlatButton(mainFrame, 70, 18, "Enchants")
    enchantsButton:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 92, -2)
    enchantsButton:SetScript("OnClick", function ()
        if enchantsPanel:IsShown() then
            ShowTab(1)
        else
            ShowTab(4)
        end
    end)

    local themeButton = createFlatButton(mainFrame, 92, 18, "Theme: Classic")
    themeButton:SetPoint("LEFT", enchantsButton, "RIGHT", 4, 0)
    themeButton:SetScript("OnClick", function ()
        switchTheme()
    end)
else
    local title = headerBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", headerBar, "LEFT", 10, 0)
    title:SetTextColor(0.898, 0.722, 0.294)
    title:SetText("CraftBasket")

    local version = headerBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    version:SetPoint("LEFT", title, "RIGHT", 6, 0)
    version:SetText("v1.5")

    local function createTabButton (parent, text, width)
        local tab = CreateFrame("Button", nil, parent)
        tab:SetSize(width, 26)
        tab.label = tab:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        tab.label:SetPoint("CENTER")
        tab.label:SetText(text)
        tab.line = tab:CreateTexture(nil, "OVERLAY")
        tab.line:SetHeight(2)
        tab.line:SetPoint("BOTTOMLEFT", tab, "BOTTOMLEFT", 6, 0)
        tab.line:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -6, 0)
        tab.line:SetColorTexture(0.898, 0.722, 0.294, 1)
        tab.line:Hide()
        return tab
    end

    local tabShopping = createTabButton(tabBar, "Shopping List", 86)
    tabShopping:SetPoint("LEFT", tabBar, "LEFT", 6, 0)
    local tabSaved = createTabButton(tabBar, "Saved Lists", 78)
    tabSaved:SetPoint("LEFT", tabShopping, "RIGHT", 2, 0)
    local tabProfessions = createTabButton(tabBar, "Professions", 74)
    tabProfessions:SetPoint("LEFT", tabSaved, "RIGHT", 2, 0)
    local tabEnchants = createTabButton(tabBar, "Enchants", 66)
    tabEnchants:SetPoint("LEFT", tabProfessions, "RIGHT", 2, 0)

    local themeButton = createFlatButton(tabBar, 90, 20, "Theme: Modern")
    themeButton:SetPoint("RIGHT", tabBar, "RIGHT", -6, 0)
    themeButton:SetScript("OnClick", function ()
        switchTheme()
    end)

    local function setTabActive (tab, active)
        tab.line:SetShown(active)
        if active then
            tab.label:SetTextColor(0.898, 0.722, 0.294)
        else
            tab.label:SetTextColor(0.62, 0.66, 0.75)
        end
    end

    function ShowTab (tabNumber)
        listPanel:SetShown(tabNumber == 1)
        professionPanel:SetShown(tabNumber == 2)
        savedPanel:SetShown(tabNumber == 3)
        enchantsPanel:SetShown(tabNumber == 4)
        setTabActive(tabShopping, tabNumber == 1)
        setTabActive(tabProfessions, tabNumber == 2)
        setTabActive(tabSaved, tabNumber == 3)
        setTabActive(tabEnchants, tabNumber == 4)
    end

    tabShopping:SetScript("OnClick", function () ShowTab(1) end)
    tabProfessions:SetScript("OnClick", function () ShowTab(2) end)
    tabSaved:SetScript("OnClick", function ()
        ShowTab(3)
        if not CraftBasketDB.seenSavedHelp then
            CraftBasketDB.seenSavedHelp = true
            StaticPopup_Show("CRAFTBASKET_SAVED_HELP")
        end
    end)
    tabEnchants:SetScript("OnClick", function () ShowTab(4) end)
end

StaticPopupDialogs["CRAFTBASKET_SAVED_HELP"] = {
    text = "Saved Lists\n\n" ..
        "Save: type a name at the top and click Save to keep a copy of your shopping list.\n\n" ..
        "Load: replaces your shopping list with the saved one. It asks first if your shopping list has items on it.\n\n" ..
        "Auto: loads that list every time you open the Auction House, replacing what's on your shopping list. Click it again to turn it off.\n\n" ..
        "Export: gives you text to copy, for Auctionator or for another CraftBasket player.",
    button1 = "Got it",
    timeout = 0,
    hideOnEscape = true
}

addViewedButton:SetScript("OnClick", function (self)
    local buyPage = AuctionHouseFrame.CommoditiesBuyFrame
    if buyPage and buyPage:IsShown() then
        local itemID = buyPage:GetItemID()
        addItem(itemID)
    else
        print("CraftBasket: Open an item's buy page first")
    end
end)

-- Buying. The game only starts a purchase from a click, so each click buys one item
local buying -- The item you're buying right now, or nil
local skipped = {} -- Items Buy Next has passed over, stored by item ID
local forSale = {} -- How many there are, if that's fewer than you need. Stored by item ID
local buyAll -- While Buy All is running: the most each item may cost without asking, stored by item ID
local skipItem

local buyButton = createFlatButton(isClassic and listPanel or footerBar, isClassic and 76 or 74, isClassic and 22 or 24, "Buy Next")
buyButton:SetPoint("BOTTOMRIGHT", isClassic and listPanel or footerBar, "BOTTOMRIGHT", isClassic and -4 or -8, isClassic and 4 or 8)
local buyAllButton = createFlatButton(isClassic and listPanel or footerBar, 70, isClassic and 22 or 24, "Buy All", "primary")
buyAllButton:SetPoint("RIGHT", buyButton, "LEFT", isClassic and -4 or -6, 0)

local function nextToBuy ()
    for index, item in ipairs(CraftBasketDB.list) do
        if not skipped[item.itemID] then
            return item
        end
    end
end
local function stopBuying ()
    buying = nil
    buyButton:SetEnabled(true)
    buyAllButton:SetEnabled(true)
    StaticPopup_Hide("CRAFTBASKET_BUY_ITEM")
    if buyAll and not nextToBuy() then
        buyAll = nil
        print("CraftBasket: Buy All is done. Items still on your list:", #CraftBasketDB.list)
        if CraftBasketDB.pendingBoP and next(CraftBasketDB.pendingBoP) then
            local lines = {}
            for enchantName, bopList in pairs(CraftBasketDB.pendingBoP) do
                table.insert(lines, enchantName .. ":\n  - " .. table.concat(bopList, "\n  - "))
            end
            table.sort(lines)
            CraftBasketDB.pendingBoP = {}
            StaticPopup_Show("CRAFTBASKET_MISSING_BOP", table.concat(lines, "\n\n"))
        end
    end
    if buyAll then
        local left = 0
        for index, item in ipairs(CraftBasketDB.list) do
            if not skipped[item.itemID] then
                left = left + 1
            end
        end
        buyAllButton:SetText("Buy (" .. left .. ")") -- How many clicks are left
    else
        buyAllButton:SetText("Buy All")
    end
end
-- Only call this from a click. auto is true for Buy All, which doesn't ask about every item
local function startBuying (auto)
    local item = nextToBuy()
    local fromTop = not item
    if fromTop then -- Everything left was skipped, so start from the top again
        skipped = {}
        item = nextToBuy()
    end
    if not item then
        print("CraftBasket: Your list is empty")
        return
    end
    local name = C_Item.GetItemNameByID(item.itemID) or item.itemID
    local limit = forSale[item.itemID]
    local qty = math.min(item.qty, limit or item.qty)
    forSale[item.itemID] = nil
    local thisBuy = {itemID = item.itemID, qty = qty, name = name, limit = limit, auto = auto}
    buying = thisBuy
    -- This has to come before the button changes, or the game blocks it
    C_AuctionHouse.StartCommoditiesPurchase(thisBuy.itemID, thisBuy.qty)
    buyButton:SetEnabled(false) -- Grey until this one is done
    buyAllButton:SetEnabled(false)
    if fromTop and #CraftBasketDB.list > 1 then
        print("CraftBasket: Starting from the top of your list again")
    end
    C_Timer.After(10, function ()
        if buying == thisBuy and not thisBuy.answered then
            skipItem("No answer for")
        end
    end)
end
buyButton:SetScript("OnClick", function (self)
    startBuying(false)
end)

StaticPopupDialogs["CRAFTBASKET_BUY_ALL"] = {
    text = "Buy everything on your list for about %s?\n\n" ..
        "The game allows one item per click, so Yes buys the first one. Then keep clicking the Buy button for the rest.\n\n" ..
        "It only asks again if an item has no price, or costs over 1.5 times what your list says.",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function (self)
        if buying then
            return
        end
        skipped = {}
        buyAll = {}
        for index, item in ipairs(CraftBasketDB.list) do
            local cost = itemCost(item)
            buyAll[item.itemID] = cost and cost * 1.5
        end
        startBuying(true)
    end
}
buyAllButton:SetScript("OnClick", function (self)
    if buyAll and nextToBuy() then
        startBuying(true)
    elseif #CraftBasketDB.list == 0 then
        print("CraftBasket: Your list is empty")
    else
        local total, missing = listTotal()
        local cost = C_CurrencyInfo.GetCoinTextureString(total)
        if missing > 0 then
            cost = cost .. " (plus " .. missing .. " without a price)"
        end
        StaticPopup_Show("CRAFTBASKET_BUY_ALL", cost)
    end
end)

-- There weren't enough, so ask how many there are. The answer goes to readForSale
local function findForSale ()
    local thisBuy = buying
    thisBuy.answered = true
    thisBuy.looking = true
    StaticPopup_Hide("CRAFTBASKET_BUY_ITEM")
    C_AuctionHouse.SendSearchQuery(C_AuctionHouse.MakeItemKey(thisBuy.itemID), priceSort, false)
    C_Timer.After(10, function ()
        if buying == thisBuy and thisBuy.looking then
            skipItem("Couldn't buy")
        end
    end)
end
local function readForSale ()
    local count = 0
    for index = 1, C_AuctionHouse.GetNumCommoditySearchResults(buying.itemID) do
        local result = C_AuctionHouse.GetCommoditySearchResultInfo(buying.itemID, index)
        if result then
            count = count + result.quantity - result.numOwnerItems -- You can't buy your own
        end
    end
    if count < buying.qty and not C_AuctionHouse.HasFullCommoditySearchResults(buying.itemID) then
        C_AuctionHouse.RequestMoreCommoditySearchResults(buying.itemID)
        return
    end
    if count == 0 then
        skipItem("None for sale:")
    elseif count >= buying.qty then
        skipItem("Couldn't buy")
    else
        forSale[buying.itemID] = count
        print("CraftBasket: Only", count, "of", buying.qty, buying.name, "for sale. Click", buying.auto and "Buy" or "Buy Next", "to buy those")
        stopBuying()
    end
end

local buyWatcher = CreateFrame("Frame")
buyWatcher:RegisterEvent("COMMODITY_PRICE_UPDATED") -- The final price came in
buyWatcher:RegisterEvent("COMMODITY_PRICE_UNAVAILABLE") -- There aren't enough for sale
buyWatcher:RegisterEvent("COMMODITY_PURCHASE_SUCCEEDED") -- You bought it
buyWatcher:RegisterEvent("COMMODITY_PURCHASE_FAILED") -- You didn't
buyWatcher:RegisterEvent("COMMODITY_SEARCH_RESULTS_UPDATED") -- The listings findForSale asked for
buyWatcher:RegisterEvent("COMMODITY_SEARCH_RESULTS_ADDED") -- More of them
buyWatcher:SetScript("OnEvent", function (self, event, priceOne, priceTwo)
    if not buying then
        return -- You're buying something on the Auction House's own page
    end
    if event == "COMMODITY_SEARCH_RESULTS_UPDATED" or event == "COMMODITY_SEARCH_RESULTS_ADDED" then
        if buying.looking and priceOne == buying.itemID then -- These two events bring an item ID, not a price
            readForSale()
        end
    elseif event == "COMMODITY_PRICE_UPDATED" then
        if buying.confirmed then
            return -- Already being bought
        end
        buying.answered = true
        if priceTwo > GetMoney() then
            skipItem("Not enough gold for purchase")
            return
        end
        local what = buying.qty .. " " .. buying.name
        local cost = C_CurrencyInfo.GetCoinTextureString(priceTwo) .. "?"
        local price = getPrice(buying.itemID)
        local tooMuch = price and priceTwo > price * buying.qty * 1.5 -- Half as much again, or more
        local most = buyAll and buyAll[buying.itemID] -- What you said yes to in Buy All
        if buying.auto and most and priceTwo <= most and not tooMuch then
            local thisBuy = buying
            thisBuy.confirmed = true
            C_Timer.After(0.5, function () -- The Auction House needs a moment between the two steps
                if buying == thisBuy and AuctionHouseFrame:IsShown() then
                    C_AuctionHouse.ConfirmCommoditiesPurchase(thisBuy.itemID, thisBuy.qty)
                end
            end)
            return
        end
        if tooMuch then
            cost = cost .. "\n\n|cffff4040Careful, that's a lot more than your list says:|r " .. C_CurrencyInfo.GetCoinTextureString(price * buying.qty)
        end
        StaticPopup_Show("CRAFTBASKET_BUY_ITEM", what, cost)
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
        print("CraftBasket: Bought", buying.qty, buying.name)
        rememberName(buying.itemID) -- So you can add it again by name
        local index = findItem(buying.itemID)
        local left = index and CraftBasketDB.list[index].qty - buying.qty or 0
        if left > 0 then -- There weren't enough, so keep the rest on the list
            setQty(buying.itemID, left)
            skipped[buying.itemID] = true
        else
            removeItem(buying.itemID)
        end
        stopBuying()
    elseif buying.confirmed then
        skipItem("Couldn't buy")
    elseif not buying.looking then
        findForSale()
    end
end)

StaticPopupDialogs["CRAFTBASKET_BUY_ITEM"] = {
    text = "Buy %s for %s", -- The question mark comes with the price, so a warning can go after it
    button1 = "Yes",
    button2 = "No",
    button3 = "Skip",
    timeout = 0,
    hideOnEscape = true,
    noCancelOnReuse = true,
    OnAccept = function (self)
        buying.confirmed = true
        C_AuctionHouse.ConfirmCommoditiesPurchase(buying.itemID, buying.qty)
    end,
    OnCancel = function (self) -- No stays on this item, so Buy Next asks for it again
        print("CraftBasket: Still on", buying.name .. ". Change the amount if you want, then click Buy Next to try again")
        forSale[buying.itemID] = buying.limit -- Still only this many for sale
        buyAll = nil -- No also ends Buy All
        stopBuying()
    end,
    OnAlt = function (self) -- The third button, Skip
        skipItem("Skipped")
    end
}

function skipItem (reason)
    print("CraftBasket:", reason, buying.name)
    skipped[buying.itemID] = true
    if not buying.answered then -- Cancelling after the price came in shows "Internal auction error", so let that run out
        C_AuctionHouse.CancelCommoditiesPurchase()
    end
    stopBuying()
end

local savedBox = createBox(savedPanel, 0.063, 0.075, 0.102, 1, 0.176, 0.196, 0.251, 1)
savedBox:SetPoint("TOPLEFT", savedPanel, "TOPLEFT", isClassic and 4 or 0, isClassic and -30 or -28)
savedBox:SetPoint("BOTTOMRIGHT", savedPanel, "BOTTOMRIGHT", isClassic and -4 or 0, 30)

local tutorialButton = createFlatButton(savedPanel, isClassic and 150 or 130, 22, "See Tutorial Again")
tutorialButton:SetPoint("BOTTOMRIGHT", savedPanel, "BOTTOMRIGHT", isClassic and -4 or 0, isClassic and 4 or 0)
tutorialButton:SetScript("OnClick", function (self)
    StaticPopup_Show("CRAFTBASKET_SAVED_HELP")
end)

local savedScrollFrame = CreateFrame("ScrollFrame", nil, savedBox, "UIPanelScrollFrameTemplate")
savedScrollFrame:SetPoint("TOPLEFT", savedBox, "TOPLEFT", isClassic and 3 or 4, isClassic and -6 or -4)
savedScrollFrame:SetPoint("BOTTOMRIGHT", savedBox, "BOTTOMRIGHT", isClassic and -31 or -26, isClassic and 6 or 4)

local savedContent = CreateFrame("Frame", nil, savedScrollFrame)
savedContent:SetSize(rowWidth, 1)
savedScrollFrame:SetScrollChild(savedContent)

-- Exporting. The game doesn't let addons copy text for you, so this shows it selected, ready for Ctrl+C
local exportPanel = createBox(savedPanel, 0.063, 0.075, 0.102, 1, 0.176, 0.196, 0.251, 1)
exportPanel:SetAllPoints(savedBox) -- It takes the place of the saved lists
exportPanel:Hide()
local exportLabel = exportPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exportLabel:SetPoint("TOPLEFT", exportPanel, "TOPLEFT", 8, -10)
exportLabel:SetText("Press Ctrl+C to copy")
local exportDone = createFlatButton(exportPanel, 60, 22, "Done", "primary")
exportDone:SetPoint("TOPRIGHT", exportPanel, "TOPRIGHT", -6, -6)
local exportScroll = CreateFrame("ScrollFrame", nil, exportPanel, "UIPanelScrollFrameTemplate")
exportScroll:SetPoint("TOPLEFT", exportPanel, "TOPLEFT", 8, -34)
exportScroll:SetPoint("BOTTOMRIGHT", exportPanel, "BOTTOMRIGHT", isClassic and -31 or -28, 6)
local exportBox = CreateFrame("EditBox", nil, exportScroll)
exportBox:SetFontObject("ChatFontNormal")
exportBox:SetAutoFocus(false)
exportBox:SetWidth(isClassic and 520 or 440)
exportBox:SetMultiLine(true)
exportScroll:SetScrollChild(exportBox)

local function closeExport ()
    exportBox:ClearFocus()
    exportPanel:Hide()
    savedBox:Show()
end
exportDone:SetScript("OnClick", closeExport)
exportBox:SetScript("OnEscapePressed", closeExport)
savedPanel:SetScript("OnHide", closeExport)

-- Writes a saved list the way Auctionator does, so readNamedList and Auctionator can both read it
local function exportText (listName)
    local text = listName:gsub("%^", " ") -- A ^ would look like the start of an item
    for index, item in ipairs(CraftBasketDB.savedLists[listName]) do
        local name = C_Item.GetItemNameByID(item.itemID) or CraftBasketDB.names[item.itemID] or item.itemID
        text = text .. '^"' .. name .. '";;0;0;0;0;0;0;0;0;;#;;' .. item.qty
    end
    return text
end
local function showExport (names)
    local lines = {}
    for index, name in ipairs(names) do
        table.insert(lines, exportText(name))
    end
    savedBox:Hide()
    exportPanel:Show()
    exportBox:SetText(table.concat(lines, "\n"))
    exportBox:SetFocus()
    exportBox:HighlightText()
end

StaticPopupDialogs["CRAFTBASKET_DELETE_LIST"] = {
    text  = "Would you like to delete the current list: %s",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true, 
    OnAccept = function (self, data)
        deleteList(data)
    end
}

StaticPopupDialogs["CRAFTBASKET_REPLACE_LIST"] = {
    text = "Replace your current shopping list with \"%s\"?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function (self, data)
        loadList(data)
        ShowTab(1)
    end
}


local savedRowHeight = isClassic and 24 or 26
local savedRows = {}
local function createSavedRow (index)
    local row = CreateFrame("Frame", nil, savedContent, isClassic and nil or "BackdropTemplate")
    row:SetSize(rowWidth, savedRowHeight)
    row:SetPoint("TOPLEFT", savedContent, "TOPLEFT", 0, -(index - 1) * savedRowHeight)
    if not isClassic then
        row.baseBg = (index % 2 == 0) and {0.095, 0.110, 0.150, 0.9} or {0.078, 0.090, 0.125, 0.9}
        applyBackdrop(row, row.baseBg[1], row.baseBg[2], row.baseBg[3], row.baseBg[4], 0, 0, 0, 0)
    end
    row.name = row:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormal" or "GameFontNormalSmall")
    row.name:SetPoint("LEFT", row, "LEFT", isClassic and 5 or 8, 0)

    row.delete = createFlatButton(row, isClassic and 60 or 44, 20, isClassic and "Delete" or "Del")
    row.delete:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.delete:SetScript("OnClick", function (self)
        StaticPopup_Show("CRAFTBASKET_DELETE_LIST", row.listName, nil, row.listName)
    end)

    row.load = createFlatButton(row, isClassic and 60 or 46, 20, "Load", "primary")
    row.load:SetPoint("RIGHT", row.delete, "LEFT", -4, 0)
    row.load:SetScript("OnClick", function (self)
        if #CraftBasketDB.list > 0 then -- Ask first if you'd lose what's on your list
            StaticPopup_Show("CRAFTBASKET_REPLACE_LIST", row.listName, nil, row.listName)
        else
            loadList(row.listName)
            ShowTab(1)
        end
    end)

    row.export = createFlatButton(row, isClassic and 60 or 50, 20, "Export")
    row.export:SetPoint("RIGHT", row.load, "LEFT", -4, 0)
    row.export:SetScript("OnClick", function (self)
        showExport({row.listName})
    end)

    row.auto = createFlatButton(row, isClassic and 76 or 62, 20, "Auto: Off")
    row.auto:SetPoint("RIGHT", row.export, "LEFT", -4, 0)
    row.auto:SetScript("OnClick", function (self)
        if CraftBasketDB.autoList == row.listName then
            CraftBasketDB.autoList = nil
        else
            CraftBasketDB.autoList = row.listName -- Only one list can be the automatic one
        end
        refreshSavedLists()
    end)
    row.name:SetPoint("RIGHT", row.auto, "LEFT", -6, 0) -- Cuts off long names before the buttons
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    savedRows[index] = row
    return row
end

local function getSavedNames ()
    local names = {}
    for name, list in pairs(CraftBasketDB.savedLists) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

function refreshSavedLists ()
    local names = getSavedNames()
    for index, name in ipairs(names) do
        local row = savedRows[index] or createSavedRow(index)
        row.name:SetText(name)
        row.listName = name
        local isAuto = (CraftBasketDB.autoList == name)
        row.auto:SetText(isAuto and "Auto: On" or "Auto: Off")
        row.auto:SetStyle(isAuto and "active" or "default")
        row:Show()
    end
    for index = #names + 1, #savedRows do
        savedRows[index]:Hide()
    end
    savedContent:SetHeight(math.max(1, #names * savedRowHeight))
end
refreshSavedLists()

local exportAllButton = createFlatButton(savedPanel, isClassic and 90 or 86, 22, "Export All")
exportAllButton:SetPoint("BOTTOMLEFT", savedPanel, "BOTTOMLEFT", isClassic and 4 or 0, isClassic and 4 or 0)
exportAllButton:SetScript("OnClick", function (self)
    local names = getSavedNames()
    if #names == 0 then
        print("CraftBasket: You have no saved lists to export")
    else
        showExport(names)
    end
end)

local function AttachToAH ()
    mainFrame:SetParent(AuctionHouseFrame)
    mainFrame:SetFrameStrata("HIGH")
    mainFrame:ClearAllPoints()
    local width, height = AuctionHouseFrame:GetSize()
    if isClassic then
        mainFrame:SetSize(width * 0.75, height)
    else
        mainFrame:SetSize(math.min(520, math.floor(width * 0.62)), height)
    end
    mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
    AuctionHouseFrame:HookScript("OnShow", function (self)
        mainFrame:ClearAllPoints()
        mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
        buyAll = nil
        stopBuying() -- In case the last purchase never got an answer
        skipped = {}
        if CraftBasketDB.autoList then
            loadList(CraftBasketDB.autoList)
        end
        refreshList() -- Show the newest prices
        ShowTab(1)
        mainFrame:Show()
        C_Timer.After(1, function () -- Give the Auction House a moment to get ready
            if AuctionHouseFrame:IsShown() then
                startScan(true)
            end
        end)
    end)
    AuctionHouseFrame:HookScript("OnHide", function (self)
        StaticPopup_Hide("CRAFTBASKET_BUY_ITEM")
        StaticPopup_Hide("CRAFTBASKET_BUY_ALL")
        mainFrame:Hide()
    end)
end
EventUtil.ContinueOnAddOnLoaded("Blizzard_AuctionHouseUI", AttachToAH)


mainFrame:EnableMouse(true)
mainFrame:SetMovable(true)
mainFrame:RegisterForDrag("LeftButton")

mainFrame:SetScript("OnDragStart", function (self)
    self:StartMoving()
end)

mainFrame:SetScript("OnDragStop", function (self)
    self:StopMovingOrSizing()
    self:SetUserPlaced(false)
end)

mainFrame:Hide()
SLASH_CRAFTBASKET1 = "/cbasket"
SlashCmdList["CRAFTBASKET"] = function (msg)
    local arg = strtrim(msg or ""):lower()
    if arg == "theme" then
        switchTheme()
        return
    elseif arg == "classic" or arg == "modern" then
        switchTheme(arg)
        return
    end
    if not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then
        print("CraftBasket: Open the Auction House first.")
        return
    end
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
    end
end

table.insert(UISpecialFrames, "CraftBasketFrame")

local function hasCapstoneTalent (tabIndex)
    if not GetNumTalents or not GetTalentInfo then
        return false
    end
    local numTalents = GetNumTalents(tabIndex)
    if not numTalents or numTalents == 0 then
        return false
    end
    local maxTier = 0
    for j = 1, numTalents do
        local _, _, tier = GetTalentInfo(tabIndex, j)
        if type(tier) == "number" and tier > maxTier then
            maxTier = tier
        end
    end
    if maxTier == 0 then
        return false
    end
    for j = 1, numTalents do
        local _, _, tier, _, rank = GetTalentInfo(tabIndex, j)
        if tier == maxTier and type(rank) == "number" and rank > 0 then
            return true
        end
    end
    return false
end

local function detectPlayerSpecPresets (classToken)
    local tabMap = ns.SpecTabToPresets and ns.SpecTabToPresets[classToken]
    if not tabMap then
        return nil, nil
    end

    local bestTab, bestName, bestPoints = nil, nil, -1
    if GetNumTalentTabs and GetTalentTabInfo then
        for i = 1, GetNumTalentTabs() do
            local a, b, c, _, e = GetTalentTabInfo(i)
            local tabName, pointsSpent
            if type(a) == "number" then
                tabName = b
                pointsSpent = e
            else
                tabName = a
                pointsSpent = c
            end
            if type(pointsSpent) == "number" and (pointsSpent >= 21 or hasCapstoneTalent(i)) then
                if pointsSpent > bestPoints then
                    bestPoints = pointsSpent
                    bestTab = i
                    bestName = tabName
                end
            end
        end
    end

    if not bestTab and (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization or GetSpecialization) then
        local specIndex = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization and C_SpecializationInfo.GetSpecialization() or GetSpecialization()
        if specIndex and specIndex >= 1 and specIndex <= 4 then
            if classToken == "DRUID" then
                if specIndex == 1 then
                    bestTab, bestName = 1, "Balance"
                elseif specIndex == 2 then
                    return "Feral Cat", { ["Druid - Feral Cat"] = true }
                elseif specIndex == 3 then
                    return "Feral Bear", { ["Druid - Feral Bear"] = true }
                elseif specIndex == 4 then
                    bestTab, bestName = 3, "Restoration"
                end
            else
                bestTab = specIndex
                if C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo then
                    local _, sName = C_SpecializationInfo.GetSpecializationInfo(specIndex)
                    bestName = sName
                elseif GetSpecializationInfo then
                    local _, sName = GetSpecializationInfo(specIndex)
                    bestName = sName
                end
            end
        end
    end

    if bestTab and tabMap[bestTab] then
        local allowed = {}
        for _, presetName in ipairs(tabMap[bestTab]) do
            allowed[presetName] = true
        end
        return bestName, allowed
    end
    return nil, nil
end

local function importConsumablePresets (classToken, allowedNames, setAuto)
    if not ns.ConsumablePresets then
        return
    end
    local count = 0
    local firstImportedName = nil
    local classes = {}
    if classToken and ns.ConsumablePresets[classToken] then
        table.insert(classes, classToken)
    else
        for cls in pairs(ns.ConsumablePresets) do
            table.insert(classes, cls)
        end
        table.sort(classes)
    end
    for _, cls in ipairs(classes) do
        for _, preset in ipairs(ns.ConsumablePresets[cls]) do
            if not allowedNames or allowedNames[preset.name] then
                CraftBasketDB.savedLists[preset.name] = copyList(preset.items)
                if not firstImportedName then
                    firstImportedName = preset.name
                end
                for _, item in ipairs(preset.items) do
                    rememberName(item.itemID)
                    if not CraftBasketDB.names[item.itemID] and ns.ConsumablePresetNames and ns.ConsumablePresetNames[item.itemID] then
                        CraftBasketDB.names[item.itemID] = ns.ConsumablePresetNames[item.itemID]
                    end
                end
                count = count + 1
            end
        end
    end
    if setAuto and firstImportedName and (allowedNames or count == 1) then
        CraftBasketDB.autoList = firstImportedName
    end
    refreshSavedLists()
    print("CraftBasket: Imported " .. count .. " consumable list(s) into Saved Lists.")
    if setAuto and CraftBasketDB.autoList and CraftBasketDB.autoList == firstImportedName then
        print("CraftBasket: Auto-load enabled for " .. firstImportedName .. " when opening the Auction House.")
    end
end

StaticPopupDialogs["CRAFTBASKET_CHOOSE_THEME"] = {
    text = "Choose your CraftBasket UI style:\n\nModern (dark-slate) or Classic (Blizzard frame)?\n\nYou can change this anytime in Saved Lists or with /cbasket theme.",
    button1 = "Modern",
    button2 = "Classic",
    timeout = 0,
    whileDead = true,
    hideOnEscape = false,
    OnAccept = function (self, data)
        CraftBasketDB.chosenTheme = true
        CraftBasketDB.uiTheme = "modern"
        if isClassic then
            StaticPopup_Show("CRAFTBASKET_RELOAD_THEME", "Modern")
        elseif data and data.showPresets then
            data.showPresets()
        end
    end,
    OnCancel = function (self, data)
        CraftBasketDB.chosenTheme = true
        CraftBasketDB.uiTheme = "classic"
        if not isClassic then
            StaticPopup_Show("CRAFTBASKET_RELOAD_THEME", "Classic")
        elseif data and data.showPresets then
            data.showPresets()
        end
    end,
}

StaticPopupDialogs["CRAFTBASKET_CONSUMABLE_PRESETS"] = {
    text = "Welcome to CraftBasket!\n\nWould you like to use predetermined %s consumable lists (from wowsims/forever) in your Saved Lists?",
    button1 = "My Spec",
    button2 = "No",
    button3 = "All Classes",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function (self, data)
        CraftBasketDB.promptedChars[data.charKey] = true
        importConsumablePresets(data.classToken, data.allowedNames, true)
    end,
    OnCancel = function (self, data)
        CraftBasketDB.promptedChars[data.charKey] = true
    end,
    OnAlt = function (self, data)
        CraftBasketDB.promptedChars[data.charKey] = true
        importConsumablePresets(nil, nil, false)
    end,
}

local loginWatcher = CreateFrame("Frame")
loginWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
loginWatcher:SetScript("OnEvent", function (self)
    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    if not CraftBasketDB.promptedChars then
        CraftBasketDB.promptedChars = {}
    end
    local name = UnitName("player")
    local realm = GetRealmName()
    local charKey = (name and realm) and (name .. "-" .. realm) or nil
    local localizedClass, classToken = UnitClass("player")

    local function showPresetsIfNeeded ()
        if not charKey or CraftBasketDB.promptedChars[charKey] then
            return
        end
        if not classToken or not ns.ConsumablePresets or not ns.ConsumablePresets[classToken] then
            return
        end
        local specName, allowedNames = detectPlayerSpecPresets(classToken)
        local label = localizedClass or classToken
        if specName and allowedNames then
            label = label .. " (" .. specName .. ")"
            StaticPopupDialogs["CRAFTBASKET_CONSUMABLE_PRESETS"].button1 = "My Spec"
        else
            StaticPopupDialogs["CRAFTBASKET_CONSUMABLE_PRESETS"].button1 = "My Class"
        end
        StaticPopup_Show("CRAFTBASKET_CONSUMABLE_PRESETS", label, nil, {
            charKey = charKey,
            classToken = classToken,
            allowedNames = allowedNames,
        })
    end

    C_Timer.After(1, function ()
        if not CraftBasketDB.chosenTheme then
            StaticPopup_Show("CRAFTBASKET_CHOOSE_THEME", nil, nil, {
                showPresets = showPresetsIfNeeded,
            })
        else
            showPresetsIfNeeded()
        end
    end)
end)

-- Enchants window: per-slot dropdowns prioritized for the player's specialization
local function getActiveEnchantWeights ()
    local localizedClass, classToken = UnitClass("player")
    if not classToken or not ns.SpecEnchantWeights then
        return (localizedClass or "Unknown"), nil
    end
    local specName, allowedNames = detectPlayerSpecPresets(classToken)
    local label = localizedClass or classToken
    if specName and allowedNames then
        label = label .. " (" .. specName .. ")"
        local merged = {}
        local found = false
        for presetName in pairs(allowedNames) do
            local w = ns.SpecEnchantWeights[presetName]
            if w then
                found = true
                for stat, weight in pairs(w) do
                    merged[stat] = math.max(merged[stat] or 0, weight)
                end
            end
        end
        if found then
            return label, merged
        end
    end
    local fallbackName = ns.ClassEnchantFallback and ns.ClassEnchantFallback[classToken]
    return label, fallbackName and ns.SpecEnchantWeights[fallbackName] or nil
end

local function scoreEnchant (enchant, weights)
    if not weights or not enchant.stats then
        return 0
    end
    local score = 0
    for stat, val in pairs(enchant.stats) do
        local w = weights[stat]
        if w then
            score = score + val * w
        end
    end
    return score
end

local function getSortedEnchantsForSlot (slot, weights)
    local raw = ns.EnchantsBySlot and ns.EnchantsBySlot[slot] or {}
    local list = {}
    for _, e in ipairs(raw) do
        table.insert(list, {
            enchant = e,
            score = scoreEnchant(e, weights),
        })
    end
    table.sort(list, function (a, b)
        local aMatch = a.score > 0
        local bMatch = b.score > 0
        if aMatch ~= bMatch then
            return aMatch
        end
        if a.score ~= b.score then
            return a.score > b.score
        end
        if a.enchant.lvl ~= b.enchant.lvl then
            return a.enchant.lvl > b.enchant.lvl
        end
        return a.enchant.name < b.enchant.name
    end)
    return list
end

local enchantsSpecLabel = enchantsPanel:CreateFontString(nil, "OVERLAY", isClassic and "GameFontNormal" or "GameFontDisableSmall")
enchantsSpecLabel:SetPoint("TOPLEFT", enchantsPanel, "TOPLEFT", isClassic and 5 or 2, isClassic and -6 or -2)

local enchantsBox = createBox(enchantsPanel, 0.063, 0.075, 0.102, 1, 0.176, 0.196, 0.251, 1)
enchantsBox:SetPoint("TOPLEFT", enchantsPanel, "TOPLEFT", isClassic and 4 or 0, isClassic and -26 or -22)
enchantsBox:SetPoint("BOTTOMRIGHT", enchantsPanel, "BOTTOMRIGHT", isClassic and -4 or 0, 30)

local enchantsScroll = CreateFrame("ScrollFrame", nil, enchantsBox, "UIPanelScrollFrameTemplate")
enchantsScroll:SetPoint("TOPLEFT", enchantsBox, "TOPLEFT", isClassic and 3 or 4, isClassic and -6 or -4)
enchantsScroll:SetPoint("BOTTOMRIGHT", enchantsBox, "BOTTOMRIGHT", isClassic and -31 or -26, isClassic and 6 or 4)

local enchantsContent = CreateFrame("Frame", nil, enchantsScroll)
enchantsContent:SetSize(rowWidth, 1)
enchantsScroll:SetScrollChild(enchantsContent)

-- Shared dropdown menu for enchant slot selection
local enchantMenu = createBox(enchantsPanel, 0.07, 0.08, 0.11, 0.99, 0.28, 0.32, 0.42, 1)
enchantMenu:SetSize(360, 200)
enchantMenu:SetFrameStrata("DIALOG")
enchantMenu:SetFixedFrameStrata(true)
enchantMenu:Hide()

local enchantMenuScroll = CreateFrame("ScrollFrame", nil, enchantMenu, "UIPanelScrollFrameTemplate")
enchantMenuScroll:SetPoint("TOPLEFT", enchantMenu, "TOPLEFT", 4, -4)
enchantMenuScroll:SetPoint("BOTTOMRIGHT", enchantMenu, "BOTTOMRIGHT", -26, 4)

local enchantMenuContent = CreateFrame("Frame", nil, enchantMenuScroll)
enchantMenuContent:SetSize(346, 1)
enchantMenuScroll:SetScrollChild(enchantMenuContent)

local enchantMenuRows = {}
local selectedEnchants = {}
local slotRows = {}
local activeMenuSlot = nil

local function formatEnchantLabel (enchant, isMatch)
    local text = enchant.name
    if enchant.statsText and enchant.statsText ~= "" then
        text = text .. " (" .. enchant.statsText .. ")"
    end
    if isMatch then
        text = "* " .. text
    end
    return text
end

local function resolveEnchantItemID (enchant)
    if not enchant then
        return nil
    end
    if enchant.itemID then
        return enchant.itemID
    end
    local id = findItemID("Scroll of " .. enchant.name) or findItemID(enchant.name)
    if id then
        return id
    end
    return nil
end

local function updateSlotRowDisplay (slotRow)
    local sel = selectedEnchants[slotRow.slot]
    if sel then
        local enchant = sel.enchant
        slotRow.dropText:SetText(formatEnchantLabel(enchant, sel.score > 0))
        if sel.score > 0 then
            slotRow.dropText:SetTextColor(0.898, 0.722, 0.294)
        else
            slotRow.dropText:SetTextColor(0.82, 0.85, 0.90)
        end
        local itemID = resolveEnchantItemID(enchant)
        local mats = ns.EnchantMats and ns.EnchantMats[enchant.name]
        if itemID then
            slotRow.addBtn:SetText("Add")
            slotRow.addBtn:SetEnabled(true)
        elseif mats then
            slotRow.addBtn:SetText("Add")
            slotRow.addBtn:SetEnabled(true)
        else
            slotRow.addBtn:SetText("Spell")
            slotRow.addBtn:SetEnabled(false)
        end
    else
        slotRow.dropText:SetText("None")
        slotRow.dropText:SetTextColor(0.62, 0.65, 0.72)
        slotRow.addBtn:SetText("Add")
        slotRow.addBtn:SetEnabled(false)
    end
end

local function openEnchantMenu (slotRow, sortedList)
    if enchantMenu:IsShown() and activeMenuSlot == slotRow.slot then
        enchantMenu:Hide()
        activeMenuSlot = nil
        enchantMenu.slotRow = nil
        return
    end
    activeMenuSlot = slotRow.slot
    enchantMenu.slotRow = slotRow
    enchantMenu:ClearAllPoints()
    enchantMenu:SetPoint("TOPLEFT", slotRow.dropdown, "BOTTOMLEFT", 0, -2)
    local menuW = math.max(360, slotRow.dropdown:GetWidth())
    enchantMenu:SetWidth(menuW)
    enchantMenuContent:SetWidth(menuW - 14)

    local totalRows = #sortedList + 1
    for idx = 1, totalRows do
        local mRow = enchantMenuRows[idx]
        if not mRow then
            mRow = CreateFrame("Button", nil, enchantMenuContent)
            mRow:SetSize(menuW - 14, 22)
            mRow:SetPoint("TOPLEFT", enchantMenuContent, "TOPLEFT", 0, -(idx - 1) * 22)
            mRow:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
            mRow.text = mRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            mRow.text:SetPoint("LEFT", mRow, "LEFT", 6, 0)
            mRow.text:SetPoint("RIGHT", mRow, "RIGHT", -6, 0)
            mRow.text:SetJustifyH("LEFT")
            mRow.text:SetWordWrap(false)
            mRow:SetScript("OnEnter", function (self)
                if self.isNone then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText("None", 1, 1, 1)
                    GameTooltip:AddLine("Skip this slot when clicking Load Enchant List.", 0.7, 0.7, 0.7)
                    GameTooltip:Show()
                elseif self.enchantData then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    if self.enchantData.enchant.itemID then
                        GameTooltip:SetItemByID(self.enchantData.enchant.itemID)
                    else
                        GameTooltip:SetText(self.enchantData.enchant.name, 1, 0.82, 0)
                        if self.enchantData.enchant.statsText ~= "" then
                            GameTooltip:AddLine(self.enchantData.enchant.statsText, 1, 1, 1)
                        end
                        GameTooltip:AddLine("Profession Enchant (no AH item)", 0.6, 0.6, 0.6)
                    end
                    GameTooltip:Show()
                end
            end)
            mRow:SetScript("OnLeave", function () GameTooltip:Hide() end)
            mRow:SetScript("OnClick", function (self)
                local targetRow = enchantMenu.slotRow
                if targetRow then
                    if self.isNone then
                        selectedEnchants[targetRow.slot] = false
                    else
                        selectedEnchants[targetRow.slot] = self.enchantData
                    end
                    updateSlotRowDisplay(targetRow)
                end
                enchantMenu:Hide()
                activeMenuSlot = nil
                enchantMenu.slotRow = nil
            end)
            enchantMenuRows[idx] = mRow
        end
        mRow:SetWidth(menuW - 14)
        if idx == 1 then
            mRow.isNone = true
            mRow.enchantData = nil
            mRow.text:SetText("None")
            mRow.text:SetTextColor(0.62, 0.65, 0.72)
        else
            local item = sortedList[idx - 1]
            mRow.isNone = false
            mRow.enchantData = item
            mRow.text:SetText(formatEnchantLabel(item.enchant, item.score > 0))
            if item.score > 0 then
                mRow.text:SetTextColor(0.898, 0.722, 0.294)
            else
                mRow.text:SetTextColor(0.62, 0.65, 0.72)
            end
        end
        mRow:Show()
    end
    for idx = totalRows + 1, #enchantMenuRows do
        enchantMenuRows[idx]:Hide()
    end
    enchantMenuContent:SetHeight(math.max(1, totalRows * 22))
    enchantMenuScroll:SetVerticalScroll(0)
    enchantMenu:Show()
end

StaticPopupDialogs["CRAFTBASKET_MISSING_BOP"] = {
    text = "The following item(s) cannot be bought on the Auction House and were left off your list:\n\n%s",
    button1 = "Got it",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
}

local function addEnchantEntry (sRow)
    local sel = selectedEnchants[sRow.slot]
    if not sel then
        return
    end
    local enchant = sel.enchant
    local itemID = resolveEnchantItemID(enchant)
    if itemID then
        if not CraftBasketDB.names[itemID] then
            CraftBasketDB.names[itemID] = enchant.name
        end
        addItem(itemID, 1)
        print("CraftBasket: Added " .. enchant.name .. " to Shopping List.")
    else
        local mats = ns.EnchantMats and ns.EnchantMats[enchant.name]
        if mats then
            local added = 0
            local bopMissing = {}
            for _, mat in ipairs(mats) do
                if ns.BoPReagents and ns.BoPReagents[mat.name] then
                    table.insert(bopMissing, mat.qty .. "x " .. mat.name)
                else
                    local matID = findBestItemID(mat.name)
                    if matID then
                        addItem(matID, mat.qty)
                        added = added + 1
                    else
                        print("CraftBasket: Material not found yet:", mat.name)
                    end
                end
            end
            if added > 0 then
                print("CraftBasket: Added AH materials for " .. enchant.name .. " to Shopping List.")
            end
            if #bopMissing > 0 then
                CraftBasketDB.pendingBoP[enchant.name] = bopMissing
                StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines({ [enchant.name] = bopMissing }))
            end
        end
    end
end

local function refreshEnchantsWindow ()
    if not ns.EnchantSlots or not ns.EnchantsBySlot then
        return
    end
    local specLabel, weights = getActiveEnchantWeights()
    enchantsSpecLabel:SetText("Priority: " .. specLabel)
    enchantMenu:Hide()
    activeMenuSlot = nil

    local contentW = math.floor(enchantsScroll:GetWidth() or 0)
    if contentW < 200 then
        contentW = rowWidth
    end
    enchantsContent:SetWidth(contentW)

    for idx, slot in ipairs(ns.EnchantSlots) do
        local sRow = slotRows[idx]
        if not sRow then
            sRow = CreateFrame("Frame", nil, enchantsContent, isClassic and nil or "BackdropTemplate")
            sRow:SetSize(contentW, 30)
            sRow:SetPoint("TOPLEFT", enchantsContent, "TOPLEFT", 0, -(idx - 1) * 30)
            if not isClassic then
                local bg = (idx % 2 == 0) and {0.095, 0.110, 0.150, 0.9} or {0.078, 0.090, 0.125, 0.9}
                applyBackdrop(sRow, bg[1], bg[2], bg[3], bg[4], 0, 0, 0, 0)
            end
            sRow.slotLabel = sRow:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            sRow.slotLabel:SetPoint("LEFT", sRow, "LEFT", 6, 0)
            sRow.slotLabel:SetWidth(60)
            sRow.slotLabel:SetJustifyH("LEFT")

            sRow.addBtn = createFlatButton(sRow, 52, 22, "Add", "primary")
            sRow.addBtn:SetPoint("RIGHT", sRow, "RIGHT", -8, 0)

            sRow.dropdown = createFlatButton(sRow, 280, 22, "")
            sRow.dropdown:SetPoint("LEFT", sRow.slotLabel, "RIGHT", 4, 0)
            sRow.dropdown:SetPoint("RIGHT", sRow.addBtn, "LEFT", -6, 0)
            sRow.dropText = sRow.dropdown:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            sRow.dropText:SetPoint("LEFT", sRow.dropdown, "LEFT", 8, 0)
            sRow.dropText:SetPoint("RIGHT", sRow.dropdown, "RIGHT", -18, 0)
            sRow.dropText:SetJustifyH("LEFT")
            sRow.dropText:SetWordWrap(false)
            sRow.dropArrow = sRow.dropdown:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
            sRow.dropArrow:SetPoint("RIGHT", sRow.dropdown, "RIGHT", -6, 0)
            sRow.dropArrow:SetText("v")

            sRow.addBtn:SetScript("OnClick", function ()
                addEnchantEntry(sRow)
            end)
            sRow.dropdown:SetScript("OnClick", function ()
                openEnchantMenu(sRow, sRow.sortedList or {})
            end)
            sRow.dropdown:HookScript("OnEnter", function (self)
                local sel = selectedEnchants[sRow.slot]
                if not sel or not sel.enchant then
                    return
                end
                local enchant = sel.enchant
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                if enchant.itemID then
                    GameTooltip:SetItemByID(enchant.itemID)
                else
                    GameTooltip:SetText(enchant.name, 1, 0.82, 0)
                    if enchant.statsText and enchant.statsText ~= "" then
                        GameTooltip:AddLine(enchant.statsText, 1, 1, 1)
                    end
                    local mats = ns.EnchantMats and ns.EnchantMats[enchant.name]
                    if mats and #mats > 0 then
                        GameTooltip:AddLine(" ")
                        GameTooltip:AddLine("Materials:", 0.898, 0.722, 0.294)
                        for _, mat in ipairs(mats) do
                            GameTooltip:AddLine(mat.qty .. "x " .. mat.name, 0.9, 0.9, 0.9)
                        end
                    end
                end
                GameTooltip:Show()
            end)
            local function hideEnchantTip (self)
                if GameTooltip:IsOwned(self) then
                    GameTooltip:Hide()
                end
            end
            sRow.dropdown:HookScript("OnLeave", hideEnchantTip)
            sRow.dropdown:HookScript("OnHide", hideEnchantTip)

            slotRows[idx] = sRow
        end
        sRow:SetWidth(contentW)
        sRow.slot = slot
        sRow.slotLabel:SetText(slot)
        local sorted = getSortedEnchantsForSlot(slot, weights)
        sRow.sortedList = sorted
        if selectedEnchants[slot] == nil and sorted[1] then
            selectedEnchants[slot] = sorted[1]
        end
        updateSlotRowDisplay(sRow)
        sRow:Show()
    end
    enchantsContent:SetHeight(math.max(1, #ns.EnchantSlots * 30))
end

enchantsPanel:SetScript("OnShow", refreshEnchantsWindow)
enchantsPanel:SetScript("OnHide", function ()
    enchantMenu:Hide()
    activeMenuSlot = nil
    enchantMenu.slotRow = nil
end)

local function buildSelectedEnchantList ()
    local items = {}
    local byID = {}
    local bopMap = {}
    if not ns.EnchantSlots then
        return items, bopMap
    end
    local function addToResult (itemID, qty, fallbackName)
        if not CraftBasketDB.names[itemID] and fallbackName then
            CraftBasketDB.names[itemID] = fallbackName
        end
        rememberName(itemID)
        if byID[itemID] then
            byID[itemID].qty = byID[itemID].qty + qty
        else
            local entry = { itemID = itemID, qty = qty }
            table.insert(items, entry)
            byID[itemID] = entry
        end
    end
    for _, slot in ipairs(ns.EnchantSlots) do
        local sel = selectedEnchants[slot]
        if sel and sel.enchant then
            local enchant = sel.enchant
            local itemID = resolveEnchantItemID(enchant)
            if itemID then
                addToResult(itemID, 1, enchant.name)
            else
                local mats = ns.EnchantMats and ns.EnchantMats[enchant.name]
                if mats then
                    local bopMissing = {}
                    for _, mat in ipairs(mats) do
                        if ns.BoPReagents and ns.BoPReagents[mat.name] then
                            table.insert(bopMissing, mat.qty .. "x " .. mat.name)
                        else
                            local matID = findBestItemID(mat.name)
                            if matID then
                                addToResult(matID, mat.qty, mat.name)
                            end
                        end
                    end
                    if #bopMissing > 0 then
                        bopMap[enchant.name] = bopMissing
                    end
                end
            end
        end
    end
    return items, bopMap
end

local function applyEnchantList (items, bopMap)
    CraftBasketDB.list = items
    CraftBasketDB.pendingBoP = bopMap or {}
    refreshList()
    if mainFrame:IsShown() then
        ShowTab(1)
    end
    print("CraftBasket: Loaded " .. #items .. " enchant item(s) into Shopping List.")
    if bopMap and next(bopMap) then
        StaticPopup_Show("CRAFTBASKET_MISSING_BOP", formatBoPLines(bopMap))
    end
end

StaticPopupDialogs["CRAFTBASKET_LOAD_ENCHANTS"] = {
    text = "Replace your current shopping list with your selected enchants?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function (self, data)
        applyEnchantList(data.items, data.bopMap)
    end,
}

local loadEnchantsBtn = createFlatButton(enchantsPanel, 140, 22, "Load Enchant List", "primary")
loadEnchantsBtn:SetPoint("BOTTOMRIGHT", enchantsPanel, "BOTTOMRIGHT", isClassic and -4 or 0, isClassic and 4 or 0)
loadEnchantsBtn:SetScript("OnClick", function ()
    local items, bopMap = buildSelectedEnchantList()
    if #items == 0 and not next(bopMap) then
        print("CraftBasket: None of the currently selected enchants have known Auction House items.")
        return
    end
    if #CraftBasketDB.list > 0 then
        StaticPopup_Show("CRAFTBASKET_LOAD_ENCHANTS", nil, nil, { items = items, bopMap = bopMap })
    else
        applyEnchantList(items, bopMap)
    end
end)