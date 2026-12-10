-- Polypode: UI_Menu — menus contextuels (menu de Blizzard à la souris, menu de Polypode à la manette)

local P = Polypode
local L = P.L

-- Interface manette de Blizzard (WoW Forever) : un menu de Blizzard (MenuUtil) ouvert par un
-- addon, ou une liste déroulante (WowStyle1DropdownTemplate) remplie par lui, marque le
-- gestionnaire de la manette à sa fermeture ; la barre d'action manette appelle ensuite
-- SetPreferredGamepadInteractTarget, bloquée (« Polypode a été bloqué... »), et le blocage revient
-- à chaque fenêtre ouverte ou fermée jusqu'au /reload (taint.log du 2026-11-29).
-- P.ContextMenu(owner, generator) : à la souris, MenuUtil.CreateContextMenu tel quel ; à la manette,
-- une fenêtre de Polypode qui lit la même description (generator(owner, root)) :
--   root:CreateTitle(texte), root:CreateDivider(), root:CreateSpacer(),
--   root:CreateButton(texte, fn(data, entrée), data) — avec des enfants (CreateButton... sur
--     l'élément rendu), c'est un sous-menu, ouvert à la place avec une ligne « Retour » —,
--   root:CreateRadio(texte, estChoisi(data), choisir(data), data),
--   root:CreateCheckbox(texte, estCoché(data), basculer(data), data) ;
--   élément:SetEnabled(bool), élément:SetTooltip(fn(infobulle, élément)) ; toute autre méthode
--   (SetScrollMode, SetTag...) est acceptée et sans effet.
-- Bouton et choix ferment le menu (sauf réponse MenuResponse.Refresh / Open), case à cocher le garde.
-- Contenu défilant (P.CreateScrollList). P.CONTEXT_MENU signale l'API aux modules (2.35.0).

P.CONTEXT_MENU = true

local WIDTH, MAX_HEIGHT, ROW_HEIGHT = 280, 420, 22
local menuFrame -- fenêtre unique, créée à la première ouverture
local levels = {} -- pile des niveaux affichés : levels[1] = racine, puis sous-menus
local owner -- région qui a ouvert le menu

local Noop = function() end

-- Description d'un élément (même forme que celle de Blizzard pour ce qui sert ici).
local Description = {}
local DescriptionMeta = {
	__index = function(_, key)
		return Description[key] or Noop -- méthode inconnue : sans effet
	end,
}

local function NewDescription(kind, text)
	return setmetatable({ kind = kind, text = text, children = {}, enabled = true }, DescriptionMeta)
end

local function AddChild(self, child)
	self.children[#self.children + 1] = child
	return child
end

function Description:CreateTitle(text)
	return AddChild(self, NewDescription("title", text))
end

function Description:CreateDivider()
	return AddChild(self, NewDescription("divider", ""))
end

function Description:CreateSpacer()
	return AddChild(self, NewDescription("divider", ""))
end

function Description:CreateButton(text, callback, data)
	local item = NewDescription("button", text)
	item.callback, item.data = callback, data
	return AddChild(self, item)
end

function Description:CreateRadio(text, isSelected, setSelected, data)
	local item = NewDescription("radio", text)
	item.isSelected, item.setSelected, item.data = isSelected, setSelected, data
	return AddChild(self, item)
end

function Description:CreateCheckbox(text, isSelected, setSelected, data)
	local item = NewDescription("checkbox", text)
	item.isSelected, item.setSelected, item.data = isSelected, setSelected, data
	return AddChild(self, item)
end

function Description:SetEnabled(enabled)
	self.enabled = enabled
end

function Description:SetTooltip(fn)
	self.tooltipFn = fn
end

function Description:SetResponse(response)
	self.response = response
end

local function IsEnabled(item)
	local enabled = item.enabled
	if type(enabled) == "function" then
		local ok, value = pcall(enabled, item)
		return ok and value ~= false
	end
	return enabled ~= false
end

local function IsChecked(item)
	if not item.isSelected then
		return false
	end
	local ok, value = pcall(item.isSelected, item.data)
	return ok and value and true or false
end

-- Lignes d'infobulle d'un élément : SetTooltip reçoit une fausse infobulle qui les recueille.
local function TooltipLines(item)
	if not item.tooltipFn then
		return nil
	end
	local lines = {}
	local collector = {}
	function collector:SetText(text)
		lines[1] = text
	end
	function collector:AddLine(text)
		if text then
			lines[#lines + 1] = text
		end
	end
	function collector:AddDoubleLine(left, right)
		lines[#lines + 1] = { left, right }
	end
	setmetatable(collector, { __index = function()
		return Noop
	end })
	pcall(item.tooltipFn, collector, item)
	return #lines > 0 and lines or nil
end

local function FormatRow(entry)
	local item = entry.item
	if entry.back then
		return "|cffffd100< " .. L["Retour"] .. "|r"
	end
	local text = item.text or ""
	if item.kind == "title" then
		return "|cffffd100" .. text .. "|r"
	elseif item.kind == "divider" then
		return ""
	elseif item.kind == "radio" then
		text = (IsChecked(item) and "(•) " or "( ) ") .. text
	elseif item.kind == "checkbox" then
		text = (IsChecked(item) and "[x] " or "[  ] ") .. text
	elseif #item.children > 0 then
		text = text .. "  >"
	end
	if not IsEnabled(item) then
		return "|cff808080" .. text .. "|r"
	end
	return text
end

local function Show()
	local level = levels[#levels]
	local rows = {}
	if #levels > 1 then
		rows[#rows + 1] = { back = true }
	end
	for _, item in ipairs(level.children) do
		rows[#rows + 1] = { item = item }
	end
	menuFrame:SetHeight(math.min(MAX_HEIGHT, #rows * ROW_HEIGHT + 44))
	menuFrame.TitleText:SetText(level.text or "")
	P.SetListData(menuFrame.panel, rows)
end

function P.CloseContextMenu()
	if menuFrame then
		menuFrame:Hide()
	end
end

local function OnRowClick(entry, mouseButton)
	if entry.back then
		levels[#levels] = nil
		Show()
		return
	end
	local item = entry.item
	if item.kind == "title" or item.kind == "divider" or not IsEnabled(item) then
		return
	end
	if item.kind == "button" and #item.children > 0 then
		levels[#levels + 1] = item -- sous-menu, à la place du niveau courant
		Show()
		return
	end
	local response
	if item.kind == "button" then
		if item.callback then
			response = item.callback(item.data, { buttonName = mouseButton }, nil)
		end
	elseif item.setSelected then
		response = item.setSelected(item.data, { buttonName = mouseButton }, nil)
	end
	local keep = item.kind == "checkbox"
	if MenuResponse and (response == MenuResponse.Refresh or response == MenuResponse.Open) then
		keep = true
	elseif MenuResponse and response == MenuResponse.Close then
		keep = false
	end
	if keep and menuFrame:IsShown() then
		Show()
	else
		P.CloseContextMenu()
	end
end

local function Build()
	local frame = CreateFrame("Frame", "PolypodeContextMenu", UIParent, "BackdropTemplate")
	frame:SetWidth(WIDTH)
	frame:SetFrameStrata("FULLSCREEN_DIALOG")
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetBackdrop({
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	frame:SetBackdropColor(0, 0, 0, 0.94)
	frame:Hide()
	tinsert(UISpecialFrames, frame:GetName()) -- Échap ferme le menu

	local title = frame:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormal"))
	title:SetPoint("TOPLEFT", 12, -10)
	title:SetPoint("RIGHT", -30, 0)
	title:SetJustifyH("LEFT")
	title:SetWordWrap(false)
	frame.TitleText = title

	local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	closeBtn:SetPoint("TOPRIGHT", -2, -2)
	frame.CloseButton = closeBtn

	local panel = P.CreatePanel(frame, "")
	panel:SetPoint("TOPLEFT", 4, -28)
	panel:SetPoint("BOTTOMRIGHT", -4, 4)
	panel:SetBackdropColor(0, 0, 0, 0)
	panel:SetBackdropBorderColor(0, 0, 0, 0)
	P.CreateScrollList(panel, FormatRow, 2, {
		inset = 4,
		rowHeight = ROW_HEIGHT,
		onClick = OnRowClick,
		tooltip = function(entry)
			return entry.item and TooltipLines(entry.item) or nil
		end,
	})
	frame.panel = panel

	-- Clic en dehors du menu (et de la région qui l'a ouvert) : fermé, comme celui de Blizzard.
	frame:SetScript("OnShow", function(self)
		self:RegisterEvent("GLOBAL_MOUSE_DOWN")
	end)
	frame:SetScript("OnHide", function(self)
		self:UnregisterEvent("GLOBAL_MOUSE_DOWN")
		wipe(levels)
		owner = nil
	end)
	frame:SetScript("OnEvent", function(self)
		if self:IsMouseOver() or (owner and owner.IsMouseOver and owner:IsMouseOver()) then
			return
		end
		self:Hide()
	end)
	P.SkinFrame(frame)
	return frame
end

-- Menu contextuel : celui de Blizzard à la souris, celui de Polypode à la manette (voir en tête).
function P.ContextMenu(region, generator)
	if not P.IsGamepadUI() and MenuUtil and MenuUtil.CreateContextMenu then
		return MenuUtil.CreateContextMenu(region, generator)
	end
	menuFrame = menuFrame or Build()
	if menuFrame:IsShown() and owner == region then
		menuFrame:Hide() -- second clic sur la même région : fermé
		return
	end
	local root = NewDescription("root", "")
	local ok, err = pcall(generator, region, root)
	if not ok then
		P.Debug("ContextMenu: " .. tostring(err))
		return
	end
	-- Titre de la fenêtre : premier titre de la description, retiré de la liste.
	local first = root.children[1]
	if first and first.kind == "title" then
		root.text = first.text
		table.remove(root.children, 1)
	end
	wipe(levels)
	levels[1] = root
	owner = region
	menuFrame:ClearAllPoints()
	if region and region.GetCenter and region:GetCenter() then
		menuFrame:SetPoint("TOPLEFT", region, "BOTTOMLEFT", 0, -2)
	else
		local x, y = GetCursorPosition()
		local scale = UIParent:GetEffectiveScale()
		menuFrame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
	end
	Show()
	menuFrame:Show()
	menuFrame:Raise()
end
