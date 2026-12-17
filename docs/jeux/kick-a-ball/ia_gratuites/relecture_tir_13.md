[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code, basés sur les interactions entre le client et le serveur :

### 1. Race condition sur la détection de zone (Serveur)
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Lignes :** 67-70 et 165-174
*   **Bug :** Le serveur met à jour la présence du joueur dans la zone via une boucle `task.wait(ZONE_TICK)` (0,2 s). Si un joueur entre dans la zone et que le client envoie la requête `KickRequest` très rapidement (après le `ENTER_DELAY` de 0,3 s défini dans `KickController.luau` ligne 57), il est fort probable que `zoneSince[player]` soit encore `nil` ou n'ait pas encore été mis à jour par la boucle serveur.
*   **Correction :** Ajouter une vérification immédiate de `inZone(player)` dans la fonction `handle` avant de vérifier `zoneSince`, ou réduire `ZONE_TICK` et augmenter légèrement `MIN_IN_ZONE` pour absorber la latence réseau.

### 2. Contournement du cooldown en cas d'erreur (Serveur)
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Ligne :** 183
*   **Bug :** En cas d'erreur lors du `pcall(handle, ...)`, le serveur exécute `lastKick[player] = nil`. Cela réinitialise le cooldown de 6,5 s. Un joueur pourrait potentiellement déclencher une erreur volontairement (ou par un bug réseau) pour réinitialiser son temps d'attente et spammer les requêtes.
*   **Correction :** Ne pas réinitialiser `lastKick[player]` en cas d'erreur, ou conserver le timestamp précédent pour empêcher le spam.

### 3. Risque de désynchronisation de l'état "waiting" (Client)
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Lignes :** 533-565
*   **Bug :** La fonction `strike` connecte `result.OnClientEvent`. Si le joueur bouge (déclenchant `cancelCycle` ligne 595) au moment précis où le serveur répond, `state` passe à `idle` mais la connexion `result` peut rester active un court instant avant d'être déconnectée. Si `data` est valide, `fly` pourrait être appelé alors que le joueur n'est plus dans l'état `waiting`. Bien que `sequence` soit vérifié, cela peut créer des comportements visuels erratiques (caméra qui tente de suivre un ballon alors que le joueur est en mouvement libre).
*   **Correction :** Ajouter une vérification explicite de `state == "waiting"` à l'intérieur du callback de `result.OnClientEvent` avant de lancer `fly`.

### 4. Dépendance au `Track` pour la zone (Serveur)
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Lignes :** 44-52
*   **Bug :** Si l'objet `Track` ou `KickOrigin` est supprimé ou non chargé lors de l'exécution de `inZone`, la fonction utilise `Vector3.zero` par défaut. Cela rendrait la zone de frappe invalide (ou déplacée au centre de la map), provoquant des refus de tir injustifiés pour tous les joueurs.
*   **Correction :** Ajouter une vérification de sécurité (`assert` ou `if not track then return false`) pour empêcher le tir si la zone de référence n'est pas trouvée.

### 5. Calcul de `duration` potentiellement erroné (Client)
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 540
*   **Bug :** La `duration` du vol est calculée côté client à partir de la distance reçue. Si le client reçoit la réponse avec une latence importante, le `budget` (temps réel disponible) est réduit. Le calcul `speedUp = duration / math.max(1, budget - lost)` (ligne 363) peut devenir instable si `budget - lost` est proche de zéro ou négatif, provoquant une accélération extrême de l'animation de vol.
*   **Correction :** Clamper `budget - lost` avec une valeur minimale plus robuste (ex: `math.max(0.5, ...)`) pour éviter une division par zéro ou une accélération infinie.
