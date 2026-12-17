[délégué : gemini-3.5-flash-lite]
Voici l'analyse des textes affichés au joueur dans les fichiers fournis (`Hud.luau`, `BallMenu.luau`, `Collection.luau`). Notez que de nombreux textes utilisent des dictionnaires de localisation externes (`TextConfig`, `Balls.text`), mais certains sont traduits directement en dur dans le code (notamment les raretés dans `BallMenu.luau`).

### Tableau Clé / FR / EN

| Fichier & Source | Clé / Identifiant | Français (FR) | Anglais (EN) |
| :--- | :--- | :--- | :--- |
| **BallMenu.luau** | `RARITY_NAME.Common` | Commun | Common |
| **BallMenu.luau** | `RARITY_NAME.Uncommon` | Peu commun | Uncommon |
| **BallMenu.luau** | `RARITY_NAME.Rare` | Rare | Rare |
| **BallMenu.luau** | `RARITY_NAME.Epic` | Épique | Epic |
| **BallMenu.luau** | `RARITY_NAME.Legendary` | Légendaire | Legendary |
| **BallMenu.luau** | `RARITY_NAME.Mythic` | Mythique | Mythic |
| **BallMenu.luau** | `RARITY_NAME.Diamond` | Diamant | Diamond |
| **BallMenu.luau** | `RARITY_NAME.Secret` | `***` | `***` |
| **BallMenu.luau** | `words.*` (via `Balls.text`) | *Géré par le module externe `Balls.lua`* | *Géré par le module externe `Balls.lua`* |
| **Hud.luau** | `lang.*` (via `TextConfig`) | *Géré par le module externe `Text.lua`* | *Géré par le module externe `Text.lua`* |
| **Collection.luau** | `lang.*` (via `TextConfig`) | *Géré par le module externe `Text.lua`* | *Géré par le module externe `Text.lua`* |

---

### Textes en dur (Hardcoded texts) trouvés dans le code

Ces textes sont écrits directement dans les scripts Lua au lieu d'utiliser un système de localisation centralisé :

1. **`KickABall/src/client/Hud.luau`** :
   * Ligne 294 : `badge = "!"` (Badge de notification sur le bouton Pass).
   * Ligne 427 : `"$0/s"` (Valeur par défaut du compteur de revenu passif).
   * Lignes 23 & 61 : Suffixes numériques abbreviés : `"", "K", "M", "B", "T", "Qa", "Qi"`.

2. **`KickABall/src/client/BallMenu.luau`** :
   * Ligne 130 & autres : `"$"` (Préfixe monétaire pour les prix des ballons, ex: `"$" .. compact(ball.price)`).
   * Ligne 214 : `" • "` (Séparateur visuel entre le niveau et la rareté).
   * Ligne 61 : Suffixes numériques : `"", "K", "M", "B"`.

3. **`KickABall/src/client/Collection.luau`** :
   * Lignes 164 & 172 : `"???"` (Texte affiché pour les cartes de footballeurs non découvertes/verrouillées).
   * Ligne 274 : `"9+"` (Seuil maximum affiché sur le badge de notification de collection).
   * Ligne 441 : `"  •  "` (Séparateur visuel dans les notifications de composition).
