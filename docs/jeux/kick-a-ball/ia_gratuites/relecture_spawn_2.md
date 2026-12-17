[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code concernant l'apparition, le déplacement et la visibilité des footballeurs :

### 1. Incohérence de la largeur du couloir (`halfWidth`)
*   **Fichiers :** `KickABall/src/client/Roamers.luau` (ligne 45) et `KickABall/src/server/Roamers.luau` (ligne 228).
*   **Problème :** La variable `halfWidth` est calculée indépendamment sur le client et le serveur en lisant l'attribut `Width` du `Workspace.Track`. Si l'attribut est absent ou diffère (latence de réplication), le client peut considérer un footballeur comme étant "dans le mur" (`inWall`) alors qu'il est sur la piste, le rendant invisible.
*   **Correction :** Publier la valeur `halfWidth` dans un `Attribute` sur `ReplicatedStorage` lors du démarrage du serveur pour garantir que les deux côtés utilisent exactement la même valeur.

### 2. Dépendance fragile à `ROOT_HEIGHT`
*   **Fichier :** `KickABall/src/client/Roamers.luau` (lignes 68, 110, 135).
*   **Problème :** Le calcul de la hauteur (`ROOT_HEIGHT * scale`) repose sur une constante importée de `FootballerModel`. Si le modèle du footballeur possède un pivot différent ou si `ROOT_HEIGHT` n'est pas synchronisé avec la taille réelle du rig généré, les footballeurs apparaîtront soit enfoncés dans le sol, soit flottants.
*   **Correction :** Ajouter une vérification de la taille réelle du modèle (`model:GetExtentsSize().Y`) ou s'assurer que `FootballerModel.build` retourne un offset de hauteur précis basé sur le rig spécifique.

### 3. Risque de crash par module absent
*   **Fichier :** `KickABall/src/client/Roamers.luau` (ligne 10).
*   **Problème :** Le script exige `FootballerModel` dès le chargement. Si le module est manquant ou échoue à se charger, le script s'arrête silencieusement ou génère une erreur critique lors de l'accès à `FootballerModel.ROOT_HEIGHT`.
*   **Correction :** Utiliser `assert(FootballerModel, "Module FootballerModel manquant")` ou un `pcall` lors du `require` pour gérer l'absence du module.

### 4. Seuil de visibilité (`inWall`) trop restrictif
*   **Fichier :** `KickABall/src/client/Roamers.luau` (ligne 89).
*   **Problème :** La condition `inWall = math.abs(x) > halfWidth - 0.5` utilise une marge fixe de `0.5`. Si la profondeur du tunnel (`DEPTH` dans le serveur, ligne 22) est modifiée ou si la précision de la position `x` est altérée par l'interpolation, le footballeur peut rester invisible alors qu'il est censé être sorti du tunnel.
*   **Correction :** Utiliser une constante partagée `TUNNEL_DEPTH` (définie dans `Roam.luau`) au lieu de la valeur codée en dur `0.5` dans le client.

### 5. Absence de vérification sur `FootballerModel.Rig`
*   **Fichier :** `KickABall/src/client/Roamers.luau` (ligne 53).
*   **Problème :** `FootballerModel.build` est appelé sans vérifier si le rig retourné est valide. Si le modèle est corrompu ou incomplet, `rig.root` sera `nil`, provoquant une erreur lors de l'assignation de la `CFrame` aux lignes 68, 110 ou 135.
*   **Correction :** Ajouter une vérification : `if not rig or not rig.root then return nil end` après l'appel à `build`.

***

*Note : Les informations concernant les modules manquants ou les erreurs de calcul de hauteur sont basées sur la logique de dépendance présente dans le code fourni.*
