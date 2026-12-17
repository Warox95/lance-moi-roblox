[délégué : gemini-3.5-flash-lite]
Voici le tableau récapitulatif des textes affichés au joueur (provenant des tables de configuration locales et des dictionnaires de langue dans les scripts), ainsi que la liste des **textes en dur** identifiés dans les fichiers fournis.

### Tableau des textes (Clé / FR / EN)

| Clé / Origine | Français (FR) | Anglais (EN) | Fichier / Contexte |
| :--- | :--- | :--- | :--- |
| `meters` | m (ou mètres) | m (meters) | `Hud.luau` (Unité de distance) |
| `record` | Record | Record | `Hud.luau` (Étiquette record) |
| `perSecond` | /s | /s | `Hud.luau` (Revenu par seconde) |
| `soon` | Bientôt | Soon | `Hud.luau` (Panneau "Bientôt") |
| `shop` | Boutique | Shop | `Hud.luau` (Bouton Boutique) |
| `pass` | Pass | Pass | `Hud.luau` (Bouton Pass) |
| `team` | Équipe | Team | `Hud.luau` (Bouton Équipe) |
| `words.equipped` | Équipé | Equipped | `BallMenu.luau` (État ballon) |
| `words.equip` | Équiper | Equip | `BallMenu.luau` (Action ballon) |
| `words.error` | Erreur | Error | `BallMenu.luau` (Message d'erreur) |
| `words.bought` | Acheté | Purchased | `BallMenu.luau` (Achat réussi) |
| `words.equippedToast`| Équipé | Equipped | `BallMenu.luau` (Toast équipement)|
| `words.notEnough` | Pas assez d'argent | Not enough money | `BallMenu.luau` (Fonds insuffisants)|
| `words.bonus` | +%d%% bonus | +%d%% bonus | `BallMenu.luau` (Bonus de ballon) |
| `RARITY_NAME.Common` | Commun | Common | `BallMenu.luau` (Rareté) |
| `RARITY_NAME.Uncommon`| Peu commun | Uncommon | `BallMenu.luau` (Rareté) |
| `RARITY_NAME.Rare` | Rare | Rare | `BallMenu.luau` (Rareté) |
| `RARITY_NAME.Epic` | Épique | Epic | `BallMenu.luau` (Rareté) |
| `RARITY_NAME.Legendary`| Légendaire | Legendary | `BallMenu.luau` (Rareté) |
| `card_locked` | Verrouillé | Locked | `Collection.luau` (Carte non trouvée) |
| `lineup_starter` | Titulaire | Starter | `Collection.luau` (Statut joueur) |
| `card_place` | Placer | Place | `Collection.luau` (Action placement) |
| `collection` | Collection | Collection | `Collection.luau` (Bouton/Fenêtre) |
| `role_FWD` | Att | FWD | `Collection.luau` (Rôle Attaquant) |
| `role_MID` | Mil | MID | `Collection.luau` (Rôle Milieu) |
| `role_DEF` | Déf | DEF | `Collection.luau` (Rôle Défenseur) |
| `role_GK` | GB | GK | `Collection.luau` (Rôle Gardien) |
| `lineup_free` | Libre | Free | `Collection.luau` (Socle libre) |
| `lineup_remove` | Retirer | Remove | `Collection.luau` (Retirer du socle) |
| `lineup_pickSlot` | Choisir un socle | Pick slot | `Collection.luau` (Titre modal) |
| `lineup_pickPlayer`| Choisir un joueur | Pick player | `Collection.luau` (Titre modal) |
| `lineup_prompt` | Modifier | Edit | `Collection.luau` (ProximityPrompt) |
| `lineup_object` | Composition | Lineup | `Collection.luau` (ProximityPrompt objet)|
| `lineup_removed` | Retiré | Removed | `Collection.luau` (Notification) |
| `lineup_tooFast` | Trop rapide | Too fast | `Collection.luau` (Anti-spam action) |
| `lineup_income` | +%d/s | +%d/s | `Collection.luau` (Revenu line-up) |
| `lineup_none` | Aucun joueur disponible | No players available | `Collection.luau` (Liste vide) |

---

### Textes en dur (Hardcoded texts) trouvés dans le code

Ces textes sont écrits directement dans les scripts Luau au lieu de passer par un fichier ou un service de localisation externe :

1. **`Hud.luau`** :
   * `"0"` : Valeur par défaut initiale du compteur d'argent (`Hud.luau:324`).
   * `"1"` : Valeur par défaut initiale du compteur de puissance (`Hud.luau:325`).
   * `"!"` : Badge de notification sur le bouton Pass (`Hud.luau:242`).
   * `"i"` ou formats de formatage de chaînes dynamiques (ex: `+{compact(value)} ${lang.perSecond}`) (`Hud.luau:126`).

2. **`BallMenu.luau`** :
   * `"$"` préfixé au prix compacté des ballons (ex: `$` + `compact(ball.price)`) (`BallMenu.luau:94`).

3. **`Collection.luau`** :
   * `"???"` : Texte affiché sur les cartes de footballeurs non débloquées (`Collection.luau:215`).
   * `"9+"` : Texte du badge de notification de nouvelles découvertes si le total dépasse 9 (`Collection.luau:344`).
   * `"{done}/{total}"` : Format de la barre de progression globale de la collection (`Collection.luau:379`).
   * `"{seen}/{#own}"` : Format du compteur par stade (`Collection.luau:418`).
