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
