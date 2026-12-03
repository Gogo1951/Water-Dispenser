local _, ns = ...

--------------------------------------------------------------------------------
-- Session Ledger
--------------------------------------------------------------------------------

-- Never saved: a reload starts every budget over, which is what "session" means.
local sessionGiven = {}

local capNoticed = {}

--------------------------------------------------------------------------------
-- Partner Identity
--------------------------------------------------------------------------------

-- Name-realm for a partner from another realm, plain name otherwise.
function ns.TradePartnerKey()
	local name, realm = UnitName("NPC")
	if not name then
		return nil
	end
	if realm and realm ~= "" then
		return name .. "-" .. realm
	end
	return name
end

-- A partner key as the player reads it, without the realm a cross-realm key carries.
function ns.NameWithoutRealm(partnerKey)
	return partnerKey and partnerKey:match("^[^-]+") or partnerKey
end

--------------------------------------------------------------------------------
-- Ledger
--------------------------------------------------------------------------------

function ns.GivenThisSession(configKey, partnerKey)
	local perPlayer = sessionGiven[configKey]
	return (perPlayer and perPlayer[partnerKey]) or 0
end

function ns.CreditSession(configKey, partnerKey, count)
	local perPlayer = sessionGiven[configKey]
	if not perPlayer then
		perPlayer = {}
		sessionGiven[configKey] = perPlayer
	end
	perPlayer[partnerKey] = (perPlayer[partnerKey] or 0) + count
end

-- Without it a raised Maximum per Player hands over nothing until a reload. nil clears every item.
function ns.ResetSessionLedger(configKey)
	if configKey == nil then
		wipe(sessionGiven)
		return
	end
	sessionGiven[configKey] = nil
end

--------------------------------------------------------------------------------
-- Cap Notice Latch
--------------------------------------------------------------------------------

-- True only the first time per item per trade, so the notice isn't repeated on every bag update.
function ns.ClaimSessionCapNotice(configKey)
	if capNoticed[configKey] then
		return false
	end
	capNoticed[configKey] = true
	return true
end

function ns.ResetSessionCapNotices()
	wipe(capNoticed)
end
