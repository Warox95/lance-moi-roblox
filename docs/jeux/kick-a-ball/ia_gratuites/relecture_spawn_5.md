[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables concernant l'apparition, le déplacement, les modèles invisibles et les hauteurs, basés sur le code fourni :

### 1. Modèles invisibles
* **Fichier et ligne :** `KickABall/src/client/Roamers.luau:153`
  * **Problème :** `inWall = math.abs(x) > halfWidth - 0.5`. Le modèle est rendu invisible (`hidden = true`) s'il se trouve dans le mur. Or, `halfWidth` est initialisé à `36` côté client (`KickABall/src/client/Roamers.luau:33`) et à `22` côté serveur (`KickABall/src/server/Roamers.luau:36`) avant d'être mis à jour par l'attribut du `Track` (`Workspace:FindFirstChild("Track")`). Si l'attribut met du temps à se charger ou est absent, un décalage de la valeur de `halfWidth` entre le serveur et le client fera calculer une position `x` invalide, rendant les footballeurs invisibles de manière erronée ou les affichant prématurément dans les murs.
  * **Correction :** S'assurer d'une valeur par défaut unifiée de `halfWidth` entre le client et le serveur, ou attendre explicitement le chargement du `Track` avant de lancer la logique de spawn.

### 2. Modules absents
* **Fichier et ligne :** *Pas trouvé* 
  * **Explication :** Tous les modules requis (`Footballers`, `Rarities`, `Roam`, `FootballerModel`, `Fx`, `ShotZone`, `Supporters` dans le client ; `Footballers`, `RoamRarities`, `Stadiums`, `Roam` dans le serveur) sont explicitement déclarés via `require` au début des scripts. Aucun module manquant n'est détectable dans le texte fourni.

### 3. Hauteurs
* **Fichier et ligne :** `KickABall/src/client/Roamers.luau:71`
  * **Problème :** `return origin + dir * along + side * lateral - Vector3.new(0, ShotZone.dropAtAlong(along), 0)`. La hauteur du promeneur dépend entièrement du client via `ShotZone.dropAtAlong(along)`. Le serveur ignore totalement cette notion de hauteur (il ne requiert pas `ShotZone` et ne calcule que des coordonnées 2D `along`/`side`). Si la fonction `ShotZone.dropAtAlong` renvoie des valeurs erronées ou non synchronisées avec la géométrie réelle du terrain, le footballeur flottera en l'air ou s'enfoncera dans le sol.
  * **Correction :** Vérifier que `ShotZone.dropAtAlong` est correctement implémenté pour renvoyer une hauteur cohérente avec la fosse du stade.

* **Fichier et ligne :** `KickABall/src/client/Roamers.luau:107-108`
  * **Problème :** `view.correction += worldAt(oldA, oldX) - worldAt(newA, newX)`. Lors d'une mise à jour de segment (`GetAttributeChangedSignal("Seg")`), la correction visuelle utilise `worldAt`, qui intègre directement la soustraction de la hauteur (`ShotZone.dropAtAlong`). Si un nouveau segment arrive avec un `along` très différent, cela applique une correction instantanée sur l'axe Y (hauteur), provoquant un saut ou un téléportement vertical désagréable pour le joueur.
  * **Correction :** Isoler le calcul de la correction de trajectoire sur le plan horizontal (X, Z uniquement) pour éviter les saccades de hauteur lors de la mise à jour des segments réseau : 
    `local function worldAtHorizontal(along: number, lateral: number): Vector3 return origin + dir * along + side * lateral end`
