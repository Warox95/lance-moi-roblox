[délégué : gemini-3.5-flash-lite]
Basé sur les fichiers fournis, voici les éléments concernant l'apparition, le déplacement, les modèles invisibles, les modules/éléments absents et les hauteurs :

* **Modèles invisibles (dans le mur / tunnel)** :
  * **Fichier :** `KickABall/src/client/Roamers.luau`
  * **Ligne :** 151-152
  * **Correction / Comportement décrit :** `inWall = math.abs(x) > halfWidth - 0.5`. Tant que le promeneur est derrière le plan de son tunnel (dans le mur), il reste invisible lors de son apparition.

* **Modèles invisibles (distance de rendu)** :
  * **Fichier :** `KickABall/src/client/Roamers.luau`
  * **Ligne :** 157-159
  * **Correction / Comportement décrit :** `local hidden = inWall or (distance > HIDE_RANGE and not busy)`. Au-delà de `HIDE_RANGE` (1400 studs), le modèle n'est plus rendu pour économiser les performances.

* **Modules / éléments absents (données manquantes à l'ajout)** :
  * **Fichier :** `KickABall/src/client/Roamers.luau`
  * **Ligne :** 92-96
  * **Correction / Comportement décrit :** 
    ```lua
    if not id or not f or not seg then
        return
    end
    ```
    Si l'ID, le footballeur (`f`) ou le segment (`seg`) est absent ou invalide lors de l'appel de `onAdded`, la fonction s'interrompt et le modèle n'est pas créé.

* **Hauteurs (fond de fosse et position de la racine)** :
  * **Fichier :** `KickABall/src/client/Roamers.luau`
  * **Ligne :** 58-61
  * **Correction / Comportement décrit :** 
    ```lua
    return origin + dir * along + side * lateral - Vector3.new(0, ShotZone.dropAtAlong(along), 0)
    ```
    Ajustement de la hauteur pour les promeneurs qui marchent au fond de la fosse où le sol est plus bas.
  * **Fichier :** `KickABall/src/client/Roamers.luau`
  * **Ligne :** 78 (ainsi que 165 et 172)
  * **Correction / Comportement décrit :** Utilisation de `ROOT_HEIGHT * scale` pour positionner correctement la hauteur du torse/racine au-dessus du sol : `CFrame.new(worldAt(a, x) + Vector3.new(0, ROOT_HEIGHT * scale, 0))`.
