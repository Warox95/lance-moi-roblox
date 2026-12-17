[délégué : gemini-3.5-flash-lite]
Voici le tableau récapitulatif des textes affichés au joueur trouvés dans les fichiers fournis (`Hud.luau`, `BallMenu.luau`, `Collection.luau`), incluant leur traduction FR/EN (lorsqu'elle est présente ou référencée via les tables de configuration) et le signalement des **textes en dur**.

### Tableau des textes et traductions

| Fichier : Ligne | Clé / Référence | Français (FR) | Anglais (EN) | Type / Remarque |
| :--- | :--- | :--- | :--- | :--- |
| **Hud.luau:54** | `lang.meters` | Mètres (implicite via config) | Meters (implicite via config) | Localisé (via `TextConfig`) |
| **Hud.luau:74** | `lang.record` | Record (implicite via config) | Record (implicite via config) | Localisé (via `TextConfig`) |
| **Hud.luau:167** | `lang.perSecond` | /s (ou par seconde) | /s (or per second) | Localisé (via `TextConfig`) |
| **Hud.luau:204** | `lang.objectiveNext` | Prochain objectif... | Next objective... | Localisé (via `TextConfig`) |
| **Hud.luau:207** | `lang.baseFull` | Base pleine ! | Base full! | Localisé (via `TextConfig`) |
| **Hud.luau:234** | `lang.soon` | Bientôt | Soon | Localisé (via `TextConfig`) |
| **Hud.luau:254** | `lang.shop` | Boutique | Shop | Localisé (via `TextConfig`) |
| **Hud.luau:255** | `lang.pass` | Pass | Pass | Localisé (via `TextConfig`) |
| **Hud.luau:256** | `lang.team` | Équipe | Team | Localisé (via `TextConfig`) |
| **Hud.luau:298** | `lang.objectiveFirst` | Premier objectif... | First objective... | Localisé (via `TextConfig`) |
| **Hud.luau:258** | *(Texte en dur)* | **`!`** | **`!`** | 🔴 **Texte en dur** (Badge du Pass) |
| **Hud.luau:167, 378** | *(Texte en dur)* | **`$`** / **`+`** | **`$`** / **`+`** | 🔴 **Texte en dur** (Symboles monétaires/incrément) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Common` | Commun | Common | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Uncommon` | Peu commun | Uncommon | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Rare` | Rare | Rare | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Epic` | Épique | Epic | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Legendary` | Légendaire | Legendary | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Mythic` | Mythique | Mythic | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Diamond` | Diamant | Diamond | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:36-57** | `RARITY_NAME.Secret` | `***` | `***` | Localisé (Dictionnaire du fichier) |
| **BallMenu.luau:61** | `words.*` (ex: `equipped`, `equip`, `bonus`, etc.) | *Défini dans `Balls.text` externe* | *Défini dans `Balls.text` externe* | ⚠️ Pas trouvé (délégué au module externe `Balls.luau`) |
| **BallMenu.luau:143** | *(Texte en dur)* | **`$`** | **`$`** | 🔴 **Texte en dur** (Préfixe de prix du ballon) |
| **Collection.luau:24** | `lang.*` (ex: `card_locked`, `lineup_starter`, etc.) | *Défini dans `TextConfig` externe* | *Défini dans `TextConfig` externe* | ⚠️ Pas trouvé (délégué au module externe `TextConfig`) |
| **Collection.luau:157** | *(Texte en dur)* | **`???`** | **`???`** | 🔴 **Texte en dur** (Indicateur de carte verrouillée) |
| **Collection.luau:336** | *(Texte en dur)* | **`9+`** | **`9+`** | 🔴 **Texte en dur** (Badge numérique max de notification) |
| **Collection.luau:481** | *(Texte en dur)* | **`  •  `** | **`  •  `** | 🔴 **Texte en dur** (Séparateur de notification) |

---

### Signalement détaillé des textes en dur (Hardcoded Texts) :
1. **`Hud.luau:258`** : Le caractère `!` affiché sur le badge du bouton Pass.
2. **`Hud.luau:167 & 378`** : Les symboles `$` et `+` intégrés directement dans les chaînes d'affichage de devises et d'incréments (`+{compact(value)} $...`).
3. **`BallMenu.luau:143`** : Le symbole `$` préfixant le prix des ballons non possédés (`"$" .. compact(ball.price)`).
4. **`Collection.luau:157`** : La chaîne `???` affichée sur les cartes de footballeurs non découvertes.
5. **`Collection.luau:336`** : La chaîne `9+` affichée lorsque le compteur de notifications dépasse 9.
6. **`Collection.luau:481`** : Le séparateur visuel `  •  ` utilisé dans les messages de notification du lineup.
