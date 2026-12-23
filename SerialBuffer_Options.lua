-- SerialBuffer_Options.lua — LES OPTIONS, dans le panneau d'options du jeu (Options > AddOns).
--
-- Spec docs/specs/serial-buffer.md : D34 et D35 (la grille par classe et sa ligne « Groupe / raid »,
-- SerialBuffer_Grid.lua), D28 (seuil de rafraîchissement hors paladin), D5 (joueurs PvP), D40 (groupe
-- seul), D32 (le rouage du tableau ouvre ce panneau : O:Open), D51 (lignes du tableau au plus).
-- Prudences, toutes deux liées au client Forever (skill public wow-forever-api) :
--   - AUCUN menu déroulant : ouvrir un menu du système Menu depuis un addon fait planter le client
--     (taint-and-protected-frames.md, « Menus »). L'ordre se règle avec les flèches de la grille ;
--   - l'API Settings n'a jamais été éprouvée par nos addons sur ce client : son inscription passe par
--     pcall, et le contenu ne se construit qu'à la première ouverture du panneau.
local _, NS = ...
NS = NS or _G.SerialBuffer
local L = NS.L

local O = { checks = {} }
NS.Options = O

local PAD, LINE = 16, 28

local function checkbox(parent, x, y, label, get, set)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetSize(24, 24)
    cb:SetPoint("TOPLEFT", x, y)
    cb.label = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    cb.label:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    cb.label:SetText(label)
    cb.get = get
    cb:SetScript("OnClick", function(self) set(self:GetChecked() and true or false) end)
    return cb
end

-- D28 : le seuil de rafraîchissement (hors paladin), en minutes, par pas de 5, entre 10 et 55.
local STEP, MIN_REFRESH, MAX_REFRESH = 5, 10, 55

function O:StepRefresh(delta)
    local v = (NS.db.refreshMin or 45) + delta
    NS.db.refreshMin = math.max(MIN_REFRESH, math.min(MAX_REFRESH, v))
    self:Refresh()
end

-- step(delta) : le geste du « - » (-1) et du « + » (+1).
local function refreshRow(panel, y, step)
    step = step or function(d) O:StepRefresh(d * STEP) end
    local row = CreateFrame("Frame", nil, panel)
    row:SetSize(560, 26)
    row:SetPoint("TOPLEFT", PAD, y)
    row.minus = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.minus:SetSize(28, 22)
    row.minus:SetPoint("LEFT")
    row.minus:SetText("-")
    row.minus:SetScript("OnClick", function() step(-1) end)
    row.plus = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
    row.plus:SetSize(28, 22)
    row.plus:SetPoint("LEFT", row.minus, "RIGHT", 4, 0)
    row.plus:SetText("+")
    row.plus:SetScript("OnClick", function() step(1) end)
    row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.label:SetPoint("LEFT", row.plus, "RIGHT", 8, 0)
    return row
end

-- Coordination, palier 3 (C1) : qui peut régler ta ligne Groupe / raid à ta place. Trois cases
-- qui s'excluent (aucun menu déroulant : ils font planter Forever). Rend le y libre suivant.
local WHO = { "none", "leader", "anyone" }

function O:WhoRow(panel, y)
    local head = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    head:SetPoint("TOPLEFT", PAD, y - 4)
    head:SetText(L["Qui peut régler ta ligne Groupe / raid :"])
    local xs = { PAD, PAD + 120, PAD + 330 }
    for i, value in ipairs(WHO) do
        -- Clés écrites en toutes lettres pour la porte de localisation.
        local label = (i == 1 and L["personne"]) or (i == 2 and L["le chef et ses assistants"]) or L["n'importe qui du groupe"]
        self.checks[#self.checks + 1] = checkbox(panel, xs[i], y - 24, label,
            function() return (NS.db.coordWho or "none") == value end,
            function()
                NS.db.coordWho = value
                O:Refresh()
                NS.Comm:Announce()   -- les autres apprennent s'ils peuvent régler ta ligne
            end)
    end
    return y - 54
end

-- D43 (user, 2026-10-11) : un mage, un prêtre, un druide ou un démoniste (D46) n'a ni grille ni ligne
-- « Groupe / raid » : chacun de ses buffs va à qui ne l'a pas. Une phrase le dit à la place. Rend le y
-- libre suivant. D47 : une classe à buffs courts lit aussi où se règle leur « à tous ».
function O:FreeNote(panel, y, class)
    local note = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    note:SetPoint("TOPLEFT", PAD, y)
    note:SetWidth(600)
    note:SetJustifyH("LEFT")
    local text = L["Tes buffs vont à tous ceux qui ne les ont pas : rien à régler. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."]
    if NS.Buffs:HasShort(class) then
        text = text .. " " .. L["Un buff court (10 min) ne va qu'à toi et à ton groupe (un buff de tank : aux tanks), sauf si tu coches « à tous » sous le titre du tableau."]
    end
    note:SetText(text)
    return y - 12 - math.ceil(math.max(note:GetStringHeight(), 24))
end

-- pallypower.md (P8) : un paladin que PallyPower règle lit, en tête de page, d'où viennent ses
-- bénédictions ; la grille reste, pour les classes que PallyPower laisse vides (P2). Rend le y suivant.
function O:PallyNote(panel, y)
    local note = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    note:SetPoint("TOPLEFT", PAD, y)
    note:SetWidth(600)
    note:SetJustifyH("LEFT")
    note:SetText(L["PallyPower est chargé : tes bénédictions suivent ses affectations (par classe, ou par joueur). La grille ci-dessous ne sert qu'aux classes qu'il laisse vides, et personne ne règle ta ligne Groupe / raid à ta place."])
    return y - 12 - math.ceil(math.max(note:GetStringHeight(), 24))
end

-- Les cases générales, en bas de la page ; rend le bas de la dernière. Les deux courtes côte à côte,
-- sur la 3e colonne de WhoRow : la page du paladin dépassait du cadre du jeu d'une ligne (capture
-- du user, 2026-10-11 : « Groupe seul » coupée par le bord).
function O:GeneralChecks(page, y)
    -- Le tableau caché par /sbuff se retrouve ici (le user, 2026-10-09). Refusé en combat : la case
    -- reprend l'état réel à la prochaine ouverture du panneau (O:Refresh au OnShow).
    self.checks[#self.checks + 1] = checkbox(page, PAD, y, L["Afficher le tableau (/sbuff)"],
        function() return NS.db.shown end, function(v) NS.UI:SetVisible(v) end)
    -- « Estomper » : à côté de « Afficher le tableau », l'autre réglage de ce qui se voit.
    self.checks[#self.checks + 1] = checkbox(page, PAD + 330, y, L["Estomper s'il n'y a rien à faire"],
        function() return NS.db.fadeIdle end, function(v) NS.db.fadeIdle = v; NS.UI:Idle() end)
    y = y - LINE
    self.checks[#self.checks + 1] = checkbox(page, PAD, y, L["Montrer les joueurs marqués PvP"],
        function() return NS.db.showPvP end, function(v) NS.db.showPvP = v end)
    -- D51 : sur la 3e colonne : la page du paladin déborde déjà presque.
    self:RowsSlider(page, PAD + 330, y)
    y = y - LINE
    -- D40 : la même case que dans l'en-tête du tableau (SerialBuffer_Header.lua). En dernier, à côté
    -- du bas du curseur : si la page dépasse, la case coupée est celle qui a une jumelle.
    self.checks[#self.checks + 1] = checkbox(page, PAD, y, L["Groupe seul : ignorer les joueurs autour de toi"],
        function() return NS.db.groupOnly end, function(v) NS.Header:SetGroupOnly(v) end)
    return y - 24
end

-- D51 : les lignes du tableau au plus (un joueur, CurseForge, 2026-10-14 : « limit the window height to
-- say 3 names, i like to tuck it away but when i run into city it expands too much »). Le curseur à
-- flèches du jeu (MinimalSliderWithSteppersTemplate), celui des options de LeyLines, vu en jeu sur
-- Forever. Il n'écrit que la base : le tableau suit au rendu suivant, qui attend la fin d'un combat
-- (UI:Render). Sans le gabarit (autre client) : pas de curseur, rend false.
function O:RowsSlider(page, x, y)
    local M = MinimalSliderWithSteppersMixin
    if not (M and M.Event and M.Label) then return false end
    local ok, s = pcall(CreateFrame, "Frame", nil, page, "MinimalSliderWithSteppersTemplate")
    if not ok or not s then return false end
    local label = page:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("TOPLEFT", x + 4, y - 2)
    label:SetText(L["Lignes du tableau, au plus"])
    s:SetPoint("TOPLEFT", x, y - 18)
    s:SetWidth(230)
    local max = NS.UI.MAX_ROWS
    s:Init(NS.UI.Limit(NS.db), 1, max, max - 1,
        { [M.Label.Right] = function(v) return tostring(math.floor(v + 0.5)) end })
    s:RegisterCallback(M.Event.OnValueChanged, function(_, v)
        local n = math.floor(v + 0.5)
        if n == NS.UI.Limit(NS.db) then return end   -- O:Refresh qui remet la valeur : rien à faire
        NS.db.maxRows = n
        if NS.UI:IsVisible() then NS.Run:Refresh() end   -- en combat, Refresh ne fait rien
    end, s)
    self.rowsSlider = s
    return true
end

-- Signaler un bug ou une idée (SerialBuffer_Report.lua) : sa fenêtre passe devant ce panneau.
-- À droite du TITRE (le user, 2026-10-09) : vu dès l'ouverture, et rien ne le pousse. Sous la
-- dernière case, il débordait du panneau, posé sur sa bordure à côté de « Fermer » (capture).
local function reportButton(page, title)
    local report = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    report:SetSize(260, 22)
    report:SetPoint("LEFT", title, "RIGHT", 16, 0)
    report:SetText(L["Signaler un bug ou proposer une idée"])
    report:SetScript("OnClick", function() NS.Report:Open() end)
    local bug = report:CreateTexture(nil, "ARTWORK")   -- le scarabée, à gauche du texte centré
    bug:SetTexture(NS.Report.ICON)
    bug:SetSize(18, 18)
    bug:SetPoint("LEFT", 6, 0)
end

-- La page, dans un cadre qui défile si elle dépasse celui du jeu (≈ 665 × 601 : Blizzard l'étire
-- sur son conteneur, Blizzard_SettingsPanel.xml) : un prêtre, qui a la ligne « Rafraîchir » en plus,
-- ou une langue plus longue. Montage du gabarit ScrollFrameTemplate de Forever, comme
-- Skin.MakeScrollFrame de COC. Par la BARRE seulement : la molette reste aux cases de la grille, qui
-- changent de buff avec elle, et une page qui défilerait amènerait une case sous le curseur.
-- La barre se cache quand tout tient. Sans ScrollUtil, la page se pose sur le panneau, comme avant.
local function scrollPage(panel)
    if not (ScrollUtil and ScrollUtil.InitScrollFrameWithScrollBar) then return panel end
    local bar = CreateFrame("EventFrame", nil, panel, "MinimalScrollBar")
    bar:SetPoint("TOPRIGHT", -4, -4)
    bar:SetPoint("BOTTOMRIGHT", -4, 4)
    local sf = CreateFrame("ScrollFrame", nil, panel)
    sf:SetPoint("TOPLEFT")
    sf:SetPoint("BOTTOMRIGHT", bar, "BOTTOMLEFT", -4, -4)
    local page = CreateFrame("Frame", nil, sf)
    page:SetSize(1, 1)
    sf:SetScrollChild(page)
    sf:SetScript("OnSizeChanged", function(_, w) page:SetWidth(w) end)
    bar:SetHideIfUnscrollable(true)
    ScrollUtil.InitScrollFrameWithScrollBar(sf, bar)
    bar:Update()
    sf:EnableMouseWheel(false)   -- après Init, qui pose son OnMouseWheel
    return page, sf
end

-- Construit le contenu une fois, à la première ouverture.
function O:Build(panel)
    local _, class = UnitClass("player")
    local page, scroll = scrollPage(panel)
    self.scroll = scroll   -- la sonde du banc lit son débordement (GetVerticalScrollRange)
    local title = page:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetText("Serial Buffer")
    local y = -PAD - 30
    if NS.Buffs:Free(class) then
        y = self:FreeNote(page, y, class)
        y = NS.Grid:BuildWatch(page, y)   -- « qui pose quoi » reste à voir ; rien à y régler
        self.refreshRow = refreshRow(page, y); y = y - LINE - 4
        -- D45 : le seuil des buffs courts (le même que sur la ligne du druide, sous l'en-tête), pour une
        -- classe qui en a un (pas le mage).
        if NS.Buffs:HasShort(class) then
            self.shortRow = refreshRow(page, y, function(d) NS.Tank:StepShort(d) end); y = y - LINE - 4
        end
    elseif NS.Buffs:HasCatalog(class) then
        local pally = NS.PallyPower:Active()   -- P4 : PallyPower répartit, personne ne règle ta ligne
        if pally then y = self:PallyNote(page, y) end
        y = NS.Grid:Build(page, y, class)
        if not pally then y = self:WhoRow(page, y) end
        local note = page:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        note:SetPoint("TOPLEFT", PAD, y - 6)
        note:SetWidth(600)
        note:SetJustifyH("LEFT")
        note:SetText(L["Groupe / raid : un choix unique pour les membres de ton groupe ou raid ; vide, la grille du dessus s'applique. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."])
        y = y - 10 - math.ceil(math.max(note:GetStringHeight(), 24))   -- sa hauteur suit la langue
    else
        y = NS.Grid:BuildWatch(page, y)   -- palier 3 : un chef sans buff voit et règle les lignes
    end
    y = self:GeneralChecks(page, y)
    if page ~= panel then page:SetHeight(-y + 2) end
    reportButton(page, title)
    self.built = true
end

-- Remet chaque contrôle à l'état de la base (à chaque ouverture, et après un clic).
function O:Refresh()
    for _, cb in ipairs(self.checks) do cb:SetChecked(cb.get() and true or false) end
    if self.rowsSlider then self.rowsSlider:SetValue(NS.UI.Limit(NS.db)) end
    if self.refreshRow then
        local v = NS.db.refreshMin or 45
        self.refreshRow.label:SetText(string.format(L["Rafraîchir un buff s'il lui reste moins de %d min"], v))
        self.refreshRow.minus:SetEnabled(v > MIN_REFRESH)
        self.refreshRow.plus:SetEnabled(v < MAX_REFRESH)
    end
    if self.shortRow then
        local s, T = NS.db.refreshShort or 2, NS.Tank
        self.shortRow.label:SetText(string.format(L["Buffs courts (10 min) : rafraîchir s'il leur reste moins de %d min"], s))
        self.shortRow.minus:SetEnabled(s > T.SHORT_MIN)
        self.shortRow.plus:SetEnabled(s < T.SHORT_MAX)
    end
    NS.Grid:Refresh()
end

function O:Register()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
    local panel = CreateFrame("Frame")
    -- Créé CACHÉ : un cadre naît visible, et le premier affichage par le panneau du jeu ne
    -- déclenchait alors pas OnShow, d'où un panneau vide jusqu'à ce qu'on change de menu et revienne
    -- (vu par le user, 2026-10-05).
    panel:Hide()
    panel:SetScript("OnShow", function(f)
        if not O.built then O:Build(f) end
        O:Refresh()
    end)
    local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, panel, "Serial Buffer")
    if not ok or not cat then return end
    if pcall(Settings.RegisterAddOnCategory, cat) then self.panel, self.category = panel, cat end
end

-- /sbuff options, et le rouage du tableau (D32).
function O:Open()
    if InCombatLockdown() then NS:Print(L["Pas pendant un combat."]) return end
    local ok = self.category and Settings.OpenToCategory
        and pcall(Settings.OpenToCategory, self.category:GetID())
    if not ok then NS:Print(L["Options indisponibles sur ce client."]) end
end
