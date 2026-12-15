# Roblox Games — règles de l'équipe

**Règle n°1 : simple et dans les codes Roblox.** Tout le monde doit comprendre le jeu en quelques secondes, sans lire. Une action principale, des contrôles évidents (PC et mobile), des repères visuels clairs, les codes Roblox habituels (boutons, chiffres qui montent, récompenses visibles). Toute idée qui complique l'écran ou les contrôles est refusée ou simplifiée.

**Objectif viral (à relire avant chaque tâche, à rappeler dans chaque brief envoyé à un agent).** On vise le niveau des jeux Roblox en tête des tendances : boucle courte et addictive, récompense visible toutes les quelques secondes, chiffres qui montent, raretés et moments à filmer pour TikTok, retour quotidien. S'appuyer sur la recherche (`docs/recherche/RAPPORT.md`) et le skill `roblox-boucles-progression`. Toujours dans le respect de la règle n°1 (simple) et sans chance payante.

**Économie de tokens : Graphify d'abord.** Avant de lire un fichier de code, consulter la carte `graphify-out/` : `graphify outline FICHIER`, `graphify def NOM`, `graphify callers NOM`, `graphify query "question"`, ou `graphify-out/GRAPH_REPORT.md`. Ne lire ensuite que les lignes utiles. Après des changements de code : `graphify update .` (sans IA, quelques secondes). Le code passe par OmniRoute (`python tools\delegue.py "tâche" fichiers --long --omni claude/claude-sonnet-5-5`) ou Codex ; Claude pilote et relit au minimum.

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

## Skills : à appliquer d'office à chaque tâche (demande de l'utilisateur, 15/12)
Avant chaque tâche, choisis dans ce tableau TOUS les skills qui correspondent et applique-les sans qu'on te le demande (ne charge que ceux qui servent : pas les 40 à chaque fois). Toujours actif : `ponytail` (moins de code inutile). Les règles Roblox de ce fichier passent avant.

| Type de tâche | Skills |
|---|---|
| Écrire ou modifier du code | ponytail, incremental-implementation, roblox-boucles-progression (si gameplay) |
| Bug, erreur dans Studio | debugging-and-error-recovery |
| Argent, achats, sauvegarde, remotes | security-and-hardening, roblox-monetisation |
| Lenteurs, lag, mobile | performance-optimization |
| Nouvelle fonctionnalité ou grosse étape | spec-driven-development, planning-and-task-breakdown, grill-me (si des choix restent ouverts) |
| Premières minutes, rétention, progression | roblox-premiere-session, roblox-boucles-progression |
| Visuel, ambiance, UI | roblox-beau-jeu, frontend-ui-engineering |
| Miniatures, icône, TikTok, sortie | roblox-miniatures, roblox-lancement-marketing, shipping-and-launch |
| Tendances, idées | roblox-veille-tendances, idea-refine |
| Revue de code | code-review-and-quality, code-simplification |
| Chercher dans un gros code | graphify (`/graphify`), sinon Explore |

## Leçons (obligatoire)
- Avant chaque tâche : lire `docs/LECONS.md` et charger le skill `roblox-*` du domaine ; appliquer chaque règle.
- Chaque conseil vérifié (recherche, Discord, créateurs) devient une ligne dans `docs/LECONS.md` avec sa source.
- Si une demande de l'utilisateur contredit une leçon ou la recherche, le dire franchement et proposer mieux.
