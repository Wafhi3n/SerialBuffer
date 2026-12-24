-- SerialBuffer_Locale_esES.lua — overlay ESPAGNOL (esES/esMX). Clé FR → texte ES.
-- Chargé APRÈS SerialBuffer_Locale.lua (qui crée NS.L). Sur un client non espagnol : early-return.
local _, NS = ...
NS = NS or _G.SerialBuffer
if not NS or not NS.L then return end

local locale = GetLocale and GetLocale() or "enUS"
if locale ~= "esES" and locale ~= "esMX" then return end

local T = {
    ["version %s. Tape /%s aide pour l'aide."]                                      = "versión %s. Escribe /%s ayuda para ver la ayuda.",
    ["version %s"]                                                                  = "versión %s",
    ["Commandes :"]                                                                 = "Comandos:",
    ["affiche la version"]                                                          = "muestra la versión",
    ["affiche ou cache le tableau"]                                                 = "muestra u oculta la tabla",
    ["montre ou cache les joueurs PvP"]                                             = "muestra u oculta a los jugadores JcJ",
    ["Joueurs PvP affichés."]                                                       = "Jugadores JcJ visibles.",
    ["Joueurs PvP cachés, sauf quand tu es marqué toi-même."]                       = "Jugadores JcJ ocultos, salvo cuando tú mismo estás marcado JcJ.",
    ["Pas pendant un combat."]                                                      = "No durante un combate.",
    ["PvP"]                                                                         = "JcJ",
    ["En instance : seul ton groupe est listé."]                                    = "En una instancia: solo se muestra tu grupo.",
    ["Ta classe n'a pas de buff à poser sur les autres."]                           = "Tu clase no tiene beneficios para lanzar a otros.",
    ["Plaques des joueurs amis coupées : l'addon ne voit pas les joueurs autour de toi."] = "Placas de jugadores amistosos desactivadas: el addon no ve a los jugadores a tu alrededor.",
    ["Pour les voir : %s > %s > %s."]                                               = "Para verlos: %s > %s > %s.",
    ["+%d autres"]                                                                  = "+%d más",
    ["Personne à buffer autour de toi."]                                            = "Nadie a tu alrededor necesita un beneficio.",
    ["Tournée finie !"]                                                             = "¡Ronda terminada!",
    ["%d à buffer"]                                                                 = "%d por bufear",
    ["Aucun de tes buffs n'est reconnu (ids : %s). Préviens l'auteur de l'addon."]  = "Ninguno de tus beneficios fue reconocido (ids: %s). Avisa al autor del addon.",
    ["non appris"] = "no aprendido",
    ["Une bénédiction par classe : le 1er choix, sinon le suivant"] = "Una bendición por clase: la 1.ª opción, si no la siguiente",
    ["Tes buffs par classe, dans l'ordre"] = "Tus beneficios por clase, en orden",
    ["Toutes"] = "Todas",
    ["Choix %d"] = "Opción %d",
    ["Buff %d"] = "Beneficio %d",
    ["Vide"] = "Vacío",
    ["Vide : la grille du dessus s'applique."] = "Vacío: se aplica la tabla de arriba.",
    ["Clic ou molette : buff suivant. Clic droit : précédent."] = "Clic o rueda: beneficio siguiente. Clic derecho: anterior.",
    ["Remplir : recopie la case « Toutes » sur toutes les classes"] = "Rellenar: copia la casilla «Todas» en todas las clases",
    ["Remettre cette classe par défaut"] = "Restablecer esta clase",
    ["Tout par défaut"] = "Restablecer todo",
    ["buffé"] = "aplicado",
    ["groupe changé"] = "grupo cambiado",
    ["expiré"] = "expirado",
    ["Groupe / raid : qui pose quoi"] = "Grupo / banda: quién pone qué",
    ["Toi"] = "Tú",
    ["Toi, après répartition"] = "Tú, tras el reparto",
    ["Qui peut régler ta ligne Groupe / raid :"] = "Quién puede ajustar tu fila Grupo / banda:",
    ["personne"] = "nadie",
    [" (réglable)"] = " (ajustable)",
    ["Choix unique pour cette classe."] = "Opción única para esta clase.",
    ["Pas de choix unique : sa grille s'applique."] = "Sin opción única: se aplica su tabla.",
    -- D44, D45 (2026-10-11) : Épines aux tanks, la ligne du druide, les buffs courts
    ["%s à tous"] = "%s para todos",
    ["Coché : %s va à tous ceux qui ne l'ont pas. Décoché : aux tanks de ton groupe seulement (rôle Tank, ou main tank du raid)."] =
        "Marcada: %s va a todos los que no lo tienen. Sin marcar: solo a los tanques de tu grupo (rol de tanque, o tanque principal de la banda).",
    ["Buffs courts"] = "Beneficios cortos",
    ["Un buff de 10 min est reproposé quand il lui reste moins de %d min. Clic, clic droit ou molette : changer."] =
        "Un beneficio de 10 min se vuelve a ofrecer cuando le quedan menos de %d min. Clic, clic derecho o rueda: cambiar.",
    ["courts : sous %d min"] = "cortos: menos de %d min",
    ["Buffs courts (10 min) : rafraîchir s'il leur reste moins de %d min"] = "Beneficios cortos (10 min): renovar si les quedan menos de %d min",
    -- D47 (2026-10-11) : une case « à tous » par buff court
    ["À tous :"] = "Para todos:",
    ["Composant manquant : ce buff n'est pas proposé tant que tu n'en as pas."] =
        "Falta el componente: este beneficio no se ofrece hasta que tengas alguno.",
    ["Coché : %s va à tous ceux qui ne l'ont pas. Décoché : à toi et à ton groupe seulement."] =
        "Marcada: %s va a todos los que no lo tienen. Sin marcar: solo a ti y a tu grupo.",
    ["Un buff court (10 min) ne va qu'à toi et à ton groupe (un buff de tank : aux tanks), sauf si tu coches « à tous » sous le titre du tableau."] =
        "Un beneficio corto (10 min) solo va a ti y a tu grupo (uno de tanque: a los tanques), salvo si marcas «para todos» bajo el título del panel.",
    -- D43 (2026-10-11) : mage, prêtre, druide n'ont rien à régler
    ["Buffs sans restriction : il les pose à qui ne les a pas."] = "Beneficios sin restricción: los lanza a quien no los tenga.",
    ["Tes buffs vont à tous ceux qui ne les ont pas : rien à régler. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."] =
        "Tus beneficios van a todos los que no los tienen: nada que ajustar. Un beneficio de maná nunca se ofrece a guerreros ni a pícaros.",
    ["Toi : chef ou assistant = %s, ton option = %s"] = "Tú: líder o asistente = %s, tu opción = %s",
    ["oui"] = "sí",
    ["non"] = "no",
    ["le chef et ses assistants"] = "el líder y sus asistentes",
    ["n'importe qui du groupe"] = "cualquiera del grupo",
    ["%s a réglé ta ligne Groupe / raid."] = "%s ha ajustado tu fila Grupo / banda.",
    ["Clic ou molette : régler sa ligne (il te le permet)."] = "Clic o rueda: ajustar su fila (te lo permite).",
    [" (avant toi)"] = " (antes que tú)",
    [" (après toi)"] = " (después de ti)",
    ["Aucun autre Serial Buffer dans ton groupe."] = "Ningún otro Serial Buffer en tu grupo.",
    ["Pas de groupe."] = "No estás en un grupo.",
    ["Serial Buffer dans ton groupe :"] = "Serial Buffer en tu grupo:",
    ["liste les Serial Buffer de ton groupe"] = "lista los Serial Buffer de tu grupo",
    ["%d min"] = "%d min",
    ["%d s"] = "%d s",
    ["Groupe / raid : un choix unique pour les membres de ton groupe ou raid ; vide, la grille du dessus s'applique. Un buff de mana n'est jamais proposé aux guerriers ni aux voleurs."] = "Grupo / banda: una única opción para los miembros de tu grupo o banda; vacía, se aplica la tabla de arriba. Un beneficio de maná nunca se ofrece a guerreros ni pícaros.",
    ["Options : quels buffs sur quelles classes"] = "Opciones: qué beneficios en qué clases",
    ["%d illisible(s) : le jeu cache leur nom ou leurs buffs."] = "%d ilegible(s): el juego oculta su nombre o sus beneficios.",
    -- D52 : mode à l'aveugle (2026-10-14)
    ["Buffs cachés par le jeu : la liste suit tes propres sorts."] = "Beneficios ocultos por el juego: la lista sigue tus propios hechizos.",
    ["Mode à l'aveugle forcé : la liste suit tes propres sorts (cette séance)."] = "Modo a ciegas forzado: la lista sigue tus propios hechizos (esta sesión).",
    ["Mode à l'aveugle automatique : seulement quand le jeu cache les buffs."] = "Modo a ciegas automático: solo cuando el juego oculta los beneficios.",
    ["suit tes propres sorts au lieu des buffs lus (cette séance)"] = "sigue tus propios hechizos en vez de los beneficios leídos (esta sesión)",
    ["Raid"] = "Banda",
    ["Groupe"] = "Grupo",
    ["Autour de toi"] = "A tu alrededor",
    ["Hors de portée"] = "Fuera de alcance",
    ["Montrer les joueurs marqués PvP"] = "Mostrar jugadores marcados JcJ",
    ["Options indisponibles sur ce client."] = "Opciones no disponibles en este cliente.",
    ["ouvre les options"] = "abre las opciones",
    ["Buff suivant"] = "Siguiente beneficio",
    ["Rafraîchir un buff s'il lui reste moins de %d min"] = "Renovar un beneficio si le quedan menos de %d min",
    -- D40 : groupe seul ; D41 : la touche « buff suivant » dans l'en-tête.
    ["Groupe seul"] = "Solo grupo",
    ["Coché : seuls toi et ton groupe ou ton raid sont listés ; les joueurs autour de toi sont ignorés."] = "Marcado: solo se listan tú y tu grupo o banda; se ignora a los jugadores a tu alrededor.",
    ["Groupe seul : ignorer les joueurs autour de toi"] = "Solo grupo: ignorar a los jugadores a tu alrededor",
    ["Personne à buffer dans ton groupe."] = "Nadie de tu grupo necesita un beneficio.",
    ["Joueurs autour ignorés : seuls toi et ton groupe sont listés."] = "Jugadores a tu alrededor ignorados: solo se listan tú y tu grupo.",
    ["Joueurs autour listés."] = "Se listan los jugadores a tu alrededor.",
    ["montre ou ignore les joueurs autour de toi (groupe seul)"] = "muestra o ignora a los jugadores a tu alrededor (solo grupo)",
    ["Touche « buff suivant » : %s"] = "Tecla «Siguiente beneficio»: %s",
    ["Aucune touche pour « buff suivant »."] = "Ninguna tecla asignada a «Siguiente beneficio».",
    ["Clic : la page Raccourcis du jeu, section Serial Buffer."] = "Clic: la página de asignación de teclas del juego, sección Serial Buffer.",
    ["touche ?"] = "¿tecla?",
    -- Codes courts de la souris dans l'en-tête (Molette Haut / Bas, bouton de Souris N)
    ["MH"] = "RA",
    ["MB"] = "RB",
    ["S%d"] = "R%d",
    ["Page des raccourcis indisponible : Échap > Options > Raccourcis > Serial Buffer."] = "Página de teclas no disponible: Esc > Opciones > Asignación de teclas > Serial Buffer.",
    ["ta touche « buff suivant », et la page des raccourcis pour la changer"] = "tu tecla «Siguiente beneficio» y la página de teclas para cambiarla",
    -- Signaler un bug ou une idée (SerialBuffer_Report.lua, 2026-10-07)
    ["Signaler un bug ou proposer une idée"] = "Informar de un error o proponer una idea",
    ["Bug"] = "Error",
    ["Idée"] = "Idea",
    ["Sans compte GitHub"] = "Sin cuenta de GitHub",
    ["Lien copié : colle-le (Ctrl+V) dans ton navigateur."] = "Enlace copiado: pégalo (Ctrl+V) en tu navegador.",
    ["Fermer"] = "Cerrar",
    ["Copie ce lien (Ctrl+C) et ouvre-le dans ton navigateur : le formulaire arrive avec la version déjà remplie."] = "Copia este enlace (Ctrl+C) y ábrelo en tu navegador: el formulario aparece con la versión ya rellenada.",
    ["Pas de compte GitHub ? Copie ce lien (Ctrl+C) et laisse un commentaire sur la page CurseForge."] = "¿Sin cuenta de GitHub? Copia este enlace (Ctrl+C) y deja un comentario en la página de CurseForge.",
    ["Un bug, ou une idée pour l'addon ? Choisis ci-dessous : l'addon te donne le lien du formulaire, déjà rempli."] = "¿Un error o una idea para el addon? Elige abajo: el addon te da el enlace al formulario, ya rellenado.",
    ["signaler un bug ou proposer une idée (lien vers un ticket GitHub)"] = "informar de un error o proponer una idea (enlace a una incidencia de GitHub)",
    -- Afficher le tableau depuis les options (2026-10-09)
    ["Afficher le tableau (/sbuff)"] = "Mostrar la tabla (/sbuff)",
    ["Tableau caché. /sbuff, ou la case « Afficher le tableau » des options, le réaffiche."] = "Tabla oculta. /sbuff, o la casilla «Mostrar la tabla» de las opciones, la vuelve a mostrar.",
    -- Chat sobre (2026-10-11) : une commande à deux états tapée seule dit l'état et le mot qui le change
    ["(/sbuff %s %s pour changer)"] = "(/sbuff %s %s para cambiarlo)",
    -- D51 : lignes du tableau au plus (2026-10-14)
    ["Lignes du tableau, au plus"] = "Filas de la tabla, como máximo",
    -- D53 : le tableau réduit à sa barre de titre (2026-11-03)
    ["Réduire le tableau à sa barre de titre"] = "Plegar la tabla a su barra de título",
    ["Déplier le tableau"] = "Desplegar la tabla",
    ["Réduit, la touche « buff suivant » buffe toujours le premier de la liste."] = "Plegada, la tecla «Siguiente beneficio» sigue lanzando el beneficio al primero de la lista.",
    ["PallyPower est chargé : tes bénédictions suivent ses affectations (par classe, ou par joueur). La grille ci-dessous ne sert qu'aux classes qu'il laisse vides, et personne ne règle ta ligne Groupe / raid à ta place."] = "PallyPower está cargado: tus bendiciones siguen sus asignaciones (por clase o por jugador). La tabla de abajo solo sirve para las clases que deja vacías, y nadie más ajusta tu fila Grupo / banda.",
    ["Estomper s'il n'y a rien à faire"] = "Desvanecer si no hay nada que hacer",
}
for k, v in pairs(T) do NS.L[k] = v end
