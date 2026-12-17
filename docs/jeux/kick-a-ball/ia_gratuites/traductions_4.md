[délégué : gemini-3.5-flash-lite]
Voici le tableau récapitulatif de tous les textes affichés au joueur trouvés dans les fichiers fournis (`Hud.luau`, `BallMenu.luau`, `Collection.luau`), avec leur traduction FR/EN et l'indication s'il s'agit de **textes en dur** (hardcodés dans le code) ou de **textes externalisés** (provenant de configurations comme `TextConfig` ou `Balls.text`).

| Clé / Source | Français (FR) | Anglais (EN) | Nature |
| :--- | :--- | :--- | :--- |
| **`Hud.luau`** | | | |
| `lang.meters` *(Hud.luau:58)* | m *(ou mètres selon config)* | m *(ou meters)* | Config (`TextConfig`) |
| `lang.record` *(Hud.luau:85)* | Record | Record | Config (`TextConfig`) |
| `lang.perSecond` *(Hud.luau:115)* | /s | /s | Config (`TextConfig`) |
| `lang.shop` *(Hud.luau:309)* | Boutique | Shop | Config (`TextConfig`) |
| `lang.pass` *(Hud.luau:310)* | Pass | Pass | Config (`TextConfig`) |
| `lang.team` *(Hud.luau:311)* | Équipe | Team | Config (`TextConfig`) |
| Indicateur monétaire `$` *(Hud.luau:115, etc.)* | $ | $ | **En dur** |
| Indicateur positif `+` *(Hud.luau:115)* | + | + | **En dur** |
| Badge Pass `!` *(Hud.luau:216)* | ! | ! | **En dur** |
| Compteurs initiaux `"0"`, `"1"` *(Hud.luau:338-339)* | 0 / 1 | 0 / 1 | **En dur** |
| Suffixes numériques `K, M, B, T, Qa, Qi` *(Hud.luau:24, 40)* | K, M, B, T, Qa, Qi | K, M, B, T, Qa, Qi | **En dur** (technique) |
| **`BallMenu.luau`** | | | |
| `RARITY_NAME.Common` *(BallMenu.Info)* | Commun | Common | Config (`RARITY_NAME`) |
| `RARITY_NAME.Uncommon` *(BallMenu.Info)* | Peu commun | Uncommon | Config (`RARITY_NAME`) |
| `RARITY_NAME.Rare` *(BallMenu.Info)* | Rare | Rare | Config (`RARITY_NAME`) |
| `RARITY_NAME.Epic` *(BallMenu.Info)* | Épique | Epic | Config (`RARITY_NAME`) |
| `RARITY_NAME.Legendary` *(BallMenu.Info)* | Légendaire | Legendary | Config (`RARITY_NAME`) |
| `RARITY_NAME.Mythic` *(BallMenu.Info)* | Mythique | Mythic | Config (`RARITY_NAME`) |
| `RARITY_NAME.Diamond` *(BallMenu.Info)* | Diamant | Diamond | Config (`RARITY_NAME`) |
| `RARITY_NAME.Secret` *(BallMenu.Info)* | \*\*\* | \*\*\* | Config (`RARITY_NAME`) |
| `words.equipped` *(BallMenu)* | Équipé | Equipped | Config (`Balls.text`) |
| `words.equip` *(BallMenu)* | Équiper | Equip | Config (`Balls.text`) |
| `words.bought` *(BallMenu)* | Acheté | Purchased | Config (`Balls.text`) |
| `words.notEnough` *(BallMenu)* | Pas assez d'argent | Not enough money | Config (`Balls.text`) |
| `words.error` *(BallMenu)* | Erreur | Error | Config (`Balls.text`) |
| Préfixe prix `$` *(BallMenu.luau:105)* | $ | $ | **En dur** |
| **`Collection.luau`** | | | |
| Texte carte verrouillée `"???"` *(Collection.luau:132)* | ??? | ??? | **En dur** |
| Badge compteur `"9+"` *(Collection.luau:282)* | 9+ | 9+ | **En dur** |
| Séparateur notif `"  •  "` *(Collection.luau:483)* |   •   |   •   | **En dur** |
| Séparateur sélecteur `" → "` *(Collection.luau:546, 574)* |  →  |  →  | **En dur** |
| `lang.card_locked` *(Collection.luau:134)* | Verrouillé *(ou équivalent)* | Locked *(ou équivalent)* | Config (`TextConfig`) |
| `lang.lineup_starter` *(Collection.luau:167)* | Titulaire | Starter | Config (`TextConfig`) |
| `lang.card_place` *(Collection.luau:169)* | Placer | Place | Config (`TextConfig`) |
| `lang.collection` *(Collection.luau:324)* | Collection | Collection | Config (`TextConfig`) |
| `lang.role_FWD`, `MID`, `DEF`, `GK` *(Collection.luau:430)* | Att / Mil / Déf / Gardien | FWD / MID / DEF / GK | Config (`TextConfig`) |
| `lang.lineup_free` *(Collection.luau:533)* | Libre | Free | Config (`TextConfig`) |
| `lang.lineup_remove` *(Collection.luau:538)* | Retirer | Remove | Config (`TextConfig`) |
| `lang.lineup_pickSlot` *(Collection.luau:546)* | Choisir un emplacement | Pick a slot | Config (`TextConfig`) |
| `lang.lineup_pickPlayer` *(Collection.luau:574)* | Choisir un joueur | Pick a player | Config (`TextConfig`) |
| `lang.lineup_prompt` *(Collection.luau:624)* | Placer | Place | Config (`TextConfig`) |

*Note : Les textes gérés via des tables de configuration externes (`TextConfig` et `Balls.text`) possèdent déjà leur gestion multilingue FR/EN dans le code source.*
