[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code, basés sur les mécanismes de tir, de synchronisation et de validation :

### 1. Désynchronisation par saut (Zone de frappe)
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Ligne :** 55-60
*   **Bug :** La fonction `inZone` vérifie `rel.Y < ZONE_UP + ZONE_MARGIN`. `ZONE_UP` est fixé à 14. Si un joueur saute dans la zone (ce qui est possible avant le verrouillage `lockAvatar`), sa position Y peut dépasser 18 (14+4). Le serveur considérera alors le joueur comme "hors zone" et refusera le tir, alors que le client, lui, a déjà lancé la séquence de frappe.
*   **Correction :** Augmenter `ZONE_UP` ou ignorer la composante Y dans la vérification de la zone côté serveur, car le verrouillage (`lockAvatar`) force déjà le joueur au sol.

### 2. Fuite de connexion (Memory Leak) sur `result.OnClientEvent`
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 536
*   **Bug :** La connexion `conn` est créée à chaque appel de `strike()`. Bien qu'elle soit déconnectée en cas de succès ou d'erreur, si une erreur survient dans le `pcall` ou si le `task.delay` de `WATCHDOG` (ligne 585) se déclenche, il existe un risque que la connexion reste active si `waiting` n'est pas correctement réinitialisé ou si `abort()` n'est pas appelé dans tous les chemins d'exécution.
*   **Correction :** Utiliser un bloc `finally` ou s'assurer que `conn:Disconnect()` est appelé dans une fonction de nettoyage garantie, indépendamment de l'état de `waiting`.

### 3. Risque de "Double Tir" (Race Condition)
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 647-649
*   **Bug :** Dans `startCycle`, la condition `if t >= total and os.clock() - sentAt >= SHOT_GAP then task.defer(beginChoice, mine) end` est évaluée à chaque `Heartbeat`. Si `SHOT_GAP` est proche de la fin de l'élan, il est possible que `beginChoice` soit appelé plusieurs fois en un temps très court si `state` n'est pas immédiatement mis à jour, bien que `sequence` protège partiellement le processus.
*   **Correction :** Ajouter une vérification stricte `if state == "windup"` avant de lancer `beginChoice` dans le `task.defer`.

### 4. Annulation ignorée en phase `waiting`
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 618-620
*   **Bug :** `cancelCycle` ne vérifie que les états `windup` et `choosing`. Si le joueur bouge (ex: lag ou mouvement forcé par une physique externe) juste après avoir cliqué pour tirer mais avant que le serveur ne réponde (état `waiting`), le tir continue alors que le joueur n'est plus dans la zone.
*   **Correction :** Étendre la vérification de `cancelCycle` pour inclure l'état `waiting` ou désactiver les entrées/physiques du joueur de manière plus robuste dès le début de `strike()`.

### 5. Calcul de `stadium` erroné en cas de tir libre
*   **Fichier :** `KickABall/src/server/Kick.luau`
*   **Ligne :** 112-115
*   **Bug :** Si `aimed` est faux (tir libre), le code utilise `stadiumOf(meters)`. Cependant, si `meters` est très élevé, il pourrait retourner un stade qui ne correspond pas à la zone de tir actuelle si le joueur a réussi à tirer depuis une position non prévue.
*   **Correction :** Valider que le `stadium` calculé est bien compatible avec la position `origin` du `Track` détecté.

### 6. Absence de nettoyage du `kickBall` en cas d'erreur serveur
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 355-360
*   **Bug :** Dans `giveBack`, si une erreur survient lors de `Fx.impact`, la fonction `endFlight` est appelée. Si `kickBall` n'est pas correctement détruit (par exemple si `ball.Parent` est déjà nil mais que la variable `kickBall` n'est pas mise à `nil`), le cycle suivant pourrait réutiliser une référence obsolète.
*   **Correction :** Forcer `kickBall = nil` avant tout appel de fonction externe dans `endFlight`.
