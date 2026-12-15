[délégué : gemini-flash-lite-latest]
En tant que directeur artistique Roblox, voici ta checklist pratique pour concevoir un jeu visuellement remarquable en respectant les spécifications officielles :

### 1. Éclairage (Technologie Future & Propriétés)
*   **LightingStyle** : Définir sur `Realistic` (offre le rendu et les ombres les plus avancés).
*   **Brightness** : Valeur conseillée de départ entre `0.5` et `3.75`.
*   **GlobalShadows** : Activer (`Enabled`) pour rendre les ombres.
*   **ShadowSoftness** : Rérégler entre `0` (bords nets) et `1` (bords doux) en mode `Realistic`.
*   **EnvironmentDiffuseScale & EnvironmentSpecularScale** : Ajuster vers `1` pour des reflets métalliques réalistes et une lumière ambiante fidèle.
*   **Atmosphere** (dans *Lighting*) :
    *   **Density** : Valeurs entre `0` et `0.35`.
    *   **StartDistance** : Placer par exemple à `250` pour garder les premiers plans nets et créer du brouillard au loin.
    *   **Offset** : Entre `0` et `1` pour doser la silhouette de l'horizon.
    *   **Haze** : Entre `1` et `2.8` (combiné avec la couleur).
    *   **Color** : Ex. `[255, 255, 255]` ou teintes thématiques.
    *   **Glare & Decay** : Activer via des valeurs > 0 avec un Haze actif pour la lueur du soleil.
*   **Post-Traitement** (dans *Lighting* ou *Camera*) :
    *   **BloomEffect** : Exagérer les sources lumineuses intérieures/extérieures.
    *   **DepthOfFieldEffect** : Flouter les objets distants ou hors de portée visuelle.
    *   **ColorCorrectionEffect** : Ajuster `Brightness`, `Contrast`, `Saturation` et `TintColor`.
    *   **ColorGradingEffect** : Utiliser `Enum.TonemapperPreset.Default` (vif, post-2019) ou `Enum.TonemapperPreset.Retro` (pré-2019).
    *   **SunRaysEffect** : Ajouter des rayons de soleil dynamiques selon l'heure (`ClockTime`).

### 2. Matériaux & Décors
*   Utiliser le **Terrain Editor** et la **Material Generator** de l'Assistant Studio pour créer et restyler rapidement les environnements.
*   Intégrer des textures PBR (`SurfaceAppearance`) et exploiter des masques alpha (*alpha masks*) pour optimiser les performances et personnaliser les couleurs.

### 3. Assets du Creator Store & Sécurité
*   **Sélection** : Utiliser les filtres avancés (créateurs vérifiés, notes, types d'actifs).
*   **Sécurité des scripts** : Si un asset contient des scripts non désirés, faire un clic droit dans l'Explorer et sélectionner **Disable Scripts**.
*   **Interdictions formelles (Sécurité)** : Refuser tout asset contenant du code obscurci, des masquages de fonctionnalités moteur (`getfenv()`, `setfenv()`, LuaVMs), ou des chargements distants suspects (`require(assetId)`, `loadstring()`, `InsertService:LoadAsset()`).

### 4. Interface Utilisateur (UI) & Lisibilité Mobile
*   **Animation (Tweening)** : Animer les `GuiObject` via **TweenService** (propriétés de `Position`, `Size`, `Rotation`, `Transparency`, `Color`).
*   **Contraintes** : Associer systématiquement un `UIAspectRatioConstraint` lors du redimensionnement de taille et utiliser les ancrages (`AnchorPoint`) et coordonnées en `Scale` (`UDim2`) pour le responsive mobile.
*   **CanvasGroup** : Utiliser `GroupTransparency` et `GroupColor3` pour animer des groupes entiers proprement.
*   **Effet Machine à écrire** : Pour les dialogues/banners narratifs, utiliser un module externe pilotant `MaxVisibleGraphemes` sur un `TextLabel`.

### 5. Outils IA de l'Assistant Studio
*   Utiliser la **Planning Mode** (`/plan`) pour prévisualiser et valider les workflows complexes avant exécution via le bouton *Build*.
*   Générer des meshes texturés via `/generate_mesh` ou des modèles procéduraux via `/generate_procedural_model` (limite de 50 modèles par fenêtre glissante de 24h).
*   Utiliser la **Segmentation** (`/segment_mesh`) pour diviser un modèle généré ou importé en parties nommées (ex: `body`, `left front wheel`, etc.) afin d'appliquer des matériaux ou scripts distincts par sous-élément.
