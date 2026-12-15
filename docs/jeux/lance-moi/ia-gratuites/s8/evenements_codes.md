[délégué : qwen/qwen3.8-27b]
Voici la mise à jour du design et les éléments demandés, basés sur le document `docs/jeux/lance-moi/GDD.md` fourni.

### 1. Mise à jour du Gameplay (Vol Horizontal)

Le concept change radicalement : on ne monte plus verticalement, on vole **horizontalement** au-dessus des planètes.

**Mécanique de vol (8-15 s) :**
*   **Contrôle :** Un seul axe (Haut/Bas). Le joueur maintient un bouton (ou le stick vers le haut) pour monter, relâche pour descendre.
*   **Durée :** Le vol dure entre 8 et 15 secondes.
*   **Défilement :** Les planètes (couches) défilent horizontalement en dessous du joueur.
*   **Atterrissage :** La "puissance" du lancer initial détermine **où** le joueur atterrit sur la planète (position horizontale).
    *   *Note :* Dans l'ancien GDD, la puissance déterminait la *hauteur* (couche). Ici, la puissance détermine la *distance parcourue* avant l'atterrissage. Plus la puissance est forte, plus on va loin sur la planète (vers les zones plus rares/lointaines de la couche).

**Adaptation des Formules (à mettre dans `src/shared/Config`) :**
*   **Vitesse de défilement :** Constante ou légèrement variable selon la couche.
*   **Position d'atterrissage :** `DistanceMax × (0,6 + 0,4 × qualité)`.
*   **Orbes :** Toujours collectés pendant le vol horizontal.
*   **Capsules :** Toujours tirées selon la couche (planète) traversée.

**Pourquoi c'est simple (Règle n°1) :**
1.  Appuie pour monter, relâche pour descendre.
2.  Attrape les orbes.
3.  Atterris sur la planète.
4.  Plus tu vas loin, plus c'est rare.

---

### 2. 10 Événements Live (Effets simples en jeu)

Ces événements sont conçus pour être faciles à implémenter (changement de couleur, spawn d'objets, multiplicateur simple) et à comprendre.

1.  **Week-end "Double Orbe"** : Les orbes de pièces donnent ×2 l'argent. *Effet visuel : Les orbes brillent en or.*
2.  **Heure Dorée (18h-20h)** : La zone dorée de la jauge de lancer est 20% plus large. *Effet visuel : Le ciel devient légèrement doré.*
3.  **Pluie de Météores** : Des météores traversent l'écran. Si tu les évites, tu gagnes un bonus de "Style". Si tu les touches, tu perds 10% de vitesse pendant 2s. *Effet visuel : Traînées de feu.*
4.  **Vent Favorable** : La vitesse de défilement des planètes augmente de 20%, mais les orbes sont plus denses. *Effet visuel : Lignes de vitesse blanches.*
5.  **Planète Fantôme** : Une couche aléatoire devient "transparente" (plus facile de voir les orbes cachés). *Effet visuel : Effet de verre sur la planète.*
6.  **Gravité Nulle** : Le contrôle Haut/Bas est 50% plus lent (plus de flottabilité). *Effet visuel : Particules de poussière autour du joueur.*
7.  **Capsule Bonus** : La probabilité de tomber une capsule est doublée pendant 10 minutes. *Effet visuel : Les capsules clignotent.*
8.  **Éclipse** : Le ciel devient noir, les étoiles brillent plus fort. Les orbes de rareté "Épique" et plus sont visibles à travers les nuages. *Effet visuel : Ciel noir, étoiles brillantes.*
9.  **Tempête de Sable** : (Sur la Planète Rouge) La visibilité est réduite, mais les orbes donnent ×3 l'argent. *Effet visuel : Particules de sable orange.*
10. **Comète Passante** : Une comète traverse l'écran. Si tu la touches, tu gagnes une capsule garantie de la couche actuelle. *Effet visuel : Grande traînée bleue.*

---

### 3. 15 Codes Promo de Lancement

**Règles :**
*   Jamais de Robux.
*   Jamais de chance payante (pas de "x2 chance" permanent, seulement des boosts temporaires ou des objets cosmétiques).
*   Récompenses simples et immédiates.

| Code | Récompense | Type |
| :--- | :--- | :--- |
| `LANCEMOI` | 500 pièces | Argent |
| `DECOLLAGE` | 1 amélioration de Puissance (niveaux 1-5) | Amélioration |
| `NUAGES` | 100 pièces + 1 capsule de la couche 2 | Argent + Objet |
| `AURE` | 200 pièces + 1 capsule de la couche 3 | Argent + Objet |
| `ORBIT` | 300 pièces + 1 capsule de la couche 4 | Argent + Objet |
| `LUNE` | 500 pièces + 1 capsule de la couche 5 | Argent + Objet |
| `ROUGE` | 750 pièces + 1 capsule de la couche 6 | Argent + Objet |
| `ANNEAUX` | 1000 pièces + 1 capsule de la couche 7 | Argent + Objet |
| `NEBULEUSE` | 1500 pièces + 1 capsule de la couche 8 | Argent + Objet |
| `COSMIQUE` | 1 objet cosmétique : Traînée "Étoile" | Cosmétique |
| `VITESSE` | Boost de vitesse de défilement ×1.5 pendant 10 min | Boost temporaire |
| `AIMANT` | Rayon d'attrape ×2 pendant 5 min | Boost temporaire |
| `PARFAIT` | 100 pièces + 1 amélioration d'Aimant (niveaux 1-3) | Argent + Amélioration |
| `BASE` | 1 socle supplémentaire (max 16) | Amélioration |
| `BIENVENUE` | 250 pièces + 1 capsule aléatoire (couche 1-3) | Argent + Objet |

**Note sur les codes :**
*   Les codes `NUAGES` à `NEBULEUSE` sont progressifs : plus tu montes, plus le code est fort.
*   Les boosts temporaires (`VITESSE`, `AIMANT`) sont idéaux pour les événements live.
*   Aucun code ne donne de "chance" permanente, respectant la règle "jamais de chance payante" et la transparence des probabilités.

### 4. Implémentation Technique (Luau)

**Fichier : `src/shared/Config.lua`**
```lua
local Config = {}

-- Vol Horizontal
Config.Vol = {
    DureeMin = 8, -- secondes
    DureeMax = 15, -- secondes
    VitesseDeFilement = 50, -- studs par seconde (à ajuster)
    ControleHautBas = true, -- Un seul axe
}

-- Atterrissage
Config.Atterrissage = {
    DistanceMax = 1000, -- studs max sur la planète
    Formule = function(qualite)
        return Config.Atterrissage.DistanceMax * (0.6 + 0.4 * qualite)
    end
}

-- Couches (Planètes)
Config.Couches = {
    { Nom = "Prairie", Debut = 0, Fin = 1000, Raretés = {"Commun", "Rare"} },
    { Nom = "Nuages", Debut = 1000, Fin = 2000, Raretés = {"Commun", "Rare"} },
    { Nom = "Aurore", Debut = 2000, Fin = 3000, Raretés = {"Peu commun", "Épique"} },
    { Nom = "Orbite", Debut = 3000, Fin = 4000, Raretés = {"Peu commun", "Épique"} },
    { Nom = "Lune", Debut = 4000, Fin = 5000, Raretés = {"Rare", "Légendaire"} },
    { Nom = "Planète rouge", Debut = 5000, Fin = 6000, Raretés = {"Rare", "Légendaire"} },
    { Nom = "Anneaux", Debut = 6000, Fin = 7000, Raretés = {"Épique", "Mythique"} },
    { Nom = "Nébuleuse", Debut = 7000, Fin = 8000, Raretés = {"Légendaire", "Cosmique"} },
}

return Config
```

**Fichier : `src/server/VolService.lua`**
```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local VolService = {}

function VolService.DemarrerVol(joueur, puissance, qualite)
    local distanceAtterrissage = Config.Atterrissage.Formule(qualite)
    local dureeVol = math.random(Config.Vol.DureeMin, Config.Vol.DureeMax)
    
    -- Calculer la vitesse de défilement pour atteindre la distance en la durée
    local vitesseDeFilement = distanceAtterrissage / dureeVol
    
    -- Envoyer les données au client
    local volData = {
        Duree = dureeVol,
        VitesseDeFilement = vitesseDeFilement,
        DistanceAtterrissage = distanceAtterrissage
    }
    
    -- Le client gère le contrôle Haut/Bas et la collecte des orbes
    -- Le serveur valide les orbes collectés et le tirage des capsules
end

return VolService
```

**Fichier : `src/client/ControleVol.lua`**
```lua
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage:WaitForChild("Config"))

local ControleVol = {}

function ControleVol.Initialiser(joueur, volData)
    local estEnVol = false
    local positionY = 0 -- Position verticale relative au sol
    
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
            if estEnVol then
                -- Monter
                positionY = math.min(positionY + 10, 100) -- Limite haute
            end
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.W or input.KeyCode == Enum.KeyCode.Up then
            if estEnVol then
                -- Descendre (gravité)
                positionY = math.max(positionY - 10, 0) -- Limite basse
            end
        end
    end)
    
    -- Boucle de mise à jour de la position Y
    task.spawn(function()
        while estEnVol do
            -- Mettre à jour la position Y du joueur
            -- Vérifier les collisions avec les orbes
            task.wait(0.1)
        end
    end)
end

return ControleVol
```

### 5. Prochaines Étapes

1.  **Prototype du vol horizontal** : Créer un script simple qui fait défiler un fond et permet au joueur de monter/descendre.
2.  **Système d'orbes** : Générer des orbes aléatoires sur la trajectoire et les collecter.
3.  **Système d'atterrissage** : Calculer la position d'atterrissage et déclencher le tirage des capsules.
4.  **Événements live** : Implémenter les 10 événements avec des scripts simples de changement de couleur et de multiplicateur.
5.  **Codes promo** : Créer un système de codes avec une table de récompenses.

Ce design est simple, compréhensible en quelques secondes, et respecte les règles de Roblox (pas de chance payante, pas de Robux).
