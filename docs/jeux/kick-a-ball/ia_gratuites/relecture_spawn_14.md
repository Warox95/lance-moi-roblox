[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code fourni concernant l'apparition, le déplacement et l'affichage des footballeurs :

### 1. Modèles invisibles (Sortie de tunnel)
*   **Fichier :** `KickABall/src/client/Roamers.luau`
*   **Ligne :** 105
*   **Problème :** La condition `inWall = math.abs(x) > halfWidth - 0.5` force l'invisibilité si le footballeur est trop proche du bord du couloir. Si `halfWidth` est mal synchronisé entre le serveur et le client (via l'attribut `Width` du `Track`), le modèle peut rester invisible indéfiniment.
*   **Correction :** Vérifier que `halfWidth` est correctement mis à jour dans `Roamers.start()` (ligne 245) et ajouter une marge de sécurité plus large ou une vérification de `model.Parent` pour forcer l'affichage si le modèle est bloqué en état `hidden`.

### 2. Hauteur incorrecte (Flottement ou enfoncement)
*   **Fichier :** `KickABall/src/client/Roamers.luau`
*   **Ligne :** 151
*   **Problème :** Le calcul de la position verticale `ROOT_HEIGHT * s + lift` dépend de `ROOT_HEIGHT` (défini dans `FootballerModel`) et de `lift` (animation). Si `ROOT_HEIGHT` ne correspond pas à la taille réelle du rig généré par `FootballerModel.build`, le modèle flottera au-dessus du sol ou sera enfoncé.
*   **Correction :** S'assurer que `ROOT_HEIGHT` est dynamiquement ajusté à la taille du modèle (`rig.root.Size.Y`) plutôt qu'une constante fixe, ou ajuster le pivot du modèle dans `FootballerModel`.

### 3. Disparition prématurée (Distance de rendu)
*   **Fichier :** `KickABall/src/client/Roamers.luau`
*   **Ligne :** 113
*   **Problème :** La constante `HIDE_RANGE = 1400` est utilisée pour retirer le modèle du rendu. Si la caméra est placée de manière à ce que le footballeur soit à une distance supérieure à 1400 studs, il disparaît brutalement.
*   **Correction :** Augmenter `HIDE_RANGE` ou implémenter un fondu (transparence) au lieu de supprimer le `Parent` du modèle pour éviter une disparition visuelle abrupte.

### 4. Erreur de calcul de trajectoire (Sortie de tunnel)
*   **Fichier :** `KickABall/src/server/Roamers.luau`
*   **Ligne :** 102
*   **Problème :** Le calcul de `x1` utilise `math.max(5, halfWidth - SIDE_MARGIN - 6)`. Si `halfWidth` est petit (stade étroit), le résultat peut être négatif ou incohérent, provoquant une erreur de positionnement lors de la création du segment.
*   **Correction :** Ajouter une vérification `math.max(0, ...)` pour garantir que la position latérale `x1` reste toujours dans les limites valides du couloir.

### 5. Modules absents ou échecs de chargement
*   **Fichier :** `KickABall/src/client/Roamers.luau`
*   **Ligne :** 10-13
*   **Problème :** Le script dépend de `Fx`, `ShotZone` et `Supporters`. Si l'un de ces modules échoue à charger ou est supprimé, le script `Roamers.luau` plantera silencieusement (ou générera des erreurs `attempt to index nil`).
*   **Correction :** Ajouter des vérifications `if not Module then warn(...)` après chaque `require()` pour identifier quel module est manquant.

### 6. Désynchronisation de la base de temps
*   **Fichier :** `KickABall/src/client/Roamers.luau`
*   **Ligne :** 252
*   **Problème :** `base` est récupéré via `folder:GetAttribute("Base")`. Si le client rejoint la partie après que le serveur a publié le premier segment, la valeur `base` peut être décalée, rendant le calcul `now = Workspace:GetServerTimeNow() - base` erroné.
*   **Correction :** Utiliser `task.wait()` ou un signal de synchronisation pour s'assurer que le client possède la valeur `base` exacte avant de commencer l'animation des `Roamers`.
