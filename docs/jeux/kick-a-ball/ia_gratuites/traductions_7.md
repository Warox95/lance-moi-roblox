[délégué : gemini-3.1-flash-lite]
Voici l'inventaire des textes affichés au joueur extraits des fichiers fournis.

### Tableau des traductions (Clé / FR / EN)

| Clé / Contexte | Français (FR) | Anglais (EN) | Fichier:Ligne |
| :--- | :--- | :--- | :--- |
| `lang.meters` | m | m | Hud:56 |
| `lang.record` | Record | Record | Hud:77 |
| `lang.perSecond` | /s | /s | Hud:147 |
| `lang.objectiveNext` | Objectif suivant | Next objective | Hud:180 |
| `lang.baseFull` | Base pleine ! | Base full! | Hud:182 |
| `lang.soon` | Bientôt disponible | Coming soon | Hud:233 |
| `lang.shop` | Boutique | Shop | Hud:270 |
| `lang.pass` | Pass | Pass | Hud:271 |
| `lang.team` | Équipe | Team | Hud:272 |
| `words.equipped` | Équipé | Equipped | BallMenu:115 |
| `words.equip` | Équiper | Equip | BallMenu:119 |
| `words.error` | Erreur | Error | BallMenu:137 |
| `words.bought` | Acheté | Bought | BallMenu:145 |
| `words.equippedToast` | Équipé | Equipped | BallMenu:145 |
| `words.notEnough` | Pas assez d'argent | Not enough money | BallMenu:147 |
| `words.bonus` | +%d%% distance | +%d%% distance | BallMenu:336 |
| `lang.card_locked` | Verrouillé | Locked | Collection:158 |
| `lang.lineup_starter` | TITULAIRE | STARTER | Collection:185 |
| `lang.card_place` | PLACER | PLACE | Collection:187 |
| `lang.collection` | Collection | Collection | Collection:404 |
| `lang.role_FWD` | ATT | FWD | Collection:455 |
| `lang.role_MID` | MIL | MID | Collection:456 |
| `lang.role_DEF` | DEF | DEF | Collection:457 |
| `lang.role_GK` | GB | GK | Collection:458 |
| `lang.lineup_error` | Erreur | Error | Collection:495 |
| `lang.lineup_removed` | Retiré | Removed | Collection:491 |
| `lang.lineup_tooFast` | Trop rapide | Too fast | Collection:496 |
| `lang.lineup_income` | +%d/s | +%d/s | Collection:500 |
| `lang.lineup_none` | Aucun | None | Collection:543 |
| `lang.lineup_free` | Libre | Free | Collection:572 |
| `lang.lineup_remove` | Retirer | Remove | Collection:582 |
| `lang.lineup_pickSlot` | Choisir un emplacement | Pick a slot | Collection:590 |
| `lang.lineup_pickPlayer` | Choisir un joueur | Pick a player | Collection:616 |

---

### Textes en dur (Hardcoded)
Ces textes ne sont pas localisés via des fichiers de configuration et sont écrits directement dans le code Luau :

**KickABall/src/client/Hud.luau**
*   `"!"` (Badge du bouton Pass, ligne 264)
*   `"0"`, `"1"`, `"$0/s"` (Valeurs initiales des compteurs, lignes 314-316)
*   `"Soon"` (Nom de l'instance de texte dans le panneau, ligne 233)
*   `"Money"`, `"Power"`, `"Income"` (Noms des lignes de compteurs, lignes 314-316)
*   `"Record"` (Nom de l'instance de texte, ligne 324)

**KickABall/src/client/BallMenu.luau**
*   `"Common"`, `"Uncommon"`, `"Rare"`, `"Epic"`, `"Legendary"`, `"Mythic"`, `"Diamond"`, `"Secret"` (Noms des raretés, lignes 27-36)
*   `"$"` (Préfixe de prix, ligne 123)

**KickABall/src/client/Collection.luau**
*   `"???"` (Texte sur carte verrouillée, ligne 155)
*   `"TITULAIRE"`, `"PLACER"` (Utilisés dans les fonctions `chip`, lignes 185, 187)
*   `"Figure"`, `"Cell"`, `"Place"`, `"PlaceChip"`, `"Starter"`, `"Stadium"`, `"Grid"`, `"Progress"`, `"Fill"`, `"Scroll"`, `"LineupPicker"` (Noms d'instances GUI, divers)

*Note : Les noms de stades (ex: `stadium_...`) sont dynamiques dans `Collection.luau` (ligne 438) et dépendent de la configuration `Stadiums.list`.*
