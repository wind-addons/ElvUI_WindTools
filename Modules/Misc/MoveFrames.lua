local W, F, E, L = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI, LocaleTable
local MF = W.Modules.MoveFrames ---@class MoveFrames
local B = E:GetModule("Bags")

local _G = _G
local pairs = pairs
local strsplit = strsplit
local tDeleteItem = tDeleteItem
local type = type

local GenerateFlatClosure = GenerateFlatClosure
local GetScreenHeight = GetScreenHeight
local GetScreenWidth = GetScreenWidth
local InCombatLockdown = InCombatLockdown
local RunNextFrame = RunNextFrame

local C_AddOns_IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local BlizzardFrames = {
	"AddonList",
	"BankFrame",
	"BonusRollFrame",
	"CatalogShopFrame",
	"ChatConfigFrame",
	"CinematicFrame",
	"ContainerFrame1",
	"ContainerFrameCombinedBags",
	"DestinyFrame",
	"GameMenuFrame",
	"GossipFrame",
	"GroupLootContainer",
	"GuildInviteFrame",
	"GuildRegistrarFrame",
	"HelpFrame",
	"ItemTextFrame",
	"LFDRoleCheckPopup",
	"LFGDungeonReadyDialog",
	"LFGDungeonReadyStatus",
	"LootFrame",
	"MerchantFrame",
	"ModelPreviewFrame",
	"PingSystemTutorial",
	"PVEFrame",
	"PVPReadyDialog",
	"PetitionFrame",
	"QuestFrame",
	"QuestLogPopupDetailFrame",
	"QuickKeybindFrame",
	"RaidBrowserFrame",
	"RaidParentFrame",
	"ReadyCheckListenerFrame",
	"RecruitAFriendRecruitmentFrame",
	"RecruitAFriendRewardsFrame",
	"ReportCheatingDialog",
	"ReportFrame",
	"SettingsPanel",
	"SplashFrame",
	"TabardFrame",
	"TaxiFrame",
	"TradeFrame",
	"TutorialFrame",
	["FriendsFrame"] = {
		"FriendsFrame.IgnoreListWindow",
	},
	["DressUpFrame"] = {
		"DressUpFrame.CustomSetDetailsPanel",
		"DressUpFrame.SetSelectionPanel",
	},
	["MailFrame"] = {
		"SendMailFrame",
		"MailFrameInset",
		["OpenMailFrame"] = {
			"OpenMailFrame.OpenMailSender",
			"OpenMailFrame.OpenMailFrameInset",
		},
	},
	["WorldMapFrame"] = {
		"QuestMapFrame",
	},
}

local BlizzardFramesOnDemand = {
	["Blizzard_AccountStore"] = {
		"AccountStoreFrame",
	},
	["Blizzard_AchievementUI"] = {
		["AchievementFrame"] = {
			"AchievementFrame.Header",
			"AchievementFrame.SearchResults",
		},
	},
	["Blizzard_AnimaDiversionUI"] = {
		["AnimaDiversionFrame"] = {
			"AnimaDiversionFrame.ScrollContainer",
			"AnimaDiversionFrame.ReinforceProgressFrame",
		},
	},
	["Blizzard_AlliedRacesUI"] = {
		"AlliedRacesFrame",
	},
	["Blizzard_ArchaeologyUI"] = {
		"ArchaeologyFrame",
	},
	["Blizzard_ArtifactUI"] = {
		"ArtifactFrame",
	},
	["Blizzard_AuctionHouseUI"] = {
		"AuctionHouseFrame",
	},
	["Blizzard_AzeriteEssenceUI"] = {
		"AzeriteEssenceUI",
	},
	["Blizzard_AzeriteRespecUI"] = {
		"AzeriteRespecFrame",
	},
	["Blizzard_AzeriteUI"] = {
		"AzeriteEmpoweredItemUI",
	},
	["Blizzard_BehavioralMessaging"] = {
		"BehavioralMessagingDetails",
	},
	["Blizzard_BindingUI"] = {
		"KeyBindingFrame",
	},
	["Blizzard_BlackMarketUI"] = {
		"BlackMarketFrame",
	},
	["Blizzard_Calendar"] = {
		["CalendarFrame"] = {
			"CalendarCreateEventFrame",
			"CalendarCreateEventInviteListScrollFrame",
			"CalendarViewEventFrame",
			"CalendarViewEventFrame.HeaderFrame",
			"CalendarViewEventInviteListScrollFrame",
			"CalendarViewHolidayFrame",
		},
	},
	["Blizzard_ChallengesUI"] = {
		"ChallengesKeystoneFrame",
	},
	["Blizzard_Channels"] = {
		"ChannelFrame",
		"CreateChannelPopup",
	},
	["Blizzard_ClickBindingUI"] = {
		["ClickBindingFrame"] = {
			"ClickBindingFrame.ScrollBox",
		},
		"ClickBindingFrame.TutorialFrame",
	},
	["Blizzard_ChromieTimeUI"] = {
		"ChromieTimeFrame",
	},
	["Blizzard_Collections"] = {
		"CollectionsJournal",
	},
	["Blizzard_Communities"] = {
		"ClubFinderGuildFinderFrame.RequestToJoinFrame",
		"ClubFinderCommunityAndGuildFinderFrame.RequestToJoinFrame",
		["CommunitiesFrame"] = {
			"CommunitiesFrame.GuildMemberDetailFrame",
			"CommunitiesFrame.NotificationSettingsDialog",
		},
		"CommunitiesFrame.RecruitmentDialog",
		"CommunitiesSettingsDialog",
		"CommunitiesGuildLogFrame",
		"CommunitiesGuildNewsFiltersFrame",
		"CommunitiesGuildTextEditFrame",
	},
	["Blizzard_CooldownViewer"] = {
		"CooldownViewerSettings",
	},
	["Blizzard_Contribution"] = {
		"ContributionCollectionFrame",
	},
	["Blizzard_CovenantPreviewUI"] = {
		"CovenantPreviewFrame",
	},
	["Blizzard_CovenantRenown"] = {
		"CovenantRenownFrame",
	},
	["Blizzard_CovenantSanctum"] = {
		"CovenantSanctumFrame",
	},
	["Blizzard_DeathRecap"] = {
		"DeathRecapFrame",
	},
	["Blizzard_DelvesCompanionConfiguration"] = {
		"DelvesCompanionConfigurationFrame",
		"DelvesCompanionAbilityListFrame",
	},
	["Blizzard_DelvesDifficultyPicker"] = {
		"DelvesDifficultyPickerFrame",
	},
	["Blizzard_EncounterJournal"] = {
		["EncounterJournal"] = {
			"EncounterJournal.instanceSelect.ScrollBox",
			"EncounterJournal.encounter.info.overviewScroll",
			"EncounterJournal.encounter.info.detailsScroll",
		},
	},
	["Blizzard_ExpansionLandingPage"] = {
		"ExpansionLandingPage",
	},
	["Blizzard_FlightMap"] = {
		"FlightMapFrame",
	},
	["Blizzard_GarrisonUI"] = {
		"GarrisonBuildingFrame",
		"GarrisonCapacitiveDisplayFrame",
		"GarrisonMissionFrame",
		"GarrisonMonumentFrame",
		"GarrisonRecruiterFrame",
		"GarrisonRecruitSelectFrame",
		"GarrisonShipyardFrame",
		"OrderHallMissionFrame",
		"BFAMissionFrame",
		["CovenantMissionFrame"] = {
			"CovenantMissionFrame.MissionTab",
			"CovenantMissionFrame.MissionTab.MissionPage",
			"CovenantMissionFrame.MissionTab.MissionPage.CostFrame",
			"CovenantMissionFrame.MissionTab.MissionPage.StartMissionFrame",
			"CovenantMissionFrame.MissionTab.MissionList.MaterialFrame",
			"CovenantMissionFrame.FollowerList.listScroll",
			"CovenantMissionFrame.FollowerList.MaterialFrame",
		},
		["GarrisonLandingPage"] = {
			"GarrisonLandingPageReportListListScrollFrame",
			"GarrisonLandingPageFollowerListListScrollFrame",
		},
	},
	["Blizzard_GenericTraitUI"] = {
		["GenericTraitFrame"] = {
			"GenericTraitFrame.ButtonsParent",
		},
	},
	["Blizzard_GMChatUI"] = {
		"GMChatStatusFrame",
	},
	["Blizzard_GuildBankUI"] = {
		"GuildBankFrame",
	},
	["Blizzard_GuildControlUI"] = {
		"GuildControlUI",
	},
	["Blizzard_GuildRename"] = {
		"GuildRenameFrame",
	},
	["Blizzard_HouseList"] = {
		"HouseListFrame",
	},
	["Blizzard_HousingBulletinBoard"] = {
		"HousingBulletinBoardFrame",
		"HousingInviteResidentFrame",
		"NeighborhoodChangeNameDialog",
	},
	["Blizzard_HousingCharter"] = {
		"HousingCharterRequestSignatureDialog",
	},
	["Blizzard_HousingCornerstone"] = {
		"HousingCornerstoneFrame",
		"HousingCornerstoneHouseInfoFrame",
		"HousingCornerstonePurchaseFrame",
		"HousingCornerstoneVisitorFrame",
		"ImportHouseConfirmationDialog",
		"MoveHouseConfirmationDialog",
	},
	["Blizzard_HousingCreateNeighborhood"] = {
		"HousingCreateCharterNeighborhoodConfirmationFrame",
		"HousingCreateNeighborhoodCharterFrame",
	},
	["Blizzard_HousingDashboard"] = {
		"HousingDashboardFrame",
	},
	["Blizzard_HousingHouseFinder"] = {
		"HouseFinderFrame",
	},
	["Blizzard_HousingHouseSettings"] = {
		"AbandonHouseConfirmationDialog",
		"HousingHouseSettingsFrame",
	},
	["Blizzard_HousingModelPreview"] = {
		"HousingModelPreviewFrame",
	},
	["Blizzard_InspectUI"] = {
		"InspectFrame",
	},
	["Blizzard_IslandsPartyPoseUI"] = {
		"IslandsPartyPoseFrame",
	},
	["Blizzard_IslandsQueueUI"] = {
		"IslandsQueueFrame",
	},
	["Blizzard_ItemInteractionUI"] = {
		"ItemInteractionFrame",
	},
	["Blizzard_ItemSocketingUI"] = {
		"ItemSocketingFrame",
	},
	["Blizzard_ItemUpgradeUI"] = {
		"ItemUpgradeFrame",
	},
	["Blizzard_Kiosk"] = {
		"GameKioskSessionStartedDialog",
	},
	["Blizzard_MacroUI"] = {
		"MacroFrame",
	},
	["Blizzard_MajorFactions"] = {
		"MajorFactionRenownFrame",
	},
	["Blizzard_ObliterumUI"] = {
		"ObliterumForgeFrame",
	},
	["Blizzard_MatchCelebrationPartyPoseUI"] = {
		"MatchCelebrationPartyPoseFrame",
	},
	["Blizzard_OrderHallUI"] = {
		"OrderHallTalentFrame",
	},
	["Blizzard_PlayerSpells"] = {
		"HeroTalentsSelectionDialog",
		["PlayerSpellsFrame"] = {
			"PlayerSpellsFrame.TalentsFrame.ButtonsParent",
		},
	},
	["Blizzard_PlayerChoice"] = {
		"PlayerChoiceFrame",
	},
	["Blizzard_Professions"] = {
		"InspectRecipeFrame",
		"ProfessionsFrame.CraftingPage.SchematicForm.QualityDialog",
		"ProfessionsFrame.OrdersPage.OrderView.OrderDetails.SchematicForm.QualityDialog",
		["ProfessionsFrame"] = {
			"ProfessionsFrame.CraftingPage.CraftingOutputLog",
			"ProfessionsFrame.CraftingPage.CraftingOutputLog.ScrollBox",
		},
	},
	["Blizzard_ProfessionsBook"] = {
		"ProfessionsBookFrame",
	},
	["Blizzard_ProfessionsCustomerOrders"] = {
		["ProfessionsCustomerOrdersFrame"] = {
			"ProfessionsCustomerOrdersFrame.Form",
			"ProfessionsCustomerOrdersFrame.Form.CurrentListings",
		},
	},
	["Blizzard_PVPMatch"] = {
		"PVPMatchResults",
	},
	["Blizzard_PVPUI"] = {
		"PVPMatchScoreboard",
	},
	["Blizzard_RemixArtifactUI"] = {
		["RemixArtifactFrame"] = {
			"RemixArtifactFrame.Header",
			"RemixArtifactFrame.ButtonsParent",
		},
	},
	["Blizzard_ScrappingMachineUI"] = {
		"ScrappingMachineFrame",
	},
	["Blizzard_Soulbinds"] = {
		"SoulbindViewer",
	},
	["Blizzard_StableUI"] = {
		"StableFrame",
	},
	["Blizzard_SubscriptionInterstitialUI"] = {
		"SubscriptionInterstitialFrame",
	},
	["Blizzard_TalentUI"] = {
		"PlayerTalentFrame",
	},
	["Blizzard_TimeManager"] = {
		"TimeManagerFrame",
	},
	["Blizzard_TokenUI"] = {
		"CurrencyTransferMenu",
	},
	["Blizzard_TorghastLevelPicker"] = {
		"TorghastLevelPickerFrame",
	},
	["Blizzard_TrainerUI"] = {
		"ClassTrainerFrame",
	},
	["Blizzard_Transmog"] = {
		"TransmogFrame",
	},
	["Blizzard_UIPanels_Game"] = {
		["CharacterFrame"] = {
			"CurrencyTransferLog",
			"PaperDollFrame",
			"ReputationFrame",
			"TokenFrame",
			"TokenFramePopup",
		},
	},
	["Blizzard_VoidStorageUI"] = {
		"VoidStorageFrame",
	},
	["Blizzard_WarfrontsPartyPoseUI"] = {
		"WarfrontsPartyPoseFrame",
	},
	["Blizzard_WeeklyRewards"] = {
		"WeeklyRewardsFrame",
	},
}

local ignorePositionRememberingFrames = {
	["GameMenuFrame"] = true,
	["BonusRollFrame"] = true,
	["PlayerChoiceFrame"] = true,
}

local disabled = {}
local framePaths = {}
local moveTargets = {}

local function GetFrame(frameOrName)
	local frame

	if frameOrName then
		if frameOrName.GetName then
			frame = frameOrName
		else
			frame = _G
			local path = { strsplit(".", frameOrName) }
			for i = 1, #path do
				frame = frame[path[i]]
				if not frame then
					return
				end
			end
		end
	end

	return frame
end

function MF:Remember(frame)
	if not self.db.rememberPositions or self.StopRunning then
		return
	end

	local path = framePaths[frame]
	if not path or path == "" or ignorePositionRememberingFrames[path] then
		return
	end

	local numPoints = frame:GetNumPoints()
	if numPoints and numPoints > 0 then
		self.db.framePositions[path] = {}
		for index = 1, numPoints do
			local anchorPoint, relativeFrame, relativePoint, offX, offY = frame:GetPoint(index)
			self.db.framePositions[path][index] = {
				anchorPoint = anchorPoint,
				relativeFrame = relativeFrame and relativeFrame:GetName() or "UIParent",
				relativePoint = relativePoint,
				offX = offX,
				offY = offY,
			}
		end
	end

	self:EnsureWindowInTheScreen(frame)
end

function MF:Reposition(frame, _, _, _, _, _, skip)
	if skip or InCombatLockdown() or not self.db or not self.db.rememberPositions or self.StopRunning then
		return
	end

	local path = framePaths[frame]
	if path == "" or ignorePositionRememberingFrames[path] then
		self.db.framePositions[path] = nil
		return
	end

	if not path or not self.db.framePositions[path] or #self.db.framePositions[path] == 0 then
		return
	end

	frame:ClearAllPoints()
	for _, record in pairs(self.db.framePositions[path]) do
		if type(record.relativeFrame) ~= "string" then
			record.relativeFrame = "UIParent"
		end
		local relativeFrame = GetFrame(record.relativeFrame or "UIParent")
		frame:Point(record.anchorPoint, relativeFrame, record.relativePoint, record.offX, record.offY, true)
	end

	self:EnsureWindowInTheScreen(frame)
end

---Check and ensure the window is completely within the screen bounds, it not, forget its remembered position
---@param frame Frame The frame to check
function MF:EnsureWindowInTheScreen(frame)
	if not self.db or not self.db.autoResetOffScreenFrames then
		return
	end

	local path = framePaths[frame]
	if not path or not self.db.framePositions[path] then
		return
	end

	local isOffScreen = false
	local left, right = frame:GetLeft(), frame:GetRight()
	local top, bottom = frame:GetTop(), frame:GetBottom()
	local screenWidth = GetScreenWidth()
	local screenHeight = GetScreenHeight()

	if E:IsSecretValue(left) or E:IsSecretValue(right) or E:IsSecretValue(top) or E:IsSecretValue(bottom) then
		return
	end

	if left and right and (right < 3 or left > screenWidth - 3) then
		isOffScreen = true
	end

	if top and bottom and (bottom < 3 or top > screenHeight - 3) then
		isOffScreen = true
	end

	if isOffScreen then
		self.db.framePositions[path] = nil
	end
end

function MF:Frame_StartMoving(this, button)
	if InCombatLockdown() and this:IsProtected() then
		return
	end

	local moveTarget = moveTargets[this]
	if button == "LeftButton" and moveTarget and moveTarget:IsMovable() and not disabled[moveTarget] then
		moveTarget:StartMoving()
	end
end

function MF:Frame_StopMoving(this, button)
	if InCombatLockdown() and this:IsProtected() then
		return
	end

	local moveTarget = moveTargets[this]
	if button == "LeftButton" and moveTarget then
		moveTarget:StopMovingOrSizing()
		MF:Remember(moveTarget)
	end
end

function MF:HandleFrame(this, bindTo)
	local thisFrame = GetFrame(this)
	local bindingTargetFrame = GetFrame(bindTo)

	if not thisFrame or moveTargets[thisFrame] then
		return
	end

	if InCombatLockdown() and thisFrame:IsProtected() then
		F.TaskManager:AfterCombat(function()
			self:HandleFrame(this, bindTo)
			-- Manually trigger a reposition after combat ends
			-- Some frames may need to run the fix function first, so reposition should be run next frame to avoid issues
			RunNextFrame(function()
				local repositionFrame = GetFrame(this)
				local moveTarget = repositionFrame and moveTargets[repositionFrame]
				if moveTarget then
					self:Reposition(moveTarget)
				end
			end)
		end)
		return
	end

	thisFrame:SetMovable(true)
	thisFrame:SetClampedToScreen(true)
	thisFrame:EnableMouse(true)
	moveTargets[thisFrame] = bindingTargetFrame or thisFrame

	framePaths[thisFrame] = this
	if not framePaths[moveTargets[thisFrame]] then
		framePaths[moveTargets[thisFrame]] = bindTo
	end

	self:SecureHookScript(thisFrame, "OnMouseDown", "Frame_StartMoving")
	self:SecureHookScript(thisFrame, "OnMouseUp", "Frame_StopMoving")

	if moveTargets[thisFrame] and not self:IsHooked(moveTargets[thisFrame], "SetPoint") then
		self:SecureHook(moveTargets[thisFrame], "SetPoint", "Reposition")
	end
end

function MF:HandleFramesWithTable(table, parent)
	for key, value in pairs(table) do
		if type(key) == "number" and type(value) == "string" then
			self:HandleFrame(value, parent)
		elseif type(key) == "string" and type(value) == "table" then
			self:HandleFrame(key, parent)
			self:HandleFramesWithTable(value, key)
		end
	end
end

function MF:HandleAddon(_, addon)
	local frameTable = BlizzardFramesOnDemand[addon]

	if not frameTable then
		return
	end

	self:HandleFramesWithTable(frameTable)

	-- fix from BlizzMove
	F.TaskManager:OutOfCombat(function()
		if addon == "Blizzard_EncounterJournal" then
			local replacement = function(rewardFrame)
				if rewardFrame.data then
					_G.EncounterJournalTooltip:ClearAllPoints()
				end
				self.hooks.AdventureJournal_Reward_OnEnter(rewardFrame)
			end
			self:RawHook("AdventureJournal_Reward_OnEnter", replacement, true)
			self:RawHookScript(_G.EncounterJournal.suggestFrame.Suggestion1.reward, "OnEnter", replacement)
			self:RawHookScript(_G.EncounterJournal.suggestFrame.Suggestion2.reward, "OnEnter", replacement)
			self:RawHookScript(_G.EncounterJournal.suggestFrame.Suggestion3.reward, "OnEnter", replacement)
		elseif addon == "Blizzard_Communities" then
			local dialog = _G.CommunitiesFrame.NotificationSettingsDialog
			if dialog then
				dialog:ClearAllPoints()
				dialog:SetAllPoints()
			end
		elseif addon == "Blizzard_PlayerChoice" and _G.PlayerChoiceFrame then
			_G.PlayerChoiceFrame:HookScript("OnHide", function()
				if not InCombatLockdown() or not _G.PlayerChoiceFrame:IsProtected() then
					_G.PlayerChoiceFrame:ClearAllPoints()
				end
			end)
		elseif addon == "Blizzard_PlayerSpells" and _G.HeroTalentsSelectionDialog and _G.PlayerSpellsFrame then
			local function startStopMoving(frame)
				if InCombatLockdown() and frame:IsProtected() then
					return
				end
				local backup = frame:IsMovable()
				frame:SetMovable(true)
				frame:StartMoving()
				frame:StopMovingOrSizing()
				frame:SetMovable(backup)
			end

			startStopMoving(_G.HeroTalentsSelectionDialog)
			_G.PlayerSpellsFrame:HookScript("OnShow", function(frame)
				startStopMoving(frame)
				RunNextFrame(GenerateFlatClosure(startStopMoving, frame))
			end)
			_G.HeroTalentsSelectionDialog:HookScript("OnShow", function(frame)
				startStopMoving(frame)
				RunNextFrame(GenerateFlatClosure(startStopMoving, frame))
			end)
		end
	end)
end

function MF:HandleElvUIBag(frameName)
	if not self.db.elvUIBags then
		return
	end
	local frame = B[frameName]

	if not frame or framePaths[frame] then
		return
	end

	frame:SetScript("OnDragStart", function(dragFrame)
		dragFrame:StartMoving()
	end)

	if frame.helpButton then
		frame.helpButton:SetScript("OnEnter", function(helpButton)
			local GameTooltip = _G.GameTooltip
			GameTooltip:SetOwner(helpButton, "ANCHOR_TOPLEFT", 0, 4)
			GameTooltip:ClearLines()
			GameTooltip:AddDoubleLine(L["Drag"] .. ":", L["Temporary Move"], 1, 1, 1)
			GameTooltip:AddDoubleLine(L["Hold Control + Right Click:"], L["Reset Position"], 1, 1, 1)
			GameTooltip:Show()
		end)
	end

	framePaths[frame] = "ElvUI_" .. frameName
end

---Check if the MoveFrames module is running
---@return boolean Whether the MoveFrames module is running
function MF:IsRunning()
	return E.private.WT.misc.moveFrames.enable and not W.Modules.MoveFrames.StopRunning
end

---Get the move target frame for a given frame
---@param frame Frame The frame to get the move target for
---@return Frame|nil The move target frame, or nil if not found
function MF:GetMoveTarget(frame)
	return moveTargets[frame]
end

---Handle the internal frame movement
---@param frame Frame The frame to move
---@param bindTo Frame|string? The frame to bind to, if not provided, it will bind to the same frame
---@param remember boolean? Whether to remember the frame position
function MF:InternalHandle(frame, bindTo, remember)
	if not self:IsRunning() then
		return
	end

	self:HandleFrame(frame, bindTo)

	if remember == false then
		framePaths[frame] = ""
	end
end

function MF:SetMovable(frame, movable)
	if not self:IsRunning() then
		return
	end

	local targetFrame = GetFrame(frame)
	if not targetFrame then
		return
	end

	disabled[targetFrame] = not movable
end

function MF:Initialize()
	if C_AddOns_IsAddOnLoaded("BlizzMove") then
		self.StopRunning = "BlizzMove"
		return
	end

	if C_AddOns_IsAddOnLoaded("MoveAnything") then
		self.StopRunning = "MoveAnything"
		return
	end

	self.db = E.private.WT.misc.moveFrames
	if not self.db or not self.db.enable then
		return
	end

	-- Trade Skill Master Speical Handling
	if C_AddOns_IsAddOnLoaded("TradeSkillMaster") and self.db.tradeSkillMasterCompatible then
		tDeleteItem(BlizzardFrames, "MerchantFrame")
	end

	-- ElvUI Mail Frame Speical Handling
	if _G.MailFrameInset then
		_G.OpenMailFrameInset:SetParent(_G.OpenMailFrame)
		_G.MailFrameInset:SetParent(_G.MailFrame)
	end

	-- Setup Blizzard Frames that are always loaded
	self:HandleFramesWithTable(BlizzardFrames)

	if _G.BattlefieldFrame and _G.PVPParentFrame then
		_G.BattlefieldFrame:SetParent(_G.PVPParentFrame)
		_G.BattlefieldFrame:ClearAllPoints()
		_G.BattlefieldFrame:SetAllPoints()
	end

	-- Setup Blizzard Frames that are loaded on demand
	self:RegisterEvent("ADDON_LOADED", "HandleAddon")
	for addon in pairs(BlizzardFramesOnDemand) do
		if C_AddOns_IsAddOnLoaded(addon) then
			self:HandleAddon(nil, addon)
		end
	end

	-- ElvUI Bag & Bank Frames
	F.TaskManager:OutOfCombat(self.HandleElvUIBag, self, "BagFrame")
	F.TaskManager:OutOfCombat(self.HandleElvUIBag, self, "BankFrame")

	local GetBagsShown = _G.ContainerFrameSettingsManager.GetBagsShown
	self:SecureHook(_G.ContainerFrameSettingsManager, "GetBagsShown", function()
		for _, bag in pairs(GetBagsShown(_G.ContainerFrameSettingsManager) or {}) do
			bag:ClearAllPoints()
		end
	end)
end

W:RegisterModule(MF:GetName())
