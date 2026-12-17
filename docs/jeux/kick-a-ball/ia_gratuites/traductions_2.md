[délégué : gemini-3.5-flash-lite]
Voici le tableau de correspondance des clés, des traductions Français (FR) et Anglais (EN), ainsi que le signalement des textes en dur trouvés dans les fichiers fournis.

*Note : De nombreux textes textuels proviennent de fichiers de configuration externes (`ReplicatedStorage.Shared.Config.Text` et `ReplicatedStorage.Shared.Config.Balls`). Leurs libellés exacts sont listés ci-dessous selon les données disponibles dans les scripts.*

### Tableau des Textes (Clé / FR / EN)

| Clé / Source | Français (FR) | Anglais (EN) | Fichier / Origine |
| :--- | :--- | :--- | :--- |
| `lang.meters` | m | m | `Hud.luau` (via TextConfig) |
| `lang.record` | Record | Record | `Hud.luau` (via TextConfig) |
| `lang.perSecond` | /s | /s | `Hud.luau` (via TextConfig) |
| `lang.soon` | Bientôt | Soon | `Hud.luau` (via TextConfig) |
| `lang.shop` | Boutique | Shop | `Hud.luau` (via TextConfig) |
| `lang.pass` | Pass | Pass | `Hud.luau` (via TextConfig) |
| `lang.team` | Équipe | Team | `Hud.luau` (via TextConfig) |
| `RARITY_NAME.Common` | Commun | Common | `BallMenu.luau:38` |
| `RARITY_NAME.Uncommon` | Peu commun | Uncommon | `BallMenu.luau:38` |
| `RARITY_NAME.Rare` | Rare | Rare | `BallMenu.luau:38` |
| `RARITY_NAME.Epic` | Épique | Epic | `BallMenu.luau:38` |
| `RARITY_NAME.Legendary` | Légendaire | Legendary | `BallMenu.luau:38` |
| `words.equipped` / `equip` | Équipé / Équiper (explicite via `Balls.text`) | Equipped / Equip | `BallMenu.luau` (via Balls.text) |
| `lang.card_locked` | *Non spécifié en dur* (provenance TextConfig) | *Non spécifié en dur* | `Collection.luau` |
| `lang.lineup_starter` | Titulaire | Starter | `Collection.luau` |
| `lang.card_place` | Placer | Place | `Collection.luau` |
| `lang.collection` | Collection | Collection | `Collection.luau` |
| `lang.role_FWD` / `MID` / `DEF` / `GK` | Rôles (Attaquant / Milieu / Défenseur / Gardien - *selon config*) | FWD / MID / DEF / GK | `Collection.luau` |

---

### Textes en dur (Hardcoded Texts)

Les chaînes de caractères suivantes sont écrites directement dans le code source et affichées ou utilisées pour le joueur (non internationalisées directement dans ces scripts) :

1. **`Hud.luau`** :
   - `"!"` : Utilisé comme badge sur le bouton du Pass (ligne 268).
   - `"$"` : Symbole monétaire utilisé pour l'affichage du revenu (`+{compact(value)} ${lang.perSecond}`, ligne 121).
   - Suffixes numériques : `""`, `"K"`, `"M"`, `"B"`, `"T"`, `"Qa"`, `"Qi"` (lignes 25 et 41).

2. **`BallMenu.luau`** :
   - `"$"` : Préfixe de prix pour les ballons non possédés (`"$" .. compact(ball.price)`, ligne 140).
   - Suffixes numériques : `""`, `"K"`, `"M"`, `"B"` (ligne 90).

3. **`Collection.luau`** :
   - `"???"` : Texte affiché sur les cartes de joueurs non débloquées/trouvées (ligne 185).
   - `"9+"` : Texte du badge de notification lorsque le nombre d'éléments non vus dépasse 9 (ligne 353).
   - Formats dynamiques : `"{done}/{total}"` (progression), `"{seen}/{#own}"` (compteur par stade).
