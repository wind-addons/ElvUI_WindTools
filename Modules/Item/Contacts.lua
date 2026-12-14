local W, F, E, L = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI, LocaleTable
local CT = W:NewModule("Contacts", "AceHook-3.0")
local S = W.Modules.Skins ---@type Skins
local ES = E.Skins
local MF = W.Modules.MoveFrames ---@type MoveFrames
local C = W.Utilities.Color

local _G = _G
local floor = floor
local format = format
local ipairs = ipairs
local pairs = pairs
local select = select
local sort = sort
local strmatch = strmatch
local tinsert = tinsert
local unpack = unpack

local BNGetNumFriends = BNGetNumFriends
local CreateFrame = CreateFrame
local GameTooltip = _G.GameTooltip
local GetClassColor = GetClassColor
local GetGuildRosterInfo = GetGuildRosterInfo
local GetNumGuildMembers = GetNumGuildMembers
local IsInGuild = IsInGuild
local MenuUtil_CreateContextMenu = MenuUtil.CreateContextMenu
local RegionalUniqueNamesEnabled = RegionalUniqueNamesEnabled
local UnitName = UnitName

local C_AddOns_IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local C_BattleNet_GetFriendAccountInfo = C_BattleNet.GetFriendAccountInfo
local C_BattleNet_GetFriendGameAccountInfo = C_BattleNet.GetFriendGameAccountInfo
local C_BattleNet_GetFriendNumGameAccounts = C_BattleNet.GetFriendNumGameAccounts
local C_Intl_CompareStrings = C_Intl.CompareStrings
local C_FriendList_GetFriendInfoByIndex = C_FriendList.GetFriendInfoByIndex
local C_FriendList_GetNumOnlineFriends = C_FriendList.GetNumOnlineFriends
local C_PlayerInfo_ShouldDisplaySurname = C_PlayerInfo and C_PlayerInfo.ShouldDisplaySurname

local CollationStrengthPrimary = Enum.CollationStrength.Primary
local CollationStrengthTertiary = Enum.CollationStrength.Tertiary
local Constants = Constants
local LOCALIZED_CLASS_NAMES_FEMALE = LOCALIZED_CLASS_NAMES_FEMALE
local LOCALIZED_CLASS_NAMES_MALE = LOCALIZED_CLASS_NAMES_MALE
local UNKNOWNOBJECT = UNKNOWNOBJECT
local WOW_PROJECT_ID = WOW_PROJECT_ID

local currentPageIndex

---@class ContactData
---@field name string? The name of the contact (character name)
---@field realm string? The realm of the contact
---@field class string? The class of the contact (non-localized class name)
---@field faction string? The faction of the contact ("Horde" or "Alliance")
---@field dType string The type of the contact ("alt", "friend", "bnfriend", "guild", "favorite")
---@field BNName string? Battle.net account name (only for Battle.net friends)
---@field memberIndex number? Guild roster index (only for guild members)

local data ---@type table<ContactData>

local function GetNonLocalizedClass(className)
	for class, localizedName in pairs(LOCALIZED_CLASS_NAMES_MALE) do
		if className == localizedName then
			return class
		end
	end

	-- For deDE and frFR
	if W.Locale == "deDE" or W.Locale == "frFR" then
		for class, localizedName in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do
			if className == localizedName then
				return class
			end
		end
	end
end

local function IsRegionalUniqueNames()
	return RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() or false
end

local function GetPlayerFullName()
	local firstName, surname = UnitName("player")
	if not firstName or firstName == UNKNOWNOBJECT then
		return
	end

	-- The second UnitName return is the realm unless regional unique names are enabled
	if not IsRegionalUniqueNames() or not surname or surname == "" then
		return firstName
	end

	local NameUtil = _G.NameUtil
	if NameUtil and NameUtil.GetFullNameWithoutRealm then
		return NameUtil.GetFullNameWithoutRealm(firstName, surname)
	end

	return firstName
end

local function GetDisplayName(fullName)
	if not fullName then
		return
	end

	if IsRegionalUniqueNames() and C_PlayerInfo_ShouldDisplaySurname and not C_PlayerInfo_ShouldDisplaySurname() then
		local separatorConstants = Constants and Constants.CharacterNameSeparatorConsts
		local separator = separatorConstants and separatorConstants.CHARACTERNAME_SURNAME_SEPARATOR
		if separator then
			return strmatch(fullName, "^([^-]+)" .. separator) or fullName
		end
	end

	return fullName
end

---Locale aware text comparison (C_Intl collation), returns a number below, equal to or above zero.
---@param leftText string
---@param rightText string
---@param strength number Enum.CollationStrength value
---@return number
local function CompareText(leftText, rightText, strength)
	-- C_Intl.CompareStrings is documented as MayReturnNothing
	return C_Intl_CompareStrings(leftText, rightText, strength) or 0
end

---Split a WoW Forever character name into first name and surname with Blizzard's NameUtil.
---@param fullName string?
---@return string firstName
---@return string surname Empty string when the name has no surname
local function GetNameParts(fullName)
	if not fullName then
		return "", ""
	end

	if E.Forever and _G.NameUtil then
		local firstName, surname = _G.NameUtil.SplitPlayerNameIntoParts(fullName)
		if firstName then
			return firstName, surname or ""
		end
	end

	return fullName, ""
end

---Get the primary sort text of a contact for the given sort mode.
---@param contact ContactData
---@param sortMode string
---@return string
local function GetPrimarySortText(contact, sortMode)
	local firstName, surname = GetNameParts(contact.name)

	if sortMode == "LASTNAME" then
		return surname ~= "" and surname or firstName
	elseif sortMode == "CLASS" then
		return contact.class and (LOCALIZED_CLASS_NAMES_MALE[contact.class] or contact.class) or ""
	elseif sortMode == "REALM" then
		return contact.realm or ""
	elseif sortMode == "FACTION" then
		return contact.faction or ""
	end

	return firstName
end

---Compare two contacts by each sort mode in order, then first name, surname and realm as tie breakers.
---@param sortModes string[] Sort modes in priority order, for example { "LASTNAME", "CLASS", "FACTION" }
---@return fun(contactA: ContactData, contactB: ContactData): boolean
local function GetContactComparator(sortModes)
	return function(contactA, contactB)
		local result

		for _, sortMode in ipairs(sortModes) do
			result = CompareText(
				GetPrimarySortText(contactA, sortMode),
				GetPrimarySortText(contactB, sortMode),
				CollationStrengthPrimary
			)
			if result ~= 0 then
				return result < 0
			end
		end

		local firstNameA, surnameA = GetNameParts(contactA.name)
		local firstNameB, surnameB = GetNameParts(contactB.name)

		result = CompareText(firstNameA, firstNameB, CollationStrengthTertiary)
		if result ~= 0 then
			return result < 0
		end

		result = CompareText(surnameA, surnameB, CollationStrengthTertiary)
		if result ~= 0 then
			return result < 0
		end

		return CompareText(contactA.realm or "", contactB.realm or "", CollationStrengthTertiary) < 0
	end
end

local function SetButtonTexture(button, texture, r, g, b)
	local normalTex = button:CreateTexture(nil, "ARTWORK")
	normalTex:Point("CENTER")
	normalTex:Size(button:GetSize())
	normalTex:SetTexture(texture)
	normalTex:SetVertexColor(1, 1, 1)
	button.normalTex = normalTex

	local hoverTex = button:CreateTexture(nil, "ARTWORK")
	hoverTex:Point("CENTER")
	hoverTex:Size(button:GetSize())
	hoverTex:SetTexture(texture)
	if not r or not g or not b then
		r, g, b = unpack(E.media.rgbvaluecolor)
	end
	hoverTex:SetVertexColor(r, g, b)
	hoverTex:SetAlpha(0)
	button.hoverTex = hoverTex

	button:SetScript("OnEnter", function()
		E:UIFrameFadeIn(button.hoverTex, (1 - button.hoverTex:GetAlpha()) * 0.382, button.hoverTex:GetAlpha(), 1)
	end)

	button:SetScript("OnLeave", function()
		E:UIFrameFadeOut(button.hoverTex, button.hoverTex:GetAlpha() * 0.382, button.hoverTex:GetAlpha(), 0)
	end)
end

local function SetButtonTooltip(button, text)
	button:HookScript("OnEnter", function()
		GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
		GameTooltip:ClearLines()
		GameTooltip:SetText(text)
	end)

	button:HookScript("OnLeave", function()
		GameTooltip:Hide()
	end)
end

function CT:ShowContextText(button)
	if not button.name then
		return
	end

	MenuUtil_CreateContextMenu(button, function(ownerRegion, rootDescription)
		rootDescription:CreateTitle(GetDisplayName(button.name))

		if not button.class then -- My favorite do not have it
			rootDescription:CreateButton(L["Remove From Favorites"], function()
				if button.realm then
					E.global.WT.item.contacts.favorites[button.name .. "-" .. button.realm] = nil
					self:ChangeCategory("FAVORITE")
				end
			end)
		else
			if button.dType and button.dType == "alt" then
				rootDescription:CreateButton(L["Remove This Alt"], function()
					E.global.WT.item.contacts.alts[button.realm][button.faction][button.name] = nil
					self:BuildAltsData()
					self:UpdatePage(currentPageIndex)
				end)
			end

			rootDescription:CreateButton(L["Add To Favorites"], function()
				if button.realm then
					E.global.WT.item.contacts.favorites[button.name .. "-" .. button.realm] = true
				end
			end)
		end
	end)
end

function CT:RepositionWithPostal()
	if not self.frame or not _G.Postal_QuickAttachButton1 then
		return
	end

	local width = _G.Postal_QuickAttachButton1:IsShown() and _G.Postal_QuickAttachButton1:GetWidth()
	width = width and width + 2 or 0

	self.frame:ClearAllPoints()
	self.frame:Point("TOPLEFT", _G.MailFrame, "TOPRIGHT", 3 + width, -1)
	self.frame:Point("BOTTOMRIGHT", _G.MailFrame, "BOTTOMRIGHT", 153 + width, 1)
end

function CT:ConstructFrame()
	if self.frame then
		return
	end

	local frame = CreateFrame("Frame", "WTContacts", _G.SendMailFrame)
	frame:Point("TOPLEFT", _G.MailFrame, "TOPRIGHT", 3, -1)
	frame:Point("BOTTOMRIGHT", _G.MailFrame, "BOTTOMRIGHT", 153, 1)
	frame:CreateBackdrop("Transparent")
	frame:EnableMouse(true)

	S:CreateShadowModule(frame.backdrop)
	S:MerathilisUISkin(frame.backdrop)
	MF:InternalHandle(frame, "MailFrame")

	self.frame = frame

	if C_AddOns_IsAddOnLoaded("Postal") then
		self:RepositionWithPostal()

		if _G.Postal_QuickAttachButton1 then
			if not self.postalHooked then
				self:SecureHook(_G.Postal_QuickAttachButton1, "Show", "RepositionWithPostal")
				self:SecureHook(_G.Postal_QuickAttachButton1, "Hide", "RepositionWithPostal")
				self.postalHooked = true
			end
		else
			local Postal = _G.LibStub("AceAddon-3.0"):GetAddon("Postal")
			local Postal_QuickAttach = Postal and Postal:GetModule("QuickAttach")
			if Postal_QuickAttach and Postal_QuickAttach.OnEnable then
				self:SecureHook(Postal_QuickAttach, "OnEnable", function()
					self:RepositionWithPostal()
					if not self.postalHooked then
						self:SecureHook(_G.Postal_QuickAttachButton1, "Show", "RepositionWithPostal")
						self:SecureHook(_G.Postal_QuickAttachButton1, "Hide", "RepositionWithPostal")
						self.postalHooked = true
					end
				end)

				self:SecureHook(Postal_QuickAttach, "OnDisable", function()
					self:RepositionWithPostal()
				end)
			end
		end
	end

	self.contextMenuFrame = CreateFrame("Frame", "WTContactsContextMenu", E.UIParent, "UIDropDownMenuTemplate")
end

function CT:ConstructButtons()
	-- Toggle frame
	local toggleButton = CreateFrame("Button", "WTContactsToggleButton", _G.SendMailFrame, "SecureActionButtonTemplate")
	toggleButton:Size(24)
	SetButtonTexture(toggleButton, W.Media.Icons.list)
	SetButtonTooltip(toggleButton, F.GetWindStyleText(L["Toggle Contacts"]))
	toggleButton:Point("BOTTOMRIGHT", _G.MailFrame, "BOTTOMRIGHT", -16, 34)
	toggleButton:RegisterForClicks("AnyUp")

	toggleButton:SetScript("OnClick", function()
		if self.frame:IsShown() then
			self.db.forceHide = true
			self.frame:Hide()
		else
			self.db.forceHide = nil
			self.frame:Show()
		end
	end)

	-- Alternate Character
	local altsButton = CreateFrame("Button", "WTContactsAltsButton", self.frame, "SecureActionButtonTemplate")
	altsButton:Size(25)
	SetButtonTexture(altsButton, W.Media.Icons.barCharacter, 0.945, 0.769, 0.059)
	SetButtonTooltip(altsButton, L["Alternate Character"])
	altsButton:Point("TOPLEFT", self.frame, "TOPLEFT", 10, -10)
	altsButton:RegisterForClicks("AnyUp")

	altsButton:SetScript("OnClick", function()
		self:ChangeCategory("ALTS")
	end)

	-- Online Friends
	local friendsButton = CreateFrame("Button", "WTContactsFriendsButton", self.frame, "SecureActionButtonTemplate")
	friendsButton:Size(25)
	SetButtonTexture(friendsButton, W.Media.Icons.barFriends, 0.345, 0.667, 0.867)
	SetButtonTooltip(friendsButton, L["Online Friends"])
	friendsButton:Point("LEFT", altsButton, "RIGHT", 10, 0)
	friendsButton:RegisterForClicks("AnyUp")

	friendsButton:SetScript("OnClick", function()
		self:ChangeCategory("FRIENDS")
	end)

	-- Guild Members
	local guildButton = CreateFrame("Button", "WTContactsGuildButton", self.frame, "SecureActionButtonTemplate")
	guildButton:Size(25)
	SetButtonTexture(guildButton, W.Media.Icons.barGuild, 0.180, 0.800, 0.443)
	SetButtonTooltip(guildButton, L["Guild Members"])
	guildButton:Point("LEFT", friendsButton, "RIGHT", 10, 0)
	guildButton:RegisterForClicks("AnyUp")

	guildButton:SetScript("OnClick", function()
		self:ChangeCategory("GUILD")
	end)

	-- My Favorites
	local favoriteButton = CreateFrame("Button", "WTContactsFavoriteButton", self.frame, "SecureActionButtonTemplate")
	favoriteButton:Size(25)
	SetButtonTexture(favoriteButton, W.Media.Icons.favorite, 0.769, 0.118, 0.227)
	SetButtonTooltip(favoriteButton, L["My Favorites"])
	favoriteButton:Point("LEFT", guildButton, "RIGHT", 10, 0)
	favoriteButton:RegisterForClicks("AnyUp")

	favoriteButton:SetScript("OnClick", function()
		self:ChangeCategory("FAVORITE")
	end)

	self.toggleButton = toggleButton
	self.altsButton = altsButton
	self.friendsButton = friendsButton
	self.guildButton = guildButton
	self.favoriteButton = favoriteButton
end

function CT:ConstructNameButtons()
	self.frame.nameButtons = {}
	for i = 1, 14 do
		local button = CreateFrame("Button", "WTContactsNameButton" .. i, self.frame, "UIPanelButtonTemplate")
		button:Size(140, 20)

		if i == 1 then
			button:Point("TOP", self.frame, "TOP", 0, -45)
		else
			button:Point("TOP", self.frame.nameButtons[i - 1], "BOTTOM", 0, -4)
		end

		button:SetText("")
		button:RegisterForClicks("LeftButtonDown", "RightButtonDown")
		F.SetFont(button.Text)

		button:SetScript("OnClick", function(_, mouseButton)
			if mouseButton == "LeftButton" then
				if _G.SendMailNameEditBox then
					local playerName = button.name
					if playerName then
						if button.realm and button.realm ~= E.myrealm and not IsRegionalUniqueNames() then
							playerName = playerName .. "-" .. button.realm
						end
						_G.SendMailNameEditBox:SetText(playerName)
					end
				end
			elseif mouseButton == "RightButton" then
				CT:ShowContextText(button)
			end
		end)

		button:SetScript("OnEnter", function(_)
			CT:SetButtonTooltip(button)
		end)

		button:SetScript("OnLeave", function(_)
			GameTooltip:Hide()
		end)

		S:Proxy("HandleButton", button)

		button:Hide()
		self.frame.nameButtons[i] = button
	end
end

function CT:ConstructPageController()
	local pagePrevButton = CreateFrame("Button", "WTContactsPagePrevButton", self.frame, "SecureActionButtonTemplate")
	pagePrevButton:Size(14)
	SetButtonTexture(pagePrevButton, E.Media.Textures.ArrowUp)
	pagePrevButton.normalTex:SetRotation(ES.ArrowRotation.left)
	pagePrevButton.hoverTex:SetRotation(ES.ArrowRotation.left)
	pagePrevButton:Point("BOTTOMLEFT", self.frame, "BOTTOMLEFT", 8, 8)
	pagePrevButton:RegisterForClicks("AnyUp")

	pagePrevButton:SetScript("OnClick", function(_, mouseButton)
		if mouseButton == "LeftButton" then
			currentPageIndex = currentPageIndex - 1
			self:UpdatePage(currentPageIndex)
		end
	end)

	local pageNextButton = CreateFrame("Button", "WTContactsPageNextButton", self.frame, "SecureActionButtonTemplate")
	pageNextButton:Size(14)
	SetButtonTexture(pageNextButton, E.Media.Textures.ArrowUp)
	pageNextButton.normalTex:SetRotation(ES.ArrowRotation.right)
	pageNextButton.hoverTex:SetRotation(ES.ArrowRotation.right)
	pageNextButton:Point("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -8, 8)
	pageNextButton:RegisterForClicks("AnyUp")

	pageNextButton:SetScript("OnClick", function(_, mouseButton)
		if mouseButton == "LeftButton" then
			currentPageIndex = currentPageIndex + 1
			self:UpdatePage(currentPageIndex)
		end
	end)

	local slider = CreateFrame("Slider", "WTContactsSlider", self.frame, "BackdropTemplate")
	slider:Size(80, 20)
	slider:Point("BOTTOM", self.frame, "BOTTOM", 0, 8)
	slider:SetOrientation("HORIZONTAL")
	slider:SetValueStep(1)
	slider:SetValue(1)
	slider:SetMinMaxValues(1, 10)

	slider:SetScript("OnValueChanged", function(_, newValue)
		if newValue then
			currentPageIndex = newValue
			self:UpdatePage(currentPageIndex)
		end
	end)

	S:Proxy("HandleSliderFrame", slider)

	local pageIndicater = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	pageIndicater:Point("BOTTOM", slider, "TOP", 0, 6)
	F.SetFont(pageIndicater, F.GetCompatibleFont("Montserrat"))
	slider.pageIndicater = pageIndicater

	-- Mouse wheel control
	self.frame:EnableMouseWheel(true)
	self.frame:SetScript("OnMouseWheel", function(_, delta)
		if not currentPageIndex then
			return
		end

		if delta > 0 then
			if pagePrevButton:IsShown() then
				currentPageIndex = currentPageIndex - 1
				self:UpdatePage(currentPageIndex)
			end
		else
			if pageNextButton:IsShown() then
				currentPageIndex = currentPageIndex + 1
				self:UpdatePage(currentPageIndex)
			end
		end
	end)

	self.pagePrevButton = pagePrevButton
	self.pageNextButton = pageNextButton
	self.slider = slider
end

function CT:SetButtonTooltip(button)
	GameTooltip:ClearLines()
	GameTooltip:SetOwner(button, "ANCHOR_BOTTOMRIGHT", 8, 20)
	local displayName = GetDisplayName(button.name) or ""
	GameTooltip:SetText(displayName)
	GameTooltip:AddDoubleLine(L["Name"], displayName, 1, 1, 1, GetClassColor(button.class))

	-- WoW Forever / regional unique names have no realm in the character name
	if not (E.Forever or RegionalUniqueNamesEnabled()) then
		GameTooltip:AddDoubleLine(L["Realm"], button.realm or "", 1, 1, 1, unpack(E.media.rgbvaluecolor))
	end

	if button.BNName then
		GameTooltip:AddDoubleLine(L["Battle.net Tag"], button.BNName, 1, 1, 1, 1, 1, 1)
	end

	if button.faction then
		local text, r, g, b
		if button.faction == "Horde" then
			text = L["Horde"]
			r = 0.906
			g = 0.298
			b = 0.235
		else
			text = L["Alliance"]
			r = 0.204
			g = 0.596
			b = 0.859
		end

		GameTooltip:AddDoubleLine(L["Faction"], text or "", 1, 1, 1, r, g, b)
	end

	GameTooltip:Show()
end

function CT:UpdatePage(pageIndex)
	local numData = data and #data or 0

	-- Name buttons
	if numData ~= 0 then
		for i = 1, 14 do
			local temp = data[(pageIndex - 1) * 14 + i]
			local button = self.frame.nameButtons[i]
			if temp then
				button.dType = temp.dType
				if temp.memberIndex then -- Only get guild member info if needed
					local fullname, _, _, _, _, _, _, _, _, _, className = GetGuildRosterInfo(temp.memberIndex)
					local name, realm = F.Strings.Split(fullname, "-")
					realm = realm or E.myrealm
					button.name = name
					button.realm = realm
					button.class = className
					button.BNName = nil
					button.faction = E.myfaction
				else
					button.name = temp.name
					button.realm = temp.realm
					button.class = temp.class
					button.faction = temp.faction
					button.BNName = temp.BNName
				end
				local displayName = GetDisplayName(button.name)
				button:SetText(button.class and C.StringWithClassColor(displayName, button.class) or displayName)
				button:Show()
			else
				button.dType = nil
				button:Hide()
			end
		end
	else
		for i = 1, 14 do
			self.frame.nameButtons[i]:Hide()
		end
	end

	-- Previous page button
	if pageIndex == 1 then
		self.pagePrevButton:Hide()
	else
		self.pagePrevButton:Show()
	end

	-- Next page button
	if pageIndex * 14 - numData >= 0 then
		self.pageNextButton:Hide()
	else
		self.pageNextButton:Show()
	end

	-- Slider
	self.slider:SetValue(pageIndex)
	self.slider:SetMinMaxValues(1, floor(numData / 14) + 1)
	self.slider.pageIndicater:SetText(format("%d / %d", pageIndex, floor(numData / 14) + 1))

	if numData <= 14 then
		self.slider:Hide()
	else
		self.slider:Show()
	end
end

function CT:UpdateAltsTable()
	if not self.altsTable then
		self.altsTable = E.global.WT.item.contacts.alts
	end

	if not E.global.WT.item.contacts.updateAlts then
		return
	end

	if not self.altsTable[E.myrealm] then
		self.altsTable[E.myrealm] = {}
	end

	if not self.altsTable[E.myrealm][E.myfaction] then
		self.altsTable[E.myrealm][E.myfaction] = {}
	end

	local characters = self.altsTable[E.myrealm][E.myfaction]
	characters[UNKNOWNOBJECT] = nil

	local playerFullName = GetPlayerFullName()
	if not playerFullName then
		return
	end

	if playerFullName ~= E.myname then
		characters[E.myname] = nil
	end

	if not characters[playerFullName] then
		characters[playerFullName] = E.myclass
	end
end

---Get the selected sort modes in priority order. Empty when the primary sort mode is "DEFAULT".
---"NONE" and repeated sort modes in the secondary / tertiary levels are skipped.
---@return string[]
function CT:GetSortModes()
	local sortModes = {}
	local primarySortMode = self.db.sortMode or "DEFAULT"

	if primarySortMode == "DEFAULT" then
		return sortModes
	end

	local alreadyUsed = {}
	for _, sortMode in ipairs({ primarySortMode, self.db.sortModeSecondary, self.db.sortModeTertiary }) do
		if sortMode and sortMode ~= "NONE" and sortMode ~= "DEFAULT" and not alreadyUsed[sortMode] then
			alreadyUsed[sortMode] = true
			tinsert(sortModes, sortMode)
		end
	end

	return sortModes
end

---Sort the current data by the selected sort modes.
---@param sortByNameWhenDefault boolean? Keep a name sort when the sort mode is "DEFAULT" (favorites)
function CT:SortData(sortByNameWhenDefault)
	local sortModes = self:GetSortModes()

	if #sortModes == 0 then
		if sortByNameWhenDefault then
			sort(data, function(a, b)
				return a.name < b.name
			end)
		end
		return
	end

	sort(data, GetContactComparator(sortModes))
end

function CT:BuildAltsData()
	data = {}
	local playerFullName = GetPlayerFullName()
	for realm, factions in pairs(self.altsTable) do
		for faction, characters in pairs(factions) do
			for name, class in pairs(characters) do
				if name ~= UNKNOWNOBJECT and not (name == playerFullName and realm == E.myrealm) then
					tinsert(data, {
						name = name,
						realm = realm,
						class = class,
						faction = faction,
						dType = "alt",
					})
				end
			end
		end
	end

	self:SortData()
end

---Add a Battle.net friend's WoW character of the same project and faction to the data.
---@param accountInfo BNetAccountInfo
---@param gameAccountInfo BNetGameAccountInfo
---@param tempKey table<string, boolean> Characters already added as WoW friends
local function AddBattleNetContact(accountInfo, gameAccountInfo, tempKey)
	if
		gameAccountInfo.clientProgram ~= "WoW"
		or gameAccountInfo.wowProjectID ~= WOW_PROJECT_ID
		or not gameAccountInfo.factionName
		or gameAccountInfo.factionName ~= E.myfaction
		or not gameAccountInfo.characterName
	then
		return
	end

	-- WoW Forever game accounts have no realmName
	local realm = gameAccountInfo.realmName or E.myrealm

	if not tempKey[gameAccountInfo.characterName .. "-" .. realm] then
		tinsert(data, {
			name = gameAccountInfo.characterName,
			realm = realm,
			class = GetNonLocalizedClass(gameAccountInfo.className),
			BNName = accountInfo.accountName,
			dType = "bnfriend",
		})
	end
end

function CT:BuildFriendsData()
	data = {}

	local tempKey = {}
	local numWoWFriend = C_FriendList_GetNumOnlineFriends()
	for i = 1, numWoWFriend do
		local info = C_FriendList_GetFriendInfoByIndex(i)
		if info.connected then
			local name, realm = F.Strings.Split(info.name, "-")
			realm = realm or E.myrealm
			tinsert(data, {
				name = name,
				realm = realm,
				class = GetNonLocalizedClass(info.className),
				dType = "friend",
			})
			tempKey[name .. "-" .. realm] = true
		end
	end

	local numBNOnlineFriend = select(2, BNGetNumFriends())

	for i = 1, numBNOnlineFriend do
		local accountInfo = C_BattleNet_GetFriendAccountInfo(i)
		if accountInfo and accountInfo.gameAccountInfo and accountInfo.gameAccountInfo.isOnline then
			local numGameAccounts = C_BattleNet_GetFriendNumGameAccounts(i)
			if numGameAccounts and numGameAccounts > 0 then
				for j = 1, numGameAccounts do
					local gameAccountInfo = C_BattleNet_GetFriendGameAccountInfo(i, j) --[[@as BNetGameAccountInfo]]
					AddBattleNetContact(accountInfo, gameAccountInfo, tempKey)
				end
			else
				AddBattleNetContact(accountInfo, accountInfo.gameAccountInfo, tempKey)
			end
		end
	end

	self:SortData()
end

function CT:BuildGuildData()
	data = {}

	if not IsInGuild() then
		return
	end

	-- Name and class are only stored on the row when sorting needs them; UpdatePage reads fresh info from memberIndex
	local needsMemberInfo = (self.db.sortMode or "DEFAULT") ~= "DEFAULT"

	local totalMembers = GetNumGuildMembers()
	for i = 1, totalMembers do
		local contact = {
			memberIndex = i,
			dType = "guild",
		}

		if needsMemberInfo then
			local fullName, _, _, _, _, _, _, _, _, _, className = GetGuildRosterInfo(i)
			if fullName then
				local name, realm = F.Strings.Split(fullName, "-")
				contact.name = name
				contact.realm = realm or E.myrealm
				contact.class = className
				contact.faction = E.myfaction
			end
		end

		tinsert(data, contact)
	end

	self:SortData()
end

function CT:BuildFavoriteData()
	data = {}
	for fullName in pairs(E.global.WT.item.contacts.favorites) do
		local name, realm = F.Strings.Split(fullName, "-")
		realm = realm or E.myrealm
		tinsert(data, {
			name = name,
			realm = realm,
			dType = "favorite",
		})
	end

	self:SortData(true)
end

function CT:ChangeCategory(type)
	type = type or self.db.defaultPage

	if type == "ALTS" then
		self:BuildAltsData()
	elseif type == "FRIENDS" then
		self:BuildFriendsData()
	elseif type == "GUILD" then
		self:BuildGuildData()
	elseif type == "FAVORITE" then
		self:BuildFavoriteData()
	else
		self:ChangeCategory(self.db.defaultPage)
		return
	end

	self.currentCategory = type
	currentPageIndex = 1
	self:UpdatePage(1)
end

function CT:SendMailFrame_OnShow()
	self:UpdateAltsTable()

	if self.db.forceHide then
		self.frame:Hide()
	else
		self.frame:Show()
	end
end

function CT:Initialize()
	self:UpdateAltsTable()
	self.db = E.db.WT.item.contacts

	if not self.db.enable or self.initialized then
		return
	end

	self:ConstructFrame()
	self:ConstructButtons()
	self:ConstructNameButtons()
	self:ConstructPageController()

	self:SecureHookScript(_G.SendMailFrame, "OnShow", "SendMailFrame_OnShow")

	self:ChangeCategory()
	self.initialized = true
end

function CT:ProfileUpdate()
	self.db = E.db.WT.item.contacts

	if self.db.enable then
		self:Initialize()
		self.frame:Show()
		self.toggleButton:Show()

		-- Rebuild the list so a changed sort mode applies immediately
		if self.currentCategory then
			self:ChangeCategory(self.currentCategory)
		end
	else
		if self.initialized then
			self.frame:Hide()
			self.toggleButton:Hide()
		end
	end
end

W:RegisterModule(CT:GetName())
