[délégué : gemini-3.5-flash-lite]
Voici les bugs probables identifiés dans le code du tir (choix, frappe, capture) :

### 1. Volatilité de `zoneSince` provoquant des refus de tir injustes (`"early"`)
* **Fichier et zone :** `KickABall/src/server/Kick.luau` (dans la boucle de la tÂche de fond `ZONE_TICK`, vers la fin du fichier) et `KickABall/src/client/KickController.luau` (autour de `MOVE_GRACE`).
* **Problème probable :** Le serveur vérifie la position via `inZone(player)` toutes les `ZONE_TICK` (0,2 s). Si le joueur sort de la zone ne serait-ce qu'une fraction de seconde (à cause d'une micro-variation de position ou d'un léger décalage réseau), `zoneSince[player]` est immédiatement remis à `nil`. Côté client, il existe pourtant une tolérance (`MOVE_GRACE = 0.6` s) au début de l'élan. Si le serveur réinitialise le compteur entre-temps, le serveur rejettera le tir avec la raison `"early"` alors que le client estimait l'élan valide.
* **Correction :** Introduire un délai de grâce ou une tolérance temporelle côté serveur avant de réinitialiser `zoneSince[player]` à `nil`, de manière alignée avec la logique de tolérance du client.

### 2. Risque de faux rejet (`"zone"`) si le modèle `Track` est absent au chargement
* **Fichier et zone :** `KickABall/src/server/Kick.luau` (fonction `inZone`).
* **Problème probable :** Dans `inZone`, si le modèle `Track` n'est pas encore chargé/streamé dans le `Workspace`, le code fait un repli : `local origin, dir = Vector3.zero, Vector3.new(0, 0, -1)`. Si un joueur entre dans la zone de frappe pendant que le `Track` met du temps à se charger, le calcul de la position se basera sur `Vector3.zero`, entraînant un faux positif sur la sortie de zone et un refus (`"zone"` ou `"early"`).
* **Correction :** S'assurer que `Track` et `KickOrigin` existent avant d'évaluer `inZone`, ou bloquer/ignorer la vérification tant que le terrain n'est pas prêt.

### 3. Conflit de timing potentiel sur le choix automatique (`CHOICE_TIME`)
* **Fichier et zone :** `KickABall/src/client/KickController.luau` (fonction `beginChoice`).
* **Problème probable :** Un `task.delay(CHOICE_TIME, ...)` est déclenché pour forcer un tir si le joueur ne choisit rien. Si le joueur clique sur une cible exactement à la milliseconde où le délai de choix expire, l'événement de clic (`Aim.onPick`) et le callback du `task.delay` risquent d'entrer en concurrence pour appeler `strike(id)`. Bien que `strike` vérifie `state ~= "choosing"` pour s'arrêter, cela peut générer des appels redondants ou des états limites si les conditions de `state` changent simultanément.
* **Correction :** Annuler ou invalider explicitement le minuteur de `CHOICE_TIME` dès qu'un choix manuel est validé par le joueur (par exemple via un drapeau ou une variable de suivi de séquence/état).
