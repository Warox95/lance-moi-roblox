[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables identifiés dans le code fourni :

1. **Fichier :** `KickABall/src/server/Kick.luau`
   * **Ligne :** ~156 et ~169 (`lastKick[player] = nil`)
   * **Correction :** Supprimer la réinitialisation de `lastKick[player]` à `nil` lors des refus de type `"far"` et `"refused"`. Actuellement, cela permet au joueur de contourner le `COOLDOWN` (6.5 s) en spammant des requêtes avec des cibles hors de portée ou en échec.

2. **Fichier :** `KickABall/src/server/Kick.luau`
   * **Ligne :** ~236-243 (boucle de vérification `ZONE_TICK` avec `zoneSince[player] = nil`)
   * **Correction :** Remplacer la suppression immédiate de `zoneSince[player]` dès qu'un `inZone` renvoie `false` par un système de tolérance ou de marge temporelle. Avec la vérification toutes les `ZONE_TICK` (0.2 s), une micro-variation de position ou un léger décalage réseau fait perdre instantanément le temps d'élan accumulé, entraînant un refus injustifié `"early"` pour le joueur.

*(Note : Aucun autre bug bloquant ou incohérence majeure n'a été trouvé dans le reste des flux de choix, de frappe ou de capture selon le code fourni).*
