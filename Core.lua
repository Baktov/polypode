-- Polypode: Core — table globale, SavedVariables, utilitaires, CRUD du roster

Polypode = Polypode or {}
local P = Polypode
local L = P.L

P.SYNC_PREFIX = "POLYPODE"
P.debugEnabled = false

BINDING_HEADER_POLYPODE = "Polypode"
-- Textes posés quand la langue d'affichage est connue (Locale.lua, P.OnLanguageApplied).
P.OnLanguageApplied(function()
	_G["BINDING_NAME_POLYPODE_TOGGLEUI"] = L["Ouvrir/Fermer l'interface"]
	_G["BINDING_NAME_POLYPODE_SETLEADER"] = L["Se nommer leader de l'équipe"]
	_G["BINDING_NAME_POLYPODE_FOLLOW"] = L["Suivre le leader"]
	_G["BINDING_NAME_POLYPODE_ASSIST"] = L["Assister le leader"]
	_G["BINDING_NAME_POLYPODE_BARBARE"] = L["Barbare : suivre un joueur du groupe au hasard"]
	_G["BINDING_NAME_POLYPODE_TRAIN"] = L["Train : suivre un joueur du groupe que personne ne suit"]
	_G["BINDING_NAME_POLYPODE_INVITE"] = L["Inviter l'équipe"]
	_G["BINDING_NAME_POLYPODE_SENDVOLUME"] = L["Envoyer le volume à l'équipe"]
	_G["BINDING_NAME_POLYPODE_TOGGLESOUND"] = L["Couper/rétablir le son de l'équipe"]
end)

P.defaults = {
	roster = {}, -- [nom-royaume] = { name, realm, class, level, lastSeen }
	minimap = {
		angle = 225, -- position du bouton autour de la minimap, en degrés (225 = bas gauche)
		hide = false, -- true : bouton masqué (/poly minimap ou panneau d'options)
	},
	mainFrame = {
		width = 600, -- taille de la fenêtre principale, mémorisée au redimensionnement (boutons
		-- des modules en colonne par défaut ; dans la barre de titre : 720 et 620, UI_Main.lua)
		height = 320,
		-- Taille en mode solo (un seul cadre, cf. UI_Main.lua), mémorisée à part. Dans les deux
		-- modes, la fenêtre s'élargit pour que toute la barre de titre soit lisible (UI_Main.lua,
		-- FitTitleBar), sauf si elle a été rendue plus étroite à la poignée dans ce mode.
		soloWidth = 500,
		soloHeight = 320,
		-- [« width » | « soloWidth »] = true : largeur rendue plus étroite que la barre de titre à la
		-- poignée, respectée (plus d'élargissement) jusqu'au double-clic sur la barre de titre.
		narrowWidth = {},
		manualWidth = {}, -- ancien réglage (avant 2.23.0), plus lu
	},
	-- [nom] = { name, members = { [nom-royaume] = true }, leader = nom-royaume|nil,
	--          updated = heure serveur de la dernière modification (synchro) }
	teams = {},
	-- Canal de discussion dédié aux messages Polypode entre clients (Sync.lua) ; name = ""
	-- désactivé. Versionné et synchronisé (fichier de compte partagé entre clients).
	syncChannel = {
		name = "",
		updated = 0,
	},
	-- Autres comptes Battle.net autorisés (multibox à plusieurs comptes Battle.net) :
	-- [token] = { label = personnage vu à l'autorisation, updated = version, removed = true|nil }.
	-- Versionné et synchronisé entre les clients de ce compte (pierre tombale au retrait).
	trustedTokens = {},
	-- Comptes WoW nommés à la main (WoW ne donne pas le nom du compte WoW aux addons) :
	-- [nom-royaume] = { label = nom du compte | nil (aucun), updated = version }.
	-- Versionné et synchronisé (message ACCT) ; label nil = pierre tombale du rangement.
	accountLabels = {},
	-- Groupes de doublons probables refusés à la connexion : [clés triées jointes par « | »] = true ;
	-- dernière fusion, pour l'annuler : lastMerge = liste de { keep, from, entry, account, accountMoved,
	-- teams }
	-- (Core.lua, UI_Duplicates.lua).
	duplicateIgnored = {},
	-- Langue de Polypode et de ses modules : "auto" (langue du jeu) ou une langue de
	-- P.LANGUAGES (Locale.lua) ; commune à tous les personnages, appliquée au chargement (/reload).
	language = "auto",
	-- Apparence (UI_Skin.lua) : thème "polypode", "native", "ellesmere" ou "elvui" (après /reload) ;
	-- style du thème Polypode "chronique", "plat" ou "fougere", et couleur par module (style Plat),
	-- changés à chaud. Communs à tous les personnages.
	theme = "auto",
	themeStyle = "chronique",
	themeModuleColor = true,
	-- Police du thème Polypode (2.36.0) : "jeu" (défaut), "alegreya", "arialn" ou "fira", changée à chaud.
	themeFont = "jeu",
	themeFontScale = 100,
	-- Animation des fenêtres (UI_Animation.lua) : "bouton", "fondu", "depli" ou "aucune", tout thème.
	windowAnimation = "bouton",
	-- Placement des fenêtres des modules (UI_Docking.lua) : "tiroir", "aimant" ou "libre" ;
	-- accroches gardées en mode aimant : docking[clé du module] = { side, offset }.
	windowPlacement = "tiroir",
	docking = {},
	-- Boutons des modules de la fenêtre Polypode en colonne sur son côté plutôt que dans sa barre
	-- de titre (UI_Docking.lua, UI_Main.lua) : fenêtre plus étroite.
	windowButtonColumn = true, -- défaut depuis 2.33.0
}

-- Par personnage : réglages propres à une fenêtre de multibox (et à l'abri du fichier de
-- compte partagé entre clients, cf. CLAUDE.md).
P.charDefaults = {
	soloMode = false, -- mode solo : sans cadres d'équipe, barre flottante du personnage joué (UI_Main.lua)
	debug = false, -- mode debug (/poly debug ou panneau d'options)
	assistStartAttack = true, -- raccourci « Assister le leader » : /startattack après /assist
	autoAcceptQuest = true, -- accepter les quêtes acceptées par le leader (Quests.lua)
	autoValidateQuest = true, -- valider (continuer + terminer) les quêtes validées par le leader
	autoSelectGossip = true, -- suivre les dialogues de PNJ du leader (quêtes, options, fermeture)
	autoSkipCinematic = true, -- passer les cinématiques passées par le leader (Cinematics.lua)
	autoTaxi = true, -- prendre le vol pris par le leader chez un maître de vol (Taxi.lua)
	autoEnterInstance = true, -- suivre le leader en gouffre (entrée, sortie) et par portail (Instances.lua)
	sentVolume = 50, -- leader : volume (%) envoyé à l'équipe par raccourci (Sound.lua)
	followLeaderSound = true, -- membre : appliquer le volume / la coupure du son du leader
	autoGroup = true, -- inviter (leader) / accepter (membre) l'équipe à la connexion (AutoGroup.lua)
	followAlert = true, -- alerte du leader quand un membre ne le suit plus (Follow.lua)
	groupByAccount = true, -- « Personnages disponibles » regroupés par compte (UI_Main.lua) ; défaut des nouveaux personnages
	collapsedAccounts = {}, -- [clé de groupe] = true : groupe de compte replié
	-- Bouton « En Jeu » (UI_Main.lua) : « Personnages disponibles » limité aux connectés,
	-- mémorisé à part en mode solo (Monopode) et hors mode solo.
	inGameOnly = { solo = true, multi = false },
	-- Barre flottante de l'équipe sélectionnée (UI_TeamBar.lua) : affichée, liste dépliée,
	-- figée (Alt + clic) ; position (point, relativePoint, x, y), largeur (width) et hauteur
	-- de la liste (listHeight, sinon automatique) ajoutées au premier placement / redimensionnement.
	teamBar = {
		shown = false,
		soloShown = false, -- barre du personnage joué en mode solo (affichage mémorisé à part)
		expanded = false,
		locked = false,
		details = true, -- niveau, niveau d'objet et % d'XP à gauche des personnages
		healthBar = true, -- barre de vie sous les membres groupés
		durabilityAlert = true, -- ligne clignotante si la durabilité est sous le seuil
		durabilityThreshold = 25, -- seuil de durabilité (%), par pas de 5
		moduleButtons = true, -- colonne des boutons des addons compagnons contre la barre
		moduleSide = "left", -- côté : "left" ou "right" (colonne), "horizontal" (rangée)
		compact = false, -- barre réduite à l'icône Polypode
	},
	-- selectedTeam : nom de l'équipe sélectionnée dans la fenêtre (nil par défaut),
	-- conservé même si l'équipe manque momentanément (cf. UI_Main.lua).
}

-- Mode solo (réglage de ce personnage) : lu par la fenêtre, la barre flottante et les addons
-- compagnons (Polypode Suivi, Polypode Quêtes). Changé par P.SetSoloMode (UI_Main.lua).
function P.IsSoloMode()
	return P.charDb ~= nil and P.charDb.soloMode == true
end

-- Interface manette de Blizzard (WoW Forever, bêta) : quand un addon ferme ou ouvre lui-même une
-- fenêtre de Blizzard (HideUIPanel, StaticPopup_Hide...), le gestionnaire de la manette appelle
-- SetPreferredGamepadInteractTarget dans la chaîne de l'addon, et le jeu le bloque (« Polypode a
-- été bloqué... »). Ces fermetures automatiques sont donc sautées dans ce mode. Même blocage à la
-- fermeture d'un menu de Blizzard ouvert par l'addon : menus par P.ContextMenu (UI_Menu.lua).
function P.IsGamepadUI()
	if not (InputUtil and InputUtil.IsGamepadUIEnabled) then
		return false
	end
	local ok, enabled = pcall(InputUtil.IsGamepadUIEnabled)
	return ok and enabled == true
end

function P.Debug(msg)
	if P.debugEnabled then
		print("|cff33ff99Polypode|r: " .. tostring(msg))
	end
end

-- Active/désactive le mode debug et mémorise le choix pour ce personnage.
-- P.debugEnabled reste la valeur lue par P.Debug (utilisable avant P.InitDB).
function P.SetDebug(enabled)
	P.debugEnabled = enabled and true or false
	P.charDb.debug = P.debugEnabled
end

local function CopyDefaults(src, dst)
	for k, v in pairs(src) do
		if type(v) == "table" then
			dst[k] = dst[k] or {}
			CopyDefaults(v, dst[k])
		elseif dst[k] == nil then
			dst[k] = v
		end
	end
	return dst
end

function P.InitDB()
	PolypodeDB = CopyDefaults(P.defaults, PolypodeDB or {})
	local newCharacter = PolypodeCharDB == nil -- premier lancement de Polypode sur ce personnage
	PolypodeCharDB = CopyDefaults(P.charDefaults, PolypodeCharDB or {})
	P.ApplyLanguage(PolypodeDB.language)
	P.db = PolypodeDB
	P.charDb = PolypodeCharDB

	-- Choix solo / multi (bulle d'aide sur la case « Solo », UI_Main.lua) : à faire sur un
	-- personnage qui lance Polypode pour la première fois ; ceux qui l'utilisaient déjà l'ont fait.
	if P.charDb.soloChosen == nil then
		P.charDb.soloChosen = not newCharacter
	end
	-- Bulle d'aide de la poignée de la barre flottante (UI_Main.lua) : inutile si la barre a déjà
	-- servi sur ce personnage (affichée ou placée).
	if P.charDb.barTipDone == nil then
		local bar = P.charDb.teamBar
		P.charDb.barTipDone = bar.point ~= nil or bar.shown == true or bar.soloShown == true
	end

	-- Nettoyage : l'ancien leader global (remplacé par un leader par équipe) et le rôle
	-- par personnage associé ne sont plus utilisés.
	P.db.leader = nil
	P.charDb.role = nil

	-- Migration : l'option « quêtes dans les dialogues » (v0.21) couvre désormais tous les
	-- dialogues de PNJ sous un nouveau nom ; le choix déjà fait est conservé.
	if P.charDb.autoSelectGossipQuest ~= nil then
		P.charDb.autoSelectGossip = P.charDb.autoSelectGossipQuest
		P.charDb.autoSelectGossipQuest = nil
	end

	-- Nouveaux défauts de 2.33.0, repris une fois (P.db.defaults233) : thème « auto » au lieu du
	-- « polypode » écrit par défaut depuis 2.26.0, boutons des modules en colonne (défaut faux en
	-- 2.31.0), et largeurs restées aux anciens défauts (720 / 620) ramenées à celles de la colonne.
	if not P.db.defaults233 then
		P.db.defaults233 = true
		if P.db.theme == "polypode" then
			P.db.theme = "auto"
		end
		if not P.db.windowButtonColumn then
			P.db.windowButtonColumn = true
			if P.db.mainFrame.width == 720 then
				P.db.mainFrame.width = 600
			end
			if P.db.mainFrame.soloWidth == 620 then
				P.db.mainFrame.soloWidth = 500
			end
			wipe(P.db.mainFrame.narrowWidth)
		end
	end

	P.debugEnabled = P.charDb.debug
end

-- ROYAUME VIDE : depuis la mise à jour de WoW Forever du 17/11/2026 (1.60.1), GetRealmName()
-- peut renvoyer "" (vu le 20/11/2026, aussi chez d'autres addons) ; la clé « Prénom- » faisait
-- alors un doublon du personnage. Royaume repris de la fiche du roster de même prénom (et même nom
-- de famille s'il est connu), s'il n'y en a qu'une avec un royaume.
local function KnownRealm(name, surname)
	if not (P.db and P.db.roster and name) then
		return nil
	end
	local found
	for _, entry in pairs(P.db.roster) do
		if entry.name == name and not entry.removed and entry.realm and entry.realm ~= ""
			and (not surname or surname == "" or not entry.surname or entry.surname == surname) then
			if found and found ~= entry.realm then
				return nil -- plusieurs royaumes possibles : on ne choisit pas
			end
			found = entry.realm
		end
	end
	return found
end

-- Royaume du personnage joué : GetRealmName(), gardé dans P.charDb.realm ; s'il est vide, le
-- dernier gardé, sinon KnownRealm, sinon "".
function P.GetPlayerRealm()
	local realm = GetRealmName()
	if realm and realm ~= "" then
		if P.charDb then
			P.charDb.realm = realm
		end
		return realm
	end
	if P.charDb and P.charDb.realm and P.charDb.realm ~= "" then
		return P.charDb.realm
	end
	local _, second = UnitName("player")
	realm = KnownRealm(UnitName("player"), P.HasSurnames() and second or nil)
	if realm and P.charDb then
		P.charDb.realm = realm
	end
	return realm or ""
end

-- Royaume d'une annonce reçue, vide chez un client touché par le même défaut : repris du roster.
function P.ResolveRealm(name, realm, surname)
	if realm and realm ~= "" then
		return realm
	end
	return KnownRealm(name, surname) or realm or ""
end

function P.GetCharKey(name, realm)
	name = name or UnitName("player")
	realm = realm or P.GetPlayerRealm()
	return name .. "-" .. realm
end

-- NOMS DE FAMILLE (WoW Forever) : les personnages y ont un prénom et un nom de famille, et
-- UnitName renvoie le nom de famille en second résultat, là où Retail renvoie le royaume.
-- La clé de roster reste « Prénom-Royaume » ; le nom de famille est gardé à part
-- (entry.surname) pour l'affichage « Prénom Nom ». Sur Retail, rien ne change.

-- Vrai si les personnages ont un nom de famille (WoW Forever).
function P.HasSurnames()
	return RegionalUniqueNamesEnabled ~= nil and RegionalUniqueNamesEnabled() == true
end

local function SurnameSeparator()
	return Constants and Constants.CharacterNameSeparatorConsts
		and Constants.CharacterNameSeparatorConsts.CHARACTERNAME_SURNAME_SEPARATOR or " "
end

-- Prénom, royaume (nil = le nôtre) et nom de famille (nil sur Retail) d'une unité.
function P.UnitNameParts(unit)
	local name, second = UnitName(unit)
	second = second ~= "" and second or nil
	if P.HasSurnames() then
		return name, nil, second
	end
	return name, second, nil
end

-- INFOBULLES : règle commune à Polypode et à ses modules, toute notion de souris (« Clic », « clic
-- gauche », « Clic droit », « Maj + clic », « Alt + clic droit », « double-clic », « cliquable »,
-- « Glisser », « glisser/déposer », « glissez »..., et leurs équivalents anglais, allemands et
-- espagnols : MOUSE_WORDS) est en bleu
-- (P.CLICK_COLOR). P.ColorClicks(texte) colore un texte ; P.ShowTooltip([infobulle]) colore toutes
-- les lignes de l'infobulle (GameTooltip par défaut), l'habille au thème Polypode (P.SkinTooltip) puis l'affiche, à appeler à la place de
-- GameTooltip:Show(). Descriptions du panneau d'options : passées par P.ColorClicks.
P.CLICK_COLOR = "|cff4da6ff"

-- Mots de souris reconnus, en minuscules et entiers : true = clic, "drag" = glisser. Le français
-- « glisser » l'est sous toutes ses formes (début « gliss » : « glissez », « glissé »...) ; pas
-- « clique », « cliquer », « klicken », « dragon ».
local MOUSE_WORDS = {
	-- français (l'espagnol « clic » aussi)
	clic = true, clics = true, cliquable = true, cliquables = true,
	-- anglais
	click = true, clicks = true, clickable = true,
	drag = "drag", drags = "drag", dragging = "drag", dragged = "drag",
	-- allemand
	klick = true, klicks = true, linksklick = true, rechtsklick = true, doppelklick = true,
	klickbar = true, anklickbar = true, ziehen = "drag",
	-- espagnol
	arrastrar = "drag", arrastra = "drag", arrastrando = "drag",
	-- italien (« clic » : voir français)
	trascina = "drag", trascinare = "drag", trascinando = "drag",
	-- portugais (« clique » : MOUSE_WORDS_BY_LANGUAGE)
	arrastar = "drag", arraste = "drag",
}
-- Mots reconnus seulement dans une langue d'affichage : le portugais « clique » est aussi un verbe
-- français, qui ne doit pas être coloré.
local MOUSE_WORDS_BY_LANGUAGE = {
	ptBR = { clique = true, cliques = true },
}
-- Débuts de mots cherchés dans le texte ; le mot entier qui les contient est comparé à
-- MOUSE_WORDS (« Rechtsklick » est trouvé par « klick »).
local MOUSE_STEMS = { "[Cc]li[cq]", "[Gg]liss", "[Dd]rag", "[Kk]lick", "[Zz]ieh", "[Aa]rrast", "[Tt]rascin" }

-- Touches de modification avant « + » (« Maj + clic », « Umschalt + Klick », « Mayús + clic »,
-- « Maiusc + clic »).
local CLICK_MODIFIERS = { Maj = true, Alt = true, Ctrl = true, Shift = true, Strg = true, Umschalt = true,
	["Mayús"] = true, Maiusc = true }

-- Couleur active (|cffxxxxxx) à la position pos de text, ou nil (couleur de la ligne).
local function ActiveColor(text, pos)
	local color
	for code, at in text:sub(1, pos - 1):gmatch("()|([cr])") do
		if at == "c" then
			color = text:sub(code, code + 9)
		else
			color = nil
		end
	end
	return color
end

-- Fin de l'expression de souris commençant à first (mot reconnu jusqu'à last) : côté d'un clic
-- (« gauche », « droit », espagnol « izquierdo », « derecho », italien « sinistro », « destro »,
-- portugais « esquerdo », « direito », « duplo »), suite d'un glisser (« /déposer »,
-- « -déposer », « and drop », « und ablegen », « y soltar »).
local CLICK_TAILS = { "^ gauche", "^ droit", "^ izquierdo", "^ derecho", "^ sinistro", "^ destro", "^ esquerdo",
	"^ direito", "^ duplo" }
local DRAG_TAILS = { "^/[Dd]époser", "^%-[Dd]époser", "^ and drop", "^%-and%-drop", "^ und ablegen", "^ y soltar" }

local function ExtendRight(text, last, isDrag)
	for _, tail in ipairs(isDrag and DRAG_TAILS or CLICK_TAILS) do
		local found = text:match(tail, last + 1)
		if found then
			return last + #found
		end
	end
	return last
end

-- Début de l'expression : « right- », « left- », « double- », espagnol « doble » (« Doble clic »),
-- italien « doppio »
-- et touches de modification (« Maj + », « Alt + Maj + »...).
local function ExtendLeft(text, start)
	for _, prefix in ipairs({ "right-", "left-" }) do
		if text:sub(start - #prefix, start - 1):lower() == prefix then
			start = start - #prefix
			break
		end
	end
	for _, prefix in ipairs({ "double-", "doble ", "doppio " }) do
		if text:sub(start - #prefix, start - 1):lower() == prefix then
			start = start - #prefix
			break
		end
	end
	while true do
		local word = text:sub(1, start - 1):match("([%a\128-\255]+) %+ $")
		-- Après un saut de ligne « |n » : « nMaj » → « Maj ».
		if word and word:sub(1, 1) == "n" and text:sub(start - #word - 4, start - #word - 4) == "|" then
			word = word:sub(2)
		end
		if not (word and CLICK_MODIFIERS[word]) then
			return start
		end
		start = start - #word - 3
	end
end

-- Prochain mot de souris à partir de pos : début, fin, vrai si c'est un glisser ; nil s'il n'y en
-- a plus.
local function NextMouseWord(text, pos)
	while true do
		local found
		for _, stem in ipairs(MOUSE_STEMS) do
			local at = text:find(stem, pos)
			if at and (not found or at < found) then
				found = at
			end
		end
		if not found then
			return nil
		end
		-- Mot entier autour du début trouvé (lettres accentuées comprises).
		local first = found
		while first > pos and text:sub(first - 1, first - 1):find("[%a\128-\255]") do
			first = first - 1
		end
		local last = found + #text:match("^[%a\128-\255]*", found) - 1
		local lower = text:sub(first, last):lower()
		local byLanguage = MOUSE_WORDS_BY_LANGUAGE[P.GetLanguage()]
		local kind = MOUSE_WORDS[lower] or (byLanguage and byLanguage[lower]) or (lower:find("^gliss") and "drag")
		if kind and not text:sub(first - 1, first - 1):find("[%a\128-\255]") then
			return first, last, kind == "drag"
		end
		pos = last + 1
	end
end

local function HasMouseStem(text)
	for _, stem in ipairs(MOUSE_STEMS) do
		if text:find(stem) then
			return true
		end
	end
	return false
end

function P.ColorClicks(text)
	if type(text) ~= "string" or (issecretvalue and issecretvalue(text))
		or not HasMouseStem(text) then
		return text
	end
	local out, pos = {}, 1
	while true do
		local first, last, isDrag = NextMouseWord(text, pos)
		if not first then
			break
		end
		last = ExtendRight(text, last, isDrag)
		local start = math.max(ExtendLeft(text, first), pos)
		if text:sub(start - #P.CLICK_COLOR, start - 1) == P.CLICK_COLOR then
			out[#out + 1] = text:sub(pos, last) -- déjà en bleu
		else
			local color = ActiveColor(text, start)
			out[#out + 1] = text:sub(pos, start - 1) .. P.CLICK_COLOR .. text:sub(start, last) .. "|r"
				.. (color or "")
		end
		pos = last + 1
	end
	out[#out + 1] = text:sub(pos)
	return table.concat(out)
end

-- Longueur de ligne des infobulles (caractères visibles) : au-delà, la ligne est coupée entre deux
-- mots, pour une infobulle plus haute que large (2.26.1 ; sans cela, une longue description
-- pouvait s'étaler sur toute la largeur de l'écran).
local TOOLTIP_LINE_CHARS = 60

-- Caractères visibles d'un texte (codes couleur |cAARRGGBB et |r retirés).
local function VisibleLength(text)
	local plain = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
	return strlenutf8(plain)
end

-- Coupe un texte en lignes d'au plus TOOLTIP_LINE_CHARS caractères visibles, entre deux mots
-- (sauts de ligne existants gardés ; un mot plus long reste entier).
local function WrapTooltipText(text)
	if VisibleLength(text) <= TOOLTIP_LINE_CHARS then
		return text
	end
	local paragraphs = {}
	for paragraph in (text:gsub("|n", "\n") .. "\n"):gmatch("(.-)\n") do
		local lines, current = {}, ""
		for word in paragraph:gmatch("%S+") do
			local candidate = current == "" and word or (current .. " " .. word)
			if current ~= "" and VisibleLength(candidate) > TOOLTIP_LINE_CHARS then
				lines[#lines + 1] = current
				current = word
			else
				current = candidate
			end
		end
		lines[#lines + 1] = current
		paragraphs[#paragraphs + 1] = table.concat(lines, "\n")
	end
	return table.concat(paragraphs, "\n")
end

function P.ShowTooltip(tooltip)
	tooltip = tooltip or GameTooltip
	local name = tooltip:GetName()
	for line = 1, name and tooltip:NumLines() or 0 do
		local right = _G[name .. "TextRight" .. line]
		local twoColumns = right and right:IsShown() and (right:GetText() or "") ~= ""
		for _, side in ipairs({ "Left", "Right" }) do
			local fontString = _G[name .. "Text" .. side .. line]
			local text = fontString and fontString:GetText()
			if text and not (issecretvalue and issecretvalue(text)) then
				local ok, colored = pcall(P.ColorClicks, text)
				local result = ok and colored or text
				-- Ligne seule (pas de colonne de droite) : coupée en lignes de longueur standard.
				if side == "Left" and not twoColumns then
					local wrapped, value = pcall(WrapTooltipText, result)
					if wrapped then
						result = value
					end
				end
				if result ~= text then
					fontString:SetText(result)
				end
			end
		end
	end
	tooltip:Show()
	if P.SkinTooltip then
		local ok, changed = pcall(P.SkinTooltip, tooltip) -- l'infobulle s'affiche quoi qu'il arrive
		if not ok then
			P.Debug("Infobulle : " .. tostring(changed))
		elseif changed then
			tooltip:Show() -- taille refaite avec la police du thème
		end
	end
end

-- « Prénom Nom » d'après UnitName, ou le prénom seul.
function P.JoinSurname(name, surname)
	if name and surname and surname ~= "" then
		return name .. SurnameSeparator() .. surname
	end
	return name
end

-- Nom affiché d'un personnage du roster : « Prénom Nom » si son nom de famille est connu
-- (Forever), sinon « Nom-Royaume » (withRealm) ou le nom seul.
function P.GetDisplayName(key, withRealm)
	local entry = P.db.roster[key]
	if not entry or not entry.name then
		return key
	end
	if entry.surname then
		return P.JoinSurname(entry.name, entry.surname)
	end
	return withRealm and key or entry.name
end

-- Version d'une donnée synchronisée : heure serveur (commune à tous les clients), strictement
-- croissante pour que deux modifications dans la même seconde restent ordonnées.
local function NextVersion(current)
	return math.max(GetServerTime(), (current or 0) + 1)
end
P.NextVersion = NextVersion

-- ROSTER. Une entrée retirée n'est pas effacée mais marquée removed = true et versionnée
-- (« pierre tombale ») : la suppression se propage aux autres clients et n'est pas annulée
-- par un client qui avait encore le personnage. P.GetRoster() ne renvoie que les actives.
-- updated : version des ajouts/retraits manuels (cible, /poly remove), synchronisés ; les
-- personnages Polypode s'annoncent eux-mêmes (HELLO) et n'en ont pas besoin.

-- Modification manuelle d'une entrée : nouvelle version puis envoi aux autres Polypode.
local function CharacterChanged(key)
	local entry = P.db.roster[key]
	entry.updated = NextVersion(entry.updated)
	if P.SyncCharacter then
		P.SyncCharacter(key)
	end
end

-- Ajoute/actualise un personnage dans le roster. Sans argument, enregistre le
-- personnage courant. Avec class/level fournis, enregistre un personnage distant
-- (reçu via Sync.lua) ; token : compte Battle.net de ce personnage (entry.token, sert à
-- lister les personnages d'un compte autorisé).
-- surname : nom de famille (WoW Forever), s'il est connu.
function P.AddCharacter(name, realm, class, level, token, surname)
	if name then
		realm = P.ResolveRealm(name, realm, surname)
	end
	name = name or UnitName("player")
	realm = realm or P.GetPlayerRealm()
	local key = P.GetCharKey(name, realm)

	P.db.roster[key] = P.db.roster[key] or {}
	local entry = P.db.roster[key]
	entry.name = name
	entry.realm = realm

	if key == P.GetCharKey() then
		local _, playerClass = UnitClass("player")
		entry.class = playerClass
		entry.level = UnitLevel("player")
		entry.token = P.GetTeamToken() or entry.token
		local _, _, mySurname = P.UnitNameParts("player")
		entry.surname = mySurname
	elseif class then
		entry.class = class
		entry.level = level or entry.level
	end

	-- Un personnage qui s'annonce est bien là : il n'est plus retiré, avec une version plus
	-- récente que la pierre tombale pour qu'elle ne revienne pas par synchro.
	if entry.removed then
		entry.removed = nil
		entry.updated = NextVersion(entry.updated)
	end

	if token then
		entry.token = token
	end
	if surname and surname ~= "" then
		entry.surname = surname
	end
	entry.lastSeen = time()
	P.MergeManualDuplicates(key)
	return key, entry
end

-- Personnages connus (roster actif) d'un compte, par son token : liste de clés triée.
function P.GetTokenCharacters(token)
	local keys = {}
	for key, entry in pairs(P.GetRoster()) do
		if entry.token == token then
			keys[#keys + 1] = key
		end
	end
	table.sort(keys)
	return keys
end

-- Royaume d'une unité joueur, écrit comme GetRealmName (avec espaces) quand il est connu. Lu par
-- GetPlayerInfoByGUID (vide pour notre royaume), sinon par UnitName hors WoW Forever (qui y
-- renvoie le nom de famille) ; un royaume reçu sans espaces est rapproché du nôtre ou de ceux
-- déjà vus dans le roster (les clés viennent des annonces, qui portent GetRealmName).
local function UnitRealm(unit)
	local realm
	local guid = UnitGUID(unit)
	if guid and GetPlayerInfoByGUID then
		local ok, guidRealm = pcall(function()
			return select(7, GetPlayerInfoByGUID(guid))
		end)
		if ok and type(guidRealm) == "string" and guidRealm ~= ""
			and not (issecretvalue and issecretvalue(guidRealm)) then
			realm = guidRealm
		end
	end
	if not realm and not P.HasSurnames() then
		local _, unitRealm = UnitName(unit)
		if unitRealm and unitRealm ~= "" then
			realm = unitRealm
		end
	end
	local own = P.GetPlayerRealm()
	if not realm then
		return own
	end
	local compact = realm:gsub("[%s%-]", "")
	if (own:gsub("[%s%-]", "")) == compact then
		return own
	end
	for _, entry in pairs(P.db.roster) do
		if entry.realm and (entry.realm:gsub("[%s%-]", "")) == compact then
			return entry.realm
		end
	end
	return realm
end

-- Ajoute le joueur ciblé au roster (ex. personnage d'un ami, sans Polypode) et le partage
-- avec les autres Polypode. Renvoie true et la clé, ou false et un message d'erreur.
-- Personnage déjà connu (P.KeyForUnit : prénom et nom de famille sur WoW Forever, royaume
-- ailleurs) : refusé s'il est actif ; un personnage retiré sous la même clé est repris.
function P.AddTargetCharacter()
	if not UnitExists("target") or not UnitIsPlayer("target") then
		return false, L["Ciblez d'abord un joueur."]
	end
	local name, _, surname = P.UnitNameParts("target")
	local knownKey = P.KeyForUnit("target")
	if knownKey and P.GetCharacter(knownKey) then
		return false, L["%s est déjà dans la liste."]:format(knownKey)
	end
	local realm = UnitRealm("target")
	local key = P.GetCharKey(name, realm)
	if P.GetCharacter(key) then
		return false, L["%s est déjà dans la liste."]:format(key)
	end

	local entry = P.db.roster[key] or {}
	P.db.roster[key] = entry
	local _, class = UnitClass("target")
	local level = UnitLevel("target")
	entry.name = name
	entry.realm = realm
	entry.surname = surname or entry.surname
	entry.class = class
	entry.level = level and level > 0 and level or entry.level
	entry.removed = nil
	entry.lastSeen = time()
	CharacterChanged(key)
	return true, key
end

-- Importe un personnage (liste collée dans la fenêtre d'import, UI_Import.lua) comme un ajout
-- manuel partagé avec les autres Polypode. Un personnage déjà connu n'est pas touché, un
-- personnage retiré n'est pas recréé (seule sa connexion le fait revenir) : importer deux fois
-- la même liste ne change rien. Renvoie "added", "known" ou "removed", et la clé.
function P.ImportCharacter(name, realm, class, level, token)
	local key = P.GetCharKey(name, realm)
	local entry = P.db.roster[key]
	if entry then
		return entry.removed and "removed" or "known", key
	end
	P.db.roster[key] = { name = name, realm = realm, class = class, level = level, token = token }
	CharacterChanged(key)
	return "added", key
end

-- Retire un personnage du roster (pierre tombale synchronisée). Renvoie true si retiré.
-- DONNÉES LIÉES À UN PERSONNAGE (point d'extension des addons compagnons) : chacun déclare ce
-- qu'il garde d'un personnage, pour que sa suppression (Maj + clic dans « Personnages
-- disponibles ») l'efface aussi. handler = { name, describe = fn(clé) → texte ou nil (rien de
-- gardé), remove = fn(clé, fromSync), merge = fn(de, vers) facultatif (2.32.0, fusion de deux
-- fiches d'un même personnage, P.MergeCharacters : reporter les données de « de » vers « vers ») } ; fromSync vrai quand la suppression vient d'un autre
-- client (ne pas renvoyer ce que ce client propage déjà lui-même).
local characterDataHandlers = {}

function P.RegisterCharacterData(handler)
	characterDataHandlers[#characterDataHandlers + 1] = handler
end

-- Ce qui sera supprimé avec le personnage : lignes « module : description ».
function P.DescribeCharacterData(key)
	local lines = {}
	local teams = P.GetCharacterTeams(key)
	if #teams > 0 then
		lines[#lines + 1] = L["Polypode : membre de %s"]:format(table.concat(teams, ", "))
	end
	if P.GetCharacterAccount(key) then
		lines[#lines + 1] = L["Polypode : compte WoW « %s »"]:format(P.GetCharacterAccount(key))
	end
	for _, handler in ipairs(characterDataHandlers) do
		local ok, text = pcall(handler.describe, key)
		if ok and text then
			lines[#lines + 1] = L["%s : %s"]:format(handler.name, text)
		end
	end
	return lines
end

-- Efface les données des addons compagnons (une erreur de l'un n'arrête pas les autres).
local function RemoveCharacterData(key, fromSync)
	for _, handler in ipairs(characterDataHandlers) do
		local ok, err = pcall(handler.remove, key, fromSync)
		if not ok then
			P.Debug("Suppression des données de " .. key .. " (" .. tostring(handler.name) .. ") : " .. tostring(err))
		end
	end
end

function P.RemoveCharacter(key)
	local entry = P.GetCharacter(key)
	if not entry then
		return false
	end
	entry.removed = true
	CharacterChanged(key)
	-- Un personnage retiré du roster ne reste membre (ni leader) d'aucune équipe.
	for name in pairs(P.GetTeams()) do
		P.RemoveTeamMember(name, key)
	end
	-- Ni rangé dans un compte WoW nommé (versionné, synchronisé), ni gardé par les compagnons.
	if P.GetCharacterAccount(key) then
		P.SetCharacterAccount(key, nil)
	end
	RemoveCharacterData(key, false)
	return true
end

-- Entrée active du roster, ou nil (absente ou retirée).
function P.GetCharacter(key)
	local entry = key and P.db.roster[key]
	if entry and not entry.removed then
		return entry
	end
end

-- Roster actif : { [nom-royaume] = entrée }, sans les personnages retirés.
function P.GetRoster()
	local roster = {}
	for key, entry in pairs(P.db.roster) do
		if not entry.removed then
			roster[key] = entry
		end
	end
	return roster
end

-- Applique une entrée de roster reçue d'un autre client (Sync.lua), sans la renvoyer :
-- seulement si sa version est plus récente que la locale. Les équipes ne sont pas
-- touchées : le client d'origine synchronise lui-même ses équipes modifiées.
-- Renvoie true si appliqué.
function P.ApplyCharacterSync(key, updated, removed, name, realm, class, level)
	local entry = P.db.roster[key]
	if entry and (entry.updated or 0) >= updated then
		return false
	end
	entry = entry or {}
	P.db.roster[key] = entry
	local wasActive = not entry.removed and entry.name ~= nil
	entry.name = name
	entry.realm = realm
	entry.class = class or entry.class
	entry.level = level or entry.level
	entry.removed = removed or nil
	entry.updated = updated
	entry.lastSeen = entry.lastSeen or time()
	-- Supprimé sur un autre client : les données des compagnons gardées ici partent aussi.
	if removed and wasActive then
		RemoveCharacterData(key, true)
	end
	return true
end

-- Toute modification locale d'une équipe passe par ici : horodatage (heure serveur, commune
-- à tous les clients) puis envoi aux autres Polypode. Indispensable quand plusieurs clients
-- partagent le même fichier de sauvegarde (jonctions entre comptes) : chacun le réécrit en
-- entier à la déconnexion, il faut donc que tous aient la même version en mémoire.
local function TeamChanged(teamName)
	local team = P.db.teams[teamName]
	team.updated = NextVersion(team.updated)
	if P.SyncTeam then
		P.SyncTeam(teamName)
	end
end

-- DOUBLONS : un personnage ajouté à la main (« Ajouter la cible », sans token) sous un mauvais
-- royaume — avant 2.15.0 sur WoW Forever, celui du personnage qui l'ajoutait, UnitName y
-- renvoyant le nom de famille à la place du royaume — est remplacé par sa vraie entrée dès
-- qu'il s'annonce (entrée avec token) : ses places dans les équipes (et le rôle de leader) sont
-- reprises, puis le doublon est retiré (pierre tombale synchronisée). Même personnage : même
-- prénom et même nom de famille (WoW Forever), sinon même prénom et même royaume sans espaces.
local function SamePerson(a, b)
	if a.name ~= b.name then
		return false
	end
	if P.HasSurnames() and a.surname and b.surname then
		return a.surname == b.surname
	end
	return ((a.realm or ""):gsub("%s", "")) == ((b.realm or ""):gsub("%s", ""))
end

function P.MergeManualDuplicates(key)
	local entry = P.GetCharacter(key)
	if not entry or not entry.token then
		return
	end
	for otherKey, other in pairs(P.db.roster) do
		if otherKey ~= key and not other.removed and not other.token and SamePerson(entry, other) then
			for teamName, team in pairs(P.GetTeams()) do
				if team.members and team.members[otherKey] then
					team.members[otherKey] = nil
					team.members[key] = true
					if team.leader == otherKey then
						team.leader = key
					end
					TeamChanged(teamName)
				end
			end
			P.RemoveCharacter(otherKey)
			P.Debug("Doublon " .. otherKey .. " remplacé par " .. key)
		end
	end
end

-- Fiches au royaume vide (doublons « Prénom- », voir KnownRealm), à la connexion : une fiche qui a
-- un double au royaume connu (même personnage, SamePerson) y est fusionnée par P.MergeCharacters
-- (places d'équipe reprises, données des modules reportées par leur merge, rien d'effacé). Sans
-- double, elle est gardée : c'est alors le seul nom connu du personnage (créé depuis la mise à jour
-- du jeu, royaume toujours vide), et la retirer effaçait ses données dans les modules (2.35.1 :
-- sauvegarde de Polypode Profil perdue à la connexion d'un autre personnage). Jamais la nôtre.
function P.RemoveEmptyRealmCharacters()
	local own = P.GetCharKey()
	local keys = {}
	for key, entry in pairs(P.db.roster) do
		if entry.realm == "" and not entry.removed and key ~= own then
			keys[#keys + 1] = key
		end
	end
	for _, key in ipairs(keys) do
		local entry = P.GetCharacter(key)
		for otherKey, other in pairs(P.GetRoster()) do
			if entry and otherKey ~= key and other.realm and other.realm ~= "" and SamePerson(entry, other) then
				if P.MergeCharacters(otherKey, key) then
					P.Debug("Doublon au royaume vide fusionné : " .. key .. " dans " .. otherKey)
				end
				break
			end
		end
	end
end

-- DOUBLONS PROBABLES (2.32.0, WoW Forever) : plusieurs fiches actives de même prénom et même nom de
-- famille (noms uniques par région), nées d'un royaume qui change ou arrive vide (mise à jour du
-- jeu, sauvegarde). Proposés à la fusion à la connexion (UI_Duplicates.lua) ; un groupe refusé
-- (P.db.duplicateIgnored[id]) n'est plus proposé, la fusion reste possible depuis la liste. Sur
-- Retail, même prénom sur deux royaumes = deux personnages : rien n'est proposé.

-- Groupes de clés d'un même personnage (au moins deux), clés triées ; groupes triés.
function P.GetDuplicateGroups()
	local groups = {}
	if not P.HasSurnames() then
		return groups
	end
	local byPerson = {}
	for key, entry in pairs(P.db.roster) do
		if not entry.removed and entry.name and entry.surname and entry.surname ~= "" then
			local id = entry.name .. "\031" .. entry.surname
			byPerson[id] = byPerson[id] or {}
			table.insert(byPerson[id], key)
		end
	end
	for _, keys in pairs(byPerson) do
		if #keys > 1 then
			table.sort(keys)
			groups[#groups + 1] = keys
		end
	end
	table.sort(groups, function(a, b)
		return a[1] < b[1]
	end)
	return groups
end

-- Groupe de doublons contenant key, ou nil.
function P.GetDuplicatesOf(key)
	for _, keys in ipairs(P.GetDuplicateGroups()) do
		for _, other in ipairs(keys) do
			if other == key then
				return keys
			end
		end
	end
end

-- Identifiant d'un groupe : ses clés triées ; un nouveau doublon fait un autre groupe (reproposé).
local function GroupId(keys)
	local sorted = {}
	for i, key in ipairs(keys) do
		sorted[i] = key
	end
	table.sort(sorted)
	return table.concat(sorted, "|")
end

function P.IsDuplicateGroupIgnored(keys)
	return P.db.duplicateIgnored[GroupId(keys)] == true
end

function P.IgnoreDuplicateGroup(keys)
	P.db.duplicateIgnored[GroupId(keys)] = true
end

-- Fiche à garder par défaut : le personnage joué, sinon celle rangée dans un compte WoW, sinon la
-- plus récemment vue.
function P.DefaultMergeKeep(keys)
	local own = P.GetCharKey()
	local best, bestScore
	for _, key in ipairs(keys) do
		if key == own then
			return key
		end
		local entry = P.db.roster[key]
		local score = (P.GetCharacterAccount(key) and 1e12 or 0) + (entry and entry.lastSeen or 0)
		if not bestScore or score > bestScore then
			best, bestScore = key, score
		end
	end
	return best
end

-- Fusionne la fiche fromKey dans keepKey : champs manquants recopiés (nom de famille, classe,
-- compte Battle.net), niveau et dernière connexion les plus hauts, compte WoW nommé repris s'il
-- manque, places dans les équipes et rôle de leader repris ; fromKey devient une pierre tombale
-- synchronisée. Données des modules : handler.merge(de, vers) s'il existe, sinon laissées telles
-- quelles (rien d'effacé). Renvoie true et la copie d'avant fusion (pour P.UndoLastMerge), ou
-- false et un message.
function P.MergeCharacters(keepKey, fromKey)
	local keep, from = P.GetCharacter(keepKey), P.GetCharacter(fromKey)
	if not keep or not from or keepKey == fromKey or fromKey == P.GetCharKey() or not SamePerson(keep, from) then
		return false, L["Fusion impossible : fiches absentes ou personnages différents."]
	end
	local backup = { keep = keepKey, from = fromKey, entry = CopyTable(from), teams = {},
		account = P.GetCharacterAccount(fromKey) }
	for _, field in ipairs({ "surname", "class", "token" }) do
		if keep[field] == nil then
			keep[field] = from[field]
		end
	end
	keep.level = math.max(keep.level or 0, from.level or 0)
	keep.lastSeen = math.max(keep.lastSeen or 0, from.lastSeen or 0)
	if backup.account and not P.GetCharacterAccount(keepKey) then
		P.SetCharacterAccount(keepKey, backup.account)
		backup.accountMoved = true
	end
	for teamName, team in pairs(P.GetTeams()) do
		if team.members and team.members[fromKey] then
			backup.teams[teamName] = { leader = team.leader == fromKey, keepWasMember = team.members[keepKey] == true }
			team.members[fromKey] = nil
			team.members[keepKey] = true
			if team.leader == fromKey then
				team.leader = keepKey
			end
			TeamChanged(teamName)
		end
	end
	if backup.account then
		P.SetCharacterAccount(fromKey, nil)
	end
	from.removed = true
	CharacterChanged(fromKey)
	for _, handler in ipairs(characterDataHandlers) do
		if handler.merge then
			local ok, err = pcall(handler.merge, fromKey, keepKey)
			if not ok then
				P.Debug("Fusion des données de " .. fromKey .. " (" .. tostring(handler.name) .. ") : " .. tostring(err))
			end
		end
	end
	P.Debug("Fiche " .. fromKey .. " fusionnée dans " .. keepKey)
	return true, backup
end

-- Fusionne dans keepKey toutes les autres fiches de keys ; P.db.lastMerge = liste des copies
-- (annulées ensemble par P.UndoLastMerge). Renvoie le nombre de fiches fusionnées et les erreurs.
function P.MergeCharacterGroup(keepKey, keys)
	local backups, errors = {}, {}
	for _, key in ipairs(keys) do
		if key ~= keepKey then
			local ok, result = P.MergeCharacters(keepKey, key)
			if ok then
				backups[#backups + 1] = result
			else
				errors[#errors + 1] = result
			end
		end
	end
	if #backups > 0 then
		P.db.lastMerge = backups
	end
	return #backups, errors
end

-- Rétablit une fiche fusionnée (copie de P.MergeCharacters) : fiche, compte WoW et équipes.
local function UndoMerge(backup)
	local entry = P.db.roster[backup.from]
	if not entry then
		return
	end
	local tombstone = entry.updated
	wipe(entry)
	for field, value in pairs(backup.entry) do
		entry[field] = value
	end
	entry.removed = nil
	entry.updated = tombstone
	CharacterChanged(backup.from) -- version plus récente que la pierre tombale
	if backup.account then
		P.SetCharacterAccount(backup.from, backup.account)
		if backup.accountMoved then
			P.SetCharacterAccount(backup.keep, nil)
		end
	end
	for teamName, state in pairs(backup.teams) do
		local team = P.GetTeams()[teamName]
		if team and team.members then
			team.members[backup.from] = true
			if not state.keepWasMember then
				team.members[backup.keep] = nil
			end
			if state.leader then
				team.leader = backup.from
			end
			TeamChanged(teamName)
		end
	end
end

-- Annule la dernière fusion (/poly annuler-fusion), toutes ses fiches ; le groupe n'est plus
-- proposé à la connexion. Renvoie true et les fiches rétablies (texte), ou false et un message.
function P.UndoLastMerge()
	local backups = P.db.lastMerge
	if type(backups) ~= "table" or #backups == 0 then
		return false, L["Aucune fusion à annuler."]
	end
	local keys, restored = { backups[1].keep }, {}
	for i = #backups, 1, -1 do
		UndoMerge(backups[i])
		keys[#keys + 1] = backups[i].from
		restored[#restored + 1] = backups[i].from
	end
	P.db.lastMerge = nil
	P.IgnoreDuplicateGroup(keys)
	return true, table.concat(restored, ", ")
end

-- Équipe active (ni absente ni supprimée), ou nil. Une équipe supprimée reste dans
-- P.db.teams comme pierre tombale versionnée (removed = true), pour que la suppression
-- l'emporte sur les copies plus anciennes des autres clients : toute décision passe par ici.
local function ActiveTeam(teamName)
	local team = teamName and P.db.teams[teamName]
	if team and not team.removed then
		return team
	end
end

-- Crée une équipe (ou recrée une équipe supprimée, avec une version plus récente que sa
-- pierre tombale). Renvoie true, ou false et un message d'erreur à afficher.
-- Vérifie un nom d'équipe saisi. Renvoie le nom nettoyé, ou nil et un message d'erreur.
-- « : » exclu : le nouveau nom d'une équipe renommée voyage dans un champ de message TEAM.
local function CheckTeamName(name)
	name = strtrim(name or "")
	if name == "" then
		return nil, L["Nom d'équipe vide."]
	end
	if name:find(":", 1, true) then
		return nil, L["Nom d'équipe invalide : pas de « : »."]
	end
	if ActiveTeam(name) then
		return nil, L["L'équipe « %s » existe déjà."]:format(name)
	end
	return name
end

function P.CreateTeam(name)
	local err
	name, err = CheckTeamName(name)
	if not name then
		return false, err
	end
	local old = P.db.teams[name]
	P.db.teams[name] = { name = name, members = {}, updated = old and old.updated, created = GetServerTime() }
	TeamChanged(name)
	return true, name -- nom nettoyé (espaces retirés), pour la suite de la création
end

-- Supprime une équipe (pierre tombale synchronisée). Renvoie true si supprimée.
function P.DeleteTeam(teamName)
	if not ActiveTeam(teamName) then
		return false
	end
	local old = P.db.teams[teamName]
	P.db.teams[teamName] = { name = teamName, members = {}, removed = true, updated = old.updated }
	TeamChanged(teamName)
	return true
end

-- Renomme une équipe : recréée sous le nouveau nom (membres et leader conservés), l'ancien
-- nom devient une pierre tombale qui retient le nouveau (renamedTo) : les personnages qui
-- l'avaient sélectionnée suivent le renommage (P.GetSelectedTeam), même reçu plus tard par
-- synchro. Renvoie true et le nouveau nom, ou false et un message d'erreur.
function P.RenameTeam(oldName, newName)
	local team = ActiveTeam(oldName)
	if not team then
		return false, L["Équipe introuvable."]
	end
	if strtrim(newName or "") == oldName then
		return false, L["Le nom n'a pas changé."]
	end
	local err
	newName, err = CheckTeamName(newName)
	if not newName then
		return false, err
	end
	local previous = P.db.teams[newName] -- pierre tombale éventuelle : sa version est dépassée
	local members = {}
	for key in pairs(team.members or {}) do
		members[key] = true
	end
	P.db.teams[newName] = { name = newName, members = members, leader = team.leader,
		updated = previous and previous.updated, created = team.created }
	TeamChanged(newName)
	P.db.teams[oldName] = { name = oldName, members = {}, removed = true, renamedTo = newName,
		updated = team.updated }
	TeamChanged(oldName)
	return true, newName
end

-- Vrai si l'équipe est une pierre tombale (supprimée), pour la synchro.
function P.IsTeamRemoved(teamName)
	local team = teamName and P.db.teams[teamName]
	return team ~= nil and team.removed == true
end

-- Équipes actives : { [nom] = équipe }, sans les équipes supprimées.
function P.GetTeams()
	local teams = {}
	for name, team in pairs(P.db.teams) do
		if not team.removed then
			teams[name] = team
		end
	end
	return teams
end

-- Membres d'une équipe : ensemble { [nom-royaume] = true }, ou nil si l'équipe n'existe pas.
-- Les équipes créées avant l'ajout des membres reçoivent un ensemble vide.
function P.GetTeamMembers(teamName)
	local team = ActiveTeam(teamName)
	if not team then
		return nil
	end
	team.members = team.members or {}
	return team.members
end

function P.AddTeamMember(teamName, key)
	local members = P.GetTeamMembers(teamName)
	if members and P.GetCharacter(key) and not members[key] then
		members[key] = true
		TeamChanged(teamName)
	end
end

-- Noms des équipes dont le personnage est membre, triés par ordre alphabétique.
function P.GetCharacterTeams(key)
	local names = {}
	for name, team in pairs(P.GetTeams()) do
		if team.members and team.members[key] then
			names[#names + 1] = name
		end
	end
	table.sort(names)
	return names
end

-- Retire un membre ; s'il était leader de l'équipe, l'équipe n'a plus de leader.
function P.RemoveTeamMember(teamName, key)
	local members = P.GetTeamMembers(teamName)
	if members and members[key] then
		members[key] = nil
		local team = P.db.teams[teamName]
		if team.leader == key then
			team.leader = nil
		end
		TeamChanged(teamName)
	end
end

-- Leader d'une équipe (clé nom-royaume), ou nil.
function P.GetTeamLeader(teamName)
	local team = ActiveTeam(teamName)
	return team and team.leader
end

-- Horodatage de la dernière modification d'une équipe (0 si inconnu : équipe antérieure
-- à la synchro automatique). Aussi pour une pierre tombale.
function P.GetTeamUpdated(teamName)
	local team = teamName and P.db.teams[teamName]
	return team and team.updated or 0
end

-- Applique une définition d'équipe reçue d'un autre client (Sync.lua), sans la renvoyer.
-- reset = true : premier fragment d'une version ; appliqué seulement si cette version est
-- plus récente que la version locale (une copie ancienne n'écrase jamais une récente) : les
-- membres sont remplacés. reset = false : fragment suivant ; appliqué seulement si la
-- version locale est celle du premier fragment (les membres s'ajoutent).
-- Les membres sont pris tels quels, même absents du roster local. removed = true : pierre
-- tombale (équipe supprimée), en un seul fragment ; leader porte alors le nouveau nom si
-- l'équipe a été renommée (renamedTo). Renvoie true si appliqué.
function P.ApplyTeamSync(teamName, updated, reset, leader, memberKeys, removed)
	local team = P.db.teams[teamName]
	if reset then
		if team and P.GetTeamUpdated(teamName) >= updated then
			return false
		end
		-- La date de création (TEAMINFO, P.ApplyTeamCreated) survit aux nouvelles versions.
		team = { name = teamName, members = {}, updated = updated,
			created = not removed and team and team.created or nil }
		if removed then
			team.removed, team.renamedTo = true, leader
		else
			team.leader = leader
		end
		P.db.teams[teamName] = team
	elseif not team or team.removed or team.updated ~= updated then
		return false
	end
	for _, key in ipairs(memberKeys) do
		team.members[key] = true
	end
	return true
end

-- Crée une équipe pour un personnage, qui en devient membre et leader. Nom : celui du
-- personnage (P.GetDisplayName), ou suivi de « _1 », « _2 »... s'il est déjà pris par une
-- équipe active. Renvoie le nom de l'équipe, ou nil et un message d'erreur.
function P.CreateTeamWithLeader(key)
	local base = P.GetDisplayName(key)
	local name, index = base, 0
	while P.GetTeams()[name] do
		index = index + 1
		name = base .. "_" .. index
	end
	local ok, err = P.CreateTeam(name)
	if not ok then
		return nil, err
	end
	P.AddTeamMember(name, key)
	P.SetTeamLeader(name, key)
	return name
end

-- Date de création d'une équipe active (heure serveur), ou nil (équipe créée avant que
-- Polypode ne l'enregistre).
function P.GetTeamCreated(teamName)
	local team = ActiveTeam(teamName)
	return team and team.created
end

-- Applique une date de création reçue d'un autre client (TEAMINFO) : la plus ancienne connue
-- l'emporte (elle ne change jamais). Renvoie true si appliquée.
function P.ApplyTeamCreated(teamName, created)
	local team = ActiveTeam(teamName)
	if not team or (team.created and team.created <= created) then
		return false
	end
	team.created = created
	return true
end

-- Désigne le leader d'une équipe ; il doit en être membre.
function P.SetTeamLeader(teamName, key)
	local members = P.GetTeamMembers(teamName)
	if members and members[key] and P.db.teams[teamName].leader ~= key then
		P.db.teams[teamName].leader = key
		TeamChanged(teamName)
	end
end

-- Équipe sélectionnée pour ce personnage (P.charDb.selectedTeam), ou nil si aucune ou si
-- elle n'existe pas (encore) localement.
-- COMPTES AUTORISÉS ---------------------------------------------------------------------

-- Vrai si les messages portant ce token sont acceptés : le nôtre, ou un compte autorisé.
function P.IsTokenTrusted(token)
	if not token then
		return false
	end
	if token == P.GetTeamToken() then
		return true
	end
	local entry = P.db.trustedTokens[token]
	return entry ~= nil and not entry.removed
end

-- Comptes autorisés actifs, triés par libellé : liste de { token, label }.
function P.GetTrustedTokens()
	local list = {}
	for token, entry in pairs(P.db.trustedTokens) do
		if not entry.removed then
			list[#list + 1] = { token = token, label = entry.label or "?" }
		end
	end
	table.sort(list, function(a, b)
		return a.label < b.label
	end)
	return list
end

-- Modification locale d'une autorisation : nouvelle version puis envoi aux autres clients.
local function TrustChanged(token)
	local entry = P.db.trustedTokens[token]
	entry.updated = NextVersion(entry.updated)
	if P.SyncTrust then
		P.SyncTrust(token)
	end
end

-- Autorise un autre compte (token), label : personnage vu à ce moment.
function P.TrustToken(token, label)
	local entry = P.db.trustedTokens[token] or {}
	P.db.trustedTokens[token] = entry
	entry.label = label
	entry.removed = nil
	TrustChanged(token)
end

-- Retire l'autorisation d'un compte (pierre tombale synchronisée). Renvoie true si retiré.
function P.UntrustToken(token)
	local entry = P.db.trustedTokens[token]
	if not entry or entry.removed then
		return false
	end
	entry.removed = true
	TrustChanged(token)
	return true
end

-- Applique une autorisation reçue d'un autre client de ce compte, si plus récente.
function P.ApplyTrustSync(token, updated, removed, label)
	local entry = P.db.trustedTokens[token]
	if entry and (entry.updated or 0) >= updated then
		return false
	end
	entry = entry or {}
	P.db.trustedTokens[token] = entry
	entry.label = label
	entry.removed = removed or nil
	entry.updated = updated
	return true
end

-- COMPTES WOW NOMMÉS -------------------------------------------------------------------

-- Compte WoW nommé à la main d'un personnage, ou nil (« Compte non renseigné », cf. UI_Main.lua).
function P.GetCharacterAccount(key)
	local entry = key and P.db.accountLabels[key]
	return entry and entry.label
end

-- Noms des comptes WoW utilisés, triés.
function P.GetAccountLabels()
	local seen, labels = {}, {}
	for _, entry in pairs(P.db.accountLabels) do
		if entry.label and not seen[entry.label] then
			seen[entry.label] = true
			labels[#labels + 1] = entry.label
		end
	end
	table.sort(labels)
	return labels
end

-- Range un personnage dans un compte WoW nommé (label), ou le retire de tout compte (label nil
-- ou vide) ; nouvelle version puis envoi aux autres clients.
function P.SetCharacterAccount(key, label)
	label = label and strtrim(label) or ""
	label = label ~= "" and label or nil
	local entry = P.db.accountLabels[key] or {}
	P.db.accountLabels[key] = entry
	if entry.label == label and entry.updated then
		return
	end
	entry.label = label
	entry.updated = NextVersion(entry.updated)
	if P.SyncAccountLabel then
		P.SyncAccountLabel(key)
	end
end

-- Renomme un compte WoW nommé : tous ses personnages passent sous le nouveau nom (chacun
-- versionné et synchronisé, comme P.SetCharacterAccount) ; un nom déjà utilisé fusionne les
-- deux comptes. Renvoie true et le nombre de personnages, ou false et un message d'erreur.
function P.RenameAccount(oldLabel, newLabel)
	newLabel = strtrim(newLabel or "")
	if newLabel == "" then
		return false, L["Nom de compte vide."]
	end
	if newLabel == oldLabel then
		return false, L["Le nom n'a pas changé."]
	end
	local keys = {}
	for key, entry in pairs(P.db.accountLabels) do
		if entry.label == oldLabel then
			keys[#keys + 1] = key
		end
	end
	for _, key in ipairs(keys) do
		P.SetCharacterAccount(key, newLabel)
	end
	return true, #keys
end

-- Applique un rangement reçu d'un autre client, s'il est plus récent. Renvoie true si appliqué.
function P.ApplyAccountLabelSync(key, updated, label)
	local entry = P.db.accountLabels[key]
	if entry and (entry.updated or 0) >= updated then
		return false
	end
	P.db.accountLabels[key] = { label = label ~= "" and label or nil, updated = updated }
	return true
end

-- CANAL DÉDIÉ ---------------------------------------------------------------------------

-- Nom du canal dédié ("" si désactivé).
function P.GetSyncChannelName()
	return P.db.syncChannel.name or ""
end

-- Vérifie un nom de canal saisi. Renvoie le nom nettoyé ("" = désactiver), ou nil et un
-- message d'erreur. Un canal personnalisé WoW : pas d'espace, ne commence pas par un
-- chiffre (sinon confondu avec un numéro de canal), 31 caractères au plus ; « : » exclu
-- (séparateur des messages Polypode).
function P.CheckSyncChannelName(name)
	name = strtrim(name or "")
	if name == "" then
		return ""
	end
	if name:find("[%s:]") then
		return nil, L["Nom de canal invalide : pas d'espace ni de « : »."]
	end
	if name:find("^%d") then
		return nil, L["Nom de canal invalide : il ne doit pas commencer par un chiffre."]
	end
	if #name > 31 then
		return nil, L["Nom de canal trop long (31 caractères au plus)."]
	end
	return name
end

-- Change le canal dédié (saisie locale) : nouvelle version, rejoint le canal et partage le
-- réglage avec les autres clients. Renvoie true, ou false et un message d'erreur.
function P.SetSyncChannel(name)
	local cleaned, err = P.CheckSyncChannelName(name)
	if not cleaned then
		return false, err
	end
	local setting = P.db.syncChannel
	if cleaned == setting.name then
		return true
	end
	local previous = setting.name
	setting.name = cleaned
	setting.updated = NextVersion(setting.updated)
	if P.ApplySyncChannel then
		P.ApplySyncChannel(previous)
	end
	if P.SyncChannelSetting then
		P.SyncChannelSetting()
	end
	return true
end

-- Applique un réglage de canal reçu d'un autre client, s'il est plus récent (sans le
-- renvoyer). Renvoie true si appliqué.
function P.ApplyChannelSettingSync(name, updated)
	local setting = P.db.syncChannel
	local cleaned = P.CheckSyncChannelName(name)
	if not cleaned or (setting.updated or 0) >= updated then
		return false
	end
	local previous = setting.name
	setting.name = cleaned
	setting.updated = updated
	if P.ApplySyncChannel then
		P.ApplySyncChannel(previous)
	end
	return true
end

-- Une équipe sélectionnée puis renommée (ici ou sur un autre client) est suivie sous son
-- nouveau nom, et le choix mémorisé mis à jour.
function P.GetSelectedTeam()
	local name = P.charDb and P.charDb.selectedTeam
	for _ = 1, 10 do -- chaîne de renommages, bornée
		local team = name and P.db.teams[name]
		if not team or not team.removed or not team.renamedTo then
			break
		end
		name = team.renamedTo
	end
	if ActiveTeam(name) then
		P.charDb.selectedTeam = name
		return name
	end
end

-- Vrai si ce personnage est le leader de son équipe sélectionnée.
function P.IsTeamLeader()
	local team = P.GetSelectedTeam()
	return team ~= nil and P.GetTeamLeader(team) == P.GetCharKey()
end

-- Raison pour laquelle ce personnage ne peut pas inviter l'équipe, ou nil s'il le peut :
-- seul le leader de l'équipe invite, et il faut un autre membre que soi. Règle commune au
-- bouton « Inviter l'équipe » et au raccourci clavier.
function P.GetInviteBlockedReason(teamName)
	if not teamName then
		return L["Sélectionnez d'abord une équipe."]
	end
	local leader = P.GetTeamLeader(teamName)
	if not leader then
		return L["L'équipe n'a pas de leader : clic gauche sur un de ses personnages pour le désigner."]
	end
	if leader ~= P.GetCharKey() then
		return L["Seul le leader de l'équipe (%s) peut inviter l'équipe."]:format(leader)
	end
	for key in pairs(P.GetTeamMembers(teamName) or {}) do
		if key ~= P.GetCharKey() then
			return nil
		end
	end
	return L["L'équipe ne compte aucun autre membre que vous."]
end

-- Nom à passer aux API qui ciblent un joueur (invitation, chuchotement addon) : "Nom" sur
-- notre royaume, sinon "Nom-Royaume" avec le royaume sous sa forme courte (sans espaces ni
-- tirets, ex. "ArgentDawn"). entry : entrée du roster.
-- WoW Forever (noms uniques par région, pas de royaume dans les noms) : « Prénom Nom », la forme
-- que le jeu donne à l'expéditeur des messages addon (bêta 1.60.1 ; « Prénom-Nom » avant) et
-- qu'attendent les invitations, si le nom de famille est connu (celui de l'entrée, sinon celui
-- du roster pour une entrée reconstruite depuis une clé).
function P.GetTargetName(entry)
	if P.HasSurnames() then
		local surname = entry.surname
		if not surname and entry.name and entry.realm and P.db then
			local known = P.db.roster[entry.name .. "-" .. entry.realm]
			surname = known and known.surname
		end
		if surname and surname ~= "" then
			return P.JoinSurname(entry.name, surname)
		end
	end
	if entry.realm == P.GetPlayerRealm() then
		return entry.name
	end
	return entry.name .. "-" .. (entry.realm:gsub("[%s%-]", ""))
end

-- Nom complet d'un joueur pour comparer deux noms (expéditeur, destinataire, clients connectés).
-- Retail : "Nom-Royaume" (royaume court ajouté s'il manque). WoW Forever : « Prénom Nom », sans
-- royaume ; l'ancienne forme « Prénom-Nom » y est ramenée. Avant 2.15.3, le royaume était ajouté
-- à « Prénom Nom » (« Naomi Nagatà-CAMWOWEU4Realm7PvE ») : chuchotements perdus, client jamais vu.
function P.FullName(name)
	if P.HasSurnames() then
		local first, surname = name:match("^([^%s%-]+)[%s%-](.+)$")
		return first and P.JoinSurname(first, surname) or name
	end
	if not name:find("-", 1, true) then
		local realm = GetNormalizedRealmName and GetNormalizedRealmName() or ""
		if realm == "" then
			realm = P.GetPlayerRealm():gsub("[%s%-]", "")
		end
		return name .. "-" .. realm
	end
	return name
end

-- Nom à passer à C_PartyInfo.InviteUnit et aux macros /follow, /assist : sur WoW Forever (noms
-- uniques par région), le jeu les attend en « Prénom Nom » (comme le menu contextuel de Blizzard),
-- ni « Prénom-Royaume » ni « Prénom-Nom » (« unité inconnue ») ; repli sur P.GetTargetName si le
-- nom de famille n'est pas connu, et sur Retail.
function P.GetInviteName(entry)
	if P.HasSurnames() and entry.surname and entry.surname ~= "" then
		return P.JoinSurname(entry.name, entry.surname)
	end
	return P.GetTargetName(entry)
end

-- UNITÉS DU GROUPE ET ROSTER : un personnage du roster est reconnu sur une unité par son
-- prénom et son royaume, ou sur WoW Forever par son prénom et son nom de famille (UnitName y
-- renvoie le nom de famille à la place du royaume, et les noms y sont uniques par région).
-- Royaumes comparés sans espaces (ceux de UnitName n'en ont pas, ceux de GetRealmName oui).

-- Vrai si l'unité (nom déjà lu par P.UnitNameParts) est le personnage entry du roster.
local function UnitMatchesEntry(entry, name, realm, surname)
	if name ~= entry.name then
		return false
	end
	if P.HasSurnames() and surname and entry.surname then
		return surname == entry.surname
	end
	return ((realm or P.GetPlayerRealm()):gsub("%s", "")) == ((entry.realm or ""):gsub("%s", ""))
end

-- Prénom, royaume et nom de famille lisibles d'une unité, ou nil (nom secret, unité vide).
local function ReadableNameParts(unit)
	local name, realm, surname = P.UnitNameParts(unit)
	if not name or (issecretvalue and (issecretvalue(name) or issecretvalue(realm) or issecretvalue(surname))) then
		return nil
	end
	return name, realm, surname
end

-- Unités du groupe ou du raid, « player » compris (noms préparés une fois : la barre
-- d'équipe les parcourt plusieurs fois par seconde).
local PARTY_UNITS, RAID_UNITS = {}, {}
for i = 1, 4 do
	PARTY_UNITS[i] = "party" .. i
end
for i = 1, 40 do
	RAID_UNITS[i] = "raid" .. i
end

local function GroupUnits()
	local units = { "player" }
	local list, count = PARTY_UNITS, GetNumSubgroupMembers()
	if IsInRaid() then
		list, count = RAID_UNITS, GetNumGroupMembers()
	end
	for i = 1, math.min(count, #list) do
		units[#units + 1] = list[i]
	end
	return units
end

-- Clé de roster du personnage affiché par unit, ou nil s'il n'est pas dans le roster.
function P.KeyForUnit(unit)
	local name, realm, surname = ReadableNameParts(unit)
	if not name then
		return nil
	end
	for key, entry in pairs(P.db.roster) do
		if UnitMatchesEntry(entry, name, realm, surname) then
			return key
		end
	end
end

-- Unité du groupe (player, partyN, raidN) du personnage key, ou nil s'il n'est pas groupé.
function P.FindGroupUnit(key)
	local entry = P.db.roster[key]
	if not entry then
		local name, realm = strsplit("-", key, 2)
		entry = { name = name, realm = realm }
	end
	for _, unit in ipairs(GroupUnits()) do
		local name, realm, surname = ReadableNameParts(unit)
		if name and UnitMatchesEntry(entry, name, realm, surname) then
			return unit
		end
	end
end

-- Vrai si le personnage du roster est déjà dans le groupe ou le raid.
function P.IsEntryInGroup(entry)
	return P.FindGroupUnit(entry.name .. "-" .. entry.realm) ~= nil
end

-- Membres de l'équipe à inviter : ni le personnage courant, ni ceux déjà dans le groupe.
-- Renvoie une liste de noms d'invitation triée.
function P.GetTeamInvitees(teamName)
	local invitees = {}
	for key in pairs(P.GetTeamMembers(teamName) or {}) do
		local entry = P.GetCharacter(key)
		if entry and entry.name and key ~= P.GetCharKey() then
			if not P.IsEntryInGroup(entry) then
				invitees[#invitees + 1] = P.GetInviteName(entry)
			end
		end
	end
	table.sort(invitees)
	return invitees
end

-- Invite dans le groupe les membres de l'équipe (cf. P.GetTeamInvitees). En groupe (hors
-- raid), les invitations sont limitées aux places libres des 5.
-- Renvoie true et un message de bilan, ou false et un message d'erreur.
function P.InviteTeam(teamName)
	if IsInGroup() and not UnitIsGroupLeader("player")
		and not (IsInRaid() and UnitIsGroupAssistant("player")) then
		return false, L["Seul le chef du groupe peut inviter."]
	end

	local invitees = P.GetTeamInvitees(teamName)
	if #invitees == 0 then
		-- Personne à inviter : dire si c'est parce que tous les autres membres sont déjà groupés.
		local grouped = {}
		for key in pairs(P.GetTeamMembers(teamName) or {}) do
			local entry = P.GetCharacter(key)
			if entry and entry.name and key ~= P.GetCharKey() and P.IsEntryInGroup(entry) then
				grouped[#grouped + 1] = P.GetInviteName(entry)
			end
		end
		if #grouped > 0 then
			table.sort(grouped)
			return false, L["Toute l'équipe est déjà dans le groupe (%s)."]:format(table.concat(grouped, ", "))
		end
		return false, L["Aucun membre de l'équipe à inviter."]
	end

	local slots = #invitees
	if not IsInRaid() then
		slots = math.min(slots, 5 - math.max(GetNumGroupMembers(), 1))
	end
	for i = 1, slots do
		C_PartyInfo.InviteUnit(invitees[i])
		P.Debug("Invitation : " .. invitees[i])
	end

	local message = L["%d invitation(s) envoyée(s)."]:format(slots)
	if slots < #invitees then
		message = message .. " " .. L["Groupe complet : convertissez-le en raid puis réinvitez les %d restant(s)."]:format(#invitees - slots)
	end
	return true, message
end
