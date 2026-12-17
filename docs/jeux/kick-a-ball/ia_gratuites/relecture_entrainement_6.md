[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables identifiés dans le code fourni :

1. **Fichier : `KickABall/src/server/Training.luau`**
   * **Ligne :** ~206
   * **Bug :** Utilisation d'une condition `if` (`if occupancy.seconds >= interval then`) pour accorder le gain de puissance. Si le serveur subit un ralentissement (lag spike) et que `occupancy.seconds` dépasse plusieurs fois la valeur de `interval`, le joueur ne recevra qu'un seul gain et le surplus de temps sera réduit d'un seul `interval` (via `occupancy.seconds -= interval`), ce qui ralentit indûment la progression.
   * **Correction :** Remplacer le `if` par une boucle `while` pour traiter tous les intervalles accumulés :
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

2. **Fichier : `KickABall/src/client/TrainingHud.luau`**
   * **Ligne :** ~640
   * **Bug :** `screen.Destroying:Connect(...)` utilise un événement nommé `Destroying`. Cet événement n'existe pas dans l'API standard de Roblox pour les instances (`ScreenGui`), ce qui générera une erreur au moment de l'exécution (Attempt to connect to a non-existent event).
   * **Correction :** Remplacer par l'événement `AncestryChanged` ou l'enlever s'il n'est pas nécessaire :
     ```lua
     table.insert(
         connections,
         screen.AncestryChanged:Connect(function(_, parent)
             if not parent then
                 finish()
                 billboard:Destroy()
                 for _, connection in connections do
                     connection:Disconnect()
                 end
             end
         end)
     )
     ```
