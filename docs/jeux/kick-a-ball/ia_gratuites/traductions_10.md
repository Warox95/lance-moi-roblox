[délégué : gemini-3.5-flash-lite]
Voici la synthèse des textes affichés au joueur, extraits des fichiers fournis. 

Note importante : la majorité des textes localisés passent par des variables de configuration externes (`TextConfig`, `Balls.text`, etc.). Seuls les dictionnaires intégrés directement (comme `RARITY_NAME`) et les **textes en dur** figurent textuellement dans le code fourni.

### 1. Tableau des traductions directes (ex. : Raretés dans `BallMenu.luau`)
| Clé / Identifiant | Français (FR) | Anglais (EN) | Fichier et ligne |
| :--- | :--- | :--- | :--- |
| `Common` | Commun | Common | `BallMenu.luau:54, 67` |
| `Uncommon` | Peu commun | Uncommon | `BallMenu.luau:55, 68` |
| `Rare` | Rare | Rare | `BallMenu.luau:56, 69` |
| `Epic` | Épique | Epic | `BallMenu.luau:57, 70` |
| `Legendary` | Légendaire | Legendary | `BallMenu.luau:58, 71` |
| `Mythic` | Mythique | Mythic | `BallMenu.luau:59, 72` |
| `Diamond` | Diamant | Diamond | `BallMenu.luau:60, 73` |
| `Secret` | `***` | `***` | `BallMenu.luau:61, 74` |

---

### 2. Textes en dur (Hardcoded texts) trouvés dans le code

Ces textes sont écrits en dur directement dans l'interface et ne passent pas par un système de localisation dans les extraits fournis :

*   **`KickABall/src/client/Hud.luau`** :
    *   Ligne 281 : `"! "` (Badge de notification du Pass) -> **FR / EN** : `!`
    *   Ligne 348 : `"0"` (Valeur initiale du compteur d'argent) -> **FR / EN** : `0`
    *   Ligne 349 : `"1"` (Valeur initiale de la puissance) -> **FR / EN** : `1`
    *   Ligne 350 : `"$0/s"` (Valeur initiale du revenu par seconde) -> **FR / EN** : `$0/s`
*   **`KickABall/src/client/BallMenu.luau`** :
    *   Ligne 88 : `{"", "K", "M", "B"}` (Suffixes numériques compacts) -> **FR / EN** : Identique
    *   Ligne 155 : `"$"` (Préfixe de prix) -> **FR / EN** : `$`
    *   Ligne 231 : `" • "` (Séparateur de texte) -> **FR / EN** : `•`
*   **`KickABall/src/client/Collection.luau`** :
    *   Ligne 164 : `"???"` (Texte pour les cartes non trouvées / verrouillées) -> **FR / EN** : `???`
    *   Ligne 364 : `"9+"` (Badge de notification pour les nouvelles trouvailles) -> **FR / EN** : `9+`
    *   Ligne 402 : `"{done}/{total}"` (Compteur de progression de collection) -> **FR / EN** : `{done}/{total}`

---

### 3. Textes externalisés (Références de localisation)
Les clés suivantes sont utilisées dans les scripts mais leurs traductions textuelles exactes ne sont **pas trouvées** dans les fichiers fournis (elles proviennent de `TextConfig` ou `Balls.text`) :
*   **`Hud.luau`** : `lang.meters`, `lang.record`, `lang.perSecond`, `lang.objectiveNext`, `lang.baseFull`, `lang.soon`, `lang.shop`, `lang.pass`, `lang.team`, `lang.objectiveFirst`, `lang.cage_done`, `lang.cage_poor`, `lang.cage_max`, `lang.cage_error`.
*   **`BallMenu.luau`** : `words.nextPrice`, `words.maxLevel`, `words.range`, `words.equipped`, `words.equip`, `words.level`, `words.bonus`, `words.bought`, `words.equippedToast`, `words.notEnough`, `words.error`, `words.title`, `words.button`.
*   **`Collection.luau`** : `lang.card_locked`, `lang.lineup_starter`, `lang.card_place`, `lang.collection`, `lang.role_FWD`, `lang.role_MID`, `lang.role_DEF`, `lang.role_GK`, `lang.lineup_error`, `lang.lineup_removed`, `lang.lineup_tooFast`, `lang.lineup_income`, `lang.lineup_none`, etc.
