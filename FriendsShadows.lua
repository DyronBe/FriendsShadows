-- Remplace le nom réel des amis Battle.net par leur BattleTag sans le #1234.
-- Hook générique sur SetText/SetFormattedText de tous les FontStrings : ne dépend d'aucun
-- nom de fonction Blizzard (ils diffèrent entre Retail et le client Forever 1.60).
-- Uniquement des hooksecurefunc : aucune fonction Blizzard n'est remplacée (pas de taint).

local map = {}       -- nom réel (souvent un jeton |K...|k) -> BattleTag court
local kTokens = true -- tous les noms réels sont des jetons |K : permet un pré-filtre rapide
local ownSuffix      -- suffixe de mon propre BattleTag, ex. "#1234"

local function Refresh()
	wipe(map)
	kTokens = true
	local _, ownTag = BNGetInfo()
	ownSuffix = ownTag and ownTag:match("#%d+")
	for i = 1, BNGetNumFriends() do
		local info = C_BattleNet.GetFriendAccountInfo(i)
		local real = info and info.accountName
		if real and real ~= "" and info.battleTag then
			map[real] = info.battleTag:match("^[^#]+") or info.battleTag
			if not real:find("|K", 1, true) then kTokens = false end
		end
	end
end

local busy
local function Scrub(fs)
	if busy then return end
	local text = fs:GetText()
	if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) then return end
	local hasK = not kTokens or text:find("|K", 1, true)
	-- Fenêtre Contacts de Forever : le suffixe arrive en morceaux colorés (|c..#|r|c..1234|r).
	local splitOwn = ownSuffix and "|c%x%x%x%x%x%x%x%x" .. ownSuffix:sub(2) .. "|r"
	local hasOwn = ownSuffix and (text:find(ownSuffix, 1, true) or text:find("|r" .. splitOwn))
	if not hasK and not hasOwn then return end
	-- Liste vide (ex. Battle.net pas encore prêt au PLAYER_LOGIN) : on la recharge à la volée.
	if hasK and not next(map) then
		Refresh()
		if not next(map) and not hasOwn then return end
	end
	local new = text
	if hasOwn then
		-- Retire mon suffixe, avec sa couleur éventuelle (|cAARRGGBB#1234|r).
		new = new:gsub("|c%x%x%x%x%x%x%x%x" .. ownSuffix .. "|r", ""):gsub(ownSuffix, "")
		-- Forme en morceaux : retire les chiffres, puis le ou les "#" colorés juste avant.
		local n
		new, n = new:gsub(splitOwn .. "$", "")
		while n > 0 do new, n = new:gsub("|c%x%x%x%x%x%x%x%x#|r$", "") end
	end
	for real, short in pairs(map) do
		local s, e = new:find(real, 1, true)
		while s do
			new = new:sub(1, s - 1) .. short .. new:sub(e + 1)
			s, e = new:find(real, s + #short, true)
		end
	end
	if new ~= text then
		busy = true
		fs:SetText(new)
		busy = false
	end
end

local fontStringMethods = getmetatable(UIParent:CreateFontString()).__index
hooksecurefunc(fontStringMethods, "SetText", Scrub)
hooksecurefunc(fontStringMethods, "SetFormattedText", Scrub)

-- Les lignes de GameTooltip sont remplies côté C (AddLine, SetText du tooltip) sans passer
-- par FontString:SetText : on repasse sur toutes les lignes à chaque Show.
hooksecurefunc(GameTooltip, "Show", function(tooltip)
	local name = tooltip:GetName()
	for i = 1, tooltip:NumLines() do
		local left, right = _G[name .. "TextLeft" .. i], _G[name .. "TextRight" .. i]
		if left then Scrub(left) end
		if right then Scrub(right) end
	end
end)

-- Textes posés avant que Battle.net soit prêt (ex. mon BattleTag en haut de la liste d'amis) :
-- on repasse sur tous les FontStrings de la fenêtre d'amis à chaque ouverture.
-- Dans la fenêtre d'amis, tout suffixe "#1234" restant est retiré (couleur comprise) :
-- ne dépend pas de BNGetInfo, qui ne renvoie pas mon BattleTag sur ce client.
local function StripSuffix(fs)
	local text = fs:GetText()
	if type(text) ~= "string" or (issecretvalue and issecretvalue(text)) or not text:find("#%d") then return end
	local new = text:gsub("|c%x%x%x%x%x%x%x%x#%d+|r", ""):gsub("#%d%d%d%d+", "")
	if new ~= text then
		busy = true
		fs:SetText(new)
		busy = false
	end
end
local function ScrubTree(frame)
	for _, region in ipairs({ frame:GetRegions() }) do
		if region:GetObjectType() == "FontString" then
			Scrub(region)
			StripSuffix(region)
		end
	end
	for _, child in ipairs({ frame:GetChildren() }) do
		-- Une zone de saisie (EditBox) garde son texte hors FontString : on la traite à part.
		if child:GetObjectType() == "EditBox" then StripSuffix(child) end
		ScrubTree(child)
	end
end
-- Mon BattleTag en haut de la liste d'amis (FriendsFrameBattlenetFrame.Tag).
local function FixHeader()
	local tag = FriendsFrameBattlenetFrame and FriendsFrameBattlenetFrame.Tag
	if tag then
		Scrub(tag)
		StripSuffix(tag)
	end
end
if FriendsFrame then
	FriendsFrame:HookScript("OnShow", function(frame)
		Refresh()
		ScrubTree(frame)
		FixHeader()
		C_Timer.After(0, FixHeader) -- au cas où Blizzard réécrit le texte après l'ouverture
	end)
end

-- Mon BattleTag en haut de la fenêtre Contacts (client Forever), peut-être posé avant que
-- BNGetInfo soit prêt : on le repasse à chaque ouverture.
local function FixSocialTag()
	local bar = SocialUIFrame and SocialUIFrame.BattleNetBar
	local display = bar and bar.ControlsContainer and bar.ControlsContainer.PersonalBattleTagDisplay
	if display and display.DisplayText then
		Refresh()
		Scrub(display.DisplayText)
	end
end
if SocialUIFrame then
	SocialUIFrame:HookScript("OnShow", function()
		FixSocialTag()
		C_Timer.After(0, FixSocialTag)
	end)
end

local f = CreateFrame("Frame")
for _, event in ipairs({ "PLAYER_LOGIN", "BN_CONNECTED", "BN_FRIEND_LIST_SIZE_CHANGED", "BN_FRIEND_INFO_CHANGED" }) do
	f:RegisterEvent(event)
end
f:SetScript("OnEvent", Refresh)
