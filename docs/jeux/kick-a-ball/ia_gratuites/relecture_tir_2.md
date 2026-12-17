[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables identifiés dans le code fourni concernant le tir, le choix et la capture :

1. **Ignorance de la raison du refus et non-utilisation des messages d'erreur spécifiques (`far`, `wait`)**
   - **Fichier :** `KickABall/src/client/KickController.luau`
   - **Lieu :** Fonction `strike` (écoute de `result.OnClientEvent`) et fonction `giveBack` / `abort`.
   - **Problème :** Le serveur (`Kick.luau`) renvoie un objet contenant une raison de refus (`data.reason`, par exemple `"far"`, `"cooldown"`, `"zone"`, `"early"`) ainsi qu'éventuellement un `retryAfter`. Cependant, le client ignore totalement `data.reason` dans `strike()` et appelle `giveBack()`, qui affiche systématiquement le message générique `lang.refused` (« Tir refusé, réessaie »). De plus, les textes localisés spécifiques `lang.far` (« Hors de portée ») et `lang.wait` (« Attends %d s ») définis dans la table `TEXT` ne sont jamais utilisés.
   - **Correction :** Transmettre la raison et le délai de réessai à `giveBack(pause, reason)`, puis afficher le message approprié correspondant (par exemple en utilisant `lang[reason]` ou un formatage avec `retryAfter` pour le temps d'attente) au lieu de se limiter à `lang.refused`.

2. **Autres aspects (choix, frappe, capture)** :
   - *Pas trouvé* d'autre bug syntaxique ou logique bloquant dans le reste du code fourni (les protections par `pcall`, les nettoyages via `endFlight`, et la gestion des états `windup`, `choosing`, `waiting`, `flying`, `revealing` semblent globalement robustes et sécurisés par des timeouts / watchdogs).
