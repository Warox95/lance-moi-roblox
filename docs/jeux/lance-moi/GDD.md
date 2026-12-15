# Lance-moi ! · document de game design (v0.1, 15/12/2026)

Titre de travail. Concept validé par l'utilisateur le 15/12 (note 80/100, voir `docs/recherche/RAPPORT.md`).

## Règle n°1

**Simple et dans les codes Roblox.** Tout le monde doit comprendre le jeu en quelques secondes, sans lire. Une action principale, des contrôles évidents (PC et mobile), des repères visuels clairs, les codes Roblox habituels (boutons, chiffres qui montent, récompenses visibles). Toute idée qui complique l'écran ou les contrôles est refusée ou simplifiée.

## En une phrase
Tu te catapultes vers l'espace, chaque couche traversée fait tomber des créatures et objets de plus en plus rares, tu les exposes dans ta base, ta base rapporte de l'argent, l'argent améliore ton lanceur, tu montes plus haut.

## Piliers
1. **Le lancer fait plaisir tout seul** : charge, « PARFAIT ! », décollage brutal, le ciel passe du bleu au noir étoilé.
2. **Toujours une couche de plus à voir** : l'altimètre montre la prochaine couche et combien il manque.
3. **La rareté se gagne en jouant** : aucune chance vendue contre des Robux (voir Monétisation).
4. **Ta base montre ton parcours** : chaque socle expose une trouvaille, les visiteurs voient ce que tu as ramené.

Style : anime / cartoon mignon, couleurs saturées, contours lisibles sur mobile. Original : aucun nom, personnage ou décor repris d'un jeu existant.

## Boucle cœur (30 à 60 s)
1. Sur le pad de ta base, maintiens **LANCE-MOI !** : la jauge oscille ; relâche dans la zone dorée = « PARFAIT ! » (+40 % de hauteur).
2. Décollage : la caméra passe sous le joueur et regarde vers le haut. Tu te déplaces latéralement (stick / ZQSD) pour attraper les **orbes** :
   - orbes de **pièces** (argent selon la couche),
   - **capsules** (lumineuses, couleur de la couche) : une créature ou un objet tiré dans la table de la couche.
3. Chaque nouvelle couche : bannière (« NUAGES ! »), changement de ciel et d'ambiance.
4. Au sommet : **butin du sommet**, une capsule garantie de la couche la plus haute atteinte.
5. Chute accélérée puis parachute, atterrissage dans ta base.
6. Pose tes trouvailles sur les **socles** : elles rapportent de l'argent par seconde, même pendant que tu voles.
7. Dépense l'argent en **améliorations**, relance.

## Couches (hauteur réelle en studs, affichée ×10 en mètres)
| # | Couche | Début | Ambiance | Raretés |
|---|---|---|---|---|
| 1 | Prairie | 0 | sol, herbe | Commun → Rare |
| 2 | Nuages | 250 | nuages ronds, ciel clair | Commun → Rare |
| 3 | Aurore | 900 | voiles lumineux verts et violets | Peu commun → Épique |
| 4 | Orbite | 2 000 | ciel noir, satellites, débris | Peu commun → Épique |
| 5 | Lune | 3 800 | grosse lune grise, cratères | Rare → Légendaire |
| 6 | Planète rouge | 6 500 | planète rouge, poussière | Rare → Légendaire |
| 7 | Anneaux | 10 000 | planète à anneaux de glace | Épique → Mythique |
| 8 | Nébuleuse | 15 000 | nuages cosmiques roses | Légendaire → Cosmique |

Raretés : Commun, Peu commun, Rare, Épique, Légendaire, Mythique, Cosmique (une seule créature Cosmique au lancement). 7 trouvailles par couche, 56 au total. Les probabilités de chaque couche sont affichées dans le Carnet (transparence, même si rien n'est payant).

## Formules (toutes dans `src/shared/Config`, faciles à rééquilibrer)
- Hauteur du sommet : `420 × 1,28^(Puissance−1) × (0,6 + 0,4 × qualité)`. Niveau 1 : le premier lancer atteint toujours les Nuages (premier gain garanti).
- Durée de montée : `4 + 3,2 × ln(1 + sommet/150)` s (8 s au début, environ 19 s vers la Nébuleuse), avec ralentissement près du sommet.
- Orbes : environ un toutes les 1,2 s de montée, dont une capsule sur quatre (au moins une par vol).
- Revenu d'une trouvaille par seconde : `base(rareté) × 1,8^(couche−1)`, base = 1, 2, 5, 12, 30, 80, 250.
- Revente d'un doublon : 20 × son revenu par seconde.
- Améliorations : Puissance (×1,65 par niveau, max 20), Aimant (rayon d'attrape, max 10), Chance (favorise les raretés hautes, max 10), Socles (4 au départ, 16 au max).

## Les 5 premières minutes (règles du skill `roblox-premiere-session`)
- 0 s : le joueur apparaît dans sa base, face au lanceur, une flèche le montre. Bouton « LANCE-MOI ! » déjà visible.
- ~10 s : premier lancer, garanti jusqu'aux Nuages, capsule du sommet garantie : **premier gain avant 30 s**.
- ~30 s : à l'atterrissage, « Pose ta créature sur un socle » : l'argent commence à tomber.
- ~60 s : la première amélioration de Puissance est payable ; l'altimètre affiche « Aurore à 9 000 m ».
- 3 à 5 min : Aurore atteinte, premières raretés Épiques possibles, Carnet à moitié vide qui donne envie.

## Rétention
- J1 : gains hors ligne plafonnés (à faire), objectif épinglé « prochaine couche ».
- J7 : Carnet par couche avec récompense à chaque couche complétée ; renaissance « Saut quantique » (remet la Puissance à zéro contre un multiplicateur permanent).
- J30 : couches d'événement datées (Noël : « Traîneau perdu » dans les Nuages), classement d'altitude, mises à jour toutes les 2 à 4 semaines.
- Social : on voit les autres décoller, annonce serveur pour chaque Légendaire ou mieux, visite des bases, classement d'altitude du serveur.

## Monétisation (après le prototype, jamais de chance payante)
- Pass : ×2 argent, +4 socles VIP, collecte auto des orbes proches, traînées et skins de lanceur.
- Produits développeur : cosmétiques (feux d'artifice d'atterrissage), boosts d'argent temporaires. Pas de « chance » ni de capsule payante : sinon probabilités publiques et PolicyService obligatoires.
- Achats proposés au moment où ils servent (après un atterrissage réussi), jamais après un échec ni à l'arrivée.

## Anti-triche (le serveur décide)
- Le serveur calcule la qualité de charge à partir du temps entre « je charge » et « je relâche », la hauteur, les orbes et les tirages.
- Une orbe n'est acceptée que si le joueur la demande au bon moment du vol (fenêtre de temps) et à la bonne distance horizontale.
- Argent, inventaire, socles et améliorations : uniquement côté serveur. Sauvegarde DataStore avec `UpdateAsync`, nouvelles tentatives, sauvegarde régulière, à la sortie et à la fermeture.

## Hors prototype (plus tard)
Modèles 3D et VFX anime, sons, ragdoll à l'atterrissage, gains hors ligne, renaissance, quêtes, classements globaux, événements, boutique, analytics d'entonnoir, miniatures.
