local W, F, E, L = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI, LocaleTable
local C = W.Utilities.Color
local S = W.Modules.Skins ---@type Skins
local TT = E:GetModule("Tooltip")
local T = W.Modules.Tooltips

local _G = _G
local floor = floor
local gsub = gsub
local hooksecurefunc = hooksecurefunc
local ipairs = ipairs
local pairs = pairs
local unpack = unpack

S:AddCallbackForAddon("RareScanner", nil, S:CreateAddonCheck("rareScanner"))

local function HideForeverSlices(slices)
	if not slices then
		return
	end

	for _, texture in ipairs(slices) do
		texture:Hide()
	end
end

local function HideForeverArt(frame)
	if not frame then
		return
	end

	if frame.Background then
		frame.Background:Hide()
	end

	HideForeverSlices(frame.BackgroundSlices)
	HideForeverSlices(frame.BorderSlices)
	HideForeverSlices(frame.ShadowSlices)

	if frame.Backdrop then
		frame.Backdrop:Hide()
	end

	if frame.NineSlice then
		frame.NineSlice:Hide()
	end

	if frame.Slices then
		frame.Slices:Hide()
	end
end

local function SkinForeverAlert(self, scannerButton)
	HideForeverArt(scannerButton.Skin)

	if scannerButton.Panels then
		for _, panel in ipairs(scannerButton.Panels) do
			panel:Hide()
			HideForeverArt(panel)
		end
	end

	if scannerButton.CloseButton then
		HideForeverArt(scannerButton.CloseButton)
		self:Proxy("HandleCloseButton", scannerButton.CloseButton)
		scannerButton.CloseButton:StripTextures()
		if scannerButton.CloseButton.Texture then
			scannerButton.CloseButton.Texture:Show()
			scannerButton.CloseButton.Texture:SetTexture(E.Media.Textures.Close)
		end
		if scannerButton.CloseButton.Label then
			scannerButton.CloseButton.Label:Hide()
		end
		scannerButton.CloseButton:ClearAllPoints()
		scannerButton.CloseButton:Size(20)
		scannerButton.CloseButton:Point("TOPRIGHT", -3, -3)
	end

	if scannerButton.FilterEntityButton then
		HideForeverArt(scannerButton.FilterEntityButton)
		self:Proxy("HandleButton", scannerButton.FilterEntityButton)
		scannerButton.FilterEntityButton:SetNormalTexture(W.Media.Icons.buttonMinus, true)
		scannerButton.FilterEntityButton:GetNormalTexture():SetTexCoord(0, 1, 0, 1)
		scannerButton.FilterEntityButton:SetPushedTexture(W.Media.Icons.buttonMinus, true)
		scannerButton.FilterEntityButton:GetPushedTexture():SetTexCoord(0, 1, 0, 1)
		if scannerButton.FilterEntityButton.Label then
			scannerButton.FilterEntityButton.Label:Hide()
		end
		scannerButton.FilterEntityButton:ClearAllPoints()
		scannerButton.FilterEntityButton:Size(16)
		scannerButton.FilterEntityButton:Point("TOPLEFT", scannerButton, "TOPLEFT", 5, -5)
	end

	if scannerButton.UnFilterEntityButton then
		HideForeverArt(scannerButton.UnFilterEntityButton)
		self:Proxy("HandleButton", scannerButton.UnFilterEntityButton)
		scannerButton.UnFilterEntityButton:SetNormalTexture([[Interface\WorldMap\Skull_64]], true)
		scannerButton.UnFilterEntityButton:GetNormalTexture():SetTexCoord(0, 0.5, 0, 0.5)
		scannerButton.UnFilterEntityButton:SetPushedTexture([[Interface\WorldMap\Skull_64]], true)
		scannerButton.UnFilterEntityButton:GetPushedTexture():SetTexCoord(0, 0.5, 0, 0.5)
		if scannerButton.UnFilterEntityButton.Label then
			scannerButton.UnFilterEntityButton.Label:Hide()
		end
		scannerButton.UnFilterEntityButton:ClearAllPoints()
		scannerButton.UnFilterEntityButton:Size(16)
		scannerButton.UnFilterEntityButton:Point("TOPLEFT", scannerButton, "TOPLEFT", 5, -5)
	end

	if scannerButton.Title then
		F.SetFont(scannerButton.Title)
	end

	if scannerButton.Description_text then
		F.SetFont(scannerButton.Description_text)
	end

	if scannerButton.TitleBackground then
		scannerButton.TitleBackground:Hide()
	end

	scannerButton:SetTemplate("Transparent")
	self:CreateShadow(scannerButton)

	if scannerButton.Center then
		scannerButton.Center:Show()
	end

	if scannerButton.TimerBar then
		if scannerButton.TimerBar.Background then
			scannerButton.TimerBar.Background:SetColorTexture(unpack(E.media.backdropcolor))
		end
		if scannerButton.TimerBar.Fill then
			scannerButton.TimerBar.Fill:SetColorTexture(unpack(E.media.rgbvaluecolor))
		end
	end
end

function S:RareScanner()
	self:DisableAddOnSkin("RareScanner")

	local scannerButton = _G["RARESCANNER_BUTTON"]
	if not scannerButton or not scannerButton.ModelView then
		return
	end

	if scannerButton.Skin then
		SkinForeverAlert(self, scannerButton)
		hooksecurefunc(scannerButton, "OnStyleApplied", function()
			SkinForeverAlert(self, scannerButton)
		end)
		if scannerButton.SetWantedMode then
			hooksecurefunc(scannerButton, "SetWantedMode", function()
				SkinForeverAlert(self, scannerButton)
			end)
		end
	else
		scannerButton:SetScript("OnEnter", nil)
		scannerButton:SetScript("OnLeave", nil)

		self:Proxy("HandleButton", scannerButton)

		if scannerButton.CloseButton then
			self:Proxy("HandleCloseButton", scannerButton.CloseButton)
			scannerButton.CloseButton:ClearAllPoints()
			scannerButton.CloseButton:Size(20)
			scannerButton.CloseButton:Point("TOPRIGHT", -3, -3)
		end

		if scannerButton.FilterEntityButton then
			self:Proxy("HandleButton", scannerButton.FilterEntityButton)
			scannerButton.FilterEntityButton:SetNormalTexture(W.Media.Icons.buttonMinus, true)
			scannerButton.FilterEntityButton:GetNormalTexture():SetTexCoord(0, 1, 0, 1)
			scannerButton.FilterEntityButton:SetPushedTexture(W.Media.Icons.buttonMinus, true)
			scannerButton.FilterEntityButton:GetPushedTexture():SetTexCoord(0, 1, 0, 1)
			scannerButton.FilterEntityButton:ClearAllPoints()
			scannerButton.FilterEntityButton:Size(16)
			scannerButton.FilterEntityButton:Point("TOPLEFT", scannerButton, "TOPLEFT", 5, -5)
		end

		if scannerButton.UnFilterEntityButton then
			self:Proxy("HandleButton", scannerButton.UnFilterEntityButton)
			scannerButton.UnFilterEntityButton:SetNormalTexture([[Interface\WorldMap\Skull_64]], true)
			scannerButton.UnFilterEntityButton:GetNormalTexture():SetTexCoord(0, 0.5, 0, 0.5)
			scannerButton.UnFilterEntityButton:SetPushedTexture([[Interface\WorldMap\Skull_64]], true)
			scannerButton.UnFilterEntityButton:GetPushedTexture():SetTexCoord(0, 0.5, 0, 0.5)
			scannerButton.UnFilterEntityButton:ClearAllPoints()
			scannerButton.UnFilterEntityButton:Size(16)
			scannerButton.UnFilterEntityButton:Point("TOPLEFT", scannerButton, "TOPLEFT", 5, -5)
		end

		if scannerButton.Title then
			F.SetFont(scannerButton.Title)
		end

		if scannerButton.Description_text then
			F.SetFont(scannerButton.Description_text)
		end

		scannerButton:SetTemplate("Transparent")
		self:CreateShadow(scannerButton)

		if scannerButton.Center then
			scannerButton.Center:Show()
		end

		for _, region in pairs({ scannerButton:GetRegions() }) do
			if region:GetObjectType() == "Texture" then
				if region:GetTexture() == 235408 then -- title background
					region:SetTexture(nil)
				end
			end
		end
	end

	if scannerButton.LootBar then
		if scannerButton.LootBar.LootBarToolTip then
			hooksecurefunc(scannerButton.LootBar.LootBarToolTip, "Show", function(tooltip)
				TT:SetStyle(_G.LootBarToolTip)

				if scannerButton.LootBar.LootBarToolTipComp1 and scannerButton.LootBar.LootBarToolTipComp1.Show then
					TT:SetStyle(scannerButton.LootBar.LootBarToolTipComp1)
				end

				if scannerButton.LootBar.LootBarToolTipComp2 and scannerButton.LootBar.LootBarToolTipComp2.Show then
					TT:SetStyle(scannerButton.LootBar.LootBarToolTipComp2)
				end
			end)
		end

		T:AddIconTooltip("LootBarToolTip")
		T:AddIconTooltip("LootBarToolTipComp1")
		T:AddIconTooltip("LootBarToolTipComp2")

		if scannerButton.Skin then
			hooksecurefunc(scannerButton.LootBar.itemFramesPool, "ShowPage", function(pool)
				for button in pool:EnumerateActive() do
					if button.RarityBorder then
						button.RarityBorder:Hide()
					end
					if button.RarityGlow then
						button.RarityGlow:Hide()
					end
					if button.IconMask then
						button.Icon:RemoveMaskTexture(button.IconMask)
					end

					if button.Icon and button.Icon:GetObjectType() == "Texture" then
						button.Icon:SetTexCoords()
					end

					local size = button.Icon:GetWidth() - 2
					button.Icon:Size(size)

					if not button.backdrop then
						button:CreateBackdrop()
						self:CreateShadow(button.backdrop)
					end
					button.backdrop:SetOutside(button.Icon)
				end
			end)
		else
			hooksecurefunc(scannerButton.LootBar.itemFramesPool, "Acquire", function(pool)
				for button in pool:EnumerateActive() do
					if not button.__windSkin then
						if button.Icon and button.Icon:GetObjectType() == "Texture" then
							button.Icon:SetTexCoords()
						end

						local size = button.Icon:GetWidth() - 2
						button.Icon:Size(size)

						button:CreateBackdrop()
						button.backdrop:SetOutside(button.Icon)
						self:CreateShadow(button.backdrop)
						button.__windSkin = true
					end
				end
			end)
		end
	end

	if scannerButton.Skin and scannerButton.Tooltip then
		hooksecurefunc(scannerButton.Tooltip, "Show", function(tooltip)
			TT:SetStyle(tooltip)
		end)
		T:AddIconTooltip("RSButtonTooltip")
	end

	for _, child in pairs({ _G.WorldMapFrame:GetChildren() }) do
		if
			child:GetObjectType() == "Frame"
			and child.EditBox
			and ((scannerButton.Skin and not child.relativeFrame) or (not scannerButton.Skin and child.relativeFrame))
		then
			if scannerButton.Skin then
				for _, region in pairs({ child.EditBox:GetRegions() }) do
					if region:GetObjectType() == "Texture" and region ~= child.EditBox.searchIcon then
						region:SetTexture(nil)
					end
				end

				self:Proxy("HandleEditBox", child.EditBox)
				child:ClearAllPoints()
				local ST = W:GetModule("SuperTracker")
				if ST.db and ST.db.enable and ST.db.waypointParse.enable and ST.WorldMapInput then
					child.EditBox:Height(ST.WorldMapInput:GetHeight())
					child:Point("LEFT", ST.WorldMapInput, "RIGHT", 12, 0)
				else
					child:Point("TOP", _G.WorldMapFrame.ScrollContainer, "TOP", 0, -5)
				end
			else
				for _, region in pairs({ child.EditBox:GetRegions() }) do
					if region:GetObjectType() == "Texture" then
						if region:GetTexture() then
							region:SetTexture(nil)
						end
					end
				end

				child.EditBox:ClearAllPoints()
				child.EditBox:SetAllPoints(child)

				local w, h = child:GetSize()
				child:Size(w, floor(h * 0.62))

				child:ClearAllPoints()
				local ST = W:GetModule("SuperTracker")
				if ST.db and ST.db.enable and ST.db.waypointParse.enable and ST.WorldMapInput then
					child.EditBox:SetTemplate()
					child.EditBox:Height(ST.WorldMapInput:GetHeight())
					child:Point("LEFT", ST.WorldMapInput, "RIGHT", 12, 0)
					local placeholder = child.EditBox:CreateFontString(nil, "ARTWORK")
					F.FontTemplate(placeholder, nil, nil, "OUTLINE")
					placeholder:SetText(C.StringByTemplate(L["RareScanner"], "gray-300"))
					placeholder:Point("CENTER", child, "CENTER", 0, 0)

					child.EditBox:HookScript("OnEditFocusGained", function()
						placeholder:Hide()
					end)

					child.EditBox:HookScript("OnEditFocusLost", function(eb)
						local inputText = eb:GetText()
						if not inputText or gsub(inputText, " ", "") == "" then
							placeholder:Show()
							return
						end
						placeholder:Hide()
					end)
				else
					child.EditBox:SetTemplate("Transparent")
					self:CreateShadow(child.EditBox)
					child:Point("TOP", _G.WorldMapFrame.ScrollContainer, "TOP", 0, -5)
				end
			end
			break
		end
	end
end
