[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables concernant l'apparition, le déplacement, la visibilité et les hauteurs des footballeurs, identifiés dans le code fourni :

### 1. Modèles invisibles
*   **Fichier :** `KickABall/src/client/Roamers.luau`, lignes 87-95 (`onAdded`)
    *   **Cause probable :** Si l'attribut `"F"` (ID du footballeur) ou l'attribut `"Seg"` (segment de marche) est absent ou invalide sur l'enfant du dossier `ReplicatedStorage.Roamers`, la fonction fait un `return` prématuré. Le modèle ne sera pas créé et restera introuvable/invisible.
    *   **Correction :** S'assurer que le serveur publie toujours correctement les attributs `"F"` et `"Seg"` avant d'ajouter l'enfant dans le dossier.
*   **Fichier :** `KickABall/src/client/Roamers.luau`, lignes 155-167 (`animate`)
    *   **Cause probable :** Un promeneur est rendu explicitement invisible (`v.model.Parent = nil`) tant qu'il est considéré dans le mur (`inWall = math.abs(x) > halfWidth - 0.5`) ou si la distance dépasse `HIDE_RANGE` (1400 studs). Si le calcul de `halfWidth` est erroné, le modèle peut rester bloqué dans l'état invisible.

### 2. Modules absents
*   **Fichiers :** 
    *   `KickABall/src/client/Roamers.luau`, lignes 13-19
    *   `KickABall/src/server/Roamers.luau`, lignes 7-10
    *   **Cause probable :** Les appels direct à `require(...)` pour des modules comme `Footballers`, `Rarities`, `Roam`, `FootballerModel`, `Fx`, `ShotZone`, `Supporters`, `RoamRarities` ou `Stadiums` provoqueront une erreur critique de script si l'un de ces modules est absent de `ReplicatedStorage` ou de `ServerScriptService`/chemins parents. 
    *   **Correction :** Pas trouvé de gestion de repli (fallback) dans le code en cas d'absence de module ; les chemins de require doivent impérativement pointer vers des objets existants.

### 3. Hauteurs et Désynchronisation des dimensions (Hauteurs / Positions Y / Latérales)
*   **Fichiers :** 
    *   `KickABall/src/client/Roamers.luau`, ligne 44 (`halfWidth = 36`)
    *   `KickABall/src/server/Roamers.luau`, ligne 44 (`halfWidth = 22`)
    *   **Cause probable :** Désynchronisation de la largeur du couloir. Si l'instance `Track` dans le Workspace n'a pas d'attribut `"Width"`, le client initialise `halfWidth` à **36** tandis que le serveur l'initialise à **22**. Cela entraîne un décalage majeur entre la position calculée par le serveur et son affichage par le client (notamment pour le test `inWall` et les limites de pistes), ce qui peut fausser les hauteurs basées sur la position latérale ou faire apparaître/disparaitre les footballeurs au mauvais endroit.
    *   **Correction :** Uniformiser la valeur par défaut de `halfWidth` entre le client et le serveur, ou s'assurer que l'attribut `Width` de `Track` est toujours présent.
*   **Fichier :** `KickABall/src/client/Roamers.luau`, lignes 53-56 (`worldAt`)
    *   **Cause probable :** La hauteur verticale utilise `- Vector3.new(0, ShotZone.dropAtAlong(along), 0)`. Si la fonction `ShotZone.dropAtAlong` renvoie une valeur erronée pour un `along` donné, le footballeur s'enfoncera dans le sol ou lévitera au-dessus de la fosse.
