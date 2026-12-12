# Serial Buffer : la tournée des buffs en extérieur

> État : **validée par le user le 2026-10-04 (D1 à D29), faisabilité prouvée par la sonde**
> (relevés R1 à R5). **Étendue le 2026-10-05 (D30 à D33)** : le groupe et le raid passent devant,
> la liste du groupe vit aussi en instance, un rouage sur le tableau ouvre une grille buffs × classes.
> · Rédigée le 2026-10-04 · Idée du user le 2026-10-04, périmètre tranché par lui le même jour
> (cf. Décisions).
> **Le mécanisme retenu** : on **voit** les joueurs par leurs plaques (portée et buffs se lisent
> sur le jeton), on les **buffe** par un bouton macro à leur nom complet (`/targetexact Prénom
> Nom`). Le jeu refuse de lancer un sort sur un jeton de plaque (H1 fausse, H8 tient).
> Cible : WoW: Forever / Camelot (16001) · Addon : **Serial Buffer** (`SerialBuffer`, `/sbuff`),
> créé le 2026-10-04 (squelette `c886176`), déclaré **inactif** dans `addons.json` tant que c'est
> un squelette.
> Rédigée d'abord dans l'outillage (branche `docs/spec-serial-buffer`, `d62b315`, non fusionnée),
> puis déménagée ici. C'est **cette** copie qui fait foi.

## Le problème

Sur Forever, un buff dure une heure. Un mage, un prêtre, un druide ou un paladin qui veut en faire
profiter les joueurs qu'il croise doit les cibler un par un, vérifier dans l'infobulle s'ils ont déjà
le buff, lancer le sort, puis chercher le suivant. Dans une ville ou un camp de quête, on ne sait plus
qui on a déjà fait. Personne ne fait donc la tournée, et la plupart des joueurs passent sans buff.

## Ce qu'on veut

Hors combat, en extérieur, **un tableau sur le côté de l'écran** liste les joueurs amis autour de toi
**à qui il manque un de tes buffs** :
- ceux qui sont **à portée de sort** ;
- **les membres de ton groupe ou de ton raid, même hors de portée**, marqués comme tels.

En instance (donjon, raid), le tableau ne liste que ton groupe ou ton raid (D31) : les inconnus
sont une affaire d'extérieur, le groupe se buffe partout. Dehors aussi, une case « Groupe seul » de
l'en-tête coupe les joueurs autour (D40).

Les joueurs y sont rangés **dans l'ordre où ils sont entrés dans la liste** : le premier entré est en
tête (FIFO). **Les membres de ton groupe ou de ton raid passent devant**, dans une partie à eux en
haut du tableau (D30) ; les autres suivent. Un clic sur une ligne lance le buff sur ce joueur. Une touche « buff suivant » lance le
buff sur le premier de la liste qui est à portée, sans viser personne. Un joueur buffé **sort de la
liste tout de suite** : on enchaîne. Quand elle est vide, la tournée est finie.

Tous les buffs que ta classe sait poser sur un autre joueur sont cochés d'office ; tu décoches ce
que tu ne veux pas, **classe par classe**, dans une grille des options (une ligne par buff, une
colonne par classe de la cible, comme un tableur ; D33), qu'un rouage du tableau ouvre (D32). Le
paladin pose **la première bénédiction de sa liste de priorité qu'il connaît et qui est cochée pour
la classe de la cible** (Rois > Sagesse > Puissance par défaut), réglable dans les options du jeu
(Options > AddOns). **Un buff de mana ne va jamais à une classe sans mana** : pas de Sagesse ni
d'Intelligence des Arcanes pour un guerrier ou un voleur.

Chaque buff part **d'un clic ou d'une touche du joueur**. L'addon prépare la file, le joueur appuie.

Chaque ligne nomme le joueur et le buff qu'elle va lancer. Il n'y a **qu'une ligne par joueur**,
même s'il lui manque plusieurs buffs : elle propose le prochain qui manque.

## Ce qu'on NE fait PAS

- **Lancer un sort sans clic ni touche.** Le jeu l'interdit (`CastSpellByName` est protégé sur
  Forever), et ce n'est pas l'esprit de l'addon.
- **Les inconnus en instance** (donjon, raid, champ de bataille) : les plaques amies y sont
  interdites sur l'interface moderne (H2) et les noms peuvent y devenir secrets. En instance, la
  liste ne montre **que ton groupe ou ton raid** (D31).
- **Recalculer pendant ton combat** : le jeu interdit de changer les boutons sécurisés en combat. Le
  tableau reste affiché, figé ; seules les lignes du groupe restent cliquables (D36).
- **Version de groupe des buffs** (Illumination des Arcanes, Prière de robustesse, Don du fauve) en
  v1 : elle coûte des composants et ne touche que ton groupe. Les membres de ton groupe reçoivent la
  version simple, comme tout le monde. *Piste du user (2026-10-05), pour un palier futur : avec les
  bénédictions supérieures et les buffs de groupe, la partie du groupe montrerait une ligne par
  CLASSE (son icône) au lieu d'une ligne par joueur, et en raid par classe ET numéro de groupe
  (« classe + n° de groupe si c'est un raid ») ; le temps restant et le décompte en combat (D39)
  valent pour les buffs à cible unique.*
- **Buffs sur soi seul** (armures, Feu intérieur…) : ce n'est pas une tournée.
- **Sorts qui changent les dégâts ou les soins reçus** (Amplifier la magie, Atténuer la magie) : on ne
  les impose pas à un inconnu.
- **Coordination entre buffeurs** (qui buffe qui, répartition des bénédictions entre paladins) :
  aucun message réseau en v1. *Idée du user le 2026-10-05 pour la suite : spec à part,
  `coordination.md` (brouillon).*
- **Aucun message aux joueurs buffés** (chuchotement, /dire) : c'est du spam.
- **Rien du voisinage n'est sauvegardé** : ni nom, ni GUID. La liste vit le temps de la session.
- **Classes sans buff à poser sur un autre** (chasseur, guerrier, voleur) : rien. Le démoniste et
  le chaman y étaient jusqu'à D46 et D48 (2026-10-11).

## Ce qui n'est pas encore prouvé

La liste repose sur des faits que personne n'a encore mesurés sur Forever. La source Blizzard citée
est celle du build 70205, lue le 2026-10-04.

- **H1 : un bouton sécurisé lance un sort sur un joueur désigné par sa plaque** (jeton
  `nameplateN`). Côté Lua, `SECURE_ACTIONS.spell` (`SecureTemplates.lua`) transmet l'unité telle
  quelle à `CastSpellByID` / `CastSpellByName`. **FAUSSE (R3)** : le jeu ignore ce sort en silence.
  Le repli H8, le ciblage par le nom, **tient (R4)**, et les inconnus restent donc dans le
  périmètre.
- **H2 : dehors, la plaque d'un joueur ami arrive comme une plaque normale** (`NAME_PLATE_UNIT_ADDED`),
  pas comme une plaque interdite (`FORBIDDEN_NAME_PLATE_UNIT_ADDED`). En instance, elle est interdite
  sur l'interface moderne (vu sur TBC 2.5.6 en juillet 2026).
  **Mesuré sur Forever : interdite en instance (R1), normale dehors (R3).**
- **H3 : on sait si un joueur est à portée du sort** : `C_Spell.IsSpellInRange(sort, jeton)` est
  documentée, sans `HasRestrictions` (le marqueur d'une fonction protégée). **Mesuré (R1) : elle
  répond oui ou non sur un jeton de plaque, même interdite.**
- **H4 : on sait si un inconnu a déjà le buff**, quel que soit le joueur qui l'a posé et son rang :
  `C_UnitAuras.GetUnitAuraBySpellID` ou `GetAuraDataBySpellName`, documentées sans
  `HasRestrictions`. Trois réserves :
  - leur résultat peut devenir secret sous restriction (`SecretWhenUnitAuraRestricted`), d'où le
    combat et les instances exclus ;
  - leur argument d'unité est typé `UnitTokenRestrictedForAddOns`, un type que la doc ne définit
    nulle part. **Mesuré (R1) : un jeton de plaque, même interdite, est accepté hors combat**, et
    les deux lectures rendent l'aura et le temps qui reste ;
  - un sort à rangs porte un id par rang. **Mesuré (R1) : Forever garde les rangs.** Le nom
    « Blessing of Might » se résout en 19834 (rang 2), alors que le rang 1 est 19740. La lecture
    **par nom** est donc la bonne, puisqu'elle ne dépend pas du rang.
- **H5 : les plaques amies s'affichent au moins aussi loin que portent les buffs.** Sinon la liste
  rate des joueurs à portée. Aucune CVar de distance n'apparaît dans la source Camelot.
  **Tient à Ironforge (R3, R4)** : chaque relevé compte de 1 à 3 joueurs « hors portée », donc les
  plaques voient plus loin que Bénédiction de puissance.
- **H6 : un buff de haut rang sur un joueur de bas niveau** est soit refusé, soit lancé à un rang
  inférieur par le jeu. **Mesuré en partie (R5)** : Puissance (rang 2) passe sur un niveau 2, et
  Sagesse (rang 1, le seul connu) est refusée sur un niveau 2. Cela colle avec la règle de vanilla
  (cible ≥ niveau du sort − 10), mais **cette règle reste une hypothèse**. On ne sait pas non plus
  si le jeu abaisse le rang quand un rang plus bas est connu. Le test qui tranche : Puissance sur
  un niveau 1, puis lire le `spellId` de l'aura (19740 = rang abaissé ; refus = pas d'abaissement).
- **H7 : buffer un joueur en combat te met en combat**, ce qui figerait la liste. C'est le
  comportement connu du jeu, **pas mesuré** sur Forever. D16 exclut de toute façon les joueurs en
  combat.

### Relevés de la sonde

- **R1, 2026-10-04 16:31 et 16:32**, build 70205. Personnage : Rédemption (paladin), compte n° 4.
  Lieu : **en donjon, hors combat**, avec 4 joueurs amis (probablement le groupe). Ce que dit le
  journal de `DevMacroDB` :
  - les 4 plaques sont **INTERDITES** (`GetNamePlateForUnit` rend `nil`), et l'événement
    `FORBIDDEN_NAME_PLATE_UNIT_ADDED` est arrivé 9 fois pour des joueurs amis ;
  - les **noms se lisent en clair** sur ces jetons ;
  - `IsSpellInRange` rend « oui » ;
  - `GetAuraDataBySpellName` et `GetUnitAuraBySpellID` rendent l'aura sans erreur, y compris pour
    un joueur en combat ;
  - Bénédiction de puissance (19834) : **il reste 51 min**, sur un buff qui dure 5 minutes en
    vanilla. Cela corrobore D4 (1 h sur Forever).

  H1 n'a pas été éprouvée : la sonde ne vise pas une plaque interdite d'elle-même.
- **R2, 2026-10-04 16:35 et 16:36**, même lieu, même personnage. Mêmes résultats que R1. Entre
  deux relevés pris à 32 s d'écart, Gecko passe de `nameplate3` à `nameplate2` : les jetons
  changent de joueur en quelques secondes, d'où la règle « une ligne suit son joueur, jamais un
  jeton » (critère 11). Aucun bouton n'a été visé, donc H1 n'est toujours pas éprouvée.
- **R3, 2026-10-04 de 16:42 à 16:50, Ironforge**, dehors, hors combat, même personnage.
  - **Journal à 16:42** :
    - 19 joueurs amis, **aucune plaque interdite** : H2 vaut dehors ;
    - portée et auras lues sur tous ;
    - le bouton vise Polymorphme (`nameplate1`) ; quatorze clics entre 1 et 4 s après, et **aucun
      envoi de sort, aucun message d'erreur, aucun blocage d'addon**.
  - **Rapporté par le user**, avec le journal de ces gestes pas encore relu :
    - (3) `/cast [@nameplate3] Blessing of Might`, tapé à la main : **rien** ;
    - (4) le même bouton sur `target` : **buffe** ;
    - (5) le même bouton sur `player` : **buffe** ;
    - (6) le bouton qui lance par id (19834) sur `player` : rien. Le user venait de recevoir ce
      buff à l'étape 5, donc l'erreur « déjà actif » peut l'expliquer : ce n'est **pas un fait**
      tant que le journal n'est pas lu.
  - **Verdict : H1 est fausse.** Le jeu ignore en silence un sort lancé sur un jeton de plaque, que
    ce soit par le bouton ou par une macro tapée, alors que le même bouton marche sur `target` et
    sur `player`. **Doute levé dans le journal de 16:51 à 16:52** : plus de quarante clics sur le
    bouton visant `nameplate1`, puis `nameplate2`, avec `l'unité existe : true` à chaque clic, et
    aucun envoi de sort. Le jeton existait bien.
- **H8, le chemin de repli (TIENT, R4)** : un bouton de type `macro` qui cible par le **nom** et
  non par la plaque. `SECURE_ACTIONS.macro` passe par `C_Macro.RunMacroText`, et `/targetexact`
  existe (`SlashCommands.lua`, `TargetUnit(nom, true)`). Une ligne est donc liée au **nom complet**
  du joueur : le risque du jeton qui change de joueur ne touche plus que la lecture, jamais le
  lancer.
- **R4, 2026-10-04 de 16:57 à 17:00, Ironforge : H8 TIENT.**
  - **1er essai (16:57)** : `/targetexact Indy-Olsen` ne cible personne, et le sort part sur la
    cible d'avant, un sanglier (« Out of range »). Sur Forever, la 2e valeur de `UnitName` est un
    **nom de famille**, pas un royaume (déjà relevé par COC le 2026-09-27). Le nom à cibler est
    donc « Prénom Nom », avec une espace : c'est ce que rend `GetUnitName(unité, true)`.
  - **Corrigé (17:00)**, avec le texte de macro `/cleartarget`, `/targetexact Prénom Nom`,
    `/cast [@target,exists,help,nodead] <sort>`, `/targetlasttarget` :
    - **trois inconnus buffés d'un clic chacun** : Gerald Weatherlight, Monkeymagic Tripitaka,
      Moxxie Fizzlebang ;
    - chaque fois, envoi vers le bon nom complet, sort réussi, aura relue sur le joueur ;
    - **il restait 59 min 58 s** au buff juste après le lancer : Bénédiction de puissance dure
      **1 h** sur Forever (D4 confirmée pour ce sort).
  - **La cible n'est PAS rendue de façon fiable.** Avant le premier clic, tu n'avais pas de
    cible. Après le 1er clic : toujours pas de cible. Après les clics suivants : ta cible devient
    un joueur buffé plus tôt (Gerald), parce que `/targetlasttarget` reprend la cible
    précédente. Le user a tranché : D20.
- **R5, 2026-10-04 de 17:03 à 17:05, Ironforge** (H6).
  - **Journal** : Puissance (19834, rang 2) sur Gnomi Short, **niveau 2**, par le bouton macro :
    sort réussi, aura relue (59 min 58 s).
  - **Rapporté par le user**, lancé à la main, sans texte d'erreur relevé : Sagesse (19742, rang 1)
    est **refusée** sur une cible de niveau 2.

## Cas particuliers

- **Liste vide** : quatre causes, quatre messages distincts. Les plaques amies sont coupées ;
  personne n'est autour ; tout le monde est buffé (« Tournée finie ») ; des joueurs sont illisibles
  (nom ou buffs cachés par le jeu, surtout en instance : D31), comptés dans le pied.
- **Entrée en combat** (D36) : le tableau reste affiché, figé tel qu'au pull, et se recalcule à la
  sortie :
  - les lignes du groupe (et la tienne) restent cliquables, par le jeton de groupe, sans toucher à
    ta cible ; celles des inconnus s'éteignent et ne lancent rien ;
  - une ligne buffée en combat se grise, et ne sort du tableau qu'à la fin du combat ;
  - la touche « buff suivant » descend la liste figée au début du combat, une ligne par appui
    (`touche-en-combat.md`, 2026-10-16 ; avant, elle ne faisait rien en combat) ;
  - si le groupe change pendant le combat, les lignes du groupe affichent « groupe changé » : un
    clic peut alors toucher un autre membre (exception de D36).

  Le figé, le gris et la touche inerte découlent des règles du jeu sur les boutons sécurisés, pas
  d'un choix du user.
- **Instance** (D31) : la liste ne montre que ton groupe ou ton raid, sans les plaques. Un membre
  dont le nom ou les buffs sont illisibles (verrou `Map` : les noms deviennent secrets en donjon)
  n'entre pas, et le pied du tableau compte ces joueurs illisibles, pour qu'une liste vide ne passe
  pas pour une tournée finie.
- **Auras sous restriction** (revue de code du 2026-10-11, `fix/sb-auras-secretes`) : pendant une
  rencontre de boss ou un match PvP, même hors combat, la lecture d'une aura ne rend RIEN, sans erreur
  (doc du jeu : `RequiresNonSecretAura`, `SecretWhenUnitAuraRestricted`). Jusqu'à la v0.5.0 ce rien
  valait « absente » : tout le monde aurait paru non buffé, et une ligne buffée ne sortait plus. Un
  joueur l'a vécu en champ de bataille (CurseForge, 2026-10-14 : « it doesn't register the buff on
  yourself or allys, so never removes it from the list/keeps buffing same buff » ; sa parole, pas
  notre mesure). Ce rien vaut maintenant « caché », et la file passe en **mode à l'aveugle (D52)**
  quand un signe le dit : `C_Secrets.ShouldAurasBeSecret()`, la restriction « match PvP » active,
  ou un champ de bataille / une arène. (`fix/sb-auras-secretes` le comptait d'abord « illisible » :
  le tableau se vidait, et pour le user un addon muet en champ de bataille reste un bug.) **Mesuré
  le 2026-10-11 23:14** (1.60.1.70338, appli du banc) : `ShouldAurasBeSecret` rend `false` en ville
  et en donjon hors combat, où l'aura se lit ; le tableau ne change donc pas là. *Pas mesuré :* un
  champ de bataille, un boss qu'on regarde mort, hors combat.
- **Toi, dans un groupe** : tu es dans la partie du groupe (D30). Seul, tu restes dans la liste à ta
  place d'arrivée, comme avant (D8).
- **Joueur déjà buffé par quelqu'un d'autre**, ou avec un rang plus fort : il a le buff, il n'entre
  pas dans la liste.
- **Il reste moins de 10 minutes au buff d'un joueur** (D11) : il rentre dans la liste, en fin de
  file. Même chose quand le buff a expiré.
- **Un inconnu sort de portée puis revient** : il sort de la liste, puis y rentre en fin de file.
- **Un membre du groupe hors de portée** : il reste dans la liste, marqué « hors de portée », dans
  une partie à lui tout en bas (D25, D30). La touche « buff suivant » le saute. Un clic sur sa ligne laisse le jeu dire qu'il est
  trop loin.
- **Un membre du groupe que le client ne voit pas** (autre carte, déconnecté) : on ne peut pas lire
  ses buffs (`GetUnitAuraBySpellID` rend `nil` pour une unité invisible), donc on ne sait pas s'il
  lui en manque un. Il est donc absent de la liste (D18).
- **Joueur en combat** : absent de la liste (D16). Il y entre, en fin de file, à la fin de son
  combat.
- **Joueur mort ou fantôme, PNJ, joueur de l'autre faction** : jamais dans la liste.
- **Joueur marqué PvP** : absent par défaut (D5).
- **Le sort échoue** (hors de vue, hors de portée, cible invalide) : le joueur reste dans la liste
  mais repasse en fin de file, pour ne pas bloquer la touche « buff suivant ». Le jeu affiche sa
  propre erreur, comme d'habitude. Un « sort pas prêt » (clic martelé pendant le temps de recharge
  global) ne fait rien. **Cible trop basse** : D24.
- **Une plaque disparaît et son jeton passe à un autre joueur** : une ligne suit **son joueur**,
  jamais un jeton. La plaque ne sert qu'à lire ; le lancer passe par le nom complet (H8). Un clic ne
  doit jamais buffer quelqu'un d'autre que le nom affiché.
- **Le nom ciblé n'existe plus** (joueur parti, déconnecté) : `/targetexact` ne cible personne, et
  **rien ne part**. La macro ne lance que sur une cible existante, amie et vivante. Relevé le
  2026-10-04 à 16:57, avant cette garde : le sort partait sur la cible d'avant.
- **Deux prêtres dans la zone** : si l'autre a posé Robustesse, le joueur n'entre pas dans ta liste.
- **Un nom ou un GUID secret** (ne devrait pas arriver dehors) : l'unité est ignorée, sans erreur.
- **Toi-même** : tu entres dans la liste si le buff te manque.

## Décisions

Toutes prises par le user : D1 à D29 le 2026-10-04, D30 à D33 le 2026-10-05.

- **D1 : le nom est « Serial Buffer ».** « Buffomatic » a été écarté parce qu'il est trop proche de
  Buffomat Classic, qui existe déjà sur CurseForge.
- **D2 : une liste hors combat, un clic par buff, et le joueur buffé sort de la liste.**
- **D3 : le terrain, c'est l'extérieur.** Le but est de buffer tout le monde dehors. Pour les
  inconnus seulement depuis D31 (2026-10-05) : le groupe et le raid se buffent aussi en instance.
- **D4 : toutes les classes qui ont des buffs entrent dès la v1.** Selon le user, tous les buffs
  durent 1 h sur Forever. L'addon n'en dépend pas : il lit sur l'aura **le temps qui reste**, et ne
  code aucune durée.
- **D5 : les joueurs marqués PvP sont cachés par défaut**, et une option les affiche (marqués). Les
  buffer te met PvP. Sauf quand tu es déjà marqué toi-même : D50.
- **D6 : l'addon propose d'activer les plaques amies** (en mode « noms seuls ») à la première
  ouverture. Si tu refuses, la question ne revient pas, et une liste vide dit pourquoi.
  *Pas codé* (registre, 2026-10-05). Ce qui existe : plaques coupées, le pied dit la cause, « Plaques
  des joueurs amis coupées : l'addon ne voit pas les joueurs autour de toi. », puis où les rallumer,
  avec les libellés du jeu dans sa langue (`GAMEMENU_OPTIONS` > `NAMEPLATE_OPTIONS_LABEL` >
  `UNIT_NAMEPLATES_SHOW_FRIENDS`, chemin lu dans le code d'UI de Forever 70707 ; sans l'un d'eux,
  pas de chemin). Avant le 2026-11-07, il disait « seuls toi et ton groupe sont vus », qu'un joueur
  a pris pour la case « Groupe seul » restée cochée (CurseForge, 2026-11-07). Code : `Units:PlatesPath`,
  `UI.Footer`.
- **D7 : une ligne par joueur**, qui propose le prochain buff qui lui manque.
- **D8 : l'ordre est FIFO.** Le premier joueur entré dans la liste est en tête. ~~Ni toi ni ton
  groupe ne passez devant~~ : le groupe passe devant depuis D30 (2026-10-05). Le FIFO tient à
  l'intérieur de chaque partie du tableau.
- **D9 : un joueur hors de portée n'est pas dans la liste, sauf s'il est de ton groupe ou de ton
  raid.**
- **D10 : la liste est un tableau sur le côté de l'écran.**
- **D11 : à 10 minutes de l'expiration, un joueur peut revenir dans la liste.**
- ~~D12 : pendant ton combat, le tableau est désactivé, sauf avec une option qui le garde affiché,
  figé~~ : remplacée par D36 le 2026-10-05 (affiché, figé, toujours).
- **D13 : une ligne buffée sort tout de suite**, même si la souris est sur le tableau. « On est un
  serial buffer, on enchaîne. »
- **D14 : tous les buffs de la classe sont cochés par défaut.** Les sorts écartés plus haut
  (Amplifier, Atténuer la magie) n'en font pas partie.
- ~~D15 : le paladin pose une bénédiction par classe de la cible~~ : remplacée par D22.
- **D16 : un joueur en combat n'entre pas dans la liste** (il s'agit des joueurs de la liste, pas
  de toi). Le buffer te mettrait en combat et figerait le tableau (H7). *Depuis D39 (2026-10-05) :
  les inconnus seulement ; un membre de ton groupe en combat reste dans la liste.*
- **D17 : la commande est `/sbuff`.**
- **D18 : un membre du groupe que le client ne voit pas** (autre carte, déconnecté) **est absent de
  la liste** : on ne peut pas savoir s'il lui manque un buff.
- ~~D19 : la table du paladin par classe de cible~~ : remplacée par D22 et D23 le 2026-10-04.
- **D20 : après un buff, on passe au suivant de la file (FIFO)**, comme une pile. Rendre la cible
  que tu avais avant n'est pas un objectif. *Conséquence dérivée, non décidée par le user* : la
  macro n'a plus besoin de `/targetlasttarget`, qui ne rendait de toute façon pas la bonne cible
  (R4). Le dernier joueur buffé reste ciblé.
- ~~D21 : avec l'option « garder en combat », les lignes des inconnus restent cliquables~~ :
  remplacée par D36 le 2026-10-05 (en combat, seules les lignes du groupe sont cliquables).
- **D22 : le paladin suit un ordre de PRIORITÉ, Rois > Sagesse > Puissance par défaut**
  (*depuis D34, le 2026-10-05 : un ordre par classe de la cible, dans la grille ; le défaut reste
  celui-ci, sauf pour le prêtre, le mage et le démoniste depuis D49*), réglable dans
  les options du jeu (Options > AddOns > Serial Buffer). Chaque cible reçoit la première bénédiction
  de la liste que le paladin connaît, qui est cochée et qui lui sert (D23). Une bénédiction que tu ne
  connais pas encore (Rois est un talent) cède simplement sa place à la suivante. Salut n'est pas dans
  la liste. Cela règle Q12. *Depuis le build 70753 de Forever (2026-11-02), ni le Salut ni la Lumière
  n'existent plus dans le jeu (table `SpellName`, lue le 2026-11-03) : l'addon ne les connaît plus.*
- **D24 : une cible trop basse pour un buff sort de la liste POUR CE BUFF**, jusqu'à ce qu'elle monte
  de niveau (retour du user en jeu, 2026-10-04 : « malgré l'erreur target too low elle reste dans la
  liste »). Un paladin passe à la bénédiction suivante de sa priorité ; un prêtre au buff suivant ;
  si tout est refusé, le joueur sort de la liste. Cela règle Q11. L'erreur se reconnaît par son nom
  (`GetGameMessageInfo`, quelle que soit la langue), sinon par son texte.
- **D25 : la première ligne ne bouge pas** (retour du user : « pour qu'on puisse spammer le clic sur
  la première ligne et buffer tout le monde »). Le tableau s'accroche par son coin haut, et le bas
  remonte quand la liste raccourcit. *Conséquence dérivée, non décidée par le user* : les membres du
  groupe hors de portée passent en bas de l'AFFICHAGE, sous les joueurs à portée, pour que la
  première ligne soit toujours quelqu'un qu'on peut buffer. L'ordre FIFO tient à l'intérieur de
  chaque partie.
- **D26 : « un sort plus puissant est actif » écarte le joueur pour CE buff, 20 minutes** (retour
  du user en jeu, 2026-10-04 : l'erreur « empêche le nôtre de se mettre et n'enlève pas la personne
  de la liste »). Il passe au buff suivant, ou sort de la liste. L'erreur se reconnaît par son texte
  (`SPELL_FAILED_AURA_BOUNCED`). *Le délai de 20 min est un choix de code* : on ne sait pas quand le
  sort plus puissant expire.
- **D27 : paladin, la bénédiction voulue déjà posée par un AUTRE paladin avec plus de 30 minutes
  restantes fait passer à la suivante** (décision du user, 2026-10-04 : « le mage a déjà Rois, l'addon
  doit nous faire mettre Sagesse » ; « plus d'une demi-heure » est son exemple de seuil). Un paladin
  ne garde qu'une bénédiction à lui par joueur, d'où trois cas :
  - celle d'un autre, plus de 30 min : la suivante de la priorité ;
  - celle d'un autre, 30 min ou moins : on la refait, pour la rafraîchir (confirmé par le user le
    2026-10-04) ;
  - la sienne, ou un lanceur illisible : le joueur est servi, sauf si elle expire (D11).
  Le lanceur se lit comme le fait Blizzard (`sourceUnit` comparé à `"player"`). Ce n'est **pas
  encore mesuré** sur Forever pour un buff posé par un autre joueur.
- **D28 : hors paladin, un joueur dont le buff a encore plus de 45 minutes n'apparaît pas**
  (demande du user, 2026-10-04 : « idem pour les sorts des autres classes, si un sort a plus de
  45-50 min il n'apparaît pas, sauf config dans les options »). En dessous du seuil, il revient
  dans la liste pour être rafraîchi, quel que soit le lanceur du buff. Le seuil se règle dans les
  options (− / +, par pas de 5 min, de 10 à 55) ; 45 par défaut, le bas de la fourchette du user.
  Remplace D11 pour le prêtre, le mage et le druide ; le paladin garde D11 (10 min) et D27.
- **D29 : un joueur à qui il manque plusieurs buffs garde sa place en tête** jusqu'à les avoir tous :
  le clic suivant sur la première ligne lui donne le buff d'après. Le user n'avait pas de
  préférence (2026-10-04) ; l'agent a gardé ce comportement, déjà codé : un joueur qui s'en va ne
  repart pas à moitié buffé. L'autre voie (fin de file après chaque buff, donc des tours) reste
  possible si le user la demande.
- **D23 : un buff de mana ne va jamais à une classe sans mana.** Bénédiction de sagesse,
  Intelligence des Arcanes et **Esprit divin** (ajouté par le user le même jour) sautent les
  guerriers et les voleurs : un paladin sans Rois donne Puissance au guerrier, un mage ne liste pas
  les guerriers ni les voleurs, et un prêtre ne leur propose que Robustesse et Protection contre
  l'Ombre. Rappel du user : seul le **paladin** ne pose qu'une bénédiction par joueur ; un prêtre, un
  mage ou un druide posent tous leurs buffs, l'un après l'autre (D7).
- **D30 : les membres du groupe ou du raid à buffer passent devant**, dans une partie à eux en haut
  du tableau, distinguée des autres (demande du user, 2026-10-05 : « il faut qu'au-dessus de la
  liste on distingue les membres du groupe/raid qui doivent être buff en priorité »). Remplace « ni
  ton groupe ne passe devant » de D8. Le FIFO tient dans chaque partie, et la touche « buff
  suivant » sert donc le groupe d'abord. *Conséquences dérivées, non décidées par le user* :
  - trois parties, chacune sous un titre : **Raid** (ou **Groupe**), **Autour de toi**, puis **Hors
    de portée** (les membres du groupe trop loin), tout en bas pour que la première ligne reste
    quelqu'un qu'on peut buffer (D25) ;
  - les titres n'apparaissent que si tu es groupé : seul, le tableau garde son allure d'avant ;
  - toi, groupé, tu es dans la partie du groupe ; seul, tu restes à ta place d'arrivée (D8).
- **D31 : l'addon traite le groupe et le raid autrement que les inconnus** : en instance (donjon,
  raid), la liste montre ton groupe ou ton raid, au lieu de se mettre en pause. Les inconnus restent
  une affaire d'extérieur (plaques interdites en instance). *Interprétation de l'agent* de la réponse
  du user (2026-10-05) à « en instance, pause ou groupe seul ? » : « l'addon doit se comporter
  différemment avec les membres de groupe/raid qu'avec les randoms ». Un nom ou un buff illisible
  écarte le joueur (règle de sûreté) et le pied du tableau compte les illisibles. **Mesuré le
  2026-10-05 12:12** (registre) : en donjon, hors combat, 1644 buffs de membres du groupe lus par
  leur jeton de groupe, aucun illisible, et le user a buffé tout le groupe. Le clic part par le jeton
  de groupe (D36), pas par `/targetexact`.
- **D32 : un rouage sur le tableau ouvre les options** (demande du user, 2026-10-05). Pas en combat :
  le panneau d'options du jeu ne s'ouvre pas pendant un combat.
- **D33 : une grille buffs × classes dans les options, « comme un tableur »** (demande du user,
  2026-10-05 : « pouvoir choisir quel buff on met sur quelle classe »). Une ligne par buff, une
  colonne par classe de la cible ; une case cochée = ce buff se pose sur cette classe.
  - **Paladin** : les six bénédictions (Rois, Sagesse, Puissance, Salut, Lumière, Sanctuaire ; choix
    du user le 2026-10-05). *Depuis le 2026-10-16, cinq : le Salut n'est plus une bénédiction sur
    Forever et quitte la grille pour ses propres lignes (`salut.md`, S-Q2). Depuis le build 70753
    (2026-11-02), quatre : Rois, Sagesse, Puissance, Sanctuaire ; la Lumière et le Salut ont quitté le
    jeu, et les lignes de Salut avec eux.* Salut, Lumière et
    Sanctuaire sont **décochées partout par défaut**
    (proposé par l'agent dans la question, retenu). Chaque cible reçoit la première bénédiction de
    la priorité (D22) qui est connue, cochée pour sa classe, et qu'elle peut recevoir (D23, D24,
    D27). « Une bénédiction par classe » s'obtient en ne cochant qu'elle dans la colonne. L'ordre se
    règle toujours avec Monter / Descendre, sur la ligne de la grille.
  - **Les cases de D23** (buff de mana × guerrier, voleur) sont **grisées, jamais cochables** :
    D23 dit « jamais ».
  - *Conséquence dérivée* : la case à cocher globale d'un buff (D14) disparaît au profit de la
    grille. Un buff décoché avant la grille l'est pour toutes les classes après la mise à jour (la
    base passe à `schemaVer` 2).

  **La forme de D33 (cases à cocher, priorité globale à flèches) est remplacée par D34 le jour
  même**, après la capture du user. Restent de D33 : une colonne par classe, les six bénédictions,
  Salut, Lumière et Sanctuaire absentes par défaut, D23 jamais.
- **D34 : chaque case de la grille est une ICÔNE qu'on change au clic ou à la molette**, de « vide »
  à chacun des buffs disponibles (demande du user, 2026-10-05, sur sa capture : « pour simplifier
  chaque case est une icône qu'on change au clic ou à la molette, on va de vide à tous les buffs
  dispo »). Choix du user sur maquette, le même jour : **plusieurs choix par classe**, une ligne par
  rang (1er choix, 2e, 3e) :
  - **paladin** : chaque classe reçoit le 1er choix de SA colonne ; s'il ne passe pas (pas appris,
    trop bas D24, déjà posé par un autre paladin D27), le 2e, puis le 3e. **Remplace la priorité
    globale de D22** (une liste réglée par flèches) : la priorité est maintenant par classe ;
  - **prêtre, mage, druide** : la colonne donne les buffs à poser sur cette classe, dans l'ordre
    (D7) ; une case vide = un buff de moins ;
  - une première colonne **« Toutes »** : on y choisit une icône, puis le bouton **Remplir** de la
    ligne la recopie sur toutes les classes ;
  - un bouton **↺ sous chaque classe** remet sa colonne par défaut (« un bouton pour remettre les
    choix pour la classe par défaut »), et **« Tout par défaut »** remet toutes les colonnes de ta
    classe.

  *Conséquences dérivées, non décidées par le user :*
  - trois rangs pour le paladin, comme sur la maquette ; pour les autres, autant de rangs que de
    buffs (prêtre 3, druide 2, mage 1) ;
  - clic gauche et molette vers le bas : buff suivant ; clic droit et molette vers le haut : buff
    précédent ;
  - une case ne propose que vide, puis les buffs qui ne sont ni interdits à la classe (D23) ni déjà
    pris à un autre rang de la même colonne ;
  - Remplir **laisse telle quelle** une case où le buff est interdit (Sagesse sur un guerrier) et,
    si le buff est déjà à un autre rang de la colonne, **échange** les deux cases ;
  - la colonne « Toutes » n'est qu'un modèle de la séance (non sauvegardé), qui part du défaut ;
  - un buff que le client ne sait pas nommer n'apparaît pas dans la grille (Sanctuaire, id 20911,
    relevé du 2026-10-05 09:55) ;
  - le réglage est rangé **par classe du lanceur** : la base est commune au compte, un paladin et un
    prêtre du même compte ont chacun leur grille ;
  - la base passe à `schemaVer` 3 : les réglages d'avant (cases décochées de la v0.1.0, priorité
    du paladin, grille D33) deviennent les colonnes équivalentes.
- **D35 : une ligne « Groupe / raid » à part, un CHOIX UNIQUE par classe, « au cas où »** (demande
  du user, 2026-10-05 : « on pourrait rajouter une table spéciale pour le groupe/raid avec un choix
  unique du coup ? au cas où »). Pour un membre de ton groupe ou de ton raid (toi compris quand tu
  es groupé), la case de sa classe donne LE buff à poser, sans repli. C'est l'usage d'un raid où les
  paladins se partagent les bénédictions. *Conséquences dérivées, non décidées par le user :*
  - la ligne est **vide par défaut**, et une case vide laisse la grille du dessus s'appliquer : « au
    cas où », elle ne change rien tant qu'on ne la remplit pas ;
  - même interaction que la grille (clic, molette), sa propre case « Toutes » et son Remplir ; ↺
    remet aussi cette case ; D23 tient (pas de Sagesse proposée aux guerriers) ;
  - un choix pas encore appris laisse la grille du dessus s'appliquer ;
  - ~~paladin : le choix unique déjà posé par un autre paladin depuis plus de 30 minutes vaut
    « servi » ; trop bas (D24) : le joueur sort de la liste~~ : remplacé par D37 le 2026-10-05 (repli
    sur la colonne).
- **D36 : en combat, le tableau reste affiché, figé, « comme PallyPower »** (user, 2026-10-05 : « en
  combat on doit juste voir le tableau pour rebuff, c'est tout » ; « on a juste les noms des joueurs
  à rebuff et on peut cliquer dessus pour cast, quitte à rafraîchir après le combat »). Remplace D12
  (tableau masqué par défaut) et D21 (lignes d'inconnus cliquables avec l'option) ; l'option
  « garder en combat » disparaît.
  - les lignes de ton groupe ou raid, et la tienne, restent cliquables : le sort part sur leur
    **jeton de groupe** (`/cast [@raid3,help,nodead] <sort>`), sans toucher à ta cible ;
  - les lignes d'inconnus deviennent inertes (`/stopmacro [combat]`) et s'éteignent : en combat, la
    macro par le nom te ferait perdre ta cible ;
  - une ligne se grise quand notre sort sur ce joueur a réussi ; rien ne bouge, rien ne sort,
    personne n'entre avant la fin du combat, où le tableau se recalcule ;
  - la touche « buff suivant » ne fait rien en combat (elle viserait toujours le même joueur).

  *Conséquences dérivées, non décidées par le user :*
  - hors combat aussi, un clic sur une ligne du groupe ne change plus ta cible (même macro) ;
  - **exception assumée, comme PallyPower** : le code sécurisé du jeu ne connaît ni `UnitName` ni
    `UnitGUID` (`RestrictedEnvironment.lua`, build 70205), donc rien ne vérifie au clic que `raid3`
    est toujours le joueur affiché. Si le groupe change pendant le combat, les numéros se décalent
    et un clic peut buffer un autre membre que le nom écrit. Les lignes du groupe le disent alors
    (« groupe changé ») jusqu'à la fin du combat. Hors combat, le tableau se recalcule à chaque
    changement du groupe ;
  - pendant le combat, rien n'est relu (ni auras ni portée) : la file garde l'ordre d'avant le pull.
  - **Relevé R6, rapporté par le user le 2026-10-05** : `/cast [@Prénom Nom] Blessing of Might`, tapé,
    « ne fonctionne pas avec le nom d'un gars devant moi ». On ne sait pas s'il était du groupe
    (`[@nom]` ne vise qu'un membre du groupe) : ce n'est pas un fait mesuré, seulement la raison de
    passer par le jeton.
  - **Relevé R7, 2026-10-05 12:07** (rapporté par le user, registre) : depuis Gnomi, un clic sur la
    ligne de Rédemption, du groupe, l'a buffée par `/cast [@party1,help,nodead] Arcane Intellect`
    **sans changer la cible de Gnomi**. Un jeton `partyN` dans une condition de macro marche sur
    Forever. **Pas encore mesuré** : `raidN`, et le même clic en combat.
- **D37 : le choix unique de la ligne « Groupe / raid » se replie sur la colonne de la classe quand
  il ne passe pas** (user, 2026-10-05, après Gnomi, mage niveau 2, groupée avec Rédemption : Rois
  est son choix unique, le jeu le refuse « Target is too low level », et elle n'avait plus rien).
  Le choix unique d'abord ; s'il est trop bas (D24, D38), pas appris, ou déjà posé par un autre
  paladin (D27), les choix de la colonne, dans l'ordre. Gnomi : Rois refusé → Sagesse refusée →
  Puissance. Pour un prêtre, un mage ou un druide, un choix unique présent sur le joueur vaut
  « servi » : la colonne ne sert que si le choix ne peut pas passer. Remplace « sans repli » de D35.
- **D38 : l'addon APPREND les refus « trop bas » et les garde** (user, 2026-10-05, « apprendre des
  refus »). Après « Target is too low level » sur un joueur de niveau N, il retient « ce rang de ce
  sort est refusé jusqu'au niveau N » dans ses réglages (`tooLow`, rang du sort → niveau ; aucune
  donnée de joueur) : le refus survit au `/reload`, et ce buff n'est plus proposé à personne de ce
  niveau ou moins, on passe directement au suivant. *Conséquences dérivées, non décidées par le
  user :*
  - la clé est le rang que le jeu lance (`C_Spell.GetSpellInfo(nom).spellID`, le plus haut connu) :
    un nouveau rang appris repart de zéro, puisque son niveau requis est plus haut ;
  - un buff réussi sur un niveau N que l'addon croyait refusé corrige le seuil (N − 1) ;
  - aucun niveau codé en dur : le vrai seuil s'apprend un refus à la fois. Un joueur qui monte d'un
    niveau sous le seuil coûte un clic de plus (Rois, sans doute refusé jusqu'au niveau 9 selon la
    règle de vanilla « niveau du sort − 10 », jamais mesurée sur Forever) ;
  - le refus « trop bas » d'un joueur précis pendant la séance (D24) reste, en plus.

  **Corrigé le 2026-10-11 (revue de code, `fix/sb-revue-code`)** : jusqu'à la v0.5.0, l'erreur
  s'imputait au dernier clic de moins de 2 s, même s'il n'avait rien lancé (la touche « buff
  suivant » en combat, une ligne d'inconnu sous `/stopmacro [combat]`) ou si son sort avait déjà
  réussi. Un « Target is too low level » venu d'un sort lancé à la main apprenait alors le niveau de
  la ligne cliquée : à 60, ce rang n'était plus proposé à personne, sans retour possible. Désormais
  un clic qui ne lance rien n'est pas noté, un sort réussi solde la note (`Cast:NoteClick`,
  `Cast:Done`), et les seuils appris repartent de zéro une fois (`schemaVer` 4). *Pas fait :* relier
  l'erreur au sort qui échoue (`UI_ERROR_MESSAGE` ne le porte pas ; `UNIT_SPELLCAST_FAILED` n'a pas
  été mesuré sur Forever pour ce refus).
- **D54 : trop bas pour un rang, la ligne repasse au rang inférieur du MÊME buff** (rangée ici, près
  de D38 qu'elle complète ; prise le 2026-11-12, après un commentaire CurseForge relayé par le user :
  « If other players are lower level (10-12 level vs my 30+) I simply don't buff them anymore as a
  paladin. Not Kings, not Wisdom, Might, etc. I can, and I do manually ». Le user, entre deux options :
  « (a) », contre la prédiction du rang par le niveau d'apprentissage, qui coderait une règle jamais
  mesurée). Lancé par son nom, un sort part au plus haut rang connu ; à 30+, Puissance rang 3 ou 4 et
  Sagesse rang 2 ou 3 sont trop forts pour un niveau 10-12, le jeu refuse, D38 apprenait le refus et,
  tout refusé, le joueur sortait (D24). Désormais, refusé « trop bas », un rang cède au rang
  inférieur connu du même buff ; quand plus aucun rang ne passe, on change de buff comme avant.
  Chaque rang garde son propre seuil appris (D38) : toujours aucun niveau codé en dur. Le plus haut
  rang se lance comme avant, par le nom seul (même clé `tooLow`, les seuils déjà appris gardent leur
  sens) ; un rang inférieur se lance par « Nom(Rang N) », sous-texte du client
  (`C_Spell.GetSpellSubtext`). Les ids des rangs : tables du client Forever (`SpellName`,
  `Spell.NameSubtext_lang`, `SpellLevels` sur wago.tools, build 1.60.1.70888, lues le 2026-11-12),
  dans `SerialBuffer_Rangs.lua`. *Conséquences dérivées, non décidées par le user :*
  - les buffs des autres classes qui ont des rangs (Intelligence des Arcanes, Robustesse, Esprit
    divin, Protection contre l'Ombre, Marque du fauve, Épines, Détection de l'invisibilité) suivent la
    même règle : un mage de niveau 30 butait de la même façon sur un niveau 10 ;
  - D24 (ce joueur, cette séance) est désormais tenu par RANG : le refus du rang 3 laisse le rang 2
    permis au même joueur ;
  - un sous-texte vide (donnée du sort pas encore chargée) saute ce rang, qui revient au prochain
    `SPELLS_CHANGED` ;
  - le coût : un clic refusé par rang et par niveau, une fois pour tout le compte (D38).

  *À mesurer avant de publier :* que le jeu accepte `Nom(Rank 2)` dans un `/cast` de macro sécurisée
  (la forme `nom(sous-texte)` est documentée pour `C_Spell`, jamais éprouvée dans un `/cast` sur
  Forever) ; le sous-texte sur un client français (« Rang 2 ») ; si Rois se refuse sous le niveau 10
  (rang unique, appris au niveau 20). Le cas « Not Kings » du joueur n'est pas expliqué par D54 : sans
  le talent, Rois n'est pas proposé ; avec, un `tooLow[20217]` à 10 ou plus serait un autre problème.
- **D39 : une ligne affiche le temps qui reste au buff qu'elle refait, décompté en combat** (user,
  2026-10-05, après un donjon : « c'est quand les buffs dépop en combat », puis « rajouter les
  lignes des membres où il ne reste que 10 min, avec le temps restant »). Un buff qui expire bientôt
  (moins de 10 min pour une bénédiction, D11 ; sous le seuil des options sinon, D28) a déjà sa ligne :
  elle porte désormais le temps restant (« 8 min », « 40 s »). En combat, le tableau étant figé
  (D36), ce temps est décompté à partir de l'heure de fin relevée avant le pull, sans rien relire ;
  à zéro, la ligne affiche « expiré ». *Conséquences dérivées, non décidées par le user :*
  - **un membre du groupe en combat reste dans la liste** (D16 ne vaut plus que pour les inconnus) :
    sinon le tank, souvent en combat quand tu ne l'es pas, n'aurait jamais sa ligne au moment du
    pull. Dehors, buffer un membre du groupe en plein combat te met en combat aussi ;
  - un buff ABSENT n'a pas de temps à afficher ; une ligne grisée « buffé » en combat (D36) ne se
    décompte plus ;
  - un buff qui tombe en combat alors qu'il avait plus que le seuil au pull (dissipé, mort) n'a pas
    de ligne : le tableau ne peut pas en créer en combat.
- **D40 : une case « Groupe seul » coupe les joueurs autour de toi** (user, 2026-10-07, capture du
  tableau à l'appui : « un toggle pour désactiver le buffing des joueurs aux alentours (et garder que
  groupe/raid) »). Cochée, la liste ne montre que toi et ton groupe ou ton raid, dehors comme en
  instance (D31) : aucune plaque n'est lue. Réglage gardé (`groupOnly`, décochée par défaut : l'addon
  reste une tournée d'extérieur, D3). *Conséquences dérivées, non décidées par le user :*
  - la case est dans l'en-tête du tableau, juste après le titre (là où le user a tracé son trait),
    et aussi dans les options ; `/sbuff autour off` la coche, `/sbuff autour on` la décoche, et
    `/sbuff autour` seul dit l'état sans y toucher (il basculait jusqu'à la v0.4.1, règle
    `chat-output` du 2026-10-11) ;
  - seul et case cochée, tu ne vois que toi ; liste vide, le pied dit « Personne à buffer dans ton
    groupe. » ; le message des plaques coupées (« noplates ») ne s'affiche plus, il n'a plus d'objet ;
  - en combat, la case change le réglage mais le tableau reste figé (D36) : il le prend à la sortie.
- **D41 : la touche « buff suivant » se voit dans l'en-tête, et un clic sur elle ouvre la page
  Raccourcis du jeu** (user, 2026-10-07 : « un truc pour voir le raccourci actuel, le définir (le
  raccourci existe déjà et utilise l'UI Blizzard) » ; entre une capture de touche dans l'addon et la
  page de Blizzard, le user a choisi **la page de Blizzard**). La touche s'affiche à gauche du
  compteur (« [F] », ou « touche ? » en gris si aucune), relue dès qu'elle change. Le clic ouvre
  Options > Raccourcis déroulé jusqu'à la section « Serial Buffer » ; c'est Blizzard qui assigne,
  signale et remplace. `/sbuff touche` fait de même. Pas en combat. **Mesuré le 2026-10-09 17:23**
  (registre, build 70291) : `Settings.OpenToCategory(Settings.KEYBINDINGS_CATEGORY_ID, "Serial
  Buffer")` appelé par l'addon ouvre la page des raccourcis déjà déroulée jusqu'à la section
  (source 70205 : `SettingsPanelMixin:OpenToCategory` → `ScrollToElementByName`), et une touche
  changée là s'affiche aussitôt dans l'en-tête (`UPDATE_BINDINGS`). D40 et D41 vus en entier le même
  jour (critères 31 à 33).
- **D42 : l'icône du buff remplace son nom sur la ligne** (user, 2026-10-09 : « un icône du buff à la
  place du nom du buff, pour simplifier la localisation »). La ligne se lit : nom du joueur à gauche,
  la note (PvP, temps restant D39), puis l'icône du buff à lancer, TOUJOURS au bord droit : les
  icônes forment une colonne (le user, sur capture : « peut-être inversé ? », l'icône devant le
  temps se décalait sur les seules lignes qui en avaient un).
  Le nom du sort n'est plus affiché nulle part sur la ligne : plus de texte long à tronquer ni à
  traduire. Même jour, sur capture : une ligne **hors de portée** n'écrit plus « hors de portée » ;
  nom gris, icône désaturée, ligne estompée, « comme le fait le jeu de base » (le user) ; sa section
  « Hors de portée » reste. (D40 et D41 sont sur `feat/groupe-seul-touche`.)
- **D43 : un buff sans restriction ne se règle pas ; il va à qui ne l'a pas** (user, 2026-10-11,
  pendant une séance de test : « un personnage qui peut buffer sans restriction, ex. les mages avec le
  buff int ou les druides avec la papatte : ne pas les laisser pouvoir set leur buff, et faire comme
  les paladins, c'est-à-dire fill ce qui manque en buff/joueur »). Questions posées le même jour, le
  user a choisi :
  - **le mage, le prêtre et le druide perdent TOUTE leur grille**, pas seulement la ligne « Groupe /
    raid » : plus de colonnes (D34), plus de choix unique (D35, D37), personne ne règle leur ligne
    (C1). Chacun de leurs buffs est proposé à tout joueur qui ne l'a pas, Épines et Protection contre
    l'Ombre comprises. D23 tient toujours (un buff de mana ne va ni aux guerriers ni aux voleurs) : ce
    n'est pas un réglage mais une règle de l'addon (*conséquence dérivée, à confirmer*) ;
  - **à plusieurs lanceurs de la même classe, chacun propose tout ce qui manque** : dès qu'un joueur a
    le buff (de n'importe qui), il sort de la liste des autres. Aucun partage des joueurs par le
    réseau.
  Le paladin, dont les bénédictions s'excluent, garde sa grille, sa ligne et sa répartition (C4).
  Une colonne ou un choix unique réglés avant restent dans la base, sans effet. À la page d'options,
  une phrase remplace la grille ; « qui pose quoi » reste visible, sans option « qui peut régler ta
  ligne » (un mage annonce « personne »). Code : `Buffs:Free`, `Comm.MyWho`.
- **D44 : Épines ne va qu'aux tanks, sauf « Épines à tous »** (user, 2026-10-11, après un joueur sur
  Reddit : « I play a druid. It constantly wants to renew my 10 minute thorns »). Questions posées,
  le user a choisi : **aux tanks seulement** par défaut ; un tank, c'est **le rôle (automatique) ET un
  joueur désigné à la main**. Puis le même joueur : « it's nice buffing thorns to random low level
  players, since it's a big help » ; le user : une ligne sous l'en-tête, pour certaines classes, avec
  « buff random people with Thorns ». D'où :
  - un tank = un membre du groupe à qui **le jeu** donne le rôle Tank (`UnitGroupRolesAssigned`), ou
    la marque main tank du raid (`GetPartyAssignment("MAINTANK")`). Le user, le même jour : « pas
    besoin de désigner le tank, le jeu a déjà une feature pour désigner qui est tank, heal et dps ».
    Une première version désignait aussi à la main (clic droit sur la ligne, `/sbuff tank`) : retirée
    avant d'être vue en jeu, le clic droit d'une ligne lance de nouveau le buff ;
  - la **ligne du druide**, sous le titre du tableau : la case « Épines à tous » (`db.tankAll`,
    décochée) rouvre Épines à tout le monde, groupe et joueurs autour ;
  - la Marque du fauve, elle, va toujours à tous.
  *À mesurer :* le rôle et la marque main tank n'ont jamais été lus sur Forever (lecture protégée,
  illisible = pas tank). *Conséquence dérivée :* un joueur hors de ton groupe n'a pas de rôle, il
  n'a donc Épines que si la case est cochée.
- **D45 : un buff court a son propre seuil, 2 min par défaut** (même fil : « Let me pick say, 45
  minutes for the hour buffs, 6 minutes for the 10 minute buffs » ; le user : « avec les 2 min
  restantes »). Un buff dont l'aura dure 15 min ou moins (Épines, Protection contre l'Ombre : 10 min)
  est reproposé sous `db.refreshShort` minutes (1 à 9, 2 par défaut) ; les autres gardent D28
  (45 min). La durée se lit sur l'aura posée ; illisible, le seuil long s'applique comme avant. Le
  réglage est sur la ligne du druide (clic, clic droit, molette) et dans les options du druide et
  du prêtre. *Dérivé :* deux paliers (court, long) plutôt qu'un seuil par buff ; 15 min comme limite.
- **D46 : le démoniste pose Respiration interminable et Détection de l'invisibilité** (user,
  2026-10-11, après un commentaire CurseForge : « Will it work on locks? I'd like to buff everyone
  with under water breathing and detect lesser invisibility » ; le user : « comme pour l'épine du
  druide en fait, car ça dure 10 min »). Les deux durent 10 min : D45 leur donne le seuil court, et
  le réglage est dans les options du démoniste. Comme le mage, le prêtre et le druide, il n'a pas de
  grille (D43), et aucun des deux n'est un buff de mana ; à qui ils vont, c'est D47. Ids `5697` et
  `132` (rang 1), lus sur Wowhead Forever le 2026-10-11.
  - **Les rangs aux noms différents** : Détection de l'invisibilité a trois rangs (`132`, `2970`,
    `11743`). Wowhead Forever les nomme tous « Detect Invisibility » en anglais, mais en français le
    rang 3 s'écrit avec une apostrophe typographique (« l’invisibilité ») et les deux autres avec une
    droite. Pour le jeu, ce seraient deux noms : lancer le nom du rang 1 lancerait le rang 2, et
    l'aura du rang 3 passerait inaperçue. D'où `Buffs.RANK_IDS` : on lance le nom du plus haut rang
    connu, et la file tient pour servi un joueur qui porte l'aura de n'importe quel rang. Sans
    écart de nom, rien ne change.
  - **Pas de fausse alerte pour un personnage trop bas** : un démoniste qui n'a encore aucun des
    deux sorts ne reconnaît rien. Le message « aucun de tes buffs n'est reconnu, préviens l'auteur »
    serait parti à chaque connexion ; il ne part plus que si aucun id de la classe n'a de nom sur le
    client (des ids faux). Vaut aussi pour un mage avant Intelligence des Arcanes.

  *À mesurer :* les noms et les ids sur le client français (`C_Spell.GetSpellName` de 132, 2970,
  11743, 5697) et le rang lancé par un démoniste qui connaît les trois. Le chaman est venu ensuite
  (D48), quand le user a fait le tour des classes.
- **D47 : chaque buff court a sa case « à tous », décochée par défaut** (user, 2026-10-11, après
  D46 : « comme pour Épines, sur les buffs à durée mineure, il faut que les gens puissent cocher pour
  opt-in, opt-out »). Questions posées le même jour, le user a choisi :
  - **décochée, un buff court ne va qu'à toi et à ton groupe ou raid** (Épines, elle, reste aux tanks
    de D44) ; cochée, à tous ceux qui ne l'ont pas, joueurs autour compris ;
  - **décochée par défaut** (opt-in), comme « Épines à tous » ;
  - **tous les buffs courts** (`Buffs.SHORT_BUFFS`) : Épines, Protection contre l'Ombre du prêtre,
    Respiration interminable et Détection de l'invisibilité du démoniste. *Conséquence acceptée :* un
    prêtre ne pose plus Protection contre l'Ombre aux inconnus tant qu'il ne coche pas sa case.

  **Une seule ligne sous le titre, des icônes** (user, sur une capture de « Thorns for everyone » :
  « pour le design, c'est pas mieux de mettre une icône au lieu de XX for everyone ? ») : « À tous : »
  une fois, puis pour chaque buff court sa case et son icône, grisée tant que la case est décochée ;
  le nom du sort et la règle sont dans l'infobulle ; le seuil de D45 à droite. Deux noms de sort
  côte à côte ne tenaient pas dans 300 px. Épines garde `db.tankAll`, les autres `db.shortAll[id]`.
  « Toi » compte dans ton groupe même seul, comme pour « Groupe seul » (D40) ; *dérivé.* Les options
  des classes à buff court le disent en une phrase. Code : `Tank:LineIds`, `Tank:IsAll` / `SetAll`,
  `Queue` (`skipLimited`).
- **D48 : le chaman pose Marche sur l'eau et Respiration aquatique** (user, 2026-10-11, en faisant
  le tour des classes : « tu peux rajouter Water Walking et Water Breathing pour le chaman en buff
  mineur ? »). Ids `546` et `131`, un seul rang chacun, 10 min (Wowhead Forever, même jour). Buffs
  courts : pas de grille (D43), seuil court (D45), case « à tous » décochée par défaut (D47).
  - **Chacun coûte un composant** : Huile de poisson (`17058`) pour Marche sur l'eau, Écailles de
    poisson brillantes (`17057`) pour Respiration aquatique. Sans lui, le sort échoue à chaque clic,
    et comme l'erreur « composant manquant » ne fait pas avancer la file, la ligne du haut resterait
    sur ce joueur. D'où `Buffs.REAGENTS` et `Buffs:Unstocked` (`C_Item.GetItemCount`, sacs seuls) :
    un buff dont tu n'as plus le composant n'est proposé à personne ; son icône de la ligne « À
    tous » passe au rouge, et l'infobulle dit pourquoi. Un compte illisible ne cache rien. *Dérivé.*

  *À mesurer :* les deux ids et les composants sur le client ; le compte qui retombe à 0 après le
  dernier composant lancé.
- **D49 : pas de Puissance par défaut au prêtre, au mage ni au démoniste** (user, 2026-10-11, sur
  une capture de la grille où Puissance occupait leur 3e choix : « il faut retirer la PA par défaut
  de mage / démoniste et prêtre »). Leur colonne par défaut devient Rois, Sagesse, vide : un paladin
  dont les autres ont déjà posé Rois et Sagesse ne leur propose plus rien. C'est un **défaut**, pas
  un interdit comme D23 : la case vide propose toujours Puissance, et la colonne « Toutes » la garde.
  - **Le bouton » ne leur recopie pas Puissance** (user, même soir, vu GO au banc puis demandé :
    « » saute ») : il recopie la case « Toutes », qui garde Puissance, et la remettait chez eux.
    Remplir saute ces trois classes pour Puissance, sur une ligne de choix comme sur la ligne
    « Groupe / raid » (*cette dernière, dérivée* : la même règle pour les deux »). Une classe sautée
    garde sa case telle qu'elle était, Puissance réglée à la main comprise.
  *Dérivé :* une colonne jamais réglée suit le nouveau défaut (seuls les écarts sont sauvés) ; une
  colonne réglée à la main reste telle quelle ; la migration des réglages d'avant la grille fait
  suivre le défaut du jour à une Puissance jamais touchée. Code : `Buffs.DEFAULT_OFF_FOR`,
  `Buffs:OffFor` (lu par `DefaultOrder`, `Fill`, `FillGroup` et la migration).
- **D50 : marqué PvP toi-même, les joueurs marqués ne sont plus cachés** (user, 2026-10-11 : « j'adore
  le pvp donc en champ de bataille (on y va pour la castagne) l'addon devrait fonctionner
  normalement »). En champ de bataille tout le monde est marqué, toi compris : D5 cachait tout ton
  raid, et le tableau ne montrait que toi sans `/sbuff pvp on`. D5 sert à ne pas te faire marquer en
  buffant ; déjà marqué, ça ne change rien. Question posée le même jour, le user a choisi **« quand tu
  es marqué toi-même »** (plutôt que « en champ de bataille seulement » ou « toujours pour ton
  groupe ») : ça couvre le champ de bataille et les zones contestées d'un royaume PvP. Non marqué, D5
  tient comme avant. Ton marquage se lit sur ton propre instantané (`UnitIsPVP("player")`), illisible =
  non marqué ; `/sbuff pvp off` le dit. Code : `Queue` (`selfFlagged`, `admissible`).
  - **À mesurer en champ de bataille, avant de décider du reste** (user, même jour : « on attend la
    mesure » ; il monte Rédemption au niveau 30 à partir du 2026-10-12 pour le seul champ de bataille
    de la bêta). D'après la doc du jeu, pendant un match PvP « actif et pas terminé » la lecture des
    auras peut ne rien rendre, même hors combat (voir « Auras sous restriction »). Les sondes, à la
    PORTE (la préparation, où tout le monde se buffe) puis PENDANT le match, hors combat :
    `C_RestrictedActions.GetAddOnRestrictionState(3)` (restriction « match PvP »),
    `C_Secrets.ShouldAurasBeSecret()`, `C_Secrets.ShouldSpellAuraBeSecret(19740)`, et la lecture de
    ta Bénédiction de puissance sur toi (`GetAuraDataBySpellName`). Fiche de l'appli du banc :
    `mesure--auras-secretes`. Le mode « à l'aveugle » qui était la piste notée est construit sans
    attendre la mesure, sur le rapport d'un joueur : D52.
- **D51 : un curseur des options limite les lignes du tableau** (un joueur, CurseForge, 2026-10-14 :
  « Can we have a setting to limit the window height to say 3 names? i like to tuck it away but when
  i run into city it expands too much » ; le user lui a répondu le jour même « will add a slider in
  the option to limit the number of row », puis l'a confirmé : « une option dans le menu d'options
  avec un slider pour définir la limite »). De 1 à 16, par pas de 1, **16 par défaut** : le plafond
  d'avant, rien ne change pour qui ne le touche pas. Au-delà de la limite, les lignes se cachent et
  le pied les compte (« +N autres », comme au-delà de 16 jusque-là) ; le titre d'une partie (D30)
  garde le compte entier de la partie.
  *Dérivé :* le curseur est celui du jeu à flèches (`MinimalSliderWithSteppersTemplate`), le même
  que les options de LeyLines, vu en jeu sur Forever ; il se range à côté de « Groupe seul », sur la
  3e colonne, la page du paladin débordant déjà presque. Il n'écrit que la base : le tableau suit au
  rendu suivant, qui attend la fin d'un combat (D36). Les 16 boutons sécurisés existent toujours ; la
  touche « buff suivant » vise toujours la première ligne à portée, qui reste affichée. Code :
  `UI.Limit`, `UI.Footer`, `UI:Layout`, `Options:RowsSlider`, `db.maxRows`.
- **D52 : quand le jeu cache les auras, la liste suit tes propres sorts (« mode à l'aveugle »)** (un
  joueur, CurseForge, 2026-10-14 : en champ de bataille, « it doesn't register the buff on yourself
  or allys, so never removes it from the list/keeps buffing same buff » ; le user a choisi le même
  jour le mode à l'aveugle plutôt qu'attendre sa mesure, en acceptant qu'il assouplisse D4, puis :
  « quand bg les joueurs alliés meurent très souvent »). Une lecture qui ne rend rien sous l'un de
  trois signes est **cachée** (voir « Auras sous restriction ») ; la file se fie alors à tes sorts
  **réussis** (ceux de nos clics, `Queue.cast`, déjà tenu pour D27) :
  - posé par toi sur ce joueur, et pas mort depuis : il lui reste « heure du sort + durée −
    maintenant », que la ligne décompte (D39) ; sous le seuil (D11, D28, D45), il est reproposé ;
  - jamais posé par toi, ou expiré : il manque, il est proposé ;
  - **un mort perd ce que tu lui avais posé** : à chaque tic (0,5 s), combat compris, tableau caché
    compris, toi et ton groupe ou raid passent par `UnitIsDeadOrGhost` (aucune étiquette « secret »
    dans la doc du client) ; revenu à la vie, il est reproposé. Le tableau restant figé en combat
    (D36), il réapparaît à la sortie du combat. Il rentre **en fin de file** : D8 tient (user, même
    soir : « peu importe en fin ou au début du moment que ça les remet c'est bien ») ;
  - la **durée** est celle qu'une aura du même nom a montrée en clair (n'importe où avant, sur
    n'importe qui), retenue par nom de sort (`db.auraDur`) ; jamais lue : **1 h, 10 min pour un buff
    court** (`Buffs.SHORT_BUFFS`), au-dessus du seuil du paladin, sinon une bénédiction reviendrait
    sitôt posée ;
  - une aura cachée ne compte plus parmi les illisibles ; le pied dit « Buffs cachés par le jeu : la
    liste suit tes propres sorts. ».
  - **`/sbuff aveugle on`** force ce mode pour la séance (jamais sauvegardé ; tapée seule, la commande
    dit l'état) : il se teste en ville, et un joueur dont le jeu cache les auras sans aucun signe peut
    s'en servir.
  *Limites connues, à dire aux joueurs :* les buffs posés par les autres ne se voient pas (un buff
  déjà posé par un autre peut t'être proposé) ; une dissipation ennemie non plus (le buff reste
  « posé » jusqu'à sa fin) ; un `/reload` oublie tes sorts (tout le monde est reproposé une fois) ;
  la coordination en champ de bataille n'est pas mesurée (un groupe d'instance peut refuser les
  messages `RAID`). *Le signe « champ de bataille ou arène » est un filet* : il tient tant qu'on ne
  sait pas lequel des deux autres le jeu y lève ; les relevés SB1 / SB3 demandés au joueur, ou la
  mesure du user (`mesure--auras-secretes`), diront s'il faut le garder. *Pas mesuré :* rien de D52
  en champ de bataille. Code : `Units:AurasHidden`, `Units.probe.aura` ("hidden"), `Units:Deaths`,
  `Queue` (`readAura`, `blind`, `Forget`), `Run` (tic), `UI.Footer`, `/sbuff aveugle`.
- **D53 : un bouton « réduire » replie le tableau à sa barre de titre** (un joueur, CurseForge,
  2026-11-03 : « can we have a toggle to turn off the window in big cities? Either a toggle or a way
  to minimize it into the header bar » ; le user a choisi le bouton le même jour, plutôt qu'une
  cachette automatique en capitale, la ville étant là où l'addon sert le plus). Un bouton **− / +** à
  gauche du titre : un clic replie le tableau (plus de lignes, ni de titres de partie, ni de ligne
  « À tous : » ; la barre de titre reste, compteur compris), un second le déplie. Du pied, le tableau
  réduit **garde les messages d'état** (en instance, plaques amies coupées, pas de buff, buffs cachés
  par le jeu : ils disent pourquoi le compteur est ce qu'il est ; choix du user, 2026-11-03) et cache
  le reste (« +N autres », illisibles, « Tournée finie ! »). L'état
  est gardé (`db.collapsed`, déplié par défaut). **Réduit, la file se calcule toujours** (choix du
  user) : le compteur reste juste et la touche « buff suivant » buffe le premier de la liste, en
  combat compris (spec `touche-en-combat.md`). Rien ne change pour `/sbuff`, qui cache le tableau
  entier et vide la touche.
  *Dérivé :* hors combat seulement, comme `/sbuff` (replier cache des boutons sécurisés et retaille
  un panneau protégé) : en combat, un clic dit « Pas pendant un combat. ». Les textures sont celles
  du journal de quêtes vanilla (`Interface\Buttons\UI-MinusButton-Up` / `UI-PlusButton-Up` et
  `-Hilight`, citées par `Blizzard_UIPanels_Game/Vanilla/QuestLogFrame.lua` de Forever 70707 ; pas
  de `-Down`, que Blizzard n'y pose pas) ; − = déplié, + = réduit. Le
  bouton prend 14 px à la touche de l'en-tête, qui se raccourcit plus tôt (D41). Code :
  `UI:SetCollapsed`, `UI.Shape`, `Tank:ShowLine`, `Header:Room`, `db.collapsed`.
- **D55 : hors d'un client français, une phrase sans traduction s'affiche en ANGLAIS** (un joueur,
  CurseForge, 2026-11-13, client coréen : « Would it be possible to add Korean language support? […]
  could you at least add an option to manually select the language […] Being able to manually
  select English would already be very helpful » ; *proposée par Claude le même jour* ; le coréen :
  D56, le choix manuel : non retenu, Q14). La clé de la locale est le texte
  français, et l'overlay anglais ne se posait que sous enUS / enGB : un client koKR, zhCN, zhTW,
  ruRU, ptBR ou itIT ne chargeait aucun overlay et lisait la clé, donc du français. Désormais
  l'overlay anglais ne se retire que sous frFR. Sous enUS / enGB il se pose dans `NS.L` comme avant ;
  sur tout autre client il devient le REPLI (`NS.LocaleEN`, lu par la métatable de `NS.L`).
  *Conséquences dérivées :*
  - sous deDE / esES / esMX, une phrase que leur overlay ne traduit pas rend l'anglais, plus le
    français (la porte de locale les exige toutes ; c'est le filet d'une clé oubliée) ;
  - le repli reste hors de `NS.L` : `check_locale` lit `NS.L` par `pairs` et continue de voir
    exactement les clés de chaque overlay (une clé allemande manquante reste signalée) ;
  - la porte ne simule que enUS / deDE / esES : rien d'elle ne garde frFR, c'est le test qui le fait ;
  - les sorts, rangs et erreurs du jeu viennent déjà du client, dans sa langue : seul le chrome de
    l'addon change. Les verbes de `/sbuff` acceptent déjà l'anglais (`help`, `around`, `key`,
    `blind`, `group`).
  Code : `SerialBuffer_Locale.lua` (métatable), `SerialBuffer_Locale_enUS.lua` (garde frFR,
  `NS.LocaleEN`).
- **D56 : un overlay coréen, publié en bêta, corrigé par les joueurs coréens par pull request**
  (user, 2026-11-13, après le commentaire de D55 : « fait un module d'addon coréen que l'on mettra en
  bêta, on le fera valider et on fournira le repo pour qu'ils puissent faire des merge requests pour
  changer les trad au cas où »). `SerialBuffer_Locale_koKR.lua` traduit toutes les clés ; sous koKR
  il se pose dans `NS.L`, et une clé qu'il n'a pas rend l'anglais (D55). La première version sort
  dans une release **bêta** ; le joueur qui l'a demandée la valide ; le dépôt (public) reçoit les
  corrections. Le choix manuel de la langue n'est pas retenu (Q14). *Conséquences dérivées, non
  décidées par le user :*
  - la traduction est un premier jet SANS locuteur coréen : les termes que le client affiche déjà
    (rôle Tank `방어 전담`, `파티`, `공격대`, `파티장`, `부공격대장`, `설정`, `단축키 설정`, `사정 거리`,
    `재료`, `전체`, `예` / `아니요`, `닫기`, classes, `축복`) sont copiés de GlobalStrings / ChrClasses /
    SpellName koKR du build 1.60.1.70938 (wago.tools, 2026-11-13) ; le reste est notre formulation,
    signalée en tête du fichier. « 버프 » est le mot des joueurs (le client dit `강화 지속효과`) ;
  - l'en-tête du fichier est en ANGLAIS (les contributeurs ne lisent pas le français) et chaque ligne
    porte l'anglais en commentaire, puisque la clé est le français ; le README a une section
    « Translations » qui dit comment proposer une correction ;
  - la porte de locale vérifie koKR comme les autres (`check_locale.lua` ajoute toute langue qu'un
    fichier `_Locale_<xxXX>` porte dans son nom) : clé manquante, `%s` / `%d`, parité avec enUS.
    **Coût permanent** : toute phrase d'interface ajoutée ou retouchée dans Serial Buffer demande
    désormais sa ligne coréenne, sinon la porte bloque (premier jet de notre main, signalé à la
    relecture des joueurs) ;
  - le dépôt n'a aucune CI : **avant de fusionner une pull request de traduction, le mainteneur
    passe `check_locale.ps1 SerialBuffer` sur sa copie** (une clé française retouchée par erreur, un
    `%d` perdu, c'est ce qu'elle attrape) ;
  - les codes courts de la souris de l'en-tête (`MH` / `MB` / `S%d`) deviennent `휠위` / `휠아래` /
    `M%d` : plus larges que l'anglais, l'en-tête les raccourcit plus tôt (D41) ; à voir sur une
    capture du joueur ;
  - la liste de `/sbuff help` garde ses verbes français (`autour`, `touche`, `aveugle`, `groupe`) sur
    tous les clients, comme avant ; les verbes anglais marchent aussi. Non changé ici.
  Code : `SerialBuffer_Locale_koKR.lua`, `.toc`, `scripts/check_locale.lua` (outillage).

## Questions ouvertes (au user)

Q1 à Q10 sont tranchées (D8 à D19) et D20, D21 ajoutées, toutes le 2026-10-04.

- **Q11 : un joueur trop bas pour ton buff** (H6, R5 : Sagesse refusée sur un niveau 2). Avec la
  règle « le sort échoue → fin de file », il tournerait sans fin. Deux pistes :
  - **(a)** après un refus pour niveau, il sort de la liste pour ce buff, jusqu'à ce qu'il monte
    de niveau ;
  - **(b)** l'addon lance un rang plus bas que tu connais, s'il en existe un ; sinon, (a).

  La réponse dépend aussi de H6 : si le jeu abaisse déjà le rang tout seul, (b) n'a pas d'objet.
- ~~Q12 : une bénédiction de la table que tu ne connais pas~~ : réglée par D22, la suivante de la
  priorité prend sa place.
- ~~Q11 : un joueur trop bas pour ton buff~~ : réglée par D24.
- ~~Q13 : un joueur à qui il manque deux buffs~~ : réglée par D29.
- ~~Q14 : le coréen, et un choix manuel de la langue~~ : réglée par D56 (le coréen, en bêta ; pas de
  choix manuel). Les deux pistes telles qu'elles étaient posées (le joueur de D55, 2026-11-13) :
  - **(a)** un overlay koKR (≈ 130 phrases) : il faut un relecteur qui lit le coréen (le joueur
    s'est-il proposé ?), sinon le texte est une traduction machine que personne ici ne peut juger ;
    la porte de locale ne connaît que enUS / deDE / esES, une clé oubliée y rendrait l'anglais ;
  - **(b)** un choix de langue dans les options : les overlays se posent au chargement des fichiers,
    AVANT les SavedVariables ; il faudrait les garder tous en tables et choisir à `ADDON_LOADED`, et
    tout texte lu au chargement (raccourcis, cadres construits tôt) ne suivrait qu'après `/reload`.

## Critères d'acceptation

### La sonde, avant toute ligne de l'addon

- **S1** [humain] (H1) En ville, plaques amies activées, un clic sur le bouton de la sonde lance le
  buff sur le joueur de la première plaque amie listée, et **c'est ce joueur-là** qui le reçoit.
  Témoin connu-bon : le même sort lancé par `/cast [@target]` sur ce joueur ciblé. Observateur : le
  user, en jeu.
- **S2** [humain] (H2 à H5) La sonde affiche, pour chaque plaque amie : le nom, la portée
  (oui / non / rien), le buff présent ou non (ou l'erreur que rend la lecture d'aura sur ce jeton),
  et le type d'événement reçu (normal ou interdit).
  Témoin connu-bon : un joueur ciblé à côté de toi, observé avec puis sans le buff.
- **S3** [humain] (H6, H7) Un buff lancé sur un joueur de bas niveau, puis sur un joueur en combat :
  on note ce que fait le jeu.

### L'addon

1. [humain] Dehors, hors combat, plaques amies activées : le tableau sur le côté montre les joueurs
   amis à portée à qui il manque un buff coché, **et eux seuls**, dans leur ordre d'arrivée. Témoin
   connu-bon : les joueurs autour, comptés à l'œil, avec leurs buffs lus dans l'infobulle.
2. [humain] Un clic sur une ligne : le joueur nommé reçoit le buff, puis sa ligne sort aussitôt de
   la liste.
3. [humain] La touche « buff suivant », assignée dans le menu des raccourcis, buffe le premier de la
   liste qui est à portée.
4. [humain] (D36) À l'entrée en combat, le tableau reste affiché, figé ; les lignes d'inconnus
   s'éteignent, et un clic dessus ne lance rien. À la sortie, il se recalcule. Une séance qui mêle
   tournée et combats ne laisse ni `ADDON_ACTION_BLOCKED` ni erreur Lua (BugGrabber, `taint.log`).
5. [humain] Un joueur marqué PvP est absent par défaut. Avec l'option, il apparaît, marqué.
6. [humain] Plaques amies coupées : à la première ouverture, l'addon propose de les activer. Sur
   « oui », les plaques amies passent en noms seuls. Sur « non », la question ne revient pas, et la
   liste dit pourquoi elle est vide.
7. ~~[humain] En donjon, un message remplace la liste, sans erreur.~~ Remplacé par le critère 21
   (D31, 2026-10-05) : en donjon, la liste montre le groupe.
8. [humain] À un joueur il manque deux buffs cochés : il n'a qu'une ligne, qui propose l'un puis
   l'autre, et il sort de la liste quand il a les deux.
9. [test] La liste se construit à partir d'unités simulées (ami, ennemi, PNJ, mort, PvP, en combat,
   déjà buffé, buff à moins de 10 minutes, hors portée, membre du groupe hors portée, toi-même) et
   contient exactement les bonnes, en ordre FIFO. Un joueur qui sort puis revient, ou dont le sort
   a échoué, repasse en fin de file.
   → `tests/test_serialbuffer_list.lua`, qui arrive en même temps que l'addon et jamais avant
   (`CLAUDE.md`).
10. [test] Une unité dont le nom ou le GUID est secret est ignorée, sans erreur et sans servir de clé
    de table.
11. [test] Une ligne suit son joueur : quand un jeton de plaque change de joueur, aucune ligne ne vise
    quelqu'un d'autre que le joueur qu'elle nomme.
12. [porte] Lua 5.1, tailles, locales complètes : `.\deploy.ps1 -Check`.
13. [agent] `api-gotcha-reviewer` : aucun appel à `CastSpellByName`, aucun attribut sécurisé changé
    en combat, toutes les lectures d'aura gardées.
14. [humain] Un membre du groupe loin de toi, mais sur la même carte, reste dans le tableau, marqué
    « hors de portée ». La touche « buff suivant » le saute. Témoin connu-bon : le même joueur,
    buffé normalement une fois revenu à portée.
15. [humain] (D36) En combat, groupé : un clic sur la ligne d'un membre du groupe le buffe sans
    changer ta cible (l'ennemi visé reste ciblé), puis la ligne se grise ; à la sortie du combat, le
    tableau se recalcule. Même absence d'erreur qu'au critère 4. Témoin connu-bon : le même membre
    buffé hors combat.
18. [humain] Un clic sur la ligne d'un joueur parti, ou qui a changé de nom : **rien ne part**, et
    aucun autre joueur n'est buffé. Témoin connu-bon : le relevé R4, avant la garde, où le sort
    partait sur la cible d'avant.
16. [humain] Un paladin sans Rois voit, dans le tableau, Puissance pour un guerrier et Sagesse pour
    un mage ; avec Rois, Rois pour les deux. Dans Options > AddOns > Serial Buffer, il fait
    descendre Rois : le tableau propose aussitôt la bénédiction suivante, et l'ordre survit à un
    `/reload`. Témoin connu-bon : la bénédiction lancée à la main.
17. [test] La priorité du paladin et D23 : sans Rois, Puissance au guerrier et Sagesse au mage ; avec
    Rois, Rois pour tous ; un ordre réglé l'emporte ; une bénédiction décochée cède sa place ; un
    mage ne propose rien aux guerriers ni aux voleurs.
19. [test] (D30) Les membres du groupe à portée passent devant les inconnus, les membres hors de
    portée restent tout en bas, et le FIFO tient dans chaque partie. Toi, non groupé, tu gardes ta
    place d'arrivée.
20. [humain] (D30) En groupe ou en raid, dehors : le tableau montre la partie « Groupe » (ou
    « Raid ») en haut, puis « Autour de toi », puis « Hors de portée ». Un clic répété sur la
    première ligne buffe d'abord tout le groupe à portée, puis les inconnus. Seul, aucun titre.
    Témoin connu-bon : le même tableau seul, avant de grouper.
21. [humain] (D31) En donjon, groupé : la liste montre les membres du groupe à qui il manque un
    buff, et un clic buffe le nommé. Si elle est vide alors qu'un membre n'a pas le buff, le pied
    compte des illisibles. Témoin connu-bon : le même membre, buffé à la main.
22. [humain] (D32) Un clic sur le rouage, hors combat, ouvre Options > AddOns > Serial Buffer ; en
    combat, un message dit « pas pendant un combat ».
23. [humain] (D34) Dans la grille, passer le 1er choix de la colonne Guerrier de Rois à Puissance
    (clic ou molette) : le tableau propose aussitôt Puissance aux guerriers, et Rois aux autres
    classes. La molette sur une case change la case sans faire défiler le panneau. Dans la colonne
    Guerrier, Sagesse n'est jamais proposée. Choisir Sagesse dans « Toutes » puis Remplir : Sagesse en
    1er choix partout, sauf guerrier et voleur (D23). *(Le critère disait « Salut », retiré du jeu au
    build 70753.)* ↺ sous Guerrier remet sa colonne. Le réglage survit à un `/reload`.
24. [test] (D34) Le défaut de chaque colonne ; le cycle d'une case (vide → buffs → vide), qui saute
    les buffs interdits (D23) et ceux déjà pris dans la colonne ; Remplir, qui laisse une case
    interdite et échange un doublon ; ↺ et « Tout par défaut » ; une case vide ne propose rien ;
    seul le paladin pose UNE bénédiction ; la grille d'un paladin ne change pas ce que propose un
    prêtre du même compte ; la migration vers `schemaVer` 3 depuis la v0.1.0 (`off`, `priority`) et
    depuis D33 (`classBuffs`), une seule fois.
25. [test] (D35) Vide, la ligne « Groupe / raid » ne change rien ; remplie, un membre du groupe de
    cette classe ne se voit proposer que ce buff, et un inconnu de la même classe garde la grille ;
    un choix pas appris laisse la grille s'appliquer ; D23 tient.
26. [humain] (D35) Groupé, choisir Puissance dans la case Guerrier de la ligne « Groupe / raid » :
    le guerrier du groupe se voit proposer Puissance, un guerrier inconnu dehors garde Rois.
27. [test] (D37, D38) Un choix unique trop bas (appris) passe à la colonne ; un choix unique présent
    sur un mage du groupe vaut « servi » pour un mage lanceur ; un seuil appris écarte le buff
    jusqu'à ce niveau compris et pas au-dessus ; un refus ne fait que monter le seuil ; un succès
    au-dessous du seuil le corrige ; la clé est le rang lancé.
28. [humain] (D37, D38) Paladin groupé avec Gnomi (niveau 2), Rois en choix unique des mages : un
    clic sur Gnomi → « too low level » → la ligne passe à Sagesse, refusée → Puissance, qui passe.
    Après un `/reload`, Gnomi se voit proposer Puissance d'emblée. `SerialBufferDB.tooLow` porte les
    rangs de Rois et de Sagesse à 2. Témoin connu-bon : la v0.2.0-beta, où Gnomi n'avait plus rien.
28b. [test] (D54) Les rangs d'un buff, du plus haut (nom seul, clé `entry.rank`) au plus bas
    (« Nom(sous-texte) »), sans doublon ; un sous-texte vide saute ce rang ; un sort à un seul rang n'a
    que son nom. Un rang appris trop bas (D38) ou refusé à ce joueur (D24, par rang) cède au rang
    d'en dessous du même buff ; tous refusés, le buff suivant. La ligne, la macro, le clic et la
    touche en combat portent le rang jusqu'à l'erreur « trop bas » (`tests/test_serialbuffer_rangs.lua`).
28c. [humain] (D54) Le paladin du banc, niveau 30+, près d'un joueur de niveau 10 à 12 sans
    bénédiction : un clic sur sa ligne → au pire « too low level », la ligne RESTE et le clic suivant
    pose la bénédiction (un rang plus bas) ; le joueur sort de la liste. `SerialBufferDB.tooLow` porte
    le rang refusé (pas 19740 / 19742) au niveau de ce joueur. Témoin connu-bon : la v0.8.1, où ce
    joueur sortait de la liste sans rien recevoir.
29. [test] (D39) Une ligne porte le temps restant du buff qu'elle refait (aucun si le buff est
    absent) et son heure de fin ; le décompte rend le temps qui reste à un instant donné, et zéro
    passé l'heure de fin ; un membre du groupe en combat entre dans la liste, un inconnu en combat
    non.
30. [humain] (D39) En donjon, un membre dont la bénédiction a moins de 10 min : sa ligne affiche le
    temps restant ; pendant un combat, ce temps descend et la ligne passe à « expiré » quand il
    tombe ; un clic le refait. Le tank en combat a sa ligne. Témoin connu-bon : la barre de buffs du
    membre ciblé.
31. [humain] (D40) Dehors, groupé, avec des inconnus sans buff autour : cocher « Groupe seul » dans
    l'en-tête fait disparaître la partie « Autour de toi » au rendu suivant (une demi-seconde) ; seuls
    toi et ton groupe restent, et la touche « buff suivant » ne vise plus d'inconnu. Décocher les
    ramène. La case des options suit la même valeur (sur un paladin, elle se voit encore sous la
    grille et la ligne « qui pose quoi » : le panneau ne défile pas), et elle survit à un `/reload`.
    Cocher la case de l'en-tête en combat ne laisse ni erreur ni `ADDON_ACTION_BLOCKED`. Témoin
    connu-bon : le même tableau, case décochée, juste avant.
32. [humain] (D40) Seul, case cochée, rien à te poser : le pied dit « Personne à buffer dans ton
    groupe. » ; `/sbuff autour on|off` change la case et le dit dans le chat (`/sbuff autour` seul :
    l'état, sans y toucher).
33. [humain] (D41) Une touche assignée à « Buff suivant » s'affiche dans l'en-tête (« [F] ») ;
    sans touche, « touche ? » en gris. Un clic, hors combat, ouvre Options > Raccourcis sur la
    section « Serial Buffer » ; y changer la touche met l'en-tête à jour sans `/reload`. En combat,
    « pas pendant un combat ». Aucune erreur Lua ni `ADDON_ACTION_BLOCKED` (BugGrabber, `taint.log`).
    Témoin connu-bon : la même touche lue dans la page Raccourcis ouverte à la main.
34. [test] (D46) Le démoniste a un catalogue sans grille, le réglage court, pas de ligne de tank ;
    il propose Respiration puis Détection à toute classe ; le rang 3 appris, il lance le nom du
    rang 3 (clé D38 : son rang) ; l'aura d'un autre rang, sous un autre nom, vaut « servi » au-dessus
    du seuil court et « à refaire » au-dessous ; une aura illisible ne vaut ni l'un ni l'autre ; un
    démoniste qui n'a rien appris n'écrit rien dans le chat, des ids sans nom le disent une fois
    (`test_serialbuffer_warlock.lua`).
35. [humain] (D46) Sur un démoniste du banc (client français), `/run for _,id in
    ipairs({5697,132,2970,11743}) do local n=C_Spell.GetSpellName(id) print(id,n,n and #n) end` :
    les quatre ont un nom (la longueur en octets dit l'apostrophe : la typographique en compte 3).
    Le tableau propose les deux buffs à un joueur qui ne les a pas ; un clic les pose, le joueur sort
    de la liste ; l'icône de la ligne est la bonne. Aucune erreur Lua (BugGrabber). Témoin connu-bon :
    la barre de buffs du joueur ciblé.
36. [test] (D47) Le démoniste a deux cases (Respiration, Détection) sur UNE ligne, chacune avec
    l'icône de son sort, grisée décochée ; le prêtre une case, le druide celle d'Épines, ni le mage ni
    le paladin ; cases décochées par défaut ; décochées, un inconnu n'a aucun des deux, toi seul oui ;
    une case cochée ouvre ce buff seul aux inconnus ; décocher efface l'entrée sans toucher
    `tankAll` ; Protection contre l'Ombre décochée ne va pas à un inconnu.
37. [humain] (D47) Sur le démoniste du banc, en ville : sous le titre du tableau, une ligne « À
    tous : » suivie de deux cases, chacune avec l'icône de son sort (grisée), et le seuil « courts :
    sous 2 min » à droite, sans chevauchement ; l'infobulle d'une case nomme le sort. Aucun inconnu
    n'est proposé pour ces buffs. Cocher Respiration : son icône prend sa couleur, les inconnus qui
    ne l'ont pas apparaissent, pour elle seule.
    Un `/reload` garde la case. Sur le prêtre : une ligne pour Protection contre l'Ombre. Témoin
    connu-bon : la case « Groupe seul » de l'en-tête (publiée, vue en jeu), qui retire les mêmes
    inconnus de la liste.
38. [test] (D48) Le chaman a deux buffs courts sans grille et deux cases (Marche sur l'eau,
    Respiration aquatique) ; composants dans les sacs, rien n'est sauté ; sans Huile de poisson,
    Marche sur l'eau n'est proposée à personne et Respiration aquatique l'est ; sans aucun
    composant, rien ; un compte illisible ne cache rien (`test_serialbuffer_shaman.lua`).
39. [humain] (D48) Sur un chaman du banc, groupé avec B : « À tous : » suivi des icônes de Marche sur
    l'eau et de Respiration aquatique ; avec les composants, un clic sur la ligne de B pose l'un puis
    l'autre. Sans Huile de poisson (la mettre en banque) : l'icône de Marche sur l'eau est rouge, son
    infobulle dit « Composant manquant », et le tableau ne la propose plus ; la reprendre la fait
    revenir. Aucune erreur Lua. Témoin connu-bon : le compteur de composants du sort dans le livre
    de sorts du jeu.
40. [test] (D51) La limite se ramène entre 1 et 16, 16 sans réglage ; 5 lignes sous une limite de 3 :
    3 affichées, la 4e cachée, « +2 autres » au pied, le titre de la partie dit 5 ; le curseur va de
    1 à 16, écrit la base et recalcule le tableau, rien si la valeur arrondie ne change pas ; sans le
    gabarit du jeu, pas de curseur (`test_serialbuffer_rows.lua`).
41. [humain] (D51) Sur le paladin du banc, en ville avec au moins 4 joueurs à buffer : Options >
    AddOns > Serial Buffer, le curseur « Lignes du tableau, au plus » est à droite de « Groupe seul »,
    sur 16, sans chevauchement. Le passer à 3 : le tableau n'a plus que 3 lignes, et son pied dit
    « +N autres ». Un clic sur la 1re ligne buffe, la suivante remonte. `/reload` : le curseur et le
    tableau restent à 3. La page des options défile si elle dépasse (barre à droite) et le curseur
    reste atteignable. Le remettre à 16 : la liste entière revient. Aucune erreur Lua. Témoin
    connu-bon : la case « Groupe seul » de la même page, qui change le tableau de la même façon.
42. [test] (D52) Une lecture vide est « cachée » sous chacun des trois signes, « absente » sans eux,
    et `/sbuff aveugle` la rend cachée sans rien lire ; cachée et jamais posée par moi : proposée ;
    posée par moi : servie, puis reproposée sous le seuil avec son temps restant ; durée jamais lue :
    une bénédiction n'est pas reproposée sitôt posée, un buff court l'est sous 2 min ; un mort (ou
    `Forget`) est reproposé ; une aura lue en clair apprend sa durée ; une aura cachée n'est pas
    illisible ; `Units:Deaths` nomme les morts du groupe ou raid, jamais un GUID secret ; la commande
    dit l'état seule et ne sauve rien (`test_serialbuffer_blind.lua`, `_units.lua`, `_chat.lua`).
43. [humain] (D52) Sur le paladin du banc (A), groupé avec B, en ville, hors combat : `/sbuff aveugle
    on` (une ligne dans le chat) ; le pied dit « Buffs hidden by the game… » ; B et toi êtes proposés
    même déjà buffés (on ne lit plus). Buffer B : sa ligne sort. Attendre : elle ne revient pas.
    `/reload` puis `/sbuff aveugle on` : B est reproposé (sorts oubliés). Le rebuffer, puis B meurt
    (un mob, une chute) et revient : B est reproposé. `/sbuff aveugle off` : le pied redevient normal
    et la liste suit les buffs lus. Aucune erreur Lua. Témoin connu-bon : les mêmes gestes avec
    `/sbuff aveugle off`, où B buffé ne revient qu'à la fin de son buff.
44. [humain] (D52) En champ de bataille, quand le user y va : à la porte puis pendant le match, hors
    combat, le pied dit « Buffs hidden by the game… » si le jeu cache les auras ; un allié buffé sort
    de la liste et y revient après sa mort. Les sondes SB1 / SB3 (commentaire CurseForge) disent
    lequel des signes s'est levé.
45. [test] (D53) Réduit : aucune ligne quelle que soit la limite de D51, et du pied les seuls
    messages d'état (plaques coupées, à l'aveugle, classe sans buff) ; déplié : la limite et le pied
    d'avant. Le bouton refuse en combat sans rien changer ; hors combat il bascule
    `db.collapsed` et recalcule le tableau. La place de la touche de l'en-tête compte le bouton
    (`test_serialbuffer_rows.lua`, `_header.lua`).
46. [humain] (D53) Sur le paladin du banc, en ville avec au moins 3 joueurs à buffer : un − est à
    gauche de « Serial Buffer », sans chevaucher le titre. Un clic : le tableau se replie à sa barre
    de titre, le − devient +, le compteur dit toujours « N à buffer ». La touche « buff suivant »
    buffe un joueur et le compteur baisse. `/reload` : toujours réduit. Le + : la liste revient, comme
    avant. En combat, un clic sur le bouton dit « Pas pendant un combat. » et rien ne bouge. Aucune
    erreur Lua. Témoin connu-bon : `/sbuff`, qui cache et rend le tableau entier de la même façon.
47. [test] (D55) frFR : le français, sans repli ; enUS / enGB : l'anglais posé dans `NS.L` ; zhCN
    (aucun overlay) : l'anglais par la métatable, rien dans `NS.L` ; deDE / esMX : leur overlay, et
    une clé qu'il ne traduit pas rend l'anglais. Sous zhCN, la ligne de connexion nomme « help » et
    `/sbuff help` affiche l'aide en anglais (`test_serialbuffer_locale.lua`).
48. [humain] (D55, D56) Le banc n'a aucun client coréen : sur le client du banc, rien ne change (le
    tableau, les options et `/sbuff help` dans la langue d'avant, aucune erreur Lua).
49. [test] (D56) koKR : chaque clé de l'anglais a sa traduction coréenne ; une clé retirée rend
    l'anglais ; la ligne de connexion (avec « /sbuff help ») et `/sbuff help` sont en coréen
    (`test_serialbuffer_locale.lua`). La porte de locale signale une clé koKR manquante et un `%d`
    perdu (essayé le 2026-11-13 en retirant « Commandes : » puis le `%d` de « %d à buffer »).
50. [humain] (D56) Le joueur coréen, sur la bêta : le tableau, les options et `/sbuff help` en
    coréen, aucune erreur Lua ; ses captures du tableau et des options disent si un texte déborde
    (en-tête, grille des options, codes de la souris). Ce relevé est SA réponse, citée comme telle,
    et ne s'écrit au registre qu'une fois reçue.

## Contrat

- **SavedVariables : des réglages seulement.** Ce sont les colonnes de la grille (`orders`, classe
  du lanceur → classe de la cible → ids de sort par rang, 0 = case vide ; seules les colonnes qui
  s'écartent du défaut ; des jetons de classe et des ids, aucune donnée de joueur ; elles remplacent
  `off`, `priority` et `classBuffs`, migrés par `schemaVer` 3), la ligne « Groupe / raid »
  (`groupPick`, classe du lanceur → classe de la cible → id ; D35), les refus « trop bas » appris
  (`tooLow`, rang de sort → niveau ; D38), l'option PvP, la case « Groupe seul » (`groupOnly` ; D40),
  les lignes du tableau au plus (`maxRows` ; D51), le tableau réduit (`collapsed` ; D53), la durée des buffs lue en clair (`auraDur`, nom
  de sort → secondes, une donnée du sort et pas du joueur ; D52), la réponse à la
  proposition des plaques et la position du tableau (son coin haut gauche). Pour le diagnostic, `seenErrors` : le
  nom et le texte des erreurs du jeu vues juste après un de nos clics. **Aucun nom de joueur, aucun
  GUID** : un secret sauvegardé empoisonne la base. Le refus « trop bas » (D24) vit en mémoire de
  session, jamais sauvegardé ; de même les sorts que tu as posés (D27, D52) et `/sbuff aveugle`.
- **Raccourci clavier** « Serial Buffer : buff suivant », dans le menu des raccourcis du jeu ; la
  touche assignée se lit dans l'en-tête du tableau, qui ouvre ce menu (D41).
- **Commande** : `/sbuff` (D17) ; `/sbuff autour` (D40), `/sbuff touche` (D41), `/sbuff aveugle`
  (D52).

## Renvois

- `pallypower.md` (2026-12-12) : chez un paladin qui a PallyPower Forever, ses affectations décident
  la bénédiction de chaque ligne (P1) ; ce qu'il laisse vide suit D22 / D34 / D35 (P2).
- Skill `wow-addon-dev:wow-forever-api`, références `taint-and-protected-frames` (bouton sécurisé,
  combat), `secret-values-and-lockdowns` (lecture d'aura qui lève une erreur, verrou d'instance),
  `missing-apis-and-guards` (`CastSpellByName` protégé).
- Skill `wow-classic-addon-dev` : les conventions, les portes, le banc.
- Skill `new-addon` : la création (`scripts\new_addon.ps1`).
- Skill `human-verification` : la sonde et les critères `[humain]`.
- COC, `CraftingOrderClassic_Compat.lua` (`A.PlayerName`) : sur Forever, la 2e valeur de
  `UnitName` est le nom de famille, et le nom complet est « Prénom Nom » (relevé du 2026-09-27).
- Source Forever 70205 : `Blizzard_FrameXML/SecureTemplates.lua` (`SECURE_ACTIONS.spell` et
  `.macro`), `Blizzard_ChatFrameBase/Shared/SlashCommands.lua` (`/targetexact`),
  `Blizzard_NamePlates/Camelot/Blizzard_NamePlateConstants.lua` (CVars des plaques amies),
  `Blizzard_APIDocumentationGenerated/SpellDocumentation.lua` (`IsSpellInRange`) et
  `UnitAuraDocumentation.lua` (`GetUnitAuraBySpellID`).

## Plan (2026-10-04, volatile)

1. ~~La sonde~~ : faite le 2026-10-04 (relevés R1 à R5). Elle vit dans
   `DevMacro/DevMacro_SBProbe.lua` (`/sbprobe`, `/sbprobe macro [n]` ; dépôt local DevMacro,
   `697b70c`). Ses sorties vont dans `DevMacroDB.log`. Restent H6 (niveau 1) et H7 (joueur en
   combat), qui ne bloquent pas. Les faits généraux vont dans le skill public `wow-forever-api`.
2. ~~Le user tranche les questions ouvertes~~ : fait le 2026-10-04 (D1 à D19).
3. ~~Création~~ : faite le 2026-10-04. Déclaration dans l'outillage (`a6993af` sur `master`,
   inactif), squelette créé (`c886176`), spec déménagée ici.
4. **Fusion du 2026-10-04 (accord du user)** : les paliers (a) et (b) et l'icône sont dans `main`
   (`5df56f7`) ; les tests `test_serialbuffer_list.lua` et `test_serialbuffer_cast.lua` et
   SerialBuffer **actif** dans `master` de l'outillage (`0e78231`) ; adresse CurseForge déclarée.
   Dépôt GitHub `Wafhi3n/SerialBuffer` créé par le user, avec le webhook CurseForge
   (`serial-buffer`, page en préparation). Rien de poussé à cette date.
5. **Les paliers**, chacun testé au banc :
   - (a) la liste seule, sans clic (critères 1, 5, 7, 14). **Codé le 2026-10-04** (SerialBuffer
     `2b40b0b`, branche `feat/palier-a-tableau`), déployé au jeu (`feat/palier-a-tableau@2b40b0b`),
     **pas encore vu en jeu**. Test headless des critères 9, 10, 11 et 17 :
     `tests/test_serialbuffer_list.lua`, sur la branche d'outillage `feat/serialbuffer-palier-a`
     (`bb2257e`), à fusionner le même jour que ce palier sur `main`. Hors plan : le catalogue
     non paladin (mage, prêtre, druide) n'a jamais été vu sur Forever ;
   - (b) le clic et la touche (critères 2, 3, 8, 16, 18). **Codé le 2026-10-04** (SerialBuffer
     `72bb352`, branche `feat/palier-b-clic`, posée sur le palier a), déployé
     (`feat/palier-b-clic@72bb352`), **pas encore vu en jeu**. Test headless :
     `tests/test_serialbuffer_cast.lua`, branche d'outillage `feat/serialbuffer-palier-b` (`7c188eb`).
     Jamais mesuré sur Forever : un raccourci `CLICK <bouton>:LeftButton` déclaré dans
     `Bindings.xml` (Blizzard n'en déclare aucun) ; repli si la touche ne marche pas, une macro du
     joueur `/click SerialBufferNextButton`. Choix de code, pas une décision du user : seules les
     erreurs qui tiennent à la cible (hors de vue, hors de portée, trop bas, cible invalide)
     renvoient en fin de file, pour qu'une touche martelée pendant le temps de recharge global ne
     fasse pas tourner la file. **Revu après le 1er essai du user (Rédemption, 18:00)** : D24 et D25,
     `b497d03`, déployé, pas encore revu en jeu. Le relevé de cet essai reste à écrire : le clic
     a-t-il buffé ? ;
   - (c) le combat (critères 4 et 15) ;
   - (d) la proposition des plaques et les options (critère 6) ;
   - (e) le groupe devant, le groupe en instance, le rouage et la grille (D30 à D33, critères 19 à
     24). Codé le 2026-10-05 sur `feat/groupe-et-grille` (SerialBuffer et outillage, même nom).
