[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code fourni concernant l'apparition, le déplacement et l'affichage des footballeurs :

### 1. Modèles invisibles (Désynchronisation de la largeur)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 144
*   **Problème :** Le calcul `inWall = math.abs(x) > halfWidth - 0.5` dépend de `halfWidth`. Si la valeur de `halfWidth` n'est pas identique entre le serveur et le client (ou si le `Track` n'est pas encore chargé au moment de l'initialisation), le client peut considérer que le footballeur est "dans le mur" alors qu'il est sur la piste, le rendant invisible.
*   **Correction :** Forcer la synchronisation de `halfWidth` via un `Attribute` sur le dossier `Roamers` ou un `RemoteEvent` plutôt que de lire `Workspace.Track` localement, qui peut être instable au chargement.

### 2. Modèles invisibles (Échec de construction du Rig)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 70
*   **Problème :** `FootballerModel.build` est appelé sans vérification de succès. Si le module `FootballerModel` échoue à générer le modèle (ex: assets manquants), `rig` sera nul ou invalide, provoquant une erreur silencieuse ou un modèle vide.
*   **Correction :** Ajouter une vérification : `local rig = FootballerModel.build(...) if not rig then return nil end`.

### 3. Hauteurs (Décalage au sol)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 43
*   **Problème :** La fonction `worldAt` soustrait `ShotZone.dropAtAlong(along)`. Si la topographie du sol (fosse) est complexe ou si `ROOT_HEIGHT` ne correspond pas exactement à la taille du modèle généré par `FootballerModel`, les pieds des footballeurs s'enfonceront dans le sol ou flotteront.
*   **Correction :** Vérifier que `ROOT_HEIGHT` est bien calculé dynamiquement en fonction de la taille réelle du modèle (`model:GetExtentsSize().Y`) plutôt que d'utiliser une constante globale.

### 4. Apparition (Tunnel trop profond)
*   **Fichier :** `KickABall/src/server/Roamers.luau`, ligne 104
*   **Problème :** La constante `DEPTH = 3` définit la profondeur dans le mur. Si le mur du tunnel est plus fin que 3 studs, le footballeur est techniquement "hors de la map" ou dans une zone de collision non prévue, ce qui peut causer des problèmes de rendu ou de physique.
*   **Correction :** Ajuster `DEPTH` pour qu'il soit inférieur à l'épaisseur réelle des murs du stade.

### 5. Modules absents (Rareté invalide)
*   **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 58
*   **Problème :** Si `Rarities.byId[f.rarity]` est nul (ex: mise à jour de config non propagée), la fonction `addView` retourne `nil` sans prévenir. Le footballeur ne sera jamais affiché.
*   **Correction :** Ajouter un log d'erreur ou un fallback vers une rareté par défaut (ex: "Common") si la rareté est introuvable.

---
*Note : Si un bug spécifique n'est pas listé ici, il est considéré comme "pas trouvé" dans le code fourni.*
