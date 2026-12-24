-- SerialBuffer_Locale_enUS.lua — overlay ANGLAIS (enUS/enGB). Clé FR → texte EN.
-- Chargé APRÈS SerialBuffer_Locale.lua (qui crée NS.L). Sur un client français : early-return.
-- D55 : sur tout autre client (koKR, zhCN, ruRU, ptBR... et deDE / esES), la table devient le REPLI
-- (NS.LocaleEN, lu par la métatable de NS.L) au lieu d'être posée dans NS.L : une clé que l'overlay
-- de la langue ne traduit pas rend l'anglais, et check_locale (qui lit NS.L par pairs) voit toujours
-- exactement les clés de chaque overlay.
local _, NS = ...
NS = NS or _G.SerialBuffer
if not NS or not NS.L then return end

local locale = GetLocale and GetLocale() or "enUS"
if locale == "frFR" then return end

local T = {
    ["version %s. Tape /%s aide pour l'aide."]                                      = "version %s. Type /%s help for help.",
    ["version %s"]                                                                  = "version %s",
    ["Commandes :"]                                                                 = "Commands:",
    ["affiche la version"]                                                          = "shows the version",
    ["affiche ou cache le tableau"]                                                 = "shows or hides the panel",
    ["montre ou cache les joueurs PvP"]                                             = "shows or hides PvP-flagged players",
    ["Joueurs PvP affichés."]                                                       = "PvP-flagged players shown.",
    ["Joueurs PvP cachés, sauf quand tu es marqué toi-même."]                       = "PvP-flagged players hidden, except while you're flagged yourself.",
    ["Pas pendant un combat."]                                                      = "Not during combat.",
    ["PvP"]                                                                         = "PvP",
    ["En instance : seul ton groupe est listé."]                                    = "In an instance: only your group is listed.",
    ["Ta classe n'a pas de buff à poser sur les autres."]                           = "Your class has no buff to cast on others.",
    ["Plaques des joueurs amis coupées : l'addon ne voit pas les joueurs autour de toi."] = "Friendly player nameplates are off: the addon can't see the players around you.",
    ["Pour les voir : %s > %s > %s."]                                               = "To see them: %s > %s > %s.",
    ["+%d autres"]                                                                  = "+%d more",
    ["Personne à buffer autour de toi."]                                            = "Nobody around you needs a buff.",
    ["Tournée finie !"]                                                             = "Round done!",
    ["%d à buffer"]                                                                 = "%d to buff",
    ["Aucun de tes buffs n'est reconnu (ids : %s). Préviens l'auteur de l'addon."]  = "None of your buffs was recognized (ids: %s). Please tell the addon author.",
    ["non appris"] = "not learned",
    ["Une bénédiction par classe : le 1er choix, sinon le suivant"] = "One blessing per class: the 1st choice, otherwise the next",
    ["Tes buffs par classe, dans l'ordre"] = "Your buffs per class, in order",
    ["Toutes"] = "All",
    ["Choix %d"] = "Choice %d",
    ["Buff %d"] = "Buff %d",
    ["Vide"] = "Empty",
    ["Vide : la grille du dessus s'applique."] = "Empty: the grid above applies.",
    ["Clic ou molette : buff suivant. Clic droit : précédent."] = "Click or mouse wheel: next buff. Right-click: previous.",
    ["Remplir : recopie la case « Toutes » sur toutes les classes"] = "Fill: copies the \"All\" box to every class",
    ["Remettre cette classe par défaut"] = "Reset this class to default",
    ["Tout par défaut"] = "Reset all",
    ["buffé"] = "buffed",
    ["groupe changé"] = "group changed",
    ["expiré"] = "expired",
    ["Groupe / raid : qui pose quoi"] = "Group / raid: who casts what",
    ["Toi"] = "You",
    ["Toi, après répartition"] = "You, after the split",
    ["Qui peut régler ta ligne Groupe / raid :"] = "Who can set your Group / raid row:",
    ["personne"] = "nobody",
    [" (réglable)"] = " (you can set it)",
    ["Choix unique pour cette classe."] = "Single choice for this class.",
    ["Pas de choix unique : sa grille s'applique."] = "No single choice: their grid applies.",
    -- D44, D45 (2026-10-11) : Épines aux tanks, la ligne du druide, les buffs courts
    ["%s à tous"] = "%s for everyone",
    ["Coché : %s va à tous ceux qui ne l'ont pas. Décoché : aux tanks de ton groupe seulement (rôle Tank, ou main tank du raid)."] =
        "Ticked: %s goes to everyone who doesn't have it. Unticked: only the tanks of your group (Tank role, or raid main tank).",
    ["Buffs courts"] = "Short buffs",
    ["Un buff de 10 min est reproposé quand il lui reste moins de %d min. Clic, clic droit ou molette : changer."] =
        "A 10-minute buff is offered again once it has less than %d min left. Click, right-click or mouse wheel: change.",
    ["courts : sous %d min"] = "short: under %d min",
    ["Buffs courts (10 min) : rafraîchir s'il leur reste moins de %d min"] = "Short buffs (10 min): refresh when less than %d min left",
    -- D47 (2026-10-11) : une case « à tous » par buff court
    ["À tous :"] = "For everyone:",
    ["Composant manquant : ce buff n'est pas proposé tant que tu n'en as pas."] =
        "Missing reagent: this buff isn't offered until you have some.",
    ["Coché : %s va à tous ceux qui ne l'ont pas. Décoché : à toi et à ton groupe seulement."] =
        "Ticked: %s goes to everyone who doesn't have it. Unticked: only you and your group.",
    ["Un buff court (10 min) ne va qu'à toi et à ton groupe (un buff de tank : aux tanks), sauf si tu coches « à tous » sous le titre du tableau."] =
        "A short buff (10 min) only goes to you and your group (a tank buff: to the tanks), unless you tick \"for everyone\" under the panel title.",
    -- D43 (2026-10-11) : mage, prêtre, druide n'ont rien à régler
    ["Buffs sans restriction : il les pose à qui ne les a pas."] = "Unrestricted buffs: they cast them on whoever lacks them.",
    ["Tes buffs vont à tous ceux qui ne les ont pas : rien à régler. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."] =
        "Your buffs go to everyone who doesn't have them: nothing to set. A mana buff is never offered to warriors or rogues.",
    ["Toi : chef ou assistant = %s, ton option = %s"] = "You: leader or assistant = %s, your option = %s",
    ["oui"] = "yes",
    ["non"] = "no",
    ["le chef et ses assistants"] = "the leader and assistants",
    ["n'importe qui du groupe"] = "anyone in the group",
    ["%s a réglé ta ligne Groupe / raid."] = "%s set your Group / raid row.",
    ["Clic ou molette : régler sa ligne (il te le permet)."] = "Click or mouse wheel: set their row (they allow you to).",
    [" (avant toi)"] = " (before you)",
    [" (après toi)"] = " (after you)",
    ["Aucun autre Serial Buffer dans ton groupe."] = "No other Serial Buffer in your group.",
    ["Pas de groupe."] = "Not in a group.",
    ["Serial Buffer dans ton groupe :"] = "Serial Buffer in your group:",
    ["liste les Serial Buffer de ton groupe"] = "lists the Serial Buffers in your group",
    ["%d min"] = "%d min",
    ["%d s"] = "%d s",
    ["Groupe / raid : un choix unique pour les membres de ton groupe ou raid ; vide, la grille du dessus s'applique. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."] = "Group / raid: a single choice for the members of your group or raid; empty, the grid above applies. A mana buff is never offered to warriors or rogues.",
    ["Options : quels buffs sur quelles classes"] = "Options: which buffs on which classes",
    ["%d illisible(s) : le jeu cache leur nom ou leurs buffs."] = "%d unreadable: the game hides their name or their buffs.",
    -- D52 : mode à l'aveugle (2026-10-14)
    ["Buffs cachés par le jeu : la liste suit tes propres sorts."] = "Buffs hidden by the game: the list follows your own casts.",
    ["Mode à l'aveugle forcé : la liste suit tes propres sorts (cette séance)."] = "Blind mode forced: the list follows your own casts (this session).",
    ["Mode à l'aveugle automatique : seulement quand le jeu cache les buffs."] = "Blind mode automatic: only when the game hides buffs.",
    ["suit tes propres sorts au lieu des buffs lus (cette séance)"] = "follow your own casts instead of reading buffs (this session)",
    ["Raid"] = "Raid",
    ["Groupe"] = "Group",
    ["Autour de toi"] = "Around you",
    ["Hors de portée"] = "Out of range",
    ["Montrer les joueurs marqués PvP"] = "Show PvP-flagged players",
    ["Options indisponibles sur ce client."] = "Options are unavailable on this client.",
    ["ouvre les options"] = "opens the options",
    ["Buff suivant"] = "Next buff",
    ["Rafraîchir un buff s'il lui reste moins de %d min"] = "Refresh a buff with less than %d min left",
    -- D40 : groupe seul ; D41 : la touche « buff suivant » dans l'en-tête.
    ["Groupe seul"] = "Group only",
    ["Coché : seuls toi et ton groupe ou ton raid sont listés ; les joueurs autour de toi sont ignorés."] = "Checked: only you and your group or raid are listed; players around you are ignored.",
    ["Groupe seul : ignorer les joueurs autour de toi"] = "Group only: ignore players around you",
    ["Personne à buffer dans ton groupe."] = "Nobody in your group needs a buff.",
    ["Joueurs autour ignorés : seuls toi et ton groupe sont listés."] = "Players around you ignored: only you and your group are listed.",
    ["Joueurs autour listés."] = "Players around you are listed.",
    ["montre ou ignore les joueurs autour de toi (groupe seul)"] = "shows or ignores players around you (group only)",
    ["Touche « buff suivant » : %s"] = "“Next buff” key: %s",
    ["Aucune touche pour « buff suivant »."] = "No key bound to “Next buff”.",
    ["Clic : la page Raccourcis du jeu, section Serial Buffer."] = "Click: the game's Keybindings page, Serial Buffer section.",
    ["touche ?"] = "key?",
    -- Codes courts de la souris dans l'en-tête (Molette Haut / Bas, bouton de Souris N)
    ["MH"] = "WU",
    ["MB"] = "WD",
    ["S%d"] = "M%d",
    ["Page des raccourcis indisponible : Échap > Options > Raccourcis > Serial Buffer."] = "Keybindings page unavailable: Esc > Options > Keybindings > Serial Buffer.",
    ["ta touche « buff suivant », et la page des raccourcis pour la changer"] = "your “Next buff” key, and the Keybindings page to change it",
    -- Signaler un bug ou une idée (SerialBuffer_Report.lua, 2026-10-07)
    ["Signaler un bug ou proposer une idée"] = "Report a bug or suggest an idea",
    ["Bug"] = "Bug",
    ["Idée"] = "Idea",
    ["Sans compte GitHub"] = "No GitHub account",
    ["Lien copié : colle-le (Ctrl+V) dans ton navigateur."] = "Link copied: paste it (Ctrl+V) into your browser.",
    ["Fermer"] = "Close",
    ["Copie ce lien (Ctrl+C) et ouvre-le dans ton navigateur : le formulaire arrive avec la version déjà remplie."] = "Copy this link (Ctrl+C) and open it in your browser: the form comes up with the version already filled in.",
    ["Pas de compte GitHub ? Copie ce lien (Ctrl+C) et laisse un commentaire sur la page CurseForge."] = "No GitHub account? Copy this link (Ctrl+C) and leave a comment on the CurseForge page.",
    ["Un bug, ou une idée pour l'addon ? Choisis ci-dessous : l'addon te donne le lien du formulaire, déjà rempli."] = "A bug, or an idea for the addon? Pick below: the addon gives you the link to the form, already filled in.",
    ["signaler un bug ou proposer une idée (lien vers un ticket GitHub)"] = "report a bug or suggest an idea (link to a GitHub issue)",
    -- Afficher le tableau depuis les options (2026-10-09)
    ["Afficher le tableau (/sbuff)"] = "Show the panel (/sbuff)",
    ["Tableau caché. /sbuff, ou la case « Afficher le tableau » des options, le réaffiche."] = "Panel hidden. /sbuff, or the \"Show the panel\" box in the options, brings it back.",
    -- Chat sobre (2026-10-11) : une commande à deux états tapée seule dit l'état et le mot qui le change
    ["(/sbuff %s %s pour changer)"] = "(/sbuff %s %s to change it)",
    -- D51 : lignes du tableau au plus (2026-10-14)
    ["Lignes du tableau, au plus"] = "Max rows in the panel",
    -- D53 : le tableau réduit à sa barre de titre (2026-11-03)
    ["Réduire le tableau à sa barre de titre"] = "Collapse the panel to its title bar",
    ["Déplier le tableau"] = "Expand the panel",
    ["Réduit, la touche « buff suivant » buffe toujours le premier de la liste."] = "Collapsed, the “Next buff” key still buffs the top of the list.",
    -- pallypower.md : un paladin que PallyPower règle (2026-12-12)
    ["PallyPower est chargé : tes bénédictions suivent ses affectations (par classe, ou par joueur). La grille ci-dessous ne sert qu'aux classes qu'il laisse vides, et personne ne règle ta ligne Groupe / raid à ta place."] = "PallyPower is loaded: your blessings follow its assignments (per class, or per player). The grid below only covers the classes it leaves empty, and nobody else sets your Group / raid row.",
    -- Estomper le tableau quand il n'y a personne à buffer (case des options)
    ["Estomper s'il n'y a rien à faire"] = "Fade when nothing to do",
}
if locale ~= "enUS" and locale ~= "enGB" then NS.LocaleEN = T; return end
for k, v in pairs(T) do NS.L[k] = v end
