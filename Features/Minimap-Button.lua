local _, ns = ...

local L = ns.L

local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LibStub("LibDBIcon-1.0")

--------------------------------------------------------------------------------
-- Show or Hide
--------------------------------------------------------------------------------

-- The one show/hide path. Refresh re-points LibDBIcon at the table it's handed, so the button follows a profile switch.
function ns:ApplyMinimapButton()
	if not (ns.db and LDBIcon and LDBIcon:IsRegistered(ns.LOCALE_NAME)) then
		return
	end
	LDBIcon:Refresh(ns.LOCALE_NAME, ns.db.profile.minimap)
end

--------------------------------------------------------------------------------
-- LDB Data Object
--------------------------------------------------------------------------------

-- OnLeave is empty on purpose: the menu closes itself once the cursor leaves. Left-Click holds it open.
local ldbObject
if LDB then
	ldbObject = LDB:NewDataObject(ns.LOCALE_NAME, {
		type = "launcher",
		label = L["ADDON_TITLE"],
		icon = 132805,
		OnClick = function(self, button)
			ns.Menu:HandleClick(self, button)
		end,
		OnEnter = function(self)
			ns.Menu:Show(self, "hover")
		end,
		OnLeave = function() end,
	})
end

--------------------------------------------------------------------------------
-- Initialization
--------------------------------------------------------------------------------

function ns.InitMinimap()
	if not (LDB and LDBIcon and ldbObject) then
		return
	end
	LDBIcon:Register(ns.LOCALE_NAME, ldbObject, ns.db.profile.minimap)
	-- Fitted by hand: SetButtonIcon's reset errors when another add-on replaced the icon.
	local button = LDBIcon:GetMinimapButton(ns.LOCALE_NAME)
	if (ns.FLAVOR == "Camelot" or ns.FLAVOR == "Mainline") and button and button.icon then
		button.icon:SetSize(20, 20)
		button.icon:ClearAllPoints()
		button.icon:SetPoint("CENTER", 1, -0.35)
		local mask = button:CreateMaskTexture()
		mask:SetTexture(130924, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE") -- Interface\CharacterFrame\TempPortraitAlphaMask
		mask:SetAllPoints(button.icon)
		button.icon:AddMaskTexture(mask)
	end
end
