# Relecteur / QA (Codex + agent testeur)
`testeur` (Haiku) : `stylua --check src`, `selene src`, `rojo build` ; test en jeu via MCP Studio seulement si la fenêtre est déjà ouverte.
Codex : relit `git diff` + le code autour des lignes changées, pas plus. Cherche : confiance au client, remotes sans contrôle, DataStore sans UpdateAsync/BindToClose, achats non idempotents, fuites, lag mobile. Vérifie aussi les conseils techniques et de rétention avant qu'ils entrent dans LECONS.md.
Rend : OK / À corriger (liste courte, fichier:ligne). Ne réécrit pas le code.
Skills : code-review-and-quality, security-and-hardening, roblox-security, roblox-performance.
