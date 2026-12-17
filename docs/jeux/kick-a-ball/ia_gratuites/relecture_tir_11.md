[délégué : gemini-3.5-flash-lite]
Voici le bug probable identifié dans le code fourni :

* **Fichier :** `KickABall/src/client/KickController.luau`
* **Ligne :** ~715-730 (réception de l'événement `result.OnClientEvent` et fonction `abort`/`giveBack`)
* **Bug probable :** Lorsque le serveur refuse un tir (par exemple pour les raisons `"far"`, `"cooldown"`, `"zone"`, etc. via `refuse(player, reason, retryAfter)` dans `Kick.luau`), le client reçoit la table `data` contenant `data.reason`. Cependant, la fonction `abort` / `giveBack` du client **ignore complètement `data.reason`** et affiche toujours le message générique `lang.refused` (« Tir refusé, réessaie »). Les messages spécifiques prévus (comme `lang.far` pour « Hors de portée ») ne sont donc jamais affichés au joueur en cas de refus.
* **Correction :** Transmettre et exploiter `data.reason` dans `abort` (ou `giveBack`) pour afficher le texte d'alerte adapté (ex: `if data.reason == "far" then ... else lang.refused`).

Pour le reste (choix, frappe, capture), la logique globale est cohérente avec les gardes (`sequence`, `state`, `waiting`) et les protections réseau présentes dans les extraits fournis. Pas d'autre bug formellement trouvé.
