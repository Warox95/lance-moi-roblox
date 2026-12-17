[délégué : gemini-3.5-flash-lite]
Voici les bugs probables identifiés dans les scripts d'entraînement :

1. **Fichier :** `KickABall/src/client/TrainingHud.luau`
   * **Ligne :** ~527 (déclaration) et ~616 (fonction `show`)
   * **Bug :** La variable `lastGranted` est initialisée une seule fois au démarrage du module (`TrainingHud.start`). Elle n'est pas réinitialisée lorsque le joueur entre en mode entraînement (`show`). Si l'attribut `TrainingPowerGranted` contient déjà une valeur (accumulation précédente ou session précédente), le calcul `amount = granted - lastGranted` est complètement faussé, ce qui perturbe l'affichage des tirs et des gains (`playShot`).
   * **Correction :** Réinitialiser `lastGranted = numberAttribute("TrainingPowerGranted", 0)` au début de la fonction `show()`.

2. **Fichier :** `KickABall/src/server/Training.luau`
   * **Ligne :** ~185 à 196 (boucle d'accumulation de puissance)
   * **Bug :** Le serveur utilise une condition simple `if occupancy.seconds >= interval then` pour distribuer le gain et décrémenter `occupancy.seconds -= interval`. Si `interval` devient inférieur à `SAMPLE_SECONDS` (0.2s) aux niveaux élevés de cage, ou en cas de léger ralentissement du serveur, `occupancy.seconds` peut accumuler plusieurs intervalles en un seul tick. Comme la boucle ne retire qu'un seul intervalle par itération, le joueur gagne moins de puissance que prévu (goulot d'étranglement du taux de gain).
   * **Correction :** Remplacer le `if` par une boucle `while occupancy.seconds >= interval do` pour traiter tous les intervalles écoulés pendant le tick :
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
