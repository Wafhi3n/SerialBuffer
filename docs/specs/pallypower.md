# Serial Buffer : le paladin suit PallyPower

> État : **décisions du user le 2026-12-12 (P1 à P3) ; P4 à P8 proposées par Claude le même jour,
> P5 et P7 confirmées par le user** ; codée sur `feat/sb-pallypower` (SB + outillage, même nom),
> **vue GO au banc sur le live le 2026-12-13** (critères 9 à 13, registre), pas fusionnée.
> Spec mère : `serial-buffer.md` (D22, D23, D24, D27, D34, D35) ; elle touche aussi
> `coordination.md` (C4, C5).
> Demande du user, 2026-12-12 : « le rendre compatible totalement avec PallyPower (il est déjà dl), en
> gros juste garder la fonctionnalité de base mais pour la partie paladin faire une dépendance pour
> PallyPower ».

## Le problème

Un paladin qui joue en groupe ou en raid utilise PallyPower : on y répartit les bénédictions entre
les paladins, classe par classe, et chaque paladin en surcharge pour un joueur précis. PallyPower
synchronise ces affectations par son propre réseau. Serial Buffer, lui, a sa propre grille et sa
propre répartition entre paladins (C4), qui ignorent celles de PallyPower (C5). Ton tableau peut
donc te proposer Rois aux guerriers quand PallyPower te les a donnés en Puissance. Deux réglages
pour la même chose, qui se contredisent.

Règle du 2026-12-02 (user) : une fonction qu'un addon tiers **maintenu** couvre sort de nos addons.
PallyPower Forever l'est : v1.6.15 du 2026-12-10, PallyPower d'Aznamir avec le port Forever de
Pallyblaze et Laxativum fusionné (`PallyPower_Camelot.toc`, Interface 16001).

## Ce qu'on veut

- **Serial Buffer garde la tournée** : le tableau, le clic, la touche « buff suivant », le rang
  inférieur (D54), les seuils (D11, D27), le mode à l'aveugle (D52), les inconnus autour de toi.
- **PallyPower décide QUELLE bénédiction**, chez un paladin qui l'a : celle qu'il t'affecte pour ce
  joueur, en groupe comme pour un inconnu en ville.
- Sans PallyPower, rien ne change.

## Décisions

- **P1 (user, 2026-12-12) : PallyPower décide pour tout le paladin.** La bénédiction de chaque ligne
  est celle que `PallyPower:GetSpellID(classe, nomComplet)` rend : la surcharge de ce joueur, sinon
  l'affectation de sa classe. C'est vrai pour le groupe ET pour les inconnus. La grille et la
  répartition de Serial Buffer s'effacent devant elle.
- **P2 (user, 2026-12-12) : là où PallyPower ne dit rien, l'ordre de Serial Buffer.** Une classe
  sans affectation (un PallyPower tout neuf a tout à 0), une bénédiction sortie du jeu (Salut,
  Lumière : build 70753), une que Serial Buffer ne pose pas (Sacrifice, Corne), une pas apprise, ou
  une interdite à la classe (D23 : pas de Sagesse aux guerriers ni aux voleurs) : la liste reste celle
  de Serial Buffer, grille et ligne « Groupe / raid » comprises.
- **P3 (user, 2026-12-12) : dépendance FACULTATIVE.** `## OptionalDeps: PallyPower` (PallyPower se
  charge avant). Un mage ou un prêtre n'a jamais à l'installer, et un paladin sans PallyPower garde
  la grille d'aujourd'hui. Le pont ne s'allume que pour un paladin dont le PallyPower est chargé et a
  la forme attendue : `C_AddOns.IsAddOnLoaded("PallyPower")`, objet global `PallyPower` avec
  `isForever`, sans `isWrath` (autres index), `GetSpellID` et `ClassToID`. Sinon, ou si
  `GetSpellID` lève une erreur, comportement d'aujourd'hui. La détection se fait une fois, au
  démarrage.
P4 à P8 : proposées par Claude le 2026-12-12 pour tenir P1 à P3. **P5 et P7**, les deux qui changent
ce qu'on voit, **confirmées par le user le même jour** (« oui vas y »). P4 et P8 lui ont été décrites dans
le même compte rendu, sans objection ; P6 (l'annonce) ne lui a pas été présentée à part.

- **P4 (proposée, découle de P1) : PallyPower actif, personne ne règle ta ligne « Groupe / raid ».** Tu annonces
  « personne » (comme un mage, D43), un réglage reçu est refusé, et la page d'options n'a plus les
  trois cases « Qui peut régler… ». C'est PallyPower qui répartit.
- **P5 (confirmée par le user, 2026-12-12) : la liste du paladin.**
  - Dans le groupe : la bénédiction de PallyPower **seule**. PallyPower a réparti entre les paladins :
    un repli sur la colonne marcherait sur l'affectation d'un autre. La répartition C4 (ce que les
    plus anciens Serial Buffer ont pris) ne la filtre pas. **Conséquence visible** : un membre du
    groupe à qui ta bénédiction ne peut pas aller (refusée à tous les rangs, ou déjà posée par un
    autre paladin) n'a PAS de ligne, sans repli sur la grille.
  - Autour de toi : la bénédiction de PallyPower, puis la colonne de la grille en repli, pour D24
    (trop bas, refusée) et D27 (celle d'un autre paladin, bien partie).
  - Rien d'affecté pour cette classe (P2) : la liste de Serial Buffer telle quelle, C4 compris.
- **P6 (proposée) : l'annonce au groupe porte les affectations de classe de PallyPower** (sans nom : la
  surcharge par joueur ne circule pas). Un paladin du groupe qui n'a que Serial Buffer voit donc ce
  que tu prends, et C4 le fait passer à la suite s'il est plus récent. Une affectation changée dans
  PallyPower (sa fenêtre, ou son réseau) relance ton annonce : crochet sur `PallyPower:UpdateLayout`
  (`hooksecurefunc`, après coup, sans rien changer chez lui).
- **P7 (limite confirmée par le user, 2026-12-12) : un paladin Serial Buffer seul, plus ANCIEN que toi dans le groupe, ne
  plie pas.** Il garde sa bénédiction (C4), et toi celle de PallyPower : si ce sont les mêmes, D27
  tranche après coup. Le remède est hors de Serial Buffer : qu'il installe PallyPower.
- **P8 (proposée) : une phrase en tête de la page d'options** du paladin que PallyPower règle dit d'où
  viennent ses bénédictions, et que la grille ne sert qu'aux classes qu'il laisse vides.

## Ce qu'on NE fait PAS

- **Parler le protocole de PallyPower** (ses messages `ASSIGN`, `NASSIGN`…) : on LIT ses affectations
  dans le client, par sa fonction publique. C5 tient pour le réseau.
- **Écrire dans PallyPower** (une affectation, une option) : jamais.
- **Copier PallyPower** : ses bénédictions supérieures, ses auras, ses sceaux, son bouton
  d'auto-buff. Il les fait déjà.
- **Une vraie `## Dependencies`** : elle empêcherait Serial Buffer de se charger chez toute classe
  sans PallyPower.
- **Retirer la grille paladin** (option écartée par le user le 2026-12-12) : elle sert au paladin sans
  PallyPower et aux classes que PallyPower laisse vides.

## Ce qui n'est pas prouvé

- **Lu dans le code, jamais vu en jeu** : `PallyPower:GetSpellID` (PallyPower.lua v1.6.15, ligne 3271)
  rend `normal, greater`, deux index ; `PallyPower.player` est le nom complet « Prénom Nom » sur
  Forever ; les surcharges par joueur sont rangées sous `GetUnitName(unité, true)` en groupe et sous
  le nom de `GetRaidRosterInfo` en raid. Serial Buffer lit le nom de ses lignes par
  `GetUnitName(unité, true)`. **Si le nom de raid diffère** (royaume accolé, par exemple), la
  surcharge par joueur ne se trouve pas, et c'est l'affectation de la classe qui joue.
- Index de PallyPower hors Wrath (PallyPowerValues.lua) : 1 Sagesse (19742), 2 Puissance (19740),
  3 Rois (20217), 4 Salut, 5 Lumière, 6 Sanctuaire (20911, sans nom sur Forever : la grille ne le
  propose pas, et le pont non plus, faute d'être appris sous ce nom), 7 Sacrifice, 8 Corne.
- `C_AddOns.IsAddOnLoaded` et `hooksecurefunc` : présents dans l'UI de Forever 1.60.1.71091 (clone
  Gethe, `AddOnsDocumentation.lua`, `AddonList.lua`).
- **PallyPower n'est installé que sur le live** (`_forever_`), pas sur le PTR (`_classic_beta_`). Le
  PTR est en panne depuis le 2026-12-02 et le banc tourne sur le live (décision du user du
  2026-12-04) : la séance se fait par `.\deploy.ps1 -Banc feat/sb-pallypower camelot`, en NOMMANT
  `camelot` (sans cible, le banc part vers le PTR, où les critères 9 à 13 ne verraient que le chemin
  sans PallyPower). Relevé marqué « Forever », un seul perso : les critères de groupe (11) attendent
  un autre joueur.

## Critères d'acceptation

Automatiques (`tests/test_serialbuffer_pallypower.lua`, outillage, branche du même nom) :
1. P3 : le vrai détecteur reconnaît un PallyPower Forever chargé et refuse : pas chargé, API qui lève
   une erreur, un PallyPower Wrath, un autre que le port Forever, sans `GetSpellID`, sans objet
   global, sans `C_AddOns`.
2. P3 : un mage n'a jamais le pont ; un paladin sans PallyPower garde la colonne.
3. P1 : un guerrier inconnu reçoit la Puissance affectée par PallyPower, puis la colonne en repli ;
   la surcharge par joueur passe devant l'affectation de la classe.
4. P5 : un guerrier du groupe reçoit la bénédiction de PallyPower seule, et C4 ne la retire pas ; une
   classe que PallyPower laisse vide suit encore C4.
5. P2 : Sagesse affectée au voleur (D23), rien d'affecté, Salut affecté, classe absente, bénédiction
   pas apprise, `GetSpellID` qui casse : la colonne.
6. P6 : l'annonce porte les affectations de classe ; le crochet sur `UpdateLayout` relance l'annonce.
7. La file passe le nom complet jusqu'à `WantedFor` : deux mages, deux bénédictions (surcharge et
   classe).
8. P4 : PallyPower actif, `MyWho` rend « personne » malgré l'option ; sans lui, l'option reprend.

En jeu `[humain]`, paladin avec PallyPower Forever (au banc, ou sur le live) :
9. Solo, en ville : affecte-toi dans PallyPower Puissance aux guerriers et Sagesse aux mages. Un
   guerrier inconnu à portée a une ligne « Blessing of Might », un mage « Blessing of Wisdom » ; un
   clic les lance.
10. Une classe laissée vide dans PallyPower (ex. prêtre) : sa ligne propose ce que la grille de
    Serial Buffer donne (Rois par défaut).
11. En groupe : une surcharge par joueur posée dans PallyPower (clic sur son nom dans la fenêtre
    d'affectation) change la ligne de CE joueur seulement, à la seconde.
12. Options > AddOns > Serial Buffer : la phrase PallyPower en tête, plus de cases « Qui peut régler
    ta ligne ».
13. PallyPower désactivé (liste des addons, `/reload`) : tout redevient comme avant, sans erreur
    (BugGrabber).

## Plan (2026-12-12, volatile)

- Fait : `SerialBuffer_PallyPower.lua` (pont pur, client remplaçable), `B.lead` dans
  `Buffs:WantedFor` (Buffs est à 499 lignes sur 500 : le prochain ajout en sort quelque chose),
  le nom dans `Queue:Eligible` et `Run`, `MyWho` dans Comm, la note des options, la ligne du `.toc`,
  les cinq langues, le test.
- Fait : séance au banc sur le live le 2026-12-13, critères 9 à 13 cochés OK (registre).
- Fait : fusionnée pour la v0.11.0 (2026-12-13, accord du user), CHANGELOG et `CURSEFORGE.md`
  nomment PallyPower comme dépendance facultative. Jamais vus : P5 quand la bénédiction ne passe
  pas, P6 face à un paladin Serial Buffer seul, P7, un raid.
