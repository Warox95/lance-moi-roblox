[délégué : gemini-3.5-flash-lite]
Analyse des textes affichés au joueur dans `KickABall/src/shared/Config/Text.luau` et `KickABall/src/client/Tutorial.luau` selon les critères d'orthographe (FR/EN), de longueur sur téléphone et de clarté (compréhension en 3 secondes).

---

### 1. Problèmes d'orthographe et de traduction (FR)

*   **`perfect`** (`KickABall/src/shared/Config/Text.luau` - lignes 3 et 122)
    *   *Actuel (FR)* : `perfect = "PERFECT !"`
    *   *Problème* : Le mot est resté en anglais dans la table française.
    *   *Correction proposée* : `perfect = "PARFAIT !"`

---

### 2. Clarté des consignes et ergonomie manette / téléphone

*   **`pickPad`** (`KickABall/src/shared/Config/Text.luau` - lignes 26 et 145)
    *   *Actuel (FR)* : `pickPad = "◀ ▶ choisis, A tire ! %d"`
    *   *Problème* : La formulation « A tire ! » est un peu abrupte et moins claire pour un joueur manette.
    *   *Correction proposée* : `pickPad = "◀ ▶ choisir · A : Tirer (%d)"` ou `"◀ ▶ choix, A = Tir ! %d"` pour plus de lisibilité rapide sur mobile/console.

*   **`lineup_replaced`** (`KickABall/src/shared/Config/Text.luau` - lignes 88 et 207)
    *   *Actuel (FR)* : `lineup_replaced = "%s entre, l'ancien titulaire va au banc"`
    *   *Problème* : Un peu long pour une lecture en 3 secondes sur un petit écran de téléphone si affiché en notification rapide.
    *   *Correction proposée* : `lineup_replaced = "%s entre (remplaçant envoyé au banc)"` ou garder court : `"%s entre sur le terrain !"`

---

### 3. Points positifs (Conforme aux critères)

Les autres textes principaux utilisés lors de la première minute guidée (`Tutorial.luau` / `Text.luau`) sont courts, percutants et parfaitement adaptés aux contraintes mobiles (< 3 secondes de compréhension) :
*   `hold = "HOLD → RELEASE"` / `"MAINTENIR → RELÂCHER"` (Lignes 10, 119) : Clair.
*   `goZone = "Walk to the glowing circle!"` / `"Va sur le rond lumineux !"` (Lignes 22, 131) : Action immédiate évidente.
*   `stayStill = "Stand still to kick"` / `"Reste immobile pour tirer"` (Lignes 30, 139) : Instruction directe et non ambiguë.
