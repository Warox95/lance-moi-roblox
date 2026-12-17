[délégué : gemini-3.5-flash-lite]
Voici le tableau complet des textes affichés au joueur trouvés dans les fichiers fournis, incluant leur traduction FR/EN (quand elle provient de configurations ou de dictionnaires intégrés) et le signalement des **textes en dur** (hardcodés directement dans le code source).

### Tableau Clé / FR / EN des textes affichés

| Clé / Identifiant du texte | Français (FR) | English (EN) | Fichier : Ligne | Type / Remarque |
| :--- | :--- | :--- | :--- | :--- |
| **Valeur initiale compteur argent** | `0` | `0` | `Hud.luau:438` | **Texte en dur** |
| **Valeur initiale compteur puissance** | `1` | `1` | `Hud.luau:439` | **Texte en dur** |
| **Valeur initiale compteur revenu** | `$0/s` | `$0/s` | `Hud.luau:440` | **Texte en dur** (avec préfixe `$`) |
| **Badge notification Pass** | `!` | `!` | `Hud.luau:409` | **Texte en dur** |
| **Préfixe prix ballon** | `$` | `$` | `BallMenu.luau:131` | **Texte en dur** |
| **Carte non obtenue (Collection)** | `???` | `???` | `Collection.luau:167` | **Texte en dur** |
| **Badge compteur Collection (max)** | `9+` | `9+` | `Collection.luau:282` | **Texte en dur** |
| **Séparateur de notification** | `  •  ` | `  •  ` | `Collection.luau:615` | **Texte en dur** |
| `lang.meters` | `m` | `m` | `Hud.luau:64` | Config externe (`Text.luau`) |
| `lang.record` | `Record` | `Record` | `Hud.luau:94` | Config externe (`Text.luau`) |
| `lang.perSecond` | `/s` | `/s` | `Hud.luau:216` | Config externe (`Text.luau`) |
| `lang.objectiveFirst` / `objectiveNext` | *(Objectif dynamique)* | *(Dynamic objective)* | `Hud.luau:229, 417` | Config externe (`Text.luau`) |
| `lang.soon` | *(Bientôt)* | *(Soon)* | `Hud.luau:264` | Config externe (`Text.luau`) |
| `lang.shop` | `Boutique` | `Shop` | `Hud.luau:421` | Config externe (`Text.luau`) |
| `lang.pass` | `Pass` | `Pass` | `Hud.luau:422` | Config externe (`Text.luau`) |
| `lang.team` | `Équipe` | `Team` | `Hud.luau:423` | Config externe (`Text.luau`) |
| `RARITY.Common` | Commun | Common | `BallMenu.luau:47` | Table locale |
| `RARITY.Uncommon` | Peu commun | Uncommon | `BallMenu.luau:48` | Table locale |
| `RARITY.Rare` | Rare | Rare | `BallMenu.luau:49` | Table locale |
| `RARITY.Epic` | Épique | Epic | `BallMenu.luau:50` | Table locale |
| `RARITY.Legendary` | Légendaire | Legendary | `BallMenu.luau:51` | Table locale |
| `RARITY.Mythic` | Mythique | Mythic | `BallMenu.luau:52` | Table locale |
| `RARITY.Diamond` | Diamant | Diamond | `BallMenu.luau:53` | Table locale |
| `RARITY.Secret` | `***` | `***` | `BallMenu.luau:54` | Table locale |
| `words.*` (BallMenu) | *(Équipé, Équiper, Erreur, Acheté, etc.)* | *(Equipped, Equip, Error, Bought, etc.)* | `BallMenu.luau:40-62` | Config externe (`Balls.luau`) |
| `lang.*` (Collection) | *(Titulaire, Placer, Rôles FWD/MID/DEF/GK, Erreurs de ligne)* | *(Starter, Place, Roles, Lineup errors)* | `Collection.luau:18` | Config externe (`Text.luau`) |

---

### Résumé des textes en dur (Hardcoded strings) identifiés :
1. **`Hud.luau`** :
   - `0` (ligne 438) : Texte initial du compteur d'argent.
   - `1` (ligne 439) : Texte initial du compteur de puissance.
   - `$0/s` (ligne 440) : Texte initial du compteur de revenus par seconde.
   - `!` (ligne 409) : Badge de notification du bouton Pass.
2. **`BallMenu.luau`** :
   - `$` (ligne 131) : Symbole monétaire préfixant les prix des ballons (`"$" .. compact(ball.price)`).
3. **`Collection.luau`** :
   - `???` (ligne 167) : Texte affiché sur les cartes de footballeurs non encore débloquées.
   - `9+` (ligne 282) : Texte affiché sur le badge du carnet si le nombre d'éléments non vus dépasse 9.
   - `  •  ` (ligne 615) : Séparateur textuel dans les notifications de la ligne de joueurs.
