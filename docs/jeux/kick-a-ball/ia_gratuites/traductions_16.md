[délégué : gemini-3.1-flash-lite]
Voici le tableau des textes affichés au joueur extraits des fichiers fournis.

### Tableau des textes (Localisation et Interface)

| Clé / Source | Français | Anglais |
| :--- | :--- | :--- |
| `lang.meters` | m | m |
| `lang.record` | Record | Record |
| `lang.perSecond` | $/s | $/s |
| `lang.objectiveNext` | Objectif suivant | Next objective |
| `lang.baseFull` | Base remplie ! | Base full! |
| `lang.soon` | Bientôt disponible | Coming soon |
| `lang.shop` | Boutique | Shop |
| `lang.pass` | Pass | Pass |
| `lang.team` | Équipe | Team |
| `lang.objectiveFirst` | Objectif initial | Initial objective |
| `RARITY_NAME` (Common) | Commun | Common |
| `RARITY_NAME` (Uncommon) | Peu commun | Uncommon |
| `RARITY_NAME` (Rare) | Rare | Rare |
| `RARITY_NAME` (Epic) | Épique | Epic |
| `RARITY_NAME` (Legendary) | Légendaire | Legendary |
| `words.equipped` | Équipé | Equipped |
| `words.equip` | Équiper | Equip |
| `words.error` | Erreur | Error |
| `words.bought` | Acheté ! | Bought! |
| `words.equippedToast` | Équipé ! | Equipped! |
| `words.notEnough` | Pas assez d'argent | Not enough money |
| `words.bonus` | +%d%% distance | +%d%% distance |
| `lang.card_locked` | ??? | ??? |
| `lang.lineup_starter` | TITULAIRE | STARTER |
| `lang.card_place` | PLACER | PLACE |
| `lang.role_FWD` | ATT | FWD |
| `lang.role_MID` | MIL | MID |
| `lang.role_DEF` | DÉF | DEF |
| `lang.role_GK` | GDB | GK |
| `lang.lineup_removed` | Retiré du terrain | Removed from lineup |
| `lang.lineup_tooFast` | Trop rapide | Too fast |
| `lang.lineup_income` | +%d $/s | +%d $/s |
| `lang.lineup_none` | Aucun joueur | No players |
| `lang.lineup_remove` | Retirer | Remove |
| `lang.lineup_pickSlot` | Choisir un emplacement | Pick a slot |
| `lang.lineup_pickPlayer` | Choisir un joueur | Pick a player |
| `lang.lineup_prompt` | Gérer | Manage |
| `lang.lineup_object` | Socle | Pedestal |

---

### Textes en dur (Hardcoded)
Ces textes sont écrits directement dans le code Luau au lieu d'utiliser les fichiers de configuration (`TextConfig` ou `Balls.text`).

**Dans `Hud.luau` :**
*   `"!"` (Badge sur le bouton Pass)
*   `"0"` (Valeur initiale argent)
*   `"1"` (Valeur initiale puissance)
*   `"Soon"` (Nom de l'instance de texte dans `soonPanel`)

**Dans `BallMenu.luau` :**
*   `"$"` (Préfixe du prix)
*   `"???"` (Texte de rareté si non défini)
*   `"Lock"`, `"Name"`, `"Rarity"`, `"Stage"`, `"Streak"`, `"Halo"`, `"Preview"`, `"Rim"`, `"Slot"`, `"Action"`, `"Gloss"`, `"Label"`, `"Dim"`, `"Cards"` (Noms d'instances UI)
*   `"BallGui"`, `"BallMenuBlur"` (Noms d'objets)

**Dans `Collection.luau` :**
*   `"???"` (Texte de carte verrouillée)
*   `"Figure"`, `"Cell"`, `"Place"`, `"Starter"`, `"PlaceChip"`, `"Stadium"`, `"Progress"`, `"Fill"`, `"Scroll"`, `"CollectionButton"`, `"Badge"`, `"LineupPicker"`, `"LineupPrompt"` (Noms d'instances UI)

*Note : Les noms de stades (`stadium_...`) sont dynamiques et dépendent de la clé dans `Stadiums.list`.*
