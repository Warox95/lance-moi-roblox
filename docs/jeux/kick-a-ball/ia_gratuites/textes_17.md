[délégué : gemini-3.1-flash-lite]
Voici une analyse des textes pour le projet **KickABall**, en tenant compte de la clarté, de la brièveté (pour mobile) et de l'orthographe.

### 1. Analyse et corrections suggérées (`Text.luau`)

| Clé | Texte actuel (FR) | Suggestion de correction | Justification |
| :--- | :--- | :--- | :--- |
| `perfect` | "PERFECT !" | "PARFAIT !" | Cohérence linguistique. |
| `soon` | "Bientôt !" | "Bientôt disponible !" | Plus clair pour le joueur. |
| `objectiveFirst` | "Tape ton premier ballon !" | "Tire ton premier ballon !" | "Tirer" est le terme technique approprié. |
| `goZone` | "Va sur le rond lumineux !" | "Va dans le cercle lumineux !" | "Cercle" est plus précis qu'un "rond". |
| `pickTouch` | "Touche un footballeur ! %d" | "Touche un joueur ! %d" | Plus court, plus rapide à lire. |
| `pickMouse` | "Clique un footballeur ! %d" | "Clique sur un joueur ! %d" | Correction syntaxique. |
| `pickPad` | "◀ ▶ choisis, A tire ! %d" | "◀ ▶ choisir, A tirer ! %d" | Correction grammaticale. |
| `freeKick` | "Tir libre !" | "Coup franc !" | Terme footballistique standard. |
| `lineup_pickSlot` | "Choisis un socle" | "Choisis un emplacement" | "Emplacement" est plus naturel dans une interface. |
| `lineup_replaced` | "...l'ancien titulaire va au banc" | "...le titulaire va au banc" | Plus court pour l'écran mobile. |
| `role_MID` | "MIL" | "MDC/MOC" ou "MIL" | "MIL" est correct, mais "MDC/MOC" est plus précis si le jeu le permet. Garder "MIL" si l'espace est limité. |

---

### 2. Analyse du tutoriel (`Tutorial.luau`)

Le tutoriel utilise `Hud.setObjective` pour afficher les consignes. Les textes sont globalement bien choisis pour être lus en moins de 3 secondes.

*   **Clarté des consignes :**
    *   `goZone` (Ligne 179) : "Va dans le cercle lumineux !" (voir suggestion ci-dessus).
    *   `objectiveFirst` (Ligne 180) : "Tire ton premier ballon !" (plus direct).
    *   `stayStill` (Ligne 180) : "Reste immobile pour tirer" (très bien, très clair).
    *   `goBase` (Ligne 206) : "Va voir ta base !" (clair).
    *   `goCage` (Ligne 217) : "Entraîne-toi dans la cage !" (clair).
    *   `goShop` (Ligne 235) : "Va voir le stand de ballons !" (clair).

*   **Points d'attention :**
    *   **Longueur :** Les textes sont courts, ce qui est parfait pour les écrans de téléphone (iPhone/Android).
    *   **Orthographe :** Pas de fautes majeures détectées dans le code fourni.
    *   **Clarté :** L'utilisation de la flèche 3D combinée à ces textes courts garantit une compréhension immédiate sans avoir besoin d'un tutoriel textuel long.

---

### 3. Résumé des modifications à appliquer dans `Text.luau`

Voici les lignes à modifier dans `KickABall/src/shared/Config/Text.luau` (table `fr`) :

```lua
-- Remplacements suggérés dans la table fr :
perfect = "PARFAIT !",
soon = "Bientôt disponible !",
objectiveFirst = "Tire ton premier ballon !",
goZone = "Va dans le cercle lumineux !",
pickTouch = "Touche un joueur ! %d",
pickMouse = "Clique sur un joueur ! %d",
pickPad = "◀ ▶ choisir, A tirer ! %d",
freeKick = "Coup franc !",
lineup_pickSlot = "Choisis un emplacement",
lineup_replaced = "%s entre, le titulaire va au banc",
```

**Note sur les zones de pays (`stadium_Legends`) :**
Le texte `"Légendes : France · Brésil · Portugal · Argentine"` est assez long. Sur un petit écran, il risque de déborder. Si vous constatez un problème d'affichage, utilisez des abréviations : `"Légendes : FR · BR · PT · AR"`.
