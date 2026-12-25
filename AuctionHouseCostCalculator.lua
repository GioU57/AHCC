if not AHCCDB then
    AHCCDB = {}
end
if not AHCCDB.list then
    AHCCDB.list = {}
end
if not AHCCDB.names then
    AHCCDB.names = {}
end

local function findItem (itemID)
    for index, item in ipairs (AHCCDB.list) do
        if item.itemID == itemID then
            return index
        end
    end
end
local function addItem (itemID, qty)
    local index = findItem(itemID)
    qty = qty or 1
    if index then
        AHCCDB.list[index].qty = AHCCDB.list[index].qty + qty;
    else
        table.insert(AHCCDB.list, {itemID = itemID, qty = qty})
    end
end
local function removeItem (itemID) 
    local index = findItem(itemID)
    if index then
        table.remove(AHCCDB.list, index)
    end
end
local function setQty (itemID, qty)
    local index = findItem(itemID)
    if index then
        AHCCDB.list[index].qty = math.max(1,qty)
    end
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
importCSV:SetText("v")

local addItemButton = CreateFrame("Button", nil, listPanel, "UIPanelButtonTemplate")
addItemButton:SetSize(70, 22)
addItemButton:SetPoint("RIGHT", scanButton, "LEFT", -4, 0)
addItemButton:SetText("Add Item")

local textEntryBox = CreateFrame("EditBox", nil, listPanel, "InputBoxTemplate")
textEntryBox:SetPoint("LEFT", listLabel, "RIGHT", 12, 0)
textEntryBox:SetPoint("RIGHT", addItemButton, "LEFT", -8, 0)
textEntryBox:SetHeight(20)
textEntryBox:SetAutoFocus(false)

addItemButton:SetScript("OnClick", function(self)
    local text = textEntryBox:GetText()
    local itemID = C_Item.GetItemInfoInstant(tonumber(text) or text)
    if itemID then
        addItem(itemID)
        textEntryBox:SetText("")
    else
        print("AHCC: Item was not found")
    end 
end)
hooksecurefunc(ChatFrameUtil, "InsertLink", function(link)
        if textEntryBox:HasFocus() then
            textEntryBox:SetText(link)
        end
end)

textEntryBox:SetScript("OnReceiveDrag", function(self)
    local kind, itemID = GetCursorInfo()
    if kind == "item" then
        addItem(itemID)
        ClearCursor()
    end
end)

local importPanel = CreateFrame("Frame", nil, listPanel, "InsetFrameTemplate")
importPanel:SetPoint("TOPLEFT", listPanel, "TOPLEFT", 4, -30)
importPanel:SetPoint("TOPRIGHT", listPanel, "TOPRIGHT", -4, -30)
importPanel:SetHeight(120)
importPanel:Hide()

local importButton = CreateFrame("Button", nil, importPanel, "UIPanelButtonTemplate")
importButton:SetSize(70, 22)
importButton:SetPoint("TOPRIGHT", importPanel, "BOTTOMRIGHT", 0, -4)
importButton:SetText("Import")

local scrollWheel1 = CreateFrame("ScrollFrame", nil, importPanel, "UIPanelScrollFrameTemplate")
scrollWheel1:SetPoint("BOTTOMRIGHT", importPanel, "BOTTOMRIGHT", -28, 6)
scrollWheel1:SetPoint("TOPLEFT", importPanel, "TOPLEFT", 6, -6)


local pasteBox = CreateFrame("EditBox", nil, scrollWheel1)
pasteBox:SetFontObject("ChatFontNormal")
pasteBox:SetAutoFocus(false)
pasteBox:SetWidth(400)
pasteBox:SetScript("OnEscapePressed", function(self)
    pasteBox:ClearFocus()
end)
pasteBox:SetMultiLine(true)
scrollWheel1:SetScrollChild(pasteBox)

importCSV:SetScript("OnClick", function(self)
    if importPanel:IsShown() then
        importPanel:Hide()
        importCSV:SetText("v")
    else
        importPanel:Show()
        importCSV:SetText("^")
    end
end)

importButton:SetScript("OnClick", function(self)
    local text = pasteBox:GetText()
    for line in text:gmatch("[^\r\n]+") do
        print("Line: ", line)
    end
end)

local professionPanel = CreateFrame("Frame", nil, mainFrame)
professionPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
professionPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local professionLabel = professionPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
professionLabel:SetPoint("TOP", professionPanel, "TOP", 0, -1)
professionLabel:SetText("Professions")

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
        tabButton:SetText("Professions")
    elseif tabNumber == 2 then
        listPanel:Hide()
        professionPanel:Show()
        tabButton:SetText("Shopping List")
    end
end
tabButton:SetScript("OnClick", function(self)
    if listPanel:IsShown() then
        ShowTab(2)
    else 
        ShowTab(1)
    end
end)

local function AttachToAH ()
    mainFrame:SetParent(AuctionHouseFrame)
    mainFrame:SetFrameStrata("HIGH")
    mainFrame:ClearAllPoints()
    local width, height = AuctionHouseFrame:GetSize()
    mainFrame:SetSize(width * .75, height)
    mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
    AuctionHouseFrame:HookScript("OnShow", function(self)
        mainFrame:ClearAllPoints()
        mainFrame:SetPoint("TOPLEFT", AuctionHouseFrame, "TOPRIGHT", 4, 0)
        ShowTab(1)
        mainFrame:Show()
    end)
    AuctionHouseFrame:HookScript("OnHide", function(self)
        mainFrame:Hide()
    end)
end
EventUtil.ContinueOnAddOnLoaded("Blizzard_AuctionHouseUI", AttachToAH)


mainFrame:EnableMouse(true)
mainFrame:SetMovable(true)
mainFrame:RegisterForDrag("LeftButton")

mainFrame:SetScript("OnDragStart", function(self)
    self:StartMoving()
end)

mainFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    self:SetUserPlaced(false)
end)

mainFrame:Hide()
SLASH_AHCC1 = "/ahcc"
SlashCmdList["AHCC"] = function()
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