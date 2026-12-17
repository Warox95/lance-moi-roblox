[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables concernant l'apparition, le déplacement, les modules et les hauteurs des footballeurs d'après les scripts fournis :

### 1. Modèles invisibles
* **Fichiers :** `KickABall/src/client/Roamers.luau` (ligne 40) et `KickABall/src/server/Roamers.luau` (ligne 41)
* **Problème :** Divergence de la valeur par défaut de la largeur du couloir (`halfWidth`). Le client initialise `halfWidth = 36` (ligne 40) tandis que le serveur initialise `halfWidth = 22` (ligne 41). Si l'attribut `Width` de l'objet `Track` est absent ou mal chargé au démarrage, le calcul de visibilité dans le mur côté client (`inWall = math.abs(x) > halfWidth - 0.5`, ligne 137) sera incohérent avec la position réelle générée par le serveur, provoquant des modèles qui restent invisibles trop longtemps ou qui apparaissent prématurément dans les murs.
* **Correction :** Synchroniser la valeur par défaut de `halfWidth` entre le client et le serveur, ou s'assurer impérativement que l'attribut `Track.Width` est présent avant le démarrage.

### 2. Modules absents
* **Fichiers :** `KickABall/src/client/Roamers.luau` (lignes 8-14) et `KickABall/src/server/Roamers.luau` (lignes 7-10)
* **Problème :** Les modules partagés (`Footballers`, `Rarities`, `Roam`, `FootballerModel`, etc.) sont chargés via des `require()` stricts au sommet des scripts sans vérification préalable. Si l'un de ces modules est absent de `ReplicatedStorage.Shared`, le script plantera immédiatement au démarrage avec une erreur de require. *(Note : Aucun mécanisme de secours/fallback n'est présent dans le code fourni pour des modules absents).*
* **Correction :** Encadrer les `require()` critiques dans des blocs sécurisés ou s'assurer de la présence des assets dans l'arborescence. (Pas trouvé de gestion gracieuse intégrée).

### 3. Hauteurs
* **Fichier :** `KickABall/src/client/Roamers.luau` (lignes 52 et 185)
* **Problème :** Incohérence potentielle dans le calcul de la hauteur du sol (`dropAt`). 
  * Pour la position normale (`worldAt`, ligne 52), le script utilise `ShotZone.dropAtAlong(along)`.
  * Pour la fonction de célébration (`celebrate`, ligne 185), le script utilise `ShotZone.dropAt(landing)`. 
  Si `ShotZone.dropAt` et `ShotZone.dropAtAlong` ne renvoient pas exactement la même valeur pour une position donnée, le footballeur subira un "saut" de hauteur brusque (enfoncé dans le sol ou en lévitation) au moment de déclencher la célébration (`Roamers.celebrate`).
* **Correction :** Utiliser la même fonction de référence pour le calcul de la hauteur du sol (`dropAtAlong`) à la fois dans le déplacement standard et lors de la célébration.
