# Roblox Games — règles de l'équipe

Jeux Roblox écrits en Luau. Code dans `src/` (synchronisé dans Studio par Rojo : `rojo serve`), un dossier par jeu si plusieurs.
Une seule fenêtre Studio (celle de l utilisateur, synchro Rojo) : ne jamais en ouvrir une autre. Studio est piloté en direct par le serveur MCP officiel `Roblox_Studio` (lire l'arbre, exécuter du Luau, éditer des scripts, lancer un test).
Outils (rokit.toml) : `rojo`, `selene` (lint), `stylua` (format), `luau-lsp` (types). Suivi : `docs/` (00 Tableau de bord, 01 Décisions, 02 Idées de jeux).

## Tokens Claude : priorité n°1
- Jamais un fichier entier : `grep -n` puis plages de lignes. Pas de relecture de ce qui est déjà connu.
- Secondaire → IA gratuites (FreeLLMAPI local) : `python tools\delegue.py "tâche" fichier…` (lire, résumer, inventorier, premier jet) ; `python tools\free_review.py --soft` (relecture d'un diff). Claude vérifie seulement leur réponse.
- Gros travail de code ou deuxième avis → Codex (ChatGPT) : `/codex:rescue` pour lui confier une tâche, `/codex:adversarial-review` pour le code critique (achats Robux, sauvegardes DataStore, anti-triche).
- Important → Claude : conception, décisions, code critique, vérification finale.
- Recherche dans le code → `Explore` (Haiku). Commandes/tests → `testeur` ou `chores` (Haiku). Code Luau → `scripteur-luau` (Sonnet).
- Rapports ≤ 8 lignes, sans recopier de code.
- Jamais de secrets (clés API, cookies Roblox) vers les IA gratuites ni dans le dépôt.

## Règles Roblox
- Le client ne décide jamais : argent, inventaire, dégâts, achats sont validés côté serveur (RemoteEvents vérifiés).
- DataStore : `UpdateAsync`, nouvelles tentatives, sauvegarde à la sortie et `BindToClose`.
- Achats : `MarketplaceService.ProcessReceipt` idempotent. Respecter les règles Roblox (pas de loot box payante opaque, âge, pubs).
- Rien de publié sur Roblox, aucun Robux dépensé, aucun paramètre de jeu public changé sans accord de l'utilisateur.

## Boucle d'un tour
1. Lire Tableau de bord + Décisions. Une tâche non bloquée.
2. `scripteur-luau` / `ui-designer` / `builder` → `testeur` → `relecteur` (+ `monetisation` si un achat change).
3. Une ligne par agent dans « Fil des agents » : `- AAAA-MM-JJ · agent · tâche · résultat`.
4. Ne jamais annoncer un test non fait.

## Models
- Delegate search (find a file, read code or logs, list folders) to the Explore agent.
- Delegate chores (rename, move, one-line edits, run a command and read its output) to the chores agent.
- Keep for yourself: planning, debugging, changes across several files and architecture choices.

Français, messages courts. Un point « en attente » dans Décisions bloque.
