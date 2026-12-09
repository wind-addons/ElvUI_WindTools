local W, F, E, L, V, P, G = unpack((select(2, ...))) ---@type WindTools, Functions, ElvUI, LocaleTable, PrivateDB, ProfileDB, GlobalDB
local options = W.options.skins.args
local LSM = E.Libs.LSM
local S = W.Modules.Skins ---@type Skins
local C = W.Utilities.Color

local _G = _G
local format = format
local pairs = pairs
local type = type

local GetTime = GetTime

local C_AddOns_DoesAddOnExist = C_AddOns.DoesAddOnExist
local C_Spell_GetSpellTexture = C_Spell.GetSpellTexture

local RED_FONT_COLOR = RED_FONT_COLOR
local YELLOW_FONT_COLOR = YELLOW_FONT_COLOR

local function ApplyLossOfControlLive()
	local frame = _G.LossOfControlFrame
	if frame and frame:IsShown() then
		S:LossOfControlFrame_SetUpDisplay(frame)
	end
end

options.desc = {
	order = 1,
	type = "group",
	inline = true,
	name = L["Description"],
	args = {
		feature_1 = {
			order = 1,
			type = "description",
			name = L["WindTools provides a new shadow style for original ElvUI."],
			fontSize = "medium",
		},
		feature_2 = {
			order = 2,
			type = "description",
			name = L["You can customize the global shadow color, disable some skins, set the level of vignetting, etc."],
			fontSize = "medium",
		},
		feature_3 = {
			order = 3,
			type = "description",
			name = L["WindSkins is all in control, enjoy your own ElvUI interface!"],
			fontSize = "medium",
		},
	},
}

options.general = {
	order = 2,
	type = "group",
	name = L["General"],
	get = function(info)
		return E.private.WT.skins[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	args = {
		enable = {
			order = 1,
			type = "toggle",
			name = L["Enable"],
			width = 0.7,
		},
		resourcePage = {
			order = 2,
			type = "execute",
			name = F.GetWindStyleText(L["More Resources"]),
			desc = format(
				"%s\n%s\n\n|cff00d1b2%s|r (%s)\n%s\n%s\n%s",
				L["Open the project page and download more resources."],
				L["e.g. chat bubble texture with shadow (also in instance)"],
				L["Tips"],
				L["Editbox"],
				L["CTRL+A: Select All"],
				L["CTRL+C: Copy"],
				L["CTRL+V: Paste"]
			),
			func = function()
				if E.global.general.locale == "zhCN" then
					E:StaticPopup_Show("WINDTOOLS_EDITBOX", nil, nil, "https://bbs.nga.cn/read.php?tid=31851882")
				else
					E:StaticPopup_Show("WINDTOOLS_EDITBOX", nil, nil, "https://wind-addons.github.io/ElvUI_WindTools")
				end
			end,
			width = 1.2,
		},
		merathilisUISkin = {
			order = 3,
			type = "toggle",
			name = format(L["Use %s Skins"], L["MerathilisUI"]),
			width = 1.2,
			desc = format(
				"%s\n%s: %s",
				format(L["Add skins for all modules inside %s with %s functions."], W.Title, L["MerathilisUI"]),
				C.StringByTemplate(L["Notice"], "rose-500"),
				format(L["It doesn't mean that the %s Skins will not be applied."], W.Title)
			),
			hidden = function()
				return not C_AddOns_DoesAddOnExist("ElvUI_MerathilisUI")
			end,
		},
		general = {
			order = 4,
			type = "group",
			name = L["General"],
			inline = true,
			disabled = function()
				return not E.private.WT.skins.enable
			end,
			args = {
				windtools = {
					order = 1,
					type = "toggle",
					name = L["WindTools Modules"],
				},
				removeParchment = {
					order = 2,
					type = "toggle",
					name = L["Parchment Remover"],
					set = function(info, value)
						E.private.WT.skins.removeParchment = value
						E.private.skins.parchmentRemoverEnable = E.private.WT.skins.removeParchment
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				imeTransparentBackdrop = {
					order = 3,
					width = 2,
					type = "toggle",
					name = L["IME Transparent Backdrop"],
					desc = L["Enable a transparent backdrop for the IME candidate frame."],
					get = function(info)
						return E.private.WT.skins.ime.transparentBackdrop
					end,
					set = function(info, value)
						E.private.WT.skins.ime.transparentBackdrop = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
			},
		},
		shadow = {
			order = 5,
			type = "group",
			name = L["Shadow"],
			inline = true,
			disabled = function()
				return not E.private.WT.skins.enable
			end,
			args = {
				shadow = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
				},
				increasedSize = {
					order = 2,
					type = "range",
					name = L["Increase Size"],
					desc = L["Make shadow thicker."],
					min = 0,
					max = 10,
					step = 1,
				},
				color = {
					order = 3,
					type = "color",
					name = L["Shadow Color"],
					hasAlpha = false,
					get = function(info)
						local db = E.private.WT.skins.color
						local default = V.skins.color
						return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.color
						db.r, db.g, db.b = r, g, b
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function()
						return not E.private.WT.skins.enable
					end,
				},
			},
		},
		vignetting = {
			order = 6,
			type = "group",
			name = L["Vignetting"],
			inline = true,
			get = function(info)
				return E.db.WT.skins.vignetting[info[#info]]
			end,
			set = function(info, value)
				E.db.WT.skins.vignetting[info[#info]] = value
				S:UpdateVignettingConfig()
			end,
			disabled = function()
				return not E.private.WT.skins.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
				},
				level = {
					order = 2,
					type = "range",
					name = L["Level"],
					desc = L["Change the alpha of vignetting."],
					disabled = function()
						return not E.db.WT.skins.vignetting.enable
					end,
					min = 1,
					max = 100,
					step = 1,
				},
			},
		},
		uiErrors = {
			order = 7,
			type = "group",
			name = W.Title .. " - " .. L["UI Errors Frame"],
			inline = true,
			disabled = function()
				return not E.private.WT.skins.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					desc = L["Replace the native UIErrorsFrame with a custom one that supports skinning."],
					get = function()
						return E.private.WT.skins.uiErrors.enable
					end,
					set = function(_, value)
						E.private.WT.skins.uiErrors.enable = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				desc = {
					order = 2,
					type = "description",
					name = L["The middle top errors / messages frame (also used for quest progress text)."],
				},
				width = {
					order = 3,
					type = "range",
					name = L["Width"],
					desc = L["Set the width of UIErrorsFrame."],
					min = 256,
					max = 4096,
					step = 1,
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function()
						return E.private.WT.skins.uiErrors.width
					end,
					set = function(_, value)
						E.private.WT.skins.uiErrors.width = value
						if W.UIErrorsFrame then
							W.UIErrorsFrame:Width(value)
						end
					end,
				},
				height = {
					order = 4,
					type = "range",
					name = L["Height"],
					min = 20,
					max = 240,
					step = 1,
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function()
						return E.private.WT.skins.uiErrors.height or (V.skins.uiErrors.height or 60)
					end,
					set = function(_, value)
						E.private.WT.skins.uiErrors.height = value
						if W.UIErrorsFrame then
							W.UIErrorsFrame:Height(value)
						end
					end,
				},
				normalTextClassColor = {
					order = 5,
					type = "toggle",
					name = L["Class Color"],
					desc = L["Replace the default color used for messages with class color."],
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function(info)
						return E.private.WT.skins.uiErrors.normalTextClassColor
					end,
					set = function(info, value)
						E.private.WT.skins.uiErrors.normalTextClassColor = value
					end,
				},
				normalTextColor = {
					order = 6,
					type = "color",
					name = L["Default"],
					desc = L["Replace the default color used for messages."],
					hasAlpha = true,
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function(info)
						local db = E.private.WT.skins.uiErrors.normalTextColor
						local default = V.skins.uiErrors.normalTextColor
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.uiErrors.normalTextColor
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
					hidden = function()
						return E.private.WT.skins.uiErrors.normalTextClassColor
					end,
				},
				redTextColor = {
					order = 7,
					type = "color",
					name = L["Red"],
					desc = L["Replace the default color used for error messages."],
					hasAlpha = true,
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function(info)
						local db = E.private.WT.skins.uiErrors.redTextColor
						local default = V.skins.uiErrors.redTextColor
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.uiErrors.redTextColor
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
				yellowTextColor = {
					order = 8,
					type = "color",
					name = L["Yellow"],
					desc = L["Replace the default color used for warning messages."],
					hasAlpha = true,
					disabled = function()
						return not E.private.WT.skins.uiErrors.enable
					end,
					get = function(info)
						local db = E.private.WT.skins.uiErrors.yellowTextColor
						local default = V.skins.uiErrors.yellowTextColor
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.uiErrors.yellowTextColor
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
				testButton = {
					order = 9,
					type = "execute",
					name = L["Test"],
					func = function()
						_G.UIErrorsFrame:AddMessage(format("[%s] %s", L["WindTools"], L["This is a test message"]))
						_G.UIErrorsFrame:AddMessage(
							format("[%s] %s (%s)", L["WindTools"], L["This is a test message"], L["Red"]),
							RED_FONT_COLOR:GetRGBA()
						)
						_G.UIErrorsFrame:AddMessage(
							format("[%s] %s (%s)", L["WindTools"], L["This is a test message"], L["Yellow"]),
							YELLOW_FONT_COLOR:GetRGBA()
						)
					end,
				},
			},
		},
	},
}

options.font = {
	order = 3,
	type = "group",
	name = L["Font"],
	args = {
		actionStatus = {
			order = 1,
			type = "group",
			inline = true,
			name = L["Action Status"],
			get = function(info)
				return E.private.WT.skins.actionStatus[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.actionStatus[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			args = {
				name = {
					order = 1,
					type = "select",
					dialogControl = "LSM30_Font",
					name = L["Font"],
					values = LSM:HashTable("font"),
				},
				style = {
					order = 2,
					type = "select",
					name = L["Outline"],
					values = {
						NONE = L["None"],
						OUTLINE = L["Outline"],
						THICKOUTLINE = L["Thick"],
						SHADOW = L["|cff888888Shadow|r"],
						SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
						SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
						MONOCHROME = L["|cFFAAAAAAMono|r"],
						MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
						MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
					},
				},
				size = {
					order = 3,
					name = L["Size"],
					type = "range",
					min = 5,
					max = 60,
					step = 1,
				},
			},
		},
		imeLabel = {
			order = 2,
			type = "group",
			inline = true,
			name = L["Input Method Editor"] .. " - " .. L["Label"],
			get = function(info)
				return E.private.WT.skins.ime.label[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.ime.label[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			args = {
				name = {
					order = 1,
					type = "select",
					dialogControl = "LSM30_Font",
					name = L["Font"],
					values = LSM:HashTable("font"),
				},
				style = {
					order = 2,
					type = "select",
					name = L["Outline"],
					values = {
						NONE = L["None"],
						OUTLINE = L["Outline"],
						THICKOUTLINE = L["Thick"],
						SHADOW = L["|cff888888Shadow|r"],
						SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
						SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
						MONOCHROME = L["|cFFAAAAAAMono|r"],
						MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
						MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
					},
				},
				size = {
					order = 3,
					name = L["Size"],
					type = "range",
					min = 5,
					max = 60,
					step = 1,
				},
			},
		},
		imeCandidate = {
			order = 3,
			type = "group",
			inline = true,
			name = L["Input Method Editor"] .. " - " .. L["Candidate"],
			get = function(info)
				return E.private.WT.skins.ime.candidate[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.ime.candidate[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			args = {
				name = {
					order = 1,
					type = "select",
					dialogControl = "LSM30_Font",
					name = L["Font"],
					values = LSM:HashTable("font"),
				},
				style = {
					order = 2,
					type = "select",
					name = L["Outline"],
					values = {
						NONE = L["None"],
						OUTLINE = L["Outline"],
						THICKOUTLINE = L["Thick"],
						SHADOW = L["|cff888888Shadow|r"],
						SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
						SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
						MONOCHROME = L["|cFFAAAAAAMono|r"],
						MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
						MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
					},
				},
				size = {
					order = 3,
					name = L["Size"],
					type = "range",
					min = 5,
					max = 60,
					step = 1,
				},
			},
		},
	},
}

options.cooldownViewer = {
	order = 4,
	type = "group",
	name = L["Cooldown Viewer"],
	args = {
		notice = {
			order = 1,
			type = "group",
			name = " ",
			inline = true,
			args = {
				desc = {
					order = 1,
					type = "description",
					name = C.StringByTemplate(L["Notice"], "rose-500")
						.. " "
						.. L["This module will override ElvUI's Cooldown Manager count font settings."],
					width = "full",
					fontSize = "medium",
				},
				desc2 = {
					order = 2,
					type = "description",
					hidden = function()
						return E.private.WT.skins.blizzard.enable
							and E.private.skins.blizzard.cooldownManager
							and E.private.WT.skins.blizzard.cooldownViewer
					end,
					name = format(
						L["To enable the modifications below, you need to enable [%s] - [%s] skin first."],
						L["Blizzard"],
						F.GetWindStyleText(L["Cooldown Viewer"])
					),
					width = "full",
					fontSize = "medium",
				},
			},
		},
		enable = {
			order = 2,
			type = "toggle",
			name = L["Enable"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			disabled = function()
				return not E.private.WT.skins.blizzard.enable
					or not E.private.skins.blizzard.cooldownManager
					or not E.private.WT.skins.blizzard.cooldownViewer
			end,
		},
		general = {
			order = 10,
			type = "group",
			inline = true,
			name = L["General"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			disabled = function()
				return not E.private.WT.skins.cooldownViewer.enable
			end,
			args = {
				barShadow = {
					order = 1,
					type = "toggle",
					name = L["Shadow"] .. " - " .. L["Bar"],
				},
				iconShadow = {
					order = 2,
					type = "toggle",
					name = L["Shadow"] .. " - " .. L["Icon"],
				},
				-- TODO: disable for now
				-- useBlizzardGlow = {
				-- 	order = 3,
				-- 	type = "toggle",
				-- 	name = L["Use Blizzard Glow"],
				-- 	desc = L["Disable ElvUI's LibCustomGlow for fixing cooldown animations."],
				-- },
				removeDebuffBorder = {
					order = 4,
					type = "toggle",
					width = 2,
					name = L["Remove Debuff Border"],
					desc = L["Remove the red border around icons when the cooldown is caused by debuffs."],
				},
			},
		},
		essential = {
			order = 11,
			type = "group",
			name = L["Essential"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
				S:CooldownManager_HandleViewer(_G.EssentialCooldownViewer)
			end,
			disabled = function()
				return not E.private.WT.skins.cooldownViewer.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				frameStrata = {
					order = 2,
					type = "select",
					name = L["Frame Strata"],
					values = {
						BACKGROUND = "BACKGROUND",
						LOW = "LOW",
						MEDIUM = "MEDIUM",
						HIGH = "HIGH",
						DIALOG = "DIALOG",
						TOOLTIP = "TOOLTIP",
					},
				},
				frameLevel = {
					order = 3,
					type = "range",
					name = L["Frame Level"],
					min = 1,
					max = 2000,
					step = 1,
				},
				iconHeightRatio = {
					order = 4,
					type = "range",
					name = L["Icon Height Ratio"],
					desc = L["Set the height ratio of icons inside Cooldown Viewer."],
					min = 0.1,
					max = 2,
					step = 0.01,
				},
				chargeCountText = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Charge Count Text"],
					get = function(info)
						return E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]] = value
						S:CooldownManager_HandleViewer(_G.EssentialCooldownViewer)
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
						justifyH = {
							order = 4,
							type = "select",
							name = L["Horizontal Justify"],
							values = {
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
							},
						},
						point = {
							order = 5,
							type = "select",
							name = L["Anchor Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						relativePoint = {
							order = 6,
							type = "select",
							name = L["Relative Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						offsetX = {
							order = 4,
							name = L["X-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
						offsetY = {
							order = 5,
							name = L["Y-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
					},
				},
			},
		},
		utility = {
			order = 13,
			type = "group",
			name = L["Utility"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
				S:CooldownManager_HandleViewer(_G.UtilityCooldownViewer)
			end,
			disabled = function()
				return not E.private.WT.skins.cooldownViewer.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				frameStrata = {
					order = 2,
					type = "select",
					name = L["Frame Strata"],
					values = {
						BACKGROUND = "BACKGROUND",
						LOW = "LOW",
						MEDIUM = "MEDIUM",
						HIGH = "HIGH",
						DIALOG = "DIALOG",
						TOOLTIP = "TOOLTIP",
					},
				},
				frameLevel = {
					order = 3,
					type = "range",
					name = L["Frame Level"],
					min = 1,
					max = 2000,
					step = 1,
				},
				iconHeightRatio = {
					order = 4,
					type = "range",
					name = L["Icon Height Ratio"],
					desc = L["Set the height ratio of icons inside Cooldown Viewer."],
					min = 0.1,
					max = 2,
					step = 0.01,
				},
				chargeCountText = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Charge Count Text"],
					get = function(info)
						return E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]] = value
						S:CooldownManager_HandleViewer(_G.EssentialCooldownViewer)
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
						justifyH = {
							order = 4,
							type = "select",
							name = L["Horizontal Justify"],
							values = {
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
							},
						},
						point = {
							order = 5,
							type = "select",
							name = L["Anchor Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						relativePoint = {
							order = 6,
							type = "select",
							name = L["Relative Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						offsetX = {
							order = 4,
							name = L["X-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
						offsetY = {
							order = 5,
							name = L["Y-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
					},
				},
			},
		},
		buffIcon = {
			order = 14,
			type = "group",
			name = L["Buff Icon"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
				S:CooldownManager_HandleViewer(_G.BuffIconCooldownViewer)
			end,
			disabled = function()
				return not E.private.WT.skins.cooldownViewer.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				frameStrata = {
					order = 2,
					type = "select",
					name = L["Frame Strata"],
					values = {
						BACKGROUND = "BACKGROUND",
						LOW = "LOW",
						MEDIUM = "MEDIUM",
						HIGH = "HIGH",
						DIALOG = "DIALOG",
						TOOLTIP = "TOOLTIP",
					},
				},
				frameLevel = {
					order = 3,
					type = "range",
					name = L["Frame Level"],
					min = 1,
					max = 2000,
					step = 1,
				},
				iconHeightRatio = {
					order = 4,
					type = "range",
					name = L["Icon Height Ratio"],
					desc = L["Set the height ratio of icons inside Cooldown Viewer."],
					min = 0.1,
					max = 2,
					step = 0.01,
				},
				chargeCountText = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Charge Count Text"],
					get = function(info)
						return E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 2]][info[#info - 1]][info[#info]] = value
						S:CooldownManager_HandleViewer(_G.EssentialCooldownViewer)
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
						justifyH = {
							order = 4,
							type = "select",
							name = L["Horizontal Justify"],
							values = {
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
							},
						},
						point = {
							order = 5,
							type = "select",
							name = L["Anchor Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						relativePoint = {
							order = 6,
							type = "select",
							name = L["Relative Point"],
							values = {
								TOPLEFT = L["TOPLEFT"],
								TOP = L["TOP"],
								TOPRIGHT = L["TOPRIGHT"],
								LEFT = L["LEFT"],
								CENTER = L["CENTER"],
								RIGHT = L["RIGHT"],
								BOTTOMLEFT = L["BOTTOMLEFT"],
								BOTTOM = L["BOTTOM"],
								BOTTOMRIGHT = L["BOTTOMRIGHT"],
							},
						},
						offsetX = {
							order = 4,
							name = L["X-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
						offsetY = {
							order = 5,
							name = L["Y-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
					},
				},
			},
		},
		buffBar = {
			order = 15,
			type = "group",
			name = L["Buff Bar"],
			get = function(info)
				return E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
				S:CooldownManager_HandleViewer(_G.BuffBarCooldownViewer)
			end,
			disabled = function()
				return not E.private.WT.skins.cooldownViewer.enable
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					set = function(info, value)
						E.private.WT.skins.cooldownViewer[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				frameStrata = {
					order = 2,
					type = "select",
					name = L["Frame Strata"],
					values = {
						BACKGROUND = "BACKGROUND",
						LOW = "LOW",
						MEDIUM = "MEDIUM",
						HIGH = "HIGH",
						DIALOG = "DIALOG",
						TOOLTIP = "TOOLTIP",
					},
				},
				frameLevel = {
					order = 3,
					type = "range",
					name = L["Frame Level"],
					min = 1,
					max = 2000,
					step = 1,
				},
				barTexture = {
					order = 4,
					type = "select",
					dialogControl = "LSM30_Statusbar",
					name = L["Bar Texture"],
					values = LSM:HashTable("statusbar"),
				},
				colorLeft = {
					order = 5,
					type = "color",
					name = L["Left Color"],
					hasAlpha = true,
					get = function(info)
						local db = E.private.WT.skins.cooldownViewer.buffBar.colorLeft
						local default = V.skins.cooldownViewer.buffBar.colorLeft
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.cooldownViewer.buffBar.colorLeft
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
				colorRight = {
					order = 6,
					type = "color",
					name = L["Right Color"],
					hasAlpha = true,
					get = function(info)
						local db = E.private.WT.skins.cooldownViewer.buffBar.colorRight
						local default = V.skins.cooldownViewer.buffBar.colorRight
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.cooldownViewer.buffBar.colorRight
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
			},
		},
	},
}

options.lossOfControl = {
	order = 5,
	type = "group",
	name = L["Loss Of Control"],
	args = {
		enable = {
			order = 1,
			type = "toggle",
			name = L["Enable"],
			get = function(info)
				return E.private.WT.skins.lossOfControl[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.lossOfControl[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			disabled = function()
				return not E.private.WT.skins.blizzard.enable
					or not E.private.skins.blizzard.losscontrol
					or not E.private.WT.skins.blizzard.lossOfControl
			end,
		},
		test = {
			order = 2,
			type = "group",
			inline = true,
			name = L["Test"],
			args = {
				testStun = {
					order = 1,
					type = "execute",
					name = L["Test"],
					func = function()
						local frame = _G.LossOfControlFrame
						if not frame then
							return
						end

						frame:SetUpDisplay(true, {
							locType = "STUN",
							spellID = 408,
							displayText = L["Stunned"],
							iconTexture = C_Spell_GetSpellTexture(408),
							startTime = GetTime(),
							timeRemaining = 6,
							duration = 6,
							lockoutSchool = 0,
							priority = 5,
							displayType = 1,
						})
						frame.fadeDelayTime = nil
						frame.fadeTime = 3600
					end,
				},
				stop = {
					order = 2,
					type = "execute",
					name = L["Stop"],
					func = function()
						local frame = _G.LossOfControlFrame
						if frame then
							frame:Hide()
						end
					end,
				},
			},
		},
		icon = {
			order = 10,
			type = "group",
			inline = true,
			name = L["Icon"],
			get = function(info)
				return E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]] = value
				ApplyLossOfControlLive()
			end,
			disabled = function()
				return not E.private.WT.skins.lossOfControl.enable
			end,
			args = {
				iconSize = {
					order = 1,
					type = "range",
					name = L["Icon Size"],
					min = 20,
					max = 120,
					step = 1,
				},
				iconShadow = {
					order = 2,
					type = "toggle",
					name = L["Icon Shadow"],
				},
				anchor = {
					order = 4,
					type = "select",
					name = L["Anchor"],
					desc = L["The anchor point of the icon within the frame."],
					values = {
						TOPLEFT = L["TOPLEFT"],
						TOP = L["TOP"],
						TOPRIGHT = L["TOPRIGHT"],
						LEFT = L["LEFT"],
						CENTER = L["CENTER"],
						RIGHT = L["RIGHT"],
						BOTTOMLEFT = L["BOTTOMLEFT"],
						BOTTOM = L["BOTTOM"],
						BOTTOMRIGHT = L["BOTTOMRIGHT"],
					},
				},
				offsetX = {
					order = 5,
					type = "range",
					name = L["X-Offset"],
					desc = L["Horizontal offset from the anchor point."],
					min = -200,
					max = 200,
					step = 1,
				},
				offsetY = {
					order = 6,
					type = "range",
					name = L["Y-Offset"],
					desc = L["Vertical offset from the anchor point."],
					min = -200,
					max = 200,
					step = 1,
				},
			},
		},
		abilityName = {
			order = 11,
			type = "group",
			inline = true,
			name = L["Ability Name"],
			get = function(info)
				return E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]] = value
				ApplyLossOfControlLive()
			end,
			disabled = function()
				return not E.private.WT.skins.lossOfControl.enable
			end,
			args = {
				hide = {
					order = 1,
					type = "toggle",
					name = L["Hide"],
					desc = L["Hide the ability name text and only show the icon."],
				},
				justifyH = {
					order = 2,
					type = "select",
					name = L["Alignment"],
					desc = L["Controls the anchor side of the text relative to the frame center."],
					values = {
						LEFT = L["LEFT"],
						CENTER = L["CENTER"],
						RIGHT = L["RIGHT"],
					},
				},
				offsetX = {
					order = 3,
					type = "range",
					name = L["X-Offset"],
					desc = L["Horizontal offset from the frame center."],
					min = -200,
					max = 200,
					step = 1,
				},
				offsetY = {
					order = 4,
					type = "range",
					name = L["Y-Offset"],
					desc = L["Vertical offset from the frame center."],
					min = -200,
					max = 200,
					step = 1,
				},
				font = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Font"],
					get = function(info)
						return E.private.WT.skins.lossOfControl[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.lossOfControl[info[#info - 2]][info[#info - 1]][info[#info]] = value
						ApplyLossOfControlLive()
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
					},
				},
			},
		},
		timeLeft = {
			order = 12,
			type = "group",
			inline = true,
			name = L["Time Left"],
			get = function(info)
				return E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.lossOfControl[info[#info - 1]][info[#info]] = value
				ApplyLossOfControlLive()
			end,
			disabled = function()
				return not E.private.WT.skins.lossOfControl.enable
			end,
			args = {
				hide = {
					order = 1,
					type = "toggle",
					name = L["Hide"],
					desc = L["Hide the time left text."],
				},
				justifyH = {
					order = 2,
					type = "select",
					name = L["Alignment"],
					desc = L["Controls the anchor side of the text relative to the frame center."],
					values = {
						LEFT = L["LEFT"],
						CENTER = L["CENTER"],
						RIGHT = L["RIGHT"],
					},
				},
				offsetX = {
					order = 3,
					type = "range",
					name = L["X-Offset"],
					desc = L["Horizontal offset from the frame center."],
					min = -200,
					max = 200,
					step = 1,
				},
				offsetY = {
					order = 4,
					type = "range",
					name = L["Y-Offset"],
					desc = L["Vertical offset from the frame center."],
					min = -200,
					max = 200,
					step = 1,
				},
				font = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Font"],
					get = function(info)
						return E.private.WT.skins.lossOfControl[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.lossOfControl[info[#info - 2]][info[#info - 1]][info[#info]] = value
						ApplyLossOfControlLive()
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
					},
				},
			},
		},
		backdrop = {
			order = 13,
			type = "group",
			inline = true,
			name = L["Backdrop"],
			get = function(info)
				local db = E.private.WT.skins.lossOfControl.backdrop
				return db[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.lossOfControl.backdrop[info[#info]] = value
				ApplyLossOfControlLive()
			end,
			disabled = function()
				return not E.private.WT.skins.lossOfControl.enable
			end,
			args = {
				useCustomColor = {
					order = 1,
					type = "toggle",
					name = L["Use Custom Color"],
					desc = L["Use a custom border color for the icon backdrop."],
				},
				borderColor = {
					order = 2,
					type = "color",
					name = L["Border Color"],
					hasAlpha = false,
					get = function(info)
						local db = E.private.WT.skins.lossOfControl.backdrop
						if not db.useCustomColor then
							return E.db.general.bordercolor.r, E.db.general.bordercolor.g, E.db.general.bordercolor.b
						end
						return db.r or 1, db.g or 1, db.b or 1
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.lossOfControl.backdrop
						db.r, db.g, db.b = r, g, b
						ApplyLossOfControlLive()
					end,
					disabled = function()
						return not E.private.WT.skins.lossOfControl.enable
							or not E.private.WT.skins.lossOfControl.backdrop.useCustomColor
					end,
				},
			},
		},
	},
}

options.blizzard = {
	order = 6,
	type = "group",
	name = L["Blizzard"],
	get = function(info)
		return E.private.WT.skins.blizzard[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins.blizzard[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enable = {
			order = 0,
			type = "toggle",
			name = L["Enable"],
		},
		enableAll = {
			order = 1,
			type = "execute",
			name = L["Enable All"],
			func = function()
				for key in pairs(V.skins.blizzard) do
					E.private.WT.skins.blizzard[key] = true
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		disableAll = {
			order = 2,
			type = "execute",
			name = L["Disable All"],
			func = function()
				for key in pairs(V.skins.blizzard) do
					if key ~= "enable" then
						E.private.WT.skins.blizzard[key] = false
					end
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		betterOption = {
			order = 3,
			type = "description",
			name = " ",
			width = "full",
		},
		achievements = {
			order = 10,
			type = "toggle",
			name = L["Achievements"],
		},
		addonManager = {
			order = 10,
			type = "toggle",
			name = L["AddOn Manager"],
		},
		adventureMap = {
			order = 10,
			type = "toggle",
			name = L["Adventure Map"],
		},
		alerts = {
			order = 10,
			type = "toggle",
			name = L["Alert Frames"],
		},
		animaDiversion = {
			order = 10,
			type = "toggle",
			name = L["Anima Diversion"],
		},
		artifact = {
			order = 10,
			type = "toggle",
			name = L["Artifact"],
		},
		auctionHouse = {
			order = 10,
			type = "toggle",
			name = L["Auction House"],
		},
		azerite = {
			order = 10,
			type = "toggle",
			name = L["Azerite"],
		},
		azeriteEssence = {
			order = 10,
			type = "toggle",
			name = L["Azerite Essence"],
		},
		azeriteRespec = {
			order = 10,
			type = "toggle",
			name = L["Azerite Respec"],
		},
		bags = {
			order = 10,
			type = "toggle",
			name = L["Bags"],
		},
		barberShop = {
			order = 10,
			type = "toggle",
			name = L["Barber Shop"],
		},
		battlefieldMap = {
			order = 10,
			type = "toggle",
			name = L["Battlefield Map"],
		},
		binding = {
			order = 10,
			type = "toggle",
			name = L["Binding"],
		},
		blackMarket = {
			order = 10,
			type = "toggle",
			name = L["Black Market"],
		},
		calendar = {
			order = 10,
			type = "toggle",
			name = L["Calendar"],
		},
		catalogShop = {
			order = 10,
			type = "toggle",
			name = L["Shop"],
		},
		challenges = {
			order = 10,
			type = "toggle",
			name = L["Challenges"],
		},
		channels = {
			order = 10,
			type = "toggle",
			name = L["Channels"],
		},
		character = {
			order = 10,
			type = "toggle",
			name = L["Character"],
		},
		chromieTime = {
			order = 10,
			type = "toggle",
			name = L["Chromie Time"],
		},
		collections = {
			order = 10,
			type = "toggle",
			name = L["Collections"],
		},
		clickBinding = {
			order = 10,
			type = "toggle",
			name = L["Click Binding"],
		},
		communities = {
			order = 10,
			type = "toggle",
			name = L["Communities"],
		},
		cooldownViewer = {
			order = 10,
			type = "toggle",
			name = F.GetWindStyleText(L["Cooldown Viewer"]),
		},
		covenantRenown = {
			order = 10,
			type = "toggle",
			name = L["Covenant Renown"],
		},
		covenantPreview = {
			order = 10,
			type = "toggle",
			name = L["Covenant Preview"],
		},
		covenantSanctum = {
			order = 10,
			type = "toggle",
			name = L["Covenant Sanctum"],
		},
		debugTools = {
			order = 10,
			type = "toggle",
			name = L["Debug Tools"],
		},
		delves = {
			order = 10,
			type = "toggle",
			name = L["Delves"],
		},
		dressingRoom = {
			order = 10,
			type = "toggle",
			name = L["Dressing Room"],
		},
		editModeManager = {
			order = 10,
			type = "toggle",
			name = L["Edit Mode Manager"],
		},
		encounterJournal = {
			order = 10,
			type = "toggle",
			name = L["Encounter Journal"],
		},
		eventTrace = {
			order = 10,
			type = "toggle",
			name = L["Event Trace"],
		},
		expansionLandingPage = {
			order = 10,
			type = "toggle",
			name = L["Expansion Landing Page"],
		},
		flightMap = {
			order = 10,
			type = "toggle",
			name = L["Flight Map"],
		},
		friends = {
			order = 10,
			type = "toggle",
			name = L["Friend List"],
		},
		gameMenu = {
			order = 10,
			type = "toggle",
			name = L["Game Menu"],
		},
		garrison = {
			order = 10,
			type = "toggle",
			name = L["Garrison"],
		},
		genericTrait = {
			order = 10,
			type = "toggle",
			name = L["Generic Trait"],
		},
		gossip = {
			order = 10,
			type = "toggle",
			name = L["Gossip Frame"],
		},
		guildBank = {
			order = 10,
			type = "toggle",
			name = L["Guild Bank"],
		},
		help = {
			order = 10,
			type = "toggle",
			name = L["Help Frame"],
		},
		housing = {
			order = 10,
			type = "toggle",
			name = L["Housing"],
		},
		inputMethodEditor = {
			order = 10,
			type = "toggle",
			name = L["Input Method Editor"],
		},
		inspect = {
			order = 10,
			type = "toggle",
			name = L["Inspect"],
		},
		itemInteraction = {
			order = 10,
			type = "toggle",
			name = L["Item Interaction"],
		},
		itemSocketing = {
			order = 10,
			type = "toggle",
			name = L["Item Socketing"],
		},
		itemUpgrade = {
			order = 10,
			type = "toggle",
			name = L["Item Upgrade"],
		},
		lookingForGroup = {
			order = 10,
			type = "toggle",
			name = L["Looking For Group"],
		},
		loot = {
			order = 10,
			type = "toggle",
			name = L["Loot Frames"],
		},
		lossOfControl = {
			order = 10,
			type = "toggle",
			name = L["Loss Of Control"],
		},
		macro = {
			order = 10,
			type = "toggle",
			name = L["Macros"],
		},
		mail = {
			order = 10,
			type = "toggle",
			name = L["Mail Frame"],
		},
		majorFactions = {
			order = 10,
			type = "toggle",
			name = L["Major Factions"],
		},
		merchant = {
			order = 10,
			type = "toggle",
			name = L["Merchant"],
		},
		microButtons = {
			order = 10,
			type = "toggle",
			name = L["Micro Bar"],
		},
		mirrorTimers = {
			order = 10,
			type = "toggle",
			name = L["Mirror Timers"],
		},
		misc = {
			order = 10,
			type = "toggle",
			name = L["Misc Frames"],
		},
		objectiveTracker = {
			order = 10,
			type = "toggle",
			name = L["Objective Tracker"],
		},
		orderHall = {
			order = 10,
			type = "toggle",
			name = L["Orderhall"],
		},
		perksProgram = {
			order = 10,
			type = "toggle",
			name = L["Perks Program"],
		},
		petBattle = {
			order = 10,
			type = "toggle",
			name = L["Pet Battle"],
		},
		playerChoice = {
			order = 10,
			type = "toggle",
			name = L["Player Choice"],
		},
		playerSpells = {
			order = 10,
			type = "toggle",
			name = L["Player Spells"],
		},
		professions = {
			order = 10,
			type = "toggle",
			name = L["Professions"],
		},
		professionBook = {
			order = 10,
			type = "toggle",
			name = L["Professions Book"],
		},
		professionsCustomerOrders = {
			order = 10,
			type = "toggle",
			name = L["Professions Customer Orders"],
		},
		quest = {
			order = 10,
			type = "toggle",
			name = L["Quest Frames"],
		},
		raidInfo = {
			order = 10,
			type = "toggle",
			name = L["Raid Info"],
		},
		remixArtifact = {
			order = 10,
			type = "toggle",
			name = L["Remix Artifact"],
		},
		scenario = {
			order = 10,
			type = "toggle",
			name = L["Scenario"],
		},
		scrappingMachine = {
			order = 10,
			type = "toggle",
			name = L["Scrapping Machine"],
		},
		settingsPanel = {
			order = 10,
			type = "toggle",
			name = L["Setting Panel"],
		},
		socialUI = {
			order = 10,
			type = "toggle",
			name = L["Social"],
			hidden = function()
				return not E.Forever or not _G.SocialUIFrame
			end,
		},
		soulbinds = {
			order = 10,
			type = "toggle",
			name = L["Soulbinds"],
		},
		stable = {
			order = 10,
			type = "toggle",
			name = L["Stable"],
		},
		staticPopup = {
			order = 10,
			type = "toggle",
			name = L["Static Popup"],
		},
		subscriptionInterstitial = {
			order = 10,
			type = "toggle",
			name = L["Subscription Interstitial"],
		},
		swingTimer = {
			order = 10,
			type = "toggle",
			name = _G.SWING_TIMER_LABEL or L["Swing Timer"],
		},
		talkingHead = {
			order = 10,
			type = "toggle",
			name = L["Talking Head"],
		},
		taxi = {
			order = 10,
			type = "toggle",
			name = L["Taxi"],
		},
		ticketStatus = {
			order = 10,
			type = "toggle",
			name = L["Ticket Status"],
		},
		timeManager = {
			order = 10,
			type = "toggle",
			name = L["Stopwatch"],
		},
		tooltips = {
			order = 10,
			type = "toggle",
			name = L["Tooltips"],
		},
		trade = {
			order = 10,
			type = "toggle",
			name = L["Trade"],
		},
		trainer = {
			order = 10,
			type = "toggle",
			name = L["Trainer"],
		},
		transmogrify = {
			order = 10,
			type = "toggle",
			name = L["Transmogrify"],
		},
		tutorial = {
			order = 10,
			type = "toggle",
			name = L["Tutorials"],
		},
		uiWidget = {
			order = 10,
			type = "toggle",
			name = L["UI Widget"],
		},
		warboard = {
			order = 10,
			type = "toggle",
			name = L["Warboard"],
		},
		weeklyRewards = {
			order = 10,
			type = "toggle",
			name = L["Weekly Rewards"],
		},
		worldMap = {
			order = 10,
			type = "toggle",
			name = L["World Map"],
		},
	},
}

local foreverHiddenBlizzardSkins = {
	achievements = true,
	adventureMap = true,
	animaDiversion = true,
	artifact = true,
	azerite = true,
	azeriteEssence = true,
	azeriteRespec = true,
	blackMarket = true,
	challenges = true,
	chromieTime = true,
	covenantPreview = true,
	covenantRenown = true,
	covenantSanctum = true,
	delves = true,
	encounterJournal = true,
	expansionLandingPage = true,
	garrison = true,
	genericTrait = true,
	housing = true,
	itemSocketing = true,
	itemUpgrade = true,
	majorFactions = true,
	orderHall = true,
	perksProgram = true,
	petBattle = true,
	playerChoice = true,
	professionsCustomerOrders = true,
	remixArtifact = true,
	scrappingMachine = true,
	soulbinds = true,
	talkingHead = true,
	weeklyRewards = true,
}

if E.Forever then
	for skinName in pairs(foreverHiddenBlizzardSkins) do
		local skinOption = options.blizzard.args[skinName]
		if skinOption then
			skinOption.hidden = true
		end
	end
elseif options.blizzard.args.swingTimer then
	options.blizzard.args.swingTimer.hidden = true
end

options.damageMeter = {
	order = 5,
	type = "group",
	name = L["Damage Meter"],
	get = function(info)
		return E.private.WT.skins.damageMeter[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins.damageMeter[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enable = {
			order = 1,
			type = "toggle",
			name = L["Enable"],
		},
		modes = {
			order = 2,
			type = "group",
			name = L["General"],
			get = function(info)
				return E.private.WT.skins.damageMeter[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.damageMeter[info[#info]] = value
				S:DamageMeter_RefreshAllSessionWindows()
			end,
			inline = true,
			disabled = function()
				return not E.private.WT.skins.damageMeter.enable
			end,
			args = {
				windowBackdrop = {
					order = 1,
					type = "select",
					name = L["Window Backdrop"],
					values = {
						always = L["Always"],
						mouseover = L["Mouse Over"],
						hide = L["Hide"],
					},
				},
				headerPart = {
					order = 2,
					type = "select",
					name = L["Header"],
					get = function()
						local mode = E.private.WT.skins.damageMeter.headerPart
						return mode == "always" and "always" or "mouseover"
					end,
					set = function(_, value)
						E.private.WT.skins.damageMeter.headerPart = value == "always" and "always" or "mouseover"
						S:DamageMeter_RefreshAllSessionWindows()
					end,
					values = {
						always = L["Always"],
						mouseover = L["Mouse Over"],
					},
				},
				headerBackdrop = {
					order = 3,
					type = "select",
					name = L["Header Backdrop"],
					get = function()
						local mode = E.private.WT.skins.damageMeter.headerBackdrop
						return mode == "hide" and "hide" or "always"
					end,
					set = function(_, value)
						E.private.WT.skins.damageMeter.headerBackdrop = value == "hide" and "hide" or "always"
						S:DamageMeter_RefreshAllSessionWindows()
					end,
					values = {
						always = L["Always"],
						hide = L["Hide"],
					},
				},
				sessionTimer = {
					order = 4,
					type = "toggle",
					name = L["Combat Time"],
				},
				minimizeButton = {
					order = 5,
					type = "toggle",
					name = L["Collapse Button"],
				},
				scrollBar = {
					order = 6,
					type = "select",
					name = L["Scrollbar"],
					values = {
						hide = L["Hide"],
						default = L["Default"],
						mouseover = L["Mouse Over"],
					},
				},
				fadeTime = {
					order = 7,
					type = "range",
					name = L["Fade Time"],
					min = 0,
					max = 1,
					step = 0.01,
				},
			},
		},
		bar = {
			order = 3,
			type = "group",
			name = L["Bar Texture"],
			inline = true,
			get = function(info)
				return E.private.WT.skins.damageMeter.bar[info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.damageMeter.bar[info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			disabled = function()
				return not E.private.WT.skins.damageMeter.enable
			end,
			args = {
				texture = {
					order = 1,
					type = "select",
					name = L["Bar Texture"],
					dialogControl = "LSM30_Statusbar",
					values = LSM:HashTable("statusbar"),
				},
				alpha = {
					order = 2,
					type = "range",
					name = L["Alpha"],
					min = 0,
					max = 1,
					step = 0.01,
					isPercent = true,
				},
				nameText = {
					order = 3,
					type = "group",
					name = L["Name"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.damageMeter.bar.font.name[info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.damageMeter.bar.font.name[info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						size = {
							order = 2,
							type = "range",
							name = L["Size"],
							min = 5,
							max = 32,
							step = 1,
						},
						style = {
							order = 3,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
					},
				},
				valueText = {
					order = 4,
					type = "group",
					name = L["Value"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.damageMeter.bar.font.value[info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.damageMeter.bar.font.value[info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						size = {
							order = 2,
							type = "range",
							name = L["Size"],
							min = 5,
							max = 32,
							step = 1,
						},
						style = {
							order = 3,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["Outline"],
								THICKOUTLINE = L["Thick"],
								SHADOW = L["|cff888888Shadow|r"],
								SHADOWOUTLINE = L["|cff888888Shadow|r Outline"],
								SHADOWTHICKOUTLINE = L["|cff888888Shadow|r Thick"],
								MONOCHROME = L["|cFFAAAAAAMono|r"],
								MONOCHROMEOUTLINE = L["|cFFAAAAAAMono|r Outline"],
								MONOCHROMETHICKOUTLINE = L["|cFFAAAAAAMono|r Thick"],
							},
						},
					},
				},
			},
		},
	},
}

for key, value in pairs(options.blizzard.args) do
	if key ~= "enable" then
		value.disabled = function()
			return not E.private.WT.skins.blizzard.enable
		end
	end
end

options.elvui = {
	order = 6,
	type = "group",
	name = L["ElvUI"],
	get = function(info)
		return E.private.WT.skins.elvui[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins.elvui[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enable = {
			order = 0,
			type = "toggle",
			name = L["Enable"],
		},
		enableAll = {
			order = 1,
			type = "execute",
			name = L["Enable All"],
			func = function()
				for key in pairs(V.skins.elvui) do
					E.private.WT.skins.elvui[key] = true
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		disableAll = {
			order = 2,
			type = "execute",
			name = L["Disable All"],
			func = function()
				for key in pairs(V.skins.elvui) do
					if key ~= "enable" then
						E.private.WT.skins.elvui[key] = false
					end
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		betterOption = {
			order = 3,
			type = "description",
			name = " ",
			width = "full",
		},
		actionBarsBackdrop = {
			order = 10,
			type = "toggle",
			name = L["Actionbars Backdrop"],
		},
		actionBarsButton = {
			order = 10,
			type = "toggle",
			name = L["Actionbars Button"],
		},
		afk = {
			order = 10,
			type = "toggle",
			name = L["AFK Mode"],
		},
		altPowerBar = {
			order = 10,
			type = "toggle",
			name = L["Alt Power"],
		},
		auras = {
			order = 10,
			type = "toggle",
			name = L["Auras"],
		},
		bags = {
			order = 10,
			type = "toggle",
			name = L["Bags"],
		},
		castBars = {
			order = 10,
			type = "toggle",
			name = L["Cast Bar"],
		},
		chatDataPanels = {
			order = 10,
			type = "toggle",
			name = L["Chat Data Panels"],
		},
		chatPanels = {
			order = 10,
			type = "toggle",
			name = L["Chat Panels"],
		},
		chatVoicePanel = {
			order = 10,
			type = "toggle",
			name = L["Chat Voice Panel"],
		},
		classBars = {
			order = 10,
			type = "toggle",
			name = L["Class Bars"],
		},
		chatCopyFrame = {
			order = 10,
			type = "toggle",
			name = L["Chat Copy Frame"],
		},
		dataBars = {
			order = 10,
			type = "toggle",
			name = L["Data Bars"],
		},
		dataPanels = {
			order = 10,
			type = "toggle",
			name = L["Data Panels"],
		},
		lootRoll = {
			order = 10,
			type = "toggle",
			name = L["Loot Roll"],
		},
		miniMap = {
			order = 10,
			type = "toggle",
			name = L["Minimap"],
		},
		nameplates = {
			order = 10,
			type = "toggle",
			name = L["Nameplates"],
		},
		option = {
			order = 10,
			type = "toggle",
			name = L["Options"],
		},
		panels = {
			order = 10,
			type = "toggle",
			name = L["Panels"],
		},
		raidUtility = {
			order = 10,
			type = "toggle",
			name = L["Raid Utility"],
		},
		staticPopup = {
			order = 10,
			type = "toggle",
			name = L["Static Popup"],
		},
		statusReport = {
			order = 10,
			type = "toggle",
			name = L["Status Report"],
		},
		totemTracker = {
			order = 10,
			type = "toggle",
			name = L["Totem Tracker"],
		},
		unitFrames = {
			order = 10,
			type = "toggle",
			name = L["Unit Frames"],
		},
	},
}

for key, value in pairs(options.elvui.args) do
	if key ~= "enable" then
		value.disabled = function()
			return not E.private.WT.skins.elvui.enable
		end
	end
end

-- WIP label
-- "addon" .. " " .. C.StringByTemplate(L["WIP"], "rose-500"),

options.addons = {
	order = 7,
	type = "group",
	name = L["Addons"],
	get = function(info)
		return E.private.WT.skins.addons[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins.addons[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enableAll = {
			order = 1,
			type = "execute",
			name = L["Enable All"],
			func = function()
				for key in pairs(V.skins.addons) do
					E.private.WT.skins.addons[key] = true
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		disableAll = {
			order = 2,
			type = "execute",
			name = L["Disable All"],
			func = function()
				for key in pairs(V.skins.addons) do
					E.private.WT.skins.addons[key] = false
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		descGroup = {
			order = 3,
			type = "group",
			name = " ",
			inline = true,
			args = {
				desc = {
					order = 1,
					type = "description",
					name = C.StringByTemplate(L["Notice"], "rose-500")
						.. " "
						.. L["Skins only work if you installed and loaded the addon."],
					width = "full",
					fontSize = "medium",
				},
			},
		},
		betterOption = {
			order = 9,
			type = "description",
			name = " ",
			width = "full",
		},
		addonProfiler = {
			order = 10,
			type = "toggle",
			name = L["Addon Profiler"],
			addonName = "!!AddonProfiler",
		},
		angleur = {
			order = 10,
			type = "toggle",
			name = L["Angleur"],
			addonName = "Angleur",
		},
		angryKeystones = {
			order = 10,
			type = "toggle",
			name = L["Angry Keystones"],
			addonName = "AngryKeystones",
		},
		appearanceTooltip = {
			order = 10,
			type = "toggle",
			name = L["AppearanceTooltip"],
			addonName = "AppearanceTooltip",
		},
		auctionator = {
			order = 10,
			type = "toggle",
			name = L["Auctionator"],
			addonName = "Auctionator",
			addonskinsKey = "Auctionator",
		},
		bigWigs = {
			order = 10,
			type = "toggle",
			name = L["BigWigs"],
			addonName = "BigWigs",
		},
		bigWigsQueueTimer = {
			order = 10,
			type = "toggle",
			name = L["BigWigs Queue Timer"],
			addonName = "BigWigs",
		},
		btWQuests = {
			order = 10,
			type = "toggle",
			name = L["BtWQuests"],
			addonName = "BtWQuests",
		},
		bugSack = {
			order = 10,
			type = "toggle",
			name = L["BugSack"],
			addonName = "BugSack",
			addonskinsKey = "BugSack",
		},
		collectionator = {
			order = 10,
			type = "toggle",
			name = L["Collectionator"],
			addonName = "Collectionator",
		},
		extraQuestButton = {
			order = 10,
			type = "toggle",
			name = L["ExtraQuestButton"],
			addonName = "ExtraQuestButton",
		},
		handyNotesMapNotes = {
			order = 10,
			type = "toggle",
			name = L["HandyNotes MapNotes"],
			addonName = "HandyNotes_MapNotes",
		},
		immersion = {
			order = 10,
			type = "toggle",
			name = L["Immersion"],
			addonName = "Immersion",
			addonskinsKey = "Immersion",
		},
		manuscriptsJournal = {
			order = 10,
			type = "toggle",
			name = L["Manuscripts Journal"],
			addonName = "ManuscriptsJournal",
		},
		mountRoutePlanner = {
			order = 10,
			type = "toggle",
			name = L["Mount Route Planner"],
			addonName = "MountRoutePlanner",
		},
		meetingStone = {
			order = 10,
			type = "toggle",
			name = L["Meeting Stone"],
			addonName = "MeetingStone",
		},
		multiLanguage = {
			order = 10,
			type = "toggle",
			name = L["Multi Language"],
			addonName = "MultiLanguage",
		},
		murlokExport = {
			order = 10,
			type = "toggle",
			name = L["Murlok Export"],
			addonName = "MurlokExport",
		},
		myslot = {
			order = 10,
			type = "toggle",
			name = L["Myslot"],
			addonName = "Myslot",
		},
		mythicDungeonTools = {
			order = 10,
			type = "toggle",
			name = L["Mythic Dungeon Tools"],
			addonName = "MythicDungeonTools",
		},
		omniCD = {
			order = 10,
			type = "toggle",
			name = L["OmniCD"],
			addonName = "OmniCD",
		},
		omniCDExtraBar = {
			order = 10,
			type = "toggle",
			name = L["OmniCD Extra Bar"],
			desc = L["Add a shadowed background to the group title and adjust its position slightly upward."],
			hidden = function()
				return not E.private.WT.skins.addons.omniCD
			end,
			addonName = "OmniCD",
		},
		omniCDIcon = {
			order = 10,
			type = "toggle",
			name = L["OmniCD Icon"],
			hidden = function()
				return not E.private.WT.skins.addons.omniCD
			end,
			addonName = "OmniCD",
		},
		omniCDStatusBar = {
			order = 10,
			type = "toggle",
			name = L["OmniCD Status Bar"],
			hidden = function()
				return not E.private.WT.skins.addons.omniCD
			end,
			addonName = "OmniCD",
		},
		paragonReputation = {
			order = 10,
			type = "toggle",
			name = L["Paragon Reputation"],
			addonName = "ParagonReputation",
		},
		plumber = {
			order = 10,
			type = "toggle",
			name = L["Plumber"],
			addonName = "Plumber",
		},
		postal = {
			order = 10,
			type = "toggle",
			name = L["Postal"],
			addonName = "Postal",
			addonskinsKey = "Postal",
		},
		premadeGroupsFilter = {
			order = 10,
			type = "toggle",
			name = L["Premade Groups Filter"],
			addonName = "PremadeGroupsFilter",
			addonskinsKey = "PremadeGroupsFilter",
		},
		raiderIO = {
			order = 10,
			type = "toggle",
			name = L["RaiderIO"],
			addonName = "RaiderIO",
			addonskinsKey = "RaiderIO",
		},
		rareScanner = {
			order = 10,
			type = "toggle",
			name = L["RareScanner"],
			addonName = "RareScanner",
		},
		rematch = {
			order = 10,
			type = "toggle",
			name = L["Rematch"],
			addonName = "Rematch",
			addonskinsKey = "Rematch",
		},
		rxpGuides = {
			order = 10,
			type = "toggle",
			name = L["RestedXP Guides"],
			addonName = "RXPGuides",
		},
		silverDragon = {
			order = 10,
			type = "toggle",
			name = L["SilverDragon"],
			addonName = "SilverDragon",
		},
		simpleAddonManager = {
			order = 10,
			type = "toggle",
			name = L["Simple Addon Manager"],
			addonName = "SimpleAddonManager",
		},
		simulationcraft = {
			order = 10,
			type = "toggle",
			name = L["Simulationcraft"],
			addonName = "Simulationcraft",
			addonskinsKey = "Simulationcraft",
		},
		talentLoadoutManager = {
			order = 10,
			type = "toggle",
			name = L["Talent Loadout Manager"],
			addonName = "TalentLoadoutManager",
		},
		talentLoadoutsEx = {
			order = 10,
			type = "toggle",
			name = L["Talent Loadouts Ex"],
			addonName = "TalentLoadoutsEx",
		},
		tomCats = {
			order = 10,
			type = "toggle",
			name = L["TomCat's Tours"],
			addonName = "TomCats",
		},
		tomTom = {
			order = 10,
			type = "toggle",
			name = L["TomTom"],
			addonName = "TomTom",
			addonskinsKey = "TomTom",
		},
		warpDeplete = {
			order = 10,
			type = "toggle",
			name = L["WarpDeplete"],
			addonName = "WarpDeplete",
		},
		whisperPop = {
			order = 10,
			type = "toggle",
			name = L["WhisperPop"],
			addonName = "WhisperPop",
			addonskinsKey = "WhisperPop",
		},
		worldQuestTab = {
			order = 10,
			type = "toggle",
			name = L["World Quest Tab"],
			addonName = "WorldQuestTab",
		},
	},
}

local function GenerateAddOnSkinsGetFunction(name)
	if type(name) == "string" then
		return function(info)
			return C_AddOns_DoesAddOnExist(name) and E.private.WT.skins.addons[info[#info]]
		end
	elseif type(name) == "table" then
		return function(info)
			local isValid = false
			for _, addon in pairs(name) do
				isValid = isValid or C_AddOns_DoesAddOnExist(addon)
			end
			return isValid and E.private.WT.skins.addons[info[#info]]
		end
	end
end

local function GenerateAddOnSkinsSetFunction(addonskinsKey)
	if addonskinsKey then
		return function(info, value)
			E.private.WT.skins.addons[info[#info]] = value
			if value then
				S:DisableAddOnSkin(addonskinsKey)
			end
			E:StaticPopup_Show("PRIVATE_RL")
		end
	else
		return function(info, value)
			E.private.WT.skins.addons[info[#info]] = value
			E:StaticPopup_Show("PRIVATE_RL")
		end
	end
end

local function GenerateAddOnSkinsDisabledFunction(name)
	if type(name) == "string" then
		return function(info)
			return not C_AddOns_DoesAddOnExist(name) or not E.private.WT.skins.enable
		end
	elseif type(name) == "table" then
		return function(info)
			local isValid = false
			for _, addon in pairs(name) do
				isValid = isValid or C_AddOns_DoesAddOnExist(addon)
			end
			return not isValid or not E.private.WT.skins.enable
		end
	end
end

for _, option in pairs(options.addons.args) do
	if option.addonName then
		option.get = GenerateAddOnSkinsGetFunction(option.addonName)
		option.set = GenerateAddOnSkinsSetFunction(option.addonskinsKey)
		option.disabled = GenerateAddOnSkinsDisabledFunction(option.addonName)

		option.addonName = nil
		option.addonskinsKey = nil
		option.width = option.width or 1.5
		option.hidden = option.hidden or false
	end
end

options.widgets = {
	order = 8,
	type = "group",
	name = L["Widgets"],
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enableAll = {
			order = 1,
			type = "execute",
			name = L["Enable All"],
			func = function()
				for key in pairs(V.skins.widgets) do
					E.private.WT.skins.widgets[key].enable = true
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		disableAll = {
			order = 2,
			type = "execute",
			name = L["Disable All"],
			func = function()
				for key in pairs(V.skins.widgets) do
					E.private.WT.skins.widgets[key].enable = false
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		descGroup = {
			order = 3,
			type = "group",
			name = " ",
			inline = true,
			args = {
				desc = {
					order = 1,
					type = "description",
					name = L["These skins will affect all widgets handled by ElvUI Skins."],
					width = "full",
					fontSize = "medium",
				},
			},
		},
		button = {
			order = 10,
			type = "group",
			name = L["Button"],
			desc = function(info)
				return F.GetWidgetTipsString(info[#info])
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					width = "full",
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				tip = {
					order = 2,
					type = "description",
					name = "",
					image = function()
						return W.Media.Textures.widgetsTips, 512, 170
					end,
					imageCoords = function(info)
						return F.GetWidgetTips(info[#info - 1])
					end,
				},
				backdrop = {
					order = 3,
					type = "group",
					name = L["Additional Backdrop"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						texture = {
							order = 2,
							type = "select",
							name = L["Texture"],
							dialogControl = "LSM30_Statusbar",
							values = LSM:HashTable("statusbar"),
						},
						removeBorderEffect = {
							order = 3,
							type = "toggle",
							name = L["Remove Border Effect"],
							width = 1.5,
						},
						classColor = {
							order = 4,
							type = "toggle",
							name = L["Class Color"],
						},
						color = {
							order = 5,
							type = "color",
							name = L["Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].classColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
					},
				},
				selected = {
					order = 4,
					type = "group",
					name = L["Selected Backdrop & Border"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						backdropClassColor = {
							order = 2,
							type = "toggle",
							name = L["Backdrop Class Color"],
							width = 1.5,
						},
						backdropColor = {
							order = 3,
							type = "color",
							name = L["Backdrop Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].backdropClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						backdropAlpha = {
							order = 4,
							type = "range",
							name = L["Backdrop Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
						borderClassColor = {
							order = 5,
							type = "toggle",
							name = L["Border Class Color"],
							width = 1.5,
						},
						borderColor = {
							order = 6,
							type = "color",
							name = L["Border Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].borderClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b, a)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						borderAlpha = {
							order = 7,
							type = "range",
							name = L["Border Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
					},
				},
				text = {
					order = 5,
					type = "group",
					name = L["Text"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						font = {
							order = 6,
							type = "group",
							inline = true,
							name = L["Font Setting"],
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 3]].enable
									or not E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].enable
							end,
							get = function(info)
								return E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]]
							end,
							set = function(info, value)
								E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]] = value
								E:StaticPopup_Show("PRIVATE_RL")
							end,
							args = {
								name = {
									order = 1,
									type = "select",
									dialogControl = "LSM30_Font",
									name = L["Font"],
									values = LSM:HashTable("font"),
								},
								style = {
									order = 2,
									type = "select",
									name = L["Outline"],
									values = {
										NONE = L["None"],
										OUTLINE = L["OUTLINE"],
										THICKOUTLINE = L["THICKOUTLINE"],
										SHADOW = L["SHADOW"],
										SHADOWOUTLINE = L["SHADOWOUTLINE"],
										SHADOWTHICKOUTLINE = L["SHADOWTHICKOUTLINE"],
										MONOCHROME = L["MONOCHROME"],
										MONOCHROMEOUTLINE = L["MONOCROMEOUTLINE"],
										MONOCHROMETHICKOUTLINE = L["MONOCHROMETHICKOUTLINE"],
									},
								},
							},
						},
					},
				},
			},
		},
		treeGroupButton = {
			order = 11,
			type = "group",
			name = L["Tree Group Button"],
			desc = function(info)
				return F.GetWidgetTipsString(info[#info])
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					width = "full",
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				tip = {
					order = 2,
					type = "description",
					name = "",
					image = function()
						return W.Media.Textures.widgetsTips, 512, 170
					end,
					imageCoords = function(info)
						return F.GetWidgetTips(info[#info - 1])
					end,
				},
				backdrop = {
					order = 3,
					type = "group",
					name = L["Additional Backdrop"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						texture = {
							order = 2,
							type = "select",
							name = L["Texture"],
							dialogControl = "LSM30_Statusbar",
							values = LSM:HashTable("statusbar"),
						},
						classColor = {
							order = 3,
							type = "toggle",
							name = L["Class Color"],
						},
						color = {
							order = 4,
							type = "color",
							name = L["Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].classColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
					},
				},
				selected = {
					order = 4,
					type = "group",
					name = L["Selected Backdrop & Border"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						texture = {
							order = 2,
							type = "select",
							name = L["Texture"],
							dialogControl = "LSM30_Statusbar",
							values = LSM:HashTable("statusbar"),
						},
						backdropClassColor = {
							order = 3,
							type = "toggle",
							name = L["Backdrop Class Color"],
							width = 1.5,
						},
						backdropColor = {
							order = 4,
							type = "color",
							name = L["Backdrop Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].backdropClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						backdropAlpha = {
							order = 5,
							type = "range",
							name = L["Backdrop Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
						borderClassColor = {
							order = 6,
							type = "toggle",
							name = L["Border Class Color"],
							width = 1.5,
						},
						borderColor = {
							order = 7,
							type = "color",
							name = L["Border Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].borderClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						borderAlpha = {
							order = 8,
							type = "range",
							name = L["Border Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
					},
				},
				text = {
					order = 5,
					type = "group",
					name = L["Text"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						normalClassColor = {
							order = 2,
							type = "toggle",
							name = L["Normal Class Color"],
							width = 1.5,
						},
						normalColor = {
							order = 3,
							type = "color",
							name = L["Normal Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].normalClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						selectedClassColor = {
							order = 4,
							type = "toggle",
							name = L["Selected Class Color"],
							width = 1.5,
						},
						selectedColor = {
							order = 5,
							type = "color",
							name = L["Selected Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].selectedClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						font = {
							order = 6,
							type = "group",
							inline = true,
							name = L["Font Setting"],
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 3]].enable
									or not E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].enable
							end,
							get = function(info)
								return E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]]
							end,
							set = function(info, value)
								E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]] = value
								E:StaticPopup_Show("PRIVATE_RL")
							end,
							args = {
								name = {
									order = 1,
									type = "select",
									dialogControl = "LSM30_Font",
									name = L["Font"],
									values = LSM:HashTable("font"),
								},
								style = {
									order = 2,
									type = "select",
									name = L["Outline"],
									values = {
										NONE = L["None"],
										OUTLINE = L["OUTLINE"],
										THICKOUTLINE = L["THICKOUTLINE"],
										SHADOW = L["SHADOW"],
										SHADOWOUTLINE = L["SHADOWOUTLINE"],
										SHADOWTHICKOUTLINE = L["SHADOWTHICKOUTLINE"],
										MONOCHROME = L["MONOCHROME"],
										MONOCHROMEOUTLINE = L["MONOCROMEOUTLINE"],
										MONOCHROMETHICKOUTLINE = L["MONOCHROMETHICKOUTLINE"],
									},
								},
							},
						},
					},
				},
			},
		},
		tab = {
			order = 12,
			type = "group",
			name = L["Tab"],
			desc = function(info)
				return F.GetWidgetTipsString(info[#info])
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					width = "full",
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
				},
				tip = {
					order = 2,
					type = "description",
					name = "",
					image = function()
						return W.Media.Textures.widgetsTips, 512, 170
					end,
					imageCoords = function(info)
						return F.GetWidgetTips(info[#info - 1])
					end,
				},
				backdrop = {
					order = 3,
					type = "group",
					name = L["Additional Backdrop"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						texture = {
							order = 2,
							type = "select",
							name = L["Texture"],
							dialogControl = "LSM30_Statusbar",
							values = LSM:HashTable("statusbar"),
						},
						classColor = {
							order = 3,
							type = "toggle",
							name = L["Class Color"],
						},
						color = {
							order = 4,
							type = "color",
							name = L["Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].classColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
					},
				},
				selected = {
					order = 4,
					type = "group",
					name = L["Selected Backdrop & Border"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						texture = {
							order = 2,
							type = "select",
							name = L["Texture"],
							dialogControl = "LSM30_Statusbar",
							values = LSM:HashTable("statusbar"),
						},
						backdropClassColor = {
							order = 3,
							type = "toggle",
							name = L["Backdrop Class Color"],
							width = 1.5,
						},
						backdropColor = {
							order = 4,
							type = "color",
							name = L["Backdrop Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].backdropClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						backdropAlpha = {
							order = 5,
							type = "range",
							name = L["Backdrop Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
						borderClassColor = {
							order = 6,
							type = "toggle",
							name = L["Border Class Color"],
							width = 1.5,
						},
						borderColor = {
							order = 7,
							type = "color",
							name = L["Border Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].borderClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b, a)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						borderAlpha = {
							order = 8,
							type = "range",
							name = L["Border Alpha"],
							min = 0,
							max = 1,
							step = 0.01,
						},
					},
				},
				text = {
					order = 5,
					type = "group",
					name = L["Text"],
					inline = true,
					get = function(info)
						return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 2]].enable
							or not E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].enable
					end,
					args = {
						enable = {
							order = 1,
							type = "toggle",
							name = L["Enable"],
							width = "full",
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 2]].enable
							end,
						},
						normalClassColor = {
							order = 2,
							type = "toggle",
							name = L["Normal Class Color"],
							width = 1.5,
						},
						normalColor = {
							order = 3,
							type = "color",
							name = L["Normal Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].normalClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						selectedClassColor = {
							order = 4,
							type = "toggle",
							name = L["Selected Class Color"],
							width = 1.5,
						},
						selectedColor = {
							order = 5,
							type = "color",
							name = L["Selected Color"],
							hasAlpha = false,
							hidden = function(info)
								return E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]].selectedClassColor
							end,
							get = function(info)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								local default = V.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								return db.r, db.g, db.b, nil, default.r, default.g, default.b, nil
							end,
							set = function(info, r, g, b)
								local db = E.private.WT.skins.widgets[info[#info - 2]][info[#info - 1]][info[#info]]
								db.r, db.g, db.b = r, g, b
							end,
						},
						font = {
							order = 6,
							type = "group",
							inline = true,
							name = L["Font Setting"],
							disabled = function(info)
								return not E.private.WT.skins.widgets[info[#info - 3]].enable
									or not E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].enable
							end,
							get = function(info)
								return E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]]
							end,
							set = function(info, value)
								E.private.WT.skins.widgets[info[#info - 3]][info[#info - 2]].font[info[#info]] = value
								E:StaticPopup_Show("PRIVATE_RL")
							end,
							args = {
								name = {
									order = 1,
									type = "select",
									dialogControl = "LSM30_Font",
									name = L["Font"],
									values = LSM:HashTable("font"),
								},
								style = {
									order = 2,
									type = "select",
									name = L["Outline"],
									values = {
										NONE = L["None"],
										OUTLINE = L["OUTLINE"],
										THICKOUTLINE = L["THICKOUTLINE"],
										SHADOW = L["SHADOW"],
										SHADOWOUTLINE = L["SHADOWOUTLINE"],
										SHADOWTHICKOUTLINE = L["SHADOWTHICKOUTLINE"],
										MONOCHROME = L["MONOCHROME"],
										MONOCHROMEOUTLINE = L["MONOCROMEOUTLINE"],
										MONOCHROMETHICKOUTLINE = L["MONOCHROMETHICKOUTLINE"],
									},
								},
							},
						},
					},
				},
			},
		},
		checkBox = {
			order = 13,
			type = "group",
			name = L["Check Box"],
			desc = function(info)
				return F.GetWidgetTipsString(info[#info])
			end,
			get = function(info)
				return E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.widgets[info[#info - 1]][info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					width = "full",
				},
				desc = {
					order = 2,
					type = "description",
					name = C.StringByTemplate(
						L["To enable this feature, you need to enable the check box skin in ElvUI Skins first."],
						"rose-500"
					),
					hidden = function(info)
						return E.private.skins.checkBoxSkin
					end,
				},
				tip = {
					order = 3,
					type = "description",
					name = "",
					image = function()
						return W.Media.Textures.widgetsTips, 512, 170
					end,
					imageCoords = function(info)
						return F.GetWidgetTips(info[#info - 1])
					end,
				},
				texture = {
					order = 4,
					type = "select",
					name = L["Texture"],
					dialogControl = "LSM30_Statusbar",
					values = LSM:HashTable("statusbar"),
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
				},
				classColor = {
					order = 5,
					type = "toggle",
					name = L["Class Color"],
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
				},
				color = {
					order = 6,
					type = "color",
					name = L["Color"],
					hasAlpha = true,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
					hidden = function(info)
						return E.private.WT.skins.widgets[info[#info - 1]].classColor
					end,
					get = function(info)
						local db = E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
						local default = V.skins.widgets[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
			},
		},
		slider = {
			order = 14,
			type = "group",
			name = L["Slider"],
			desc = function(info)
				return F.GetWidgetTipsString(info[#info])
			end,
			get = function(info)
				return E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.widgets[info[#info - 1]][info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			args = {
				enable = {
					order = 1,
					type = "toggle",
					name = L["Enable"],
					width = "full",
				},
				tip = {
					order = 2,
					type = "description",
					name = "",
					image = function()
						return W.Media.Textures.widgetsTips, 512, 170
					end,
					imageCoords = function(info)
						return F.GetWidgetTips(info[#info - 1])
					end,
				},
				texture = {
					order = 3,
					type = "select",
					name = L["Texture"],
					dialogControl = "LSM30_Statusbar",
					values = LSM:HashTable("statusbar"),
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
				},
				classColor = {
					order = 4,
					type = "toggle",
					name = L["Class Color"],
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
				},
				color = {
					order = 5,
					type = "color",
					name = L["Color"],
					hasAlpha = true,
					disabled = function(info)
						return not E.private.WT.skins.widgets[info[#info - 1]].enable
					end,
					hidden = function(info)
						return E.private.WT.skins.widgets[info[#info - 1]].classColor
					end,
					get = function(info)
						local db = E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
						local default = V.skins.widgets[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b, a)
						local db = E.private.WT.skins.widgets[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, a
					end,
				},
			},
		},
	},
}

for _, widget in pairs({ "button", "treeGroupButton", "tab" }) do
	options.widgets.args[widget].args.backdrop.args.animation = {
		order = 10,
		type = "group",
		name = L["Animation Effect"],
		disabled = function()
			return not E.private.WT.skins.enable
				or not E.private.WT.skins.widgets[widget].enable
				or not E.private.WT.skins.widgets[widget].backdrop.enable
		end,
		get = function(info)
			return E.private.WT.skins.widgets[widget].backdrop.animation[info[#info]]
		end,
		set = function(info, value)
			E.private.WT.skins.widgets[widget].backdrop.animation[info[#info]] = value
		end,
		args = {
			type = {
				order = 1,
				type = "select",
				name = L["Type"],
				desc = L["The type of animation activated when a button is hovered."],
				values = {
					fade = L["Fade"],
				},
			},
			duration = {
				order = 2,
				type = "range",
				name = L["Duration"],
				desc = L["The duration of the animation in seconds."],
				min = 0,
				max = 3,
				step = 0.01,
			},
			alpha = {
				order = 3,
				type = "range",
				name = L["Alpha"],
				desc = L["The maximum alpha of the animation."],
				min = 0,
				max = 1,
				step = 0.01,
			},
			fadeEase = {
				order = 4,
				type = "select",
				name = L["Ease"],
				width = 1.3,
				desc = L["The easing function used for fading the backdrop."]
					.. "\n"
					.. L["You can preview the ease type in https://easings.net/"],
				values = W.AnimationEaseTable,
			},
			fadeEaseInvert = {
				order = 5,
				type = "toggle",
				name = L["Invert Ease"],
				desc = L["When enabled, this option inverts the easing function."]
					.. " "
					.. L["(e.g., 'in-quadratic' becomes 'out-quadratic' and vice versa)"]
					.. "\n"
					.. L["Generally, enabling this option makes the value increase faster in the first half of the animation."],
			},
		},
	}
end

options.libraries = {
	order = 9,
	type = "group",
	name = L["Libraries"],
	get = function(info)
		return E.private.WT.skins.libraries[info[#info]]
	end,
	set = function(info, value)
		E.private.WT.skins.libraries[info[#info]] = value
		E:StaticPopup_Show("PRIVATE_RL")
	end,
	disabled = function()
		return not E.private.WT.skins.enable
	end,
	args = {
		enableAll = {
			order = 1,
			type = "execute",
			name = L["Enable All"],
			func = function()
				for key in pairs(V.skins.libraries) do
					E.private.WT.skins.libraries[key] = true
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		disableAll = {
			order = 2,
			type = "execute",
			name = L["Disable All"],
			func = function()
				for key in pairs(V.skins.libraries) do
					E.private.WT.skins.libraries[key] = false
				end
				E:StaticPopup_Show("PRIVATE_RL")
			end,
		},
		betterOption = {
			order = 9,
			type = "description",
			name = " ",
			width = "full",
		},
		ace3 = {
			order = 10,
			type = "toggle",
			name = L["Ace3"],
		},
		ace3Dropdown = {
			order = 10,
			type = "toggle",
			name = L["Ace3 Dropdown"],
			disabled = function()
				return not E.private.WT.skins.libraries.ace3
			end,
		},
		elioteDropDownMenu = {
			order = 10,
			type = "toggle",
			name = L["ElioteDropDownMenu"],
		},
		libQTip = {
			order = 10,
			type = "toggle",
			name = L["LibQTip"],
		},
		secureTabs = {
			order = 10,
			type = "toggle",
			name = L["SecureTabs"],
		},
	},
}

options.bigWigsSkin = {
	order = 10,
	type = "group",
	name = L["BigWigs Skin"],
	disabled = function()
		return not E.private.WT.skins.enable or not C_AddOns_DoesAddOnExist("BigWigs")
	end,
	args = {
		alert = {
			order = 1,
			type = "description",
			name = function()
				if not C_AddOns_DoesAddOnExist("BigWigs") then
					return C.StringByTemplate(format(L["%s is not loaded."], L["BigWigs"]), "rose-500")
				end

				local warning = C.StringByTemplate(
					format(
						"%s\n%s\n\n",
						format(L["The options below are only for BigWigs %s bar style."], W.Title),
						format(L["You need to manually set the bar style to %s in BigWigs first."], W.Title)
					),
					"yellow-400"
				)

				local tips = format(
					"%s\n%s\n%s\n\n",
					L["How to change BigWigs bar style:"],
					L["Open BigWigs Options UI with /bw > Bars > Style."],
					C.StringByTemplate(L["Don't forget to set you favorite bar texture in BigWigs option!"], "rose-500")
				)

				return warning .. tips
			end,
			fontSize = "medium",
		},
		bigWigsQueueTimer = {
			order = 2,
			get = function(info)
				return E.private.WT.skins.addons.bigWigsQueueTimer
			end,
			set = function(info, value)
				E.private.WT.skins.addons.bigWigsQueueTimer = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			type = "toggle",
			name = L["BigWigs Queue Timer"],
			disabled = false,
			width = 1,
		},
		bigWigs = {
			order = 3,
			get = function(info)
				return E.private.WT.skins.addons.bigWigs
			end,
			set = function(info, value)
				E.private.WT.skins.addons.bigWigs = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			type = "toggle",
			name = L["BigWigs Bars"],
			disabled = false,
			width = 1,
		},
		normalBar = {
			order = 4,
			type = "group",
			inline = true,
			name = L["Normal Bar"],
			get = function(info)
				return E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]] = value
			end,
			disabled = function()
				return not E.private.WT.skins.addons.bigWigs
			end,
			args = {
				smooth = {
					order = 1,
					type = "toggle",
					name = L["Smooth"],
					desc = L["Smooth the bar animation with ElvUI."],
				},
				spark = {
					order = 2,
					type = "toggle",
					name = L["Spark"],
					desc = L["Show spark on the bar."],
				},
				colorOverride = {
					order = 3,
					type = "toggle",
					name = L["Color Override"],
					desc = L["Override the bar color."],
				},
				colorLeft = {
					order = 4,
					type = "color",
					name = L["Left Color"],
					desc = L["Gradient color of the left part of the bar."],
					hasAlpha = false,
					disabled = function(info)
						return not E.private.WT.skins.addons.bigWigs
							or not E.private.WT.skins.bigWigsSkin[info[#info - 1]].colorOverride
					end,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
				colorRight = {
					order = 5,
					type = "color",
					name = L["Right Color"],
					desc = L["Gradient color of the right part of the bar."],
					hasAlpha = false,
					disabled = function(info)
						return not E.private.WT.skins.addons.bigWigs
							or not E.private.WT.skins.bigWigsSkin[info[#info - 1]].colorOverride
					end,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
			},
		},
		emphasizedBar = {
			order = 5,
			type = "group",
			inline = true,
			name = L["Emphasized Bar"],
			get = function(info)
				return E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]] = value
			end,
			disabled = function()
				return not E.private.WT.skins.addons.bigWigs
			end,
			args = {
				smooth = {
					order = 1,
					type = "toggle",
					name = L["Smooth"],
					desc = L["Smooth the bar animation with ElvUI."],
				},
				spark = {
					order = 2,
					type = "toggle",
					name = L["Spark"],
					desc = L["Show spark on the bar."],
				},
				colorOverride = {
					order = 3,
					type = "toggle",
					name = L["Color Override"],
					desc = L["Override the bar color."],
				},
				colorLeft = {
					order = 4,
					type = "color",
					name = L["Left Color"],
					desc = L["Gradient color of the left part of the bar."],
					hasAlpha = false,
					disabled = function(info)
						return not E.private.WT.skins.addons.bigWigs
							or not E.private.WT.skins.bigWigsSkin[info[#info - 1]].colorOverride
					end,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
				colorRight = {
					order = 5,
					type = "color",
					name = L["Right Color"],
					desc = L["Gradient color of the right part of the bar."],
					hasAlpha = false,
					disabled = function(info)
						return not E.private.WT.skins.addons.bigWigs
							or not E.private.WT.skins.bigWigsSkin[info[#info - 1]].colorOverride
					end,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
			},
		},
		queueTimer = {
			order = 6,
			type = "group",
			inline = true,
			name = L["Queue Timer"],
			get = function(info)
				return E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
			end,
			set = function(info, value)
				E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]] = value
				E:StaticPopup_Show("PRIVATE_RL")
			end,
			disabled = function()
				return not E.private.WT.skins.addons.bigWigsQueueTimer
			end,
			args = {
				smooth = {
					order = 1,
					type = "toggle",
					name = L["Smooth"],
					desc = L["Smooth the bar animation with ElvUI."],
				},
				spark = {
					order = 2,
					type = "toggle",
					name = L["Spark"],
					desc = L["Show spark on the bar."],
				},
				colorLeft = {
					order = 3,
					type = "color",
					name = L["Left Color"],
					desc = L["Gradient color of the left part of the bar."],
					hasAlpha = false,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
				colorRight = {
					order = 4,
					type = "color",
					name = L["Right Color"],
					desc = L["Gradient color of the right part of the bar."],
					hasAlpha = false,
					get = function(info)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						local default = V.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						return db.r, db.g, db.b, db.a, default.r, default.g, default.b, default.a
					end,
					set = function(info, r, g, b)
						local db = E.private.WT.skins.bigWigsSkin[info[#info - 1]][info[#info]]
						db.r, db.g, db.b, db.a = r, g, b, 1
					end,
				},
				countDown = {
					order = 5,
					type = "group",
					inline = true,
					name = L["Count Down"],
					get = function(info)
						return E.private.WT.skins.bigWigsSkin[info[#info - 2]][info[#info - 1]][info[#info]]
					end,
					set = function(info, value)
						E.private.WT.skins.bigWigsSkin[info[#info - 2]][info[#info - 1]][info[#info]] = value
						E:StaticPopup_Show("PRIVATE_RL")
					end,
					args = {
						name = {
							order = 1,
							type = "select",
							dialogControl = "LSM30_Font",
							name = L["Font"],
							values = LSM:HashTable("font"),
						},
						style = {
							order = 2,
							type = "select",
							name = L["Outline"],
							values = {
								NONE = L["None"],
								OUTLINE = L["OUTLINE"],
								THICKOUTLINE = L["THICKOUTLINE"],
								SHADOW = L["SHADOW"],
								SHADOWOUTLINE = L["SHADOWOUTLINE"],
								SHADOWTHICKOUTLINE = L["SHADOWTHICKOUTLINE"],
								MONOCHROME = L["MONOCHROME"],
								MONOCHROMEOUTLINE = L["MONOCROMEOUTLINE"],
								MONOCHROMETHICKOUTLINE = L["MONOCHROMETHICKOUTLINE"],
							},
						},
						size = {
							order = 3,
							name = L["Size"],
							type = "range",
							min = 5,
							max = 60,
							step = 1,
						},
						offsetX = {
							order = 4,
							name = L["X-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
						offsetY = {
							order = 5,
							name = L["Y-Offset"],
							type = "range",
							min = -100,
							max = 100,
							step = 1,
						},
					},
				},
			},
		},
	},
}
