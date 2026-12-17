[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables ou points de rupture liés à l'apparition, au déplacement et aux hauteurs des footballeurs d'après les fichiers fournis :

*   **1. Rareté absente (Modèle non créé / absent)**
    *   **Fichier :** `KickABall/src/client/Roamers.luau`
    *   **Ligne :** ~68-71
    *   **Correction :** Si `Rarities.byId[f.rarity]` est introuvable, la fonction `addView` retourne `nil` prématurément, empêchant la création du modèle visuel.
      ```lua
      local rarity = Rarities.byId[f.rarity]
      if not rarity then
          -- Correction : Gérer le cas par défaut ou s'assurer que la table Rarities est chargée
          return nil
      end
      ```

*   **2. Footballeur absent lors de la célébration (ID inconnu)**
    *   **Fichier :** `KickABall/src/client/Roamers.luau`
    *   **Ligne :** ~202-206
    *   **Correction :** Dans `Roamers.celebrate`, si le modèle n'existe pas encore (`not v`) et que `footballerById[footballerId]` est absent, la fonction s'arrête (`return`).
      ```lua
      local f = footballerById[footballerId]
      if not f then
          -- Correction : Demander les données manquantes au serveur ou utiliser un fallback par défaut
          return
      end
      ```

*   **3. Modèle invisible bloqué dans le mur (Apparition / Hauteur / Profondeur)**
    *   **Fichier :** `KickABall/src/client/Roamers.luau`
    *   **Ligne :** ~150-161 (`animate`) / Fichier `KickABall/src/server/Roamers.luau` ligne ~37 (`DEPTH`)
    *   **Correction :** Le modèle est volontairement rendu invisible (`v.model.Parent = nil`) tant que `inWall` est vrai (`math.abs(x) > halfWidth - 0.5`). Si le calcul de la position `x` ne décrémente pas correctement lors de la marche initiale (définie par `x0 = tunnel.side * (halfWidth + DEPTH)`), le promeneur reste bloqué et invisible indéfiniment dans le mur.

*   **4. Fonction manquante ou erreur de hauteur (Sol / Drop)**
    *   **Fichier :** `KickABall/src/client/Roamers.luau`
    *   **Ligne :** ~199 (`celebrate`)
    *   **Correction :** L'appel `landing -= Vector3.new(0, ShotZone.dropAt(landing), 0)` utilise `ShotZone.dropAt`, alors que partout ailleurs dans le client, c'est `ShotZone.dropAtAlong` qui est utilisé. Si `Shotance.dropAt` n'existe pas dans le module `ShotZone`, cela provoquera une erreur d'exécution (fonction absente) faussant la hauteur du modèle lors de la célébration.
