# Studio Roblox : règles d'équipe (lire ce fichier, puis SEULEMENT ta fiche de rôle)

**But** : jeu viral Roblox aux standards du top (visé : 200-300 joueurs simultanés). **Règle n°1** : simple, compris en 3 secondes, codes Roblox (une action, chiffres qui montent, récompense visible). Aucune chance payante.

## L'équipe (une fiche courte par rôle dans `equipe/`)
| Rôle | Qui | Fiche |
|---|---|---|
| Chef (pilote, découpe, fusionne) | Claude principal (ne code PAS) | equipe/chef.md |
| Game designer | Claude, agent `game-designer` | equipe/game-designer.md |
| Directeur artistique | Claude, agent `directeur-artistique` | equipe/directeur-artistique.md |
| Codeurs | Claude n°2 (OmniRoute) + Codex n°1 + Codex n°2 | equipe/codeur.md |
| Relecteur / QA | Codex (`/codex:adversarial-review`) + agent `testeur` | equipe/relecteur-qa.md |
| Chercheur | IA gratuites (`tools\delegue.py`) | equipe/chercheur.md |

Circuit unique : `equipe/PIPELINE.md`. Quel skill pour quelle tâche : `equipe/SKILLS.md`.

## Économie de tokens (non négociable)
- Code : JAMAIS lire un fichier entier. D'abord Graphify (`graphify query "…"`, `graphify def NOM`, `graphify callers NOM`), puis `grep -n` + plage de lignes.
- Leçons : `docs/LECONS.md` est long. Ne lire que la section de ton rôle (`grep -n "^## " docs/LECONS.md`).
- Ne jamais lire `.worktrees/`, `_archive/`, `docs/recherche/brut/`.
- Effort : high pour le code, medium pour les petites tâches, jamais max. Haiku (`Explore`, `chores`, `testeur`) pour chercher / commandes.
- Rapports ≤ 8 lignes, sans code recopié. Un brief ne recopie pas ce fichier : il dit « lis CLAUDE.md + equipe/<rôle>.md ».

## Règles Roblox (tout le monde)
Serveur autoritaire (RemoteEvents vérifiés). DataStore : `UpdateAsync` + `BindToClose`. `ProcessReceipt` idempotent. Une seule fenêtre Studio (celle de l'utilisateur, Rojo) : ne jamais en ouvrir. Rien publié, aucun Robux, aucun réglage public sans accord. Pas de secrets vers les IA gratuites. Français, messages courts.
