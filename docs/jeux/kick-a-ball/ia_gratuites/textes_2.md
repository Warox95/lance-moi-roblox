[délégué : gemini-3.5-flash-lite]
Analyse des textes affichés au joueur dans `KickABall/src/shared/Config/Text.luau` et `KickABall/src/client/Tutorial.luau` selon l'orthographe, la longueur sur mobile et la clarté (compréhension en moins de 3 secondes) :

---

### 1. Correction orthographique (Français)
*   **Fichier :** `KickABall/src/shared/Config/Text.luau` (table `fr`)
*   **Ligne / Clé :** `pickMouse = "Clique un footballeur ! %d"`
    *   **Problème :** Faute de grammaire en français (« cliquer quelqu'un » au lieu de « cliquer *sur* quelqu'un »).
    *   **Correction proposée :** 
        `pickMouse = "Clique sur un footballeur ! %d"`
*   **Fichier :** `KickABall/src/shared/Config/Text.luau` (table `fr`)
*   **Ligne / Clé :** `perfect = "PERFECT !"`
    *   **Problème :** Terme anglais conservé dans la version française (incohérence avec le reste des traductions).
    *   **Correction proposée :** 
        `perfect = "PARFAIT !"`

---

### 2. Longueur pour téléphone (Mobile) et clarté (< 3 secondes)
Certaines phrases sont trop longues pour des notifications éphémères ou des bannières sur petits écrans tactiles :

*   **Fichier :** `KickABall/src/shared/Config/Text.luau` (tables `en` et `fr`)
*   **Ligne / Clé :** `lineup_replaced`
    *   **Textes actuels :**
        *   `en = "%s in, the old starter goes to the bench"`
        *   `fr = "%s entre, l'ancien titulaire va au banc"`
    *   **Problème :** Trop long à lire rapidement sur mobile lors d'un remplacement.
    *   **Corrections proposées (plus compactes) :**
        *   `en = "%s in! (Old benched)"`
        *   `fr = "%s entre ! (Remplacé)"`

*   **Fichier :** `KickABall/src/shared/Config/Text.luau` (tables `en` et `fr`)
*   **Ligne / Clé :** `lineup_removed`
    *   **Textes actuels :**
        *   `en = "Player sent to the bench"`
        *   `fr = "Joueur envoyé au banc"`
    *   **Problème :** Un peu long pour une notification rapide.
    *   **Corrections proposées :**
        *   `en = "Sent to bench"`
        *   `fr = "Envoyé au banc"`

---

### 3. Autres textes (Validation OK)
*   Tous les autres textes du tutoriel (`Tutorial.luau` via `Hud.setObjective` et `TextConfig`) comme `goZone`, `goTrain`, `goBase`, `goCage`, `goShop` sont **très courts, directs et parfaitement adaptés** pour être compris en moins de 3 secondes sur mobile.
*   Les consignes de frappe (`pickTouch`, `pickMouse`, `pickPad`) sont claires et adaptées à chaque plateforme.
