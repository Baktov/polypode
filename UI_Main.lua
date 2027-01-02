-- Polypode: UI_Main — fenêtre principale : BuildUI, RefreshUI, ToggleUI

local P = Polypode
local L = P.L
local ui = {}
P.ui = ui

-- Nom de l'équipe sélectionnée dans le cadre « Équipes » (session uniquement).
-- Recalculé par RefreshUI depuis le choix mémorisé pour ce personnage (P.charDb.selectedTeam),
-- nil tant que l'équipe mémorisée n'existe pas localement (ex. pas encore reçue par synchro).
local selectedTeam

-- Mémorise l'équipe choisie pour ce personnage (conservée au reload/reconnexion) et l'affiche.
local function ChooseTeam(teamName)
	P.charDb.selectedTeam = teamName
	P.RefreshUI()
end

-- Fenêtre de saisie du nouveau nom d'une équipe (double-clic dans « Équipes »).
-- data = ancien nom. Une erreur (nom vide, déjà pris...) garde la fenêtre ouverte.
local RENAME_POPUP = "POLYPODE_RENAME_TEAM"

local function PopupEditBox(popup)
	return popup.GetEditBox and popup:GetEditBox() or popup.editBox
end

local function SubmitRename(popup, oldName)
	local ok, result = P.RenameTeam(oldName, PopupEditBox(popup):GetText())
	if not ok then
		UIErrorsFrame:AddMessage(result, 1, 0.1, 0.1)
		return true -- reste ouverte
	end
	UIErrorsFrame:AddMessage(L["Équipe « %s » renommée en « %s »."]:format(oldName, result), 1, 0.82, 0)
	P.RefreshUI()
end

P.OnLanguageApplied(function()
	StaticPopupDialogs[RENAME_POPUP] = {
		text = L["Nouveau nom de l'équipe « %s » :"],
		button1 = L["Renommer"],
		button2 = L["Annuler"],
		hasEditBox = true,
		maxLetters = 32,
		OnShow = function(self, oldName)
			local editBox = PopupEditBox(self)
			editBox:SetText(oldName or "")
			editBox:HighlightText()
			editBox:SetFocus()
		end,
		OnAccept = SubmitRename,
		EditBoxOnEnterPressed = function(editBox, oldName)
			local popup = editBox:GetParent()
			if not SubmitRename(popup, oldName) then
				popup:Hide()
			end
		end,
		EditBoxOnEscapePressed = function(editBox)
			editBox:GetParent():Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Fenêtre de saisie d'un nouveau compte WoW nommé (menu Alt + clic d'un personnage).
-- data = clé du personnage à y ranger.
local NEW_ACCOUNT_POPUP = "POLYPODE_NEW_ACCOUNT"

local function SubmitNewAccount(popup, key)
	local label = strtrim(PopupEditBox(popup):GetText() or "")
	if label == "" then
		UIErrorsFrame:AddMessage(L["Nom de compte vide."], 1, 0.1, 0.1)
		return true -- reste ouverte
	end
	P.SetCharacterAccount(key, label)
	P.RefreshUI()
end

P.OnLanguageApplied(function()
	StaticPopupDialogs[NEW_ACCOUNT_POPUP] = {
		text = L["Nom du compte WoW de %s :"],
		button1 = L["Créer"],
		button2 = L["Annuler"],
		hasEditBox = true,
		maxLetters = 32,
		OnShow = function(self)
			local editBox = PopupEditBox(self)
			editBox:SetText("")
			editBox:SetFocus()
		end,
		OnAccept = SubmitNewAccount,
		EditBoxOnEnterPressed = function(editBox, key)
			local popup = editBox:GetParent()
			if not SubmitNewAccount(popup, key) then
				popup:Hide()
			end
		end,
		EditBoxOnEscapePressed = function(editBox)
			editBox:GetParent():Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Fenêtre de renommage d'un compte WoW nommé (Alt + clic sur son en-tête dans « Personnages
-- disponibles »). data = ancien nom. Un nom existant fusionne les deux comptes ; l'état replié
-- du compte suit son nouveau nom. Une erreur (nom vide, inchangé) garde la fenêtre ouverte.
local RENAME_ACCOUNT_POPUP = "POLYPODE_RENAME_ACCOUNT"

local function SubmitRenameAccount(popup, oldLabel)
	local newLabel = strtrim(PopupEditBox(popup):GetText() or "")
	local ok, result = P.RenameAccount(oldLabel, newLabel)
	if not ok then
		UIErrorsFrame:AddMessage(result, 1, 0.1, 0.1)
		return true -- reste ouverte
	end
	local collapsed = P.charDb.collapsedAccounts
	collapsed["m:" .. newLabel] = collapsed["m:" .. newLabel] or collapsed["m:" .. oldLabel]
	collapsed["m:" .. oldLabel] = nil
	UIErrorsFrame:AddMessage(L["Compte « %s » renommé en « %s » (%d personnage(s))."]:format(oldLabel, newLabel, result),
		1, 0.82, 0)
	P.RefreshUI()
end

P.OnLanguageApplied(function()
	StaticPopupDialogs[RENAME_ACCOUNT_POPUP] = {
		text = L["Nouveau nom du compte WoW « %s » (un nom existant regroupe les deux comptes) :"],
		button1 = L["Renommer"],
		button2 = L["Annuler"],
		hasEditBox = true,
		maxLetters = 32,
		OnShow = function(self, oldLabel)
			local editBox = PopupEditBox(self)
			editBox:SetText(oldLabel or "")
			editBox:HighlightText()
			editBox:SetFocus()
		end,
		OnAccept = SubmitRenameAccount,
		EditBoxOnEnterPressed = function(editBox, oldLabel)
			local popup = editBox:GetParent()
			if not SubmitRenameAccount(popup, oldLabel) then
				popup:Hide()
			end
		end,
		EditBoxOnEscapePressed = function(editBox)
			editBox:GetParent():Hide()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Menu Alt + clic d'un personnage : le ranger dans un compte WoW nommé, en créer un, ou le
-- retirer de tout compte. Partagé avec les autres Polypode.
-- SUPPRESSION D'UN PERSONNAGE (Maj + clic dans « Personnages disponibles ») : confirmation
-- qui liste ce qui part avec lui (équipes, compte WoW nommé, données des addons compagnons,
-- P.DescribeCharacterData), puis P.RemoveCharacter (synchronisé avec les autres clients).
local REMOVE_CHARACTER_POPUP = "POLYPODE_REMOVE_CHARACTER"

P.OnLanguageApplied(function()
	StaticPopupDialogs[REMOVE_CHARACTER_POPUP] = {
		text = L["Supprimer %s de Polypode ?%s\n\n(sur tous vos clients connectés ; il reviendra s'il se reconnecte avec Polypode)"],
		button1 = DELETE or L["Supprimer"],
		button2 = CANCEL,
		OnAccept = function(_, key)
			P.RemoveCharacter(key)
			P.RefreshUI()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
	}
end)

local function ConfirmRemoveCharacter(key)
	if key == P.GetCharKey() then
		UIErrorsFrame:AddMessage(L["Le personnage joué ne peut pas être supprimé."], 1, 0.1, 0.1)
		return
	end
	local lines = P.DescribeCharacterData(key)
	local details = #lines > 0 and ("\n\n" .. L["Seront aussi supprimés :"] .. "\n" .. table.concat(lines, "\n")) or ""
	StaticPopup_Show(REMOVE_CHARACTER_POPUP, P.GetDisplayName(key, true), details, key)
end

-- RETRAIT D'UN MEMBRE (clic gauche dans « Personnages disponibles », clic droit dans
-- « Personnages de l'équipe ») : confirmation, puis P.RemoveTeamMember (synchronisé).
-- data = { team = nom de l'équipe, key = clé du personnage }.
local REMOVE_MEMBER_POPUP = "POLYPODE_REMOVE_MEMBER"

P.OnLanguageApplied(function()
	StaticPopupDialogs[REMOVE_MEMBER_POPUP] = {
		text = L["Retirer %s de l'équipe « %s » ?"],
		button1 = REMOVE or L["Retirer"],
		button2 = CANCEL,
		OnAccept = function(_, data)
			P.RemoveTeamMember(data.team, data.key)
			P.RefreshUI()
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Demande confirmation avant de retirer key de l'équipe teamName (rien s'il n'en est pas membre).
local function ConfirmRemoveMember(teamName, key)
	local members = P.GetTeamMembers(teamName)
	if not members or not members[key] then
		return
	end
	local extra = P.GetTeamLeader(teamName) == key and "\n\n" .. L["(c'est le leader : l'équipe n'aura plus de leader)"] or ""
	StaticPopup_Show(REMOVE_MEMBER_POPUP, P.GetDisplayName(key, true), teamName .. extra,
		{ team = teamName, key = key })
end

-- AJOUT À L'ÉQUIPE SÉLECTIONNÉE (2.38.0, toujours confirmé depuis 2.39.0) : clic droit sur un
-- personnage qui n'en est pas membre. On demande : l'ajouter, créer une nouvelle équipe (le
-- curseur va dans « Nom de l'équipe » et le bouton « Créer » clignote en rouge ; le personnage
-- n'y est pas ajouté), ou annuler.
local ADD_MEMBER_POPUP = "POLYPODE_ADD_MEMBER"
local CREATE_FLASH_TIME = 4 -- secondes de clignotement du bouton « Créer »

-- Fait clignoter en rouge le bouton « Créer » (voile posé par BuildUI) pendant CREATE_FLASH_TIME.
local function FlashCreateButton()
	local flash = ui.teamCreateFlash
	if not flash then
		return
	end
	flash:Show()
	flash.anim:Stop()
	flash.anim:Play()
	flash.token = (flash.token or 0) + 1
	local token = flash.token
	C_Timer.After(CREATE_FLASH_TIME, function()
		if flash.token == token then
			flash.anim:Stop()
			flash:Hide()
		end
	end)
end

local function StopCreateFlash()
	local flash = ui.teamCreateFlash
	if flash then
		flash.token = (flash.token or 0) + 1
		flash.anim:Stop()
		flash:Hide()
	end
end

-- Choix « Nouvelle équipe » : saisie du nom, bouton « Créer » qui clignote.
local function PromptNewTeam()
	if ui.teamInput then
		ui.teamInput:SetFocus()
	end
	FlashCreateButton()
end

P.OnLanguageApplied(function()
	StaticPopupDialogs[ADD_MEMBER_POPUP] = {
		text = "%s", -- phrase complète formatée par AddMemberOrAsk (trois valeurs)
		-- OnButtonN (2.38.1) : Échap appelle OnCancel avec la même raison que le 2e bouton ; sans
		-- OnCancel, Échap ferme seulement, comme « Annuler ».
		button1 = L["Ajouter"],
		button2 = L["Nouvelle équipe"],
		button3 = CANCEL,
		OnButton1 = function(_, data)
			P.AddTeamMember(data.team, data.key)
			P.RefreshUI()
		end,
		OnButton2 = function()
			PromptNewTeam()
		end,
		OnButton3 = function() end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Clic droit d'ajout : rien si key est déjà membre, sinon demande (ADD_MEMBER_POPUP).
local function AddMemberOrAsk(teamName, key)
	local members = P.GetTeamMembers(teamName)
	if members and members[key] then
		return
	end
	local leader = P.GetTeamLeader(teamName)
	local question = leader
		and L["%s n'est pas dans l'équipe « %s » (leader : %s).|n|nL'ajouter à cette équipe, ou créer une nouvelle équipe ?"]
			:format(P.GetDisplayName(key, true), teamName, P.GetDisplayName(leader))
		or L["Ajouter %s à l'équipe « %s », ou créer une nouvelle équipe ?"]
			:format(P.GetDisplayName(key, true), teamName)
	StaticPopup_Show(ADD_MEMBER_POPUP, question, nil, { team = teamName, key = key })
end

-- Choix du compte WoW de key, ajoutés à un menu (racine, ou sous-menu du menu manette).
local function AddAccountEntries(menu, key)
	local function IsCurrent(label)
		return (P.GetCharacterAccount(key) or "") == label
	end
	local function Assign(label)
		P.SetCharacterAccount(key, label)
		P.RefreshUI()
	end
	menu:CreateRadio(L["Aucun compte"], IsCurrent, Assign, "")
	for _, label in ipairs(P.GetAccountLabels()) do
		menu:CreateRadio(label, IsCurrent, Assign, label)
	end
	menu:CreateButton(L["Nouveau compte..."], function()
		StaticPopup_Show(NEW_ACCOUNT_POPUP, P.GetDisplayName(key), nil, key)
	end)
end

local function ShowAccountMenu(owner, key)
	P.ContextMenu(owner, function(_, root)
		root:CreateTitle(L["Compte WoW de %s"]:format(P.GetDisplayName(key)))
		AddAccountEntries(root, key)
	end)
end

-- Supprime une équipe (Maj + clic gauche dans « Équipes », ou menu manette après confirmation).
local function DeleteTeam(teamName)
	if P.DeleteTeam(teamName) then
		UIErrorsFrame:AddMessage(L["Équipe « %s » supprimée."]:format(teamName), 1, 0.82, 0)
		if P.charDb.selectedTeam == teamName then
			ChooseTeam(nil)
		else
			P.RefreshUI()
		end
	end
end

-- Confirmation de la suppression depuis le menu manette (un choix de menu se fait plus vite par
-- erreur qu'un Maj + clic). data = nom de l'équipe.
local DELETE_TEAM_POPUP = "POLYPODE_DELETE_TEAM"

P.OnLanguageApplied(function()
	StaticPopupDialogs[DELETE_TEAM_POPUP] = {
		text = L["Supprimer l'équipe « %s » ?"],
		button1 = DELETE or L["Supprimer"],
		button2 = CANCEL,
		OnAccept = function(_, teamName)
			DeleteTeam(teamName)
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- INTERFACE MANETTE (P.IsGamepadUI, Core.lua) : Maj / Alt + clic et double-clic sont malaisés au
-- curseur de la manette. Dans ce mode seulement, le clic droit sur un personnage, un en-tête de
-- compte, une équipe ou la barre flottante (UI_TeamBar.lua) ouvre le menu de toutes ses actions ;
-- à la souris, les clics restent ceux d'avant. Infobulles : cette ligne remplace celles des
-- touches Maj / Alt et du double-clic.
local function GamepadMenuHint()
	return L["Clic droit : menu des actions"]
end
-- API publique (2.19.0) : reprise par la barre flottante (UI_TeamBar.lua) et par les compagnons.
P.GamepadMenuHint = GamepadMenuHint

-- Lignes de l'infobulle d'un bouton de compagnon (P.AddTitleButton) : spec.tooltip est une liste,
-- ou (2.19.0, signalé par P.TITLE_TOOLTIP_FUNCTION) une fonction qui la renvoie à chaque survol,
-- pour une infobulle qui suit l'état (ex. interface manette).
P.TITLE_TOOLTIP_FUNCTION = true

function P.TitleButtonTooltip(spec)
	if type(spec.tooltip) == "function" then
		return spec.tooltip() or {}
	end
	return spec.tooltip or {}
end

-- Nouvelle équipe au nom de key, avec lui pour leader, puis sélectionnée (clic droit sans équipe
-- sélectionnée dans « Personnages disponibles », ou menu manette).
local function CreateTeamWithLeader(key)
	local teamName, err = P.CreateTeamWithLeader(key)
	if teamName then
		UIErrorsFrame:AddMessage(L["Équipe « %s » créée, leader : %s."]:format(teamName, P.GetDisplayName(key)),
			1, 0.82, 0)
		ChooseTeam(teamName)
	else
		UIErrorsFrame:AddMessage(err, 1, 0.1, 0.1)
	end
end

-- Clic droit sans équipe sélectionnée (2.39.0) : création confirmée de l'équipe à son nom.
local CREATE_TEAM_POPUP = "POLYPODE_CREATE_TEAM_FOR"

P.OnLanguageApplied(function()
	StaticPopupDialogs[CREATE_TEAM_POPUP] = {
		text = L["Créer une équipe au nom de %s, avec lui pour leader ?"],
		button1 = L["Créer"],
		button2 = CANCEL,
		OnAccept = function(_, data)
			CreateTeamWithLeader(data)
		end,
		timeout = 0,
		whileDead = true,
		hideOnEscape = true,
		preferredIndex = 3,
	}
end)

-- Personnage, en interface manette : actions d'équipe, compte WoW, suppression.
local function ShowCharacterMenu(owner, key)
	P.ContextMenu(owner, function(_, root)
		root:CreateTitle(P.GetDisplayName(key, true))
		if not P.IsSoloMode() then
			local members = selectedTeam and P.GetTeamMembers(selectedTeam)
			if not selectedTeam then
				root:CreateButton(L["Créer une équipe à son nom, avec lui pour leader"], function()
					CreateTeamWithLeader(key)
				end)
			elseif members and members[key] then
				root:CreateButton(L["Retirer de l'équipe « %s »"]:format(selectedTeam), function()
					ConfirmRemoveMember(selectedTeam, key)
				end)
			else
				root:CreateButton(L["Ajouter à l'équipe « %s »"]:format(selectedTeam), function()
					P.AddTeamMember(selectedTeam, key)
					P.RefreshUI()
				end)
			end
		end
		AddAccountEntries(root:CreateButton(L["Ranger dans un compte WoW"]), key)
		if key ~= P.GetCharKey() then
			root:CreateButton(L["Supprimer ce personnage et ses données..."], function()
				ConfirmRemoveCharacter(key)
			end)
		end
	end)
end


-- Taille minimale volontairement petite : en dessous du confortable, le contenu est
-- simplement tronqué (textes coupés sur une ligne, listes réduites), pas réorganisé.
local MIN_WIDTH, MIN_HEIGHT = 200, 100
local PANEL_TOP = -36 -- sous la barre de titre
local PANEL_MARGIN = 12
local PANEL_GAP = 10
local HEADER_HEIGHT = 26
local ROW_HEIGHT = 20
local INPUT_HEIGHT = 28 -- ligne de saisie (champ + bouton) sous l'en-tête d'un cadre

-- Cadre intérieur avec un en-tête, skinnable via P.SkinPanel.
local function CreatePanel(parent, title)
	local panel = CreateFrame("Frame", nil, parent, "BackdropTemplate")
	panel:SetBackdrop({
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	panel:SetBackdropColor(0, 0, 0, 0.4)
	panel:SetBackdropBorderColor(0.4, 0.4, 0.4)

	panel.header = panel:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormal"))
	panel.header:SetPoint("TOPLEFT", 10, -8)
	panel.header:SetPoint("RIGHT", -10, 0)
	panel.header:SetJustifyH("LEFT")
	panel.header:SetWordWrap(false) -- tronqué si la fenêtre est trop étroite
	panel.header:SetText(title)

	return panel
end

-- Liste défilante sans limite de taille sous l'en-tête d'un cadre (ScrollBox Blizzard :
-- seules les lignes visibles existent, recyclées au défilement). formatFn(data) renvoie
-- le texte d'une ligne. Remplir avec SetListData(panel, items), items = liste de tables.
-- top : décalage depuis le haut du cadre (défaut : juste sous l'en-tête).
-- opts (facultatif) : lignes cliquables (gauche et droit) avec opts.onClick(data, mouseButton) ;
-- opts.isSelected(data) met la ligne en surbrillance (aussi sans clic). opts.tooltip(data) renvoie les lignes
-- de l'infobulle affichée au survol (la première sert de titre) ; opts.tooltipUnit(data)
-- renvoie une unité (ex. "party2") dont l'infobulle WoW complète remplace alors ces lignes,
-- ou nil. opts.button : bouton à
-- droite de chaque ligne, { text, width, onClick = fn(data), tooltip = texte d'aide }.
-- opts.onDragStart(data) : appelé quand on commence à glisser une ligne (clic gauche maintenu).
-- opts.onDoubleClick(data, mouseButton) : double-clic sur une ligne cliquable (WoW le déclenche à
-- la place du second clic : le premier clic passe par opts.onClick).
-- opts.decorate(row, data) : habillage supplémentaire d'une ligne, appelé à chaque affichage
-- (lignes recyclées : tout se recalcule ici).
-- opts.rowHeight : hauteur des lignes (défaut 20), ex. une rangée d'icônes posées par decorate.
-- opts.inset : marge gauche et droite de la liste dans le cadre (défaut 10). La barre de
-- défilement n'apparaît (et ne prend de place à droite) que si la liste déborde.
-- opts.handle : poignée à droite des lignes où shown(data) est vrai (2.17.0, barre flottante) :
-- { shown = fn(data), onClick = fn(data), tooltip = fn(data) → lignes } ; la tirer appelle
-- opts.onDragStart(data) comme la ligne, un clic appelle onClick (souris et manette).
local HANDLE_WIDTH = 16
local HANDLE_DIM, HANDLE_LIT = { 0.8, 0.8, 0.8, 0.45 }, { 1, 0.82, 0, 1 }

local function LightHandle(handle, lit)
	local color = lit and HANDLE_LIT or HANDLE_DIM
	for _, dot in ipairs(handle.dots) do
		dot:SetColorTexture(color[1], color[2], color[3], color[4])
	end
end

local function CreateRowHandle(row, opts)
	local handle = CreateFrame("Button", nil, row)
	handle:SetSize(HANDLE_WIDTH, (opts.rowHeight or ROW_HEIGHT) - 2)
	if opts.button then
		handle:SetPoint("RIGHT", row.button, "LEFT", -2, 0)
	else
		handle:SetPoint("RIGHT", -2, 0)
	end
	-- Six points en deux colonnes : le motif habituel d'un élément qu'on peut tirer.
	handle.dots = {}
	for column = 0, 1 do
		for line = -1, 1 do
			local dot = handle:CreateTexture(nil, "ARTWORK")
			dot:SetSize(3, 3)
			dot:SetPoint("CENTER", (column - 0.5) * 5, line * 5)
			handle.dots[#handle.dots + 1] = dot
		end
	end
	local highlight = handle:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetAllPoints()
	highlight:SetColorTexture(1, 0.82, 0, 0.2)
	LightHandle(handle, false)

	handle:RegisterForClicks("LeftButtonUp")
	handle:RegisterForDrag("LeftButton")
	handle:SetScript("OnClick", function()
		opts.handle.onClick(row.data)
	end)
	handle:SetScript("OnDragStart", function()
		if opts.onDragStart then
			opts.onDragStart(row.data)
		end
	end)
	handle:SetScript("OnEnter", function(self)
		LightHandle(self, true)
		if SetCursor then
			SetCursor("UI_MOVE_CURSOR")
		end
		local lines = opts.handle.tooltip and opts.handle.tooltip(row.data)
		if lines and #lines > 0 then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			for i, line in ipairs(lines) do
				if i == 1 then
					GameTooltip:AddLine(line)
				else
					GameTooltip:AddLine(line, 1, 1, 1)
				end
			end
			P.ShowTooltip()
		end
	end)
	handle:SetScript("OnLeave", function(self)
		LightHandle(self, row:IsMouseOver())
		if ResetCursor then
			ResetCursor()
		end
		GameTooltip_Hide()
	end)
	-- Ligne survolée : la poignée s'éclaire aussi, pour se faire remarquer.
	row:HookScript("OnEnter", function()
		LightHandle(handle, true)
	end)
	row:HookScript("OnLeave", function()
		LightHandle(handle, handle:IsMouseOver())
	end)
	row.handle = handle
end

local function CreateScrollList(panel, formatFn, top, opts)
	top = top or HEADER_HEIGHT
	opts = opts or {}
	local inset = opts.inset or 10
	local scrollBox = CreateFrame("Frame", nil, panel, "WowScrollBoxList")
	scrollBox:SetPoint("TOPLEFT", inset, -top) -- ancres initiales, ajustées ensuite selon la barre
	scrollBox:SetPoint("BOTTOMRIGHT", -inset, 8)

	local scrollBar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 4, 0)
	scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 4, 0)

	-- Infobulle de la ligne survolée, construite depuis la donnée courante de la ligne.
	local function ShowRowTooltip(row)
		GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
		local unit = opts.tooltipUnit and opts.tooltipUnit(row.data)
		if unit then
			GameTooltip:SetUnit(unit)
			return
		end
		local lines = opts.tooltip(row.data)
		if not lines or #lines == 0 then -- pas d'infobulle pour cette ligne
			GameTooltip:Hide()
			return
		end
		for i, line in ipairs(lines) do
			if type(line) == "table" then -- { gauche, droite } : deux colonnes (P.LIST_TOOLTIP_COLUMNS)
				GameTooltip:AddDoubleLine(line[1] or "", line[2] or "", 1, 1, 1, 1, 1, 1)
			elseif i == 1 then
				GameTooltip:AddLine(line)
			else
				GameTooltip:AddLine(line, 1, 1, 1)
			end
		end
		P.ShowTooltip()
	end

	local view = CreateScrollBoxListLinearView()
	view:SetElementExtent(opts.rowHeight or ROW_HEIGHT)
	view:SetElementInitializer(opts.onClick and "Button" or "Frame", function(row, data)
		if not row.text then
			row.text = row:CreateFontString(nil, "OVERLAY", P.Font("GameFontHighlight"))
			row.text:SetPoint("LEFT", 4, 0)
			row.text:SetPoint("RIGHT", -4, 0)
			row.text:SetJustifyH("LEFT")
			row.text:SetWordWrap(false)

			-- Fond doré de la ligne sélectionnée.
			if opts.isSelected then
				row.selected = row:CreateTexture(nil, "BACKGROUND")
				row.selected:SetAllPoints()
				row.selected:SetColorTexture(1, 0.82, 0, 0.25)
			end

			if opts.onClick then
				row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
				-- Voile clair au survol.
				local highlight = row:CreateTexture(nil, "HIGHLIGHT")
				highlight:SetAllPoints()
				highlight:SetColorTexture(1, 1, 1, 0.08)
			end

			if opts.onDragStart then
				row:EnableMouse(true)
				row:RegisterForDrag("LeftButton")
			end

			if opts.tooltip then
				row:EnableMouse(true)
				row:SetScript("OnEnter", ShowRowTooltip)
				row:SetScript("OnLeave", GameTooltip_Hide)
			end

			if opts.button then
				row.button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
				row.button:SetSize(opts.button.width or 80, ROW_HEIGHT - 2)
				row.button:SetPoint("RIGHT", -2, 0)
				row.button:SetText(opts.button.text)
				row.text:SetPoint("RIGHT", row.button, "LEFT", -6, 0)
				if opts.button.tooltip then
					row.button:SetScript("OnEnter", function(self)
						GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
						GameTooltip:AddLine(opts.button.text)
						GameTooltip:AddLine(opts.button.tooltip, 1, 1, 1)
						P.ShowTooltip()
					end)
					row.button:SetScript("OnLeave", GameTooltip_Hide)
				end
				if P.SkinButton then
					P.SkinButton(row.button)
				end
			end

			if opts.handle then
				CreateRowHandle(row, opts)
			end
		end
		row.data = data
		row.text:SetText(formatFn(data))
		if opts.handle then
			-- Poignée des seules lignes concernées ; le texte s'arrête avant elle.
			local hasHandle = opts.handle.shown(data) and true or false
			row.handle:SetShown(hasHandle)
			if hasHandle then
				row.text:SetPoint("RIGHT", row.handle, "LEFT", -4, 0)
			elseif opts.button then
				row.text:SetPoint("RIGHT", row.button, "LEFT", -6, 0)
			else
				row.text:SetPoint("RIGHT", -4, 0)
			end
		end
		if opts.decorate then
			opts.decorate(row, data)
		end

		if opts.button then
			-- Lignes recyclées : le bouton agit sur la donnée courante de la ligne.
			row.button:SetScript("OnClick", function()
				opts.button.onClick(row.data)
			end)
		end

		-- Après un clic, la liste est reconstruite sous le curseur : l'infobulle ouverte
		-- sur cette ligne est rafraîchie pour refléter le nouvel état.
		if opts.tooltip and GameTooltip:IsOwned(row) then
			ShowRowTooltip(row)
		end

		if opts.onDragStart then
			row:SetScript("OnDragStart", function()
				opts.onDragStart(data)
			end)
		end

		if opts.isSelected then
			row.selected:SetShown(opts.isSelected(data) or false)
		end

		if opts.onClick then
			-- Les lignes sont recyclées : le script est rebranché sur la donnée courante.
			row:SetScript("OnClick", function(_, mouseButton)
				opts.onClick(data, mouseButton)
			end)
			if opts.onDoubleClick then
				row:SetScript("OnDoubleClick", function(_, mouseButton)
					opts.onDoubleClick(data, mouseButton)
				end)
			end
		end
	end)
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)
	-- Place de la barre réservée à droite seulement quand elle est affichée.
	local topLeft = CreateAnchor("TOPLEFT", panel, "TOPLEFT", inset, -top)
	local behavior = ScrollUtil.AddManagedScrollBarVisibilityBehavior(scrollBox, scrollBar,
		{ topLeft, CreateAnchor("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -22, 8) },
		{ topLeft, CreateAnchor("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -inset, 8) })

	-- Texte affiché quand la liste est vide.
	panel.emptyText = panel:CreateFontString(nil, "OVERLAY", P.Font("GameFontDisable"))
	panel.emptyText:SetPoint("TOPLEFT", inset, -top)
	panel.emptyText:SetPoint("RIGHT", -inset, 0)
	panel.emptyText:SetJustifyH("LEFT")
	panel.emptyText:SetWordWrap(false)

	panel.scrollBox = scrollBox
	panel.scrollBar = scrollBar
	-- Décalage du haut de la liste changé après coup (ex. bouton masqué au-dessus en mode solo) :
	-- l'ancre commune aux deux dispositions (avec / sans barre) est déplacée puis réappliquée.
	function panel.SetListTop(newTop)
		topLeft:SetOffsets(inset, -newTop)
		panel.emptyText:SetPoint("TOPLEFT", inset, -newTop)
		behavior.appliedAnchors = nil
		behavior:EvaluateVisibility(true)
	end
	if P.SkinScrollBar then
		P.SkinScrollBar(scrollBar)
	end
end

local function SetListData(panel, items)
	panel.scrollBox:SetDataProvider(CreateDataProvider(items), ScrollBoxConstants.RetainScrollPosition)
	panel.emptyText:SetShown(#items == 0)
end

-- Double-clic gauche dans la barre de titre d'une fenêtre (les bandHeight pixels du haut de region,
-- TITLE_BAND par défaut ; boutons, cases et champs y prennent la souris et n'en font pas partie) :
-- appelle resetSize(), qui remet la fenêtre à sa taille par défaut. Le déplacement par glisser reste
-- celui de la fenêtre (un glisser ne commence qu'en bougeant).
local TITLE_BAND = 30
local DOUBLE_CLICK_DELAY = 0.4

function P.EnableTitleDoubleClick(region, resetSize, bandHeight)
	local lastClick = 0
	region:HookScript("OnMouseDown", function(self, mouseButton)
		local top = self:GetTop()
		local _, cursorY = GetCursorPosition()
		if mouseButton ~= "LeftButton" or not top
			or top - cursorY / self:GetEffectiveScale() > (bandHeight or TITLE_BAND) then
			lastClick = 0
			return
		end
		local now = GetTime()
		if now - lastClick <= DOUBLE_CLICK_DELAY then
			lastClick = 0
			resetSize()
		else
			lastClick = now
		end
	end)
end

-- Partagés avec les autres fenêtres (UI_*.lua) : cadre à en-tête et liste défilante.
P.CreatePanel = CreatePanel
P.CreateScrollList = CreateScrollList
P.LIST_TOOLTIP_COLUMNS = true -- opts.tooltip peut renvoyer des lignes { gauche, droite } (0.51.4)
P.LIST_ROW_HEIGHT = true -- opts.rowHeight : hauteur des lignes réglable (0.56.0)
P.SetListData = SetListData

-- Lettres accentuées (UTF-8) ramenées à leur lettre de base minuscule pour le tri alphabétique.
local ACCENT_BASES = {
	a = "àáâãäåÀÁÂÃÄÅ", c = "çÇ", e = "èéêëÈÉÊË", i = "ìíîïÌÍÎÏ", n = "ñÑ",
	o = "òóôõöøÒÓÔÕÖØ", u = "ùúûüÙÚÛÜ", y = "ýÿÝ", ae = "æÆ", oe = "œŒ", ss = "ß",
}
local ACCENT_MAP = {}
for base, letters in pairs(ACCENT_BASES) do
	for letter in letters:gmatch("[\195\197][\128-\191]") do
		ACCENT_MAP[letter] = base
	end
end

-- Clé de tri alphabétique : sans accents ni distinction de casse (le tri brut des octets
-- placerait les minuscules et les initiales accentuées après Z).
local function AlphaKey(text)
	return (text:gsub("[\195\197][\128-\191]", ACCENT_MAP):lower())
end

-- Transforme un ensemble { [clé] = ... } en items { key = clé } triés par ordre alphabétique
-- (AlphaKey, puis clé brute en cas d'égalité), pour un ordre stable d'un affichage à l'autre.
-- isFirst(key) (facultatif) : les clés pour lesquelles il est vrai passent en tête (ordre
-- alphabétique conservé dans chaque groupe) ; sa valeur est gardée dans item.first.
local function SortedKeyItems(set, isFirst)
	local keys, sortKeys, first = {}, {}, {}
	for key in pairs(set) do
		keys[#keys + 1] = key
		sortKeys[key] = AlphaKey(key)
		first[key] = isFirst and isFirst(key) or false
	end
	table.sort(keys, function(x, y)
		if first[x] ~= first[y] then
			return first[x]
		end
		if sortKeys[x] ~= sortKeys[y] then
			return sortKeys[x] < sortKeys[y]
		end
		return x < y
	end)
	local items = {}
	for i, key in ipairs(keys) do
		items[i] = { key = key, first = first[key] }
	end
	return items
end

-- REGROUPEMENT PAR COMPTE WOW (option P.charDb.groupByAccount) : WoW ne donne pas le nom du
-- compte WoW aux addons ; chaque personnage est rangé à la main (champ des options ou Alt + clic,
-- P.SetCharacterAccount). Les personnages sans compte vont dans « Compte non renseigné ».
-- Renvoie la clé de groupe et son libellé.
local NO_ACCOUNT_GROUP = "~none"
local ACCOUNT_INDENT = "      " -- décalage des personnages sous leur compte (item.accountIndent)

-- En-tête de compte, en interface manette : replier / déplier, renommer.
local function ShowAccountHeaderMenu(owner, data)
	P.ContextMenu(owner, function(_, root)
		root:CreateTitle(data.label)
		root:CreateButton(data.collapsed and L["Déplier"] or L["Replier"], function()
			P.charDb.collapsedAccounts[data.groupKey] = not data.collapsed or nil
			P.RefreshUI()
		end)
		if data.groupKey ~= NO_ACCOUNT_GROUP then
			root:CreateButton(L["Renommer le compte..."], function()
				StaticPopup_Show(RENAME_ACCOUNT_POPUP, data.label, nil, data.label)
			end)
		end
	end)
end

local function AccountGroup(key)
	local label = P.GetCharacterAccount(key)
	if label then
		return "m:" .. label, label
	end
	return NO_ACCOUNT_GROUP, L["Compte non renseigné"]
end

-- Clés des comptes affichés au dernier RefreshUI (bouton « Tout replier / déplier »).
local accountGroupKeys = {}

-- Vrai si tous les comptes affichés sont repliés.
local function AllAccountsCollapsed()
	for _, groupKey in ipairs(accountGroupKeys) do
		if not P.charDb.collapsedAccounts[groupKey] then
			return false
		end
	end
	return true
end

-- Bouton « En Jeu » : réglage du mode courant (solo ou non), dans P.charDb.inGameOnly.
local function InGameModeKey()
	return P.IsSoloMode() and "solo" or "multi"
end

local function IsInGameOnly()
	return P.charDb.inGameOnly[InGameModeKey()] == true
end

-- Ordre des groupes : comptes nommés (alphabétique), puis « Compte non renseigné ».
local function GroupRank(groupKey)
	return groupKey == NO_ACCOUNT_GROUP and 2 or 1
end

local function SortAccountGroups(order)
	table.sort(order, function(a, b)
		local rankA, rankB = GroupRank(a.groupKey), GroupRank(b.groupKey)
		if rankA ~= rankB then
			return rankA < rankB
		end
		return a.label < b.label
	end)
end

-- REGROUPEMENT PAR COMPTE DANS LES MODULES (2.43.0 : tableaux de Data et de Suivi) ---------------
-- P.GroupItemsByAccount(items, collapsed) : items (avec .key, dans leur ordre) rangés sous un
-- en-tête par compte WoW nommé, { accountHeader = true, groupKey, label, count, collapsed } ;
-- collapsed = { [groupKey] = true } : comptes repliés (en-tête seul). Plusieurs lignes d'un même
-- personnage restent ensemble et comptent pour un. Chaque ligne reçoit accountIndent, le décalage à
-- mettre devant son texte (2.43.1).
function P.GroupItemsByAccount(items, collapsed)
	local groups, order, counted = {}, {}, {}
	for _, item in ipairs(items) do
		local groupKey, label = AccountGroup(item.key)
		local group = groups[groupKey]
		if not group then
			group = { accountHeader = true, groupKey = groupKey, label = label, count = 0, items = {},
				collapsed = collapsed and collapsed[groupKey] or false }
			groups[groupKey] = group
			order[#order + 1] = group
		end
		item.accountIndent = ACCOUNT_INDENT
		group.items[#group.items + 1] = item
		if not counted[item.key] then
			counted[item.key] = true
			group.count = group.count + 1
		end
	end
	SortAccountGroups(order)
	local result = {}
	for _, group in ipairs(order) do
		result[#result + 1] = group
		if not group.collapsed then
			for _, item in ipairs(group.items) do
				result[#result + 1] = item
			end
		end
	end
	return result
end

-- Texte et infobulle d'un en-tête de P.GroupItemsByAccount.
function P.AccountHeaderText(data)
	return string.format("|cffffd200%s %s|r |cff999999(%d)|r", data.collapsed and "+" or "-", data.label, data.count)
end

function P.AccountHeaderTooltip(data)
	return { data.label, data.collapsed and L["Clic : déplier"] or L["Clic : replier"] }
end

-- Case « (x par compte) » après le texte de la ligne d'en-tête d'un tableau (row.text). spec = {
-- checked, onToggle(coché), room = largeur libre pour le nom et la case (nil : sans limite ; trop
-- étroite : case seule, sans « par compte ») } ; nil : case masquée (lignes recyclées).
function P.UpdateAccountCheck(row, spec)
	local check = row.accountCheck
	if not spec then
		if check then
			check:Hide()
		end
		return
	end
	if not check then
		check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
		check:SetSize(18, 18)
		check.open = check:CreateFontString(nil, "OVERLAY", P.Font("GameFontDisableSmall"))
		check.open:SetPoint("RIGHT", check, "LEFT", 0, 0)
		check.open:SetText("(")
		check.label = check:CreateFontString(nil, "OVERLAY", P.Font("GameFontDisableSmall"))
		check.label:SetPoint("LEFT", check, "RIGHT", 0, 0)
		check:SetScript("OnClick", function(self)
			self.onToggle(self:GetChecked() and true or false)
		end)
		check:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(L["Regrouper par compte"])
			GameTooltip:AddLine(L["Range les personnages sous un en-tête par compte WoW, repliable d'un clic. Les comptes "
				.. "sont ceux que vous avez nommés dans la fenêtre Polypode (Alt + clic sur un personnage)."], 1, 1, 1)
			P.ShowTooltip()
		end)
		check:SetScript("OnLeave", GameTooltip_Hide)
		if P.SkinCheckBox then
			P.SkinCheckBox(check)
		end
		row.accountCheck = check
	end
	check.onToggle = spec.onToggle
	check:SetChecked(spec.checked and true or false)
	local text = row.text
	local left = 4 + math.ceil(text.GetUnboundedStringWidth and text:GetUnboundedStringWidth() or text:GetStringWidth()) + 10
	check.label:SetText(L["par compte"] .. ")")
	local labelWidth = math.ceil(check.label:GetStringWidth())
	if spec.room and left + 18 + labelWidth > spec.room then
		check.label:SetText(")")
		labelWidth = math.ceil(check.label:GetStringWidth())
	end
	check:SetHitRectInsets(-6, -labelWidth, 0, 0) -- le texte se clique aussi
	check:SetFrameLevel(row:GetFrameLevel() + 3)
	check:ClearAllPoints()
	check:SetPoint("LEFT", row, "LEFT", left, 0)
	check:Show()
end

-- Vrai si le personnage est connecté : soi-même, un Polypode annoncé pendant la session
-- (P.IsCharacterOnline), ou un membre connecté de notre groupe (même sans Polypode).
local function IsConnected(key)
	if key == P.GetCharKey() or P.IsCharacterOnline(key) then
		return true
	end
	local entry = P.GetCharacter(key)
	if entry and entry.name then
		local unit = P.FindGroupUnit(key)
		if unit then
			local connected = UnitIsConnected(unit)
			return not (issecretvalue and issecretvalue(connected)) and connected == true
		end
	end
	return false
end

-- Lignes d'infobulle d'un personnage : nom, rappels des clics (hints), puis ses équipes
-- (l'équipe sélectionnée en vert, « (leader) » là où il est leader).
local function CharacterTooltip(key, hints)
	local lines = { P.GetDisplayName(key, true) }
	for _, hint in ipairs(hints) do
		lines[#lines + 1] = hint
	end
	lines[#lines + 1] = " "

	local teams = P.GetCharacterTeams(key)
	if #teams == 0 then
		lines[#lines + 1] = "|cff999999" .. L["Dans aucune équipe"] .. "|r"
	else
		lines[#lines + 1] = "|cffffd200" .. L["Équipes :"] .. "|r"
		for _, name in ipairs(teams) do
			local line = name
			if name == selectedTeam then
				line = "|cff00ff00" .. name .. "|r"
			end
			if P.GetTeamLeader(name) == key then
				line = line .. " |cffffd200" .. L["(leader)"] .. "|r"
			end
			lines[#lines + 1] = "  " .. line
		end
	end
	return lines
end

-- Partagé avec la barre flottante d'équipe (UI_TeamBar.lua).
P.CharacterTooltip = CharacterTooltip

-- Raison pour laquelle le bouton « Inviter l'équipe » est inactif, ou nil s'il est actif
-- (règle commune avec le raccourci clavier, cf. P.GetInviteBlockedReason).
local function InviteBlockedReason()
	return P.GetInviteBlockedReason(selectedTeam)
end

-- "Nom-Royaume" coloré selon la classe, puis classe localisée et niveau en gris.
-- teamName (facultatif) : affichage dans une équipe, [leader] marque le leader de cette équipe.
local function FormatCharacter(data, teamName)
	local key = data.key
	local entry = P.db.roster[key] or {}
	local label = P.GetDisplayName(key, true)
	local color = entry.class and C_ClassColor and C_ClassColor.GetClassColor(entry.class)
	if color then
		label = color:WrapTextInColorCode(label)
	end

	local details = {}
	if entry.class then
		details[#details + 1] = LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[entry.class] or entry.class
	end
	if entry.level then
		details[#details + 1] = L["niv. %s"]:format(entry.level)
	end
	if #details > 0 then
		label = label .. " |cff999999" .. table.concat(details, " ") .. "|r"
	end

	if key == P.GetCharKey() then
		label = label .. " |cff999999" .. L["(vous)"] .. "|r"
	end
	if teamName and P.GetTeamLeader(teamName) == key then
		label = label .. " |cffffd200" .. L["[leader]"] .. "|r"
	end
	return label
end

-- Partagés avec la barre flottante d'équipe (UI_TeamBar.lua).
P.SortedKeyItems = SortedKeyItems
P.FormatCharacter = FormatCharacter
-- Même règle « connecté » que « Personnages disponibles », pour les addons compagnons (Polypode Profil).
P.IsCharacterConnected = IsConnected

-- Champ de saisie du canal dédié (fenêtre principale et panneau d'options) : Entrée valide,
-- Échap annule, infobulle d'aide. Validation et synchro dans P.SetSyncChannel (Core.lua).
function P.SetupChannelInput(editBox)
	editBox:SetAutoFocus(false)
	editBox:SetMaxLetters(31)
	-- Enregistre la saisie si elle a changé ; renvoie faux (message rouge) si elle est invalide.
	local function Submit(self)
		if strtrim(self:GetText() or "") == P.GetSyncChannelName() then
			return true
		end
		local ok, err = P.SetSyncChannel(self:GetText())
		if not ok then
			UIErrorsFrame:AddMessage(err, 1, 0.1, 0.1)
			return false
		end
		local name = P.GetSyncChannelName()
		UIErrorsFrame:AddMessage(name == "" and L["Canal dédié désactivé."]
			or L["Canal dédié : %s."]:format(name), 1, 0.82, 0)
		P.RefreshUI()
		return true
	end
	editBox:SetScript("OnEnterPressed", function(self)
		if Submit(self) then
			self:ClearFocus()
		end
	end)
	-- Clic ailleurs (2.37.1) : la saisie est enregistrée aussi, sinon elle était perdue sans
	-- message ; invalide, le champ reprend le canal enregistré.
	editBox:SetScript("OnEditFocusLost", function(self)
		if not Submit(self) then
			self:SetText(P.GetSyncChannelName())
		end
	end)
	editBox:SetScript("OnEscapePressed", function(self)
		self:SetText(P.GetSyncChannelName())
		self:ClearFocus()
	end)
	editBox:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(L["Canal dédié (optionnel)"])
		GameTooltip:AddLine(L["Le plus simple : grouper vos personnages à la première connexion. "
			.. "Vos Polypode se trouvent alors par le groupe (ou par une guilde commune), sans "
			.. "rien régler ici."], 1, 1, 1)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Le canal dédié sert dans les autres cas : plusieurs comptes WoW ou "
			.. "Battle.net, personnages sans guilde commune, pas encore groupés. C'est un canal de "
			.. "discussion commun à vos comptes, rejoint automatiquement et invisible dans le chat, "
			.. "où vos Polypode se trouvent dès la connexion."], 1, 1, 1)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Entrée (ou clic ailleurs) pour valider, vide pour désactiver. Partagé "
			.. "avec vos autres Polypode connectés du même compte Battle.net."], 0.8, 0.8, 0.8)
		P.ShowTooltip()
	end)
	editBox:SetScript("OnLeave", GameTooltip_Hide)
end

-- BOUTONS DE LA BARRE DE TITRE DES ADDONS COMPAGNONS (Polypode Photo, Polypode Quêtes) :
-- empilés de droite à gauche depuis la croix, dans l'ordre de leurs demandes ; ceux demandés avec
-- spec.left (Grille de Polypode Suivi) vont à gauche du titre, de gauche à droite après la case
-- « Solo ». Créés dès que la fenêtre existe (P.BuildUI la construit à la première ouverture).
local titleButtonSpecs, titleButtons = {}, {}

-- Vrai si le bouton d'un compagnon est affiché : spec.hideInSolo le masque en mode solo
-- (Polypode Quêtes, sans objet sans équipe).
function P.IsTitleButtonShown(spec)
	return not (spec.hideInSolo and P.IsSoloMode())
end

-- Boutons de compagnons masqués dans la barre d'équipe : [spec.moduleKey] = true (par personnage,
-- cases du panneau d'options).
function P.GetHiddenModuleButtons()
	P.charDb.teamBar.hiddenModules = P.charDb.teamBar.hiddenModules or {}
	return P.charDb.teamBar.hiddenModules
end

-- Vrai si le bouton du compagnon est affiché dans la colonne de la barre d'équipe.
function P.IsModuleButtonShown(spec)
	return P.IsTitleButtonShown(spec) and not P.GetHiddenModuleButtons()[spec.moduleKey]
end

-- Boutons de compagnons masqués dans la barre de titre de la fenêtre principale :
-- [spec.moduleKey] = true (par personnage, cases du panneau d'options).
function P.GetHiddenWindowButtons()
	P.charDb.hiddenTitleButtons = P.charDb.hiddenTitleButtons or {}
	return P.charDb.hiddenTitleButtons
end

-- Vrai si le bouton du compagnon est affiché dans la barre de titre de la fenêtre principale.
function P.IsWindowButtonShown(spec)
	return P.IsTitleButtonShown(spec) and not P.GetHiddenWindowButtons()[spec.moduleKey]
end

-- ORDRE DES BOUTONS (options, par personnage) : listes de clés (spec.moduleKey), une pour la
-- fenêtre, une pour la barre d'équipe. Ordre affiché = de gauche à droite (de haut en bas pour
-- une colonne) ; liste vide (rien changé) : ordre par défaut (DEFAULT_BUTTON_ORDER) ; un bouton
-- absent de la liste (compagnon installé depuis) vient à la suite.
function P.GetWindowButtonOrder()
	P.charDb.windowButtonOrder = P.charDb.windowButtonOrder or {}
	return P.charDb.windowButtonOrder
end

function P.GetModuleButtonOrder()
	P.charDb.teamBar.moduleOrder = P.charDb.teamBar.moduleOrder or {}
	return P.charDb.teamBar.moduleOrder
end

-- Ordre par défaut, celui du schéma « vue générale » (Publication) : gestion (Data, Histoire,
-- Suivi et sa Grille), outils (Profil, Téléports), divers (Photo, Map).
local DEFAULT_BUTTON_ORDER = {
	"Polypode_Data", "Polypode_Histoire", "Polypode_Suivi", "Polypode_Suivi2",
	"Polypode_Profil", "Polypode_Teleport", "Polypode_Photo", "Polypode_Map",
}
local defaultRank = {}
for index, key in ipairs(DEFAULT_BUTTON_ORDER) do
	defaultRank[key] = index
end

-- Specs des boutons dans l'ordre de la liste order ; ceux qui n'y sont pas ensuite, dans l'ordre
-- par défaut, puis dans l'ordre des demandes (compagnon inconnu de DEFAULT_BUTTON_ORDER).
function P.OrderedButtonSpecs(order)
	local rank = {}
	for index, key in ipairs(order) do
		rank[key] = index
	end
	local items = {}
	for index, spec in ipairs(titleButtonSpecs) do
		items[#items + 1] = { spec = spec, index = index, rank = rank[spec.moduleKey],
			default = defaultRank[spec.moduleKey] }
	end
	table.sort(items, function(a, b)
		if a.rank and b.rank then
			return a.rank < b.rank
		elseif a.rank or b.rank then
			return a.rank ~= nil
		elseif a.default and b.default then
			return a.default < b.default
		elseif a.default or b.default then
			return a.default ~= nil
		end
		return a.index < b.index
	end)
	local specs = {}
	for _, item in ipairs(items) do
		specs[#specs + 1] = item.spec
	end
	return specs
end

-- Déplace le bouton key d'un rang (delta = -1 : avant, 1 : après) dans la liste order, réécrite
-- en entier (tous les boutons connus) pour rester complète.
function P.MoveButtonInOrder(order, key, delta)
	local specs = P.OrderedButtonSpecs(order)
	wipe(order)
	for index, spec in ipairs(specs) do
		order[index] = spec.moduleKey
	end
	for index, current in ipairs(order) do
		if current == key then
			local target = index + delta
			if order[target] then
				order[index], order[target] = order[target], order[index]
			end
			return
		end
	end
end

-- VOYANT DE SYNCHRO (barre de titre, après « Solo », avant les boutons de gauche des modules) :
-- vert « À jour », orange « Synchro » (messages en file ou reçus depuis moins de
-- SYNC_QUIET secondes), gris « Seul » (aucun autre client vu). Le client qui reçoit ne sait pas
-- combien de messages restent à venir : « À jour » veut dire « rien ne bouge ». Rafraîchi par
-- un ticker tant que la fenêtre est ouverte ; clic : P.FindPeers.
local SYNC_QUIET = 3 -- secondes sans message reçu ni envoyé
local SYNC_TICK = 0.5
local SYNC_ICONS = {
	busy = "Interface\\COMMON\\Indicator-Yellow",
	ok = "Interface\\COMMON\\Indicator-Green",
	alone = "Interface\\COMMON\\Indicator-Gray",
}

local function SyncState(status)
	local now = GetTime()
	if status.core + status.bulk > 0 or (status.lastReceived > 0 and now - status.lastReceived < SYNC_QUIET)
		or (status.lastSent > 0 and now - status.lastSent < SYNC_QUIET) then
		return "busy"
	end
	return #status.peers > 0 and "ok" or "alone"
end

local SYNC_LABELS = { busy = L["Synchro"], ok = L["À jour"], alone = L["Seul"] }

local function Ago(seconds)
	seconds = math.floor(seconds)
	if seconds < 60 then
		return L["il y a %d s"]:format(seconds)
	end
	return L["il y a %d min"]:format(math.floor(seconds / 60))
end

local function RefreshSyncStatus()
	local indicator = ui.syncStatus
	if not indicator or not P.GetSyncStatus then
		return
	end
	local state = SyncState(P.GetSyncStatus())
	indicator.icon:SetTexture(SYNC_ICONS[state])
	indicator.text:SetText(SYNC_LABELS[state])
	indicator:SetWidth(16 + indicator.text:GetStringWidth())
	if GameTooltip:IsOwned(indicator) and indicator:GetScript("OnEnter") then
		indicator:GetScript("OnEnter")(indicator)
	end
end

local function SyncTooltip(self)
	local status = P.GetSyncStatus()
	local state = SyncState(status)
	local now = GetTime()
	GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
	GameTooltip:AddLine(L["Synchronisation"])
	if state == "busy" then
		GameTooltip:AddLine(L["Échanges en cours avec les autres clients Polypode."], 1, 0.82, 0)
	elseif state == "ok" then
		GameTooltip:AddLine(L["À jour : plus rien n'est envoyé ni reçu."], 0.3, 1, 0.3)
	else
		GameTooltip:AddLine(L["Aucun autre client Polypode trouvé pour l'instant."], 0.7, 0.7, 0.7)
	end
	GameTooltip:AddDoubleLine(L["À envoyer (équipes, personnages)"], tostring(status.core), 0.8, 0.8, 0.8, 1, 1, 1)
	GameTooltip:AddDoubleLine(L["À envoyer (modules)"], tostring(status.bulk), 0.8, 0.8, 0.8, 1, 1, 1)
	GameTooltip:AddDoubleLine(L["Dernier message reçu"],
		status.lastReceived > 0 and Ago(now - status.lastReceived) or L["aucun"], 0.8, 0.8, 0.8, 1, 1, 1)
	GameTooltip:AddLine(L["Clients connectés vus : %d"]:format(#status.peers), 0.8, 0.8, 0.8)
	for i, name in ipairs(status.peers) do
		if i > 8 then
			GameTooltip:AddLine(L["et %d autre(s)"]:format(#status.peers - 8), 1, 1, 1)
			break
		end
		GameTooltip:AddLine("  " .. name, 1, 1, 1)
	end
	if state == "alone" then
		GameTooltip:AddLine(L["Polypode chuchote aussi aux personnages connus de vos comptes pas encore vus "
			.. "connectés, à la connexion et à l'ouverture de cette fenêtre (une fois par minute). "
			.. "Un canal dédié commun les trouve toujours."], 0.7, 0.7, 0.7)
	end
	GameTooltip:AddLine(L["Clic : chercher les autres clients maintenant."], 1, 1, 1)
	P.ShowTooltip()
end

-- ATTENTE SUR LES ICÔNES POLYPODE (minimap, barre flottante) : roue qui tourne pendant un échange
-- soutenu avec les autres clients (connexion, /reload, envoi des réglages). Quelques messages isolés
-- (état d'un membre, action du leader) ne l'affichent pas.
local SPIN_START = 5 -- messages en file, ou passés pendant la fenêtre de mesure, pour l'afficher
local SPIN_KEEP = 2 -- messages passés pendant cette fenêtre pour la garder, file vide
local SPIN_TICKS = 4 -- fenêtre de mesure : 4 x SYNC_TICK = 2 s
local spinners = {} -- { spinner, button }
local totals = {} -- totaux des derniers relevés, du plus ancien au plus récent
local spinning = false

local function UpdateSpinners()
	local pending, total = P.GetSyncActivity()
	totals[#totals + 1] = total
	if #totals > SPIN_TICKS + 1 then
		table.remove(totals, 1)
	end
	local was = spinning
	spinning = pending >= (spinning and 1 or SPIN_START) or total - totals[1] >= (spinning and SPIN_KEEP or SPIN_START)
	for _, item in ipairs(spinners) do
		if spinning ~= was then
			item.spinner:SetShown(spinning)
		end
		-- Infobulle ouverte sur l'icône : compte à jour.
		if (spinning or was) and GameTooltip:IsOwned(item.button) and item.button:IsMouseOver() then
			item.button:GetScript("OnEnter")(item.button)
		end
	end
end

-- Pose l'attente par-dessus icon (région du bouton button), sans gêner ses clics.
function P.AddSyncSpinner(button, icon)
	local spinner = CreateFrame("Frame", nil, button, "LoadingSpinnerTemplate")
	spinner:ClearAllPoints()
	spinner:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
	spinner:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)
	spinner:SetFrameLevel(button:GetFrameLevel() + 5)
	spinner:EnableMouse(false)
	spinner:SetShown(spinning)
	spinners[#spinners + 1] = { spinner = spinner, button = button }
	if #spinners == 1 then
		C_Timer.NewTicker(SYNC_TICK, UpdateSpinners)
	end
end

-- Lignes de l'infobulle de ces icônes, pendant un échange.
function P.AddSyncTooltipLines()
	if not spinning then
		return
	end
	GameTooltip:AddLine(L["Échanges en cours avec les autres clients Polypode."], 1, 0.82, 0)
	local pending = P.GetSyncActivity()
	if pending > 0 then
		GameTooltip:AddLine(L["Messages à envoyer : %d"]:format(pending), 0.8, 0.8, 0.8)
	end
end

local function BuildSyncStatus(f, anchor)
	local indicator = CreateFrame("Button", nil, f)
	indicator:SetSize(60, 20)
	indicator:SetPoint("LEFT", anchor, "RIGHT", 10, 0)
	indicator.icon = indicator:CreateTexture(nil, "ARTWORK")
	indicator.icon:SetSize(12, 12)
	indicator.icon:SetPoint("LEFT")
	indicator.text = indicator:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormalSmall"))
	indicator.text:SetPoint("LEFT", indicator.icon, "RIGHT", 3, 0)
	indicator:SetScript("OnEnter", SyncTooltip)
	indicator:SetScript("OnLeave", GameTooltip_Hide)
	indicator:SetScript("OnClick", function()
		if P.FindPeers then
			P.FindPeers()
		end
		RefreshSyncStatus()
	end)
	ui.syncStatus = indicator
	-- Ticker tant que la fenêtre est ouverte ; découverte à l'ouverture (Sync.lua, limitée).
	f:HookScript("OnShow", function()
		if P.DiscoverPeers then
			P.DiscoverPeers()
		end
		RefreshSyncStatus()
		if not indicator.ticker then
			indicator.ticker = C_Timer.NewTicker(SYNC_TICK, RefreshSyncStatus)
		end
	end)
	f:HookScript("OnHide", function()
		if indicator.ticker then
			indicator.ticker:Cancel()
			indicator.ticker = nil
		end
	end)
	RefreshSyncStatus()
end

-- Côté du bouton dans la barre de titre : à gauche du titre (après « Solo ») ou à droite
-- (vers la croix). Choix des options (P.charDb.windowButtonSides[clé] = "left" / "right"),
-- sinon celui du compagnon (spec.left).
function P.IsWindowButtonLeft(spec)
	local side = P.charDb.windowButtonSides and P.charDb.windowButtonSides[spec.moduleKey]
	if side then
		return side == "left"
	end
	return spec.left == true
end

function P.SetWindowButtonSide(key, left)
	P.charDb.windowButtonSides = P.charDb.windowButtonSides or {}
	P.charDb.windowButtonSides[key] = left and "left" or "right"
end

local FitTitleBar -- largeur ajustée à la barre de titre (défini plus bas, après WidthKey)

-- Titre de la fenêtre : centré (ancre d'origine, posée par le skin), ou, boutons des modules en
-- colonne (P.IsWindowButtonColumn), juste après le voyant de synchro, pour que la fenêtre puisse
-- être étroite (un titre centré demande la même place des deux côtés).
local titlePoint

local function PlaceTitle(column)
	local title = ui.frame.TitleText
	if not titlePoint then
		titlePoint = { title:GetPoint(1) }
	end
	title:ClearAllPoints()
	local anchor = ui.syncStatus or ui.soloCheck
	if column and anchor then
		title:SetPoint("LEFT", anchor, "RIGHT", 12, 0)
	else
		title:SetPoint(unpack(titlePoint))
	end
end

-- Place les boutons affichés de droite à gauche depuis la croix (ceux de spec.left de gauche à
-- droite après le libellé « Solo »), sans trou pour les masqués (mode solo, ou décochés dans
-- les options : P.IsWindowButtonShown). Boutons en colonne (P.IsWindowButtonColumn) : tous
-- masqués, la colonne de UI_Docking.lua les remplace.
local function LayoutTitleButtons()
	local column = P.IsWindowButtonColumn and P.IsWindowButtonColumn()
	PlaceTitle(column)
	local previousLeft = ui.syncStatus
		or ui.soloCheck and (ui.soloCheck.Text or ui.soloCheck.text or ui.soloCheck)
	local leftGap = 10 -- après le libellé « Solo », puis 4 entre deux boutons
	local buttonBySpec = {}
	for index, button in ipairs(titleButtons) do
		buttonBySpec[titleButtonSpecs[index]] = button
		button:Hide()
	end
	-- Ordre choisi (P.GetWindowButtonOrder), de gauche à droite : ceux de gauche après « Solo »,
	-- ceux de droite finissant contre la croix (placés en partant de la fin).
	local rightSide = {}
	for _, spec in ipairs(P.OrderedButtonSpecs(P.GetWindowButtonOrder())) do
		local button = buttonBySpec[spec]
		if button and not column and P.IsWindowButtonShown(spec) then
			button:Show()
			button:ClearAllPoints()
			if P.IsWindowButtonLeft(spec) and previousLeft then
				button:SetPoint("LEFT", previousLeft, "RIGHT", leftGap, 0)
				previousLeft, leftGap = button, 4
			else
				rightSide[#rightSide + 1] = button
			end
		end
	end
	local previous = ui.closeButton
	for index = #rightSide, 1, -1 do
		rightSide[index]:SetPoint("RIGHT", previous, "LEFT", -4, 0)
		previous = rightSide[index]
	end
	if P.RefreshMainColumn then
		P.RefreshMainColumn()
	end
	FitTitleBar() -- boutons ajoutés, masqués ou changés de côté : la fenêtre suit si besoin
end

-- Replace les boutons des compagnons (choix changé dans les options), si la fenêtre existe.
function P.LayoutTitleButtons()
	if ui.frame then
		LayoutTitleButtons()
	end
end

local function CreateTitleButton(spec)
	local button = CreateFrame("Button", nil, ui.frame, "UIPanelButtonTemplate")
	button:SetSize(spec.width or 60, 20)
	button:SetText(spec.text)
	if spec.rightClick then
		button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	end
	button:SetScript("OnClick", spec.onClick)
	if spec.tooltip then
		button:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			for i, line in ipairs(P.TitleButtonTooltip(spec)) do
				if i == 1 then
					GameTooltip:AddLine(line)
				else
					GameTooltip:AddLine(line, 1, 1, 1)
				end
			end
			P.ShowTooltip()
		end)
		button:SetScript("OnLeave", GameTooltip_Hide)
	end
	if P.SkinButton then
		P.SkinButton(button)
	end
	titleButtons[#titleButtons + 1] = button
	LayoutTitleButtons()
	if spec.onCreate then
		spec.onCreate(button)
	end
end

-- Ajoute un bouton à la barre de titre de la fenêtre principale (point d'extension des addons
-- compagnons). spec = { text, width, onClick = fn(bouton, mouseButton), rightClick = clic droit
-- aussi, tooltip = { titre, lignes... }, onCreate = fn(bouton), hideInSolo = masqué en mode solo,
-- left = à gauche du titre, après la case « Solo » (2.5.0) }.
-- Clé stable d'un bouton de compagnon (choix des boutons de la barre d'équipe, gardé par
-- personnage) : spec.id, sinon le dossier de l'addon qui l'a demandé, lu dans la pile d'appel
-- (« Polypode_Suivi », puis « Polypode_Suivi2 » pour son deuxième bouton...). Le libellé, traduit,
-- ne convient pas.
local moduleKeyCount = {}
local function ModuleKey(spec)
	if spec.id then
		return spec.id
	end
	local addon = "?"
	for name in (debugstack and debugstack(3, 8, 0) or ""):gmatch("AddOns[/\\]([^/\\]+)[/\\]") do
		if name ~= "Polypode" then
			addon = name
			break
		end
	end
	moduleKeyCount[addon] = (moduleKeyCount[addon] or 0) + 1
	return moduleKeyCount[addon] == 1 and addon or (addon .. moduleKeyCount[addon])
end

function P.AddTitleButton(spec)
	spec.moduleKey = ModuleKey(spec)
	titleButtonSpecs[#titleButtonSpecs + 1] = spec
	if ui.frame then
		CreateTitleButton(spec)
	end
	if ui.teamBar and P.RefreshTeamBar then
		P.RefreshTeamBar() -- barre déjà construite : sa colonne des modules suit (UI_TeamBar.lua)
	end
end

-- Boutons des addons compagnons, dans l'ordre de leurs demandes (lecture seule) : repris par la
-- colonne des modules de la barre flottante d'équipe (UI_TeamBar.lua).
function P.GetTitleButtonSpecs()
	return titleButtonSpecs
end

-- MODE SOLO (P.charDb.soloMode, case « Solo » de la barre de titre et panneau d'options) : un
-- seul personnage joué. Les cadres « Équipes » et « Personnages de l'équipe » sont masqués,
-- « Personnages disponibles » prend toute la largeur de la fenêtre, un peu plus étroite (largeur
-- gardée à part, P.db.mainFrame.soloWidth). Le personnage joué se glisse hors de la liste pour
-- devenir la barre flottante (UI_TeamBar.lua), avec la colonne des modules.

-- Clés de P.db.mainFrame où se gardent la largeur et la hauteur de la fenêtre dans le mode
-- courant : deux tailles, solo et multi.
local function WidthKey()
	return P.IsSoloMode() and "soloWidth" or "width"
end

local function HeightKey()
	return P.IsSoloMode() and "soloHeight" or "height"
end

-- Largeur par défaut (double-clic sur la barre de titre) : plus étroite avec les boutons des
-- modules en colonne ; la fenêtre s'élargit de toute façon à ce que demande la barre de titre.
local COLUMN_DEFAULT_WIDTH = { width = 600, soloWidth = 500 } -- = P.defaults.mainFrame (Core.lua)
local TITLE_DEFAULT_WIDTH = { width = 720, soloWidth = 620 }

local function DefaultWidth(key)
	if P.IsWindowButtonColumn and P.IsWindowButtonColumn() then
		return COLUMN_DEFAULT_WIDTH[key]
	end
	return TITLE_DEFAULT_WIDTH[key]
end

-- LARGEUR AJUSTÉE À LA BARRE DE TITRE : Options, Canal, Solo, voyant et boutons de gauche,
-- titre centré, boutons de droite et croix doivent tenir sans se chevaucher. La fenêtre ouverte
-- s'élargit à ce qu'il faut (jamais rétrécie, bornée à l'écran) et garde cette largeur pour le
-- mode courant (ouverture, boutons changés, passage solo / multi). Exception, par mode : une
-- largeur rendue plus étroite à la poignée (P.db.mainFrame.narrowWidth[clé]) est respectée
-- jusqu'au double-clic sur la barre de titre ; élargie à la poignée, l'ajustement reprend.
local TITLE_GAP = 12 -- écart minimal entre le titre centré et les boutons de chaque côté

-- Largeur nécessaire, mesurée sur les éléments placés (nil si la fenêtre n'est pas encore placée).
local function TitleBarWidth()
	local f = ui.frame
	local frameLeft, frameRight = f:GetLeft(), f:GetRight()
	if not (frameLeft and frameRight) then
		return nil
	end
	local leftEnd, rightStart = frameLeft, ui.closeButton:GetLeft() or frameRight
	local soloLabel = ui.soloCheck.Text or ui.soloCheck.text
	local leftRegions = { ui.optionsButton, ui.channelInput, ui.soloCheck, soloLabel, ui.syncStatus,
		ui.syncStatus and ui.syncStatus.text }
	for index, button in ipairs(titleButtons) do
		if button:IsShown() then
			if P.IsWindowButtonLeft(titleButtonSpecs[index]) then
				leftRegions[#leftRegions + 1] = button
			else
				rightStart = math.min(rightStart, button:GetLeft() or rightStart)
			end
		end
	end
	for _, region in ipairs(leftRegions) do
		if region and region:IsShown() then
			leftEnd = math.max(leftEnd, region:GetRight() or leftEnd)
		end
	end
	if P.IsWindowButtonColumn and P.IsWindowButtonColumn() then
		-- Titre placé après les éléments de gauche (PlaceTitle), puis la croix.
		local titleRight = f.TitleText:GetRight()
		if not titleRight then
			return nil
		end
		return math.max(titleRight, leftEnd) - frameLeft + TITLE_GAP + frameRight - rightStart
	end
	local side = math.max(leftEnd - frameLeft, frameRight - rightStart)
	return 2 * (side + TITLE_GAP) + f.TitleText:GetStringWidth()
end

FitTitleBar = function()
	local f = ui.frame
	if not (f and f:IsShown()) then
		return
	end
	local key = WidthKey()
	if P.db.mainFrame.narrowWidth[key] then
		return -- plus étroite par choix de l'utilisateur, dans ce mode
	end
	local needed = TitleBarWidth()
	if not needed then
		return
	end
	needed = math.min(math.ceil(needed), UIParent:GetWidth() - 20)
	if needed <= f:GetWidth() + 0.5 then
		return
	end
	f:SetWidth(needed)
	P.db.mainFrame[key] = needed
	-- Élargie au-delà du bord droit de l'écran : ramenée dedans.
	local overflow = (f:GetRight() or 0) - UIParent:GetRight()
	if overflow > 0 then
		local left, top = f:GetLeft() - overflow, f:GetTop()
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", math.max(left, 0), top)
	end
end

-- POIGNÉE DE LA BARRE FLOTTANTE (lignes d'équipe ; ligne « (vous) » en mode solo, opts.handle de
-- CreateScrollList) : à tirer hors de la fenêtre, ou clic pour afficher / masquer la barre (souris
-- et manette). Bulle d'aide (HelpTip) sur la plus haute poignée visible tant que
-- P.charDb.barTipDone est faux (Core.lua), après le choix solo / multi ; le premier affichage de
-- la barre (glisser ou clic) ou la croix de la bulle la retirent pour de bon.
local barTipHandle -- poignée où pointe la bulle affichée

local function BarTipText()
	return L["Tirez cette poignée hors de la fenêtre pour en faire une barre flottante, ou cliquez dessus."]
end

local function HideBarTip()
	if barTipHandle and ui.frame and HelpTip and HelpTip.Hide then
		HelpTip:Hide(ui.frame, BarTipText())
	end
	barTipHandle = nil
end

local function MarkBarLearned()
	P.charDb.barTipDone = true
	HideBarTip()
end

local function UpdateBarTip()
	if P.charDb.barTipDone ~= false or P.charDb.soloChosen == false
		or not (ui.frame and ui.frame:IsShown())
		or not (HelpTip and HelpTip.Show and HelpTip.Point and HelpTip.ButtonStyle) then
		HideBarTip()
		return
	end
	local panel = P.IsSoloMode() and ui.charPanel or ui.teamPanel
	local best
	if panel.scrollBox.ForEachFrame then
		panel.scrollBox:ForEachFrame(function(row)
			local handle = row.handle
			if handle and handle:IsVisible() and (not best or (handle:GetTop() or 0) > (best:GetTop() or 0)) then
				best = handle
			end
		end)
	end
	local text = BarTipText()
	if best and best == barTipHandle and HelpTip.IsShowing and HelpTip:IsShowing(ui.frame, text) then
		return -- déjà sur la bonne poignée
	end
	HideBarTip()
	if not best then
		return -- pas encore de poignée (aucune équipe)
	end
	barTipHandle = best
	pcall(HelpTip.Show, HelpTip, ui.frame, {
		text = text,
		buttonStyle = HelpTip.ButtonStyle.Close,
		targetPoint = HelpTip.Point.RightEdgeCenter,
		onAcknowledgeCallback = MarkBarLearned,
	}, best)
end

-- Après remplissage des listes : à l'image suivante, les lignes étant alors placées.
local function UpdateBarTipLater()
	if P.charDb.barTipDone == false then
		C_Timer.After(0, UpdateBarTip)
	end
end

-- Barre flottante d'une équipe sans glisser (poignée, menu manette) : la sélectionne et affiche sa
-- barre, ou masque la barre si c'est déjà la sienne qui est affichée.
local function ToggleTeamBarFor(teamName)
	MarkBarLearned()
	if teamName == selectedTeam and P.IsTeamBarShown() then
		P.SetTeamBarShown(false)
	else
		ChooseTeam(teamName)
		P.SetTeamBarShown(true)
	end
end

-- Équipe, en interface manette : sélection, barre flottante, renommage, suppression (confirmée).
local function ShowTeamMenu(owner, teamName)
	P.ContextMenu(owner, function(_, root)
		root:CreateTitle(teamName)
		if teamName == selectedTeam then
			root:CreateButton(L["Désélectionner"], function()
				ChooseTeam(nil)
			end)
		else
			root:CreateButton(L["Sélectionner l'équipe"], function()
				ChooseTeam(teamName)
			end)
		end
		local shownHere = teamName == selectedTeam and P.IsTeamBarShown()
		root:CreateButton(shownHere and L["Masquer la barre flottante"] or L["Afficher la barre flottante"],
			function()
				ToggleTeamBarFor(teamName)
			end)
		root:CreateButton(L["Renommer l'équipe..."], function()
			StaticPopup_Show(RENAME_POPUP, teamName, nil, teamName)
		end)
		root:CreateButton(L["Supprimer l'équipe..."], function()
			StaticPopup_Show(DELETE_TEAM_POPUP, teamName, nil, teamName)
		end)
	end)
end

-- CHOIX SOLO / MULTI au premier lancement sur un personnage (P.charDb.soloChosen faux, Core.lua) :
-- bulle d'aide de Blizzard (HelpTip, testée avant usage) pointée sur la case « Solo » et halo qui
-- pulse autour d'elle, à chaque ouverture de la fenêtre tant que le choix n'est pas fait. Cocher ou
-- décocher la case (ou l'option du panneau) ou fermer la bulle par sa croix fait le choix.
local function SoloTipText()
	return L["Un seul personnage ? Cochez « Solo » (Monopode). Plusieurs personnages en multibox : "
		.. "laissez la case vide et fermez cette bulle. Réglage propre à ce personnage."]
end

local function MarkSoloChosen()
	P.charDb.soloChosen = true
	local glow = ui.soloCheck and ui.soloCheck.choiceGlow
	if glow then
		glow.pulse:Stop()
		glow:Hide()
	end
	if ui.frame and HelpTip and HelpTip.Hide then
		HelpTip:Hide(ui.frame, SoloTipText())
	end
	UpdateBarTipLater() -- étape suivante : la poignée de la barre flottante
end

local function ShowSoloChoice()
	if P.charDb.soloChosen ~= false or not (ui.frame and ui.frame:IsShown()) then
		return
	end
	local glow = ui.soloCheck.choiceGlow
	glow:Show()
	glow.pulse:Play()
	if not (HelpTip and HelpTip.Show and HelpTip.Point and HelpTip.ButtonStyle) then
		return -- pas de bulle de Blizzard : le halo seul signale la case
	end
	local text = SoloTipText()
	if HelpTip.IsShowing and HelpTip:IsShowing(ui.frame, text) then
		return
	end
	pcall(HelpTip.Show, HelpTip, ui.frame, {
		text = text,
		buttonStyle = HelpTip.ButtonStyle.Close,
		targetPoint = HelpTip.Point.BottomEdgeCenter,
		onAcknowledgeCallback = MarkSoloChosen, -- croix de la bulle (pas sa disparition avec la fenêtre)
	}, ui.soloCheck)
end

-- Halo de la case « Solo » (posé après le skin), affiché par ShowSoloChoice.
local function BuildSoloGlow(soloCheck)
	local glow = soloCheck:CreateTexture(nil, "OVERLAY")
	glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
	glow:SetBlendMode("ADD")
	glow:SetVertexColor(1, 0.82, 0)
	glow:SetSize(44, 44)
	glow:SetPoint("CENTER")
	glow:Hide()
	local pulse = glow:CreateAnimationGroup()
	pulse:SetLooping("BOUNCE")
	local fade = pulse:CreateAnimation("Alpha")
	fade:SetFromAlpha(0.2)
	fade:SetToAlpha(1)
	fade:SetDuration(0.7)
	glow.pulse = pulse
	soloCheck.choiceGlow = glow
end

-- Largeur des cadres : un tiers chacun, ou toute la largeur pour le seul cadre du mode solo.
local function LayoutPanels()
	local f = ui.frame
	if P.IsSoloMode() then
		ui.charPanel:SetWidth(math.max(f:GetWidth() - 2 * PANEL_MARGIN, 1))
		return
	end
	local width = (f:GetWidth() - 2 * PANEL_MARGIN - 2 * PANEL_GAP) / 3
	width = math.max(width, 1)
	ui.charPanel:SetWidth(width)
	ui.teamPanel:SetWidth(width)
end

-- Applique le mode courant à la fenêtre : cadres d'équipe, largeur, boutons des compagnons.
local function ApplySoloLayout()
	local solo = P.IsSoloMode()
	ui.frame.TitleText:SetText(solo and "Monopode" or "Polypode") -- un seul personnage : « Monopode »
	ui.teamPanel:SetShown(not solo)
	ui.memberPanel:SetShown(not solo)
	-- « Ajouter la cible » sert à composer des équipes : masqué en mode solo, la liste remonte.
	ui.addTargetButton:SetShown(not solo)
	ui.charPanel.SetListTop(solo and HEADER_HEIGHT or HEADER_HEIGHT + INPUT_HEIGHT)
	ui.frame:SetSize(math.max(P.db.mainFrame[WidthKey()] or P.db.mainFrame.width, MIN_WIDTH),
		math.max(P.db.mainFrame[HeightKey()] or P.db.mainFrame.height, MIN_HEIGHT))
	LayoutPanels()
	LayoutTitleButtons() -- ajuste aussi la largeur à la barre de titre (FitTitleBar)
	-- Boutons tout juste affichés ou masqués : leurs positions ne sont connues qu'à l'image
	-- suivante, la largeur est alors mesurée de nouveau.
	C_Timer.After(0, FitTitleBar)
end

-- Boutons des modules en colonne sur le côté de la fenêtre Polypode (vrai) ou dans sa barre de
-- titre (faux), pour tout le compte : largeurs par défaut du nouveau choix (solo et multi), largeurs
-- rétrécies à la poignée oubliées.
function P.SetWindowButtonColumn(value)
	P.db.windowButtonColumn = value and true or false
	for _, key in ipairs({ "width", "soloWidth" }) do
		P.db.mainFrame[key] = DefaultWidth(key)
		P.db.mainFrame.narrowWidth[key] = nil
	end
	if ui.frame then
		ApplySoloLayout() -- taille, cadres, boutons, colonne et titre
	end
end

-- Active / désactive le mode solo pour ce personnage (case de la fenêtre et panneau d'options).
function P.SetSoloMode(enabled)
	P.charDb.soloMode = enabled and true or false
	MarkSoloChosen() -- choix du premier lancement fait (bulle et halo retirés)
	if ui.frame then
		ApplySoloLayout()
	end
	P.RefreshUI() -- barre flottante, compagnons (Suivi, Quêtes) et case « Solo »
end

function P.BuildUI()
	if ui.frame then
		return
	end

	local f = CreateFrame("Frame", "PolypodeMainFrame", UIParent, "BackdropTemplate")
	f:SetSize(P.db.mainFrame.width, P.db.mainFrame.height)
	f:SetPoint("CENTER")
	-- Devant les barres d'action et la plupart des informations (strate MEDIUM par défaut),
	-- derrière les fenêtres des addons compagnons (DIALOG), ouvertes depuis celle-ci.
	f:SetFrameStrata("HIGH")
	f:SetToplevel(true)
	f:SetMovable(true)
	f:SetResizable(true)
	f:SetResizeBounds(MIN_WIDTH, MIN_HEIGHT)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	f:SetBackdrop({
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	f:SetBackdropColor(0, 0, 0, 0.85)
	f:Hide()

	local title = f:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormalLarge"))
	title:SetPoint("TOP", 0, -14)
	title:SetText("Polypode")
	f.TitleText = title -- repositionné par UI_Skin.lua selon le skin

	local closeBtn = CreateFrame("Button", nil, f, "UIPanelCloseButton")
	closeBtn:SetPoint("TOPRIGHT", -4, -4)
	f.CloseButton = closeBtn -- nom attendu par les skins ElvUI/EllesmereUI

	-- Bouton Options (barre de titre, à gauche) : ouvre Options > AddOns > Polypode.
	local optionsBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
	optionsBtn:SetSize(70, 20)
	optionsBtn:SetPoint("TOPLEFT", 6, -3)
	optionsBtn:SetText(L["Options"])
	optionsBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	optionsBtn:SetScript("OnClick", function(_, mouseButton)
		if mouseButton == "RightButton" then
			P.OpenKeybindings()
		else
			P.OpenOptions()
		end
	end)
	optionsBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Options"])
		GameTooltip:AddLine(L["Clic gauche : options de Polypode (Options > AddOns > Polypode)."], 1, 1, 1)
		GameTooltip:AddLine(L["Clic droit : raccourcis clavier de Polypode."], 1, 1, 1)
		P.ShowTooltip()
	end)
	optionsBtn:SetScript("OnLeave", GameTooltip_Hide)

	-- Canal dédié (barre de titre, à droite de Options) : validé par Entrée, Échap annule.
	local channelLabel = f:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormalSmall"))
	channelLabel:SetPoint("LEFT", optionsBtn, "RIGHT", 10, 0)
	channelLabel:SetText(L["Canal :"])

	local channelInput = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
	channelInput:SetSize(110, 18)
	channelInput:SetPoint("LEFT", channelLabel, "RIGHT", 8, 0) -- 8 : l'art du template déborde à gauche
	P.SetupChannelInput(channelInput)

	-- Mode solo (à droite du canal), même réglage que la première case du panneau d'options.
	local soloCheck = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
	soloCheck:SetSize(22, 22)
	soloCheck:SetPoint("LEFT", channelInput, "RIGHT", 6, 0)
	local soloText = soloCheck.Text or soloCheck.text
	if soloText then
		soloText:SetFontObject(P.Font("GameFontNormalSmall"))
		soloText:SetText("|cffff4040" .. L["Solo"] .. "|r")
	end
	soloCheck:SetScript("OnClick", function(self)
		P.SetSoloMode(self:GetChecked())
	end)
	soloCheck:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(L["Mode solo"])
		GameTooltip:AddLine(L["Pour jouer un seul personnage : la fenêtre ne garde que « Personnages "
			.. "disponibles », sans les équipes. Glissez votre personnage hors de la liste pour en "
			.. "faire une barre flottante, avec les boutons des modules."], 1, 1, 1)
		GameTooltip:AddLine(L["Réglage propre à ce personnage (aussi dans les options)."], 0.8, 0.8, 0.8)
		P.ShowTooltip()
	end)
	soloCheck:SetScript("OnLeave", GameTooltip_Hide)

	-- Poignée de redimensionnement (coin bas-droit), au-dessus des cadres intérieurs.
	local grip = CreateFrame("Button", nil, f)
	grip:SetSize(16, 16)
	grip:SetPoint("BOTTOMRIGHT", -2, 2)
	grip:SetFrameLevel(f:GetFrameLevel() + 10)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetScript("OnMouseDown", function()
		f:StartSizing("BOTTOMRIGHT")
	end)
	grip:SetScript("OnMouseUp", function()
		f:StopMovingOrSizing()
		local key = WidthKey()
		P.db.mainFrame[key], P.db.mainFrame[HeightKey()] = f:GetSize() -- taille du mode courant
		-- Plus étroite que la barre de titre : choix gardé pour ce mode ; sinon ajustement automatique.
		local needed = TitleBarWidth()
		P.db.mainFrame.narrowWidth[key] = needed and f:GetWidth() + 0.5 < math.ceil(needed) or nil
	end)

	-- Double-clic sur la barre de titre : taille par défaut (largeur du mode courant, solo ou non),
	-- élargie si besoin pour toute la barre de titre.
	P.EnableTitleDoubleClick(f, function()
		local key, heightKey = WidthKey(), HeightKey()
		P.db.mainFrame[key] = DefaultWidth(key)
		P.db.mainFrame[heightKey] = P.defaults.mainFrame[heightKey]
		P.db.mainFrame.narrowWidth[key] = nil -- de nouveau ajustée à la barre de titre
		f:SetSize(P.db.mainFrame[key], P.db.mainFrame[heightKey])
		FitTitleBar()
	end)

	-- Trois cadres côte à côte, chacun sur un tiers de la largeur : les deux premiers
	-- reçoivent leur largeur au redimensionnement, le dernier s'étire jusqu'au bord droit.
	-- 1. Personnages disponibles (roster alimenté par la sync).
	local charPanel = CreatePanel(f, L["Personnages disponibles"])
	charPanel:SetPoint("TOPLEFT", PANEL_MARGIN, PANEL_TOP)
	charPanel:SetPoint("BOTTOMLEFT", PANEL_MARGIN, PANEL_MARGIN)

	-- « Tout replier » / « Tout déplier » les comptes, à droite du titre (affiché seulement avec
	-- l'option « regrouper par compte », cf. RefreshUI).
	local collapseAllBtn = CreateFrame("Button", nil, charPanel, "UIPanelButtonTemplate")
	collapseAllBtn:SetSize(90, 18)
	collapseAllBtn:SetPoint("TOPRIGHT", -6, -4)
	collapseAllBtn:SetText(L["Tout replier"])
	collapseAllBtn:SetScript("OnClick", function()
		local collapsed = P.charDb.collapsedAccounts
		if AllAccountsCollapsed() then
			wipe(collapsed)
		else
			for _, groupKey in ipairs(accountGroupKeys) do
				collapsed[groupKey] = true
			end
		end
		P.RefreshUI()
	end)
	collapseAllBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Tout replier / déplier"])
		GameTooltip:AddLine(L["Replie tous les comptes pour ne voir que leurs en-têtes, ou les déplie tous."],
			1, 1, 1)
		P.ShowTooltip()
	end)
	collapseAllBtn:SetScript("OnLeave", GameTooltip_Hide)
	collapseAllBtn:Hide()

	-- « En Jeu » : filtre d'affichage, seulement les personnages connectés. À gauche de « Tout
	-- replier » (ou à sa place s'il est masqué), placé par RefreshUI ; voile bleu quand actif.
	local inGameBtn = CreateFrame("Button", nil, charPanel, "UIPanelButtonTemplate")
	inGameBtn:SetSize(60, 18)
	inGameBtn:SetText(L["En Jeu"])
	inGameBtn:SetScript("OnClick", function()
		P.charDb.inGameOnly[InGameModeKey()] = not IsInGameOnly()
		P.RefreshUI()
	end)
	inGameBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["En Jeu"])
		GameTooltip:AddLine(L["N'affiche que les personnages connectés (filtre d'affichage seulement)."],
			1, 1, 1)
		GameTooltip:AddLine(L["Mémorisé à part en mode solo (actif par défaut) et hors mode solo "
			.. "(inactif par défaut)."], 0.8, 0.8, 0.8)
		P.ShowTooltip()
	end)
	inGameBtn:SetScript("OnLeave", GameTooltip_Hide)

	-- « ? » (à gauche de « En Jeu », hors mode solo, placé par RefreshUI) : au survol, règles de
	-- remplissage de la liste (découvertes, rapprochements, connectés) et des sauvegardes à
	-- plusieurs comptes (avec ou sans jonctions).
	local helpBtn = CreateFrame("Button", nil, charPanel, "UIPanelButtonTemplate")
	helpBtn:SetSize(20, 18)
	helpBtn:SetText("?")
	helpBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Personnages disponibles : comment la liste se remplit"])
		local function Section(heading, lines)
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(heading, 1, 0.82, 0)
			for _, line in ipairs(lines) do
				GameTooltip:AddLine(line, 1, 1, 1)
			end
		end
		Section(L["Découverte"], {
			L["Votre personnage, à chaque connexion."],
			L["Vos autres personnages qui ont Polypode, dès qu'ils s'annoncent : sur le canal dédié s'il existe, "
				.. "sinon au raid, au groupe ou à la guilde, et chaque fois que le groupe s'agrandit. L'annonce "
				.. "est aussi chuchotée aux personnages connus de vos comptes pas encore vus connectés (à la "
				.. "connexion, à l'ouverture de cette fenêtre et au clic sur le voyant de synchro)."],
			L["Les autres comptes Battle.net que vous avez autorisés (demande au premier message sur le canal "
				.. "dédié)."],
			L["« Ajouter la cible » : le joueur ciblé, même sans Polypode."],
			L["« Importer des personnages » (options) : la liste de vos comptes Battle.net, préparée hors du jeu."],
			L["Ce que vos autres Polypode connectés ont ajouté, retiré ou modifié (personnages, équipes, "
				.. "comptes WoW)."],
		})
		Section(L["Rapprochements automatiques"], {
			L["Un même personnage est reconnu par son prénom et son royaume (espaces ignorés), ou sur WoW "
				.. "Forever par son prénom et son nom de famille."],
			L["Un personnage ajouté à la main est remplacé par sa vraie fiche dès qu'il s'annonce : ses places "
				.. "dans les équipes sont reprises, sans doublon."],
			L["Toute modification est datée : la plus récente l'emporte, une copie ancienne n'écrase jamais une "
				.. "récente. Un personnage retiré ne revient que s'il se reconnecte lui-même avec Polypode."],
		})
		Section(L["Connectés"], {
			L["Connecté : vous, un Polypode qui s'est annoncé pendant la session, ou un membre connecté de "
				.. "votre groupe (même sans Polypode). Les connectés viennent en tête, les autres sont grisés."],
		})
		Section(L["Comptes"], {
			L["Compte Battle.net : reconnu automatiquement. Chaque annonce porte un identifiant tiré de votre "
				.. "BattleTag (haché, jamais envoyé en clair) : seuls vos personnages et ceux des comptes "
				.. "autorisés sont acceptés."],
			L["Compte WoW (WoW1, WoW2... d'un même Battle.net) : le jeu ne donne pas son nom aux addons, et tous "
				.. "ont le même identifiant. Vous le nommez vous-même, une fois par personnage (Alt + clic sur le "
				.. "personnage, ou dans les options) ; ce nom est partagé avec vos autres Polypode et sert à "
				.. "regrouper la liste par compte."],
		})
		Section(L["Sauvegardes et plusieurs comptes"], {
			L["Chaque compte WoW a son fichier de sauvegarde (WTF\\Account\\compte\\SavedVariables), réécrit en "
				.. "entier à chaque déconnexion ou /reload."],
			L["Avec des jonctions (mklink /J) vers un seul dossier : tous vos comptes lisent le même fichier et "
				.. "le dernier client qui écrit l'emporte. Polypode tient donc tous ses clients connectés à jour "
				.. "en mémoire, pour qu'ils écrivent tous la même chose."],
			L["Sans jonction : chaque compte garde sa propre liste, qui ne se recale que quand les clients se "
				.. "voient (connectés en même temps). Un personnage jamais vu par un compte n'y apparaît pas."],
			L["Priorité d'envoi : annonces, personnages et équipes d'abord, données des modules ensuite. Le "
				.. "voyant de la barre de titre montre où en est la synchro."],
		})
		P.ShowTooltip()
	end)
	helpBtn:SetScript("OnLeave", GameTooltip_Hide)

	-- Bouton d'ajout du joueur ciblé (personnage sans Polypode, ex. un ami) au roster.
	local addTargetBtn = CreateFrame("Button", nil, charPanel, "UIPanelButtonTemplate")
	addTargetBtn:SetHeight(22)
	addTargetBtn:SetPoint("TOPLEFT", 10, -HEADER_HEIGHT + 2)
	addTargetBtn:SetPoint("RIGHT", -10, 0)
	addTargetBtn:SetText(L["Ajouter la cible"])
	addTargetBtn:SetScript("OnClick", function()
		local ok, result = P.AddTargetCharacter()
		if ok then
			UIErrorsFrame:AddMessage(L["%s ajouté à la liste."]:format(result), 1, 0.82, 0)
			P.RefreshUI()
		else
			UIErrorsFrame:AddMessage(result, 1, 0.1, 0.1)
		end
	end)
	addTargetBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Ajouter la cible"])
		GameTooltip:AddLine(L["Ajoute le joueur ciblé à la liste des personnages disponibles : il peut "
			.. "ensuite rejoindre une équipe (clic droit avec l'équipe sélectionnée) et être "
			.. "invité avec elle."], 1, 1, 1)
		GameTooltip:AddLine(L["Partagé avec vos autres Polypode connectés."], 1, 1, 1)
		P.ShowTooltip()
	end)
	addTargetBtn:SetScript("OnLeave", GameTooltip_Hide)

	-- Clic gauche : ajoute à l'équipe sélectionnée ; clic droit : l'en retire.
	-- Les membres de l'équipe sélectionnée sont surlignés.
	CreateScrollList(charPanel, function(data)
		if data.header then
			-- En-tête de compte (option « regrouper par compte ») : pliage, nom, connectés / total.
			return string.format("|cffffd200%s %s|r |cff999999(%d/%d)|r", data.collapsed and "+" or "-",
				data.label, data.online, #data.items)
		end
		return (data.accountIndent or "") .. FormatCharacter(data)
	end, HEADER_HEIGHT + INPUT_HEIGHT, {
		onClick = function(data, mouseButton)
			if mouseButton == "RightButton" and P.IsGamepadUI() then
				-- Interface manette : toutes les actions de la ligne dans un menu.
				if data.header then
					ShowAccountHeaderMenu(charPanel, data)
				else
					ShowCharacterMenu(charPanel, data.key)
				end
				return
			end
			if data.header then
				if IsAltKeyDown() then
					if data.groupKey ~= NO_ACCOUNT_GROUP then
						StaticPopup_Show(RENAME_ACCOUNT_POPUP, data.label, nil, data.label)
					end
					return
				end
				P.charDb.collapsedAccounts[data.groupKey] = not data.collapsed or nil
				P.RefreshUI()
				return
			end
			if IsShiftKeyDown() then
				ConfirmRemoveCharacter(data.key)
				return
			end
			if IsAltKeyDown() then
				ShowAccountMenu(charPanel, data.key)
				return
			end
			if P.IsSoloMode() then
				return -- pas d'équipe en mode solo
			end
			if not selectedTeam then
				if mouseButton == "RightButton" then
					-- Sans équipe sélectionnée : équipe à son nom, après confirmation.
					StaticPopup_Show(CREATE_TEAM_POPUP, P.GetDisplayName(data.key, true), nil, data.key)
				else
					UIErrorsFrame:AddMessage(L["Sélectionnez d'abord une équipe (ou clic droit pour en "
						.. "créer une avec ce personnage pour leader)."], 1, 0.1, 0.1)
				end
				return
			end
			-- Clic droit = ajouter (comme la création d'équipe au clic droit), clic gauche = retirer.
			if mouseButton == "RightButton" then
				AddMemberOrAsk(selectedTeam, data.key)
			else
				ConfirmRemoveMember(selectedTeam, data.key)
			end
		end,
		isSelected = function(data)
			if data.header or P.IsSoloMode() then
				return false
			end
			local members = P.GetTeamMembers(selectedTeam)
			return members and members[data.key] or false
		end,
		tooltip = function(data)
			-- Interface manette : le menu du clic droit remplace Maj / Alt + clic.
			local gamepad = P.IsGamepadUI()
			if data.header then
				local lines = { data.label, L["%d connecté(s) sur %d"]:format(data.online, #data.items),
					data.collapsed and L["Clic : déplier"] or L["Clic : replier"] }
				if gamepad then
					lines[#lines + 1] = GamepadMenuHint()
				elseif data.groupKey ~= NO_ACCOUNT_GROUP then
					lines[#lines + 1] = L["Alt + clic : renommer le compte (tous ses personnages)"]
				end
				return lines
			end
			local presence = data.first and "|cff40ff40" .. L["Connecté"] .. "|r"
				or "|cff999999" .. L["Déconnecté (ou pas vu cette session)"] .. "|r"
			local account = L["Compte WoW : %s"]:format(P.GetCharacterAccount(data.key) or L["non renseigné"])
			local hint = gamepad and GamepadMenuHint()
				or L["Alt + clic : ranger dans un compte WoW|nMaj + clic : supprimer ce personnage et ses données"]
			if gamepad and not P.IsSoloMode() then
				local lines = { presence, account }
				if selectedTeam then
					lines[#lines + 1] = L["Clic gauche : retirer de l'équipe « %s »"]:format(selectedTeam)
				end
				lines[#lines + 1] = hint
				return CharacterTooltip(data.key, lines)
			end
			if P.IsSoloMode() then
				local lines = { P.GetDisplayName(data.key, true), presence, account }
				if data.key == P.GetCharKey() then
					lines[#lines + 1] = L["Glisser : afficher en barre flottante"]
				end
				lines[#lines + 1] = hint
				return lines
			end
			if not selectedTeam then
				return CharacterTooltip(data.key, { presence, account,
					L["Sélectionnez d'abord une équipe pour y ajouter ce personnage."],
					L["Clic droit : créer une équipe à son nom, avec lui pour leader"], hint })
			end
			return CharacterTooltip(data.key, {
				presence,
				account,
				L["Clic droit : ajouter à l'équipe « %s »"]:format(selectedTeam),
				L["Clic gauche : retirer de l'équipe « %s »"]:format(selectedTeam),
				hint,
			})
		end,
		-- Personnages déconnectés légèrement grisés (connectés en tête, cf. RefreshUI). Fiche d'un
		-- doublon probable (UI_Duplicates.lua, 2.32.0) : icône devant le nom, clic = menu de fusion.
		decorate = function(row, data)
			row:SetAlpha(data.first and 1 or 0.55)
			local duplicate = not data.header and data.key and P.GetDuplicatesOf and P.GetDuplicatesOf(data.key)
			if duplicate and not row.mergeIcon then
				local icon = CreateFrame("Button", nil, row)
				icon:SetSize(14, 14)
				icon:SetPoint("LEFT", 3, 0)
				icon:SetNormalTexture("Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew")
				icon:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
				icon:SetScript("OnClick", function(self)
					P.ShowMergeMenu(self, self.key)
				end)
				icon:SetScript("OnEnter", function(self)
					P.MergeIconTooltip(self, self.key)
				end)
				icon:SetScript("OnLeave", GameTooltip_Hide)
				row.mergeIcon = icon
			end
			if row.mergeIcon then
				row.mergeIcon.key = data.key
				row.mergeIcon:SetShown(duplicate and true or false)
			end
			row.text:SetPoint("LEFT", duplicate and 20 or 4, 0)
		end,
		-- Mode solo : le personnage joué, glissé hors de la liste, devient la barre flottante.
		onDragStart = function(data)
			if P.IsSoloMode() and data.key == P.GetCharKey() then
				MarkBarLearned()
				P.StartTeamBarDrag()
			end
		end,
		-- Poignée de la même ligne : la tirer, ou clic pour afficher / masquer la barre.
		handle = {
			shown = function(data)
				return not data.header and P.IsSoloMode() and data.key == P.GetCharKey()
			end,
			onClick = function()
				MarkBarLearned()
				P.SetTeamBarShown(not P.IsTeamBarShown())
			end,
			tooltip = function()
				return { L["Barre flottante"],
					L["Glisser hors de la fenêtre : la barre flottante apparaît où vous lâchez."],
					P.IsTeamBarShown() and L["Clic : masquer la barre flottante"]
						or L["Clic : afficher la barre flottante"] }
			end,
		},
	})
	charPanel.emptyText:SetText(L["Aucun personnage disponible"])

	-- 2. Équipes : saisie d'un nom + liste des équipes créées.
	local teamPanel = CreatePanel(f, L["Équipes"])
	teamPanel:SetPoint("TOPLEFT", charPanel, "TOPRIGHT", PANEL_GAP, 0)
	teamPanel:SetPoint("BOTTOMLEFT", charPanel, "BOTTOMRIGHT", PANEL_GAP, 0)

	local createBtn = CreateFrame("Button", nil, teamPanel, "UIPanelButtonTemplate")
	createBtn:SetSize(60, 22)
	createBtn:SetPoint("TOPRIGHT", -10, -HEADER_HEIGHT + 2)
	createBtn:SetText(L["Créer"])

	local teamInput = CreateFrame("EditBox", nil, teamPanel, "InputBoxInstructionsTemplate")
	teamInput:SetHeight(20)
	teamInput:SetPoint("TOPLEFT", 16, -HEADER_HEIGHT + 1) -- 16 : l'art du template déborde à gauche
	teamInput:SetPoint("RIGHT", createBtn, "LEFT", -8, 0)
	teamInput:SetAutoFocus(false)
	teamInput:SetMaxLetters(32)
	if teamInput.Instructions then
		teamInput.Instructions:SetText(L["Nom de l'équipe"])
	end

	-- Voile rouge clignotant du bouton « Créer » (FlashCreateButton), au-dessus de son skin.
	local createFlash = CreateFrame("Frame", nil, createBtn)
	createFlash:SetAllPoints()
	createFlash:SetFrameLevel(createBtn:GetFrameLevel() + 5)
	createFlash:EnableMouse(false)
	local flashTexture = createFlash:CreateTexture(nil, "OVERLAY")
	flashTexture:SetAllPoints()
	flashTexture:SetColorTexture(1, 0.1, 0.1, 0.55)
	createFlash.anim = createFlash:CreateAnimationGroup()
	createFlash.anim:SetLooping("BOUNCE")
	local fade = createFlash.anim:CreateAnimation("Alpha")
	fade:SetFromAlpha(0.15)
	fade:SetToAlpha(1)
	fade:SetDuration(0.4)
	createFlash:Hide()
	ui.teamCreateFlash = createFlash

	-- Valide la saisie (Entrée ou bouton) : crée l'équipe, ou affiche l'erreur à l'écran. Hors mode
	-- solo, le personnage qui la crée en devient membre et leader (confort : il peut s'en retirer).
	local function SubmitTeam()
		local ok, result = P.CreateTeam(teamInput:GetText())
		if ok then
			teamInput:SetText("")
			StopCreateFlash()
			local key = P.GetCharKey()
			if not P.IsSoloMode() and P.GetCharacter(key) then
				P.AddTeamMember(result, key)
				P.SetTeamLeader(result, key)
				UIErrorsFrame:AddMessage(L["Équipe « %s » créée, leader : %s."]:format(result, P.GetDisplayName(key)),
					1, 0.82, 0)
			end
			P.RefreshUI()
		else
			UIErrorsFrame:AddMessage(result, 1, 0.1, 0.1)
		end
	end
	teamInput:SetScript("OnEnterPressed", SubmitTeam)
	teamInput:SetScript("OnEscapePressed", function(self)
		StopCreateFlash()
		self:ClearFocus()
	end)
	createBtn:SetScript("OnClick", SubmitTeam)

	-- Clic gauche : sélectionne l'équipe ; clic droit : désélectionne (plus aucune équipe) ;
	-- Maj + clic gauche : supprime l'équipe (synchronisé) ; double-clic gauche : la renomme.
	-- Glisser : sélectionne l'équipe et la sort en barre flottante (UI_TeamBar.lua).
	CreateScrollList(teamPanel, function(data)
		return data.name
	end, HEADER_HEIGHT + INPUT_HEIGHT, {
		onClick = function(data, mouseButton)
			if mouseButton == "RightButton" and P.IsGamepadUI() then
				ShowTeamMenu(teamPanel, data.name) -- interface manette : toutes les actions
			elseif mouseButton == "LeftButton" and IsShiftKeyDown() then
				DeleteTeam(data.name)
			elseif mouseButton == "RightButton" then
				ChooseTeam(nil)
			else
				ChooseTeam(data.name)
			end
		end,
		isSelected = function(data)
			return data.name == selectedTeam
		end,
		tooltip = function(data)
			local created = P.GetTeamCreated(data.name)
			local createdLine = created
				and ("|cff999999" .. L["Créée le %s"]:format(date(L["%d/%m/%Y à %H:%M"], created)) .. "|r")
				or "|cff999999" .. L["Date de création inconnue (équipe plus ancienne)"] .. "|r"
			if P.IsGamepadUI() then
				return { data.name, createdLine, L["Clic gauche : sélectionner l'équipe"], GamepadMenuHint() }
			end
			return {
				data.name,
				createdLine,
				L["Clic gauche : sélectionner l'équipe"],
				L["Clic droit : désélectionner"],
				L["Double-clic : renommer l'équipe"],
				L["Maj + clic gauche : supprimer l'équipe"],
				L["Glisser : sélectionner et afficher en barre flottante"],
			}
		end,
		-- Double-clic gauche : renommer (le premier clic a sélectionné l'équipe). Double-clic
		-- droit : second clic droit ordinaire (désélection ; menu en interface manette).
		onDoubleClick = function(data, mouseButton)
			if mouseButton == "LeftButton" then
				StaticPopup_Show(RENAME_POPUP, data.name, nil, data.name)
			elseif P.IsGamepadUI() then
				ShowTeamMenu(teamPanel, data.name)
			else
				ChooseTeam(nil)
			end
		end,
		onDragStart = function(data)
			MarkBarLearned()
			ChooseTeam(data.name)
			P.StartTeamBarDrag()
		end,
		-- Poignée de chaque équipe : la tirer comme la ligne, ou clic pour sélectionner l'équipe et
		-- afficher sa barre (clic sur l'équipe déjà affichée : barre masquée).
		handle = {
			shown = function()
				return true
			end,
			onClick = function(data)
				ToggleTeamBarFor(data.name)
			end,
			tooltip = function(data)
				local shownHere = data.name == selectedTeam and P.IsTeamBarShown()
				if not P.CanShowTeamBar(data.name) then
					-- Personnage joué hors de l'équipe : barre refusée (UI_TeamBar.lua).
					return { L["Barre flottante"], "|cffff4040" .. P.TeamBarRefusal(data.name) .. "|r" }
				end
				return { L["Barre flottante"],
					L["Glisser hors de la fenêtre : la barre flottante apparaît où vous lâchez."],
					shownHere and L["Clic : masquer la barre flottante"]
						or L["Clic : sélectionner l'équipe et afficher sa barre flottante"] }
			end,
		},
	})
	teamPanel.emptyText:SetText(L["Aucune équipe"])

	-- 3. Personnages de l'équipe sélectionnée (texte vide renseigné par RefreshUI).
	local memberPanel = CreatePanel(f, L["Personnages de l'équipe"])
	memberPanel:SetPoint("TOPLEFT", teamPanel, "TOPRIGHT", PANEL_GAP, 0)
	memberPanel:SetPoint("BOTTOMRIGHT", -PANEL_MARGIN, PANEL_MARGIN)

	-- Bouton d'invitation de toute l'équipe (état actif géré par RefreshUI).
	local inviteBtn = CreateFrame("Button", nil, memberPanel, "UIPanelButtonTemplate")
	inviteBtn:SetHeight(22)
	inviteBtn:SetPoint("TOPLEFT", 10, -HEADER_HEIGHT + 2)
	inviteBtn:SetPoint("RIGHT", -10, 0)
	inviteBtn:SetText(L["Inviter l'équipe"])
	inviteBtn:SetMotionScriptsWhileDisabled(true) -- infobulle même désactivé
	inviteBtn:SetScript("OnClick", function()
		P.InviteSelectedTeam() -- même action que le raccourci clavier (Commands.lua)
	end)
	inviteBtn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Inviter l'équipe"])
		if selectedTeam then
			GameTooltip:AddLine(L["Invite dans votre groupe les membres de l'équipe « %s », sauf vous et ceux déjà groupés."]
				:format(selectedTeam), 1, 1, 1)
			GameTooltip:AddLine(L["L'équipe (nom, membres, leader) est aussi envoyée aux Polypode "
				.. "de ses membres."], 1, 1, 1)
		end
		local reason = InviteBlockedReason()
		if reason then
			GameTooltip:AddLine(reason, 1, 0.1, 0.1)
		end
		P.ShowTooltip()
	end)
	inviteBtn:SetScript("OnLeave", GameTooltip_Hide)

	-- Clic gauche : leader de l'équipe (surligné) ; clic droit : retire le personnage.
	CreateScrollList(memberPanel, function(data)
		return FormatCharacter(data, selectedTeam)
	end, HEADER_HEIGHT + INPUT_HEIGHT, {
		onClick = function(data, mouseButton)
			if not selectedTeam then
				return
			end
			if mouseButton == "RightButton" then
				ConfirmRemoveMember(selectedTeam, data.key)
			else
				P.SetTeamLeader(selectedTeam, data.key)
				P.RefreshUI()
			end
		end,
		isSelected = function(data)
			return P.GetTeamLeader(selectedTeam) == data.key
		end,
		tooltip = function(data)
			local team = selectedTeam or ""
			return CharacterTooltip(data.key, {
				L["Clic gauche : définir comme leader de l'équipe « %s »"]:format(team),
				L["Clic droit : retirer de l'équipe « %s »"]:format(team),
			})
		end,
	})

	ui.frame = f
	ui.title = title
	ui.closeButton = closeBtn
	ui.optionsButton = optionsBtn
	ui.channelLabel = channelLabel
	ui.channelInput = channelInput
	ui.soloCheck = soloCheck
	ui.resizeGrip = grip
	ui.charPanel = charPanel
	ui.collapseAccountsButton = collapseAllBtn
	ui.inGameButton = inGameBtn
	ui.charHelpButton = helpBtn
	ui.teamPanel = teamPanel
	ui.teamInput = teamInput
	ui.teamCreateButton = createBtn
	ui.memberPanel = memberPanel
	ui.inviteButton = inviteBtn
	ui.addTargetButton = addTargetBtn

	if P.SkinFrame then
		P.SkinFrame(f)
		P.SkinPanel(charPanel)
		P.SkinPanel(teamPanel)
		P.SkinPanel(memberPanel)
		P.SkinEditBox(teamInput)
		P.SkinButton(createBtn)
		P.SkinButton(inviteBtn)
		P.SkinButton(addTargetBtn)
		P.SkinButton(collapseAllBtn)
		P.SkinButton(inGameBtn)
		P.SkinButton(helpBtn)
		P.SkinButton(optionsBtn)
		P.SkinEditBox(channelInput)
		P.SkinCheckBox(soloCheck)
	end
	-- Voile bleu doux de « En Jeu » actif (comme les boutons de Polypode Suivi), posé après le
	-- skin pour rester visible avec EllesmereUI / ElvUI ; affiché par RefreshUI.
	local inGameTint = inGameBtn:CreateTexture(nil, "OVERLAY")
	inGameTint:SetPoint("TOPLEFT", 2, -2)
	inGameTint:SetPoint("BOTTOMRIGHT", -2, 2)
	inGameTint:SetColorTexture(0.3, 0.65, 1, 0.25)
	inGameTint:Hide()
	inGameBtn.activeTint = inGameTint
	-- Libellé « Solo » écarté de la case (après le skin : EllesmereUI le collait à son cadre).
	local soloLabel = soloCheck.Text or soloCheck.text
	if soloLabel then
		soloLabel:ClearAllPoints()
		soloLabel:SetPoint("LEFT", soloCheck, "RIGHT", 5, 0)
	end
	BuildSyncStatus(f, soloLabel or soloCheck)
	BuildSoloGlow(soloCheck)
	-- À l'ouverture : largeur ajustée à la barre de titre, puis choix solo / multi si à faire
	-- (encore une fois à l'image suivante, les positions étant alors toutes calculées).
	f:HookScript("OnShow", function()
		FitTitleBar()
		C_Timer.After(0, function()
			FitTitleBar()
			ShowSoloChoice()
			UpdateBarTip()
		end)
	end)

	-- Boutons des addons compagnons demandés avant la construction de la fenêtre.
	for _, spec in ipairs(titleButtonSpecs) do
		CreateTitleButton(spec)
	end

	f:SetScript("OnSizeChanged", LayoutPanels)
	ApplySoloLayout()
end

function P.RefreshUI()
	-- Appelé après toute modification (sélection, équipes, synchro) : les macros des
	-- raccourcis Suivre/Assister suivent le leader, que la fenêtre soit construite ou non.
	if P.UpdateLeaderMacros then
		P.UpdateLeaderMacros()
	end
	-- Barre flottante de l'équipe sélectionnée (UI_TeamBar.lua), si elle est affichée.
	if P.RefreshTeamBar then
		P.RefreshTeamBar()
	end
	-- Fenêtre des quêtes de l'équipe (addon compagnon Polypode Quêtes), si elle est ouverte.
	if P.RefreshTeamQuests then
		P.RefreshTeamQuests()
	end
	-- Fenêtre des comptes autorisés (UI_Tokens.lua), si elle est ouverte.
	if P.RefreshTokensWindow then
		P.RefreshTokensWindow()
	end

	if not ui.frame then
		return
	end

	-- Sélection = choix mémorisé, s'il existe localement. Le choix n'est jamais effacé ici :
	-- une équipe absente au login (synchro pas encore arrivée) sera sélectionnée à sa réception.
	selectedTeam = P.GetSelectedTeam()

	-- Canal dédié (peut changer par synchro) ; pas pendant une saisie.
	if not ui.channelInput:HasFocus() then
		ui.channelInput:SetText(P.GetSyncChannelName())
	end
	ui.soloCheck:SetChecked(P.IsSoloMode()) -- peut avoir changé dans les options

	-- Connectés en tête, puis déconnectés ; ordre alphabétique dans chaque groupe. Avec
	-- l'option, un en-tête repliable par compte précède ses personnages.
	local characters = SortedKeyItems(P.GetRoster(), IsConnected)
	local inGameOnly = IsInGameOnly()
	if inGameOnly and not P.charDb.groupByAccount then
		-- « En Jeu » : connectés seuls (ils sont en tête de la liste triée).
		local online = {}
		for _, item in ipairs(characters) do
			if item.first then
				online[#online + 1] = item
			end
		end
		characters = online
	end
	if P.charDb.groupByAccount then
		local groups, order = {}, {}
		for _, item in ipairs(characters) do
			local groupKey, label = AccountGroup(item.key)
			if not groups[groupKey] then
				groups[groupKey] = { header = true, groupKey = groupKey, label = label, items = {}, online = 0 }
				order[#order + 1] = groups[groupKey]
			end
			local group = groups[groupKey]
			item.accountIndent = ACCOUNT_INDENT
			group.items[#group.items + 1] = item
			group.online = group.online + (item.first and 1 or 0)
		end
		SortAccountGroups(order)
		characters = {}
		wipe(accountGroupKeys)
		for _, group in ipairs(order) do
			-- « En Jeu » : compte sans connecté masqué, et ses déconnectés omis
			-- (l'en-tête garde le décompte connectés/total).
			if not inGameOnly or group.online > 0 then
				accountGroupKeys[#accountGroupKeys + 1] = group.groupKey
				group.collapsed = P.charDb.collapsedAccounts[group.groupKey] or false
				group.first = true -- en-tête jamais estompé
				characters[#characters + 1] = group
				if not group.collapsed then
					for _, item in ipairs(group.items) do
						if item.first or not inGameOnly then
							characters[#characters + 1] = item
						end
					end
				end
			end
		end
	end
	SetListData(ui.charPanel, characters)
	-- Bouton « Tout replier » : seulement regroupé par compte ; « En Jeu » à sa gauche (ou à sa
	-- place), le titre leur laisse la place.
	local grouped = P.charDb.groupByAccount and #accountGroupKeys > 0
	ui.collapseAccountsButton:SetShown(grouped)
	ui.collapseAccountsButton:SetText(AllAccountsCollapsed() and L["Tout déplier"] or L["Tout replier"])
	ui.inGameButton:ClearAllPoints()
	if grouped then
		ui.inGameButton:SetPoint("RIGHT", ui.collapseAccountsButton, "LEFT", -4, 0)
	else
		ui.inGameButton:SetPoint("TOPRIGHT", -6, -4)
	end
	ui.inGameButton.activeTint:SetShown(inGameOnly)
	-- « ? » à gauche de « En Jeu », hors mode solo ; le titre s'arrête avant le premier des deux.
	local showHelp = not P.IsSoloMode()
	ui.charHelpButton:SetShown(showHelp)
	ui.charHelpButton:ClearAllPoints()
	ui.charHelpButton:SetPoint("RIGHT", ui.inGameButton, "LEFT", -4, 0)
	ui.charPanel.header:SetPoint("RIGHT", showHelp and ui.charHelpButton or ui.inGameButton, "LEFT", -6, 0)

	local teams = {}
	for name in pairs(P.GetTeams()) do
		teams[#teams + 1] = { name = name }
	end
	table.sort(teams, function(a, b)
		return a.name < b.name
	end)
	SetListData(ui.teamPanel, teams)

	local members = P.GetTeamMembers(selectedTeam)
	-- Leader toujours en tête, puis les autres membres par ordre alphabétique.
	local leader = P.GetTeamLeader(selectedTeam)
	SetListData(ui.memberPanel, SortedKeyItems(members or {}, function(key)
		return key == leader
	end))
	if not members then
		ui.memberPanel.emptyText:SetText(L["Sélectionnez une équipe"])
	else
		ui.memberPanel.emptyText:SetText(L["Clic droit sur un personnage disponible pour l'ajouter"])
	end

	-- L'état du groupe, qui change sans rafraîchir la fenêtre, est vérifié au clic par P.InviteTeam.
	ui.inviteButton:SetEnabled(InviteBlockedReason() == nil)
	UpdateBarTipLater() -- poignées peut-être changées (équipe créée, mode solo...)
end

-- Sélectionne une équipe (ex. reçue par synchro via « Inviter l'équipe ») : le choix est
-- mémorisé pour ce personnage comme un clic, et la fenêtre rafraîchie si elle existe.
function P.SelectTeam(teamName)
	ChooseTeam(teamName)
end

function P.ToggleUI()
	P.BuildUI()
	if ui.frame:IsShown() then
		ui.frame:Hide()
	else
		P.RefreshUI()
		ui.frame:Show()
	end
end
