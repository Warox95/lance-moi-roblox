[délégué : gpt-6-astra-high]
**Sans accès web, je ne peux pas certifier les règles Roblox en vigueur en décembre 2026.** Le texte rapporte des témoignages, pas des preuves officielles ; les seuils, tarifs et conditions non vérifiés sont indiqués **« pas trouvé »**. Références ci-dessous : rubriques à consulter, non consultées en direct.

### 1) Recommandation : playtime, D1 et engagement
**NUANCÉ** — Ce sont des indicateurs pertinents, mais leur poids dominant dans l’algorithme est **pas trouvé** ; augmenter le playtime ne garantit ni une hausse de D1 ni davantage de recommandations. « Engagement » est trop vague pour constituer une métrique exploitable.  
**Doc Roblox :** Creator Hub → **Discovery**, analytics d’acquisition et de rétention.

### 2) Analytics décalés ; déblocage à 1 000 visites ou 10 DAU
- **NUANCÉ — Décalage :** les tableaux agrégés ne doivent pas être considérés comme du temps réel ; sélectionner une vue quotidienne change la granularité, pas nécessairement la fraîcheur.
- **INCERTAIN — Seuils :** **1 000 visites**, **10 DAU**, ou **10 DAU + 10 heures quotidiennes pendant une semaine** : confirmation officielle actuelle **pas trouvé** ; ne pas confondre accès aux analytics, disponibilité d’un tableau et accès aux comparaisons.

**Doc Roblox :** Creator Hub → **Analytics**, conditions d’accès et disponibilité des données du tableau concerné.

### 3) Mesurer soi-même playtime et D1
**VRAI, avec précautions** — Une instrumentation serveur permet de définir ses propres métriques, mais D1 exige d’attendre le lendemain et les événements `AnalyticsService` ne rendent pas forcément les tableaux instantanés.

- **Playtime :** enregistrer les durées des sessions ; distinguer *durée moyenne par session* et *temps total par joueur actif*. Prévoir sauvegardes périodiques et fermeture du serveur, sans écrire en DataStore chaque seconde.
- **D1 :** choisir une convention, par exemple : « nouveaux joueurs du jour UTC J revenus pendant J+1 / nouveaux joueurs de J » ; conserver première visite et jours d’activité dans un DataStore, puis agréger les cohortes.
- **Pour Kick a Ball As Far As You Can :** funnel `arrivée → première frappe → premier footballeur obtenu → premier revenu du stade`. Les événements custom complètent ce suivi ; un funnel ne calcule pas automatiquement D1.

**Doc Roblox :** **AnalyticsService**, **Custom events**, **Funnel events**, **Data stores**, **Retention**.

### 4) CTR minimum de 2 % ; miniature à 2,8–4 %
- **FAUX comme règle universelle** — Aucun minimum obligatoire de **2 %** n’est établi par le texte ; c’est un conseil personnel.
- **INCERTAIN — 2,8–4 % serait bas :** impossible à conclure sans placement, audience, volume et définition de la métrique ; CTR publicitaire et conversion d’une miniature en lecture ne sont pas interchangeables.

**Doc Roblox :** **Ads Manager**, **Discovery**, métriques d’acquisition et tests de miniatures.

### 5) CPP, retard et ciblage par âge
- **NUANCÉ — Définition :** dans les métriques publicitaires Roblox, CPP désigne généralement **Cost Per Play**, soit dépenses ÷ lectures attribuées, pas nécessairement coût par joueur unique ; vérifier le libellé actuel.
- **INCERTAIN — Retard :** délai exact **pas trouvé** ; recalculer avec des données également retardées ne corrige rien. « 0,5 € implique 20 joueurs » nécessite notamment une dépense de 10 € et un dénominateur compatible.
- **INCERTAIN — “16+ coûte plus cher” :** aucune règle générale établie ; cela dépend des enchères et des performances.
- **INCERTAIN — “Tous âges gaspille des clics” :** catégorie Roblox exacte « 16+ », éligibilité réelle du jeu et diffusion aux joueurs inéligibles : **pas trouvé**. L’explication attribuée à Claude n’est pas démontrée.

**Doc Roblox :** **Ads Manager**, ciblage des audiences, **Content maturity** et accès aux expériences.

### 6) Blender, Meshy, thumblox, ForgeGUI
- **VRAI — Blender gratuit :** oui ; les droits des modèles, textures et références utilisés restent à vérifier.
- **INCERTAIN — Meshy commercial :** conditions applicables à votre abonnement et aux exports **pas trouvé** ; ne pas supposer une licence commerciale automatique.
- **INCERTAIN — thumblox :** quatre crédits gratuits, technologie employée et supériorité des prompts courts : preuves **pas trouvé**.
- **INCERTAIN — ForgeGUI :** le qualifier d’« arnaque » n’est pas justifié par les seuls messages fournis.

**Docs :** licences/conditions officielles de chaque outil ; côté Roblox, documentation d’import 3D et règles de propriété intellectuelle. Roblox ne certifie pas leurs offres commerciales.

### 7) Luau ou roblox-ts
**NUANCÉ** — Luau est le langage natif de scripting Roblox ; **roblox-ts** est un outil tiers qui compile du TypeScript vers Luau. Pour votre jeu, Luau est le choix simple par défaut ; roblox-ts convient surtout à une équipe déjà à l’aise avec TypeScript et sa chaîne d’outils.  
**Docs :** Creator Hub → **Luau** ; documentation officielle **roblox-ts**, hors Roblox.

### Règles à retenir
- [Mesure] Fixer les définitions du playtime, de D1 et des fuseaux horaires.
- [Gameplay] Instrumenter frappe, récompense et premier revenu du stade.
- [Rétention] Vérifier D1 séparément : une session longue ne garantit pas un retour.
- [Publicité] Comparer CTR et CPP à placement, période et attribution identiques.
- [Budget] Confirmer unités et fraîcheur des données avant de couper une campagne.
- [Âge] Vérifier l’éligibilité officielle du jeu avant de modifier le ciblage.
- [Outils] Lire les licences commerciales ; ne pas reprendre les accusations sans preuve.
- [Code] Privilégier Luau sauf avantage concret de roblox-ts pour l’équipe.
