[délégué : gemini-3.5-flash-lite]
Voici l'analyse des éléments demandés basée sur les fichiers fournis :

* **Modèles invisibles (gestion de l'affichage dans les murs / distance)**
  * **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 155 (`inWall = math.abs(x) > halfWidth - 0.5`) et ligne 160 (`hidden = inWall or (distance > HIDE_RANGE and not busy)`).
  * **Correction / Risque :** Si la largeur de la piste (`halfWidth`) récupérée depuis l'attribut du `Track` (lignes 280-283) est mal initialisée ou désynchronisée avec le serveur, le modèle risque de rester constamment considéré comme étant dans le mur (`inWall = true`) et donc de rester **invisible**. S'assurer que le `Track` possède bien l'attribut `Width` correct.

* **Hauteurs (positionnement vertical et sol de la fosse)**
  * **Fichier :** `KickABall/src/client/Roamers.luau`, ligne 64 (`worldAt`) et ligne 168 (`ROOT_HEIGHT`).
  * **Correction / Risque :** La hauteur verticale utilise `- Vector3.new(0, ShotZone.dropAtAlong(along), 0)` combinée à `ROOT_HEIGHT * scale` (et un `lift` lors des animations). Si `ShotZone` renvoie une valeur erronée pour la fosse, les footballeurs risquent de flotter au-dessus du sol ou d'être enfonçés dedans. Aucune correction d'altitude dynamique n'est présente en dehors de cette formule de base.

* **Modules absents**
  * **Fichier :** Tous les fichiers (`Roamers.luau`, `Roam.luau`).
  * **Correction :** **Pas trouvé** dans le texte fourni. Les modules externes (comme `Footballers`, `Rarities`, `Roam`, `FootballerModel`, `Fx`, `ShotZone`, `Supporters`, `Stadiums`, etc.) sont tous appelés via `require(...)`, mais leur contenu ou leur absence éventuelle ne peut pas être déterminé puisque seuls les scripts ci-dessus sont fournis.
