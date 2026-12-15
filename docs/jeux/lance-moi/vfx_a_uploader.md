# Textures VFX à uploader (Kenney, CC0)

Sans upload, le jeu utilise déjà les textures intégrées à Roblox (`rbxasset://textures/particles/…`). Ces textures Kenney rendent les effets plus beaux. Après upload (Creator Dashboard ou Asset Manager), coller l'id `rbxassetid://…` dans `src/shared/Config/Vfx.luau`, table `kenney`.

| Emplacement (`Vfx.kenney.…`) | Fichier à prendre | Pack | Usage |
|---|---|---|---|
| `explosion` (flipbook 4×4) | planche 4×4 assemblée depuis `explosion00.png` … `explosion08.png` | [Smoke Particles](https://kenney.nl/assets/smoke-particles) | Flash du lancer, de l'atterrissage et des capsules |
| `puff` (flipbook 4×4) | planche 4×4 assemblée depuis `whitePuff00.png` … `whitePuff24.png` | [Smoke Particles](https://kenney.nl/assets/smoke-particles) | Poussière au lancer et à l'atterrissage |
| `star` (image seule) | `star_06.png` | [Particle Pack](https://kenney.nl/assets/particle-pack) | Étincelles (lancer, capsules, fête) |
| `trace` (image seule) | `trace_01.png` | [Particle Pack](https://kenney.nl/assets/particle-pack) | Texture de la traînée en vol |

Règles : 512 × 512 max (1024 pour une planche 4×4), fond transparent, un seul upload par fichier. Crédit déjà noté dans `TIERS.md`.
