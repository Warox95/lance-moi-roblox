[délégué : gemini-3.5-flash-lite]
Voici la section de design demandée, rédigée à partir des règles du PRD (`docs/jeux/kick-a-ball/DESIGN.md`) et des contraintes fournies :

## Section : Ballon posé et dés d'amélioration

**Déroulé étape par étape :**
1. **Frappe** : Le joueur valide son tir (jauge envoyée au serveur, `DESIGN.md §5`).
2. **Atterrissage** : Le ballon (sous forme d'œuf de ballon) se **pose par terre** sur la piste (`DESIGN.md §2.3`).
3. **Croissance** : Une statistique de chance (*Luck*) permet au ballon de **grandir** et d'évoluer vers une meilleure version de lui-même.
4. **Recrutement et dés** : Un **système de dés** géré par le serveur attribue une version améliorée du footballeur correspondant.

**Tableau des probabilités par niveau de rareté :**
*Pas trouvé* dans le texte source (`DESIGN.md`), les tables de probabilités exactes pour les dés d'amélioration et la croissance du ballon n'y figurent pas.

**Ce que voit le joueur (UI) :**
Le joueur voit son ballon s'immobiliser, grossir visuellement en cas de succès de la *Luck*, puis une interface de dés s'anime pour révéler un footballeur supérieur. Les chiffres montent (niveau/stats), tout est **totalement gratuit**, gagné en jouant, jamais vendu en Robux, avec des probabilités affichées.

**Garde-fous serveur (autoritaire) :**
Conformément à `DESIGN.md §5`, le client transmet uniquement l'action de base. Le serveur valide de manière autoritaire le résultat du lancer, calcule la croissance du ballon et effectue le jet de dés via des scripts sécurisés pour empêcher toute triche.

**3 questions ouvertes à trancher :**
1. Quel est le taux de base de la *Luck* et comment augmente-t-il ? (*Pas trouvé*)
2. Combien de faces possèdent les dés d'amélioration du footballeur ? (*Pas trouvé*)
3. Le jet de dés est-il influencé par la zone du tunnel atteinte (`DESIGN.md §9`) ? (*Pas trouvé*)

## Interdits (retour utilisateur 17/12)
- Pas d oeil au milieu du ballon, pas de petits dieux / personnages / visages / mascottes, rien de mystique bizarre.
- DA voulue : ballon de foot reconnaissable, impressionnant : cristaux, flammes, énergie, éclairs, glace, magma, or brillant, aura ; enfantin voxel, brillant, contour épais.
- Planches de référence : croquis_ballons/01_commun.png à 06_secret.png ; rejetées archivées dans croquis_ballons/_rejetes/.
