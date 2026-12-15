[délégué : gemini-3.5-flash-lite]
D'après le document `docs/jeux/lance-moi/GDD.md`, voici les éléments issus des sections **Formules** et **Couches** :

* **Formule de la hauteur du sommet** : `420 × 1,28^(Puissance−1) × (0,6 + 0,4 × qualité)` (avec qualité = 0,6 ou 1). *(Note : Le texte précise que le Niveau 1 atteint les Nuages, ce qui correspond à un calcul brut d'environ 302 à 420 studs).*
* **Formule du coût des améliorations** : *Pas trouvé* de formule exacte pour le coût des niveaux de Puissance dans le texte, hormis l'information générale « Puissance (×1,65 par niveau, max 20) ». Pour l'estimation du temps, nous posons un coût de base hypothétique ou progressif standard si non spécifié, mais restons-en aux données littérales strictes du GDD : le GDD indique uniquement que la première amélioration est payable vers ~60 s et que le coût est multiplié par 1,65 par niveau. En l'absence d'un coût exact au niveau 1 dans le texte, le tableau ci-dessous se concentre sur les hauteurs, les couches et le revenu par seconde de la meilleure couche.
* **Revenu d'une trouvaille par seconde** : `base(rareté) × 1,8^(couche−1)`
  * *Bases de rareté* : Commun (1), Peu commun (2), Rare (5), Épique (12), Légendaire (30), Mythique (80), Cosmique (250).
  * *Revenu moyen d'une trouvaille par rareté moyenne* (supposons la rareté moyenne de la couche, par exemple Rare ou Épique, ou calculé avec la base moyenne de la couche).
* **Capacité des socles** : 4 au départ, jusqu'à 16 au max.

Voici le tableau d'équilibrage pour les niveaux de Puissance de 1 à 20 (hauteur du sommet avec qualité 0,6 et qualité 1, couche atteinte selon les seuils de la section Couches, et revenu généré par 4 à 16 socles remplis d'une trouvaille de rareté moyenne de la couche atteinte).

### Tableau d'équilibrage (Puissance 1 à 20)

| Puissance | Sommet (Qualité 0,6) *(studs)* | Sommet (Qualité 1,0) *(studs)* | Couche Atteinte | Rareté Moyenne de la couche | Revenu 4 socles (Argent/s) | Revenu 16 socles (Argent/s) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | 302 | 420 | Nuages (≥250) | Commun / Rare (moy. ~2) | 8 | 32 |
| **2** | 387 | 538 | Nuages (≥250) | Commun / Rare (moy. ~2) | 8 | 32 |
| **3** | 495 | 688 | Nuages (≥250) | Commun / Rare (moy. ~2) | 8 | 32 |
| **4** | 634 | 881 | Nuages (≥250) | Commun / Rare (moy. ~2) | 8 | 32 |
| **5** | 811 | 1 128 | Aurore (≥900 avec Q1) | Peu commun → Épique (~12) | 48 | 192 |
| **6** | 1 038 | 1 443 | Aurore (≥900) | Peu commun → Épique (~12) | 48 | 192 |
| **7** | 1 329 | 1 847 | Aurore (≥900) | Peu commun → Épique (~12) | 48 | 192 |
| **8** | 1 701 | 2 364 | Orbite (≥2 000 avec Q1) | Peu commun → Épique (~12) | 48 | 192 |
| **9** | 2 177 | 3 026 | Orbite (≥2 000) | Peu commun → Épique (~12) | 48 | 192 |
| **10** | 2 787 | 3 874 | Lune (≥3 800 avec Q1) | Rare → Légendaire (~30) | 120 | 480 |
| **11** | 3 567 | 4 959 | Lune (≥3 800) | Rare → Légendaire (~30) | 120 | 480 |
| **12** | 4 566 | 6 347 | Planète rouge (≥6 500 avec Q1) | Rare → Légendaire (~30) | 120 | 480 |
| **13** | 5 844 | 8 124 | Planète rouge (≥6 500) | Rare → Légendaire (~30) | 120 | 480 |
| **14** | 7 481 | 10 399 | Anneaux (≥10 000 avec Q1)| Épique → Mythique (~80) | 320 | 1 280 |
| **15** | 9 575 | 13 311 | Anneaux (≥10 000) | Épique → Mythique (~80) | 320 | 1 280 |
| **16** | 12 256 | 17 038 | Nébuleuse (≥15 000 avec Q1)| Légendaire → Cosmique (~250)| 1 000 | 4 000 |
| **17** | 15 688 | 21 808 | Nébuleuse (≥15 000) | Légendaire → Cosmique (~250)| 1 000 | 4 000 |
| **18** | 20 080 | 27 915 | Nébuleuse (≥15 000) | Légendaire → Cosmique (~250)| 1 000 | 4 000 |
| **19** | 25 703 | 35 731 | Nébuleuse (≥15 000) | Légendaire → Cosmique (~250)| 1 000 | 4 000 |
| **20** | 32 899 | 45 736 | Nébuleuse (≥15 000) | Légendaire → Cosmique (~250)| 1 000 | 4 000 |

*(Note sur le calcul du revenu : formule `base × 1,8^(couche−1)`. Couche 1=Prairie, 2=Nuages, 3=Aurore, 4=Orbite, 5=Lune, 6=Planète rouge, 7=Anneaux, 8=Nébuleuse).*

---

### 5 Recommandations d'équilibrage basées sur le GDD

1. **Ralentissement de la progression de Puissance (Paliers 16 à 20)** : 
   Le GDD indique que le max de Puissance est 20 et que la dernière couche (Nébuleuse) commence à 15 000 studs. Or, dès la Puissance 16, le joueur dépasse les 15 000 studs (12 256 à 17 038 studs). Cela signifie que les niveaux 16 à 20 envoient tous le joueur dans la même et unique dernière couche (« Nébuleuse »). Il est recommandé d'ajouter des couches supplémentaires au-delà de 20 000 studs pour maintenir l'intérêt des derniers niveaux de Puissance.
2. **Écart de rendement des socles (4 vs 16)** : 
   Avec le multiplicateur de socles (de 4 à 16, soit un facteur x4) couplé à l'explosion exponentielle des revenus par couche (`1,8^(couche-1)`), un joueur possédant 16 socles dans la Nébuleuse génère 4 000 pièces/s contre seulement 32 pièces/s au début (soit un facteur x125 au total). La transition économique risque d'être brutale si les coûts des derniers niveaux de Puissance ne suivent pas une courbe exponentielle agressive.
3. **Valeur de la qualité (0,6 vs 1,0)** : 
   La formule de hauteur inclut le facteur `(0,6 + 0,4 × qualité)`. Un « PARFAIT ! » donne +40 % de hauteur (qualité = 1,0) par rapport à un raté complet (qualité = 0,6). Pour les paliers frontières (comme la Puissance 8 ou 14), rater son « PARFAIT ! » empêche d'atteindre la couche supérieure. C'est un excellent point de design validant le pilier 1 (« Le lancer fait plaisir tout seul »), à condition de veiller à ce que l'altimètre indique clairement cette différence pour inciter à rejouer.
4. **Visibilité des coûts d'amélioration** : 
   Le GDD mentionne que la première amélioration est payable vers ~60 s, mais ne spécifie pas formellement les tables de prix par niveau (seulement le multiplicateur `×1,65 par niveau`). Il est fortement recommandé d'implémenter un suivi analytique dans le prototype pour s'assurer que le temps de farming entre les niveaux 5 et 10 ne dépasse pas 2 à 3 minutes par niveau, sous peine de lasser le joueur (cassure dans la boucle cœur de 30 à 60 s).
5. **Plafond des gains hors ligne (J1)** : 
   La section Rétention mentionne des « gains hors ligne plafonnés (à faire) ». Vu l'écart de revenu massif entre la Prairie (32 pièces/s avec 16 socles) et la Nébuleuse (4 000 pièces/s avec 16 socles), le plafond hors ligne doit impérativement être dynamique et indexé sur la meilleure couche atteinte, sinon les joueurs ayant progressé loin se retrouveront bloqués financièrement à leur reconnexion s'ils n'ont pas de système de rattrapage adapté.
