local W, F, E, L = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI, LocaleTable
local S = W.Modules.Skins ---@type Skins

local _G = _G
local hooksecurefunc = hooksecurefunc
local pairs = pairs
local UnitIsUnit = UnitIsUnit

local function HideReadyCheckFrameForInitiator(initiator)
	if initiator and UnitIsUnit("player", initiator) then
		_G.ReadyCheckFrame:Hide()
	end
end

if not E.Forever then
	S:AddCallback("LookingForGroupFrames", "lfg", "lookingForGroup")
end

function S:LookingForGroupFrames()
	local frames = {
		_G.PVEFrame,
		_G.LFGDungeonReadyDialog,
		_G.LFGDungeonReadyStatus,
		_G.LFDRoleCheckPopup,
		_G.ReadyCheckListenerFrame,
		_G.QueueStatusFrame,
		_G.LFDReadyCheckPopup,
		_G.LFGListInviteDialog,
		_G.LFGListApplicationDialog,
	}

	for _, frame in pairs(frames) do
		self:CreateShadow(frame)
	end

	-- ShowReadyCheck leaves the empty parent shown when you start the check.
	hooksecurefunc("ShowReadyCheck", HideReadyCheckFrameForInitiator)

	for i = 1, 4 do
		self:ReskinTab(_G["PVEFrameTab" .. i])
	end

	if _G.LFDQueueFrameRandomScrollFrameChildFrame then
		local frame = _G.LFDQueueFrameRandomScrollFrameChildFrame
		F.SetFont(frame.title, E.db.general.font)
		F.SetFont(frame.description, E.db.general.font)
		F.SetFont(frame.rewardsLabel, E.db.general.font)
		F.SetFont(frame.rewardsDescription, E.db.general.font)
	end

	-- if no party found, the button also need skin
	S:Proxy("HandleButton", _G.LFGListFrame.SearchPanel.ScrollBox.StartGroupButton)

	_G.LFGListFrame.SearchPanel.FilterButton:Width(93)
	F.InternalizeMethod(_G.LFGListFrame.SearchPanel.FilterButton, "SetWidth", true)
end
