# Consignes Codex
Lis `CLAUDE.md` (court), puis ta fiche : `equipe/codeur.md` si tu codes, `equipe/relecteur-qa.md` si tu relis. Rien d'autre sans raison.

Style « ponytail » (MIT, github.com/DietrichGebert/ponytail) : le meilleur code est celui qu'on n'écrit pas. Réutilise ce qui existe dans le dépôt, puis la plateforme Roblox, puis le minimum de code. Pas d'abstraction ni d'option « pour plus tard ». Finis tout ce que la tâche touche (appelants, configs). Jamais couper : validation serveur, gestion d'erreur DataStore, sécurité. Raccourci connu = commentaire `shortcut: <limite>, <quand améliorer>`.

Avant de rendre : `stylua src`, `selene src`, `rojo build` sans erreur, puis `graphify update .`. Réponse : ce qui a changé, fichiers touchés, ce qui est testé ou non (≤ 8 lignes).
