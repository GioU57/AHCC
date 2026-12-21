-- AuctionHouseCostCalculator.lua
-- Combines the default Cost Calculator window (Search DB, collapsible CSV input,
-- quantity list, grand total, and C_AuctionHouse.ReplicateItems scanner with live
-- elapsed-seconds timer) with a second "Crafting" tab containing the profession
-- recipe browser, cost/1-craft readout, reagent-to-buy queue, and /ahccprof scanner.

local addonName, ns = ...
local recipesByProfessionVararg = select(2, ...)

local recipesByProfession = (ns and ns.recipesByProfession)
    or recipesByProfessionVararg
    or _G.AHCC_RecipesByProfession
    or _G.recipesByProfession
    or {}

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

local function EnsureSettings()
    AHCCDB = AHCCDB or {}
    AHCCDB.prices = AHCCDB.prices or {}
    AHCCDB.customRecipes = AHCCDB.customRecipes or {}
    AHCCDB.settings = AHCCDB.settings or {}
    if AHCCDB.settings.autoOpenAtAH == nil then
        AHCCDB.settings.autoOpenAtAH = true
    end
    if AHCCDB.settings.includeAuctionCut == nil then
        AHCCDB.settings.includeAuctionCut = true
    end
    if AHCCDB.settings.auctionCutPct == nil then
        AHCCDB.settings.auctionCutPct = 5
    end
end

EnsureSettings()

local FormatMoney = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString

local function FormatCopper(copper)
    copper = math.floor((tonumber(copper) or 0) + 0.5)
    local sign = copper < 0 and "-" or ""
    copper = math.abs(copper)

    local gold = math.floor(copper / 10000)
    local silver = math.floor((copper % 10000) / 100)
    local bronze = copper % 100

    if gold > 0 then
        return string.format("%s%dg %ds %dc", sign, gold, silver, bronze)
    elseif silver > 0 then
        return string.format("%s%ds %dc", sign, silver, bronze)
    else
        return string.format("%s%dc", sign, bronze)
    end
end

local function FormatSignedCopper(copper)
    copper = math.floor((tonumber(copper) or 0) + 0.5)
    local isNeg = copper < 0
    local absVal = math.abs(copper)

    local gold = math.floor(absVal / 10000)
    local silver = math.floor((absVal % 10000) / 100)
    local bronze = absVal % 100

    local sign = isNeg and "-" or "+"
    local color = isNeg and "|cffff3b30" or "|cff34c759"

    if gold > 0 then
        return string.format("%s%s%dg %ds %dc|r", color, sign, gold, silver, bronze)
    elseif silver > 0 then
        return string.format("%s%s%ds %dc|r", color, sign, silver, bronze)
    else
        return string.format("%s%s%dc|r", color, sign, bronze)
    end
end

local AHCC = {}
_G.AHCC = AHCC

function AHCC:GetPrice(itemName)
    if not itemName or itemName == "" then return nil end
    EnsureSettings()

    local direct = AHCCDB.prices[itemName]
    if type(direct) == "number" and direct > 0 then
        return direct
    elseif type(direct) == "table" and tonumber(direct.price) and direct.price > 0 then
        return tonumber(direct.price)
    end

    local lowerName = itemName:lower()
    for _, entry in pairs(AHCCDB.prices) do
        if type(entry) == "table" and entry.name and entry.name:lower() == lowerName then
            local p = tonumber(entry.price)
            if p and p > 0 then
                return p
            end
        end
    end

    return nil
end

function AHCC:SetPrice(itemName, copper)
    if not itemName or itemName == "" then return end
    EnsureSettings()
    AHCCDB.prices[itemName] = {
        name = itemName,
        price = tonumber(copper) or 0,
        updated = time(),
    }
    print(string.format("|cffffd100AHCC:|r Set %s = %s", itemName, FormatCopper(copper)))
end

local function GetAllRecipesForProfession(profName)
    local list = {}
    local seen = {}

    local base = recipesByProfession[profName]
    if base then
        for _, recipe in ipairs(base) do
            table.insert(list, recipe)
            seen[recipe.name] = true
        end
    end

    local custom = AHCCDB.customRecipes and AHCCDB.customRecipes[profName]
    if custom then
        for _, recipe in ipairs(custom) do
            if not seen[recipe.name] then
                table.insert(list, recipe)
            end
        end
    end

    return list
end

function AHCC:CalculateRecipeCost(recipe)
    if not recipe or not recipe.mats or #recipe.mats == 0 then
        return nil, {}
    end

    local totalCopper = 0
    local missingPrices = {}

    for _, mat in ipairs(recipe.mats) do
        local unitPrice = self:GetPrice(mat.name)
        local qty = mat.qty or 1
        if unitPrice ~= nil then
            totalCopper = totalCopper + (unitPrice * qty)
        else
            table.insert(missingPrices, mat.name)
        end
    end

    return totalCopper, missingPrices
end

function AHCC:CalculateRecipeMargin(recipe)
    local craftCost, missing = self:CalculateRecipeCost(recipe)
    if craftCost == nil then
        return nil, nil, {}
    end

    local outName = recipe.outputName or recipe.name
    local outQty = math.max(1, tonumber(recipe.outputQty) or 1)
    local outputUnitPrice = self:GetPrice(outName)

    local allMissing = {}
    for _, m in ipairs(missing) do
        table.insert(allMissing, m)
    end
    if outputUnitPrice == nil then
        table.insert(allMissing, outName .. " (output)")
        return craftCost, nil, allMissing
    end

    local grossRevenue = outputUnitPrice * outQty
    local netRevenue = grossRevenue
    if AHCCDB.settings and AHCCDB.settings.includeAuctionCut then
        local cutPct = tonumber(AHCCDB.settings.auctionCutPct) or 5
        netRevenue = grossRevenue * (1 - (cutPct / 100))
    end

    return craftCost, netRevenue - craftCost, {}
end

-- Cost and margin normalized to 1 output unit (or 1 craft batch if outputQty == 1)
function AHCC:CalculateRecipePerCraft(recipe)
    local craftCost, margin, missing = self:CalculateRecipeMargin(recipe)
    if craftCost == nil then
        return nil, nil, nil, missing
    end
    local outQty = math.max(1, tonumber(recipe and recipe.outputQty) or 1)
    return craftCost / outQty, margin and (margin / outQty) or nil, outQty, missing
end

-- ============================================================================
-- Main Frame & Tab Container
-- ============================================================================
local mainFrame = CreateFrame("Frame", "AHCCMainFrame", UIParent, "BasicFrameTemplateWithInset")
mainFrame:SetSize(640, 560)
mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
mainFrame.TitleBg:SetHeight(30)
mainFrame.title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
mainFrame.title:SetPoint("TOPLEFT", mainFrame.TitleBg, "TOPLEFT", 8, -3)
mainFrame.title:SetText("Auction House Cost Calculator")
mainFrame:Hide()
mainFrame:EnableMouse(true)
mainFrame:SetMovable(true)
mainFrame:RegisterForDrag("LeftButton")
mainFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
mainFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
mainFrame:SetScript("OnShow", function() PlaySound(808) end)
mainFrame:SetScript("OnHide", function() PlaySound(808) end)

local function AnchorWindow()
    mainFrame:ClearAllPoints()
    local ahFrame = _G.AuctionFrame or _G.AuctionHouseFrame
    if ahFrame and ahFrame:IsShown() then
        mainFrame:SetPoint("LEFT", ahFrame, "RIGHT", 6, 0)
    else
        mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

local tabCalc = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
tabCalc:SetSize(130, 24)
tabCalc:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 14, -30)
tabCalc:SetText("Shopping List")

local tabCrafting = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
tabCrafting:SetSize(120, 24)
tabCrafting:SetPoint("LEFT", tabCalc, "RIGHT", 6, 0)
tabCrafting:SetText("Crafting")

local calcPanel = CreateFrame("Frame", nil, mainFrame)
calcPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 0, -58)
calcPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", 0, 0)

local craftingPanel = CreateFrame("Frame", nil, mainFrame)
craftingPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 0, -58)
craftingPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", 0, 0)
craftingPanel:Hide()

local activeTab = "calc"

-- ============================================================================
-- TAB 1: Shopping List / Cost Calculator
-- ============================================================================
local searchLabel = calcPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
searchLabel:SetPoint("TOPLEFT", calcPanel, "TOPLEFT", 15, -4)
searchLabel:SetText("Search saved AH prices (or paste CSV below):")

local toggleCsvBtn = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
toggleCsvBtn:SetSize(80, 20)
toggleCsvBtn:SetPoint("TOPRIGHT", calcPanel, "TOPRIGHT", -15, 0)
toggleCsvBtn:SetText("Hide CSV")

local searchBox = CreateFrame("EditBox", "AHCCSearchBox", calcPanel, "InputBoxTemplate")
searchBox:SetSize(370, 22)
searchBox:SetPoint("TOPLEFT", calcPanel, "TOPLEFT", 20, -22)
searchBox:SetAutoFocus(false)
searchBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

local addItemBtn = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
addItemBtn:SetSize(95, 22)
addItemBtn:SetPoint("LEFT", searchBox, "RIGHT", 8, 0)
addItemBtn:SetText("Add Item")

local scanBtn = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
scanBtn:SetSize(95, 22)
scanBtn:SetPoint("LEFT", addItemBtn, "RIGHT", 6, 0)
scanBtn:SetText("Scan AH")

local statusText = calcPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
statusText:SetPoint("TOPLEFT", calcPanel, "TOPLEFT", 15, -48)
statusText:SetText("Saved items in DB: 0")

local editBg = CreateFrame("Frame", nil, calcPanel, "BackdropTemplate")
editBg:SetPoint("TOPLEFT", calcPanel, "TOPLEFT", 15, -66)
editBg:SetPoint("TOPRIGHT", calcPanel, "TOPRIGHT", -15, -66)
editBg:SetHeight(100)
editBg:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
editBg:SetBackdropColor(0, 0, 0, 0.5)
editBg:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

local scrollFrame = CreateFrame("ScrollFrame", "AHCCScrollFrame", editBg, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", editBg, "TOPLEFT", 8, -8)
scrollFrame:SetPoint("BOTTOMRIGHT", editBg, "BOTTOMRIGHT", -28, 8)

local editBox = CreateFrame("EditBox", "AHCCEditBox", scrollFrame)
editBox:SetMultiLine(true)
editBox:SetFontObject(ChatFontNormal)
editBox:SetWidth(560)
editBox:SetAutoFocus(false)
editBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
scrollFrame:SetScrollChild(editBox)

editBg:EnableMouse(true)
editBg:SetScript("OnMouseDown", function() editBox:SetFocus() end)

local listLabel = calcPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
listLabel:SetPoint("TOPLEFT", editBg, "BOTTOMLEFT", 0, -10)
listLabel:SetText("Adjust quantities for each item:")

local listBg = CreateFrame("Frame", nil, calcPanel, "BackdropTemplate")
listBg:SetPoint("TOPLEFT", listLabel, "BOTTOMLEFT", 0, -5)
listBg:SetPoint("BOTTOMRIGHT", calcPanel, "BOTTOMRIGHT", -15, 70)
listBg:SetBackdrop({
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
listBg:SetBackdropColor(0, 0, 0, 0.35)
listBg:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

local listScroll = CreateFrame("ScrollFrame", "AHCCListScrollFrame", listBg, "UIPanelScrollFrameTemplate")
listScroll:SetPoint("TOPLEFT", listBg, "TOPLEFT", 8, -8)
listScroll:SetPoint("BOTTOMRIGHT", listBg, "BOTTOMRIGHT", -28, 8)

local listContent = CreateFrame("Frame", nil, listScroll)
listContent:SetSize(560, 1)
listScroll:SetScrollChild(listContent)

local csvHidden = false
local function SetCsvHidden(hidden)
    csvHidden = hidden
    listLabel:ClearAllPoints()
    if csvHidden then
        editBg:Hide()
        listLabel:SetPoint("TOPLEFT", calcPanel, "TOPLEFT", 15, -68)
        toggleCsvBtn:SetText("Show CSV")
    else
        editBg:Show()
        listLabel:SetPoint("TOPLEFT", editBg, "BOTTOMLEFT", 0, -10)
        toggleCsvBtn:SetText("Hide CSV")
    end
end

toggleCsvBtn:SetScript("OnClick", function() SetCsvHidden(not csvHidden) end)

local totalText = calcPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
totalText:SetPoint("BOTTOMLEFT", calcPanel, "BOTTOMLEFT", 15, 42)
totalText:SetText("Total: " .. FormatMoney(0))

local parsedItems = {}
local itemRows = {}

local function UpdateDbStatus()
    local count = 0
    if AHCCDB and AHCCDB.prices then
        for _ in pairs(AHCCDB.prices) do count = count + 1 end
    end
    statusText:SetText(string.format("Saved items in DB: %d", count))
end

local function UpdateGrandTotal()
    local total = 0
    local totalQty = 0
    for _, item in ipairs(parsedItems) do
        local qty = tonumber(item.qty) or 0
        total = total + ((item.price or 0) * qty)
        totalQty = totalQty + qty
    end
    totalText:SetText(string.format("Total (%d items): %s", totalQty, FormatMoney(total)))
end

local FindItemIDByName
local SearchAuctionHouseForItem

local function CreateItemRow(index)
    local row = CreateFrame("Frame", nil, listContent)
    row:SetSize(560, 28)
    row:SetPoint("TOPLEFT", listContent, "TOPLEFT", 0, -(index - 1) * 30)
    row:EnableMouse(true)

    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(index % 2 == 0 and 1 or 0, index % 2 == 0 and 1 or 0, index % 2 == 0 and 1 or 0, index % 2 == 0 and 0.05 or 0.1)

    local removeBtn = CreateFrame("Button", nil, row)
    removeBtn:SetSize(18, 18)
    removeBtn:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    removeBtn:SetNormalTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Up")
    removeBtn:SetHighlightTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Highlight")
    removeBtn:SetPushedTexture("Interface\\Buttons\\UI-GroupLoot-Pass-Down")
    removeBtn:Hide()
    row.removeBtn = removeBtn

    local nameBtn = CreateFrame("Button", nil, row)
    nameBtn:SetPoint("LEFT", row, "LEFT", 4, 0)
    nameBtn:SetSize(277, 24)
    nameBtn:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.nameBtn = nameBtn

    row.nameText = nameBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.nameText:SetPoint("LEFT", nameBtn, "LEFT", 2, 0)
    row.nameText:SetWidth(275)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)

    nameBtn:SetScript("OnEnter", function() removeBtn:Show() end)
    nameBtn:SetScript("OnLeave", function()
        if not row:IsMouseOver() and not removeBtn:IsMouseOver() then removeBtn:Hide() end
    end)

    local qtyBox = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
    qtyBox:SetSize(42, 20)
    qtyBox:SetPoint("LEFT", row.nameText, "RIGHT", 10, 0)
    qtyBox:SetAutoFocus(false)
    qtyBox:SetNumeric(true)
    qtyBox:SetJustifyH("CENTER")
    local function FocusAdjacentQtyBox(dir)
        if #parsedItems == 0 then return end
        local nextIdx = index + dir
        if nextIdx < 1 then
            nextIdx = #parsedItems
        elseif nextIdx > #parsedItems then
            nextIdx = 1
        end
        local nextRow = itemRows[nextIdx]
        if nextRow and nextRow.qtyBox and nextRow:IsShown() then
            nextRow.qtyBox:SetFocus()
            nextRow.qtyBox:HighlightText()
            local rowTop = (nextIdx - 1) * 30
            local rowBottom = rowTop + 28
            local viewTop = listScroll:GetVerticalScroll()
            local viewHeight = listScroll:GetHeight()
            if rowTop < viewTop then
                listScroll:SetVerticalScroll(rowTop)
            elseif rowBottom > viewTop + viewHeight then
                listScroll:SetVerticalScroll(math.max(0, rowBottom - viewHeight))
            end
        end
    end

    qtyBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    qtyBox:SetScript("OnTabPressed", function()
        local dir = (IsShiftKeyDown and IsShiftKeyDown()) and -1 or 1
        FocusAdjacentQtyBox(dir)
    end)
    qtyBox:SetScript("OnEnterPressed", function()
        FocusAdjacentQtyBox(1)
    end)
    row.qtyBox = qtyBox

    local upBtn = CreateFrame("Button", nil, row)
    upBtn:SetSize(16, 12)
    upBtn:SetPoint("BOTTOMLEFT", qtyBox, "RIGHT", 3, 0)
    upBtn:SetNormalTexture("Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Up")
    upBtn:SetPushedTexture("Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Down")
    upBtn:SetHighlightTexture("Interface\\Buttons\\UI-ScrollBar-ScrollUpButton-Highlight")
    row.upBtn = upBtn

    local downBtn = CreateFrame("Button", nil, row)
    downBtn:SetSize(16, 12)
    downBtn:SetPoint("TOPLEFT", qtyBox, "RIGHT", 3, 0)
    downBtn:SetNormalTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Up")
    downBtn:SetPushedTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Down")
    downBtn:SetHighlightTexture("Interface\\Buttons\\UI-ScrollBar-ScrollDownButton-Highlight")
    row.downBtn = downBtn

    row.subtotalText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.subtotalText:SetPoint("RIGHT", removeBtn, "LEFT", -6, 0)
    row.subtotalText:SetWidth(160)
    row.subtotalText:SetJustifyH("RIGHT")

    row:SetScript("OnEnter", function() removeBtn:Show() end)
    row:SetScript("OnLeave", function()
        if not removeBtn:IsMouseOver() then removeBtn:Hide() end
    end)
    removeBtn:SetScript("OnEnter", function() removeBtn:Show() end)
    removeBtn:SetScript("OnLeave", function()
        if not row:IsMouseOver() then removeBtn:Hide() end
    end)

    return row
end

local function RefreshItemList()
    for _, row in ipairs(itemRows) do row:Hide() end

    for i, item in ipairs(parsedItems) do
        local row = itemRows[i]
        if not row then
            row = CreateItemRow(i)
            itemRows[i] = row
        end

        row.nameText:SetText(item.name)
        if row.nameBtn then
            row.nameBtn:SetScript("OnClick", function()
                local itemID = item.itemID or FindItemIDByName(item.name)
                SearchAuctionHouseForItem(item.name, itemID, item.qty)
            end)
        end
        row.qtyBox:SetText(tostring(item.qty))
        row.subtotalText:SetText(FormatMoney((item.price or 0) * (item.qty or 0)))

        local function ApplyQuantity(newQty)
            newQty = math.max(0, math.floor(tonumber(newQty) or 0))
            item.qty = newQty
            row.subtotalText:SetText(FormatMoney((item.price or 0) * item.qty))
            UpdateGrandTotal()
        end

        row.qtyBox:SetScript("OnTextChanged", function(self, userInput)
            if userInput then ApplyQuantity(self:GetText()) end
        end)
        row.upBtn:SetScript("OnClick", function()
            local newQty = (tonumber(item.qty) or 0) + 1
            row.qtyBox:SetText(tostring(newQty))
            ApplyQuantity(newQty)
        end)
        row.downBtn:SetScript("OnClick", function()
            local newQty = math.max(0, (tonumber(item.qty) or 0) - 1)
            row.qtyBox:SetText(tostring(newQty))
            ApplyQuantity(newQty)
        end)

        row.removeBtn:SetScript("OnClick", function()
            table.remove(parsedItems, i)
            RefreshItemList()
        end)
        row.removeBtn:Hide()

        row:Show()
    end

    listContent:SetHeight(math.max(1, #parsedItems * 30))
    UpdateGrandTotal()
end

local function ParseCSV(text)
    wipe(parsedItems)
    for line in (text or ""):gmatch("[^\r\n]+") do
        local price, name = line:match('^(%d+),"(.-)"')
        if price and name then
            table.insert(parsedItems, { name = name, price = tonumber(price), qty = 1 })
        end
    end
end

local function TokenizeQuery(str)
    local tokens = {}
    for token in (str or ""):lower():gmatch("%w+") do
        table.insert(tokens, token)
    end
    return tokens
end

local function ScoreItemMatch(entryName, lowerQuery, tokens)
    if entryName == "" then return nil end
    if entryName == lowerQuery then return 0 end

    local subPos = entryName:find(lowerQuery, 1, true)
    if subPos then
        return 100 + subPos + (#entryName * 0.01)
    end

    if #tokens > 0 then
        local words = {}
        for w in entryName:gmatch("%w+") do
            table.insert(words, w)
        end

        local matchedAll = true
        local penalty = 0
        for _, tok in ipairs(tokens) do
            local tokMatched = false
            for wIdx, w in ipairs(words) do
                if w:sub(1, #tok) == tok then
                    tokMatched = true
                    penalty = penalty + wIdx
                    break
                elseif w:find(tok, 1, true) then
                    tokMatched = true
                    penalty = penalty + wIdx + 10
                    break
                end
            end
            if not tokMatched then
                matchedAll = false
                break
            end
        end

        if matchedAll then
            return 500 + penalty + (#entryName * 0.01)
        end
    end

    return nil
end

local IsRecipeItemName

local function AddItemFromDB()
    local query = strtrim(searchBox:GetText() or "")
    if query == "" then return end

    local lowerQuery = query:lower()
    local tokens = TokenizeQuery(lowerQuery)
    local bestMatch = nil
    local bestScore = nil

    for key, entry in pairs(AHCCDB.prices or {}) do
        local name, price
        if type(entry) == "table" and entry.name then
            name = entry.name
            price = tonumber(entry.price)
        elseif type(entry) == "number" and type(key) == "string" then
            name = key
            price = entry
        end

        if name and price and not IsRecipeItemName(name) then
            local score = ScoreItemMatch(name:lower(), lowerQuery, tokens)
            if score and (not bestScore or score < bestScore) then
                bestScore = score
                bestMatch = { name = name, price = price }
                if score == 0 then break end
            end
        end
    end

    if bestMatch then
        table.insert(parsedItems, { name = bestMatch.name, price = bestMatch.price, qty = 1 })
        searchBox:SetText("")
        searchBox:ClearFocus()
        RefreshItemList()
        statusText:SetText("Added: " .. bestMatch.name .. " (" .. FormatMoney(bestMatch.price) .. ")")
    else
        statusText:SetText("|cffff5555Not found in DB:|r " .. query)
    end
end

addItemBtn:SetScript("OnClick", AddItemFromDB)
searchBox:SetScript("OnEnterPressed", AddItemFromDB)

local calcButton = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
calcButton:SetSize(130, 25)
calcButton:SetPoint("BOTTOMLEFT", calcPanel, "BOTTOMLEFT", 15, 12)
calcButton:SetText("Load CSV Items")
calcButton:SetScript("OnClick", function()
    ParseCSV(editBox:GetText())
    RefreshItemList()
    if #parsedItems > 0 then SetCsvHidden(true) end
end)

local clearButton = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
clearButton:SetSize(80, 25)
clearButton:SetPoint("LEFT", calcButton, "RIGHT", 10, 0)
clearButton:SetText("Clear")

local buyNextBtn = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
buyNextBtn:SetSize(110, 25)
buyNextBtn:SetPoint("LEFT", clearButton, "RIGHT", 10, 0)
buyNextBtn:SetText("Buy Next")

local markBoughtBtn = CreateFrame("Button", nil, calcPanel, "UIPanelButtonTemplate")
markBoughtBtn:SetSize(95, 25)
markBoughtBtn:SetPoint("LEFT", buyNextBtn, "RIGHT", 6, 0)
markBoughtBtn:SetText("Mark Bought")

local buyQueueStatus = calcPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
buyQueueStatus:SetPoint("LEFT", markBoughtBtn, "RIGHT", 10, 0)
buyQueueStatus:SetText("")

local scanFrame = CreateFrame("Frame")
local auctionHouseOpen = false

-- ============================================================================
-- Buy Next Queue + Confirmation Dialogue
-- ============================================================================
local buyQueue = {}
local buyQueueIdx = 1
local pendingPurchase = nil
local searchingQueueEntry = false
local ShowBuyConfirmDialog

IsRecipeItemName = function(name)
    if type(name) ~= "string" then return false end
    local lower = name:lower()
    return lower:match("^%s*recipe:") or lower:match("^%s*plans:")
        or lower:match("^%s*schematic:") or lower:match("^%s*pattern:")
        or lower:match("^%s*formula:") or lower:match("^%s*design:")
        or lower:match("^%s*manual:") or lower:match("^%s*technique:")
        or lower:match("^%s*recipe%s+") or lower:match("^%s*plans%s+")
        or lower:match("^%s*pattern%s+") or lower:match("^%s*formula%s+")
        or lower:match("^%s*schematic%s+") or lower:match("^%s*design%s+")
        or false
end

FindItemIDByName = function(targetName)
    if not targetName or targetName == "" then return nil end
    local lower = targetName:lower()
    for key, entry in pairs(AHCCDB.prices or {}) do
        if type(key) == "number" and type(entry) == "table" and entry.name
            and not IsRecipeItemName(entry.name)
            and entry.name:lower() == lower then
            return key
        end
    end
    return nil
end

local function RebuildBuyQueue()
    wipe(buyQueue)
    buyQueueIdx = 1
    pendingPurchase = nil
    searchingQueueEntry = false
    for _, item in ipairs(parsedItems) do
        local qty = tonumber(item.qty) or 0
        if qty > 0 then
            table.insert(buyQueue, {
                name = item.name,
                itemID = item.itemID or FindItemIDByName(item.name),
                remaining = qty,
                maxUnitPrice = item.price,
            })
        end
    end
    if #buyQueue == 0 then
        buyQueueStatus:SetText("")
        buyNextBtn:SetText("Buy Next")
    else
        buyQueueStatus:SetText(string.format("Queue: 0/%d", #buyQueue))
    end
end

local function UpdateBuyQueueStatus()
    if pendingPurchase then
        buyNextBtn:SetText(string.format("Confirm Buy (%d/%d)", buyQueueIdx, #buyQueue))
        buyQueueStatus:SetText(string.format("READY: %dx %s for %s",
            pendingPurchase.qty, pendingPurchase.name, FormatMoney(pendingPurchase.totalPrice or 0)))
        return
    end
    if #buyQueue == 0 then
        buyQueueStatus:SetText("")
        buyNextBtn:SetText("Buy Next")
        return
    end
    if buyQueueIdx > #buyQueue then
        buyQueueStatus:SetText("|cff34c759Queue complete!|r")
        buyNextBtn:SetText("Buy Next")
        return
    end
    local entry = buyQueue[buyQueueIdx]
    buyNextBtn:SetText(string.format("Buy Next (%d/%d)", buyQueueIdx, #buyQueue))
    buyQueueStatus:SetText(string.format("%dx %s (<= %s)",
        entry.remaining, entry.name, FormatMoney(entry.maxUnitPrice or 0)))
end

local function ConfirmPendingPurchase()
    if not pendingPurchase then return false end
    local p = pendingPurchase
    pendingPurchase = nil

    if not auctionHouseOpen then
        statusText:SetText("|cffff5555Open the Auction House first.|r")
        UpdateBuyQueueStatus()
        return true
    end

    if p.kind == "commodity" and C_AuctionHouse and C_AuctionHouse.ConfirmCommoditiesPurchase then
        local ok, err = pcall(C_AuctionHouse.ConfirmCommoditiesPurchase, p.itemID, p.qty)
        if ok then
            statusText:SetText(string.format("Confirming %dx %s...", p.qty, p.name))
        else
            statusText:SetText("|cffff5555Purchase failed:|r " .. tostring(err))
        end
    elseif p.kind == "item" and C_AuctionHouse and C_AuctionHouse.PlaceBid then
        local ok, err = pcall(C_AuctionHouse.PlaceBid, p.auctionID, p.totalPrice)
        if ok then
            statusText:SetText(string.format("Buying 1x %s for %s...", p.name, FormatMoney(p.totalPrice)))
        else
            statusText:SetText("|cffff5555Purchase failed:|r " .. tostring(err))
        end
    else
        statusText:SetText("|cffff5555Purchase API unavailable on this client.|r")
    end

    UpdateBuyQueueStatus()
    return true
end

StaticPopupDialogs["AHCC_CONFIRM_AH_BUY"] = {
    text = "%s",
    button1 = "Buy",
    button2 = "Cancel",
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
    OnAccept = function(_, data)
        if data then pendingPurchase = data end
        ConfirmPendingPurchase()
    end,
    OnCancel = function()
        pendingPurchase = nil
        UpdateBuyQueueStatus()
    end,
}

ShowBuyConfirmDialog = function(p)
    if not p then return end
    pendingPurchase = p
    local label = p.kind == "commodity"
        and string.format("Buy %dx %s on the Auction House for %s (%s/ea)?",
            p.qty, p.name, FormatMoney(p.totalPrice), FormatMoney(p.unitPrice))
        or string.format("Buy 1x %s on the Auction House for %s?",
            p.name, FormatMoney(p.totalPrice))
    if StaticPopup_Show then
        StaticPopup_Show("AHCC_CONFIRM_AH_BUY", label, nil, p)
    end
end

local function SyncQueueQtyFromParsedItems()
    for _, qEntry in ipairs(buyQueue) do
        for _, pItem in ipairs(parsedItems) do
            if pItem.name == qEntry.name then
                qEntry.remaining = tonumber(pItem.qty) or 0
                qEntry.maxUnitPrice = pItem.price
                break
            end
        end
    end
end

local pendingQtyToFill = nil
local pendingItemNameToSelect = nil
local pendingItemIDToSelect = nil

local function FillAuctionHouseQtyBox(qty)
    if not qty or tonumber(qty) == nil or tonumber(qty) <= 0 then return false end
    qty = math.floor(tonumber(qty))
    local qtyStr = tostring(qty)

    local candidates = {
        _G.AuctionHouseFrame
            and _G.AuctionHouseFrame.CommoditiesBuyFrame
            and _G.AuctionHouseFrame.CommoditiesBuyFrame.BuyDisplay
            and _G.AuctionHouseFrame.CommoditiesBuyFrame.BuyDisplay.QuantityInput
            and _G.AuctionHouseFrame.CommoditiesBuyFrame.BuyDisplay.QuantityInput.InputBox,
        _G.AuctionHouseCommoditiesBuyFrame
            and _G.AuctionHouseCommoditiesBuyFrame.BuyDisplay
            and _G.AuctionHouseCommoditiesBuyFrame.BuyDisplay.QuantityInput
            and _G.AuctionHouseCommoditiesBuyFrame.BuyDisplay.QuantityInput.InputBox,
        _G.AuctionFrameBrowse and _G.BrowseMaxQuantity,
        _G.AuctionFrameBrowse and _G.BrowseQuantity,
        _G.AuctionFrameBuyQuantity,
    }

    local filled = false
    for _, box in ipairs(candidates) do
        if box and box.IsShown and box:IsShown() and box.SetText then
            if box.SetNumber then pcall(box.SetNumber, box, qty) end
            pcall(box.SetText, box, qtyStr)
            local onChange = box.GetScript and box:GetScript("OnTextChanged")
            if onChange then pcall(onChange, box, true) end
            filled = true
            break
        end
    end

    local commBuy = _G.AuctionHouseFrame and _G.AuctionHouseFrame.CommoditiesBuyFrame
    if commBuy and commBuy.BuyDisplay and commBuy.BuyDisplay.SetQuantity then
        pcall(commBuy.BuyDisplay.SetQuantity, commBuy.BuyDisplay, qty)
        filled = true
    end
    return filled
end

local function ScheduleQtyFill(qty, triesLeft)
    if not qty or qty <= 0 then return end
    if FillAuctionHouseQtyBox(qty) then return end
    triesLeft = (triesLeft or 6) - 1
    if triesLeft > 0 and C_Timer and C_Timer.After then
        C_Timer.After(0.15, function() ScheduleQtyFill(qty, triesLeft) end)
    end
end

local function SelectAuctionHouseItem(itemID, qty)
    if not itemID or not _G.AuctionHouseFrame then return false end
    if C_AuctionHouse and C_AuctionHouse.MakeItemKey then
        local itemKey = C_AuctionHouse.MakeItemKey(itemID)
        if _G.AuctionHouseFrame.SelectBrowseResult then
            local ok = pcall(_G.AuctionHouseFrame.SelectBrowseResult, _G.AuctionHouseFrame, itemKey)
            if ok then
                ScheduleQtyFill(qty, 8)
                return true
            end
        end
    end
    return false
end

local function StripRecipePrefixes(name)
    if not name or name == "" then return name end
    local cleaned = name:gsub("^%a+:%s*", "")
    return strtrim(cleaned)
end

SearchAuctionHouseForItem = function(itemName, itemID, qty)
    if not itemName or itemName == "" then return false end
    local queryName = StripRecipePrefixes(itemName)

    local ahFrame = _G.AuctionHouseFrame or _G.AuctionFrame
    local isOpen = auctionHouseOpen or (ahFrame and ahFrame.IsShown and ahFrame:IsShown())
    if not isOpen then
        statusText:SetText(string.format("Open AH to search: %s", itemName))
        return false
    end

    pendingQtyToFill = (qty and tonumber(qty) and tonumber(qty) > 0) and math.floor(tonumber(qty)) or nil
    pendingItemNameToSelect = itemName
    pendingItemIDToSelect = itemID or FindItemIDByName(itemName)

    if _G.AuctionHouseFrame and _G.AuctionHouseFrame.SetDisplayMode and _G.AuctionHouseFrameDisplayMode then
        pcall(_G.AuctionHouseFrame.SetDisplayMode, _G.AuctionHouseFrame, _G.AuctionHouseFrameDisplayMode.Buy)
    end

    local selectedDirectly = false
    if pendingItemIDToSelect then
        selectedDirectly = SelectAuctionHouseItem(pendingItemIDToSelect, pendingQtyToFill)
    end

    local didSearch = selectedDirectly
    local searchBar = _G.AuctionHouseFrame and _G.AuctionHouseFrame.SearchBar
    if searchBar then
        local sb = searchBar.SearchBox
        if sb and sb.SetText then
            pcall(sb.SetText, sb, queryName)
            if sb.ClearFocus then pcall(sb.ClearFocus, sb) end
            didSearch = true
        end
        if not selectedDirectly then
            if searchBar.StartSearch then
                didSearch = pcall(searchBar.StartSearch, searchBar) or didSearch
            elseif searchBar.SearchButton and searchBar.SearchButton.Click then
                didSearch = pcall(searchBar.SearchButton.Click, searchBar.SearchButton) or didSearch
            end
        end
    end

    if not didSearch and C_AuctionHouse and C_AuctionHouse.SendBrowseQuery then
        didSearch = pcall(C_AuctionHouse.SendBrowseQuery, {
            searchString = queryName,
            sorts = {},
            filters = {},
        })
    end

    if pendingQtyToFill then ScheduleQtyFill(pendingQtyToFill, 8) end
    return didSearch
end

local function TriggerBuyNext()
    if pendingPurchase then
        ShowBuyConfirmDialog(pendingPurchase)
        return
    end

    if #buyQueue == 0 or buyQueueIdx > #buyQueue then
        RebuildBuyQueue()
    end
    if #buyQueue == 0 then
        statusText:SetText("|cffff5555Queue is empty — add items with qty > 0.|r")
        return
    end

    SyncQueueQtyFromParsedItems()
    local entry = buyQueue[buyQueueIdx]
    while entry and (tonumber(entry.remaining) or 0) <= 0 do
        buyQueueIdx = buyQueueIdx + 1
        entry = buyQueue[buyQueueIdx]
    end
    if not entry then
        UpdateBuyQueueStatus()
        return
    end

    searchingQueueEntry = true
    UpdateBuyQueueStatus()
    SearchAuctionHouseForItem(entry.name, entry.itemID, entry.remaining)
end

local function AdvanceBuyQueue(boughtQty)
    if #buyQueue == 0 or buyQueueIdx > #buyQueue then return end
    local entry = buyQueue[buyQueueIdx]
    entry.remaining = math.max(0, (entry.remaining or 0) - (boughtQty or entry.remaining or 1))
    if entry.remaining <= 0 then
        buyQueueIdx = buyQueueIdx + 1
    end
    pendingPurchase = nil
    searchingQueueEntry = false
    UpdateBuyQueueStatus()
end

local function MarkCurrentBought()
    if #buyQueue == 0 or buyQueueIdx > #buyQueue then
        RebuildBuyQueue()
        UpdateBuyQueueStatus()
        return
    end
    pendingPurchase = nil
    searchingQueueEntry = false
    AdvanceBuyQueue(buyQueue[buyQueueIdx].remaining)
end

buyNextBtn:SetScript("OnClick", TriggerBuyNext)
markBoughtBtn:SetScript("OnClick", MarkCurrentBought)

clearButton:SetScript("OnClick", function()
    editBox:SetText("")
    editBox:ClearFocus()
    wipe(parsedItems)
    wipe(buyQueue)
    buyQueueIdx = 1
    pendingPurchase = nil
    searchingQueueEntry = false
    UpdateBuyQueueStatus()
    RefreshItemList()
    SetCsvHidden(false)
end)

-- ============================================================================
-- TAB 2: Crafting (Per-1-Craft Cost + Queue Reagents to AH)
-- ============================================================================
local selectedProfession = "Alchemy"
local selectedRecipe = nil
local craftSearchFilter = ""
local craftCount = 1

local profButtons = {}
for i, prof in ipairs(PROFESSION_ORDER) do
    local btn = CreateFrame("Button", nil, craftingPanel, "UIPanelButtonTemplate")
    btn:SetSize(74, 22)
    if i <= 5 then
        btn:SetPoint("TOPLEFT", craftingPanel, "TOPLEFT", 14 + (i - 1) * 77, -4)
    else
        btn:SetPoint("TOPLEFT", craftingPanel, "TOPLEFT", 14 + (i - 6) * 77, -28)
    end
    btn:SetText(prof == "First Aid" and "FirstAid" or prof)
    btn:SetScript("OnClick", function()
        selectedProfession = prof
        selectedRecipe = nil
        AHCC:RefreshCrafting()
    end)
    profButtons[prof] = btn
end

local cutCheck = CreateFrame("CheckButton", nil, craftingPanel, "UICheckButtonTemplate")
cutCheck:SetPoint("TOPRIGHT", craftingPanel, "TOPRIGHT", -110, -2)
cutCheck:SetChecked(AHCCDB.settings.includeAuctionCut)
cutCheck.text = cutCheck:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
cutCheck.text:SetPoint("LEFT", cutCheck, "RIGHT", 2, 0)
cutCheck.text:SetText("5% AH Cut")
cutCheck:SetScript("OnClick", function(self)
    AHCCDB.settings.includeAuctionCut = self:GetChecked() and true or false
    AHCC:RefreshCrafting()
end)

local craftSearchBox = CreateFrame("EditBox", nil, craftingPanel, "InputBoxTemplate")
craftSearchBox:SetSize(210, 20)
craftSearchBox:SetPoint("TOPLEFT", craftingPanel, "TOPLEFT", 20, -56)
craftSearchBox:SetAutoFocus(false)
craftSearchBox:SetScript("OnTextChanged", function(self)
    craftSearchFilter = self:GetText() or ""
    AHCC:RefreshCrafting()
end)

local recipeListPanel = CreateFrame("Frame", nil, craftingPanel, "InsetFrameTemplate")
recipeListPanel:SetSize(250, 395)
recipeListPanel:SetPoint("TOPLEFT", craftingPanel, "TOPLEFT", 14, -82)

local recipeScroll = CreateFrame("ScrollFrame", "AHCCRecipeScrollFrame", recipeListPanel, "UIPanelScrollFrameTemplate")
recipeScroll:SetPoint("TOPLEFT", recipeListPanel, "TOPLEFT", 4, -4)
recipeScroll:SetPoint("BOTTOMRIGHT", recipeListPanel, "BOTTOMRIGHT", -24, 4)

local recipeChild = CreateFrame("Frame", nil, recipeScroll)
recipeChild:SetSize(215, 1)
recipeScroll:SetScrollChild(recipeChild)
local recipeRows = {}

local detailPanel = CreateFrame("Frame", nil, craftingPanel, "InsetFrameTemplate")
detailPanel:SetPoint("TOPLEFT", recipeListPanel, "TOPRIGHT", 8, 0)
detailPanel:SetPoint("BOTTOMRIGHT", craftingPanel, "BOTTOMRIGHT", -14, 14)

local recipeTitle = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
recipeTitle:SetPoint("TOPLEFT", detailPanel, "TOPLEFT", 14, -14)
recipeTitle:SetText("Select a recipe")

local outputInfo = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
outputInfo:SetPoint("TOPLEFT", recipeTitle, "BOTTOMLEFT", 0, -6)
outputInfo:SetText("")

local costLine = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
costLine:SetPoint("TOPLEFT", outputInfo, "BOTTOMLEFT", 0, -14)
costLine:SetText("Cost / 1 Craft: --")

local marginLine = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
marginLine:SetPoint("TOPLEFT", costLine, "BOTTOMLEFT", 0, -8)
marginLine:SetText("Est. Profit/Loss / 1 Craft: --")

local matsHeader = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
matsHeader:SetPoint("TOPLEFT", marginLine, "BOTTOMLEFT", 0, -16)
matsHeader:SetText("Reagents (unit AH price x qty = subtotal):")

local matsText = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
matsText:SetPoint("TOPLEFT", matsHeader, "BOTTOMLEFT", 0, -8)
matsText:SetJustifyH("LEFT")
matsText:SetWidth(320)
matsText:SetText("")

local craftQtyBox = CreateFrame("EditBox", nil, detailPanel, "InputBoxTemplate")
craftQtyBox:SetSize(40, 22)
craftQtyBox:SetPoint("BOTTOMLEFT", detailPanel, "BOTTOMLEFT", 20, 48)
craftQtyBox:SetAutoFocus(false)
craftQtyBox:SetNumeric(true)
craftQtyBox:SetText("1")
craftQtyBox:SetScript("OnTextChanged", function(self, userInput)
    if userInput then
        craftCount = math.max(1, math.floor(tonumber(self:GetText()) or 1))
    end
end)

local queueReagentsBtn = CreateFrame("Button", nil, detailPanel, "UIPanelButtonTemplate")
queueReagentsBtn:SetSize(150, 24)
queueReagentsBtn:SetPoint("LEFT", craftQtyBox, "RIGHT", 8, 0)
queueReagentsBtn:SetText("Queue Reagents to AH")

local scanProfBtn = CreateFrame("Button", nil, detailPanel, "UIPanelButtonTemplate")
scanProfBtn:SetSize(150, 24)
scanProfBtn:SetPoint("BOTTOMLEFT", detailPanel, "BOTTOMLEFT", 14, 16)
scanProfBtn:SetText("Scan Open Profession")
scanProfBtn:SetScript("OnClick", function()
    if SlashCmdList["AHCCPROF"] then SlashCmdList["AHCCPROF"]() end
    AHCC:RefreshCrafting()
end)

local craftStatus = detailPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
craftStatus:SetPoint("LEFT", scanProfBtn, "RIGHT", 10, 0)
craftStatus:SetText("")

local function SetActiveTab(tab)
    activeTab = tab
    if tab == "crafting" then
        tabCalc:UnlockHighlight()
        tabCrafting:LockHighlight()
        calcPanel:Hide()
        craftingPanel:Show()
        AHCC:RefreshCrafting()
    else
        tabCalc:LockHighlight()
        tabCrafting:UnlockHighlight()
        craftingPanel:Hide()
        calcPanel:Show()
        UpdateDbStatus()
    end
end

queueReagentsBtn:SetScript("OnClick", function()
    if not selectedRecipe or not selectedRecipe.mats then return end
    local crafts = math.max(1, math.floor(tonumber(craftQtyBox:GetText()) or craftCount or 1))
    wipe(parsedItems)
    for _, mat in ipairs(selectedRecipe.mats) do
        local qty = (mat.qty or 1) * crafts
        local price = AHCC:GetPrice(mat.name) or 0
        table.insert(parsedItems, {
            name = mat.name,
            itemID = FindItemIDByName(mat.name),
            price = price,
            qty = qty,
        })
    end
    RefreshItemList()
    RebuildBuyQueue()
    UpdateBuyQueueStatus()
    SetCsvHidden(true)
    SetActiveTab("calc")
    statusText:SetText(string.format("Queued reagents for %dx %s.", crafts, selectedRecipe.name))
end)

function AHCC:RefreshCrafting()
    for prof, btn in pairs(profButtons) do
        if prof == selectedProfession then btn:LockHighlight() else btn:UnlockHighlight() end
    end

    local recipes = GetAllRecipesForProfession(selectedProfession)
    local q = string.lower(craftSearchFilter or "")
    local filtered = {}
    for _, r in ipairs(recipes) do
        if q == "" or string.find(string.lower(r.name), q, 1, true) then
            table.insert(filtered, r)
        end
    end

    for _, row in ipairs(recipeRows) do row:Hide() end

    local y = 0
    for i, recipe in ipairs(filtered) do
        local row = recipeRows[i]
        if not row then
            row = CreateFrame("Button", nil, recipeChild)
            row:SetSize(215, 22)
            row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            row.label:SetPoint("LEFT", row, "LEFT", 6, 0)
            row.label:SetPoint("RIGHT", row, "RIGHT", -60, 0)
            row.label:SetJustifyH("LEFT")
            row.margin = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            row.margin:SetPoint("RIGHT", row, "RIGHT", -4, 0)
            row.margin:SetJustifyH("RIGHT")
            recipeRows[i] = row
        end

        row:SetPoint("TOPLEFT", recipeChild, "TOPLEFT", 0, -y)
        row.label:SetText(recipe.name)
        local _, margin = self:CalculateRecipeMargin(recipe)
        row.margin:SetText(margin ~= nil and FormatSignedCopper(margin) or "|cff8e8e93--|r")
        row:SetScript("OnClick", function()
            selectedRecipe = recipe
            AHCC:RefreshCrafting()
        end)
        row:Show()
        y = y + 24
    end
    recipeChild:SetHeight(math.max(y, 1))

    if not selectedRecipe and #filtered > 0 then selectedRecipe = filtered[1] end

    if selectedRecipe then
        local r = selectedRecipe
        local outName = r.outputName or r.name
        local outQty = math.max(1, tonumber(r.outputQty) or 1)
        local outPrice = self:GetPrice(outName)

        recipeTitle:SetText(r.name)
        outputInfo:SetText(outPrice
            and string.format("Makes x%d  |  AH Output Price: %s each", outQty, FormatCopper(outPrice))
            or string.format("Makes x%d  |  AH Output Price: |cffff9f0aMissing|r", outQty))

        local costPerUnit, marginPerUnit, perOutQty, missing = self:CalculateRecipePerCraft(r)
        local craftCost = self:CalculateRecipeCost(r)
        if craftCost == nil then
            costLine:SetText("Cost / 1 Craft: No reagent data")
            marginLine:SetText("Est. Profit/Loss / 1 Craft: --")
        elseif #missing > 0 then
            costLine:SetText(string.format("Cost / 1 Unit (partial): %s", FormatCopper(costPerUnit)))
            marginLine:SetText(string.format("Est. Profit/Loss: |cffff9f0aMissing: %s|r", table.concat(missing, ", ")))
        else
            costLine:SetText(string.format("Cost / 1 Unit: %s  (1 craft x%d: %s)",
                FormatCopper(costPerUnit), perOutQty, FormatCopper(craftCost)))
            marginLine:SetText("Est. Profit/Loss / 1 Unit: " .. FormatSignedCopper(marginPerUnit))
        end

        local lines = {}
        for _, mat in ipairs(r.mats or {}) do
            local qty = mat.qty or 1
            local uPrice = self:GetPrice(mat.name)
            if uPrice then
                table.insert(lines, string.format("%dx %s — %s each (%s)", qty, mat.name, FormatCopper(uPrice), FormatCopper(uPrice * qty)))
            else
                table.insert(lines, string.format("%dx %s — |cffff9f0amissing AH price|r", qty, mat.name))
            end
        end
        matsText:SetText(#lines > 0 and table.concat(lines, "\n") or "No reagents listed.")

        local customCount = (AHCCDB.customRecipes and AHCCDB.customRecipes[selectedProfession] and #AHCCDB.customRecipes[selectedProfession]) or 0
        craftStatus:SetText(string.format("Saved %s scans: %d", selectedProfession, customCount))
    else
        recipeTitle:SetText("No matching recipes")
        outputInfo:SetText("")
        costLine:SetText("Cost / 1 Craft: --")
        marginLine:SetText("Est. Profit/Loss / 1 Craft: --")
        matsText:SetText("")
        craftStatus:SetText("")
    end
end

tabCalc:SetScript("OnClick", function() SetActiveTab("calc") end)
tabCrafting:SetScript("OnClick", function() SetActiveTab("crafting") end)
SetActiveTab("calc")

-- ============================================================================
-- Scanner & Events
-- ============================================================================
local waitingForScan = false
local scanStartTime = 0
local scanTickerAccum = 0

scanFrame:RegisterEvent("ADDON_LOADED")
scanFrame:RegisterEvent("AUCTION_HOUSE_SHOW")
scanFrame:RegisterEvent("AUCTION_HOUSE_CLOSED")
pcall(scanFrame.RegisterEvent, scanFrame, "REPLICATE_ITEM_LIST_UPDATE")

local BUY_EVENTS = {
    "COMMODITY_SEARCH_RESULTS_UPDATED",
    "COMMODITY_PRICE_UPDATED",
    "COMMODITY_PURCHASE_SUCCEEDED",
    "COMMODITY_PURCHASE_FAILED",
    "ITEM_SEARCH_RESULTS_UPDATED",
    "AUCTION_HOUSE_PURCHASE_COMPLETED",
}
for _, ev in ipairs(BUY_EVENTS) do
    pcall(scanFrame.RegisterEvent, scanFrame, ev)
end

local function StartModernScan()
    if not auctionHouseOpen then
        statusText:SetText("|cffff5555Open the Auction House first to scan.|r")
        return
    end
    if waitingForScan then return end
    waitingForScan = true
    scanStartTime = GetTime()
    scanTickerAccum = 0
    statusText:SetText("Scanning AH (0s)...")
    C_AuctionHouse.ReplicateItems()
end

scanFrame:SetScript("OnUpdate", function(_, elapsed)
    if not waitingForScan then return end
    scanTickerAccum = scanTickerAccum + elapsed
    if scanTickerAccum >= 0.25 then
        scanTickerAccum = 0
        statusText:SetText(string.format("Scanning AH (%ds)...", math.floor(GetTime() - scanStartTime)))
    end
end)

local function ProcessReplicateScan()
    local numItems = C_AuctionHouse.GetNumReplicateItems()
    if not numItems or numItems == 0 then
        statusText:SetText("|cffff5555Scan returned 0 items (15-min cooldown).|r")
        return
    end

    local newPrices, savedCount = {}, 0
    for i = 0, numItems - 1 do
        local name, _, count, _, _, _, _, _, _, buyoutPrice, _, _, _, _, _, _, itemID =
            C_AuctionHouse.GetReplicateItemInfo(i)
        if itemID and buyoutPrice and buyoutPrice > 0 and count and count > 0 and not IsRecipeItemName(name) then
            local unitPrice = math.floor(buyoutPrice / count)
            local existing = newPrices[itemID]
            if not existing or unitPrice < existing.price then
                newPrices[itemID] = { name = name or ("Item " .. itemID), price = unitPrice, updated = time() }
                if not existing then savedCount = savedCount + 1 end
            end
        end
    end

    AHCCDB.prices = newPrices
    UpdateDbStatus()
    if activeTab == "crafting" then AHCC:RefreshCrafting() end
    print(string.format("|cffffd100AHCC:|r Scan complete! Saved %d unique items.", savedCount))
end

scanFrame:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "ADDON_LOADED" and arg1 == addonName then
        EnsureSettings()
        UpdateDbStatus()
    elseif event == "AUCTION_HOUSE_SHOW" then
        auctionHouseOpen = true
        AnchorWindow()
        if AHCCDB.settings.autoOpenAtAH and not mainFrame:IsShown() then
            UpdateDbStatus()
            mainFrame:Show()
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        auctionHouseOpen = false
        waitingForScan = false
    elseif event == "REPLICATE_ITEM_LIST_UPDATE" and waitingForScan then
        waitingForScan = false
        ProcessReplicateScan()
    elseif event == "COMMODITY_SEARCH_RESULTS_UPDATED" then
        if pendingQtyToFill and (not pendingItemIDToSelect or arg1 == pendingItemIDToSelect) then
            ScheduleQtyFill(pendingQtyToFill, 6)
        end
        if searchingQueueEntry then
            local entry = buyQueue[buyQueueIdx]
            if entry and entry.itemID and arg1 == entry.itemID then
                searchingQueueEntry = false
                ScheduleQtyFill(entry.remaining, 6)
            end
        end
    elseif event == "COMMODITY_PRICE_UPDATED" then
        local entry = buyQueue[buyQueueIdx]
        if entry and entry.itemID and type(arg1) == "number" then
            local total = (type(arg2) == "number" and arg2 > 0) and arg2 or (arg1 * entry.remaining)
            pendingPurchase = {
                kind = "commodity",
                itemID = entry.itemID,
                qty = entry.remaining,
                unitPrice = arg1,
                totalPrice = total,
                name = entry.name,
            }
            UpdateBuyQueueStatus()
            ShowBuyConfirmDialog(pendingPurchase)
        end
    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
        local entry = buyQueue[buyQueueIdx]
        if entry then
            print(string.format("|cffffd100AHCC:|r Bought %dx %s.", entry.remaining, entry.name))
            AdvanceBuyQueue(entry.remaining)
        end
    elseif event == "COMMODITY_PURCHASE_FAILED" then
        pendingPurchase = nil
        searchingQueueEntry = false
        statusText:SetText("|cffff5555Commodity purchase failed.|r")
        UpdateBuyQueueStatus()
    elseif event == "ITEM_SEARCH_RESULTS_UPDATED" and searchingQueueEntry then
        local entry = buyQueue[buyQueueIdx]
        if entry and entry.itemID and C_AuctionHouse and C_AuctionHouse.GetItemSearchResultInfo and C_AuctionHouse.MakeItemKey then
            searchingQueueEntry = false
            local itemKey = C_AuctionHouse.MakeItemKey(entry.itemID)
            local first = C_AuctionHouse.GetItemSearchResultInfo(itemKey, 1)
            if first and first.auctionID and first.buyoutAmount and first.buyoutAmount > 0 then
                if entry.maxUnitPrice and first.buyoutAmount > entry.maxUnitPrice then
                    statusText:SetText(string.format("|cffff9f0aPrice spiked:|r %s is %s (max %s)",
                        entry.name, FormatMoney(first.buyoutAmount), FormatMoney(entry.maxUnitPrice)))
                else
                    pendingPurchase = {
                        kind = "item",
                        itemID = entry.itemID,
                        auctionID = first.auctionID,
                        qty = 1,
                        unitPrice = first.buyoutAmount,
                        totalPrice = first.buyoutAmount,
                        name = entry.name,
                    }
                    UpdateBuyQueueStatus()
                    ShowBuyConfirmDialog(pendingPurchase)
                end
            end
        end
    elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" and buyQueue[buyQueueIdx] then
        AdvanceBuyQueue(1)
    end
end)

scanBtn:SetScript("OnClick", StartModernScan)

-- ============================================================================
-- Slash Commands
-- ============================================================================
SLASH_AHCCPROF1 = "/ahccprof"
SlashCmdList["AHCCPROF"] = function()
    local profName = GetTradeSkillLine and GetTradeSkillLine()
    if not profName or profName == "UNKNOWN" then
        print("|cffffd100AHCC:|r Open a profession window first, then run /ahccprof.")
        return
    end
    EnsureSettings()
    AHCCDB.customRecipes[profName] = {}
    local count = 0
    for i = 1, GetNumTradeSkills() do
        local name, skillType = GetTradeSkillInfo(i)
        if name and skillType ~= "header" then
            local mats = {}
            for j = 1, GetTradeSkillNumReagents(i) do
                local matName, _, matCount = GetTradeSkillReagentInfo(i, j)
                if matName and matCount then
                    table.insert(mats, { name = matName, qty = matCount })
                end
            end
            table.insert(AHCCDB.customRecipes[profName], {
                name = name,
                outputQty = GetTradeSkillNumMade(i) or 1,
                mats = mats,
            })
            count = count + 1
        end
    end
    print(string.format("|cffffd100AHCC:|r Saved %d %s recipes to AHCCDB.customRecipes.", count, profName))
end

SLASH_AHCC1 = "/ahcc"
SlashCmdList["AHCC"] = function()
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        AnchorWindow()
        UpdateDbStatus()
        mainFrame:Show()
        if activeTab == "crafting" then AHCC:RefreshCrafting() end
    end
end

SLASH_AHCCCLEAN1 = "/ahccclean"
SlashCmdList["AHCCCLEAN"] = function()
    EnsureSettings()
    local removed = 0
    for key, entry in pairs(AHCCDB.prices or {}) do
        local name = (type(entry) == "table" and entry.name) or (type(key) == "string" and key) or nil
        if name and IsRecipeItemName(name) then
            AHCCDB.prices[key] = nil
            removed = removed + 1
        end
    end
    UpdateDbStatus()
    print(string.format("|cffffd100AHCC:|r Removed %d recipe entries from saved AH prices.", removed))
end

SLASH_AHCCSCAN1 = "/ahccscan"
SlashCmdList["AHCCSCAN"] = StartModernScan

table.insert(UISpecialFrames, "AHCCMainFrame")