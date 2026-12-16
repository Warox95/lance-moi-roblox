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
- 5 stades : Terrain du quartier, Stade de ville, Stade national, Stade mondial, Stade des Légendes.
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
