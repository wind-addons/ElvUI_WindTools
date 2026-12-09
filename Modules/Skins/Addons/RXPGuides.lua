local W, _, E = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI
local S = W.Modules.Skins ---@type Skins

local _G = _G
local ipairs = ipairs
local pairs = pairs
local unpack = unpack

S:AddCallbackForAddon("RXPGuides", nil, S:CreateAddonCheck("rxpGuides"))

local function ApplyFont(fontString)
	if not fontString or not fontString.GetFont then
		return
	end

	local _, fontSize, fontFlags = fontString:GetFont()
	fontString:SetFont(E.media.normFont, fontSize, fontFlags)
end

local function SkinColumnButton(button)
	if not button or button.__windSkin then
		return
	end

	button.__windSkin = true
	button:DisableDrawLayer("BACKGROUND")
	button:CreateBackdrop("Transparent")
	button.backdrop:SetAllPoints()

	local fontString = button.Text or button:GetFontString()
	ApplyFont(fontString)
	if fontString then
		fontString:SetTextColor(1, 1, 1)
	end
end

local function SkinItemIcon(icon)
	if not icon or icon.__windSkin then
		return
	end

	icon.__windSkin = true
	local normalTexture = icon:GetNormalTexture()
	if normalTexture then
		normalTexture:SetAlpha(0)
	end

	icon:CreateBackdrop()
	icon.IconTexture:SetTexCoord(unpack(E.TexCoords))
	icon.IconTexture:SetInside()
end

local function ColumnOffset(row, header)
	local rowLeft = row:GetLeft()
	local headerLeft = header and header:GetLeft()
	if not rowLeft or not headerLeft then
		return
	end

	return headerLeft - rowLeft
end

local function PlaceColumnFrame(columnFrame, row, offset, width)
	if not columnFrame or not offset then
		return
	end

	columnFrame:ClearAllPoints()
	columnFrame:SetPoint("LEFT", row, "LEFT", offset, 0)
	columnFrame:SetSize(width, row:GetHeight())
end

local function AlignAuctionRow(row, displayFrame)
	local levelHeader = displayFrame.windLevelHeader
	local upgradeHeader = displayFrame.windUpgradeHeader or displayFrame.UpgradeHeader
	local priceHeader = displayFrame.windPriceHeader or displayFrame.PriceHeader
	local levelOffset = ColumnOffset(row, levelHeader)
	local upgradeOffset = ColumnOffset(row, upgradeHeader)
	local priceOffset = ColumnOffset(row, priceHeader)
	if not levelOffset or not upgradeOffset or not priceOffset then
		return
	end

	row.Name:ClearAllPoints()
	row.Name:SetPoint("LEFT", row, "LEFT", 38, 0)
	row.Name:SetPoint("RIGHT", row, "LEFT", levelOffset - 8, 0)
	row.Name:SetHeight(row:GetHeight())
	row.Name:SetJustifyH("LEFT")
	row.Name:SetJustifyV("MIDDLE")
	row.Name:SetWordWrap(true)

	PlaceColumnFrame(row.ItemLevel, row, levelOffset, levelHeader:GetWidth())
	row.ItemLevel.Text:SetJustifyH("CENTER")
	row.ItemLevel.Text:SetJustifyV("MIDDLE")

	PlaceColumnFrame(row.UpdateEP, row, upgradeOffset, upgradeHeader:GetWidth())
	row.UpdateEP.Text:ClearAllPoints()
	row.UpdateEP.Text:SetAllPoints(row.UpdateEP)
	row.UpdateEP.Text:SetJustifyH("CENTER")
	row.UpdateEP.Text:SetJustifyV("MIDDLE")

	row.Buyout:ClearAllPoints()
	row.Buyout:SetPoint("LEFT", row, "LEFT", priceOffset, 0)
	row.Buyout:SetPoint("RIGHT", row, "RIGHT", -4, 0)
	row.Buyout:SetHeight(row:GetHeight())
	row.Buyout.Label:Hide()
	row.Buyout.Money:ClearAllPoints()
	row.Buyout.Money:SetPoint("RIGHT", row.Buyout, "RIGHT", 0, 0)

	row.Highlight:SetTexture(E.media.blankTex)
	row.Highlight:SetBlendMode("BLEND")
	row.Highlight:SetVertexColor(1, 1, 1, 0.08)
	row.Highlight:SetAllPoints(row)
end

local function SkinAuctionRow(row, displayFrame)
	if not row then
		return
	end

	if not row.__windSkin then
		row.__windSkin = true
		row:DisableDrawLayer("BORDER")
		SkinItemIcon(row.ItemIcon)
	end

	if row:GetLeft() then
		AlignAuctionRow(row, displayFrame)
		return
	end

	if row.windAlignHook then
		return
	end

	row.windAlignHook = true
	row:HookScript("OnShow", function(shownRow)
		AlignAuctionRow(shownRow, displayFrame)
	end)
end

local function SkinResultsInset(inset)
	if not inset or inset.__windSkin then
		return
	end

	inset.__windSkin = true
	if inset.NineSlice then
		inset.NineSlice:Hide()
	end

	if inset.Background then
		local backdropColorR, backdropColorG, backdropColorB = unpack(E.media.backdropcolor)
		inset.Background:SetTexture(E.media.blankTex)
		inset.Background:SetVertexColor(backdropColorR, backdropColorG, backdropColorB, 1)
	end

	inset:CreateBackdrop("Transparent")
end

local function GetAuctionTab(parent, addonName)
	local tabLibrary = _G.LibStub("LibAHTab-1-0", true)
	if tabLibrary and tabLibrary.internalState and tabLibrary.GetButton and addonName then
		return tabLibrary:GetButton(addonName)
	end

	if addonName and _G["LibAHFrame-1.0-" .. addonName] then
		return _G["LibAHFrame-1.0-" .. addonName]
	end

	if parent and parent.numTabs then
		for index = 1, parent.numTabs do
			local auctionTab = _G["AuctionFrameTab" .. index]
			if auctionTab and auctionTab.isRXP then
				return auctionTab
			end
		end
	end

	if not parent or not addonName then
		return
	end

	for _, child in pairs({ parent:GetChildren() }) do
		if child:IsObjectType("Button") and child:GetText() == addonName then
			return child
		end
	end
end

-- Same offset Auctionator uses when it chains bottom tabs off the last Blizzard tab.
local function PlaceAuctionTab(tabButton)
	local auctionHouseFrame = _G.AuctionHouseFrame
	if not auctionHouseFrame or not tabButton then
		return
	end

	local fontString = tabButton.Text or tabButton:GetFontString()
	if fontString then
		fontString:SetWordWrap(false)
		fontString:SetWidth(0)
		PanelTemplates_TabResize(tabButton, 20, nil, 70)
	end

	local previousTab = auctionHouseFrame.windLastBottomTab
	if not previousTab and auctionHouseFrame.Tabs then
		previousTab = auctionHouseFrame.Tabs[#auctionHouseFrame.Tabs]
	end
	if not previousTab then
		return
	end

	tabButton:ClearAllPoints()
	tabButton:SetPoint("TOPLEFT", previousTab, "TOPRIGHT", -5, 0)
end

-- The first auction-house show lays the other bottom tabs out after RXP creates its own.
local function ScheduleAuctionTab(tabButton)
	RunNextFrame(function()
		PlaceAuctionTab(tabButton)
	end)
end

local function SkinAuctionChrome(displayFrame, addonName)
	if not displayFrame or displayFrame.__windSkin then
		return
	end

	local parent = displayFrame:GetParent()
	if parent == _G.AuctionHouseFrame and not S:CheckDB("auctionhouse", "auctionHouse") then
		return
	end

	displayFrame.__windSkin = true
	ApplyFont(displayFrame.Title)
	ApplyFont(displayFrame.SearchStatus)
	SkinResultsInset(displayFrame.ResultsInset)

	local panelButtons = {}
	if displayFrame.searchButton then
		panelButtons[#panelButtons + 1] = displayFrame.searchButton
	end
	if displayFrame.buyButton then
		panelButtons[#panelButtons + 1] = displayFrame.buyButton
	end
	for _, child in pairs({ displayFrame:GetChildren() }) do
		if child:IsObjectType("Button") and child:GetText() == _G.CLOSE then
			panelButtons[#panelButtons + 1] = child
		end
	end

	for _, button in ipairs(panelButtons) do
		if button and not button.__windSkin then
			S:Proxy("HandleButton", button)
			button.__windSkin = true
		end
	end

	for _, child in pairs({ displayFrame:GetChildren() }) do
		if child:IsObjectType("Button") and not child.__windSkin then
			SkinColumnButton(child)
			local label = child:GetText()
			if label == _G.REQ_LEVEL_ABBR then
				displayFrame.windLevelHeader = child
			elseif label == "Upgrade/EP" then
				displayFrame.windUpgradeHeader = child
			elseif label == _G.AUCTION_PRICE then
				displayFrame.windPriceHeader = child
			end
		end
	end

	local tabButton = GetAuctionTab(parent, addonName)
	if tabButton and not tabButton.__windSkin then
		S:Proxy("HandleTab", tabButton)
		S:ReskinTab(tabButton)
		tabButton.__windSkin = true
	end
	if not tabButton then
		return
	end

	ScheduleAuctionTab(tabButton)
	local auctionHouseFrame = _G.AuctionHouseFrame
	if auctionHouseFrame and not auctionHouseFrame.windRXPTabHook then
		auctionHouseFrame.windRXPTabHook = true
		auctionHouseFrame:HookScript("OnShow", function()
			ScheduleAuctionTab(tabButton)
		end)
	end
end

local function SkinAuctionResults(displayFrame)
	local results = displayFrame and displayFrame.Results
	if not results then
		return
	end

	if results.scrollbar and not results.__windSkin then
		S:Proxy("HandleScrollBar", results.scrollbar)
		results.__windSkin = true
	end

	for _, itemBlock in pairs(results.children or {}) do
		local blockFrame = itemBlock.frame or itemBlock
		local header = blockFrame.Header
		if header and not header.__windSkin then
			header.__windSkin = true
			header:DisableDrawLayer("BACKGROUND")
			header:CreateBackdrop("Transparent")
			header.backdrop:SetAllPoints()
			header.Name:ClearAllPoints()
			header.Name:SetPoint("LEFT", header, "LEFT", 8, 0)
			header.Name:SetPoint("RIGHT", header, "RIGHT", -8, 0)
			header.Name:SetJustifyH("LEFT")
			header.Name:SetJustifyV("MIDDLE")
			ApplyFont(header.Name)
		end

		SkinAuctionRow(blockFrame.Best, displayFrame)
		SkinAuctionRow(blockFrame.Budget, displayFrame)
	end
end

function S:RXPGuides()
	local restedXPGuides = _G.LibStub("AceAddon-3.0"):GetAddon("RXPGuides", true)
	local userInterface = restedXPGuides and restedXPGuides.ui and restedXPGuides.ui.v2
	local auctionHouse = restedXPGuides and restedXPGuides.itemUpgrades and restedXPGuides.itemUpgrades.AH
	if not userInterface or not auctionHouse or not auctionHouse.CreateEmbeddedGui then
		return
	end

	local function RefreshAuctionFrame()
		local displayFrame = userInterface.auctionHouse and userInterface.auctionHouse.frame
		if not displayFrame then
			return
		end

		SkinAuctionChrome(displayFrame, restedXPGuides.name)
		SkinAuctionResults(displayFrame)
	end

	S:SecureHook(auctionHouse, "CreateEmbeddedGui", RefreshAuctionFrame)
	if auctionHouse.DisplayEmbeddedResults then
		S:SecureHook(auctionHouse, "DisplayEmbeddedResults", RefreshAuctionFrame)
	end

	RefreshAuctionFrame()
end
