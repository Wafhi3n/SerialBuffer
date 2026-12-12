-- SerialBuffer_PallyPower.lua — LE PONT VERS PALLYPOWER : chez un paladin qui a PallyPower Forever,
-- la bénédiction de chaque ligne est celle que PallyPower lui affecte (spec docs/specs/pallypower.md,
-- P1 à P8). Serial Buffer garde la tournée (tableau, clic, touche, rangs, seuils).
--
-- On LIT PallyPower, on ne parle pas son protocole (C5 tient) : `PallyPower:GetSpellID(classe, nom)`
-- rend la bénédiction affectée à CE paladin pour ce joueur (sa surcharge par joueur, sinon celle de sa
-- classe), en index PallyPower ; 0 = rien d'affecté. Lu dans PallyPower.lua v1.6.15 (port Forever,
-- 2026-12-10). Dépendance FACULTATIVE (## OptionalDeps) : sans PallyPower, ou s'il ne ressemble plus à
-- ce qu'on attend, rien ne change (P3, P4).
-- Logique pure, client remplaçable : tests/test_serialbuffer_pallypower.lua (outillage).
local _, NS = ...
NS = NS or _G.SerialBuffer

local P = {}
NS.PallyPower = P

-- Index PallyPower (PallyPower.Spells, table hors Wrath) → id de RANG 1 chez Serial Buffer
-- (Buffs.BLESSINGS). 4 (Salut) et 5 (Lumière) sont sortis du jeu au build 70753 ; 7 (Sacrifice) et
-- 8 (Corne) ne sont pas des bénédictions de tournée : tous tombent sur le repli (P2).
P.BLESSING = { [1] = 19742, [2] = 19740, [3] = 20217, [6] = 20911 }

-- Le client, remplaçable par un test : l'objet PallyPower s'il est chargé ET a la forme attendue.
P.client = {
    get = function()
        local api = C_AddOns and C_AddOns.IsAddOnLoaded
        if not api then return nil end
        local ok, loaded = pcall(api, "PallyPower")
        if not (ok and loaded) then return nil end
        local pp = rawget(_G, "PallyPower")
        if type(pp) ~= "table" or not pp.isForever or pp.isWrath then return nil end
        if type(pp.GetSpellID) ~= "function" or type(pp.ClassToID) ~= "table" then return nil end
        return pp
    end,
}

-- P3 : le pont ne vaut que pour un paladin, avec un PallyPower reconnu. Lu une fois, au démarrage.
function P:Start(class)
    self.pp = (class == "PALADIN") and self.client.get() or nil
    NS.Buffs.lead = nil
    if not self.pp then return false end
    NS.Buffs.lead = function(ids, t, inGroup, name) return P:Lead(ids, t, inGroup, name) end
    -- P6 : une affectation changée dans PallyPower (sa fenêtre, ou son réseau) part dans ton annonce.
    if hooksecurefunc and type(self.pp.UpdateLayout) == "function" then
        pcall(hooksecurefunc, self.pp, "UpdateLayout", function()
            if NS.Comm and NS.Comm.frame then NS.Comm:Announce() end
        end)
    end
    return true
end

function P:Active() return self.pp ~= nil end

-- La bénédiction (id de rang 1) que PallyPower t'affecte pour ce joueur, ou nil : rien d'affecté,
-- une bénédiction que Serial Buffer ne pose pas, pas apprise, ou interdite à la classe (D23, P2).
-- name = nil (l'annonce au groupe) : l'affectation de la classe seule.
function P:Pick(targetClass, name)
    local pp = self.pp
    local cid = pp and pp.ClassToID[targetClass]
    if not cid then return nil end
    local ok, normal = pcall(pp.GetSpellID, pp, cid, name)
    local id = ok and type(normal) == "number" and self.BLESSING[normal]
    local B = NS.Buffs
    if not id or not (B.known and B.known[id]) or B:Locked(id, targetClass) then return nil end
    return id
end

-- P1 / P5 : la liste du paladin, PallyPower en tête. Dans le groupe, sa bénédiction SEULE (PallyPower
-- répartit entre les paladins : un repli marcherait sur l'affectation d'un autre) ; autour de toi, la
-- colonne de la grille suit en repli (D24 trop bas, D27 celle d'un autre paladin). Rien d'affecté :
-- la liste de Serial Buffer, inchangée (P2).
function P:Lead(ids, targetClass, inGroup, name)
    local pick = self:Pick(targetClass, name)
    if not pick then return ids end
    if inGroup then return { pick } end
    local out = { pick }
    for _, id in ipairs(ids or {}) do
        if id ~= 0 and id ~= pick then out[#out + 1] = id end
    end
    return out
end
