[délégué : qwen/qwen3.8-27b]
Voici les textes UI pour le nouveau mode de vol horizontal, optimisés pour la lisibilité (max 4 mots) et la clarté immédiate.

### Tableau des textes UI (FR / EN)

| Contexte | Français (FR) | Anglais (EN) |
| :--- | :--- | :--- |
| **Décollage** | Prêt au décollage ? | Ready for launch? |
| **Instruction PC** | Flèches Haut / Bas | Up / Down Arrows |
| **Instruction Mobile** | Glisse Haut / Bas | Swipe Up / Down |
| **Passage planète** | Planète en approche ! | Planet approaching! |
| **Combo** | Combo x2 ! | Combo x2! |
| **Bonus** | Bonus de précision ! | Precision bonus! |
| **Atterrissage** | Atterri sur [Nom] ! | Landed on [Name]! |
| **Récapitulatif** | Butin du vol | Flight Loot |
| **Bouton Continuer** | Continuer | Continue |
| **Bouton Rejouer** | Relancer | Relaunch |

### Notes d'implémentation (Luau)
*   **Variable `[Nom]`** : Remplacez par le nom de la planète ciblée (ex: "Lune", "Mars").
*   **Contrôle** : Le texte "Glisse Haut / Bas" est adapté pour les écrans tactiles sans stick virtuel complexe, respectant la contrainte "ultra court".
*   **Simplicité** : Les phrases sont impératives ou descriptives courtes pour une compréhension instantanée (< 2 secondes).
