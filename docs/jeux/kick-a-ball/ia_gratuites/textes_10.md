[délégué : gemini-3.5-flash-lite]
Analyse des textes affichés au joueur dans les fichiers fournis (`KickABall/src/shared/Config/Text.luau` et `KickABall/src/client/Tutorial.luau`).

---

### 1. Analyse de `KickABall/src/shared/Config/Text.luau`

La grande majorité des textes est claire, courte et adaptée aux mobiles (< 3 secondes de lecture). Cependant, quelques corrections d'orthographe, de grammaire française ou d'intitulés sont à noter :

*   **`pickMouse` (l. 150)** :
    *   *Actuel FR :* `"Clique un footballeur ! %d"`
    *   *Problème :* Faute de grammaire française (« cliquer » est intransitif direct dans ce contexte, on clique *sur* quelqu'un).
    *   *Correction proposée :* `"Clique sur un footballeur ! %d"`
*   **`baseFull` (l. 138)** :
    *   *Actuel FR :* `"Base pleine : envoyé en réserve"`
    *   *Problème :* Manque de précision sur le sujet (« envoyé » s'accorde mal avec « Base »).
    *   *Correction proposée :* `"Base pleine : joueur envoyé en réserve"`
*   **`lineup_replaced` (l. 182)** :
    *   *Actuel FR :* `"%s entre, l'ancien titulaire va au banc"`
    *   *Problème :* Un peu long pour un affichage rapide sur mobile (notification).
    *   *Correction proposée :* `"%s entre, ancien titulaire au banc"`

---

### 2. Analyse de `KickABall/src/client/Tutorial.luau`

Le tutoriel utilise les textes de `Text.luau` transmis via `Hud.setObjective()`. Les consignes s'affichent clairement en haut de l'écran et changent dynamiquement :
*   `goZone` / `objectiveFirst` / `stayStill` : Très courts, compréhensibles en moins de 3 secondes sur mobile.
*   `goBase`, `goCage`, `goShop` : Instructions directes et claires guidées par la flèche 3D.
*   *Note code :* Les messages d'erreur internes (ex: `warn([Tutorial] flèche : {err}`) ne sont pas affichés au joueur, donc conformes.

---

### Résumé des modifications à appliquer dans `KickABall/src/shared/Config/Text.luau` (section `fr`) :

```lua
-- Remplacer :
pickMouse = "Clique un footballeur ! %d",
baseFull = "Base pleine : envoyé en réserve",
lineup_replaced = "%s entre, l'ancien titulaire va au banc",

-- Par :
pickMouse = "Clique sur un footballeur ! %d",
baseFull = "Base pleine : joueur envoyé en réserve",
lineup_replaced = "%s entre, ancien titulaire au banc",
```

*Pour tout le reste des textes du fichier, l'orthographe, la longueur mobile et la clarté (compréhension < 3s) sont validées.*
