[délégué : gemini-3.5-flash-lite]
Voici les bugs probables identifiés dans le code fourni pour le tir (choix, frappe, capture) :

1. **Fichier :** `KickABall/src/server/Kick.luau` (lignes 109-118)
   * **Bug PROBABLE :** Gestion erronée de la réserve pleine (`reserve_full`). La condition `if not granted and status ~= "reserve_full" and not maxed then` empêche le refus (`refuse(player, "refused")`) lorsque `status == "reserve_full"`. Par conséquent, si la réserve du joueur est pleine, le serveur ne refuse pas le tir : il continue, considère le footballeur comme `kind = "full"`, applique les modifications de profil (puissance, dés) et renvoie un succès au client (`result:FireClient`), alors même que le footballeur n'a pas pu être ajouté.
   * **Correction :** Refuser explicitement le tir si la réserve est pleine, en modifiant la condition pour interdire le tir dès que `not granted` et que le statut n'est pas un cas particulier géré (ou en gérant explicitement `reserve_full` pour renvoyer un refus avec une raison adaptée, ex: `refuse(player, "reserve_full")`).

2. **Fichier :** `KickABall/src/client/KickController.luau` (lignes 560-578)
   * **Bug PROBABLE :** Perte de la raison spécifique du refus du serveur. Dans l'écouteur `result.OnClientEvent`, si le serveur renvoie un refus (absence de `data.distance`), le code appelle `abort(data.retryAfter)`. Cependant, `giveBack` (appelé par `abort`) affiche systématiquement le message générique `lang.refused` (« Tir refusé, réessaie ») via `Banner.flash(lang.refused, ...)`, ignorant totalement la propriété `data.reason` (comme `"cooldown"`, `"far"`, `"zone"`, `"early"`) pourtant transmise par le serveur.
   * **Correction :** Transmettre et exploiter `data.reason` dans `giveBack` / `abort` pour afficher le message d'erreur correspondant (ou utiliser les textes de `lang` appropriés).
