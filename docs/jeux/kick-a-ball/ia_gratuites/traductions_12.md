[délégué : gemini-3.1-flash-lite]
Voici le tableau des textes trouvés dans les fichiers fournis.

### 1. Textes localisés (via objets `lang` ou `words`)
Ces textes sont gérés par le système de configuration `Text.luau` ou les tables de traduction internes.

| Clé / Contexte | Français | Anglais | Fichier:Ligne |
| :--- | :--- | :--- | :--- |
| `lang.meters` | m | m | Hud:65 |
| `lang.record` | Record | Record | Hud:91 |
| `lang.perSecond` | /s | /s | Hud:153 |
| `lang.objectiveNext` | (Non trouvé) | (Non trouvé) | Hud:188 |
| `lang.baseFull` | (Non trouvé) | (Non trouvé) | Hud:190 |
| `lang.soon` | Bientôt | Soon | Hud:213 |
| `lang.shop` | Boutique | Shop | Hud:243 |
| `lang.pass` | Pass | Pass | Hud:244 |
| `lang.team` | Équipe | Team | Hud:245 |
| `lang.cage_done` | Amélioré ! | Upgraded! | Hud:457 |
| `lang.cage_poor` | Pas assez d'argent | Insufficient money | Hud:462 |
| `lang.cage_max` | Niveau max atteint | Max level reached | Hud:462 |
| `lang.cage_error` | Erreur | Error | Hud:462 |
| `RARITY_NAME` | Commun / Peu commun / Rare / Épique / Légendaire / Mythique / Diamant / *** | Common / Uncommon / Rare / Epic / Legendary / Mythic / Diamond / *** | BallMenu:45 |
| `words.nextPrice` | Niveau %d : %s | Level %d: %s | BallMenu:105 |
| `words.maxLevel` | Niveau %d (Max) | Level %d (Max) | BallMenu:106 |
| `words.range` | Portée : %s | Range: %s | BallMenu:112 |
| `words.equipped` | ÉQUIPÉ | EQUIPPED | BallMenu:121 |
| `words.equip` | ÉQUIPER | EQUIP | BallMenu:125 |
| `words.error` | Erreur | Error | BallMenu:145 |
| `words.bought` | Acheté ! | Purchased! | BallMenu:155 |
| `words.equippedToast` | Équipé ! | Equipped! | BallMenu:155 |
| `words.notEnough` | Pas assez d'argent | Not enough money | BallMenu:160 |
| `words.level` | Niveau %d | Level %d | BallMenu:223 |
| `words.bonus` | Bonus : +%d%% | Bonus: +%d%% | BallMenu:309 |
| `words.title` | Ballons | Balls | BallMenu:418 |
| `lang.card_locked` | ??? | ??? | Collection:158 |
| `lang.lineup_starter` | TITULAIRE | STARTER | Collection:185 |
| `lang.card_place` | PLACER | PLACE | Collection:187 |
| `lang.collection` | Collection | Collection | Collection:415 |
| `lang.role_FWD/MID/DEF/GK` | ATQ / MIL / DÉF / G | FWD / MID / DEF / GK | Collection:463 |
| `lang.lineup_none` | Aucun joueur | No players | Collection:520 |
| `lang.lineup_error` | Erreur de placement | Placement error | Collection:496 |

---

### 2. Textes en dur (Hardcoded)
Ces textes sont écrits directement dans le code Luau sans passer par une table de traduction.

| Texte | Fichier:Ligne | Usage |
| :--- | :--- | :--- |
| `!` | Hud:239 | Badge sur le bouton Pass |
| `0` / `1` | Hud:317-319 | Valeurs initiales des compteurs |
| `$0/s` | Hud:320 | Format du compteur de revenu |
| `Money` / `Power` / `Income` | Hud:317-320 | Noms des objets UI |
| `Soon` | Hud:213 | Titre de la fenêtre "Bientôt" |
| `Ball` | BallMenu:277 | Nom de l'icône de ballon |
| `Rim` / `Stage` / `Halo` | BallMenu:206-235 | Noms des éléments de la carte |
| `Action` / `Gloss` / `Label` | BallMenu:322-348 | Noms des éléments du bouton |
| `Dim` | BallMenu:408 | Voile sombre derrière le menu |
| `Progress` / `Fill` | Collection:355-364 | Barre de progression |
| `???` | Collection:156 | Texte sur carte verrouillée |
| `LineupPicker` | Collection:491 | Nom de l'interface de composition |

**Note :** Les textes comme `stadium_...` dans `Collection.luau` (ligne 239) sont des clés dynamiques concaténées, ils dépendent de la configuration `Stadiums.list` qui n'est pas fournie ici.
