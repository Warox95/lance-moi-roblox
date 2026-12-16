# STYLE.md — Kick a Ball As Far As You Can




## 04. Retour du Test 1 (utilisateur, 16/12) — prime sur le reste
- **Espace** : parcelles plus grandes et bien espacées, tunnel beaucoup plus large et long, grands vides dégagés. **Montagnes voxel à plots tout autour** de la carte (falaises en gradins, sommets enneigés, horizon lointain).
- **Cinématique de frappe** : pose de frappe animée, caméra en travelling qui suit le ballon, léger ralenti à l'impact, shake/zoom ≤ 0,3 s, traînée, anneau d'impact, retour caméra, puis révélation (§01). Skippable d'un tap.
- **Cartes footballeurs « carte joueur »** : note globale /100 en très gros, poste (GB, DEF, MIL, ATT), 6 mini-stats (VIT, TIR, PAS, DRI, DEF, PHY), drapeau et écusson INVENTÉS, fond bronze/argent/or/spécial selon la rareté, nom parodique. Esprit des cartes de jeu de foot, SANS nom, logo, police ni mise en page EA/FIFA. Affichée sur la plaque du socle, à la révélation, dans la Collection.
- **UI entièrement refaite** d'après §00 + §0, un seul thème (Theme.luau) décliné partout, animations.

## 00. Modèle de disposition (capture de l'utilisateur, 16/12) — prime sur §3
Image : /mnt/project-files/kick-a-ball/reference/layout_reference_user.png (dans la bibliothèque du projet, type « Snipe For Animals »). Même schéma dans les 4 TikToks.
- Sol vert vif en **damier** (grandes dalles, légère texture briques/Lego). Chaque joueur a sa **parcelle clôturée** (barrières en bois), côte à côte avec les autres.
- Un **long couloir/tunnel de frappe** devant les parcelles.
- Décor **voxel/blocky saturé et dense** autour : arbres, sapins de Noël décorés, bonhommes de neige, cadeaux, collines en gradins ; ciel bleu. Thème Noël à proposer.
- UI : objectif du moment en gros texte blanc gras à contour noir en haut au centre (« Tape ton premier ballon ! ») ; à gauche, boutons carrés à grande icône + libellé (Boutique, Collection) ; à droite, boutons colorés (Pass rouge, Équipe orange) ; petits compteurs en bas à gauche ; minuteur d'événement en bas à droite ; étiquettes flottantes « $/s » au-dessus des footballeurs ; flèche jaune de guidage.
- Idée utilisateur : une **équipe en 4-3-3 + gardien (11 places)** où se placent les footballeurs collectés, jusqu'à une « finale ».
L'ancienne disposition (stade-base 64×56 + piste flottante) est abandonnée.


## 01. Modèle de révélation (capture 2 de l'utilisateur, 16/12)
Image : /mnt/project-files/kick-a-ball/reference/reveal_reference_user.png. Écran « nouveau footballeur » : le footballeur, modèle voxel/LEGO détaillé (texture à plots, couleurs vives), debout AU CENTRE sur un sol damier vert à plots ; RAYONS DE LUMIÈRE blancs animés derrière lui ; au-dessus, le NOM en énorme texte blanc gras à contour noir épais ; dessous, la RARETÉ en texte contouré à sa couleur ; à ses pieds « +$X/s » en vert contouré. Décor : murs de terre/briques à plots, arches de grotte cadrées de bleu, arbres voxel, sapins.
Les footballeurs sur la base suivent le même style voxel à plots.


## 02. Modèle du tunnel (capture 3 de l'utilisateur, 16/12)
Image : /mnt/project-files/kick-a-ball/reference/tunnel_reference_user.png. Long canyon droit : sol damier vert à plots, murs de briques brunes à plots des deux côtés, surmontés de blocs d'herbe ; arbres voxel verts et roses/magenta ; arches de grotte cadrées de bleu le long des murs. Les zones deviennent de plus en plus colorées en s'éloignant (5 stades = couleurs de plus en plus vives : vert → jaune → rose → arc-en-ciel). Étiquettes flottantes de rareté. HUD de frappe : jauge de puissance VERTICALE à gauche (garder la zone PERFECT), marqueur « Record » en texte rouge contouré posé dans le tunnel.


## 03. Modèle chance (capture 4 de l'utilisateur, 16/12) — fast-follow, pas MVP
Image : /mnt/project-files/kick-a-ball/reference/luck_reference_user.png. Gros dé doré en pixel art (contour noir épais), qui roule dans un VFX de traînée tourbillon blanc/gris au moment du tirage ; libellé « Chance xN » en vert contouré, encadré de deux trèfles pixel art.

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