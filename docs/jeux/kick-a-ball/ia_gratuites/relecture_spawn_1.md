[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables concernant l'apparition, le déplacement, les hauteurs et les modules d'après les fichiers fournis :

*   **Modèles invisibles (Désynchronisation de la largeur du couloir) :**
    *   **Fichier :** `KickABall/src/client/Roamers.luau:46` et `KickABall/src/server/Roamers.luau:42`
    *   **Description :** La valeur par défaut de `halfWidth` diffère entre le serveur (`22`) et le client (`36`) avant d'être éventuellement mise à jour par l'attribut `Width` de `Workspace.Track`. Si l'attribut du `Track` met du temps à se charger ou est absent, le test `inWall = math.abs(x) > halfWidth - 0.5` (client, ligne 138) se basera sur des repères incohérents avec le serveur, risquant de garder les modèles invisibles (`v.model.Parent = nil`) au mauvais endroit ou au mauvais moment.
    *   **Correction :** Harmoniser la valeur par défaut de `halfWidth` entre le client et le serveur, ou s'assurer que l'attribut `Width` de `Track` est impérativement présent dès le démarrage.

*   **Hauteurs (Incohérence d'appel de fonction pour le calcul du dénivelé de la fosse) :**
    *   **Fichier :** `KickABall/src/server/Roamers.luau:238` (comparé à `KickABall/src/client/Roamers.luau:54`)
    *   **Description :** Sur le serveur, la fonction `ShotZone.dropAt(landing)` est appelée en lui passant directement un `Vector3` (`landing`), alors que sur le client (ligne 54), on utilise `ShotZone.dropAtAlong(along)` avec une valeur numérique (`along`). Si `ShotZone.dropAt` attend un nombre (comme `dropAtAlong`), cela provoquera une erreur de type sous `--!strict` ou un calcul de hauteur erroné lors de la célébration.
    *   **Correction :** Remplacer `ShotZone.dropAt(landing)` par la méthode adaptée (par exemple `ShotZone.dropAtAlong` en extrayant la coordonnée le long de la piste depuis `landing`, ou corriger l'argument passé).

*   **Modules absents :**
    *   **Information :** Pas trouvé. (Tous les modules requis via `require` sont explicitement déclarés en début de script dans les deux fichiers, et aucun module manquant n'est mentionné dans le texte).
