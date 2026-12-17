[délégué : gemini-3.5-flash-lite]
Voici le bug probable identifié dans les scripts d'entraînement :

1. **Fichier :** `KickABall/src/server/Training.luau`
   * **Ligne :** 233
   * **Bug :** Utilisation d'une condition `if occupancy.seconds >= interval then` au lieu d'une boucle `while`. En cas de ralentissement (lag) ou de baisse de performances du serveur, le temps accumulé (`seconds`) peut dépasser l'intervalle, mais une seule récompense est accordée et une seule soustraction (`-= interval`) est effectuée par tic, ce qui fait perdre le surplus de progression accumulé.
   * **Correction :** Remplacer le `if` par un `while` pour traiter tous les intervalles accumulés :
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

Pour le reste du code (`KickABall/src/client/TrainingHud.luau`), aucun autre bug logique critique n'a été trouvé (pas trouvé).
