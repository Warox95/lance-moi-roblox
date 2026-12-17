[délégué : gemini-3.5-flash-lite]
Voici l'analyse des textes affichés au joueur dans les fichiers fournis (`Hud.luau`, `BallMenu.luau`, et `Collection.luau`), avec le tableau des traductions et le signalement des textes écrits en dur (hardcoded).

---

### 1. Textes en dur (Hardcoded) trouvés dans le code

Ces textes sont écrits directement dans les scripts Lua au lieu d'utiliser un fichier de configuration externe ou un service de localisation :

*   **`KickABall/src/client/Hud.luau:431`** : `"$0/s"` — Texte initial du compteur de revenus.
*   **`KickABall/src/client/Hud.luau:248`** : `"!"` — Badge de notification sur le bouton du Pass.
*   **`KickABall/src/client/BallMenu.luau:122`** : `"$"` — Préfixe monétaire pour les prix des ballons non achetés (`"$" .. compact(ball.price)`).
*   **`KickABall/src/client/Collection.luau:137`** : `"???"` — Texte affiché sur les cartes de footballeurs verrouillées.
*   **`KickABall/src/client/Collection.luau:275`** : `"9+"` — Texte du badge de collection lorsque les nouveautés dépassent 9.
*   **`KickABall/src/client/Collection.luau:514`** : `"  •  "` — Séparateur textuel dans les notifications de composition d'équipe.

---

### 2. Tableau des traductions (Clé / FR / EN)

*Note : La majorité des textes affichés dynamiquement proviennent de configurations externes (`TextConfig`, `Balls.text`, `Stadiums`, etc.) référencées dans les scripts via des clés. Voici la correspondance FR/EN de ces textes trouvés ou référencés dans les fichiers analysés :*

| Fichier / Référence | Clé / Contexte | Français (FR) | Anglais (EN) |
| :--- | :--- | :--- | :--- |
| `Hud.luau` | `lang.meters` | m | m |
| `Hud.luau` | `lang.record` | Record | Record |
| `Hud.luau` | `lang.perSecond` | /s | /s |
| `Hud.luau` | `lang.shop` | Boutique | Shop |
| `Hud.luau` | `lang.pass` | Pass | Pass |
| `Hud.luau` | `lang.team` | Équipe | Team |
| `Hud.luau` | `lang.soon` | Bientôt | Soon |
| `BallMenu.luau` | `RARITY_NAME.Common` | Commun | Common |
| `BallMenu.luau` | `RARITY_NAME.Uncommon` | Peu commun | Uncommon |
| `BallMenu.luau` | `RARITY_NAME.Rare` | Rare | Rare |
| `BallMenu.luau` | `RARITY_NAME.Epic` | Épique | Epic |
| `BallMenu.luau` | `RARITY_NAME.Legendary` | Légendaire | Legendary |
| `BallMenu.luau` | `RARITY_Name.Mythic` | Mythique | Mythic |
| `BallMenu.luau` | `RARITY_Name.Diamond` | Diamant | Diamond |
| `BallMenu.luau` | `RARITY_Name.Secret` | \*\*\* | \*\*\* |
| `Collection.luau` | `lang.card_locked` | Verrouillé *(déduit du contexte)* | Locked *(déduit du contexte)* |
| `Collection.luau` | `lang.lineup_starter` | Titulaire *(déduit du contexte)* | Starter *(déduit du contexte)* |
| `Collection.luau` | `lang.card_place` | Placer *(déduit du contexte)* | Place *(déduit du contexte)* |
| `Collection.luau` | `lang.collection` | Collection | Collection |
| `Collection.luau` | `lang.role_FWD` | Attaquant *(rôle)* | FWD *(rôle)* |
| `Collection.luau` | `lang.role_MID` | Milieu *(rôle)* | MID *(rôle)* |
| `Collection.luau` | `lang.role_DEF` | Défenseur *(rôle)* | DEF *(rôle)* |
| `Collection.luau` | `lang.role_GK` | Gardien *(rôle)* | GK *(rôle)* |

*(Note : Le fichier `Collection.luau` ayant été coupé en fin de lecture, certaines clés spécifiques de bas de fichier non visibles en totalité n'ont pas pu être entièrement listées, mentionné ici conformément à la règle de ne rien inventer).*
