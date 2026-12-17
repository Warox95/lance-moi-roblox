# Tableau de bord

## État
Jeu en cours : **Lance-moi !** (catapulte vers l'espace + drops rares + base). GDD et plan : `docs/jeux/lance-moi/`.

## Prochaine tâche
S1 · prototype gris jouable dans Studio (Codex code, Claude relit).

## Fil des agents
- 2026-12-16 · chef · Kick a Ball lancé (repo privé Warox95/kick-a-ball-roblox) : T0 par Codex n°1 sur main, puis 2 files en parallèle : Claude n°2 (OmniRoute, claude-sonnet-5-5-high) branche `claude2-t1-t8` = T1→T2→T4→T6→T8 ; Codex 2e compte (OmniRoute cx/gpt-6.1-sol-high, en-tête de connexion) branche `codex-t3-t7` = T3→T5→T7. Suivi : KickABall/outils/logs/etat.txt. Rien fusionné, relecture à faire.
- 2026-12-15 · claude · Lance-moi S8 vol horizontal sur `s8-vol-horizontal` · rojo build, selene (std Roblox minimale), stylua et simulation Lune (14 vols) OK ; pas de test Studio (session cloud).
- 2026-12-15 · claude · Lance-moi S7 (sons, mobile, tutoriel) sur `s7-son-mobile-tuto` · build, selene, stylua et assertions Lune OK ; pas de test Studio (session cloud).
- 2026-12-15 · claude · Lance-moi S5/S5b/S5c relu · build, selene, stylua, luau-lsp et simulation Lune OK, 2 bugs corrigés (montée > 30 s, île après Super-saut) ; pas de test Studio (session cloud).
- 2026-12-15 · codex · Lance-moi S5 · vol pilotable et collecte serveur, trois vols Studio dont un guidé pour les cinq bonus, build et sauvegarde locale vérifiés.
- 2026-12-15 · codex · Lance-moi S4, profil v3 · build et tests Studio solo réussis, groupe simulé, scripts vérifiés en mode édition.
- 2026-12-15 · codex · Test Studio de Lance-moi ! en mémoire, migration v1 simulée et cadence corrigée (8 taps/s), build et sauvegarde locale réussis.
- 2026-12-15 · codex · Lance-moi S2b et S2+S3, profil v2 · contrôles statiques et build réussis, aucune fenêtre Studio connectée
- 2026-12-15 · claude · GDD + plan de dev Lance-moi · faits
- 2026-12-15 · ia-gratuite (gpt-oss-120b) · 56 trouvailles (noms, raretés, couleurs) · fait, items.txt
- 2026-12-15 · codex · prototype S1 (16 modules, testé dans Studio) · fait
- 2026-12-15 · codex · revue anti-triche et sauvegarde + corrections · fait, Studio en mémoire et conflits simulés
- 2026-12-15 · ia-gratuites (qwen, nemotron, gemini, gpt-oss) · lore des 56, textes UI FR/EN, miniatures, 10 scripts TikTok, brouillon d équilibrage, checklist top tendances · faits (ia-gratuites/)
- 2026-12-16 21:10 · chef · Codex 2e compte : quota épuisé (pas un problème de connexion), remise à zéro vers minuit (Paris). D ici là tout va à Claude n°2 (bases/tribunes/fosse d abord) ; après minuit, relancer Codex sur monde/ballons/joueurs.
