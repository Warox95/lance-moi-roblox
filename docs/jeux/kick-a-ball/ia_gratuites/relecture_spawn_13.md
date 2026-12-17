[délégué : gemini-3.5-flash-lite]
D'après le texte fourni, aucun bug actif concernant l'apparition, le déplacement, les modèles invisibles ou les modules absents n'est répertorié. 

Les comportements mentionnés sont des choix de conception ou des corrections passées documentées dans les commentaires :
* **Modèles invisibles (intentionnel) :** `KickABall/src/client/Roamers.luau:133` (`inWall = math.abs(x) > halfWidth - 0.5`) — *« Apparition : tant qu'il est derrière le plan de son tunnel (dans le mur), il reste invisible. »*
* **Modules absents :** Pas trouvé (tous les modules nécessaires sont explicitement requis au début des fichiers).
* **Hauteurs :** Pas trouvé de bug (géré via `ROOT_HEIGHT` et `ShotZone.dropAtAlong` / `ShotZone.dropAt`).

Réponse globale : **pas trouvé** pour les bugs.
