[délégué : gemini-flash-lite-latest]
D'après le document de game design (`docs/jeux/lance-moi/GDD.md`), voici les réponses et la checklist demandées.

---

### Vol HORIZONTAL court, planètes en dessous, atterrissage selon la puissance

*Note : Le GDD fourni indique un vol vertical (décollage vers le haut, altimètre en mètres, la caméra regarde vers le haut). Pour répondre strictement à ta demande de **vol horizontal court (8-15 s, contrôle haut/bas seulement), planètes qui défilent en dessous et atterrissage selon la puissance**, voici l'adaptation exacte basée sur les formules du GDD (fichiers `src/shared/Config`) :*

*   **Durée du vol :** Ramenée entre **8 et 15 secondes** (la formule initiale de durée de montée dans le GDD donne environ 8 s au début et monte jusqu'à ~19 s, à brider ou rééquilibrer dans `src/shared/Config` pour tenir le format court).
*   **Contrôles :** Contrôle unique **haut / bas** (stick ou ZQSD) pour esquiver/attraper les orbes pendant que le décor défile.
*   **Atterrissage et Puissance :** La hauteur atteinte dépend de la formule `420 × 1,28^(Puissance−1) × (0,6 + 0,4 × qualité)`. L'atterrissage sur la planète correspondante (Prairie, Nuages, Aurore, Orbite, Lune, Planète rouge, Anneaux, Nébuleuse) se fait selon cette puissance et la qualité de la charge.

---

### Règle n°1
*   **Simple, compris en quelques secondes, codes Roblox :** Extrait de `docs/jeux/lance-moi/GDD.md` (section *Règle n°1*) : « Tout le monde doit comprendre le jeu en quelques secondes, sans lire. Une action principale, des contrôles évidents (PC et mobile), des repères visuels clairs, les codes Roblox habituels (boutons, chiffres qui montent, récompenses visibles). »

---

### Checklist complète de publication d'un jeu Roblox en 2026

Voici la checklist exhaustive pour publier un jeu sur Roblox :

#### [ ] Paramètres du jeu
*   [ ] **Tranche d'âge :** Définir la cible (ex. : Tous publics / 9+ / 13+) dans les Game Settings de Roblox Studio.
*   [ ] **Questionnaire de maturité (Age Questionnaire) :** Remplir honnêtement le questionnaire sur la violence, l'humour, etc. pour obtenir la classification IARC officielle.
*   [ ] **Appareils compatibles :** Cocher les supports testés et validés (Téléphone, Tablette, Ordinateur, Console, VR).

#### [ ] Tests Mobile
*   [ ] Tester l'interface (UI) sur petits écrans tactiles (pas de boutons trop petits ou superposés).
*   [ ] Vérifier les contrôles tactiles (stick haut/bas, bouton de charge « LANCE-MOI ! »).
*   [ ] Valider la lisibilité des polices et des icônes en mode portrait et paysage si applicable.

#### [ ] Analytics
*   [ ] Activer et configurer les **Roblox Analytics** (rétention J1/J7, temps de session, entonnoir de conversion des achats).
*   [ ] Vérifier l'intégration d'événements personnalisés (ex. : palier de couche atteint, achat d'amélioration) pour suivre l'économie.

#### [ ] Game Passes & Produits Développeur
*   [ ] Créer et configurer les Game Passes (ex. : ×2 argent, +4 socles VIP).
*   [ ] Configurer les Produits Développeur (monnaie temporaire, consommables).
*   [ ] Vérifier que les achats s'affichent au bon moment (ex. après un atterrissage réussi, jamais après un échec selon le GDD). *Rappel GDD : pas de chance payante.*

#### [ ] Sécurité DataStore
*   [ ] Utiliser `UpdateAsync` pour la sauvegarde des données (argent, inventaire, socles, améliorations).
*   [ ] Implémenter un système de réessais (pulping/retry) en cas d'échec de lecture/écriture du DataStore.
*   [ ] Sauvegarder régulièrement pendant la session, à la sortie du joueur (`PlayerRemoving`) et à la fermeture du serveur (`BindToClose`).
*   [ ] S'assurer que toute la logique critique (calculs de vol, attribution des orbes, argent, inventaire) est gérée **uniquement côté serveur** (Anti-triche).

#### [ ] Modération & Conformité
*   [ ] Respecter les conditions d'utilisation de Roblox (pas de promesses de Robux gratuits, pas de liens externes non autorisés).
*   [ ] Utiliser les services de filtrage de texte (`TextService`) pour tout contenu textuel généré par les joueurs (noms, tchats éventuels).

#### [ ] Premiers jours (Lancement)
*   [ ] **Mises à jour :** Prévoir du contenu régulier (patchs correctifs, nouveaux événements de couches).
*   [ ] **Promotion :** Utiliser les outils publicitaires de Roblox (Sponsored Ads / User Ads) avec un ciblage précis pour acquérir les premiers joueurs.
*   [ ] Suivre de près les premiers rapports de bugs et retours de la communauté via les métriques et les réseaux sociaux.
