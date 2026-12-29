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
local refreshList
local refreshSavedLists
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
local loadMode = "add"
local function loadList (name)
    local saved = CraftBasketDB.savedLists[name]
    if saved then
        if loadMode == "replace" then
            CraftBasketDB.list = copyList(saved)
            refreshList()
        else
            for index, item in ipairs(saved) do
                addItem(item.itemID, item.qty)
            end
        end
    end
end
local function deleteList (name)
    CraftBasketDB.savedLists[name] = nil
    refreshSavedLists()
end


local mainFrame = CreateFrame("Frame", "CraftBasketFrame", UIParent, "BasicFrameTemplateWithInset")

local listPanel = CreateFrame("Frame", nil, mainFrame)
listPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
listPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local listLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
listLabel:SetPoint("LEFT", listPanel, "TOPLEFT", 5, -12)
listLabel:SetText("Shopping List")

local scanButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
scanButton:SetSize(70, 22)
scanButton:SetPoint("RIGHT", listPanel, "TOPRIGHT", -74, -12)
scanButton:SetText("Scan AH")
local scanWatcher = CreateFrame("Frame")
local function finishScan ()
    local priced = 0
    for itemID, price in pairs(CraftBasketDB.prices) do
        priced = priced + 1
    end
    print("CraftBasket: Scan finished, items with a price:", priced)
    refreshList() -- Show the new prices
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
scanButton:SetScript("OnClick", function (self)
    if auctionator then
        print("CraftBasket: No need to scan, Auctionator's scans already give you prices. For newer ones, scan with Auctionator")
        return
    end
    local wait = CraftBasketDB.scanTime + scanWait - GetServerTime()
    if wait > 0 then
        print("CraftBasket: Minutes until you can scan again:", math.ceil(wait / 60))
        return
    end
    print("CraftBasket: Scanning, this can take a minute")
    scanWatcher:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
    C_AuctionHouse.ReplicateItems()
end)

local importCSV = CreateFrame("Button", nil,  listPanel, "UIPanelButtonTemplate" )
importCSV:SetSize(70, 22)
importCSV:SetPoint("LEFT", scanButton, "RIGHT", 4, 0)
importCSV:SetText("^")

local addItemButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
addItemButton:SetSize(70, 22)
addItemButton:SetPoint("RIGHT", scanButton, "LEFT", -4, 0)
addItemButton:SetText("Add Item")

local textEntryBox = CreateFrame("EditBox", nil, listPanel, "InputBoxTemplate")
textEntryBox:SetPoint("LEFT", listLabel, "RIGHT", 12, 0)
textEntryBox:SetPoint("RIGHT", addItemButton, "LEFT", -8, 0)
textEntryBox:SetHeight(20)
textEntryBox:SetAutoFocus(false)

local dropdown = CreateFrame("Frame", nil, listPanel, "InsetFrameTemplate")
dropdown:SetPoint("TOPLEFT", textEntryBox, "BOTTOMLEFT", -5, -2)
dropdown:SetPoint("TOPRIGHT", textEntryBox, "BOTTOMRIGHT", 0, -2)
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
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row, "LEFT", 5, 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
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
    for index = 1, count do
        local row = matchRows[index] or createMatchRow(index)
        row.name:SetText(matches[index].name)
        row.itemID = matches[index].itemID
        row:Show()
    end
    for index = count + 1, #matchRows do
        matchRows[index]:Hide()
    end
end
textEntryBox:SetScript("OnTextChanged", function (self)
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

local listBox = CreateFrame("Frame", nil, listPanel, "InsetFrameTemplate")
listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -180)
listBox:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -4, 30)

local importScrollFrame = CreateFrame("ScrollFrame", nil, listBox, "UIPanelScrollFrameTemplate")
importScrollFrame:SetPoint("TOPLEFT", listBox, "TOPLEFT", 3, -6)
importScrollFrame:SetPoint("BOTTOMRIGHT", listBox, "BOTTOMRIGHT", -31, 6)

local listContent = CreateFrame("Frame", nil, importScrollFrame)
listContent:SetSize(530, 1)
importScrollFrame:SetScrollChild(listContent)
local rows = {}
local function createRow (index) 
    local row = CreateFrame("Frame", nil, listContent)
    row:SetSize(530, 24)
    row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(index - 1) * 24)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row,"LEFT", 5, 0)
    row.qty = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    row.qty:SetSize(36, 20)
    row.qty:SetPoint("RIGHT", row, "RIGHT", -180, 0)
    row.qty:SetAutoFocus(false)
    row.qty:SetNumeric(true)
    row.qty:SetScript("OnEscapePressed", function (self)
        refreshList()
        self:ClearFocus()
    end)
    local function saveAndNext (self)
        if row.qty:GetNumber() > 0 then
            setQty(row.itemID, row.qty:GetNumber())
        else
            refreshList()
        end
        local nextRow = rows[index + 1]
        if nextRow and nextRow:IsShown() then
            nextRow.qty:SetFocus()
        else
            self:ClearFocus()
        end
    end
    row.qty:SetScript("OnEnterPressed", saveAndNext)
    row.qty:SetScript("OnTabPressed", saveAndNext)

    row.down = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.down:SetSize(20, 20)
    row.down:SetPoint("RIGHT", row.qty, "LEFT", -8, 0)
    row.down:SetText("v")
    row.down:SetScript("OnClick", function (self)
        setQty(row.itemID, row.qty:GetNumber() - 1)
    end)

    row.up = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.up:SetSize(20, 20)
    row.up:SetPoint("LEFT", row.qty, "RIGHT", 4, 0)
    row.up:SetText("^")
    row.up:SetScript("OnClick", function (self)
        setQty(row.itemID, row.qty:GetNumber() + 1)
    end)

    row.remove = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.remove:SetSize(20, 20)
    row.remove:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.remove:SetText("X")
    row.remove:SetScript("OnClick", function (self)
        removeItem(row.itemID)
    end)

    row.cost = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.cost:SetPoint("RIGHT", row.remove, "LEFT", -6, 0)

    row:EnableMouse(true)
    local function updateRemove ()
        if row:IsMouseOver() then
            row.remove:Show()
        else
            row.remove:Hide()
        end
    end

    row:SetScript("OnEnter", updateRemove)
    row:SetScript("OnLeave", updateRemove)
    updateRemove()
    row.qty:HookScript("OnLeave", updateRemove)
    row.down:HookScript("OnLeave", updateRemove)
    row.up:HookScript("OnLeave", updateRemove)
    row.remove:HookScript("OnLeave", updateRemove)
    
    rows[index] = row
    return row
end
local totalLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
totalLabel:SetPoint("RIGHT", listPanel, "BOTTOMRIGHT", -100, 15)
local ageLabel = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
ageLabel:SetPoint("RIGHT", mainFrame, "TOPRIGHT", -30, -11)
local function getPrice (itemID)
    local price = auctionator and auctionator.GetAuctionPriceByItemID("CraftBasket", itemID)
    return price or CraftBasketDB.prices[itemID]
end
local function showAge ()
    local minutes = math.floor((GetServerTime() - CraftBasketDB.scanTime) / 60)
    if auctionator then
        ageLabel:SetText("Prices from Auctionator")
    elseif CraftBasketDB.scanTime == 0 then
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
        row.name:SetText(C_Item.GetItemNameByID(item.itemID) or item.itemID)
        row.qty:SetText(item.qty)
        row.itemID = item.itemID
        local cost = itemCost(item)
        if cost then
            row.cost:SetText(C_CurrencyInfo.GetCoinTextureString(cost))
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
    listContent:SetHeight(math.max(1, #CraftBasketDB.list * 24))

    local total, missing = listTotal()
    local text = "Total: " .. C_CurrencyInfo.GetCoinTextureString(total)
    if missing > 0 then
        text = text .. " Missing: " .. missing
    end
    totalLabel:SetText(text)
    showAge()
end
refreshList()
if auctionator then
    auctionator.RegisterForDBUpdate("CraftBasket", function ()
        refreshList() -- Auctionator has new prices
    end)
end

local importPanel = CreateFrame("Frame", nil, listPanel, "InsetFrameTemplate")
importPanel:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
importPanel:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -4, -30)
importPanel:SetHeight(120)

local importButton = CreateFrame("Button", nil, importPanel, "UIPanelButtonTemplate")
importButton:SetSize(70, 22)
importButton:SetPoint("TOPRIGHT", importPanel, "BOTTOMRIGHT", 0, -4)
importButton:SetText("Import")

local scrollWheel1 = CreateFrame("ScrollFrame", nil, importPanel, "UIPanelScrollFrameTemplate")
scrollWheel1:SetPoint("BOTTOMRIGHT", importPanel, "BOTTOMRIGHT", -31, 6)
scrollWheel1:SetPoint("TOPLEFT", importPanel, "TOPLEFT", 3, -6)

local pasteBox = CreateFrame("EditBox", nil, scrollWheel1)
pasteBox:SetFontObject("ChatFontNormal")
pasteBox:SetAutoFocus(false)
pasteBox:SetWidth(400)
pasteBox:SetScript("OnEscapePressed", function (self)
    pasteBox:ClearFocus()
end)
pasteBox:SetMultiLine(true)
scrollWheel1:SetScrollChild(pasteBox)
scrollWheel1:EnableMouse(true)
scrollWheel1:SetScript("OnMouseDown", function (self)
    pasteBox:SetFocus()
end)
importCSV:SetScript("OnClick", function (self)
    if importPanel:IsShown() then
        importPanel:Hide()
        listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
        importCSV:SetText("v")
    else
        importPanel:Show()
        listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -180)
        importCSV:SetText("^")
    end
end)

importButton:SetScript("OnClick", function (self)
    local text = pasteBox:GetText()
    for line in text:gmatch("[^\r\n]+") do
        -- An export line (10,"Linen Cloth") starts with the price. Any other line is a name, with or without an amount
        local name = line:match('^%d+,"(.-)"') or line:match("^%s*(.-)%s*$")
        local itemID = findItemID(name)
        local qty = 1
        if not itemID then
            local amount, rest = name:match("^(%d+)%s*x?%s+(.+)$") -- 10 Linen Cloth, or 10x Linen Cloth
            if amount then
                qty = math.max(1, tonumber(amount))
                name = rest
                itemID = findItemID(name)
            end
        end
        if itemID then
            addItem(itemID, qty)
        elseif name:match('^[^"]') then -- Leaves out empty lines and the export's header row
            print("CraftBasket: Item was not found:", name)
        end
    end
end)

local professionPanel = CreateFrame("Frame", nil, mainFrame)
professionPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
professionPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local professionLabel = professionPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
professionLabel:SetPoint("TOP", professionPanel, "TOP", 0, -1)
professionLabel:SetText("Professions")
local soonLabel = professionPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
soonLabel:SetPoint("CENTER", professionPanel, "CENTER", 0, 0)
soonLabel:SetText("Coming soon!")

local savedPanel = CreateFrame("Frame", nil, mainFrame)
savedPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
savedPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local savedLabel = savedPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
savedLabel:SetPoint("LEFT", savedPanel, "TOPLEFT", 5, -12)
savedLabel:SetText("Saved Lists")

local saveButton = CreateFrame("Button", nil, savedPanel, "UIPanelButtonTemplate")
saveButton:SetSize(70, 22)
saveButton:SetPoint("RIGHT", savedPanel, "TOPRIGHT", -4, -12)
saveButton:SetText("Save")

local listNameBox = CreateFrame("EditBox", nil, savedPanel, "InputBoxTemplate")
listNameBox:SetPoint("LEFT", savedLabel, "RIGHT", 12, 0)
listNameBox:SetPoint("RIGHT", saveButton, "LEFT", -8, 0)
listNameBox:SetHeight(20)
listNameBox:SetAutoFocus(false)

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

mainFrame.title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
mainFrame.title:SetPoint("TOPLEFT", mainFrame.TitleBg, "TOPLEFT", 5, -3)
mainFrame.title:SetText("CraftBasket")

local tabButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
tabButton:SetPoint("CENTER",mainFrame, "TOP", 0,-11)
tabButton:SetSize(160, 18)
tabButton:SetText("Professions")

local function ShowTab (tabNumber)
    if tabNumber == 1 then
        listPanel:Show()
        professionPanel:Hide()
        savedPanel:Hide()
        tabButton:SetText("Professions")
    elseif tabNumber == 2 then
        listPanel:Hide()
        professionPanel:Show()
        savedPanel:Hide()
        tabButton:SetText("Shopping List")
    elseif tabNumber == 3 then
        listPanel:Hide()
        professionPanel:Hide()
        savedPanel:Show()
        tabButton:SetText("Shopping List")
    end
end
tabButton:SetScript("OnClick", function (self)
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
StaticPopupDialogs["CRAFTBASKET_SAVED_HELP"] = {
    text = "Saved Lists\n\n" ..
        "Save: type a name at the top and click Save to keep a copy of your shopping list.\n\n" ..
        "Load: puts a saved list into your shopping list. The button at the bottom left picks how:\n\n" ..
        "Loading: Add keeps what's on your list and adds the saved items to it.\n\n" ..
        "Loading: Replace clears your list first, then loads the saved one.",
    button1 = "Got it",
    timeout = 0,
    hideOnEscape = true
}
savedListsButton:SetScript("OnClick", function (self)
    ShowTab(3)
    if not CraftBasketDB.seenSavedHelp then -- Only the first time
        CraftBasketDB.seenSavedHelp = true
        StaticPopup_Show("CRAFTBASKET_SAVED_HELP")
    end
end)

local addViewedButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
addViewedButton:SetSize(130, 22)
addViewedButton:SetPoint("LEFT", savedListsButton, "RIGHT", 4, 0)
addViewedButton:SetText("Add Viewed Item")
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
local skipItem

local buyButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
buyButton:SetSize(90, 22)
buyButton:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -4, 4)
buyButton:SetText("Buy Next")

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
    StaticPopup_Hide("CRAFTBASKET_BUY_ITEM")
end
buyButton:SetScript("OnClick", function (self)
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
    local thisBuy = {itemID = item.itemID, qty = item.qty, name = name}
    buying = thisBuy
    -- This has to come before the button changes, or the game blocks it
    C_AuctionHouse.StartCommoditiesPurchase(thisBuy.itemID, thisBuy.qty)
    buyButton:SetEnabled(false) -- Grey until this one is done
    if fromTop and #CraftBasketDB.list > 1 then
        print("CraftBasket: Starting from the top of your list again")
    end
    C_Timer.After(10, function ()
        if buying == thisBuy and not thisBuy.answered then
            skipItem("No answer for")
        end
    end)
end)

local buyWatcher = CreateFrame("Frame")
buyWatcher:RegisterEvent("COMMODITY_PRICE_UPDATED") -- The final price came in
buyWatcher:RegisterEvent("COMMODITY_PRICE_UNAVAILABLE") -- There aren't enough for sale
buyWatcher:RegisterEvent("COMMODITY_PURCHASE_SUCCEEDED") -- You bought it
buyWatcher:RegisterEvent("COMMODITY_PURCHASE_FAILED") -- You didn't
buyWatcher:SetScript("OnEvent", function (self, event, priceOne, priceTwo)
    if not buying then
        return -- You're buying something on the Auction House's own page
    end
    if event == "COMMODITY_PRICE_UPDATED" then
        buying.answered = true
        if priceTwo > GetMoney() then
            skipItem("Not enough gold for purchase")
            return
        end
        local what = buying.qty .. " " .. buying.name
        local cost = C_CurrencyInfo.GetCoinTextureString(priceTwo)
        StaticPopup_Show("CRAFTBASKET_BUY_ITEM", what, cost)
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
        print("CraftBasket: Bought", buying.qty, buying.name)
        rememberName(buying.itemID) -- So you can add it again by name
        removeItem(buying.itemID)
        stopBuying()
    else
        skipItem("Couldn't buy")
    end
end)

StaticPopupDialogs["CRAFTBASKET_BUY_ITEM"] = {
    text = "Buy %s for %s?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    noCancelOnReuse = true,
    OnAccept = function (self)
        C_AuctionHouse.ConfirmCommoditiesPurchase(buying.itemID, buying.qty)
    end,
    OnCancel = function (self)
        skipItem("Skipped Item")
    end
}

function skipItem (reason)
    print("CraftBasket:", reason, buying.name)
    skipped[buying.itemID] = true
    C_AuctionHouse.CancelCommoditiesPurchase()
    stopBuying()
end

local savedBox = CreateFrame("Frame", nil, savedPanel, "InsetFrameTemplate")
savedBox:SetPoint("TOPLEFT", savedPanel, "TOPLEFT", 4, -30)
savedBox:SetPoint("BOTTOMRIGHT", savedPanel, "BOTTOMRIGHT", -4, 30)

local loadModeButton = CreateFrame("Button", nil, savedPanel, "UIPanelButtonTemplate")
loadModeButton:SetSize(130, 22)
loadModeButton:SetPoint("BOTTOMLEFT", savedPanel, "BOTTOMLEFT", 4, 4)
loadModeButton:SetText("Loading: Add")
loadModeButton:SetScript("OnClick", function (self)
    if loadMode == "add" then
        loadMode = "replace"
        self:SetText("Loading: Replace")
    else
        loadMode = "add"
        self:SetText("Loading: Add")
    end
end)

local tutorialButton = CreateFrame("Button", nil, savedPanel, "UIPanelButtonTemplate")
tutorialButton:SetSize(150, 22)
tutorialButton:SetPoint("BOTTOMRIGHT", savedPanel, "BOTTOMRIGHT", -4, 4)
tutorialButton:SetText("See Tutorial Again")
tutorialButton:SetScript("OnClick", function (self)
    StaticPopup_Show("CRAFTBASKET_SAVED_HELP")
end)

local savedScrollFrame = CreateFrame("ScrollFrame", nil, savedBox, "UIPanelScrollFrameTemplate")
savedScrollFrame:SetPoint("TOPLEFT", savedBox, "TOPLEFT", 3, -6)
savedScrollFrame:SetPoint("BOTTOMRIGHT", savedBox, "BOTTOMRIGHT", -31, 6)

local savedContent = CreateFrame("Frame", nil, savedScrollFrame)
savedContent:SetSize(400, 1)
savedScrollFrame:SetScrollChild(savedContent)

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


local savedRows = {}
local function createSavedRow (index)
    local row = CreateFrame("Frame", nil, savedContent)
    row:SetSize(400, 24)
    row:SetPoint("TOPLEFT", savedContent, "TOPLEFT", 0, -(index - 1) * 24)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row, "LEFT", 5, 0)

    row.delete = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.delete:SetSize(60, 20)
    row.delete:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.delete:SetText("Delete")
    row.delete:SetScript("OnClick", function (self)
        StaticPopup_Show("CRAFTBASKET_DELETE_LIST", row.listName, nil, row.listName)
    end)

    row.load = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.load:SetSize(60, 20)
    row.load:SetPoint("RIGHT", row.delete, "LEFT", -4, 0)
    row.load:SetText("Load")
    row.load:SetScript("OnClick", function (self)
        if loadMode == "replace" then
            StaticPopup_Show("CRAFTBASKET_REPLACE_LIST", row.listName, nil, row.listName)
        else
            loadList(row.listName)
            ShowTab(1)
        end
    end)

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
        row:Show()
    end
    for index = #names + 1, #savedRows do
        savedRows[index]:Hide()
    end
    savedContent:SetHeight(math.max(1, #names * 24))
end
refreshSavedLists()

local function AttachToAH ()
    mainFrame:SetParent(AuctionHouseFrame)
    mainFrame:SetFrameStrata("HIGH")
    mainFrame:ClearAllPoints()
    local width, height = AuctionHouseFrame:GetSize()
    mainFrame:SetSize(width * .75, height)
    mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
    AuctionHouseFrame:HookScript("OnShow", function (self)
        mainFrame:ClearAllPoints()
        mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
        stopBuying() -- In case the last purchase never got an answer
        skipped = {}
        refreshList() -- Show the newest prices
        ShowTab(1)
        mainFrame:Show()
    end)
    AuctionHouseFrame:HookScript("OnHide", function (self)
        StaticPopup_Hide("CRAFTBASKET_BUY_ITEM")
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
SlashCmdList["CRAFTBASKET"] = function ()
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