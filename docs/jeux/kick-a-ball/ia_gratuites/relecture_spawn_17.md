[délégué : gemini-3.5-flash-lite]
D'après le code fourni, voici les bugs probables concernant l'apparition, le déplacement, les modèles invisibles, les modules absents et les hauteurs :

1. **Modèles invisibles (Incohérence de `halfWidth`)**
   - **Fichier et ligne :** `KickABall/src/client/Roamers.luau`, ligne 55 (et ligne 116 pour `inWall`)
   - **Problème :** `halfWidth` est initialisé à `36` côté client, alors qu'il est initialisé à `22` côté serveur (`KickABall/src/server/Roamers.luau`, ligne 38). Le calcul d'invisibilité dans le mur (`inWall = math.abs(x) > halfWidth - 0.5`) est donc faussé au démarrage tant que la fonction `start()` n'a pas mis à jour `halfWidth` via l'attribut du `Track`.
   - **Correction :** Aligner la valeur par défaut de `halfWidth` côté client sur celle du serveur (22).

2. **Hauteurs (Erreur de calcul de position `from` avec le `lift`)**
   - **Fichier et ligne :** `KickABall/src/client/Roamers.luau`, ligne 215
   - **Problème :** Dans `Roamers.claim`, `v.root.Position` est utilisé pour déterminer `from`. Or, la position de la racine inclut le `lift` (rebonds/sauts de l'animation calculés à la ligne 150). Soustraire uniquement `ROOT_HEIGHT * v.scale` laisse le `lift` actif dans la position de départ (`from`), ce qui provoque un saut ou un décalage de hauteur inattendu lors d'un tir visé (`claim`).
   - **Correction :** Utiliser la position de base `pos` (sans le `lift`) ou soustraire le `lift` actuel de la racine.

3. **Modules absents (Absence de protection sur les `require`)**
   - **Fichier et ligne :** `KickABall/src/client/Roamers.luau`, lignes 8 à 14
   - **Problème :** Les modules (comme `Footballers`, `Rarities`, `Roam`, `FootballerModel`, `Fx`, `ShotZone`, `Supporters`) sont chargés via des `require` directs sans vérification ni gestion d'erreur. Si l'un des modules est absent ou non chargé, le script s'interrompt brutalement par une erreur fatale (pas trouvé de gestion de repli dans le texte).
   - **Correction :** Encapsuler les chargements critiques dans des `pcall` ou vérifier l'existence des instances avant de les requérir.
