[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code concernant l'apparition, le déplacement et l'affichage des footballeurs :

### 1. Incohérence de visibilité (Mur vs Tunnel)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 124
*   **Problème :** La condition `inWall = math.abs(x) > halfWidth - 0.5` définit l'invisibilité côté client. Cependant, le serveur définit la position de départ/fin dans le tunnel avec `DEPTH = 3` (soit `halfWidth + 3`) dans `KickABall/src/server/Roamers.luau` (ligne 86).
*   **Correction :** La marge de 0.5 est trop étroite par rapport à la profondeur de 3 utilisée par le serveur. Il faut synchroniser cette valeur (ex: `halfWidth + 1`) pour éviter que le modèle ne soit rendu alors qu'il est censé être caché dans le mur.

### 2. Décalage de hauteur (Sol vs Modèle)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 140 et 167
*   **Problème :** Le calcul de la position verticale utilise `ROOT_HEIGHT * scale`. Si le pivot du modèle (`FootballerModel`) n'est pas parfaitement aligné avec la base des pieds, le footballeur flottera ou s'enfoncera dans le sol. De plus, `worldAt` (ligne 45) soustrait déjà `ShotZone.dropAtAlong(along)`.
*   **Correction :** Vérifier si `ROOT_HEIGHT` inclut le décalage du pivot. Si le modèle est construit dynamiquement, s'assurer que `rig.root` est positionné par rapport au sol réel (`y=0`) et non par rapport au centre du modèle.

### 3. Risque de crash sur modules absents
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 10
*   **Problème :** Le module `Fx` est requis sans vérification. Si `Fx` échoue à charger ou est manquant, le script client s'arrête totalement, rendant tous les promeneurs invisibles.
*   **Correction :** Ajouter une vérification `if not Fx then warn("Module Fx manquant") return end` après le `require`.

### 4. Désynchronisation de la base temporelle
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 218
*   **Problème :** `base` est initialisé via `folder:GetAttribute("Base")`. Si le client rejoint la partie après que le serveur a déjà publié des segments, le calcul `now = Workspace:GetServerTimeNow() - base` peut produire des valeurs négatives ou erronées pour `Roam.at`.
*   **Correction :** Ajouter une sécurité dans `Roam.at` pour gérer les temps négatifs ou forcer une mise à jour de la position dès la réception du premier segment.

### 5. Erreur de calcul de trajectoire (Tir visé)
*   **Fichier :** `KickABall/src/server/Roamers.luau`, ligne 173
*   **Problème :** La boucle de prédiction `for _ = 1, 2 do` utilise `Roam.flightTime` basé sur `math.max(0, along)`. Si `along` est négatif (début de zone), le temps de vol est calculé sur une valeur erronée.
*   **Correction :** Utiliser `math.abs(along)` ou une valeur absolue de distance pour le calcul du temps de vol afin d'éviter des comportements imprévisibles lors des tirs en début de zone.

***

*Note : Les autres modules (Supporters, Rarities, etc.) n'ont pas été trouvés dans les fichiers fournis, donc aucune erreur n'a pu être relevée pour eux.*
