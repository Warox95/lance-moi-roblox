# Leçons : règles vérifiées à appliquer à chaque tâche

À lire avant toute tâche de conception, de code ou de contenu. Une règle = une ligne concrète + sa source. Si une demande de l'utilisateur contredit une règle, le dire et proposer mieux (il le demande).
Format : `- [domaine] règle · source`. Les skills `roblox-*` détaillent chaque domaine.

## Première session et rétention
- [1re minute] Premier lancer en moins de 10 s, un seul geste (maintenir puis relâcher), aucun tutoriel qui bloque les commandes · docs/recherche/10_conseils_astume.md, 7_conseils_createurs_et_discord.md
- [1re minute] Butin garanti dès la première couche (Nuages), record et distance jusqu'à la couche suivante affichés · 10_conseils_astume.md, 8_mecaniques_top30.md
- [1re minute] Vers 30 s : guider le premier placement sur un socle et montrer ce qu'il produit pendant le vol · 10_conseils_astume.md
- [1re minute] Vers 60 s : une amélioration de Puissance abordable, gain affiché en mètres, sans bloquer le départ · 10_conseils_astume.md
- [boucle] Superposer les horloges de récompense : chaque geste, chaque essai, revenu en parallèle, première découverte, seuil, retour différé · 8_mecaniques_top30.md
- [boucle] Séparer stat entraînée gratuitement (jambes/Force), matériel acheté (lanceur), réussite du geste ; afficher l'effet en chiffres avant achat · 8_mecaniques_top30.md
- [boucle] La prochaine couche est visible depuis la base et chiffrée (« encore X m ») ; chaque couche change décor, lumière, son et drops · 8_mecaniques_top30.md
- [rétention] Mises à jour et événements datés très fréquents (29/30 du top) ; Noël : découverte saisonnière gratuite dans le carnet · 8_mecaniques_top30.md, 10_conseils_astume.md
- [mesure] Suivre l'entonnoir premier vol → placement → amélioration → 2e départ, J1/J7 par source et appareil · 6_playbook_technique_codex.md, 10_conseils_astume.md

## Monétisation
- [achats] Rien qui couvre l'écran mobile, pas d'offre à l'arrivée ni après un échec · 7_conseils_createurs_et_discord.md
- [hasard] Pas de chance ni de tirage achetable (Robux ou monnaie achetable) sans probabilités exactes + PolicyService ; au lancement : produits à contenu fixe · 8_mecaniques_top30.md (règle Roblox paid-random-items)
- [serveur] Le serveur valide tout gain ; tester double collecte, vol interrompu, reconnexion · 6_playbook, 10_conseils_astume.md

## Découverte, pubs, miniatures
- [pubs] Les joueurs venus par pub ne comptent pas pour « Recommandé pour toi » : la pub sert à trouver les défauts ; petit budget, une question à la fois · 7_conseils_createurs_et_discord.md (FAQ Découverte Roblox)
- [pubs] Indicateurs Discord : CPP (coût par joueur) et DAU ; comparer deux cadrages du même saut réel, garder celui qui amène le plus de joueurs au premier vol à coût égal · brut/discord_analyse_ia.md, 10_conseils_astume.md
- [miniatures] Scène d'action contrastée plutôt qu'un logo ; 2 à 5 variantes, ne rien toucher 7 jours ; juger au qPTR, pas au seul CTR · 6_playbook, 7_conseils
- [TikTok] Filmer le vrai jeu, moment fort dès la 1re seconde, titre exact visible · 7_conseils_createurs_et_discord.md

## Visuel et IA
- [VFX] Effets faits dans Studio (ParticleEmitter Flipbook, Beam, Trail) avec textures gratuites légales (Kenney CC0, packs open source du DevForum) ; jamais d'assets de jeux leakés · 9_banques_vfx.md, brut/conseils_discord.txt
- [IA] Toujours donner contexte et skills à l'IA pour les visuels (sans contexte : rendu « pixel ») ; prompts courts et précis plutôt qu'à rallonge · brut/conseils_discord.txt
- [outils] Pas d'outil payant (VibeStarter 147 €, etc.) : on a déjà l'équivalent (Claude, Codex, MCP Studio, Rojo) · brut/vibestarter_resume.md

## Positionnement
- [concurrence] Throw An Egg Into Space fait déjà « force → lancer vers l'espace → Lune → pet » : se différencier (on lance le joueur, collection par couche, base qui rapporte, coop) et sortir vite · 8_mecaniques_top30.md

## Tous les conseils d'Astume (@4stume, créateur de Make Cards, pic 14 959 joueurs) · docs/recherche/10_conseils_astume.md
- [idée] Écrire le rêve du joueur en une phrase et l'action répétée en trois verbes ; juger l'idée sur J1 et la durée de session. Lance-moi : « Je veux atteindre la Lune à la force de mes jambes » → lancer, récolter, améliorer · vidéo du 19/11/2026
- [amélioration] Faire essayer le lancer AVANT de proposer une amélioration ; au retour du premier vol payable en monnaie du jeu, montrer le gain de hauteur, mesurer le taux de 2e départ avec/sans · non vérifié (vidéo introuvable)
- [sortie] Ne pas bloquer la sortie sur un groupe de bêta-testeurs : observer un novice sur téléphone sans rien lui expliquer et noter où il hésite · non vérifié
- [anti-triche] Pas de système de détection sophistiqué au départ, MAIS le serveur calcule tous les gains et refuse un double crédit pour un même seuil du même vol (règle Roblox, non négociable) · avis Astume non vérifié + doc Roblox client-server-boundary
- [croissance] Dater chaque changement et comparer joueurs simultanés, nouveaux joueurs par source et retour J1 ; un pic pendant une pub ne prouve pas une hausse durable · Make Cards
- [miniatures pub] Partir de la meilleure image (ex. 3,9 % de clics), garder l'original comme témoin, faire produire par un agent des variantes proches en changeant UN élément (ex. cadrage du personnage) ; juger au coût par joueur qui termine son premier vol, pas au seul clic · vidéo du 15/12/2026 ; Ads Manager Roblox = 10 miniatures par campagne
- [revenus] Budget établi sur un mois faible ; séparer Robux gagnés, euros encaissés, pubs et outils. Ordres de grandeur annoncés (17 000 € le 1er mois d'un jeu puis ~3 900 € en octobre) · non vérifiés, vidéos des 10 et 15/12/2026
- [Noël] Commencer tôt : partir de zéro mi-décembre pour Noël est peu probable. Tester la boucle maintenant ; si elle marche, ajouter un objectif de saison léger et réversible · vidéo du 14/12/2026
- [modèle IA] Pour coder beaucoup avec un petit forfait, il préfère Opus à Astra 6.3 (peur d'épuiser le quota) ; chez nous : tester le même correctif Luau sur deux modèles et comparer erreurs, reprises et quota · vidéo du 14/12/2026, non vérifié
- [boucle type] Make Cards : dessiner des cartes → faire des paquets → servir des clients → embaucher → agrandir l'usine (tycoon où l'on crée soi-même ce qu'on vend) · fiche Roblox Make Cards

## Discord 14-15/12 (en attente de vérification Codex) · brut/conseils_discord_14-15dec.txt, brut/discord2_analyse_ia.md
- [algo] Priorité au temps de jeu : s'il monte, J1 suit ; l'algo regarde surtout temps de jeu, J1 et engagement · avis Discord, à vérifier
- [mesure] Mettre nos propres stats dans le jeu (temps de jeu, J1) car les analytics Roblox sont décalées ; vue quotidienne débloquée vers 1 000 visites · avis Discord, seuil à vérifier
- [pubs] Viser au moins 2 % de CTR ; calculer le CPP soi-même (stats de pub décalées) ; cibler l'âge du jeu, sinon on paie des clics de joueurs qui ne peuvent pas jouer ; le 16+ coûte plus cher · avis Discord, à vérifier
- [outils] Sites d'IA « miniature/UI » (thumblox, ForgeGUI) jugés décevants par les devs ; Blender est gratuit ; Meshy pour la 3D par IA à tester (licence à vérifier) · avis Discord

- [UI] Méthode UI cohérente : image de référence → une IA image retire textes/boutons/icônes et les sort séparément → dossier d'assets → Claude n'utilise QUE ces images pour toutes les fenêtres (sac, boutique, index, paramètres) · brut/tiktoks_ui_16dec.md (@dreamspiredev)
- [UI] Boutons style simulateur : couleurs vives, icône + texte, contour épais ; animer avec 4 effets refaits en TweenService/UIGradient : douceur au survol/clic, icône qui penche, icônes qui rebondissent, reflet sur le texte · brut/tiktoks_ui_16dec.md (@phoxik.dev, @professor_chaos.214)

## Son
- [SFX] Les sons peuvent se fabriquer avec Claude en empilant des enregistrements libres de droits selon un plan JSON (fichier, début, volume, pitch) ; ne pas installer de skill « lien en bio » sans l'avoir lu · brut/tiktok_lokio_sfx.md

## Compilation des rapports de recherche (premier jet IA gratuite, à vérifier par Codex)
- **Permettre au joueur d'agir immédiatement avec une action compréhensible sans tutoriel bloquant** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Recevoir l'outil de départ et gagner un premier vrai résultat en moins d'une minute** (source : docs/recherche/RAPPORT.md)
- **Afficher clairement l'emplacement libre dans la base après l'atterrissage du premier tir** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Mettre en place une boucle courte agréable à répéter avec progression et variété** (source : docs/recherche/RAPPORT.md)
- **Proposer un entraînement répétitif pour augmenter une capacité durable ou sa maîtrise** (source : docs/recherche/8_mecaniques_top30.md)
- **Installer un index pour suivre les découvertes et bestiaires du joueur** (source : docs/recherche/8_mecaniques_top30.md)
- **Utiliser les compagnons équipés ou placés pour octroyer des bonus de statistiques** (source : docs/recherche/8_mecaniques_top30.md)
- **Permettre au joueur de progresser à travers des zones ou des paliers spatiaux** (source : docs/recherche/8_mecaniques_top30.md)
- **Afficher les probabilités numériques réelles pour tout tirage ou objet aléatoire** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Respecter les restrictions individuelles de hasard payant avec ArePaidRandomItemsRestricted** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Animer l'UI à l'aide de TweenService pour fluidifier les interactions** (source : docs/recherche/RAPPORT.md)
- **Soigner la lisibilité mobile en évitant les boutons d'achat envahissants qui bloquent les commandes** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Utiliser un éclairage Realistic ou Soft avec ombres, Atmosphere et post-traitement léger** (source : docs/recherche/RAPPORT.md)
- **Appliquer des SurfaceAppearance et utiliser des assets du Creator Store filtrés par créateur vérifié** (source : docs/recherche/RAPPORT.md)
- **Corriger la rétention avant d'optimiser les offres et la monétisation payante** (source : docs/recherche/RAPPORT.md)
- **Proposer un pass pour un avantage durable, des produits rachetables ou une offre de bienvenue** (source : docs/recherche/RAPPORT.md)
- **Permettre de jouer en coopération avec des amis pour favoriser l'algorithme de recommandation** (source : docs/recherche/RAPPORT.md)
- **Tester régulièrement l'entonnoir d'acquisition et de rétention J1/J7** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Créer des clips montrant le vrai jeu avec un moment fort dès la première seconde** (source : docs/recherche/7_conseils_createurs_et_discord.md)
- **Concevoir des miniatures 16:9 de 1920x1080 (moins de 3 Mo) basées sur l'action contrastée et le qPTR** (source : docs/recherche/RAPPORT.md)

## Références vidéo de l'utilisateur
- **En vol : compteur de chance avec trèfle en haut au centre, qui monte à chaque ramassage ; nom de zone et barre de progression dessous ; combo à droite ; traînée lumineuse ; couleurs néon par zone** (source : docs/jeux/lance-moi/references_tiktok.md)
