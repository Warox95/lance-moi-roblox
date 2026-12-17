# STYLE.md — Kick a Ball As Far As You Can

> **Principe n°1 : même sensation que la vidéo de référence.** Enfantin, joyeux, dopamine : couleurs vives, formes rondes et bombées, gros chiffres qui montent, effets de récompense, rebonds, étoiles et confettis, révélations spectaculaires, sons. On change seulement la fantasy (footballeurs) ; boucle, rythme et ressenti restent ceux de la vidéo. Nos propres graphismes, jamais ceux de l'autre jeu.





## Captures de référence : TRAIT POUR TRAIT (utilisateur, 16/12) — prime sur TOUT le reste
**Les codeurs visuels DOIVENT ouvrir ces images avant de coder** (Claude : Read ; Codex : image jointe) :
- `C:/Users/Gamberge/RobloxGames/docs/jeux/kick-a-ball/refs/1_layout.png` (monde, parcelles, HUD)
- `C:/Users/Gamberge/RobloxGames/docs/jeux/kick-a-ball/refs/2_reveal.png` (révélation)
- `C:/Users/Gamberge/RobloxGames/docs/jeux/kick-a-ball/refs/3_tunnel.png` (tunnel, HUD de tir)
- `C:/Users/Gamberge/RobloxGames/docs/jeux/kick-a-ball/refs/4_chance.png` (chance, fast-follow)

Avant toute fusion visuelle, le relecteur compare la capture du jeu à la référence et liste les écarts. On copie disposition, formes, couleurs et tailles ; pas les noms, personnages ni icônes propres à l'autre jeu.

### Commun aux 4 images : tout est en PLOTS (studs)
Chaque surface (sol, murs, arbres, neige, personnages) montre des plots carrés. Sur les Parts : `Texture` sur les faces visibles, `Texture = "rbxassetid://6348166067"` (repli 7447638591), `StudsPerTileU/V` = 1 à 2, teintée à la couleur de la pièce (`Color3`). Remplace « SmoothPlastic majoritaire / aucune texture » du §3. Couleurs très saturées, lumière vive, aucun gris ni terne. Police arrondie grasse (FredokaOne), texte blanc à contour noir très épais.

### 00 / 1_layout.png — monde et HUD
- Sol : damier de deux verts vifs (≈ `#35E01C` / `#2BC915`), cases ≈ 4 studs, à perte de vue ; bords du monde ≈ vert-jaune plus clair. Ciel bleu franc `#3AA8F0`.
- Parcelles : carrés côte à côte sur l'herbe, clôtures BASSES en bois CLAIR (crème `#E8C98A`, poteaux + 2 lisses), une ouverture devant ; PAS de dalle, PAS de socles bleus visibles, intérieur = le même damier.
- Devant les parcelles : un mur-falaise (face de terre brune en damier de blocs, dessus herbe qui déborde en dents irrégulières), et l'entrée du tunnel ; bande orange au seuil. Un petit kiosque « VENDRE » à auvent rayé rouge/blanc contre la falaise.
- Décor DENSE sur les côtés et au loin : grands sapins de Noël en étages (anneaux verts, guirlande dorée, boules de couleur, étoile), bonshommes de neige en blocs (chapeau noir, écharpe rouge), cadeaux colorés, arbres à tronc orange-brun et feuillage en dalles (vert, rose, magenta), collines en gradins jusqu'à l'horizon.
- Objectif en haut au centre : une seule ligne blanche contour noir, très grosse (≈ 7 % de la hauteur), sans fond.
- Gauche, mi-hauteur, collés au bord : boutons carrés vert foncé à contour noir, GRANDE icône qui déborde (panier rouge = Boutique, livre bleu = Index/Collection), libellé blanc contouré en bas.
- Droite, mi-hauteur : bouton large ROUGE « Passe de Noël » (ticket à gauche, reflet blanc), dessous bouton carré ORANGE à grande icône (patte = Équipe).
- Bas gauche : deux compteurs sans fond (icône + nombre) empilés. Bas droit : « [icône] Blizzard DANS 19:24 » (nom en bleu). Bas centre : la case d'objet tenu.
- Flèche de guidage : gros triangle jaune contour noir pointant vers le bas + traînée de petits chevrons au sol.
- Au-dessus des perso posés : pastille ronde portrait + pseudo, « $/s » vert, multiplicateur orange.

### 01 / 2_reveal.png — révélation
- Plein écran 3D, bande noire fine en haut ; AUCUN panneau, AUCUNE carte opaque, aucun bouton.
- Caméra basse face au personnage centré, qui occupe ≈ 35 % de la hauteur, bras écartés ; fin contour noir autour de lui.
- Derrière lui : éventail de 9 à 11 rayons blancs semi-transparents en demi-cercle, coupés net à l'horizontale à mi-corps.
- Nom ÉNORME blanc contour noir en haut au centre (≈ 9 % de la hauteur) ; dessous la rareté seule, petite, à sa couleur, contour noir ; sous les pieds « +$15/s » vert vif contour noir, gros.
- Décor : damier vert à plots, mur de terre brune en blocs, grottes noires cadrées de bleu clair en escalier, arbres blocs, sapins au-dessus du mur, ciel bleu.

### 02 / 3_tunnel.png — tunnel et HUD de tir
- Canyon droit très LARGE (≈ 80 studs de sol) et très LONG, visible d'un bout à l'autre ; murs hauts (≈ 30 studs) en damier de briques, couronnés d'herbe dentelée et d'arbres.
- Zones en bandes nettes au sol ET sur les murs : vert (murs bruns, bandes grises) → vert-jaune → jaune (murs roses) → turquoise/arc-en-ciel → violet au fond.
- Grottes noires à cadre bleu clair en escalier, régulières des deux côtés, à la base des murs.
- Dans les zones : objectifs vivants (ici footballeurs/mannequins), arbres à tronc orange, champignons, cadeaux, petite barrière blanche.
- Étiquette de rareté contourée flottant au-dessus (« PAS COMMUN » vert) ; repère de record : icône cible rouge + texte rouge contouré, posé dans l'espace du tunnel.
- HUD : jauge VERTICALE à gauche, fine, longue (≈ 35 % de la hauteur), rouge en dégradé, contour noir, curseur cible rouge ; au-dessus et au-dessous, touche carrée arrondie (contour noir) + libellé blanc. Objectif en haut au centre. Compteur en bas à gauche. Rien d'autre : pas de gros bouton, pas de bulle d'aide, centre libre.

### 03 / 4_chance.png — chance (fast-follow)
- En haut au centre « Chance x1 » vert clair contour noir, un trèfle pixel art de chaque côté.
- Au centre un gros dé doré pixel art (dégradé jaune→orange, points bruns, contour noir épais) tenu à un manche gris-bleu, qui tourne ; grands arcs de traînée blancs/gris en tourbillon avec ombres bleu nuit.

## 04. Retour du Test 1 (utilisateur, 16/12) — prime sur le reste
- **Espace** : parcelles plus grandes et bien espacées, tunnel beaucoup plus large et long, grands vides dégagés. **Montagnes voxel à plots tout autour** de la carte (falaises en gradins, sommets enneigés, horizon lointain).
- **Cinématique de frappe** : pose de frappe animée, caméra en travelling qui suit le ballon, léger ralenti à l'impact, shake/zoom ≤ 0,3 s, traînée, anneau d'impact, retour caméra, puis révélation (§01). Skippable d'un tap.
- **Cartes footballeurs « carte joueur »** : note globale /100 en très gros, poste (GB, DEF, MIL, ATT), 6 mini-stats (VIT, TIR, PAS, DRI, DEF, PHY), drapeau et écusson INVENTÉS, fond bronze/argent/or/spécial selon la rareté, nom parodique. Esprit des cartes de jeu de foot, SANS nom, logo, police ni mise en page EA/FIFA. Affichée sur la plaque du socle, à la révélation, dans la Collection.
- **UI entièrement refaite** d'après §00 + §0, un seul thème (Theme.luau) décliné partout, animations.

## 0. Références principales (TikToks de l'utilisateur) — priorité n°1
Liens : https://vm.tiktok.com/ZGd47p7UC/ · https://vm.tiktok.com/ZGd4742Hp/ · https://vm.tiktok.com/ZGd47QgFd/ · https://vm.tiktok.com/ZGd47EF7U/ (analyse : docs/LECONS.md l. 54-55, section Discord 14-15/12, [UI]).
On en prend :
- **Une image de référence de l'UI**, découpée en boutons, icônes et cadres réutilisés dans TOUTES les fenêtres (HUD, cartes, boutique, Collection). Aucun style d'UI inventé fenêtre par fenêtre.
- **Boutons style simulateur** : couleurs vives, icône + texte, contour épais.
- **4 animations** (TweenService/UIGradient, faites maison) : douceur au survol/clic, icône qui penche, icônes qui rebondissent, reflet qui passe sur le texte.
- **Modèles et décors** du même esprit : volumes simples et lisibles, couleurs franches, contour/relief marqué, rien de terne.
Le reste de ce fichier s'applique tel quel.

## 1. Direction : « Le stade des champions improbables »

**Un stade-jouet en plein soleil : un ballon traverse des buts géants, puis des footballeurs absurdes deviennent les trophées vivants de ton équipe qui rapporte.** Style Roblox natif, volumes simples, couleurs franches ; signature graphique : **socles en forme de crampon et plaques de collection façon autocollants sportifs**.

Les observations montrent trois leviers lisibles immédiatement : geste évident, objet héros surdimensionné, distance ou revenu spectaculaire. On garde cette hiérarchie, pas l’accumulation de néons. Le terrain reste calme ; ballon, récompense et chiffres dominent.

| Référence | Ce qu’on prend |
|---|---|
| **Steal a Brainrot** | Collection exposée sur une grille, silhouettes reconnaissables, rendement `$ /s` visible. Pas ses créatures ni son identité rouge/verte. |
| **Kick a Lucky Block** | Pose de frappe claire, ballon au premier plan, jauge verticale « PERFECT! ». Aucun lucky block. |
| **Pet Simulator 99** | Finition cartoon propre, récompenses désirables, raretés cohérentes et interfaces généreuses. Pas de pets cubiques. |

## 2. Palette

**Huit couleurs de structure**, utilisées sans dégradés dans le monde :

| Nom / usage | Hex | Nom / usage | Hex |
|---|---|---|---|
| Bleu vestiaire — fond UI | `#153B66` | Vert pelouse — herbe | `#4CD137` |
| Bleu midi — ciel | `#55C8FF` | Orange crampon — action | `#FF8A24` |
| Menthe cash — argent, validation | `#63F5A5` | Blanc craie — texte, lignes | `#FFFFFF` |
| Encre — contours | `#142338` | Crème tribune — architecture | `#FFF0CF` |

**Raretés**, réservées aux badges, bordures et effets : Common `#C9D0DA` ; Uncommon `#7DE24B` ; Rare `#4299FF` ; Epic `#AD65F5` ; Legendary `#FFD34E` ; Mythic `#FF526A` ; Diamond `#55E7F5` ; Secret `#FF70D4`, avec **double liseré blanc**. Pas d’arc-en-ciel animé permanent. Toujours couleur **+ nom + symbole**, jamais couleur seule.

## 3. Monde et carte
> **Remplacé (16/12)** pour les matériaux et la lumière : plots (studs) sur toutes les surfaces (sol, murs, clôtures, décor), damier deux verts vifs, briques brunes à plots, aucun matériau réaliste (Brick, Wood). Lumière : Brightness 3, saturation +0,25, contraste +0,1, ombres douces, Bloom très faible.

- **Construction :** SmoothPlastic majoritaire ; pelouse en grandes dalles alternant la couleur principale et une variante assombrie de 8 %. Lignes blanches épaisses, angles légèrement arrondis, filets stylisés peu denses. Metal uniquement sur les petits trophées ; Neon uniquement sur les repères importants. Aucun gazon réaliste.
- **Éclairage unique de midi :** `LightingStyle = Soft`, `ClockTime = 13.5`, `Brightness = 2.5`, `ExposureCompensation = 0`, `GlobalShadows = true`, `ShadowSoftness = 0.6`, `Ambient = #A0B4CE`, `OutdoorAmbient = #C4DCEF`, `EnvironmentDiffuseScale = 0.5`, `EnvironmentSpecularScale = 0.25`.
- **Atmosphere :** `Density = 0.18`, `Offset = 0.1`, `Color = #D9F0FF`, `Decay = #A5C8EB`, `Glare = 0`, `Haze = 0.5`. Aucun DepthOfField, flou de mouvement ou rayon solaire ; Bloom désactivé.
- **Stade-base :** parcelle de **64 × 56 studs**, trois rangées de quatre socles de **8 × 8**, espacés de 3 studs ; allée centrale de 8 studs entre les deux colonnes médianes. Socles-crampons bas, plaque face à l’entrée : nom, rareté, rendement. Gradins bas sur trois côtés ; quatrième côté ouvert vers le tir. Tableau du revenu total au fond. Une flèche blanche guide vers un emplacement libre, jamais douze flèches simultanées.
- **Piste :** axe droit de 48 studs de large, départ immédiatement devant la base ; buts-portiques sans collision aux changements de zone. Stades (décision chef 16/12, plus thématique) : **Terrain du quartier 0–100 m → Stade de ville 100–500 m → Stade national 500–2 000 m → Stade mondial 2 000–10 000 m → Stade des Légendes 10 000 m+**. Chaque stade = tribunes et couleur de pelouse différentes, même lumière. Chaque zone change sol, silhouette latérale et motif de portique ; pas la lisibilité de l’éclairage. Prochain portique visible depuis le précédent, avec distance et silhouette d’un footballeur à découvrir. Conversion studs/mètres unique et cohérente partout.

## 4. Footballeurs et ballons

**Footballeurs :** avatars bloc Roblox R6 d’environ 5 studs, tête légèrement agrandie, visages simples, chaussures volumineuses. Même gabarit pour toutes les raretés ; valeur exprimée par costume et socle, pas par gigantisme permanent.

**Stars parodiques (décision 16/12)** : les raretés Rare et plus sont des parodies reconnaissables de vraies stars (coiffure, couleur de peau, couleurs de maillot de sélection, numéro, célébration fétiche) avec un nom légèrement changé (ex. « Lionel Messy », « Cristiano Penaldo », « Kylian Mbappay »). Common/Uncommon = inventés drôles (Capitaine Crampon, Turbo Tibia). Jamais : vrai nom exact, photo, logo de club, sponsor, écusson officiel. Maillots à deux aplats, numéro large, écusson géométrique inventé. Une silhouette forte par personnage. Tous les noms dans une seule table de config.

Rareté visible sur la bordure du socle, le badge de plaque et un accessoire. Idle court : jongle ou bras croisés ; célébrations désynchronisées, sans déplacement hors case.

**Ballon initial :** noir/blanc classique, diamètre 2 studs, panneaux simplifiés. Variantes : orange à chevrons, doré à étoiles, cyan facetté ; toujours rond et reconnaissable. Le ballon reste le point le plus contrasté pendant le vol.

## 5. UI — mobile d’abord

- **Police :** `Enum.Font.FredokaOne`. Référence téléphone **844 × 390**, zones sûres Roblox respectées ; adaptation portrait sans chevauchement. Texte secondaire 18 px minimum, boutons 22–24, compteurs 30–36, distance en vol 42. Contour Encre 2 px ; chiffres héros 3 px.
- **Boutons :** action **160 × 56 px**, orange, texte Encre ; secondaires **112 × 48**, crème. Cibles tactiles ≥48 × 48, espacement 8 px, `UICorner` 12 px, bordure Encre 3 px, ombre décalée de 3 px. Pression : échelle 0,96 pendant 80 ms.
- **HUD :** haut gauche argent + `$ /s` ; haut centre distance, puis nom de zone et progression vers le prochain seuil ; record en dessous. À gauche, trois raccourcis compacts Collection/Base/Améliorer au-dessus du joystick. Bas droit : **« MAINTENIR → RELÂCHER »**, sans collision avec saut/caméra. Centre de l’écran libre.
- **PERFECT :** jauge verticale **28 × 144 px**, juste à gauche du bouton de frappe. Bande Menthe cash clairement délimitée, libellé « PERFECT », curseur blanc contour Encre. Pas de jauge factice ni d’effet qui cache son curseur.
- **Popups :** découverte en carte haute centrale, largeur ≤320 px : personnage, nom, rareté, `$ /s`, « NOUVEAU » ou « DOUBLON ». Animation 180 ms, fermeture immédiate possible ; aucun écran bloquant avant le premier tir. Gains ordinaires regroupés en un seul toast. Aucun achat surgissant à l’arrivée ou après un tir raté.

## 6. VFX

**Autorisés :** Trail blanc/orange sur le ballon, anneau d’impact de 0,25 s, poussière cartoon, cinq étoiles sur un PERFECT, confettis de découverte ≤0,8 s. Maximum 24 particules par événement, deux émetteurs actifs par récompense ; couper hors champ. Secret : halo rose bref, pas d’aura envahissante permanente.

Production Studio avec `Trail`, `Beam`, `ParticleEmitter` ; textures maison ou Kenney CC0. Autres ressources uniquement après vérification de licence, consignées dans `CREDITS.md`.

**Interdits :** explosions réalistes, fumée opaque, flash plein écran, stroboscope, secousse permanente, pluie continue de monnaie et effets masquant trajectoire ou UI.

## 7. Miniatures et icône

1. **La frappe :** bacon à gauche en fin de geste, ballon au premier plan à droite, trois buts décroissants vers l’horizon ; « **10 000 m!** » en haut. Pelouse verte, ciel bleu, crampon orange.
2. **L’équipe qui rapporte :** joueur de dos au premier plan, grille en diagonale ; Capitaine Crampon doré au centre, autres recrues plus petites ; un rendement **réellement atteignable** en haut, contour Encre.
3. **La prochaine découverte :** ballon franchissant le portique des Sommets ; footballeur Secret rose visible derrière, réaction surprise du bacon sur le côté. « **SECRET!** » en haut, aucune fausse probabilité.

**Icône :** 512 × 512, ballon noir/blanc dominant, crampon orange entrant en bas à gauche, but crème sur ciel bleu. Aucun texte ; reconnaissable à 150 px.

Miniatures 1920 × 1080, <3 Mo, rendues avec les vrais assets. Un héros, une action, un message ; texte en haut, bas non essentiel. Tester les trois concepts, conserver un témoin et attendre sept jours ; arbitrer au qPTR et au premier tir, pas au seul CTR.

## 8. Hors style

Photorealisme, anime sombre, galaxie violette générique, pixel art, interfaces militaires, petits textes fins, accumulation de panneaux commerciaux, logos de clubs ou équipementiers, vrais noms exacts ou photos de joueurs, copies d’assets concurrents et promesses visuelles absentes du jeu. **Tout brief visuel cite STYLE.md ; toute capture doit raconter « frappe → distance → footballeur → revenu » en trois secondes.**
## 9. Footballeurs et zones (16/12) — remplace §4 « Stars parodiques » et les stades
Voir DESIGN.md §9 : zones = pays, parodies à une lettre près, couleurs nationales génériques, aucun emblème.

## 10. Décomposition de la vidéo de référence (utilisateur, 16/12) — prime sur tout ce qui précède pour le flux et les animations
Images : `C:/Users/Gamberge/RobloxGames/docs/jeux/kick-a-ball/refs/frames/f_NNN.jpg` (1 par seconde). Adaptation : fusil → frappe du pied, balle → ballon, animaux → footballeurs, armes → ballons.

**Disposition** (f_005-013, 046-050) : parcelles en UNE rangée le long de la falaise, clôtures en bois à plots, une ouverture devant avec DEUX panneaux-boutons à l'entrée (amélioration avec prix vert, « places 10 > 12 »). Créatures posées serrées dedans, grosses par rapport à l'avatar, pastille portrait + « $/s » vert au-dessus. Le tunnel est un canyon perpendiculaire sous la falaise, ligne orange au bord = ligne de tir. Kiosque boutique à auvent vert/blanc, coffre « GRATUIT », portail d'événement.

**Entraînement** (f_002-004, 052-055) : un mannequin dans un rond blanc pointillé, « +500 / tir ». On entre : caméra d'épaule, « Portée : 292K » en haut, gros bouton rouge « QUITTER » en bas, on tire en boucle, « +500 » qui montent.

**Aller tirer** (f_014-016) : on marche sur la ligne orange, la caméra tourne autour du personnage (bandes noires), il prend la pose.

**Viser** (f_016-027) : vue première personne dans un viseur ROND (noir autour), réticule fin ; « Tirez sur un animal ! » en haut, sous lui le bandeau du nom de zone avec icône (f_018) ; jauge verticale rouge à gauche entre deux touches W / S qui règle la portée (la touche active devient jaune) ; repère « Portée maximale » dans le tunnel ; les unités MARCHENT ; étiquette de rareté colorée au-dessus de celle qu'on vise ; annonce en haut quand un autre joueur attrape une rareté.

**Tir** (f_028-034) : flash blanc, caméra qui suit le projectile de côté au ralenti, grand tourbillon blanc ; pendant le vol, des dés dorés roulent et multiplient « Chance x1 → x48 » (gratuit) ; impact : nuage de cubes blancs.

**Capture** (f_035-041) : la cible devient une boule qui tremble, rayons derrière, les cotes montent « [1 dans 3] → 10 → 12 → 30 » en changeant de couleur, mention « GRAND ! » ; flash blanc puis la créature apparaît.

**Révélation** (f_042-043) : bandes noires, rayons, NOM énorme, rareté, « +$207K/s », taille, confettis, « CLIQUER POUR CONTINUER » en bas.

**Boutique** (f_059-063) : près du kiosque, fenêtre à bandeau vert, croix rouge, fond flouté, rangée de cartes défilantes colorées par rareté (image, nom, niveau en pépites, bouton ÉQUIPER / ÉQUIPÉ bleu / prix rouge ou vert).

**HUD permanent** : gauche = Boutique, Index ; droite = passe rouge, patte orange ; bas gauche = portée et argent ; bas droite = minuteurs d'événements ; bas centre = 2 cases d'inventaire.

**Couleurs** : très vives dans la vidéo ; l'utilisateur a demandé PLUS DOUX chez nous, garder la palette adoucie. Pas d'achat Robux de chance ou de portée chez nous sans décision.

## Référence couleurs du sol (utilisateur, 16/12 — remplace les verts et bruns précédents)
- Herbe : damier de DEUX verts vifs : clair #35D000, foncé #1FA000. Tuiles carrées contiguës.
- Chaque tuile = grille de 4×4 plots CARRÉS (coins à peine arrondis), liseré clair haut-gauche, ombre bas-droite. Aplats nets, ni bruit ni dégradé.
- Bords d'herbe : blocs épais du même vert, côtés plus sombres.
- Terre dessous : #B36F4C / #6E4233 en damier discret, mêmes plots carrés.
- Lumière plate qui garde ces couleurs (pas de voile blanc, pas de fluo). Les panneaux et cadres de l'interface reprennent ces verts et bruns.
