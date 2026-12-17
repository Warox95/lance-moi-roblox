[délégué : gemini-3.5-flash-lite]
Voici les bugs PROBABLES identifiés dans le code fourni pour le système de tir, de choix et de capture :

1. **Absence de gestion des raisons de refus spécifiques côté client (Message "Hors de portée" non utilisé)**
   * **Fichier :** `KickController.luau` (lignes ~80-110 pour les textes, et fonction `abort` / écoute de `result`)
   * **Description :** Le serveur renvoie des raisons de refus précises via `data.reason` (comme `"far"`, `"cooldown"`, `"zone"`, etc.). Cependant, le client ignore complètement `data.reason` dans l'écouteur de `result` et appelle toujours `abort()`, ce qui affiche systématiquement le message générique `lang.refused` (« Tir refusé, réessaie »). De plus, le texte `lang.far` (« Hors de portée : vise avant le mur ») est défini dans la table `TEXT` mais n'est utilisé nulle part dans le contrôleur.
   * **Correction :** Dans l'écouteur de `result.OnClientEvent`, si `type(data.distance) ~= "number"`, récupérer `data.reason` pour afficher le message adapté (par exemple, afficher `lang.far` si `data.reason == "far"`).

2. **Traitement incorrect de la réserve pleine (`reserve_full`) sur le serveur**
   * **Fichier :** `Kick.luau` (lignes ~110-125)
   * **Description :** Lorsque le serveur appelle `Base.addFootballer(player, key)`, si la réserve est pleine, la fonction retourne un statut `"reserve_full"`. La condition `if not granted and status ~= "reserve_full" and not maxed then refuse(...)` laisse passer le flux si `status == "reserve_full"`. Le serveur valide donc le tir, l'enregistre, et renvoie un succès au client avec un footballeur (`result:FireClient`), alors que celui-ci n'a pas pu être ajouté au joueur (faute de place dans la réserve).
   * **Correction :** Ajouter une vérification pour refuser explicitement le tir si la réserve est pleine, ou renvoyer un message d'erreur clair au client : 
     ```lua
     if not granted and status ~= "maxed" then
         lastKick[player] = nil
         refuse(player, status) -- ou "reserve_full"
         return
     end
     ```
