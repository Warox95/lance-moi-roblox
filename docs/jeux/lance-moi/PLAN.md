# Lance-moi ! · plan de dev par étapes et cahier technique du prototype

Répartition : Claude pilote (design, décisions, relecture finale) · Codex écrit l'essentiel du code et le vérifie · IA gratuites (`tools/delegue.py`) font les premiers jets (noms, textes, listes).

## Étapes (4 à 6 semaines)
| Étape | Contenu | Fin quand |
|---|---|---|
| **S1 · Prototype gris** (en cours) | bases des joueurs, lanceur à jauge, vol vers le haut, 8 couches, orbes et capsules, butin du sommet, socles qui rapportent, 4 améliorations, sauvegarde | une partie complète se joue dans Studio : lancer → drop → socle → amélioration → couche suivante |
| S2 · Ressenti | ciel qui change avec l'altitude, VFX, sons, caméra, chute ragdoll, UI style anime, modèles des 56 trouvailles (simples) | « le lancer fait plaisir » sur mobile |
| S3 · Rétention | Carnet avec probabilités et récompenses de couche, gains hors ligne, Saut quantique (renaissance), quêtes du jour, classement d'altitude, annonces serveur, entonnoir AnalyticsService | J1/J7 jouables |
| S4 · Beau jeu et boutique | décors par couche (skill `roblox-beau-jeu`), pass ×2 argent / socles VIP / traînées, ProcessReceipt idempotent, miniatures et icône | revue Codex adversariale des achats et du DataStore OK |
| S5 · Test fermé | amis testeurs, équilibrage, mobile, perfs | taux de rebond et durée de session acceptables |
| S6 · Sortie | publication (avec l'accord de l'utilisateur), événement de Noël/hiver | — |

## Cahier technique S1 (ce que Codex code)

### Arborescence (Rojo, `default.project.json` inchangé)
- `src/shared/` → `ReplicatedStorage.Shared`
  - `Config/Layers.luau` : 8 couches `{id, name, startY, skyColor, rarityRange}` (voir GDD).
  - `Config/Items.luau` : les 56 trouvailles `{id, name, layer, rarity, color, desc}` + `ByLayer`.
  - `Config/Rarities.luau` : ordre, couleurs, base de revenu (1, 2, 5, 12, 30, 80, 250), poids de base (Commun 100, Peu commun 45, Rare 18, Épique 6, Légendaire 2, Mythique 0,5, Cosmique 0,1).
  - `Config/Upgrades.luau` : Puissance (max 20, coût 30 × 1,65^(n−1)), Aimant (max 10, rayon 6 + 2n, coût 60 × 1,8^n), Chance (max 10, coût 150 × 2^n), Socles (4 → 16, coût 100 × 2,2^(socles−4)).
  - `Flight.luau` (fonctions pures, partagées) : `apogee(power, quality)`, `ascentTime(apogee)`, `altitudeAt(plan, t)` (montée ease-out quadratique, chute 2,5 s, parachute 2 s), `totalTime(plan)`, `chargeQuality(elapsed)` (onde triangulaire période 1,6 s, zone ≥ 0,85 → 1).
  - `Loot.luau` : `roll(layerIndex, luckLevel, rng)` → itemId ; poids × (1 + 0,12 × chance)^(indexRareté−1).
  - `Economy.luau` : `incomeOf(itemId)` = base(rareté) × 1,8^(couche−1) ; `sellValue` = 20 × revenu.
- `src/server/` → `ServerScriptService.Server`
  - `Main.server.luau` : crée `ReplicatedStorage.Remotes`, démarre les services.
  - `PlayerData.luau` : profil `{v=1, cash, power=1, magnet=0, luck=0, slots=4, inv={[id]=n}, placed={[slot]=id}, seen={[id]=true}, best=0, launches=0}`. `UpdateAsync`, 3 essais espacés, sauvegarde toutes les 60 s, `PlayerRemoving`, `BindToClose`. Si le chargement échoue : profil de session non sauvegardé (jamais écraser avec un profil vide). En Studio sans accès API : avertissement et mode mémoire.
  - `World.luau` : construit le monde gris par code si absent (`workspace.LanceMoi`) : hub central, 8 bases en cercle (plateforme 60×60, pad lanceur, socles en grille, panneau propriétaire), décors de couches simples (nuages en boules blanches, voiles néon de l'Aurore, satellites, lune, planète rouge, anneaux, nébuleuse) au-dessus de la zone.
  - `Plots.luau` : attribue une base libre à l'arrivée, la libère au départ, fait apparaître le joueur sur sa base, met à jour les socles (modèle simple coloré + nom + rareté, ProximityPrompt « Retirer »).
  - `Launch.luau` : remotes `ChargeStart`, `Release`, `Collect(pickupId)`. Qualité = `chargeQuality(temps serveur entre ChargeStart et Release)`. Plan de vol serveur `{start, apogee, tUp, total, pickups, topRoll}` envoyé au client par `Launched`. Orbes : une toutes les 1,2 s de montée, une capsule sur quatre (au moins une), position = colonne du pad + décalage latéral ≤ 30. `Collect` accepté une seule fois, si l'écart de temps est dans [−0,3 s ; +1,5 s] et la distance horizontale ≤ rayon d'aimant + 8. Capsule → `Loot.roll` de sa couche ; pièce → argent de la couche. Butin du sommet accordé au lancement (résultat fixé par le serveur). Un seul vol à la fois, anti-spam des remotes.
  - `Economy.luau` (serveur) : revenu des socles chaque seconde ; remotes `Place(itemId)`, `Unplace(slot)`, `Sell(itemId)`, `Upgrade(kind)` avec toutes les vérifications ; `leaderstats` (Argent, Record).
  - Remote `State` : le serveur pousse l'état du profil au client à chaque changement ; `Toast` pour les messages (drop, couche, annonce Légendaire+ à tout le serveur).
- `src/client/` → `StarterPlayerScripts.Client`
  - `Main.client.luau` : démarre les contrôleurs.
  - `FlightController.luau` : à `Launched`, `PlatformStand`, place le HRP chaque frame à `colonne + décalage latéral + altitudeAt(t)` (vitesse annulée), déplacement latéral avec `Humanoid.MoveDirection` à 45 studs/s, caméra sous le joueur qui regarde vers le haut, orbes dessinées localement, `Collect` quand une orbe est dans le rayon. Ciel : `Lighting` et `Atmosphere` interpolés selon l'altitude (bleu → noir étoilé). Atterrissage : rendre le contrôle.
  - `Hud.luau` : argent, altimètre vertical avec les couches et la suivante, bouton « LANCE-MOI ! » (maintenir, aussi touche F) avec jauge et zone dorée, bannière de couche, toasts colorés par rareté, panneaux « Collection » (cliquer = poser / vendre un doublon) et « Améliorer », aides de départ (lancer → poser → améliorer). UI construite par code, lisible sur mobile.

### Contraintes
- `--!strict` quand c'est simple, sinon pas de mode. `stylua src` et `selene src` sans erreur, `rojo build` OK.
- Aucun achat Robux, rien de publié.
