[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables ou des incohérences identifiés dans le code fourni concernant l'apparition, le déplacement et les hauteurs des footballeurs :

1. **Incohérence de la largeur par défaut (`halfWidth`) entre le client et le serveur (Risque d'invisibilité / Mauvais calcul de `inWall`)**
   * **Fichiers et lignes :** 
     * `KickABall/src/client/Roamers.luau`, ligne 40 (`local halfWidth = 36`)
     * `KickABall/src/server/Roamers.luau`, ligne 44 (`local halfWidth = 22`)
   * **Problème :** Le client initialise une demi-largeur de couloir par défaut à 36, tandis que le serveur utilise 22. Si l'attribut `Width` de l'objet `Track` est absent ou ne charge pas correctement, le calcul de la position dans le mur (`inWall = math.abs(x) > halfWidth - 0.5` dans `KickABall/src/client/Roamers.luau`, ligne 144) sera désynchronisé entre le serveur et le client, ce qui peut garder des modèles définitivement invisibles ou les afficher trop tôt.
   * **Correction :** Harmoniser la valeur par défaut de `halfWidth` dans les deux scripts (par exemple, 22 des deux côté).

2. **Absence silencieuse d'une rareté (Modèle invisible / absent)**
   * **Fichier et lignes :** `KickABall/src/client/Roamers.luau`, lignes 66-68
   * **Problème :** 
     ```lua
     local rarity = Rarities.byId[f.rarity]
     if not rarity then
         return nil
     end
     ```
     Si la configuration d'une rareté est manquante dans `Rarities`, la fonction `addView` renvoie `nil` silencieusement sans créer le modèle, ce qui fait que le promeneur reste invisible sans laisser de trace explicite dans les logs.
   * **Correction :** Ajouter un avertissement (`warn("Rareté introuvable :", f.rarity)`) avant de retourner `nil` pour faciliter le débogage des modules absents ou mal configurés.

3. **Modules absents / Données de footballeur non trouvées lors d'une célébration**
   * **Fichier et lignes :** `KickABall/src/client/Roamers.luau`, lignes 190-195
   * **Problème :** 
     ```lua
     local f = footballerById[footballerId]
     if not f then
         return
     end
     ```
     Lors de la fonction `celebrate`, si le dictionnaire `footballerById` ne contient pas l'ID du footballeur (problème de chargement de module ou de synchronisation), la fonction s'interrompt (`return`) et aucun modèle de célébration n'apparaît au point d'impact.
   * **Correction :** Ajouter un `warn` si `not f` pour tracer le module ou l'ID manquant.

4. **Hauteurs et décalages du sol (`worldAt` et `ROOT_HEIGHT`)**
   * **Fichiers et lignes :** 
     * `KickABall/src/client/Roamers.luau`, lignes 43-46 (`worldAt`)
     * `KickABall/src/client/Roamers.luau`, ligne 92 et 155 (`ROOT_HEIGHT`)
   * **Problème / Statut :** Aucun bug de syntaxe ou d'incohérence interne n'est explicitement trouvé dans le code fourni concernant les hauteurs, puisque le calcul repose de manière cohérente sur `ShotZone.dropAtAlong` et `ROOT_HEIGHT * scale`. *(Réponse : pas trouvé de bug de code direct, les hauteurs dépendent entièrement des valeurs renvoyées par le module externe `ShotZone`)*.
