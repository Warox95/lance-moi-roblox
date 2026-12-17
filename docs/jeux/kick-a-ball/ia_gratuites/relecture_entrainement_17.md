[délégué : gemini-3.5-flash-lite]
Voici les bugs et problèmes probables identifiés dans le code d'entraînement :

1. **Fichier :** `KickABall/src/server/Training.luau`, ligne ~213
   * **Problème :** L'utilisation d'un simple `if occupancy.seconds >= interval then` au lieu d'une boucle `while` empêche de traiter plusieurs intervalles si le temps écoulé (`elapsed`) dépasse l'intervalle (ce qui arrive fréquemment pour les cages de haut niveau dont l'intervalle d'entraînement est inférieur à `SAMPLE_SECONDS` = 0.2s). Le joueur reçoit moins de puissance que prévu.
   * **Correction :** Remplacer le `if` par une boucle pour consommer tous les intervalles accumulés :
     ```lua
     while occupancy.seconds >= interval do
         local power = profile.power + rate
         if power > profile.power and power <= MAX_POWER then
             profile.power = power
             occupancy.gained += rate
             local granted = player:GetAttribute("TrainingPowerGranted")
             player:SetAttribute(
                 "TrainingPowerGranted",
                 (if type(granted) == "number" then granted else 0) + rate
             )
         end
         occupancy.seconds -= interval
     end
     ```

2. **Fichier :** `KickABall/src/client/TrainingHud.luau`, lignes 527 et 604
   * **Problème :** `player:GetAttribute("CageLevel")` est passé directement à `Cages.clamp(...)`. Si l'attribut n'est pas encore répliqué ou défini lors de l'appel, cela renvoie `nil`, provoquant une erreur de type dans la fonction de clamping de la configuration des cages.
   * **Correction :** Utiliser la fonction utilitaire sécurisée `numberAttribute("CageLevel", 1)` à la place de `player:GetAttribute("CageLevel")`.
