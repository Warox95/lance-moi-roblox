[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs PROBABLES du tir (choix, frappe, capture) identifiés dans le code fourni :

### 1. Cooldown appliqué injustement en cas de réserve pleine
* **Fichier :** `KickABall/src/server/Kick.luau`
* **Contexte / Ligne :** Fonction `handle` (lors de l'évaluation du statut du footballeur).
* **Description :** Lorsque le tir est refusé parce que la réserve est pleine (`status == "reserve_full"`), le code vérifie `if not granted and status ~= "reserve_full" and not maxed then`. Contrairement aux refus pour `"far"` ou `"refused"`, le code n'effectue **pas** de `lastKick[player] = nil` pour la réserve pleine. Par conséquent, le joueur écope inutilement du cooldown complet (`COOLDOWN = 6.5s`) alors même que son tir a échoué et qu'aucun footballeur n'a été capturé/ajouté.
* **Correction :** Réinitialiser le cooldown dans ce cas en s'assurant que `lastKick[player] = nil` est appelé si `status == "reserve_full"`, ou inclure explicitement `status == "reserve_full"` dans les conditions de réinitialisation de `lastKick`.

---

### 2. Message d'erreur « Hors de portée » ignoré côté client
* **Fichier :** `KickABall/src/client/KickController.luau`
* **Contexte / Ligne :** Fonction `giveBack` / gestion des aborts de tir.
* **Description :** Le texte de traduction spécifique pour le cas hors de portée (`lang.far` / `TEXT.fr.far` : *"Hors de portée : vise avant le mur"*) est présent dans les tables de configuration linguistique, mais la fonction `giveBack` appelle systématiquement `Banner.flash(lang.refused, P_ALERT, 2, Theme.Vivid.Red)` (qui affiche *"Tir refusé, réessaie"*), sans prendre en compte la raison spécifique du refus renvoyée par le serveur (`data.reason`).
* **Correction :** Transmettre la raison du refus reçue du serveur (`data.reason`) à la fonction `giveBack` (ou `abort`) pour afficher le message adapté (par exemple `lang.far` si `reason == "far"`) au lieu d'utiliser toujours `lang.refused`.
