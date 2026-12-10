-- Polypode: Events — handlers ADDON_LOADED, PLAYER_LOGIN, CHAT_MSG_ADDON, raccourcis

local P = Polypode
local frame = CreateFrame("Frame")
P.eventFrame = frame

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("UPDATE_BINDINGS") -- touches modifiées dans le panneau Raccourcis
frame:RegisterEvent("PLAYER_REGEN_ENABLED") -- sortie de combat : mises à jour différées
-- Acceptation, validation et sélection (dialogues de PNJ) automatiques des quêtes (Quests.lua)
local QUEST_EVENTS = {
	GOSSIP_SHOW = true,
	QUEST_ACCEPTED = true,
	QUEST_DETAIL = true,
	QUEST_DATA_LOAD_RESULT = true,
	QUEST_PROGRESS = true,
	QUEST_COMPLETE = true,
	QUEST_TURNED_IN = true,
	QUEST_REMOVED = true,
	QUEST_FINISHED = true,
}
for questEvent in pairs(QUEST_EVENTS) do
	frame:RegisterEvent(questEvent)
end
-- Passage automatique des cinématiques (Cinematics.lua)
local CINEMATIC_EVENTS = {
	CINEMATIC_START = true,
	PLAY_MOVIE = true,
	CINEMATIC_STOP = true,
	STOP_MOVIE = true,
}
for cinematicEvent in pairs(CINEMATIC_EVENTS) do
	frame:RegisterEvent(cinematicEvent)
end
-- État du personnage envoyé aux autres clients (Sync.lua, P.ScheduleStatus)
local STATUS_EVENTS = {
	ZONE_CHANGED_NEW_AREA = true,
	PLAYER_LEVEL_UP = true,
	PLAYER_XP_UPDATE = true,
	PLAYER_SPECIALIZATION_CHANGED = true,
	PLAYER_EQUIPMENT_CHANGED = true,
	PLAYER_GUILD_UPDATE = true,
	UPDATE_INVENTORY_DURABILITY = true,
}
for statusEvent in pairs(STATUS_EVENTS) do
	frame:RegisterEvent(statusEvent)
end
-- Alerte « ne suit plus » (Follow.lua)
frame:RegisterEvent("AUTOFOLLOW_BEGIN")
frame:RegisterEvent("AUTOFOLLOW_END")
-- Groupage automatique de l'équipe (AutoGroup.lua)
frame:RegisterEvent("PARTY_INVITE_REQUEST")
frame:RegisterEvent("GROUP_ROSTER_UPDATE")
-- Action bloquée par le jeu : nom de la fonction dans le chat (la fenêtre de Blizzard ne le donne pas)
frame:RegisterEvent("ADDON_ACTION_BLOCKED")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
local reportedActions = {}

frame:SetScript("OnEvent", function(self, event, ...)
	if event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
		local addonName, func = ...
		if type(addonName) == "string" and addonName:find("^Polypode") then
			local id = addonName .. "|" .. tostring(func)
			if not reportedActions[id] then
				reportedActions[id] = true -- une fois par session et par fonction
				print("|cff33ff99Polypode|r: " .. P.L["Action bloquée par le jeu : %s (%s). Merci de la signaler."]
					:format(tostring(func), addonName))
			end
		end
		return
	end
	if event == "ADDON_LOADED" then
		local addonName = ...
		if addonName == "Polypode" then
			P.InitDB()
		end
	elseif event == "PLAYER_LOGIN" then
		local key = P.AddCharacter()
		-- Identifiant du personnage (« Player-1315-0D4371B6 ») gardé dans ses SavedVariables par personnage :
		-- lu hors jeu par le Lanceur Multibox pour présélectionner ce personnage (character-list-order.txt).
		P.charDb.guid = UnitGUID("player")
		P.RegisterComm()
		P.RemoveEmptyRealmCharacters() -- doublons dus au royaume vide de WoW Forever (Core.lua)
		P.CheckDuplicatesAtLogin() -- autres doublons probables : fusion proposée (UI_Duplicates.lua)
		self:RegisterEvent("CHAT_MSG_ADDON")
		P.SayHello()
		P.BuildMinimapButton()
		P.BuildOptions()
		P.RefreshThemeFonts() -- polices du thème Polypode recopiées après les addons qui changent celles du jeu
		P.RefreshTeamBar() -- barre flottante laissée affichée à la déconnexion
		P.JoinSyncChannelLater()
		P.UpdateLeaderMacros()
		P.Debug("Personnage enregistré : " .. key)
	elseif event == "UPDATE_BINDINGS" then
		-- Reçu aussi avant PLAYER_LOGIN : la base doit être prête.
		if P.db then
			P.UpdateLeaderMacros()
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		P.ApplyPendingKeybinds()
	elseif QUEST_EVENTS[event] then
		P.OnQuestEvent(event, ...)
	elseif STATUS_EVENTS[event] then
		if event ~= "PLAYER_SPECIALIZATION_CHANGED" or ... == "player" then
			P.ScheduleStatus()
		end
	elseif CINEMATIC_EVENTS[event] then
		P.OnCinematicEvent(event)
	elseif event == "AUTOFOLLOW_BEGIN" or event == "AUTOFOLLOW_END" then
		P.OnFollowEvent(event, ...)
	elseif event == "PARTY_INVITE_REQUEST" or event == "GROUP_ROSTER_UPDATE" then
		-- Fenêtre ouverte : présence des personnages du groupe (Personnages disponibles).
		if event == "GROUP_ROSTER_UPDATE" and P.ui.frame and P.ui.frame:IsShown() then
			P.RefreshUI()
		end
		P.OnGroupEvent(event, ...)
		if event == "GROUP_ROSTER_UPDATE" then
			P.OnFollowRosterUpdate() -- raccourcis Barbare / Train
			P.OnGroupRosterHello() -- annonce aux nouveaux membres (synchro des équipes)
		end
	elseif event == "CHAT_MSG_ADDON" then
		local prefix, message, channel, sender = ...
		if P.IsSyncPrefix(prefix) then
			P.OnSyncMessage(message, channel, sender)
		end
	end
end)
