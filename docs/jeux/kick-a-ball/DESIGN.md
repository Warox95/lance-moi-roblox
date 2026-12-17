# PRD : Kick a Ball As Far As You Can (MVP, 16/12/2026)
Rêve du joueur : « Je veux shooter si loin que je recrute les plus grandes stars du foot. » Verbes : **frapper → recruter → améliorer**.
Format : jeu viral Roblox, standards du top. Applique docs/LECONS.md (1re minute, monétisation, serveur). Visuel : STYLE.md.

## 1. Objectif
200-300 joueurs simultanés. Mesures internes : 1re frappe < 10 s, session moyenne > 12 min, J1 > 20 %.

## 2. Boucle (MVP)
1. **Frapper** : maintenir → jauge verticale qui monte/descend → relâcher. PERFECT ×1,5 / BIEN ×1,0 / RATÉ ×0,6. Animation de frappe, ballon qui file sur la piste droite, caméra qui suit, distance en grand. Vol 3-6 s.
2. **Distance** (serveur) = Puissance × multiplicateur Crampons × multiplicateur timing × aléa 0,9-1,1. Mètres = studs / 3 (une seule conversion).
3. **Recruter** : à l'atterrissage, 1 footballeur garanti tiré dans la table du stade atteint (5 stades, seuils dans STYLE.md). Carte de découverte (NOUVEAU / DOUBLON).
4. **Base** : stade-parcelle 12 socles (3×4). Nouveau footballeur posé automatiquement sur le 1er socle libre (flèche à la 1re fois). Doublon = +1 niveau du footballeur déjà possédé (+25 % de $/s). Base pleine + nouveau = carte « Remplacer le plus faible ? » ou garder en réserve (Collection, 50 places).
5. **Argent** : chaque footballeur rapporte X $/s (selon rareté × niveau), crédité par le serveur chaque seconde.
6. **Améliorer** : (a) Puissance : +1 par frappe + plot d'entraînement (rester dessus = +Puissance/s, AFK possible) ; (b) Crampons : 8 paliers achetés en $, multiplicateur affiché avant achat (« +120 m »).
7. **Collection** : carnet de tous les footballeurs (silhouettes noires tant que pas trouvés, stade d'origine indiqué).

## 3. Contenu MVP
- 30 footballeurs, 8 raretés (STYLE.md). Common/Uncommon inventés ; Rare+ = stars parodiques (nom légèrement changé, look reconnaissable). Mythic/Diamond/Secret = légendes parodiques.
- 5 ligues inventées : Ligue de quartier, Championnat régional, Ligue nationale, Coupe continentale, Ligue des Légendes (voir §9).
- 8 crampons, 3 ballons cosmétiques plus tard.
- Langues : anglais d'abord + français (table Text).

## 4. Hors MVP (fast-follow, dans l'ordre)
Rebirth (×$ permanent), gains hors ligne (50 %, 2 h max), classement global du record, mutations (Gold/Diamond), quêtes du jour, pass 2x Cash + packs d'argent à contenu fixe, événement météo, « Chance xN » (multiplicateur GRATUIT gagné en jouant : série de PERFECT, quête du jour, événement ; augmente la rareté tirée ; jamais vendu en Robux au lancement, sinon probabilités exactes affichées + ArePaidRandomItemsRestricted ; visuel STYLE §03).

## 5. Règles techniques
Serveur autoritaire : le client envoie seulement la valeur de jauge (0-1, bornée) ; cooldown serveur ≥ durée du vol ; tirage, argent, niveaux, achats côté serveur. DataStore UpdateAsync + BindToClose, session lock. Aucun hasard payant. Réutiliser de Lance-moi UNIQUEMENT la logique invisible (sauvegarde, raretés, argent, boutique) ; tout le visuel est refait selon STYLE.md.

## 6. Fini quand (MVP)
Un novice sur téléphone : frappe en < 10 s, voit un footballeur sur sa base à 30 s, achète des crampons à 60 s, atteint le Stade national en ~15 min, revient le lendemain avec son argent sauvegardé.

## 7. Segment et proposition de valeur (ajout create-prd, 16/12)
- **Qui** : joueurs Roblox 9-15 ans fans de foot, souvent sur téléphone, sessions courtes.
- **Pourquoi** : se sentir fort (« plus loin ») et posséder les stars qu'ils connaissent.
- **Avant** : Kick for Footballers (même boucle, footballeurs génériques) ou simulateurs de foot lents.
- **Comment** : une frappe en 1 geste, une star parodique reconnaissable garantie à chaque frappe, une base qui rapporte.
- **Après** : un stade rempli de « leurs » stars et un record à battre devant les amis.
- **Alternatives** : Kick for Footballers ; on gagne par les stars reconnaissables + stades à paliers + 1re minute plus rapide.
Hypothèse (non prouvée) : les stars parodiques font mieux cliquer que des inventés (test miniatures, PREMORTEM §4.2).

## 8. Note /100 (retour Test 1, 16/12)
Chaque footballeur a une note globale /100 et 6 stats, calculées depuis sa rareté (fourchette par rareté) et son niveau (+1 par niveau, max 99). La note est affichée partout (socle, révélation, Collection) ; le $/s reste calculé par Economy.

## 9. Ligues (retour utilisateur E1)
Le tunnel traverse cinq compétitions de football inventées, sans pays, nom de club ni logo officiel : **Ligue de quartier / Neighborhood League** (0 m, vert), **Championnat régional / Regional Championship** (100 m, sauge), **Ligue nationale / National League** (500 m, ocre), **Coupe continentale / Continental Cup** (2 000 m, sarcelle), **Ligue des Légendes / Legends League** (10 000 m, mauve). Chaque entrée possède une arche nommée en FR/EN et un mini-stade à gradins aux couleurs de sa ligue. Les seuils, identifiants et tables de recrutement restent identiques.
Le retour E1 remplace les anciennes dimensions et couleurs : six parcelles de 28 × 32 studs en deux rangées de trois, tunnel de 52 studs et murs de 22, damier doux #5CB83F / #52A838, décor et montagnes rapprochés. Éclairage unique dans default.project.json, saturation +0,02, contraste +0,03, aucun Bloom.

## 10. Entraînement et ballons (G1, demande utilisateur : « changer de ballon, s'entraîner à la puissance »)
- **Entraînement** : rester sur le plot orange (TrainingPad) donne +Puissance chaque seconde, rythme serveur `Economy.trainingRate` = 1 + 1 par 50 de Puissance, plafonné à 10/s. Le client montre un panneau (barre de 1 s, « +N Puissance » qui monte, total gagné, étincelles sur le plot) et une pastille flottante au-dessus du plot. Le serveur ne publie que des attributs (IsTraining, TrainingRate, TrainingProgress, TrainingGained).
- **Ballons** (Config/Balls.luau, textes FR/EN dedans) : Classique (gratuit, ×1,00), Ballon de rue (500 $, ×1,10), Néon (6 000 $, ×1,25), Doré (70 000 $, ×1,50), Comète (800 000 $, ×1,80). Achat en $ du jeu uniquement, aucun Robux, aucun hasard. Le bonus multiplie la distance (`Economy.distance`, 4e paramètre). Acheter équipe aussitôt ; le bouton « Ballons » (colonne gauche) ouvre le menu de 5 cartes. Le ballon équipé est celui qui vole (couleur, matière, traînée).
- **Sauvegarde** : profil v2 (`ball`, `balls`). Un profil v1 est réparé vers v2 au chargement (argent, Puissance, footballeurs gardés, ballon 1). Achat et équipement validés par le serveur (Shop.ballAction, Remotes/BallAction).

## 9. Zones du tunnel = pays, classés par force (utilisateur, 16/12) — remplace les « ligues inventées » et les noms de stades
Z1 Malte · Luxembourg · Chypre ; Z2 Belgique · Pays-Bas ; Z3 Allemagne · Italie ; Z4 Espagne · Angleterre ; Z5 France · Brésil · Portugal · Argentine (icônes et légendes).
6 footballeurs par zone, issus de ces pays. Noms = vrai nom avec UNE lettre changée (Ronaldu, Messy), look reconnaissable, maillot aux couleurs nationales sans emblème. Jamais de logo, écusson, photo ni nom officiel de compétition. Tous les noms dans Footballers.luau (renommage rapide si signalement ; risque de modération/droits assumé par l utilisateur).
HUD : drapeau stylisé simple + nom de la zone + progression.

## 11. Durée de jeu (Z1, 17/12 — demande joueur : « beaucoup plus long, courbe lente, sensation d'avancer »)
**15 zones, un pays chacune** (Config/Stadiums, remplace le découpage 5 zones du §9) : 1 Malte · 2 Luxembourg · 3 Chypre · 4 Suisse · 5 Croatie · 6 Belgique · 7 Pays-Bas · 8 Italie · 9 Allemagne · 10 Espagne · 11 Angleterre · 12 France · 13 Portugal · 14 Argentine · 15 Brésil. 3 footballeurs par pays (45). Seuils (m) : 0, 110, 200, 375, 550, 925, 1 250, 1 950, 2 550, 4 000, 5 050, 8 100, 10 100, 16 200, 19 900 (piste : 24 000 m).
**Leviers** (shared/Economy) : portée = 45 m × (élan/90)^0,72 × ballon (la Puissance grimpe jusqu'à ~72 000, la distance reste dans la piste) ; cage d'entraînement 15 niveaux, plafond = niveau + 1 Puissance/s (2 → 16/s), prix 300 $ → 4,6 M$ (×2,1) ; 8 ballons ×1 → ×3,6 à 400 $ → 6,5 M$, un tous les 2 pays.
**Hypothèses de l'estimation** (calcul à la main, à valider en test) : jeu actif moitié entraînement / moitié frappes (~3 frappes/min), une cage par pays, revenu ×2 environ par zone (10 $/s fin Z1 → ~8 000 $/s fin Z14).

| Zone | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Minutes dans la zone | 3 | 4 | 5 | 6 | 7 | 8 | 10 | 12 | 15 | 18 | 22 | 27 | 33 | 40 | 60-90 |
| Arrivée (min) | 0 | 3 | 7 | 12 | 18 | 25 | 33 | 43 | 55 | 70 | 88 | 110 | 137 | 170 | 210 |

Total ≈ **4 h 30 à 5 h** (zone 15 = collection : Secret 3 %, Diamond 12 %, niveaux). Joueur « tout entraînement » ≈ 2 h 30-3 h ; joueur lent ≈ 6 h. Un nouveau pays toutes les 3 à 40 min : la sensation d'avancer reste, l'écart s'allonge doucement.

## 12. Dés (D1, 17/12 — réf. vidéo f_029-f_031 « Chance x48 », f_035 « [1 dans 3] »)
**100 % GRATUIT** : gagné à chaque tir, jamais vendu (ni Robux, ni $ du jeu). Corrige `ia_gratuites/design_des_ballon.md` (pas de tables) : valeurs ci-dessous, dans `shared/Config/Dice.luau`.
1. **Ballon posé** : après un tir qui recrute (nouveau ou doublon), le ballon se pose et peut **grandir** : niv. 1 → 2 (1/2), 2 → 3 (1/3), 3 → 4 (1/4). Chance d'atteindre chaque niveau affichée : **1/2, 1/6, 1/24**.
2. **Un dé par niveau** (1 à 4 dés, faces 1-6). **Chance ×N = produit des faces** (4 dés : ×1 à ×1 296).
3. **Mutation** du footballeur recruté, un seul tirage, de la plus rare à la plus commune. Chance de base × N, plafonnée (total ≤ 100 %) :

| Mutation | Base | Bonus $/s |
|---|---|---|
| Or | 1/40 | ×2 |
| Arc-en-ciel | 1/400 | ×5 |
| Diamant | 1/4 000 | ×10 |
| Grosse Tête (parodique) | 1/40 000 | ×25 |

Ex. Chance ×6 : Or 3/20, Arc-en-ciel 3/200… Les fractions **exactes** de CE tirage sont affichées avant le résultat.
4. Une mutation ne remplace que plus faible qu'elle (on garde la meilleure). Base pleine (pas de recrue) : pas de dés.
5. **Serveur** (`server/Dice.luau`, `Random`) : croissance, faces, mutation ; sauvegarde `profile.mutations[id]` (PlayerData, UpdateAsync), $/s × bonus (Base). Le client ne fait qu'afficher (`client/DiceReveal.luau`) : ballon qui grossit, « [1/2] », dés qui tournent (`dice_roll_spin`), « Chance ×N », chances, puis révélation de la mutation (son `mutation_*`). Un tap accélère.
