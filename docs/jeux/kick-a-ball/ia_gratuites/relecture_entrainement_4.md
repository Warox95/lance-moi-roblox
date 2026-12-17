[délégué : gemini-3.5-flash-lite]
Voici la liste des bugs probables identifiés dans le code fourni :

1. **Fichier :** `KickABall/src/server/Training.luau`
   * **Ligne :** ~35 (fonction `standingOnPad`)
   * **Bug probable :** Le calcul de la portée du raycast (`reach = humanoid.HipHeight + root.Size.Y / 2 + 3`) utilise `humanoid.HipHeight`. Sur certains avatars personnalisés ou lors du chargement initial, `HipHeight` peut valoir `0`, ce qui réduit excessivement la distance du raycast et empêche le serveur de détecter que le joueur se trouve sur le tapis (`pad`), bloquant l'accès à l'entraînement.
   * **Correction :** S'assurer d'une hauteur minimale pour le calcul : `local reach = math.max(humanoid.HipHeight, 2) + root.Size.Y / 2 + 3`.

2. **Fichier :** `KickABall/src/client/TrainingHud.luau`
   * **Ligne :** ~615 (fonction `startPose`, boucle de rendu pour le pivotement)
   * **Bug probable :** Si l'attribut `TrainingTargetPosition` est présent sur le `pad` mais renvoie un type inattendu (autre que `Vector3` malgré le `typeof`), ou si la position du pad change brusquement, le calcul du vecteur `flat` et de l'angle `goal` peut générer des NaN ou faire pivoter violemment le personnage en boucle.
   * **Correction :** Valider que `target` est un `Vector3` fini et que `flat.Magnitude` est supérieur à un seuil minimal avant d'appliquer les calculs trigonométriques (`math.atan2`).

3. **Autres aspects (cohérence / sécurité)** :
   * Pas trouvé d'autres failles majeures : le code utilise `--!strict`, gère correctement les protections contre les doubles achats (cooldowns, vérification de `profile.money ~= profile.money` pour les NaN), et nettoie proprement les connexions et les états des joueurs (`PlayerRemoving`, `CharacterRemoving`).
