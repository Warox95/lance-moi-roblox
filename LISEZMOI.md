# RobloxGames : démarrage

## Ouvrir le projet
- Claude Code : ouvrir le dossier `C:\Users\Gamberge\RobloxGames` (les 11 agents et le MCP Studio se chargent tout seuls).
- Codex : `codex` dans ce dossier (il lit `AGENTS.md`). Depuis Claude : `/codex:rescue` ou `/codex:adversarial-review`.

## Brancher Roblox Studio (une fois)
1. Ouvrir Roblox Studio et se connecter à son compte.
2. Assistant > `...` > Manage MCP Servers > activer « Enable Studio as MCP server ».
3. Ouvrir un place, puis dans un terminal du dossier : `rojo serve`, et dans Studio onglet Plugins > Rojo > Connect.

## Outils (rokit.toml)
rojo 7.7.1 · selene 0.33.0 · stylua 2.7.0 · luau-lsp 1.71.0 · wally 0.3.2. Après un clone : `rokit install`.

## Agents
chef-projet · game-designer · analyste-tendances · scripteur-luau · builder · ui-designer · monetisation · testeur · relecteur · Explore · chores.

## Économie de tokens (FreeLLMAPI)
L'appli de bureau FreeLLMAPI est déjà installée et écoute sur le port 31415. Reste : y ajouter les clés des fournisseurs gratuits (onglet Clés), puis copier `.env.example` en `.env` avec la clé API unifiée (onglet Clés > Clé d'API unifiée).


## Recherche « quel jeu faire » (15/12/2026)
Rapport court : `docs/recherche/RAPPORT.md` (favori : refuge de créatures). Guide technique vérifié par Codex : `docs/recherche/6_playbook_technique_codex.md`.
Skills prêts : `roblox-premiere-session`, `roblox-monetisation`, `roblox-miniatures`, `roblox-beau-jeu`, `roblox-veille-tendances` (dans `.claude/skills`).
Veille à refaire : `python tools\classement_roblox.py` puis le skill `roblox-veille-tendances`.
