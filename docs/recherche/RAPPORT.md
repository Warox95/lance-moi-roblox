# Rapport · quel jeu Roblox faire (15 décembre 2026)

Recherche seulement, aucun développement lancé. Chaîne : pages web récupérées par script → premiers jets des IA gratuites (Gemini, Nemotron) → vérification et partie technique par Codex → synthèse et décision par Claude.

## Ce qui marche en ce moment (classement officiel Roblox du 15/12)

- Le haut du classement mélange des géants installés (Brookhaven 468 k joueurs simultanés, Adopt Me! 396 k, Blox Fruits 244 k, MM2 210 k) et des **jeux nés il y a quelques semaines** : Anime Pixel Legends (créé le 5 nov., 1,1 M simultanés, n°1), Snipe For Animals (14 nov., 210 k), Hyper Realistic Ragdoll (29 oct., 99 k), Road to Area 51 (15 nov., 97 k), Build an AI (14 nov., 72 k).
- Trois familles reviennent : **créatures et œufs à collectionner** (Steal An Egg n°2 avec 578 k, Snipe For Animals, Chop a Tree and Grow an Egg, Throw An Egg Into Space, Adopt Me!), **aventure ou survie à plusieurs** (99 Nights in the Forest 198 k, Road to Area 51, Survive the Liminal Train), **physique et crashs** (Hyper Realistic Ragdoll, Real Plane Damage, Ragdoll Prison, Bike Engine).
- Noël est partout dans les titres (« [🎄] », « DAY 15 🎁 ») : les gros jeux vivent d'événements datés.
- Limite : c'est une photo d'un jour. Le classement montre qui est en haut, pas les chances d'un petit studio ni la concurrence (Codex l'a rappelé).

## Ce qui fait réussir un jeu (vérifié par Codex, détails dans `6_playbook_technique_codex.md`)

- **Premières minutes** : le joueur agit tout de suite, reçoit l'outil de départ, gagne un premier vrai résultat en moins d'une minute et voit le palier suivant. Roblox vise le plaisir de jeu en 5 minutes au plus. Le rebond en début de partie est un signal négatif pour l'algorithme.
- **Rétention** : boucle courte agréable à répéter, puis progression et variété (J7), puis contenu de fin, social et mises à jour toutes les 2 à 4 semaines (J30).
- **Algorithme** : Roblox récompense rétention, temps de jeu et dépenses ensemble, mesurés sur les joueurs venus par « Recommandé pour toi ». Jouer avec des amis est aussi un signal.
- **Miniatures** : 16:9, 1920 × 1080, moins de 3 Mo, montrer le vrai jeu ; mettre 2 à 5 variantes et ne rien toucher pendant 7 jours. Le critère qui compte est le qPTR (parties qualifiées / impressions), pas seulement le clic.
- **Dépenses** : corriger la rétention avant d'optimiser les offres. Pass pour un avantage durable, produits rachetables, abonnement, offre de bienvenue, plusieurs niveaux de prix. Interdit ou risqué : fausse rareté, faux compte à rebours, tirage payant sans probabilités affichées (et selon le pays, PolicyService).
- **Beau jeu** : éclairage Realistic ou Soft avec ombres, Atmosphere, post-traitement léger (couleurs, bloom, rayons), SurfaceAppearance, assets du Creator Store filtrés par créateur vérifié avec scripts désactivés, UI animée par TweenService, Assistant de Studio pour générer modèles et matériaux.

## Thèmes recommandés

| # | Thème (original, pas une copie) | Pourquoi maintenant | Difficulté | Monétisation |
|---|---|---|---|---|
| ⭐ 1 | **Refuge de créatures** : repérer, attirer et installer des créatures, faire grandir son refuge, œufs et espèces rares, saisons | La famille la plus présente en haut (Steal An Egg, Snipe For Animals, Adopt Me!, jeux d'œufs de novembre) ; boucle simple, collection, raison de revenir | Moyenne (simulateur, peu de combat) | Forte et propre : décors, espèces cosmétiques, pass, événements |
| 2 | **Expédition à plusieurs** : un groupe traverse une route dangereuse étape par étape | Road to Area 51 n°1 des tendances, 99 Nights 8e ; se joue entre amis donc se partage | Moyenne à forte (IA ennemie, réseau) | Moyenne : véhicules, équipement, serveurs privés |
| 3 | **Physique et crashs** : vélos, avions ou poupées de chiffon, dégâts réalistes | 4 jeux de ce type dans Up-and-Coming ; vidéos faciles à partager | Faible à produire, durée de vie courte | Faible à moyenne |
| 4 | **Atelier qui grandit** : partir d'un garage et finir dans une immense usine | Build an AI 4e des tendances ; la progression se voit dans le décor | Faible à moyenne (tycoon) | Moyenne : boosts, pass |
| — | À éviter pour l'instant : RPG anime en équipe (n°1, mais très cher à produire), jeux de vol entre joueurs (« Steal a… »), saturés | | | |

**Favori : le refuge de créatures.** C'est le thème le plus fort du moment, le plus simple à construire bien, et celui où les achats sont les plus naturels et conformes. Codex en a déjà écrit les 10 premières minutes, case par case. On peut y greffer plus tard le meilleur du thème 2 (migrations à guider entre amis).

## Fichiers
- `1_` à `4_` : premiers jets des IA gratuites (à lire avec `5_verification_codex.md`, qui liste leurs erreurs).
- `6_playbook_technique_codex.md` : le guide technique complet (premières minutes, boucles, achats, amis, miniatures, métriques, services Luau).
- `brut/` : sources (classement du jour, guides Roblox, DevForum).
- Skills créés : `.claude/skills/roblox-*` (voir LISEZMOI).

## Mise à jour : concepts hybrides (le refuge seul fait « déjà vu »)

Chaque concept croise des familles qui marchent dans le classement du 15/12, pour un jeu qu'on n'a pas encore vu sur TikTok.

| # | Concept | Mélange de | Boucle en une phrase | Effort |
|---|---|---|---|---|
| ⭐ 1 | **Convoi** | expédition à plusieurs (Road to Area 51, 99 Nights) + crashs physiques (Real Plane Damage, Bike Engine) + atelier qui grandit (Build an AI) | 2 à 6 amis traversent une route de plus en plus folle dans un camion bricolé qui se casse en morceaux ; entre deux trajets on le répare et on l'améliore | Moyen-fort |
| 2 | **Lance-moi** | lancer vers l'espace (Throw An Egg Into Space) + ragdoll (Hyper Realistic Ragdoll) + collection | On se catapulte soi-même toujours plus haut, on traverse des couches (nuages, orbite, planètes) et on ramène des objets rares pour améliorer le lanceur | Faible : le plus rapide à sortir |
| 3 | **Le dernier train** | train liminal (Survive the Liminal Train) + survie de nuit (99 Nights) + construction | Un train qui ne s'arrête jamais : le jour on ajoute et aménage des wagons, la nuit on les défend ensemble aux stations | Moyen |
| 4 | **Livraison de l'extrême** | ragdoll et restaurant (Ragdoll Restaurant) + coopération + collection de clients | En équipe, on livre des colis fragiles ou vivants (œufs, créatures) à travers des cartes absurdes ; les clients livrés rejoignent une collection | Moyen |

**Favori : Convoi.** Il réunit trois familles en hausse d'un coup : on y joue entre amis (signal fort pour l'algorithme), chaque crash fait une vidéo à partager, et l'atelier donne la progression et les achats (pièces, peintures, klaxons, camions). Risque : physique des véhicules en réseau, à prototyper tôt. Si on veut sortir quelque chose très vite pour tester le marché, **Lance-moi** se fait en quelques semaines.

## Notes sur 100 (estimations de Claude d'après la recherche, pas une garantie)

Barème : potentiel (la demande vue dans le classement) /35 · concurrence (plus c'est saturé, moins de points) /25 · facilité de code /20 · rapidité de dev /20. Durées pour une petite équipe avec Claude + Codex.

| Concept | Potentiel /35 | Concurrence /25 | Code /20 | Durée /20 | **Total** | Dev estimé |
|---|---|---|---|---|---|---|
| ⭐ **Lance-moi + drops rares** (hybride) | 31 | 17 | 16 | 16 | **80** | 4 à 6 semaines |
| Lance-moi (simple) | 26 | 17 | 18 | 18 | **79** | 3 à 5 semaines |
| Tycoon de créatures, drops de plus en plus rares | 33 | 8 | 15 | 14 | **70** | 6 à 8 semaines |
| Convoi | 28 | 20 | 9 | 9 | **66** | 3 à 4 mois |
| Le dernier train | 25 | 19 | 10 | 10 | **64** | 2 à 3 mois |
| Livraison de l'extrême | 22 | 18 | 12 | 12 | **64** | 2 mois |
| RPG anime en équipe | 34 | 6 | 5 | 4 | **49** | 6 mois et plus |

**Recommandation : Lance-moi + drops rares.** On se catapulte vers l'espace ; chaque couche traversée (nuages, orbite, lune, planètes) fait tomber des créatures ou objets de rareté croissante ; on les expose dans sa base, qui rapporte de l'argent (tycoon) pour améliorer le lanceur et aller plus haut. Style visuel anime/cartoon pour profiter de cette vague sans le coût d'un RPG. Prend les trois choses qui marchent (tycoon, drops rares, collection), avec un lanceur que personne n'a encore croisé avec la collection. Physique simple, peu de réseau, sortie rapide pour tester le marché.
Point de vigilance : les drops restent gratuits (gagnés en jouant). Vendre de la « chance » contre des Robux compte comme un tirage payant : probabilités affichées et contrôle PolicyService obligatoires, donc pas au lancement.

## Conseils des créateurs (TikTok, YouTube, Reddit) et Discord · recherche web de Codex

Détails et sources datées : `7_conseils_createurs_et_discord.md`. Reddit bloque les scripts et TikTok la lecture directe : Codex est passé par sa recherche web ; les IA gratuites n'ont pas accès au web.
- Ce qui revient : laisser jouer tout de suite (tutoriel bloquant et boutons d'achat sur l'écran mobile font partir), mesurer J1/J7 et l'entonnoir puis corriger, mises à jour fréquentes (Grow a Garden : chaque semaine), miniature d'action contrastée plutôt qu'un logo, pas d'achats envahissants à l'arrivée.
- Idées reçues contredites par Roblox : payer des pubs ne fait pas entrer dans « Recommandé pour toi » (les joueurs venus par pub n'y comptent pas) ; plus de monétisation ne suffit pas à être poussé ; le meilleur CTR n'est pas forcément la meilleure miniature (c'est le qPTR qui compte).
- TikTok : clips du vrai jeu, moment fort dès la première seconde, titre exact affiché ; quelques milliers de vues peuvent ne donner qu'une poignée de joueurs.
- Discord à rejoindre : **RoDevs** (discord.com/invite/rodevs) pour l'entraide, **HiddenDevs** (discord.com/invite/hd) pour recruter, et le **DevForum** Roblox. Invitations trouvées sur le DevForum et vérifiées le 15/12.
- Nouveau skill : `roblox-lancement-marketing`.

## Analyse en profondeur des boucles du top 30 (Codex, recherche web jeu par jeu)

Détails, liens et structure de progression : `8_mecaniques_top30.md`. Les IA gratuites ont échoué sur cette tâche (les descriptions ne suffisent pas) ; Codex a regardé les wikis et guides de chaque jeu.
- Quasi universels : game pass (30/30), événements datés (29), améliorations en monnaie du jeu (22), codes (19), quêtes (19), tirages avec rareté affichée (18), zones à paliers (18), récompenses de temps et séries (18).
- Chez les simulateurs/tycoons/collection : améliorations et zones partout, tirages 14/14, index 11/14, revenu passif 10/14 ; l'entraînement par répétition (Steal An Egg, Snipe For Animals, Throw An Egg Into Space, Chop a Tree…) est le moteur des hits de novembre.
- ⚠️ Concurrent direct : **Throw An Egg Into Space** (créé le 10/11/2026, 73 k joueurs) fait déjà « entraîner sa force → lancer vers l'espace → zones dont la Lune → un pet à chaque retour ». Lance-moi doit se différencier (le joueur lancé lui-même, collection par couche, base productive, coop) et sortir vite.
- Nouveau skill : `roblox-boucles-progression`.
