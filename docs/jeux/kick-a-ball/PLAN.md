# Plan de tâches MVP (planning-and-task-breakdown, 16/12/2026)
Une tâche = 1-3 fichiers, un codeur, un build (stylua + selene + rojo build), une fusion. Effort high (medium si petite). Jamais max.
Repo : NOUVEAU dossier C:\Users\Gamberge\RobloxGames\KickABall (repo git séparé, privé sur GitHub : kick-a-ball-roblox).

| # | Tâche | Codeur | Dépend |
|---|---|---|---|
| T0 | Squelette repo : Rojo (Lighting/Atmosphere de STYLE.md), selene/stylua, copie nettoyée de la logique invisible Lance-moi (PlayerData, Rarities, Economy, Shop) | Codex n°1 | – |
| T1 | Configs : Footballers (30, noms EN parodiques), Stadiums (5 seuils), Boots (8), Rarities (8 couleurs STYLE), Text EN/FR | Claude n°2 | T0 |
| T2 | Serveur Kick : remote KickRequest(jauge) validé, distance, stade, tirage footballeur, doublon → niveau, record | Codex n°1 | T1 |
| T3 | Monde : piste 48 studs, 5 stades + portiques, parcelles 12 socles par joueur, plot d'entraînement (code, STYLE.md) | Codex n°2 | T0 |
| T4 | Client frappe : bouton MAINTENIR→RELÂCHER, jauge PERFECT 28×144, anim, vol du ballon, caméra, distance | Claude n°2 | T2,T3 |
| T5 | Base : modèles R6 parodiques sur socles + plaques, revenu $/s serveur, remplacement/réserve | Codex n°1 | T2,T3 |
| **Test 1** | **Tranche verticale : l'utilisateur teste dans Studio (frappe + 3 footballeurs + base)** | utilisateur | T4,T5 |
| T6 | HUD + cartes de découverte + toasts (STYLE §5) | Claude n°2 | T4 |
| T7 | Boutique crampons + entraînement Puissance | Codex n°2 | T5 |
| T8 | 1re minute guidée (flèches, sans blocage) + Collection | Claude n°2 | T6,T7 |
| T9 | QA : testeur + /codex:adversarial-review (argent, sauvegarde, remotes) | Codex | T8 |
| **Test 2** | **MVP complet sur téléphone (émulateur Studio)** | utilisateur | T9 |

## Validation planning-and-task-breakdown (chef, 16/12) : fichiers et « fini quand » de T0-T5
T0 dépassait 3 fichiers → coupé en T0 + T0b. Shop (crampons) repoussé à T7 (pas dans la tranche verticale).
| # | Fichiers | Fini quand |
|---|---|---|
| T0 | default.project.json (+ selene/stylua/rokit .toml, .gitignore), src/server/Main.server.luau, src/client/Main.client.luau | `rojo build` OK ; Lighting/Atmosphere de STYLE §lumière ; deux scripts vides qui démarrent |
| T0b | src/server/PlayerData.luau, src/shared/Economy.luau | profil v1 (money, power, record, footballers, boots) chargé/sauvé UpdateAsync + BindToClose + session lock ; Economy = formules $/s et distance |
| T1 | src/shared/Config/{Footballers,Stadiums,Boots,Rarities,Text}.luau (données seules) | 30 footballeurs, 5 seuils, 8 crampons, 8 raretés STYLE, textes EN/FR ; build OK |
| T2 | src/server/Kick.luau (+ Main.server) | KickRequest(jauge 0-1) borné + cooldown ; renvoie distance, stade, footballeur tiré ; doublon = +1 niveau ; record sauvé |
| T3 | src/server/World.luau | piste 48 studs, 5 stades + portiques, 1 parcelle 12 socles par joueur, plot d'entraînement ; visible en Play |
| T4 | src/client/KickController.luau (+ Main.client) | maintenir → jauge → relâcher ; ballon vole 3-6 s, caméra suit, distance en grand |
| T5 | src/server/Base.luau (+ Main.server) | footballeur R6 parodique posé sur 1er socle libre + plaque ; $/s crédité serveur ; base pleine → réserve |
Checkpoint après T2 et après T5 (build + selene + stylua). Puis Test 1 (utilisateur).

## File « après Test 1 »
- Chance xN (DESIGN §4, STYLE §03).
- Finale de l'équipe 4-3-3 (match auto contre bots).
