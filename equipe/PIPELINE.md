# Le circuit (un seul)
1. **Chercheur** (IA gratuites) : infos générales, résumés, premiers jets → `docs/recherche/`. Gratuit.
2. **Game designer** (skills idea-refine + grill-me si flou, puis create-prd) : règles du jeu + leçons appliquées → `docs/jeux/<jeu>/DESIGN.md` (1 page). Le chef valide.
3. **Directeur artistique** : `docs/jeux/<jeu>/STYLE.md` AVANT toute ligne de code visuel.
4. **Chef** : spec-driven-development puis planning-and-task-breakdown, PUIS découpe en tâches de 1-3 fichiers, écrit un brief de 10 lignes max (modèle dans chef.md), l'envoie à UN codeur :
   - Claude n°2 : `python tools\delegue.py "brief" fichiers --long --omni claude/claude-opus-5-5-high`
   - Codex n°1 : `bash tools/chantier_codex.sh <branche> <brief.txt>`
   - Codex n°2 : via OmniRoute (`python tools\delegue.py --omni liste` pour le nom exact du modèle)
   Effort high (medium si petite tâche), jamais max. Une tâche = un chantier, jamais deux codeurs sur la même.
5. **Relecteur / QA** : `testeur` (stylua/selene/rojo build), puis `/codex:adversarial-review` si argent, sauvegarde ou remotes.
6. **Chef** : fusionne si le build passe, `graphify update .`, une ligne dans `docs/00 Tableau de bord.md`. L'utilisateur ne teste que dans Studio, quand on le lui demande.

## Modèles (décision utilisateur, 16/12)
Opus : décisions, revues ET code de Claude n°2 (claude/claude-opus-5-5-high, jamais max). Sonnet : seulement envoyer briefs/ordres. Haiku : vérifs rapides. IA gratuites : tout le peu important (tools\delegue.py, tools\vision_libre.py).
IA gratuites : OmniRoute (gemini/gemini-3.5-flash-lite puis replis), sans option dans delegue.py.
