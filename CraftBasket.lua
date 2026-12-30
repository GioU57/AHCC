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


local mainFrame = CreateFrame("Frame", "CraftBasketFrame", UIParent, "BasicFrameTemplateWithInset")

local listPanel = CreateFrame("Frame", nil, mainFrame)
listPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
listPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local listLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
listLabel:SetPoint("LEFT", listPanel, "TOPLEFT", 5, -12)
listLabel:SetText("Shopping List")

local scanButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
scanButton:SetSize(70, 22)
scanButton:SetPoint("RIGHT", listPanel, "TOPRIGHT", -28, -12)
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
local checkButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
checkButton:SetSize(94, 22)
checkButton:SetPoint("RIGHT", scanButton, "LEFT", -4, 0)
checkButton:SetText("Check Prices")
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

local importCSV = CreateFrame("Button", nil,  listPanel, "UIPanelButtonTemplate" )
importCSV:SetSize(24, 22)
importCSV:SetPoint("LEFT", scanButton, "RIGHT", 4, 0)
importCSV:SetText("^")

local sortButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
sortButton:SetSize(50, 22)
sortButton:SetPoint("RIGHT", checkButton, "LEFT", -4, 0)
sortButton:SetText("Sort")

local addItemButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
addItemButton:SetSize(70, 22)
addItemButton:SetPoint("RIGHT", sortButton, "LEFT", -4, 0)
addItemButton:SetText("Add Item")

local textEntryBox = CreateFrame("EditBox", nil, listPanel, "InputBoxTemplate")
textEntryBox:SetPoint("LEFT", listLabel, "RIGHT", 12, 0)
textEntryBox:SetPoint("RIGHT", addItemButton, "LEFT", -8, 0)
textEntryBox:SetHeight(20)
textEntryBox:SetAutoFocus(false)

local dropdown = CreateFrame("Frame", nil, listPanel, "InsetFrameTemplate")
dropdown:SetPoint("TOPLEFT", textEntryBox, "BOTTOMLEFT", -5, -2)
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
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT", row, "LEFT", 5, 0)
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
    row.qty = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    row.qty:SetSize(36, 20)
    row.qty:SetPoint("RIGHT", row, "RIGHT", -180, 0)
    row.qty:SetAutoFocus(false)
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
totalLabel:SetPoint("RIGHT", listPanel, "BOTTOMRIGHT", -160, 15)
local ageLabel = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
ageLabel:SetPoint("RIGHT", mainFrame, "TOPRIGHT", -30, -11)
local function getPrice (itemID)
    if checkedPrices[itemID] then
        return checkedPrices[itemID]
    end
    local price = auctionator and auctionator.GetAuctionPriceByItemID("CraftBasket", itemID)
    return price or CraftBasketDB.prices[itemID]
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
        row.name:SetText(C_Item.GetItemNameByID(item.itemID) or item.itemID)
        row.icon:SetTexture(C_Item.GetItemIconByID(item.itemID))
        if row.qty:GetNumber() ~= item.qty then -- Leave it alone while you type, or the cursor jumps
            row.qty:SetText(item.qty)
        end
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
local pasteHint = scrollWheel1:CreateFontString(nil, "OVERLAY", "GameFontDisable")
pasteHint:SetPoint("TOPLEFT", scrollWheel1, "TOPLEFT", 4, -2)
pasteHint:SetJustifyH("LEFT")
pasteHint:SetText("Import Auctionator export here\n\nClick the ^ button at the top right to hide this import panel")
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
        listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
        importCSV:SetText("v")
    else
        importPanel:Show()
        listBox:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -180)
        importCSV:SetText("^")
    end
end)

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
        local itemID = name ~= "" and findItemID(name)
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

importButton:SetScript("OnClick", function (self)
    local text = pasteBox:GetText()
    local namedLists = {}
    for line in text:gmatch("[^\r\n]+") do
        if line:find("^", 1, true) then -- Only named lists have a ^ in them
            table.insert(namedLists, line)
        else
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
    end
    importNamedLists(namedLists)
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

function ShowTab (tabNumber)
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
        "Load: replaces your shopping list with the saved one. It asks first if your shopping list has items on it.\n\n" ..
        "Auto: loads that list every time you open the Auction House, replacing what's on your shopping list. Click it again to turn it off.\n\n" ..
        "Export: gives you text to copy, for Auctionator or for another CraftBasket player.",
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
addViewedButton:SetSize(118, 22)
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
local forSale = {} -- How many there are, if that's fewer than you need. Stored by item ID
local buyAll -- While Buy All is running: the most each item may cost without asking, stored by item ID
local skipItem

local buyButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
buyButton:SetSize(76, 22)
buyButton:SetPoint("BOTTOMRIGHT", listPanel, "BOTTOMRIGHT", -4, 4)
buyButton:SetText("Buy Next")
local buyAllButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
buyAllButton:SetSize(70, 22)
buyAllButton:SetPoint("RIGHT", buyButton, "LEFT", -4, 0)
buyAllButton:SetText("Buy All")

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

local savedBox = CreateFrame("Frame", nil, savedPanel, "InsetFrameTemplate")
savedBox:SetPoint("TOPLEFT", savedPanel, "TOPLEFT", 4, -30)
savedBox:SetPoint("BOTTOMRIGHT", savedPanel, "BOTTOMRIGHT", -4, 30)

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
savedContent:SetSize(530, 1)
savedScrollFrame:SetScrollChild(savedContent)

-- Exporting. The game doesn't let addons copy text for you, so this shows it selected, ready for Ctrl+C
local exportPanel = CreateFrame("Frame", nil, savedPanel, "InsetFrameTemplate")
exportPanel:SetAllPoints(savedBox) -- It takes the place of the saved lists
exportPanel:Hide()
local exportLabel = exportPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
exportLabel:SetPoint("TOPLEFT", exportPanel, "TOPLEFT", 8, -10)
exportLabel:SetText("Press Ctrl+C to copy")
local exportDone = CreateFrame("Button", nil, exportPanel, "UIPanelButtonTemplate")
exportDone:SetSize(60, 22)
exportDone:SetPoint("TOPRIGHT", exportPanel, "TOPRIGHT", -6, -6)
exportDone:SetText("Done")
local exportScroll = CreateFrame("ScrollFrame", nil, exportPanel, "UIPanelScrollFrameTemplate")
exportScroll:SetPoint("TOPLEFT", exportPanel, "TOPLEFT", 8, -34)
exportScroll:SetPoint("BOTTOMRIGHT", exportPanel, "BOTTOMRIGHT", -31, 6)
local exportBox = CreateFrame("EditBox", nil, exportScroll)
exportBox:SetFontObject("ChatFontNormal")
exportBox:SetAutoFocus(false)
exportBox:SetWidth(520)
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


local savedRows = {}
local function createSavedRow (index)
    local row = CreateFrame("Frame", nil, savedContent)
    row:SetSize(530, 24)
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
        if #CraftBasketDB.list > 0 then -- Ask first if you'd lose what's on your list
            StaticPopup_Show("CRAFTBASKET_REPLACE_LIST", row.listName, nil, row.listName)
        else
            loadList(row.listName)
            ShowTab(1)
        end
    end)

    row.export = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.export:SetSize(60, 20)
    row.export:SetPoint("RIGHT", row.load, "LEFT", -4, 0)
    row.export:SetText("Export")
    row.export:SetScript("OnClick", function (self)
        showExport({row.listName})
    end)

    row.auto = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.auto:SetSize(76, 20)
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
        row.auto:SetText(CraftBasketDB.autoList == name and "Auto: On" or "Auto: Off")
        row:Show()
    end
    for index = #names + 1, #savedRows do
        savedRows[index]:Hide()
    end
    savedContent:SetHeight(math.max(1, #names * 24))
end
refreshSavedLists()

local exportAllButton = CreateFrame("Button", nil, savedPanel, "UIPanelButtonTemplate")
exportAllButton:SetSize(90, 22)
exportAllButton:SetPoint("BOTTOMLEFT", savedPanel, "BOTTOMLEFT", 4, 4)
exportAllButton:SetText("Export All")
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
    mainFrame:SetSize(width * .75, height)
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
    if not name or not realm then
        return
    end
    local charKey = name .. "-" .. realm
    if CraftBasketDB.promptedChars[charKey] then
        return
    end
    local localizedClass, classToken = UnitClass("player")
    if not classToken or not ns.ConsumablePresets or not ns.ConsumablePresets[classToken] then
        return
    end
    C_Timer.After(1, function ()
        if not CraftBasketDB.promptedChars[charKey] then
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
    end)
end)