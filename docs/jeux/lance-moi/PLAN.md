# Lance-moi ! · plan de dev par étapes et cahier technique du prototype

Répartition : Claude pilote (design, décisions, relecture finale) · Codex écrit l'essentiel du code et le vérifie · IA gratuites (`tools/delegue.py`) font les premiers jets (noms, textes, listes).

## Étapes (4 à 6 semaines)
| Étape | Contenu | Fin quand |
|---|---|---|
| **S1 · Prototype gris** (en cours) | bases des joueurs, lanceur à jauge, vol vers le haut, 8 couches, orbes et capsules, butin du sommet, socles qui rapportent, 4 améliorations, sauvegarde | une partie complète se joue dans Studio : lancer → drop → socle → amélioration → couche suivante |
| S2 · Ressenti | ciel qui change avec l'altitude, VFX, sons, caméra, chute ragdoll, UI style anime, modèles des 56 trouvailles (simples) | « le lancer fait plaisir » sur mobile |
| S3 · Rétention | Carnet avec probabilités et récompenses de couche, gains hors ligne, Saut quantique (renaissance), quêtes du jour, classement d'altitude, annonces serveur, entonnoir AnalyticsService | J1/J7 jouables |
| S4 · Beau jeu et boutique | décors par couche (skill `roblox-beau-jeu`), pass ×2 argent / socles VIP / traînées, ProcessReceipt idempotent, miniatures et icône | revue Codex adversariale des achats et du DataStore OK |
| S5 · Test fermé | amis testeurs, équilibrage, mobile, perfs | taux de rebond et durée de session acceptables |
| S6 · Sortie | publication (avec l'accord de l'utilisateur), événement de Noël/hiver | — |

## État S5 + S5b + S5c (relecture Claude, 15/12, session cloud sans Studio)
- **Vérifié** : `rojo build`, `selene src` (0 erreur, 0 avertissement), `stylua --check src` OK ; `luau-lsp analyze` sans erreur réelle. Simulation hors Studio (Lune) des modules partagés `Flight` + `Course` sur 8 vols (Puissance 1 à 20, pilote et immobile) : atterrissage = destination, tous les objets balayés par le serveur, combo ×5 atteint, aucun crash.
- **Corrigé** : montée plafonnée à 30 s (36,8 s en fin de jeu avant) ; île de destination reconstruite si le Super-saut déplace l'atterrissage sans changer de couche (avant : saut d'image à l'arrivée).
- **Relu côté serveur, conforme** : positions recalculées par le serveur à 60 studs/s max (×2 en Turbo, 1 par couche), fenêtre de temps et identifiant de vol, plafond de gain = 60 s de revenu, capsules et butin du sommet tirés par le serveur, ramassage au sol purement visuel.
- **Pas testé en jeu** (aucune fenêtre Studio accessible depuis le cloud) : rendu des 8 atmosphères, membranes et transitions plein écran, jauge de la base, planeur, récap, atterrissage + créature + retour, lisibilité mobile, multijoueur (lancer groupé). À faire dans Studio avant de passer à S6.
- Reste à faire : sons (ids vides), particules propres par couche à valider visuellement, équilibrage (un bon pilote atteint le plafond de gain à chaque vol), sons d'ambiance.

## État S7 · sons, mobile, tutoriel (branche `s7-son-mobile-tuto`, Claude, 15/12, session cloud sans Studio)
- **Sons** (`Config/Sounds.luau`, entrée = id ou `{ id, volume }`) : uniquement des sons libres. Sons intégrés au client Roblox (`rbxasset://sounds/…`, liste vérifiée dans content-sounds.zip) et pistes de la bibliothèque Roblox citées par la doc officielle (musique 1841461968, jingle 3422389728, fête 1846248593). Câblés : musique en boucle, charge, décollage, « PARFAIT », pièces (hauteur qui monte avec le combo), traversée de couche, capsule, révélation par rareté, atterrissage, achat, clic sur tout bouton. Sons d'ambiance par couche toujours vides.
- **Mobile** : `[F]`/`[E]` masqués sur écran tactile ; Turbo déplacé à gauche du bouton de saut (il le recouvrait) ; colonne de droite rangée sous le bouton Boutique (elle le chevauchait) ; Boutique cachée pendant le vol. Pilotage en vol = joystick tactile de Roblox (déjà lu par le vol).
- **Tutoriel** (`client/Tutorial.luau`) : flèche animée vers le prochain geste (LANCE-MOI → MAINTIENS ×3 → Collection → Améliorer), d'après le profil serveur, jusqu'à l'Aurore ; l'objectif écrit existant reste affiché. Premier lancer : même raté, 252 studs ≥ Nuages (250), garanti par une assertion.
- **Vérifié** : rojo build, selene, stylua, assertions du tutoriel exécutées hors Studio (Lune). **Pas testé en jeu** : volume et choix des sons, rendu sur téléphone (chevauchements, taille des boutons), flèche du tutoriel.

## Cahier technique S1 (ce que Codex code)

### Arborescence (Rojo, `default.project.json` inchangé)
- `src/shared/` → `ReplicatedStorage.Shared`
  - `Config/Layers.luau` : 8 couches `{id, name, startY, skyColor, rarityRange}` (voir GDD).
  - `Config/Items.luau` : les 56 trouvailles `{id, name, layer, rarity, color, desc}` + `ByLayer`.
  - `Config/Rarities.luau` : ordre, couleurs, base de revenu (1, 2, 5, 12, 30, 80, 250), poids de base (Commun 100, Peu commun 45, Rare 18, Épique 6, Légendaire 2, Mythique 0,5, Cosmique 0,1).
  - `Config/Upgrades.luau` : Puissance (max 20, coût 30 × 1,65^(n−1)), Aimant (max 10, rayon 6 + 2n, coût 60 × 1,8^n), Chance (max 10, coût 150 × 2^n), Socles (4 → 16, coût 100 × 2,2^(socles−4)).
  - `Flight.luau` (fonctions pures, partagées) : `apogee(power, quality)`, `ascentTime(apogee)`, `altitudeAt(plan, t)` (montée ease-out quadratique, chute 2,5 s, parachute 2 s), `totalTime(plan)`, `chargeQuality(elapsed)` (onde triangulaire période 1,6 s, zone ≥ 0,85 → 1).
  - `Loot.luau` : `roll(layerIndex, luckLevel, rng)` → itemId ; poids × (1 + 0,12 × chance)^(indexRareté−1).
  - `Economy.luau` : `incomeOf(itemId)` = base(rareté) × 1,8^(couche−1) ; `sellValue` = 20 × revenu.
- `src/server/` → `ServerScriptService.Server`
  - `Main.server.luau` : crée `ReplicatedStorage.Remotes`, démarre les services.
  - `PlayerData.luau` : profil `{v=1, cash, power=1, magnet=0, luck=0, slots=4, inv={[id]=n}, placed={[slot]=id}, seen={[id]=true}, best=0, launches=0}`. `UpdateAsync`, 3 essais espacés, sauvegarde toutes les 60 s, `PlayerRemoving`, `BindToClose`. Si le chargement échoue : profil de session non sauvegardé (jamais écraser avec un profil vide). En Studio sans accès API : avertissement et mode mémoire.
  - `World.luau` : construit le monde gris par code si absent (`workspace.LanceMoi`) : hub central, 8 bases en cercle (plateforme 60×60, pad lanceur, socles en grille, panneau propriétaire), décors de couches simples (nuages en boules blanches, voiles néon de l'Aurore, satellites, lune, planète rouge, anneaux, nébuleuse) au-dessus de la zone.
  - `Plots.luau` : attribue une base libre à l'arrivée, la libère au départ, fait apparaître le joueur sur sa base, met à jour les socles (modèle simple coloré + nom + rareté, ProximityPrompt « Retirer »).
  - `Launch.luau` : remotes `ChargeStart`, `Release`, `Collect(pickupId)`. Qualité = `chargeQuality(temps serveur entre ChargeStart et Release)`. Plan de vol serveur `{start, apogee, tUp, total, pickups, topRoll}` envoyé au client par `Launched`. Orbes : une toutes les 1,2 s de montée, une capsule sur quatre (au moins une), position = colonne du pad + décalage latéral ≤ 30. `Collect` accepté une seule fois, si l'écart de temps est dans [−0,3 s ; +1,5 s] et la distance horizontale ≤ rayon d'aimant + 8. Capsule → `Loot.roll` de sa couche ; pièce → argent de la couche. Butin du sommet accordé au lancement (résultat fixé par le serveur). Un seul vol à la fois, anti-spam des remotes.
  - `Economy.luau` (serveur) : revenu des socles chaque seconde ; remotes `Place(itemId)`, `Unplace(slot)`, `Sell(itemId)`, `Upgrade(kind)` avec toutes les vérifications ; `leaderstats` (Argent, Record).
  - Remote `State` : le serveur pousse l'état du profil au client à chaque changement ; `Toast` pour les messages (drop, couche, annonce Légendaire+ à tout le serveur).
- `src/client/` → `StarterPlayerScripts.Client`
  - `Main.client.luau` : démarre les contrôleurs.
  - `FlightController.luau` : à `Launched`, `PlatformStand`, place le HRP chaque frame à `colonne + décalage latéral + altitudeAt(t)` (vitesse annulée), déplacement latéral avec `Humanoid.MoveDirection` à 45 studs/s, caméra sous le joueur qui regarde vers le haut, orbes dessinées localement, `Collect` quand une orbe est dans le rayon. Ciel : `Lighting` et `Atmosphere` interpolés selon l'altitude (bleu → noir étoilé). Atterrissage : rendre le contrôle.
  - `Hud.luau` : argent, altimètre vertical avec les couches et la suivante, bouton « LANCE-MOI ! » (maintenir, aussi touche F) avec jauge et zone dorée, bannière de couche, toasts colorés par rareté, panneaux « Collection » (cliquer = poser / vendre un doublon) et « Améliorer », aides de départ (lancer → poser → améliorer). UI construite par code, lisible sur mobile.

### Contraintes
- `--!strict` quand c'est simple, sinon pas de mode. `stylua src` et `selene src` sans erreur, `rojo build` OK.
- Aucun achat Robux, rien de publié.

## Cahier S2+S3 · « niveau top tendances » (décidé par Claude le 15/12, à coder par Codex)
Objectif : le même ressenti et les mêmes boucles que les simulateurs du haut du classement, avec notre univers. Source : skills `roblox-*`, recherche, `ia-gratuites/checklist_top_tendances.md`.

### Ressenti (juice)
1. Charge : la caméra tremble de plus en plus, la jauge pulse, zone dorée qui brille ; relâche PARFAIT = flash doré + texte qui rebondit.
2. Décollage : coup de FOV (70 → 95 puis retour), Trail derrière le joueur (couleur de la couche), particules de lignes de vitesse, onde de choc sur le pad visible par tous.
3. Sommet : ralenti de 0,6 s (vitesse de l'altitude ×0,25), zoom, puis grande **révélation** de la capsule du sommet.
4. Sons : table `Config/Sounds.luau` (ids vides = silence, à remplir plus tard) : charge, whoosh, pièce, capsule, révélation par rareté, couche, atterrissage, achat.
5. Chiffres volants : « +X $ » au-dessus de chaque socle à chaque seconde, « +X $ » sur les orbes de pièces, bulles qui grossissent puis s'effacent.
6. Atterrissage : poussière + petit rebond de caméra ; feu d'artifice si nouvelle trouvaille.

### Révélation de rareté (cœur des jeux d'œufs)
- Plein écran, ≤ 2 s, touchable pour passer : la capsule tremble (plus longtemps si la rareté est haute), éclate en couleur de rareté, nom + rareté + « NOUVEAU ! » si jamais vu, lore dessous (`Config/Lore.luau`, depuis `ia-gratuites/lore.txt`).
- Capsules attrapées en vol : petite carte dans le coin, révélation groupée à l'atterrissage.
- Légendaire et mieux : annonce à tout le serveur (bannière en haut + chat système) ; Cosmique : bannière arc-en-ciel.

### Rétention
- **Récompense quotidienne** sur 7 jours (argent croissant, jour 7 = capsule garantie de la meilleure couche atteinte) ; manquer un jour ne fait pas tout perdre (on reprend au jour atteint, jamais de rattrapage payant).
- **Gains hors ligne** : 50 % du revenu des socles, plafond 2 h, écran « Pendant ton absence : +X $ » au retour.
- **Quêtes du jour** (3, renouvelées à minuit UTC) : faire N lancers, attraper N capsules, atteindre la couche X ; récompense en argent.
- **Saut quantique** (renaissance) débloqué à la Lune : remet Puissance, Aimant, Chance, argent ; garde Carnet, inventaire et socles ; +25 % de revenu permanent par saut ; animation dédiée.
- **Carnet** : grille des 56 par couche, silhouettes pour les non-vus, probabilités de chaque couche affichées, couche complétée = +10 % de revenu des trouvailles de cette couche.
- **Codes** : table serveur, un usage par joueur (code de lancement « DECOLLAGE »).
- Profil v2 avec migration depuis v1 (aucune perte).

### Social et viral
- Classement global d'altitude (OrderedDataStore) sur un grand panneau au hub + classement du serveur.
- Annonces : « X a atteint la Lune pour la première fois », « Record du serveur battu ».
- Les lancers des autres joueurs sont visibles (trail + onde de choc).
- Bouton « Inviter des amis » après un drop Épique ou mieux (SocialService, protégé).

### Mesure
- AnalyticsService : entonnoir d'accueil (arrivée → 1er lancer → 1re capsule → 1re pose → 1re amélioration → Aurore), LogEconomyEvent sur l'argent.

## Cahier S2b · entraînement et planètes visibles (retour de l'utilisateur après test, 15/12, PRIORITAIRE)
### Entraînement (boucle courte « simulateur », dopamine toutes les secondes)
- Nouvelle stat **Force des jambes** (profil `force`). Bouton « ENTRAÎNE-TOI » (tap/clic, aussi touche E) : chaque tap donne `gainParTap = équipement × bonus trampoline × bonus Saut quantique`. Serveur autoritaire, au plus 8 taps/s comptés.
- **Trampoline** dans chaque base : taper en étant dessus = ×2, le personnage rebondit à chaque tap (animation saut).
- **Équipement de saut** (10 paliers achetés avec l'argent, `Config/Gear.luau`) : Baskets (×1), Ressorts (×2), Chaussons à bulles (×4), Bottes-ressort (×8), Bottes fusée (×16), … jusqu'à ×1000 ; coûts croissants calés pour qu'on achète le suivant toutes les 3 à 6 min au début.
- **Effet sur le vol** : sommet × `(1 + 0,35 × ln(1 + force/50))` en plus de la Puissance de la catapulte (Force 1 000 ≈ ×2, Force 100 000 ≈ ×3,7). Afficher sur le pad « Prochain lancer : ~X m » qui monte pendant qu'on s'entraîne.
- Dopamine : « +N 💪 » qui saute à chaque tap, barre de **palier** (Débutant, Sauteur, Kangourou, Catapulte humaine, Fusée, Comète, Étoile…) avec bannière + son à chaque palier franchi, compteur qui roule.
- Entraînement automatique : débloqué gratuitement au 1er Saut quantique (plus tard aussi en pass).
### Planètes visibles et atteignables
- Dès la base, on voit dans le ciel la Lune, la Planète rouge, la planète à Anneaux et la Nébuleuse (côté client, effet de profondeur : chaque planète reste visible même très loin, sa taille apparente grandit à mesure qu'on monte, elle domine l'écran quand on atteint sa couche).
- Quand le sommet atteint la couche d'une planète, on la frôle : la caméra la montre en gros, bannière « TU AS ATTEINT LA LUNE ! », annonce serveur la première fois.
- L'altimètre affiche la planète suivante et le « ~X m » du prochain lancer, pour qu'on voie qu'on s'en rapproche.

## Cahier S4 · combler les P0 du top 30 et se démarquer (décidé par Claude le 15/12)
Source : `docs/recherche/8_mecaniques_top30.md` section 4 et skill `roblox-boucles-progression`. Concurrent direct : Throw An Egg Into Space (on lance un œuf, force entraînée, Lune, pet). **Nous : c'est le joueur qui est lancé, collection par couche, base qui rapporte, lancers en groupe.**
### P0 manquants
1. Entraînement : maintenir le bouton suffit sur mobile (taps auto à la cadence max tant qu'on maintient) ; série de 3 flexions guidée au retour du 1er vol (tutoriel) qui donne un palier ; le saut normal entraîne un peu ; le départ reste possible à tout instant.
2. Force : réétalonner pour que +1 palier se voie (~+5 % de hauteur au 1er palier) et afficher l'effet en mètres avant chaque achat (Puissance, équipement). Vérifier que Puissance + Force ne fait pas sauter plusieurs couches d'un coup.
3. **Fragment de couche** : au premier franchissement de chaque couche pendant un vol, un fragment (argent + petite chance de trouvaille de la couche), une seule fois par couche et par vol, identifiant de vol pour éviter tout double crédit.
4. Révélation : nom, rareté en texte + symbole, NOUVEAU ou doublon, revenu par seconde, couche d'origine.
5. Base : compteur « +X $/s » visible pendant le vol ; si les socles sont pleins, proposer de remplacer le moins rentable en montrant le gain net.
6. **Objectif épinglé unique** selon le blocage (« Encore 2 séries pour atteindre l'Aurore » seulement si le calcul le garantit, sinon « Achète Puissance 3 ») ; 1re découverte d'une trouvaille = un peu de Force en bonus.
7. Flèche au bord de l'écran vers la planète suivante quand elle est hors cadre.
### Se démarquer (P1 choisis maintenant)
8. **Lancer en groupe** : si 2 joueurs ou plus relâchent dans la même fenêtre de 3 s, « LANCER GROUPÉ ! » : chacun gagne +10 % de hauteur par ami (max +30 %) et une jauge de serveur se remplit (à 100 : pluie de capsules pour tous pendant 60 s). Récompense individuelle, pas de vol entre joueurs.
9. **Compagnon d'orbite** : on équipe 1 trouvaille (2 avec le Carnet à 50 %) qui tourne autour du joueur et donne un bonus au choix (Force par tap, rayon d'aimant ou revenu) ; une trouvaille équipée n'est pas posée ; bonus additifs plafonnés, delta affiché avant d'équiper.
10. **Doublons → poussière de couche** ; après 10 doublons d'une même couche, choix d'une trouvaille manquante de cette couche. Paliers du Carnet à 25/50/75/100 % (chance gagnée).
11. Saut quantique : garde Force, Carnet, compagnons et socles ; ne remet que Puissance, Aimant, Chance et argent ; aperçu pertes/gains avant de confirmer.

## Cahier S5 · vol pilotable, plein de pièces et bonus, vols plus longs (retour de l'utilisateur, 15/12, PRIORITAIRE)
1. **Vols plus longs** : montée `8 + 4,5 × ln(1 + sommet/150)` s (≈ 14 s au début, ≈ 30 s en fin de jeu) ; descente en **planeur/parachute pilotable** de 6 à 8 s avec ses propres pièces. Garder le ralenti au sommet.
2. **Pilotage** : couloir latéral élargi (rayon 80), vitesse 60, inclinaison du personnage et de la caméra dans les virages, joystick mobile + ZQSD/flèches ; sensation de vitesse (lignes, FOV) ; bouton **Turbo** court (1 charge par couche) qui accélère le déplacement latéral.
3. **Beaucoup de pièces** : motifs de pièces façon jeu de course (lignes, arcs, spirales, losanges) toutes les ~0,6 s, sur tout le couloir, valeur selon la couche ; aimant qui attire visiblement.
4. **Combo** : pièces attrapées à la suite (moins d'1 s d'écart) → multiplicateur ×1 à ×5 affiché en gros, qui casse si on rate ou si on touche un obstacle.
5. **Bonus dans l'air** (anneaux à traverser) : Aimant géant 5 s, Pièces ×2 8 s, Pluie de capsules (3 capsules apparaissent devant), Super-saut (+8 % de hauteur pour ce vol, accordé par le serveur et prévu dans le plan de vol), Bouclier (ignore un obstacle).
6. **Obstacles légers** selon la couche (oiseaux, nuages d'orage, débris, astéroïdes) : les toucher casse le combo et fait tourner le joueur 0,5 s ; jamais de perte de butin.
7. **Fin de vol** : écran récapitulatif rapide (pièces, meilleur combo, bonus, trouvailles, record) avant de rendre la main.
8. Serveur : le plan de vol contient pièces, anneaux, obstacles et Super-saut ; chaque ramassage validé par fenêtre de temps et distance latérale, par lots pour limiter le réseau, identifiant de vol, plafond de gain par vol. Équilibrage : l'argent des pièces d'un bon vol ≈ 30 à 60 s de revenu des socles.

## Cahier S5b · une atmosphère par palier, frontières bien visibles (retour de l'utilisateur, 15/12, PRIORITAIRE)
L'utilisateur trouve les planètes du ciel moches et inutiles. À la place :
1. **Retirer les planètes flottantes vues depuis le sol.** Une planète n'existe plus que comme décor DANS sa couche (ex. sol de cratères et grosse lune qui remplit l'écran une fois dans la couche Lune).
2. **Chaque couche = une ambiance complète et distincte**, interpolée en douceur à l'intérieur de la couche mais qui change nettement à la frontière : couleur du ciel (Sky/Atmosphere : densité, couleur, halo), brouillard, éclairage (ClockTime, Ambient, ColorCorrection, Bloom), particules propres (Prairie : pollen ; Nuages : brume et nuages qui défilent ; Aurore : rubans néon vert/violet ; Orbite : étoiles et débris ; Lune : poussière grise ; Planète rouge : tempête de sable rouge ; Anneaux : cristaux de glace ; Nébuleuse : nuages roses et étincelles), son d'ambiance (ids vides pour l'instant).
3. **Frontières visibles** : à chaque `startY`, une grande membrane horizontale translucide et lumineuse aux couleurs de la couche suivante, avec son nom ; on la voit depuis le sol comme un plafond qui brille ; la traverser = flash plein écran, whoosh, bannière « NUAGES ! », et la membrane se déchire en particules.
4. **Jauge d'altitude dans la base** : une grande colonne à côté du pad, peinte en bandes de couleur des 8 couches, avec un repère « Record » et un repère « Prochain lancer » qui monte en direct pendant qu'on s'entraîne. On voit au sol qu'on s'approche de la couche suivante.
5. L'altimètre du HUD reprend les mêmes couleurs de bandes.

## Cahier S5c · destinations et transitions spectaculaires (vision de l'utilisateur, 15/12, à faire avec S5b)
« Tu sautes, tu décolles dans l'espace avec des transitions stylées, tu dépasses une planète, tu atterris dessus, une créature tombe, puis la planète suivante… » Noms fictifs qui donnent envie (pas forcément de vraies planètes).
1. **Nouveaux noms des couches** (garder les ids) : 1 Prairie Pétillante · 2 Mer de Nuages · 3 Voile Aurore · 4 Station Orbitale · 5 Lune Guimauve · 6 Planète Braise · 7 Glacia aux Anneaux · 8 Nébuleuse Bonbon. Mettre à jour Layers, HUD, bannières, Carnet.
2. **Chaque vol se termine sur la destination la plus haute atteinte** : au lieu de redescendre direct à la base, le joueur dépasse la planète/île de sa couche de sommet, plonge et **atterrit dessus** (île-nuage, plateforme aurore, station spatiale, surface de lune guimauve, sol de braise, banquise à anneaux, île de nébuleuse). Chaque destination est un petit décor soigné à part, placé à son altitude.
3. **La créature tombe** : à l'atterrissage, la capsule du sommet tombe du ciel avec un impact (onde, poussière, tremblement), s'ouvre et la créature sort (= la révélation). Le joueur la ramasse en marchant dessus ou en touchant le bouton.
4. **Retour** : après la révélation, une fusée/portail ramène à la base en 2 s (transition), ou bouton « Rentrer » ; ne jamais bloquer plus de 8 s.
5. **Transitions entre couches** : chaque frontière a son effet propre : traversée de nuages en plein écran, rideau d'aurore, **saut en hyperespace** (étirement des étoiles) en entrant à la Station Orbitale, vortex rose pour la Nébuleuse. Caméra qui tourne légèrement, son, bannière avec le nom.
6. Serveur : le plan de vol inclut la phase destination (durée fixe) ; la capsule du sommet reste tirée et créditée par le serveur ; le ramassage au sol n'est qu'un effet visuel (aucun gain ne dépend du client).

## Cahier S8 · vol HORIZONTAL, court et simple (retour de l'utilisateur après avoir joué, 15/12 soir, PRIORITAIRE)
L'utilisateur trouve le vol vertical trop long et les contrôles trop durs à comprendre.
1. **Décollage = animation** (~1,5 s, non jouable) : le perso saute du pad, traverse les nuages en plein écran ; les Nuages ne sont plus une étape à jouer.
2. **Puis la caméra bascule en vue de côté** : le perso file à l'HORIZONTALE, vite, de gauche à droite ; on voit les couches/planètes défiler EN DESSOUS (Lune, Planète Braise, Glacia, Nébuleuse) en parallaxe.
3. **Contrôle ultra simple** : seulement monter/descendre un peu (glisser le doigt, ZS/flèches, ou maintenir l'écran = monter) pour attraper pièces, anneaux et capsules ; rien d'autre. Vol total 10 à 15 s max.
4. **La destination dépend de la puissance totale** (Force × catapulte), par paliers lisibles affichés sur le pad : ex. < 2 000 Prairie/Nuages, 2 000–5 000 Aurore, 5 000–10 000 Station Orbitale, 10 000–20 000 **Lune**, 20 000–40 000 **Planète Braise**, etc. (calibrer avec l'économie). En fin de vol, le perso plonge et **atterrit sur la planète de son palier** (destinations S5c réutilisées), la créature tombe, retour base.
5. Garder : serveur autoritaire (plan de vol, ramassages validés), combo, bonus, récap, révélation. Retirer ce qui ne sert plus (couloir vertical, Turbo si inutile).
6. Corrections vues au test du 15/12 : créature chibi qui rend comme une grosse boule (vérifier `Creatures.build` en jeu), couleur du socle par rareté inactive (`Plots.exhibit`), bouton Boutique caché par la liste des joueurs (le déplacer), vérifier l'atterrissage sur destination.

## État au 15/12/2026, 21 h (à reprendre dans une session neuve)

- master : règle n°1, bloc « Objectif viral », Graphify (`graphify-out/`, local, `graphify update .`), OmniRoute (`delegue.py --omni`, clé dans `.env`).
- **PR #3 `s8-vol-horizontal`** (vol horizontal, faite par l'utilisateur) : fusionnable, sans secret, ne touche ni Creatures, ni Plots, ni ShopUi. À fusionner quand l'utilisateur dit oui, puis tester en jeu.
- **Branche `s8b-corrections`** : Creatures.luau réécrit par Claude Sonnet via OmniRoute (ovales en SpecialMesh, tout ancré), stylua/selene/build OK, **pas testé en jeu**.
- Reste à faire (via OmniRoute, une demande par fichier car la réponse se coupe au-delà d'un fichier) :
  1. Plots.luau : couleur de rareté du socle visible quand une créature est posée, neutre quand vide (le slot naît Transparency 1 dans World.luau).
  2. ShopUi.luau : bouton Boutique à gauche à mi-hauteur (il est caché par la liste des joueurs).
  3. Tester en jeu : créature lisible, socle coloré, Boutique visible, atterrissage sur la bonne planète selon la puissance.
- Missions IA gratuites prêtes dans `docs/jeux/lance-moi/ia-gratuites/s8/` (planètes et seuils, textes UI FR/EN, événements et codes, page du jeu, miniatures, TikTok, publication, specs des 3 étapes suivantes).
- Codex : quota rétabli vers minuit, aucune tâche en attente (tâche auto annulée).

## État S8 (Claude, 15/12, session cloud sans Studio)
- **Fait** : décollage animé 2,5 s (saut, traversée des nuages avec flash et traînée), puis vol de côté vers la droite, commande haut/bas seule (Z/W/S, flèches, stick/glisser mobile). Vol total 9 s (Mer de Nuages) à 15 s (Nébuleuse). Planètes passées en parallaxe sous le couloir, la suivante affichée au loin avec son seuil.
- **Destination serveur** : puissance = 10 × `Flight.apogee` (Force × catapulte × qualité) × bonus de groupe. Seuils = `Layers[i].startY × 10` sur les couches `land = true` : < 10 000 Mer de Nuages, 10 000 Lune, 20 000 Braise, 40 000 Glacia, 80 000 Nébuleuse. Aurore et Station restent des atmosphères de fond.
- **Retiré** : Turbo, Super-saut, couloir vertical, planeur. Le serveur valide une seule hauteur (|h| ≤ 36, vitesse ≤ 50/s).
- **Pas fait** : seuils affichés sur le pad, corrections du point 6 du cahier S8 (créature boule, socle, bouton Boutique).
