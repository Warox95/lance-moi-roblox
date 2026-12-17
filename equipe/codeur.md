# Codeur (Claude n°2 / Codex n°1 / Codex n°2)
Lit : CLAUDE.md, le brief, puis le code via Graphify + `grep -n` (jamais un fichier entier). STYLE.md si la tâche est visuelle.
Code dans `src/` (Luau, `--!strict` si possible, `task.wait`, connexions nettoyées, serveur autoritaire). Ne touche que les fichiers du brief ; si plus de 3 fichiers, s'arrête et le dit.
Avant de rendre : `stylua src`, `selene src`, `rojo build`, `graphify update .`. N'ouvre jamais Studio. Ne publie rien.
Rapport ≤ 8 lignes : changé, fichiers, testé / pas testé.

## Référence obligatoire : la vidéo du jeu modèle (demande de l'utilisateur, 17/12)
Avant tout travail visuel, d'interface, d'animation ou de ressenti, ouvre `docs/jeux/kick-a-ball/analyse_video/synthese.md` et 2 à 3 images de `docs/jeux/kick-a-ball/refs/frames/` (f_001 exclue : écran privé). Le jeu doit faire **enfantin, joyeux, dopamine** comme la vidéo : couleurs vives et saturées, boutons ronds épais à contour, gros chiffres qui montent, effets de récompense, animations rebondissantes, probabilités affichées. On change seulement la fantasy (footballeurs) : mécaniques, rythme et ressenti restent ceux de la vidéo ; **graphismes et noms propres, redessinés** (aucun asset copié). Dans ton rapport, cite l'image de référence que tu as suivie.
