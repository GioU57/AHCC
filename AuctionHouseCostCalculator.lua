if not AHCCDB then
    AHCCDB = {}
end

local mainFrame = CreateFrame("Frame", "AHCCMainFrame", UIParent, "BasicFrameTemplateWithInset")

local listPanel = CreateFrame("Frame", nil, mainFrame)
listPanel:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", 10, -30)
listPanel:SetPoint("BOTTOMRIGHT", mainFrame, "BOTTOMRIGHT", -10, 10)
local listLabel = listPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
listLabel:SetPoint("TOP", listPanel, "TOP", 0, -1)
listLabel:SetText("Shopping List")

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

local function AttachToAH()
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