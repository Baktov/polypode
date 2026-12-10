-- Polypode: UI_OptionsPopup — petite fenêtre d'options (clic droit sur l'icône et les boutons des modules)

local P = Polypode
local L = P.L

-- Rappel des options d'un panneau (Options → AddOns) dans une petite fenêtre près du bouton
-- cliqué, comme celle de Polypode Photo. Les réglages sont ceux du panneau
-- (Settings.RegisterProxySetting) : la fenêtre les lit (setting:GetValue) et les modifie
-- (setting:SetValue) par leurs propres fonctions, rien n'est dupliqué, et le panneau suit.
-- P.ToggleOptionsPopup(owner, popup), popup = { key, title, items, category } ; items = liste de
--   { kind = "check", setting, tooltip } ;
--   { kind = "slider", setting, min, max, step, format = fn(valeur) → texte, tooltip } ;
--   { kind = "dropdown", setting, values = { { valeur, libellé }, ... }, tooltip } ;
--   { kind = "button", setting = { GetName = fn → libellé }, text, onClick = fn(bouton), tooltip }
--   (2.24.0, signalé par P.OPTIONS_POPUP_BUTTONS : bouton à droite, pour une action).
-- Bouton « Toutes les options » : le panneau complet (champs de texte...). Contenu défilant
-- (P.CreateScrollList, lignes recyclées : tout se recalcule dans FillRow).

local WIDTH, MAX_HEIGHT, ROW_HEIGHT = 360, 440, 28
local CONTROL_WIDTH = 140 -- liste déroulante, à droite de la ligne
local SLIDER_WIDTH, SLIDER_LABEL = 110, 40 -- curseur, et place de sa valeur à droite
local popups = {} -- [key] = fenêtre
P.OPTIONS_POPUP_BUTTONS = true -- items { kind = "button" } acceptés (2.24.0)

-- Infobulle d'une option : son nom, puis son explication.
local function ShowItemTooltip(owner, item)
	if not (item and item.tooltip) then
		return
	end
	GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
	GameTooltip:AddLine(item.setting:GetName())
	GameTooltip:AddLine(item.tooltip, 1, 1, 1, true)
	P.ShowTooltip()
end

local function EnsureCheck(row)
	if not row.check then
		local check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
		check:SetSize(24, 24)
		check:SetPoint("LEFT", 2, 0)
		check:SetScript("OnClick", function(self)
			if row.data and row.data.kind == "check" then
				row.data.setting:SetValue(self:GetChecked() and true or false)
				-- Relue : un réglage peut refuser le changement (ex. imposé en mode solo).
				self:SetChecked(row.data.setting:GetValue() and true or false)
			end
		end)
		check:SetScript("OnEnter", function(self)
			ShowItemTooltip(self, row.data)
		end)
		check:SetScript("OnLeave", GameTooltip_Hide)
		if P.SkinCheckBox then
			P.SkinCheckBox(check)
		end
		row.check = check
	end
	return row.check
end

local function EnsureSlider(row)
	if not row.slider then
		local slider = CreateFrame("Frame", nil, row, "MinimalSliderWithSteppersTemplate")
		slider:SetSize(SLIDER_WIDTH, 20)
		slider:SetPoint("RIGHT", -SLIDER_LABEL, 0)
		-- Init du curseur (ligne recyclée) déclenche aussi ce rappel : ignoré pendant FillRow.
		slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
			if not row.filling and row.data and row.data.kind == "slider" then
				row.data.setting:SetValue(value)
			end
		end, row)
		row.slider = slider
	end
	return row.slider
end

local function EnsureDropdown(row)
	if not row.dropdown then
		local dropdown = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
		dropdown:SetWidth(CONTROL_WIDTH)
		dropdown:SetPoint("RIGHT", -4, 0)
		dropdown:SetupMenu(function(_, root)
			local item = row.data
			if not (item and item.kind == "dropdown") then
				return
			end
			for _, value in ipairs(item.values) do
				root:CreateRadio(value[2], function(data)
					return item.setting:GetValue() == data
				end, function(data)
					item.setting:SetValue(data)
				end, value[1])
			end
		end)
		if P.SkinDropdown then
			P.SkinDropdown(dropdown, CONTROL_WIDTH)
		end
		row.dropdown = dropdown
	end
	return row.dropdown
end

local function EnsureButton(row)
	if not row.actionButton then
		local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
		button:SetSize(CONTROL_WIDTH, 22)
		button:SetPoint("RIGHT", -4, 0)
		button:SetScript("OnClick", function(self)
			if row.data and row.data.kind == "button" and row.data.onClick then
				row.data.onClick(self)
			end
		end)
		button:SetScript("OnEnter", function(self)
			ShowItemTooltip(self, row.data)
		end)
		button:SetScript("OnLeave", GameTooltip_Hide)
		if P.SkinButton then
			P.SkinButton(button)
		end
		row.actionButton = button
	end
	return row.actionButton
end

-- Interface manette : la liste déroulante de Blizzard (menu rempli par l'addon) déclenche un blocage
-- à sa fermeture (UI_Menu.lua) ; un bouton au libellé du choix ouvre le menu de Polypode à la place.
local function ChoiceLabel(item)
	local current = item.setting:GetValue()
	for _, value in ipairs(item.values) do
		if value[1] == current then
			return value[2]
		end
	end
	return ""
end

local function EnsureChoice(row)
	if not row.choiceButton then
		local button = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
		button:SetSize(CONTROL_WIDTH, 22)
		button:SetPoint("RIGHT", -4, 0)
		button:SetScript("OnClick", function(self)
			local item = row.data
			if not (item and item.kind == "dropdown") then
				return
			end
			P.ContextMenu(self, function(_, root)
				root:CreateTitle(item.setting:GetName())
				for _, value in ipairs(item.values) do
					root:CreateRadio(value[2], function(data)
						return item.setting:GetValue() == data
					end, function(data)
						item.setting:SetValue(data)
						self:SetText(ChoiceLabel(item))
					end, value[1])
				end
			end)
		end)
		button:SetScript("OnEnter", function(self)
			ShowItemTooltip(self, row.data)
		end)
		button:SetScript("OnLeave", GameTooltip_Hide)
		if P.SkinButton then
			P.SkinButton(button)
		end
		row.choiceButton = button
	end
	return row.choiceButton
end

-- Habille une ligne selon son option : case à gauche du libellé, curseur, liste ou bouton à droite.
local function FillRow(row, item)
	row.filling = true
	local kind = item.kind
	local gamepadChoice = kind == "dropdown" and P.IsGamepadUI()
	if row.choiceButton then
		row.choiceButton:SetShown(gamepadChoice)
	end
	if row.check then
		row.check:SetShown(kind == "check")
	end
	if row.slider then
		row.slider:SetShown(kind == "slider")
	end
	if row.dropdown then
		row.dropdown:SetShown(kind == "dropdown" and not gamepadChoice)
	end
	if row.actionButton then
		row.actionButton:SetShown(kind == "button")
	end
	row.text:ClearAllPoints()
	if kind == "check" then
		local check = EnsureCheck(row)
		check:SetChecked(item.setting:GetValue() and true or false)
		check:Show()
		row.text:SetPoint("LEFT", check, "RIGHT", 4, 0)
		row.text:SetPoint("RIGHT", -4, 0)
	elseif kind == "slider" then
		local slider = EnsureSlider(row)
		local formatters = item.format and {
			[MinimalSliderWithSteppersMixin.Label.Right] = CreateMinimalSliderFormatter(
				MinimalSliderWithSteppersMixin.Label.Right, item.format),
		}
		slider:Init(item.setting:GetValue(), item.min, item.max, (item.max - item.min) / item.step, formatters)
		slider:Show()
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetPoint("RIGHT", slider, "LEFT", -6, 0)
	elseif kind == "button" then
		local button = EnsureButton(row)
		button:SetText(item.text or "")
		button:Show()
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetPoint("RIGHT", button, "LEFT", -6, 0)
	elseif gamepadChoice then
		local button = EnsureChoice(row)
		button:SetText(ChoiceLabel(item))
		button:Show()
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetPoint("RIGHT", button, "LEFT", -6, 0)
	else
		local dropdown = EnsureDropdown(row)
		dropdown:GenerateMenu() -- texte du choix courant
		dropdown:Show()
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetPoint("RIGHT", dropdown, "LEFT", -6, 0)
	end
	-- option sans effet (ex. police du thème Polypode avec un autre thème) : grisée, contrôle inactif
	local enabled = not item.disabled
	row:SetAlpha(enabled and 1 or 0.4)
	for _, key in ipairs({ "check", "slider", "dropdown", "choiceButton", "actionButton" }) do
		local control = row[key] -- créés à la demande : certains manquent
		if control and control.SetEnabled then
			control:SetEnabled(enabled)
		end
	end
	row.filling = false
end

local function BuildPopup(popup)
	local frame = CreateFrame("Frame", "PolypodeOptionsPopup_" .. popup.key, UIParent, "BackdropTemplate")
	frame:SetWidth(WIDTH)
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetMovable(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetBackdrop({
		bgFile = "Interface/Tooltips/UI-Tooltip-Background",
		edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
		edgeSize = 16,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	})
	frame:SetBackdropColor(0, 0, 0, 0.92)
	frame:Hide()
	tinsert(UISpecialFrames, frame:GetName()) -- Échap ferme la fenêtre

	local title = frame:CreateFontString(nil, "OVERLAY", P.Font("GameFontNormal"))
	title:SetPoint("TOPLEFT", 12, -12)
	title:SetPoint("RIGHT", -30, 0)
	title:SetJustifyH("LEFT")
	title:SetWordWrap(false)
	title:SetText(popup.title)
	frame.TitleText = title

	local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	closeBtn:SetPoint("TOPRIGHT", -2, -2)
	frame.CloseButton = closeBtn

	-- « Toutes les options » : panneau complet (Options → AddOns), fenêtre fermée.
	local allBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	allBtn:SetSize(150, 22)
	allBtn:SetPoint("BOTTOM", 0, 10)
	allBtn:SetText(L["Toutes les options"])
	allBtn:SetScript("OnClick", function()
		frame:Hide()
		if popup.category and Settings and Settings.OpenToCategory then
			Settings.OpenToCategory(popup.category:GetID())
		end
	end)
	if P.SkinButton then
		P.SkinButton(allBtn)
	end

	local panel = P.CreatePanel(frame, "")
	panel:SetPoint("TOPLEFT", 6, -32)
	panel:SetPoint("BOTTOMRIGHT", -6, 38)
	panel:SetBackdropColor(0, 0, 0, 0)
	panel:SetBackdropBorderColor(0, 0, 0, 0)
	P.CreateScrollList(panel, function(item)
		return item.setting:GetName()
	end, 4, {
		inset = 4,
		rowHeight = ROW_HEIGHT,
		tooltip = function(item)
			return item.tooltip and { item.setting:GetName(), item.tooltip } or nil
		end,
		decorate = FillRow,
	})
	frame.panel = panel
	P.SkinFrame(frame)
	return frame
end

-- Ouvre / ferme la petite fenêtre d'options popup sous le bouton owner (réglages relus à
-- l'ouverture : ils ont pu changer dans le panneau).
function P.ToggleOptionsPopup(owner, popup)
	if not (popup and popup.items) then
		return
	end
	local frame = popups[popup.key]
	if frame and frame:IsShown() then
		frame:Hide()
		return
	end
	frame = frame or BuildPopup(popup)
	popups[popup.key] = frame
	-- Curseurs seulement si le modèle de Blizzard existe.
	local items = {}
	for _, item in ipairs(popup.items) do
		if item.kind ~= "slider" or MinimalSliderWithSteppersMixin then
			items[#items + 1] = item
		end
	end
	frame:SetHeight(math.min(MAX_HEIGHT, 32 + #items * ROW_HEIGHT + 12 + 38))
	frame:ClearAllPoints()
	frame:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -4)
	frame:Show()
	frame:Raise()
	frame.items = items
	P.SetListData(frame.panel, items)
end

-- Relit les réglages des petites fenêtres ouvertes (changés ailleurs : boutons de la barre).
function P.RefreshOptionsPopups()
	for _, frame in pairs(popups) do
		if frame:IsShown() and frame.items then
			P.SetListData(frame.panel, frame.items)
		end
	end
end
