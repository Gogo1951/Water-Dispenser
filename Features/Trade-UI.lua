local _, ns = ...

local L = ns.L
local GetColor = ns.GetColor

--------------------------------------------------------------------------------
-- Trade UI Frame
--------------------------------------------------------------------------------

-- The panel's buttons and the conjure buttons under them share this size.
local BUTTON_WIDTH = 176
local BUTTON_HEIGHT = 24
local BUTTON_GAP = 8 -- Between the buttons of one group
local GROUP_GAP = 16 -- Between groups, and above the status line
local SEPARATOR_SPACE = 8 -- The separator's row, as the mini-map menu draws it
local SEPARATOR_ALPHA = 0.35 -- As the mini-map menu's separator
-- The maintainer asked for room under the title (README-Notes): the buttons start this much lower than the kit's body.
local TITLE_GAP_EXTRA = BUTTON_GAP
ns.TRADE_BUTTON_WIDTH = BUTTON_WIDTH
ns.TRADE_BUTTON_HEIGHT = BUTTON_HEIGHT
ns.TRADE_BUTTON_GAP = BUTTON_GAP
ns.TRADE_GROUP_GAP = GROUP_GAP

local function MakeButton(parent, anchorTo, anchorPos, x, y)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetPoint("TOPLEFT", anchorTo, anchorPos or "BOTTOMLEFT", x or 0, y or 0)
	button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
	return button
end

--[[
	A window on the menu plate beside the trade window (Style Guide → WINDOWS),
	titled "Water Dispenser", holding Clear and Fill, then the status
	line. It stays parented to UIParent and only anchors to the trade frame
	(matching its strata so it sits clickable beside it). The buttons are
	insecure, so the panel can be shown, hidden and resized freely with no combat
	restrictions. Its height follows what it holds: the conjure buttons, drawn
	in their own secure holder, sit inside it between Fill and the status line.
]]
local function CreateTradeUI()
	local Kit = ns.MenuKit
	local frame = CreateFrame("Frame", nil, UIParent)
	frame:SetWidth(Kit.WindowWidth(BUTTON_WIDTH))
	frame:EnableMouse(false)
	frame:Hide()
	Kit.AddPlate(frame)

	-- Closing hides the panel and its conjure buttons until the next trade opens; the trade stays open.
	local title = Kit.AddWindowHeader(frame, L["TAB_DISPENSE"], function()
		frame:Detach()
		ns.RefreshConjureButtons()
	end)
	-- The maintainer's exception (README-Notes): the title is the add-on's name alone, as the full one ran under the close button.
	title:SetText(Kit.Color("INFO", L["ADDON_TITLE"]))

	local bodyTop = Kit.WINDOW_BODY_TOP + TITLE_GAP_EXTRA
	local clearButton = MakeButton(frame, frame, "TOPLEFT", Kit.WINDOW_EDGE, -bodyTop)
	clearButton:SetText(L["BUTTON_CLEAR"])
	clearButton:SetScript("OnClick", function()
		ns.ClearTrade()
	end)

	local fillButton = MakeButton(frame, clearButton, "BOTTOMLEFT", 0, -BUTTON_GAP)
	fillButton:SetText(L["BUTTON_FILL"])
	fillButton:SetScript("OnClick", function()
		ns.FillTrade(true)
	end)

	-- What the window holds, or why the fill held back. Never printed to chat.
	local status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	status:SetWidth(BUTTON_WIDTH)
	status:SetJustifyH("LEFT")
	status:SetWordWrap(true)
	frame.status = status
	frame.fillButton = fillButton
	frame.clearButton = clearButton

	-- Which amounts column the fill read and for which class, on the status's next line.
	local amounts = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	amounts:SetWidth(BUTTON_WIDTH)
	amounts:SetJustifyH("LEFT")
	amounts:SetWordWrap(true)
	amounts:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, 0)
	frame.amounts = amounts

	--[[
		The foot, as the mini-map menu ends: a spacer, a thin separator, then the
		Options line, which opens the options panel on a click. The maintainer
		asked for the menu's footer here (README-Notes).
	]]
	local separator = frame:CreateTexture(nil, "ARTWORK")
	separator:SetHeight(1)
	local hex = ns.PALETTE and ns.PALETTE.SEPARATOR or "FFFFFF"
	separator:SetColorTexture(
		tonumber(hex:sub(1, 2), 16) / 255,
		tonumber(hex:sub(3, 4), 16) / 255,
		tonumber(hex:sub(5, 6), 16) / 255,
		SEPARATOR_ALPHA
	)

	local optionsLine = Kit.AddWindowRow(frame)
	optionsLine.left:SetText(Kit.Color("INFO", L["MENU_OPTIONS"]))
	optionsLine:EnableMouse(true)
	optionsLine.highlight:Show()
	optionsLine:SetScript("OnClick", function()
		if ns.OpenOptionsPanel then
			ns:OpenOptionsPanel()
		end
	end)

	local statusAnchor

	--[[
		From the body's top through Fill, then the conjure buttons when they show,
		then the status text and the amounts line under it, then the foot.
	]]
	local function Relayout()
		local y = bodyTop + 2 * BUTTON_HEIGHT + BUTTON_GAP
		if statusAnchor then
			y = y + GROUP_GAP + statusAnchor:GetHeight()
		end
		local text = status:GetText()
		if text and text ~= "" then
			y = y + GROUP_GAP + status:GetStringHeight()
			local amountsText = amounts:GetText()
			if amountsText and amountsText ~= "" then
				y = y + amounts:GetStringHeight()
			end
		end
		y = y + GROUP_GAP + SEPARATOR_SPACE / 2
		separator:ClearAllPoints()
		separator:SetPoint("TOPLEFT", frame, "TOPLEFT", Kit.WINDOW_EDGE, -y)
		separator:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -Kit.WINDOW_EDGE, -y)
		y = y + SEPARATOR_SPACE / 2
		frame:SetHeight(Kit.WindowHeight(Kit.PlaceWindowRow(optionsLine, -y)))
	end

	-- The status line sits under the conjure buttons while they show, else under Fill.
	function frame:SetStatusAnchor(region)
		statusAnchor = region
		status:ClearAllPoints()
		status:SetPoint("TOPLEFT", region or fillButton, "BOTTOMLEFT", 0, -GROUP_GAP)
		Relayout()
	end

	--[[
		kind says how the fill went: "done" when everything owed went in (green),
		"short" when something is short (red), anything else when it held back or
		the window is empty (gray). amountsText, when given, is drawn in gray on the
		line under it; nil clears that line.
	]]
	function frame:SetStatus(text, kind, amountsText)
		local color = (kind == "done" and "ON") or (kind == "short" and "OFF") or "MUTED"
		status:SetText(text and (GetColor(color) .. text .. "|r") or "")
		amounts:SetText(amountsText and (GetColor("MUTED") .. amountsText .. "|r") or "")
		Relayout()
	end

	-- Clear grays itself while the player's side of the trade holds nothing to clear.
	function frame:SetClearEnabled(enabled)
		clearButton:SetEnabled(enabled)
	end

	function frame:Attach(parent)
		frame:SetFrameStrata(parent:GetFrameStrata())
		frame:ClearAllPoints()
		frame:SetPoint("TOPLEFT", parent, "TOPRIGHT", 2, 0)
		frame:Show()
	end

	function frame:Detach()
		frame:SetStatus(nil)
		frame:Hide()
	end

	frame:SetStatusAnchor(nil)
	return frame
end
ns.CreateTradeUI = CreateTradeUI
