[délégué : gemini-3.5-flash-lite]
Voici les bugs PROBABLES identifiés dans le code du tir (choix, frappe, capture) avec leur fichier, ligne approximative et correction :

1. **Fichier :** `KickABall/src/server/Kick.luau` (autour de la ligne 125-135)
   * **Problème probable :** Si la réserve du joueur est pleine (`status == "reserve_full"`), la condition `status ~= "reserve_full"` empêche le refus (`refuse`). Le serveur continue le traitement du tir (il applique le cooldown, augmente la puissance, enregistre le record et renvoie un succès au client avec un footballeur), mais `granted` est faux et `maxed` est faux, donc le footballeur n'est **pas** ajouté au joueur et aucun dé n'est lancé (`dice = nil`), ce qui crée une incohérence (le client croit que le tir a réussi et affiche la capture d'un footballeur non reçu).
   * **Correction :** Ajouter `"reserve_full"` aux statuts refusés : 
     `if not granted and status ~= "income_limit" then` (ou refuser explicitement si `status == "reserve_full"` selon la règle métier souhaitée).

2. **Fichier :** `KickABall/src/client/KickController.luau` (autour de la ligne 240-250 dans `giveBack`)
   * **Problème probable :** Lorsque le serveur refuse un tir (pour cause de `cooldown`, `far`, `zone`, `early`), le client reçoit un objet contenant `data.reason`, mais la fonction `giveBack` affiche *toujours* un message générique (`lang.refused` / "Tir refusé, réessaie"), ignorant complètement la raison spécifique du refus envoyée par le serveur.
   * **Correction :** Utiliser `data.reason` pour afficher le texte adapté au type de refus (ex: `if data.reason == "cooldown" then ... else ...`).

*(Note : Pas d'autre information trouvée dans le texte fourni pour d'autres bugs de tir majeurs).*
