# Consignes pour Codex

Mêmes règles que `CLAUDE.md` (lis-le en premier). En bref :
- Jeux Roblox en Luau, code dans `src/`, synchronisé dans Studio par Rojo. Studio est joignable via le serveur MCP `Roblox_Studio`.
- Avant de rendre : `stylua src` puis `selene src`, sans erreur.
- Serveur autoritaire : le client ne décide jamais de l'argent, de l'inventaire, des dégâts ni des achats.
- DataStore avec `UpdateAsync` et `BindToClose` ; `ProcessReceipt` idempotent.
- Ne publie rien sur Roblox, ne dépense aucun Robux, ne commit pas sauf demande.
- Réponse courte : ce qui a changé, fichiers touchés, ce qui a été testé ou non.
- **Studio : n'ouvre JAMAIS de fenêtre Roblox Studio** (pas de Start-Process sur un .rbxlx, pas de lancement de Studio). Une seule fenêtre, celle de l'utilisateur, synchronisée par `rojo serve`. Teste via le MCP `Roblox_Studio` seulement si une fenêtre est déjà ouverte ; sinon contente-toi de stylua, selene et rojo build, et dis-le.
