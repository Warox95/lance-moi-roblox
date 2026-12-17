[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables liés à l'apparition, à l'invisibilité, aux modules absents et aux hauteurs des footballeurs, d'après les fichiers fournis :

### 1. Modèle invisible (Rareté ou données de configuration absentes)
* **Fichier:ligne** : `KickABall/src/client/Roamers.luau:60-63`
* **Description** : Si le footballeur possède un identifiant de rareté (`f.rarity`) qui n'existe pas dans la table `Rarities.byId`, la fonction `addView` retourne `nil` de manière silencieuse, empêchant la création et l'affichage du modèle visuel.
* **Correction** : S'assurer que toutes les raretés référencées par les footballeurs sont correctement enregistrées dans le module `Rarities`.

### 2. Modèle invisible (Bloqué dans le mur / Paramètre de largeur erroné)
* **Fichier:ligne** : `KickABall/src/client/Roamers.luau:150-155`
* **Description** : Le code masque le modèle (`v.model.Parent = nil`) lorsque `inWall` est vrai, c'est-à-dire si `math.abs(x) > halfWidth - 0.5`. Si l'attribut `Width` du `Track` dans le `Workspace` est mal initialisé ou absent, `halfWidth` prend une valeur par défaut (`36` côté client, `22` côté serveur) qui peut ne pas correspondre à la position réelle des tunnels, laissant le footballeur confiné et invisible en permanence.
* **Correction** : Vérifier que l'attribut `Width` de l'instance `Track` dans le `Workspace` est correctement défini et cohérent entre le serveur et le client.

### 3. Problème de hauteur (Flottement ou enfoncement dans le sol)
* **Fichier:ligne** : `KickABall/src/client/Roamers.luau:51-54` et `KickABall/src/client/Roamers.luau:75-77`
* **Description** : La position verticale du footballeur dépend de la fonction `ShotZone.dropAtAlong(along)` (pour adapter la hauteur au fond de la fosse) et est compensée par `ROOT_HEIGHT * scale`. Si `ROOT_HEIGHT` (défini depuis `FootballerModel`) ou les valeurs renvoyées par `ShotZone` sont incorrectes par rapport à l'échelle (`scale`), les pieds des footballeurs risquent de flotter au-dessus du sol ou d'être enfoncés dedans.
* **Correction** : Ajuster la constante `ROOT_HEIGHT` dans le module `FootballerModel` ou vérifier la logique de calcul de profondeur dans `ShotZone`.
