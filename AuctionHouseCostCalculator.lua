if not AHCCDB then
    AHCCDB = {}
end
if not AHCCDB.list then
    AHCCDB.list = {}
end
if not AHCCDB.names then
    AHCCDB.names = {}
end
if not AHCCDB.savedLists then
    AHCCDB.savedLists = {}
end
local refreshList
local refreshSavedLists
local function findItem (itemID)
    for index, item in ipairs (AHCCDB.list) do
        if item.itemID == itemID then
            return index
        end
    end
end
local function nameMatches (name, typed)
    name = name:lower() -- TODO 1: turn the name into small letters
    typed = typed:lower() -- TODO 2: do the same to the typed text
    for word in typed:gmatch("%S+") do
        local found = name:find(word, 1, true) -- TODO 3: replace nil by looking for the word inside the name
        if not found then
            return false
        end
    end
    return true
end
-- Temporary tests, delete when they pass
print("AHCC test 1, should be true:", nameMatches("Copper Ore", "ore cop"))
print("AHCC test 2, should be true:", nameMatches("Copper Ore", "COPPER"))
print("AHCC test 3, should be false:", nameMatches("Copper Ore", "copper bar"))
local function rememberName (itemID)
    local name = C_Item.GetItemNameByID(itemID)
    if name then
        AHCCDB.names[itemID] = name
    end
end
local browseWatcher = CreateFrame("Frame")
-- TODO 1: make browseWatcher listen for the two browse events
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
        AHCCDB.list[index].qty = AHCCDB.list[index].qty + qty;
    else
        table.insert(AHCCDB.list, {itemID = itemID, qty = qty})
    end
    rememberName(itemID)
    refreshList()
end
local function removeItem (itemID) 
    local index = findItem(itemID)
    if index then
        table.remove(AHCCDB.list, index)
    end
    refreshList()
end
local function setQty (itemID, qty)
    local index = findItem(itemID)
    if index then
        AHCCDB.list[index].qty = math.max(1,qty)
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
    AHCCDB.savedLists[name] = copyList(AHCCDB.list)
    refreshSavedLists()
end
local loadMode = "add"
local function loadList (name)
    local saved = AHCCDB.savedLists[name]
    if saved then
        if loadMode == "replace" then
            AHCCDB.list = copyList(saved)
            refreshList()
        else
            for index, item in ipairs(saved) do
                addItem(item.itemID, item.qty)
            end
        end
    end
end
local function deleteList (name)
    AHCCDB.savedLists[name] = nil
    refreshSavedLists()
end


local mainFrame = CreateFrame("Frame", "AHCCMainFrame", UIParent, "BasicFrameTemplateWithInset")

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
    for itemID, name in pairs(AHCCDB.names) do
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
textEntryBox:SetScript("OnEnterPressed", function (self)
    local text = self:GetText()
    local searchBar = AuctionHouseFrame.SearchBar
    if text ~= "" and searchBar then
        searchBar:SetSearchText(text)
        searchBar:StartSearch()
    end
    self:ClearFocus()
end)

addItemButton:SetScript("OnClick", function (self)
    local text = textEntryBox:GetText()
    local itemID = C_Item.GetItemInfoInstant(tonumber(text) or text)
    if itemID then
        addItem(itemID)
        textEntryBox:SetText("")
    else
        print("AHCC: Item was not found")
    end 
end)
hooksecurefunc(ChatFrameUtil, "InsertLink", function (link)
        if textEntryBox:HasFocus() then
            textEntryBox:SetText(link)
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
listContent:SetSize(400, 1)
importScrollFrame:SetScrollChild(listContent)
local rows = {}
local function createRow (index) 
    local row = CreateFrame("Frame", nil, listContent)
    row:SetSize(400, 24)
    row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(index - 1) * 24)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("LEFT", row,"LEFT", 5, 0)
    row.qty = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    row.qty:SetSize(36, 20)
    row.qty:SetPoint("RIGHT", row, "RIGHT", -130, 0)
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
function refreshList () 
    for index, item in ipairs(AHCCDB.list) do
        local row = rows[index] or createRow(index)
        row.name:SetText(C_Item.GetItemNameByID(item.itemID) or item.itemID)
        row.qty:SetText(item.qty)
        row.itemID = item.itemID
        row:Show()
    end
    local first = #AHCCDB.list + 1
    local last = #rows
    for index = first, last do 
        rows[index]:Hide()
    end
    listContent:SetHeight(math.max(1, #AHCCDB.list * 24))
    
end
refreshList()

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
        local price, name = line:match('^(%d+),"(.-)"')
        if name then
            print("Price:", C_CurrencyInfo.GetCoinTextureString(tonumber(price)), "Name:", name)
            local itemID = C_Item.GetItemInfoInstant(name)
            if itemID then
                addItem(itemID)
            else
                print("AHCC: Item was not found:", name)
            end
        end
    end
end)

local professionPanel = CreateFrame("Frame", nil, mainFrame)
professionPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
professionPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local professionLabel = professionPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
professionLabel:SetPoint("TOP", professionPanel, "TOP", 0, -1)
professionLabel:SetText("Professions")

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

StaticPopupDialogs["AHCC_OVERWRITE_LIST"] = {
    text = "You already have a saved list called \"%s\". Save over it?",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true,
    OnAccept = function (self, data)
        saveList(data)
        listNameBox:SetText("")
        listNameBox:ClearFocus()
        print("AHCC: Saved list:", data)
    end
}

saveButton:SetScript("OnClick", function (self)
    local name = listNameBox:GetText()
    if name ~= "" then 
        if AHCCDB.savedLists[name] then
            StaticPopup_Show("AHCC_OVERWRITE_LIST", name, nil, name)
        else
            saveList(name)
            listNameBox:SetText("")
            listNameBox:ClearFocus()
            print("AHCC: Saved list:", name)
        end
    else
        print("AHCC: Type a name for the list first")
    end
end)

mainFrame.title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
mainFrame.title:SetPoint("TOPLEFT", mainFrame.TitleBg, "TOPLEFT", 5, -3)
mainFrame.title:SetText("Auction House Shopping List")

local tabButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
tabButton:SetPoint("CENTER",mainFrame, "TOP", 0,-11)
tabButton:SetSize(mainFrame.title:GetStringWidth(), mainFrame.title:GetStringHeight() * 1.5)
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
savedListsButton:SetScript("OnClick", function (self)
    ShowTab(3)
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
        print("AHCC: Open an item's buy page first")
    end
end)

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

local savedScrollFrame = CreateFrame("ScrollFrame", nil, savedBox, "UIPanelScrollFrameTemplate")
savedScrollFrame:SetPoint("TOPLEFT", savedBox, "TOPLEFT", 3, -6)
savedScrollFrame:SetPoint("BOTTOMRIGHT", savedBox, "BOTTOMRIGHT", -31, 6)

local savedContent = CreateFrame("Frame", nil, savedScrollFrame)
savedContent:SetSize(400, 1)
savedScrollFrame:SetScrollChild(savedContent)

StaticPopupDialogs["AHCC_DELETE_LIST"] = {
    text  = "Would you like to delete the current list: %s",
    button1 = "Yes",
    button2 = "No",
    timeout = 0,
    hideOnEscape = true, 
    OnAccept = function (self, data)
        deleteList(data)
    end
}

StaticPopupDialogs["AHCC_REPLACE_LIST"] = {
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
        StaticPopup_Show("AHCC_DELETE_LIST", row.listName, nil, row.listName)
    end)

    row.load = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.load:SetSize(60, 20)
    row.load:SetPoint("RIGHT", row.delete, "LEFT", -4, 0)
    row.load:SetText("Load")
    row.load:SetScript("OnClick", function (self)
        if loadMode == "replace" then
            StaticPopup_Show("AHCC_REPLACE_LIST", row.listName, nil, row.listName)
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
    for name, list in pairs(AHCCDB.savedLists) do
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
        ShowTab(1)
        mainFrame:Show()
    end)
    AuctionHouseFrame:HookScript("OnHide", function (self)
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
SLASH_AHCC1 = "/ahcc"
SlashCmdList["AHCC"] = function ()
    if not AuctionHouseFrame or not AuctionHouseFrame:IsShown() then
        print("AHCC: Open the Auction House first.")
        return
    end
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
    end
end

table.insert(UISpecialFrames, "AHCCMainFrame")