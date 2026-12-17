[délégué : gemini-3.5-flash-lite]
Voici le bug probable identifié dans le code fourni concernant le tir (choix, frappe, capture) :

* **Fichier :** `KickABall/src/client/KickController.luau`
* **Ligne :** ~835-845 (dans la gestion de `result.OnClientEvent` de la fonction `strike`)
* **Bug probable :** Lorsque le serveur refuse un tir (par exemple pour `"cooldown"`, `"zone"`, ou `"far"`), il renvoie une table contenant `reason` et `retryAfter`. Le client détecte l'échec via `if type(data.distance) ~= "number"`, mais **ignore totalement `data.reason`** transmis par le serveur. Il appelle `abort(data.retryAfter)` qui déclenche `giveBack()`, affichant systématiquement un message d'erreur générique (`lang.refused` : *"Tir refusé, réessaie"*) au lieu d'informer précisément le joueur de la cause exacte (comme "Hors de portée" ou le temps d'attente).
* **Correction :** Transmettre le champ `data.reason` (et `data.retryAfter`) à la fonction d'abandon/refus pour afficher le texte adapté au type de refus envoyé par le serveur (ex: utiliser `lang.far` si `data.reason == "far"`).
