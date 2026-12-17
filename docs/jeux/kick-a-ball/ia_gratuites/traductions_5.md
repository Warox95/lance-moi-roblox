[délégué : gemini-3.5-flash-lite]
Voici la traduction FR et EN des textes affichés au joueur extraits des fichiers fournis, ainsi que le signalement des textes en dur.

### Tableau des textes (Clé / FR / EN)

*Note : De nombreux textes proviennent de configurations externes (`TextConfig`, `Balls.text`, `Stadiums`), leurs traductions exactes dépendent de ces modules chargés dans les scripts.*

| Clé / Origine | Français (FR) | Anglais (EN) | Fichier / Référence |
| :--- | :--- | :--- | :--- |
| `lang.meters` | m *(mètres)* | m *(meters)* | `Hud.luau` (via `TextConfig`) |
| `lang.record` | Record | Record | `Hud.luau` (via `TextConfig`) |
| `lang.perSecond` | /s | /s | `Hud.luau` (via `TextConfig`) |
| `lang.soon` | Bientôt | Soon | `Hud.luau` |
| `lang.shop` | Boutique | Shop | `Hud.luau` (Bouton `Shop`) |
| `lang.pass` | Pass | Pass | `Hud.luau` (Bouton `Pass`) |
| `lang.team` | Équipe | Team | `Hud.luau` (Bouton `Team`) |
| `words.equipped` | Équipé | Equipped | `BallMenu.luau` (`Balls.text`) |
| `words.equip` | Équiper | Equip | `BallMenu.luau` (`Balls.text`) |
| `words.bonus` | *(Bonus de distance en %)* | *(Distance bonus in %)* | `BallMenu.luau` (`Balls.text`) |
| `words.error` | Erreur | Error | `BallMenu.luau` (`Balls.text`) |
| `words.bought` | Acheté ! | Bought! | `BallMenu.luau` (`Balls.text`) |
| `words.equippedToast` | Équipé ! | Equipped! | `BallMenu.luau` (`Balls.text`) |
| `words.notEnough` | Pas assez d'argent | Not enough money | `BallMenu.luau` (`Balls.text`) |
| `RARITY_NAME.Common` | Commun | Common | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Uncommon` | Peu commun | Uncommon | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Rare` | Rare | Rare | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Epic` | Épique | Epic | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Legendary` | Légendaire | Legendary | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Mythic` | Mythique | Mythic | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Diamond` | Diamant | Diamond | `BallMenu.luau` (`RARITY_NAME`) |
| `RARITY_NAME.Secret` | \*\*\* | \*\*\* | `BallMenu.luau` (`RARITY_NAME`) |
| `lang.card_locked` | Verrouillé *(selon trad)* | Locked *(selon trad)* | `Collection.luau` (via `TextConfig`) |
| `lang.card_place` | PLACER | PLACE | `Collection.luau` (via `TextConfig`) |
| `lang.lineup_starter` | TITULAIRE | STARTER | `Collection.luau` (via `TextConfig`) |
| `lang.lineup_free` | Libre | Free | `Collection.luau` (via `TextConfig`) |
| `lang.lineup_remove` | Retirer | Remove | `Collection.luau` (via `TextConfig`) |
| `lang.lineup_pickSlot` | Choisir un socle | Pick a slot | `Collection.luau` (via `TextConfig`) |
| `lang.lineup_pickPlayer` | Choisir un joueur | Pick a player | `Collection.luau` (via `TextConfig`) |

*(Pour les clés non détaillées textuellement dans le code source fourni comme `objectiveFirst`, `objectiveNext`, `baseFull`, le texte exact dépend de `TextConfig` : pas trouvé en dur dans ces fichiers).*

---

### Textes en dur (Hardcoded texts) trouvés dans le code

Les chaînes de caractères suivantes sont écrites directement en dur dans le code et affichées ou utilisées pour le joueur :

1. **`KickABall/src/client/Hud.luau`** :
   - `"!"` : Badge de notification sur le bouton Pass (ligne ~291).
   - `"$"` : Symbole monétaire utilisé dans le revenu par seconde (`+{compact(value)} $`, ligne ~139).
   - `"0"` et `"1"` : Valeurs initiales des compteurs d'argent et de puissance (lignes ~350, 351).

2. **`KickABall/src/client/BallMenu.luau`** :
   - `"$"` : Préfixe de prix pour les ballons non achetés (`$" .. compact(ball.price)`, ligne ~148).

3. **`KickABall/src/client/Collection.luau`** :
   - `"???"` : Texte affiché sur les cartes de footballeurs non encore découvertes (ligne ~149).
   - `"9+"` : Texte du badge de notification lorsque le nombre d'éléments non vus (`unseen`) dépasse 9 (ligne ~252).
   - `"  •  "` : Séparateur textuel dans les notifications de composition (ligne ~496).
