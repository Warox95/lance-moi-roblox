[délégué : gemini-3.5-flash-lite]
Voici l'analyse des textes affichés au joueur, des clés de localisation et des textes en dur trouvés dans les fichiers fournis (`Hud.luau`, `BallMenu.luau` et `Collection.luau`).

---

### 1. Tableau des Textes et Clés de Localisation (Clé / FR / EN)

*Note : Les textes provenant de configurations externes (`TextConfig`, `Balls.text`) utilisent les clés référencées dans le code source.*

| Fichier / Référence | Clé ou Source | Français (FR) | Anglais (EN) |
| :--- | :--- | :--- | :--- |
| **Hud.luau** | `lang.meters` | m (mètres) *(fourni par TextConfig)* | m (meters) *(fourni par TextConfig)* |
| **Hud.luau** | `lang.record` | Record *(fourni par TextConfig)* | Record *(fourni par TextConfig)* |
| **Hud.luau** | `lang.perSecond` | /s *(fourni par TextConfig)* | /s *(fourni par TextConfig)* |
| **Hud.luau** | `lang.shop` | Boutique *(fourni par TextConfig)* | Shop *(fourni par TextConfig)* |
| **Hud.luau** | `lang.pass` | Pass *(fourni par TextConfig)* | Pass *(fourni par TextConfig)* |
| **Hud.luau** | `lang.team` | Équipe *(fourni par TextConfig)* | Team *(fourni par TextConfig)* |
| **Hud.luau** | `lang.soon` | Bientôt *(fourni par TextConfig)* | Soon *(fourni par TextConfig)* |
| **BallMenu.luau** | `RARITY_NAME.Common` | Commun | Common |
| **BallMenu.luau** | `RARITY_NAME.Uncommon` | Peu commun | Uncommon |
| **BallMenu.luau** | `RARITY_NAME.Rare` | Rare | Rare |
| **BallMenu.luau** | `RARITY_NAME.Epic` | Épique | Epic |
| **BallMenu.luau** | `RARITY_NAME.Legendary` | Légendaire | Legendary |
| **BallMenu.luau** | `RARITY_NAME.Mythic` | Mythique | Mythic |
| **BallMenu.luau** | `RARITY_NAME.Diamond` | Diamant | Diamond |
| **BallMenu.luau** | `RARITY_Name.Secret` | \*\*\* | \*\*\* |
| **BallMenu.luau** | `Balls.text` (`words.*`) | *(Géré via `Balls.text[lang]`)* | *(Géré via `Balls.text[lang]`)* |
| **Collection.luau** | `lang.card_locked` | Verrouillé *(via TextConfig)* | Locked *(via TextConfig)* |
| **Collection.luau** | `lang.lineup_starter` | Titulaire *(via TextConfig)* | Starter *(via TextConfig)* |
| **Collection.luau** | `lang.card_place` | Placer *(via TextConfig)* | Place *(via TextConfig)* |
| **Collection.luau** | `lang.collection` | Collection *(via TextConfig)* | Collection *(via TextConfig)* |

*(Pour les autres textes de Collection.luau, le fichier étant coupé à la fin, les clés exactes de `TextConfig` ne sont pas entièrement affichées).*

---

### 2. Textes en dur (Hardcoded) trouvés dans le code

Les éléments suivants sont écrits directement en dur dans le code source et affichés ou utilisés pour l'interface joueur :

*   **`KickABall/src/client/Hud.luau`** :
    *   `$0/s` : Ligne 398 (Valeur par défaut du compteur de revenus passifs).
    *   `!` : Ligne 333 (Badge de notification sur le bouton "Pass").
    *   `0` / `1` : Lignes 396-397 (Valeurs initiales par défaut des compteurs d'argent et de puissance).
*   **`KickABall/src/client/BallMenu.luau`** :
    *   `$` : Ligne 125 (Préfixe monétaire durodé dans `entry.label.Text = "$" .. compact(ball.price)`).
*   **`KickABall/src/client/Collection.luau`** :
    *   `???` : Ligne 144 (Texte affiché sur les cartes de footballeurs non trouvés/verrouillés).
    *   `9+` : Ligne 330 (Affichage du badge lorsque le nombre d'éléments non vus dépasse 9).

*Note : Les noms d'instances Roblox (`Name = "HudGui"`, `Name = "Cards"`, etc.) n'étant pas affichés directement à l'écran du joueur, ils ne sont pas répertoriés comme des textes joueur.*
