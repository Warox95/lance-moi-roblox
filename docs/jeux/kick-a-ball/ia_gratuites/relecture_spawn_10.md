[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables concernant l'apparition, le déplacement, les modèles invisibles, les modules absents et les hauteurs d'après les fichiers fournis :

### 1. Modules absents / Rareté introuvable (Modèle non créé)
* **Fichier :** `KickABall/src/client/Roamers.luau`
* **Ligne :** 66-69
* **Description du bug :** Si la configuration de la rareté d'un footballeur (`f.rarity`) est absente de `Rarities.byId`, la fonction `addView` retourne `nil` silencieusement. Le modèle visuel du promeneur n'est donc pas créé, sans message d'erreur explicite.
* **Correction :** Ajouter un avertissement (`warn`) et/ou utiliser une rareté par défaut de secours au lieu d'interrompre l'affichage silencieusement :
  ```lua
  local rarity = Rarities.byId[f.rarity]
  if not rarity then
      warn(`Rareté introuvable pour le footballeur {f.id}, utilisation du commun par défaut.`)
      rarity = Rarities.Default or Rarities.byId[1]
  end
  ```

### 2. Modèles invisibles (État `inWall` bloqué)
* **Fichier :** `KickABall/src/client/Roamers.luau`
* **Ligne :** 140-141 et 149-152
* **Description du bug :** Le modèle est masqué (`v.model.Parent = nil`) lorsque `inWall = math.abs(x) > halfWidth - 0.5`. Si la largeur du couloir (`halfWidth`) calculée côté client diffère de celle du serveur (par exemple si l'attribut `Width` de `Track` est absent ou mal synchronisé), le promeneur peut rester bloqué dans l'état `inWall` et devenir définitivement invisible.
* **Correction :** S'assurer d'une valeur par défaut robuste pour `halfWidth` et ajouter une vérification de sécurité temporelle pour forcer l'affichage si le modèle reste dans le mur anormalement longtemps.

### 3. Hauteurs incorrectes (Écrasement de la composante Y de l'origine)
* **Fichier :** `KickABall/src/client/Roamers.luau`
* **Ligne :** 233
* **Description du bug :** La ligne `origin = Vector3.new(origin.X, 0, origin.Z)` force explicitement la hauteur Y à `0` pour l'origine. Si la fonction `ShotZone.frame()` renvoie un vecteur avec une position Y non nulle (par exemple si la piste est surélevée), cela décale complètement la hauteur de base calculée par `worldAt` (lignes 53-56) par rapport au sol réel.
* **Correction :** Conserver la hauteur Y d'origine fournie par le module `ShotZone` si elle est nécessaire, ou s'assurer que `ShotZone.frame()` garantit un Y à 0 :
  ```lua
  origin = Vector3.new(origin.X, origin.Y, origin.Z) -- Utiliser le Y réel de la zone
  ```

---
*Note : Pour tout autre module manquant non présent dans le texte (comme des dépendances non déclarées), c'est « pas trouvé ».*
