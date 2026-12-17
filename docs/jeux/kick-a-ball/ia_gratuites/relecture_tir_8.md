[délégué : gemini-3.1-flash-lite]
Voici les bugs probables identifiés dans le code, basés sur les interactions entre le client et le serveur :

### 1. Absence d'annulation du tir en cas de mouvement (Phase `waiting`)
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 748
*   **Bug :** La boucle `Heartbeat` ne vérifie l'état `state == "windup" or state == "choosing"` pour annuler le cycle si le joueur bouge. Si le joueur sort de la zone ou bouge pendant la phase `waiting` (attente de la réponse serveur), le tir continue alors qu'il devrait être annulé.
*   **Correction :** Ajouter `or state == "waiting"` dans la condition de la ligne 748 pour permettre à `cancelCycle()` de se déclencher si le joueur quitte la zone pendant l'attente du résultat.

### 2. Discordance entre le commentaire et la logique (`T_BACK + T_FOCUS + T_RUN`)
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 688
*   **Bug :** Le commentaire (ligne 6) et la description (ligne 40) indiquent un élan de ≈ 3,1 s. Cependant, la somme des constantes `T_BACK (1) + T_FOCUS (1.2) + T_RUN (1.5)` donne 3,7 s. Le code déclenche `beginChoice` à 3,7 s.
*   **Correction :** Ajuster les constantes `T_BACK`, `T_FOCUS` ou `T_RUN` pour que leur somme soit égale à 3,1 s, ou mettre à jour les commentaires pour refléter la réalité du code (3,7 s).

### 3. Risque de boucle infinie dans `startCycle`
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 706-709
*   **Bug :** Si `lockAvatar()` échoue (ex: personnage en cours de réapparition), `startCycle` retourne `nil` sans changer l'état. La boucle `Heartbeat` (ligne 777) continuera d'appeler `startCycle` à chaque frame tant que `now >= armAt`, ce qui peut saturer le processeur si `lockAvatar` échoue de manière répétée.
*   **Correction :** Dans `startCycle`, si `lockAvatar()` échoue, définir `armAt` à `os.clock() + 1` (attente d'une seconde) pour stopper les tentatives immédiates.

### 4. Désynchronisation de la zone de frappe (Client vs Serveur)
*   **Fichier :** `KickABall/src/server/Kick.luau` (ligne 45) et `KickABall/src/client/KickController.luau` (ligne 46)
*   **Bug :** Le serveur utilise `ZONE_BACK = -6` avec une marge de 4, tandis que le client utilise `BACK_STUDS = 3.5`. Le client peut s'auto-annuler (via `cancelCycle`) alors que le serveur considère toujours le joueur comme étant dans la zone.
*   **Correction :** Aligner les constantes de zone entre le client et le serveur pour éviter que le client ne s'auto-sanctionne inutilement.

### 5. Risque de `nil` sur `locked` dans `bindCam`
*   **Fichier :** `KickABall/src/client/KickController.luau`
*   **Ligne :** 524
*   **Bug :** Dans la fonction `bindCam` appelée par `strike`, le code accède à `l.hrp.Position` (où `l` est `locked`). Si `unlockAvatar()` est appelé par une autre fonction (ex: `cancelCycle`) pendant que la caméra est liée, `locked` devient `nil` et le code provoquera une erreur de type `attempt to index nil with 'hrp'`.
*   **Correction :** Ajouter une vérification `if not locked then return end` à l'intérieur de la fonction anonyme passée à `bindCam` (ligne 524).
