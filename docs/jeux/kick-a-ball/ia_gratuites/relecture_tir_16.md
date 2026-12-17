[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code, basés sur les fonctionnalités décrites et les implémentations fournies :

### 1. Bug de contrôle : Impossibilité de fermer la révélation au tactile
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 753-757
*   **Description :** Le commentaire en en-tête (ligne 5) indique qu'un « tap » ferme la révélation. Cependant, le bloc `UserInputService.InputBegan` ne vérifie que `Enum.KeyCode.Space` ou `Enum.KeyCode.ButtonA` pour l'état `revealing`. Les utilisateurs sur mobile (tactile) ou souris ne peuvent pas fermer la révélation via un clic/tap, contrairement à ce qui est promis.
*   **Correction :** Ajouter `input.UserInputType == Enum.UserInputType.Touch` et `input.UserInputType == Enum.UserInputType.MouseButton1` dans la condition de la ligne 754.

### 2. Bug de logique : Risque de blocage de l'état `waiting`
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 623-652
*   **Description :** La fonction `strike` connecte `result.OnClientEvent`. Si le serveur envoie une réponse invalide (ex: `data` n'est pas une table ou `distance` n'est pas un nombre), la connexion est déconnectée (`conn:Disconnect()`), mais l'état `state` reste bloqué sur `"waiting"`. Comme `endFlight` n'est pas appelé dans ce cas précis de validation de données, le joueur reste bloqué dans l'interface de tir sans pouvoir relancer de cycle.
*   **Correction :** Appeler `abort()` ou `endFlight(true)` systématiquement dans le bloc `if type(data.distance) ~= "number"` (ligne 630) avant de déconnecter.

### 3. Bug de synchronisation : `SHOT_GAP` vs `COOLDOWN`
*   **Fichier :** `KickABall/src/client/KickController.luau` (ligne 76) et `KickABall/src/server/Kick.luau` (ligne 18)
*   **Ligne :** 76 (Client) / 18 (Serveur)
*   **Description :** Le client attend `SHOT_GAP` (6,8 s) avant de permettre un nouveau choix, tandis que le serveur impose un `COOLDOWN` de 6,5 s. Si le joueur a une latence réseau très faible, le client pourrait techniquement envoyer une requête juste avant que le serveur ne soit prêt, ou inversement, le client impose une attente inutilement longue par rapport à la logique serveur, créant une sensation de latence artificielle.
*   **Correction :** Aligner `SHOT_GAP` sur `COOLDOWN + 0.2` (pour la marge réseau) dans `KickController.luau`.

### 4. Bug de détection : Absence de vérification de `Track`
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Ligne :** 45-55
*   **Description :** La fonction `inZone` cherche `Workspace.Track`. Si l'objet `Track` est supprimé ou renommé dans le Workspace (par exemple lors d'un changement de stade ou erreur de chargement), la fonction retourne `origin = Vector3.zero` par défaut. Le serveur validera alors des tirs basés sur une position (0,0,0) au lieu de la zone réelle, permettant potentiellement de tirer depuis n'importe où sur la carte.
*   **Correction :** Ajouter une vérification : si `track` est `nil`, la fonction doit retourner `false` (refuser le tir) plutôt que de supposer une position par défaut.

### 5. Bug de réinitialisation : `needMove` ignoré lors de la sortie de zone
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 790-793
*   **Description :** Si un joueur subit un refus (ex: tir refusé par le serveur), `needMove` devient `true`. Le joueur doit bouger pour réinitialiser. Cependant, si le joueur sort de la zone (`ShotZone.isInside()` devient faux), le code à la ligne 783 réinitialise `needMove = false`. Cela permet au joueur de contourner la pénalité de "refus" simplement en sortant et rentrant dans la zone, au lieu de devoir effectuer le mouvement imposé.
*   **Correction :** Ne pas réinitialiser `needMove` à `false` dans le bloc `if not ShotZone.isInside()` (ligne 783) si le joueur n'a pas encore effectué le mouvement requis.
