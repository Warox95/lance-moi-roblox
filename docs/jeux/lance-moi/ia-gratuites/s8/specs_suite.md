[délégué : gemini-3.5-flash-lite]
Voici les spécifications des 3 prochaines étapes à concevoir et coder suite à l'introduction du **vol horizontal court (8-15 s)**, conformément au plan du jeu *Lance-moi !*.

---

### Étape 1 : Quêtes Quotidiennes & Économie d'Activité
*   **Objectif** : Stimuler la rétention à court terme (J1/J7) en récompensant les connexions et actions régulières du joueur sans alourdir le gameplay.
*   **Règles** :
    *   3 quêtes générées par jour (réinitialisation à minuit UTC).
    *   Exemples d'objectifs : « Faire 5 lancers », « Attraper 3 capsules », « Atteindre la Lune ou au-delà ».
    *   Validation et distribution des récompenses (argent ou bonus de Force) gérées par le serveur à la complétion.
*   **Données à sauvegarder** (`PlayerData`) :
    *   `quests` : Table contenant l'ID de la quête, sa progression actuelle (`progress`), son objectif (`target`), et un booléen `claimed` (récompensée ou non).
    *   `lastResetDate` : Timestamp ou date UTC du dernier renouvellement.
*   **UI minimale** :
    *   Un panneau discret « Quêtes » accessible depuis le HUD principal.
    *   Affichage de la progression sous forme de barre simple et d'un bouton « Récupérer » dès que l'objectif est atteint.
*   **Critères de test** :
    *   Le serveur réinitialise correctement les quêtes si `lastResetDate` date du jour précédent.
    *   Impossible de récupérer deux fois la récompense d'une même quête (vérification stricte côté serveur).

---

### Étape 2 : Collection / Index (Le Carnet) & Récompenses de Paliers
*   **Objectif** : Inciter le joueur à collectionner les 56 trouvailles à travers les différentes planètes défilantes et donner une utilité aux doublons.
*   **Règles** :
    *   Grille des trouvailles classées par planète/couche. Les éléments non découverts affichent une silhouette.
    *   Bonus de palier : Compléter un certain pourcentage d'une couche (ex. 25%, 50%, 75%, 100%) octroie un bonus permanent (ex. +10% de revenu sur les trouvailles de cette couche).
    *   Doublons : Les doublons s'accumulent dans l'inventaire pour alimenter les socles de la base.
*   **Données à sauvegarder** (`PlayerData`) :
    *   `seen` : Dictionnaire/Table des IDs de trouvailles déjà rencontrées (`[id] = true`).
    *   `inv` : Quantité possédée pour chaque trouvaille (`[id] = nombre`).
*   **UI minimale** :
    *   Fenêtre « Carnet » affichant les icônes/silhouettes des 56 objets, regroupés par planète.
    *   Indicateur global de complétion (ex. *14/56 - 25%*).
*   **Critères de test** :
    *   L'obtention d'une capsule en fin de vol horizontal met à jour instantanément le dictionnaire `seen` et l'inventaire `inv`.
    *   Les bonus de revenus des socles prennent correctement en compte les paliers de complétion du Carnet.

---

### Étape 3 : Saut Quantique (Rebirth / Prestige Simple)
*   **Objectif** : Offrir une boucle de rejouabilité de fin de progression quand l'argent et la Puissance standard atteignent un plafond.
*   **Règles** :
    *   Déblocage possible uniquement à partir d'un certain jalon (ex. atterrissage réussi sur la Lune ou au-delà).
    *   **Ce qui est réinitialisé** : L'argent, la Puissance, l'Aimant, la Chance et le niveau de la catapulte.
    *   **Ce qui est conservé** : Le Carnet (collection), l'inventaire, les socles posés et la Force des jambes.
    *   **Récompense** : Octroie un multiplicateur permanent de revenu global (+25% par Saut Quantique effectué) et une devise de prestige si applicable.
*   **Données à sauvegarder** (`PlayerData`) :
    *   `rebirthCount` : Nombre total de Sauts Quantiques effectués (entier).
*   **UI minimale** :
    *   Un bouton de confirmation « Saut Quantique » affichant clairement un aperçu des pertes (remise à zéro de l'argent/stats) et des gains (+25% de bonus permanent).
    *   Animation de transition simple avant de renvoyer le joueur au point de départ.
*   **Critères de test** :
    *   Le profil sauvegardé remet bien les statistiques de base à zéro tout en préservant strictement les socles, la Force et le Carnet.
    *   Le multiplicateur de gain global s'applique correctement aux calculs de revenus des socles après le prestige.
