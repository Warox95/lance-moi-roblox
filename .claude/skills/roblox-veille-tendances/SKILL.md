---
name: roblox-veille-tendances
description: Refaire la veille des jeux Roblox qui marchent (classement du jour, nouveaux jeux qui percent, genres) en économisant les tokens Claude. À utiliser pour choisir un thème, repositionner un jeu ou avant une mise à jour saisonnière.
---
Chaîne (hiérarchie voulue par l'utilisateur) : scripts gratuits → IA gratuites → Codex vérifie → Claude décide.

1. `python tools\classement_roblox.py` → `docs/recherche/brut/classements_roblox_<date>.md` (API publique Roblox, sans clé). Ne pas lire le fichier entier.
2. Pages web : `python tools\aspire_pages.py docs\recherche\brut\web URL…` (guides Roblox, DevForum, rapports mensuels comme bloxodes.com/stats/reports).
3. Premier jet : `python tools\delegue.py "consigne" fichiers… --long > docs\recherche\1_tendances.md` (meilleur modèle gratuit disponible en premier). Moins de 60 000 caractères par appel : découper.
4. Vérification + partie technique : `codex exec --skip-git-repo-check -s workspace-write -C . -` avec une consigne qui demande de contrôler chaque chiffre contre `brut/` et d'écrire un fichier `5_verification_codex.md`. Si Codex répond 401, l'utilisateur doit taper `codex login`.
5. Claude ne lit que la vérification et les conclusions, puis met à jour `docs/recherche/RAPPORT.md` et `docs/02 Idées de jeux.md`.
Ne jamais présenter un classement d'un jour comme une tendance durable ; comparer deux relevés espacés quand c'est possible.
