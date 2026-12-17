[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables identifiés dans le code de l'entraînement :

1. **Blocage de ré-entrée après une sortie via l'UI (`Training.luau`)**
   * **Fichier :** `KickABall/src/server/Training.luau`
   * **Ligne :** ~198 (`if not inside or exited[player] ~= character then`)
   * **Description :** Lorsque le joueur clique sur le bouton "Quit" (ce qui déclenche l'événement `TrainingExit`), `exited[player]` est défini sur `character`. Dans la boucle du serveur, `exited[player]` n'est réinitialisé à `nil` que si `not inside` est vrai (c'est-à-dire si le joueur n'est plus physiquement sur le pad). Si le joueur clique sur "Quit" mais reste sur le pad (ou si la téléportation de sortie échoue à le sortir du pad), `exited[player]` reste égal à `character`, rendant l'entraînement définitivement inactif pour lui tant qu'il ne sort pas physiquement de la zone.
   * **Correction :** Permettre de réinitialiser `exited[player]` après un court délai ou autoriser une nouvelle entrée si le joueur manifeste une action de rentrée, ou s'assurer que la téléportation de sortie éjecte bien hors du pad.

2. **Nom incorrect du joint R15 pour la racine (`TrainingHud.luau`)**
   * **Fichier :** `KickABall/src/client/TrainingHud.luau`
   * **Ligne :** ~445 (`"Root"` dans la table `JOINT_NAMES`)
   * **Description :** Le script cherche une liaison nommée `"Root"` pour animer la racine du personnage (`HumanoidRootPart` / `LowerTorso`). Sur un avatar R15 standard de Roblox, ce `Motor6D` s'appelle **`RootJoint`**. Par conséquent, `joints["Root"]` est `nil` et les mouvements de flexion (`drop`) et de recul (`back`) des poses d'entraînement ne s'appliquent pas.
   * **Correction :** Remplacer `"Root"` par `"RootJoint"` dans le tableau `JOINT_NAMES`.
