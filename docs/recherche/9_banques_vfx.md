# VFX gratuits et légaux pour Lance-moi (15/12/2026)

Recherche web faite par Claude (Codex avait atteint sa limite ChatGPT jusqu'à minuit). Licences à relire sur chaque page avant usage : « gratuit » ne veut pas toujours dire « libre pour un jeu commercial ». Exclus : leaks, jeux « uncopylocked » volés.

## Top 5 gratuit

| # | Ressource | Ce que c'est | Licence | Pour Lance-moi |
|---|---|---|---|---|
| 1 | [Yuruzuu's Open Source VFX](https://devforum.roblox.com/t/yuruzuus-open-source-vfx/1840021) | Bibliothèque de VFX Roblox prêts à l'emploi et modifiables, publiée sur le DevForum | L'auteur les dit libres d'usage dans vos jeux (à relire sur le fil) | Auras de rareté, éclats de capsule, impacts |
| 2 | [2 Free Realistic Flipbook Particle Explosions](https://devforum.roblox.com/t/2-free-realistic-flipbook-particle-explosions/3035597) | Deux explosions réalistes en flipbook, rendues open source | Open source selon l'auteur | Explosion / onde de choc au lancer |
| 3 | [Kenney Particle Pack](https://kenney.nl/assets/particle-pack) | 80 textures de particules 512 × 512 (feu, fumée, magie, étincelles, électricité) | CC0 (domaine public, usage commercial libre) | Traînée en vol, étincelles, étoiles |
| 4 | [Kenney Smoke Particles](https://kenney.nl/assets/smoke-particles) | ~70 textures de fumée, explosion, flash, bouffée blanche | CC0 | Nuages traversés, fumée de catapulte, atterrissage |
| 5 | [VFX Editor](https://devforum.roblox.com/t/vfx-editor-all-your-vfx-needs-in-one/3103467) | Plugin Studio pour créer et animer des VFX | Gratuit via GitHub (4,99 $ sur le Marketplace) | Outil pour assembler et régler nos effets |

Compléments CC0 : [Explosion spritesheet (OpenGameArt)](https://opengameart.org/content/explosion-spritesheet) (« use for free, no credit needed »), [Particle Pack 80 sprites](https://opengameart.org/content/particle-pack-80-sprites). Les packs BuiltByBit marqués « open source » sont payants : écartés.

## Plan B : les faire nous-mêmes

| Option | Avantages | Limites |
|---|---|---|
| **Directement dans Studio** (ParticleEmitter avec Flipbook, Beam, Trail, PointLight) par Claude/Codex via le MCP Studio, textures CC0 ci-dessus | Rapide, réglable en jeu, léger pour le mobile, pas d'outil en plus | Qualité dépend des textures et du réglage (le Discord le confirme : sans contexte, résultat moyen) |
| **Blender** (+ Blender MCP) pour fabriquer des flipbooks et meshes sur mesure | Effets uniques, style maîtrisé | Blender n'est pas installé sur la tour ; plus long ; chaque texture doit être importée dans Roblox |

**Recommandation : Studio + textures gratuites.** On prend les explosions flipbook et la bibliothèque Yuruzuu comme base, on habille avec les textures Kenney, et Codex règle couleurs par rareté, durées et nombre de particules dans Studio. Blender seulement plus tard, pour 1 ou 2 effets signature si le jeu marche.

## Règles d'intégration
- Mobile d'abord : peu de particules par émetteur, durée courte, désactiver ce qui est hors champ.
- Une couleur par rareté (commun gris, rare bleu, épique violet, légendaire or) appliquée à l'éclat de capsule et à l'aura.
- Trail pour la traînée en vol, Beam pour les rayons, ParticleEmitter Flipbook pour explosions et fumées.
- Garder un fichier `CREDITS.md` avec la source et la licence de chaque texture.
