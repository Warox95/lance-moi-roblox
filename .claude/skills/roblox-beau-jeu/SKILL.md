---
name: roblox-beau-jeu
description: Rendre un jeu Roblox beau (éclairage, atmosphère, post-traitement, matériaux, assets, UI) avec les outils officiels de Studio. À utiliser pour les tâches de l'agent builder ou ui-designer et avant une capture pour miniature.
---
Sources vérifiées : `docs/recherche/4_outils_beaux_jeux.md` corrigé par `docs/recherche/5_verification_codex.md` (section 4_), guides dans `docs/recherche/brut/web/create_roblox_com_docs_environment_*`.

1. Éclairage : `Lighting.LightingStyle` Realistic (ou Soft pour un style doux), `GlobalShadows` activé, `ShadowSoftness` entre 0 et 1. Les valeurs des guides sont des exemples, régler à l'œil par scène.
2. `Atmosphere` : Density et Offset pour la profondeur, Haze et Glare positifs pour voir Glare et la teinte Decay.
3. Post-traitement (sous Lighting ou Camera) : ColorCorrection, Bloom léger, SunRays, DepthOfField avec parcimonie. Tester sur mobile bas de gamme.
4. Matériaux : `SurfaceAppearance` (PBR, cartes teintées réutilisables), Material Generator, Terrain Editor pour le sol et l'eau.
5. Assets du Creator Store / Toolbox : filtrer par créateur vérifié, insérer avec scripts désactivés, relire tout script inclus (jamais de code obscurci ni de chargement de code distant).
6. Assistant de Studio : `/plan` puis Build, `/generate_mesh`, `/generate_procedural_model` (50 créations / 24 h), `/segment_mesh`.
7. UI : TweenService pour animer, CanvasGroup pour les fondus, `MaxVisibleGraphemes` pour le texte progressif, gros boutons lisibles sur téléphone, ratio conservé.
8. Une palette de couleurs et un style par jeu ; décor qui raconte la progression du joueur.
