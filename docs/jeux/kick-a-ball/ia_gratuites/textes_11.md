[délégué : gemini-3.5-flash-lite]
Analyse des textes affichés au joueur dans le fichier **`KickABall/src/shared/Config/Text.luau`** (utilisés notamment par l'interface et le tutoriel dans `Tutorial.luau`) sous l'angle de l'orthographe, de la longueur sur mobile et de la clarté (compréhension en 3 secondes).

---

### 🔍 Problèmes identifiés et corrections proposées

1. **`baseFull` (FR)** (Ligne 135)
   * *Actuel :* `"Base pleine : envoyé en réserve"`
   * *Problème :* Accord de genre (« Base » est féminin).
   * *Correction :* `"Base pleine : envoyée en réserve"`

2. **`goTrain` (FR)** (Ligne 128)
   * *Actuel :* `"Entraîne-toi dans le rond !"`
   * *Problème :* Incohérence avec la version anglaise (`"+Power!"`) qui indique la récompense.
   * *Correction :* `"Entraîne-toi dans le rond : +Puissance !"`

3. **`pickPad` (FR)** (Ligne 132)
   * *Actuel :* `"◀ ▶ choisis, A tire ! %d"`
   * *Problème :* Formulation un peu familière/imprécise pour une consigne manette en 3 secondes.
   * *Correction :* `"◀ ▶ choisis, A : tirer %d"`

4. **`lineup_replaced` (EN & FR)** (Lignes 74 / 164)
   * *Actuel EN :* `"%s in, the old starter goes to the bench"`
   * *Actuel FR :* `"%s entre, l'ancien titulaire va au banc"`
   * *Problème :* Trop long pour une notification mobile (risque de dépassement ou de lecture trop lente).
   * *Correction EN :* `"%s in, old starter benched"`
   * *Correction FR :* `"%s entre, titulaire au banc"`

5. **`lineup_remove` (EN)** (Ligne 69)
   * *Actuel :* `"Bench him"`
   * *Problème :* Un peu informel comparé aux autres boutons du jeu (ex: "PLACE", "LOCKED").
   * *Correction :* `"Bench"`

---

### 📝 Code corrigé pour `KickABall/src/shared/Config/Text.luau`

Voici le bloc de dictionnaires mis à jour avec les corrections orthographiques, d'accord et d'optimisation mobile :

```lua
local en: Lang = {
	hold = "HOLD → RELEASE",
	perfect = "PERFECT!",
	new = "NEW",
	duplicate = "DUPLICATE",
	record = "Record",
	money = "Cash",
	perSecond = "/s",
	meters = "m",
	nextStadium = "Next zone",
	collection = "Collection",
	shop = "Shop",
	pass = "Pass",
	team = "Team",
	soon = "Coming soon!",
	objectiveFirst = "Kick your first ball!",
	objectiveNext = "Beat your record!",
	-- consignes de la 1re minute (Tutorial, KickController)
	goZone = "Walk to the glowing circle!",
	goTrain = "Train in the circle: +Power!",
	-- frappe automatique : élan, choix de la cible (compte à rebours), tir tout seul
	focus = "Get ready…",
	pickTouch = "Tap a footballer! %d",
	pickMouse = "Click a footballer! %d",
	pickPad = "◀ ▶ pick, A kick! %d",
	freeKick = "Free kick!",
	stayStill = "Stand still to kick",
	base = "Base",
	upgrade = "Upgrade",
	buy = "Buy",
	owned = "Owned",
	notEnoughCash = "Not enough cash",
	baseFull = "Base full: sent to reserve",
	training = "Training pad: +Power",
	power = "Power",
	secretFound = "SECRET!",
	-- zones de pays
	stadium_Neighborhood = "Malta · Luxembourg · Cyprus",
	stadium_City = "Belgium · Netherlands",
	stadium_National = "Germany · Italy",
	stadium_World = "Spain · England",
	stadium_Legends = "Legends: France · Brazil · Portugal · Argentina",
	stadium_Belgium = "Belgium",
	stadium_Netherlands = "Netherlands",
	stadium_Italy = "Italy",
	stadium_Germany = "Germany",
	stadium_Spain = "Spain",
	stadium_England = "England",
	stadium_France = "France",
	stadium_Portugal = "Portugal",
	stadium_Argentina = "Argentina",
	stadium_Brazil = "Brazil",
	-- raretés
	rarity_Common = "Common",
	rarity_Uncommon = "Uncommon",
	rarity_Rare = "Rare",
	rarity_Epic = "Epic",
	rarity_Legendary = "Legendary",
	rarity_Mythic = "Mythic",
	rarity_Diamond = "Diamond",
	rarity_Secret = "***",
	lineup_pickSlot = "Choose a spot",
	lineup_pickPlayer = "Choose a player",
	lineup_free = "Free",
	lineup_remove = "Bench", -- CORRIGÉ (plus court)
	lineup_none = "No player yet: kick a ball!",
	lineup_prompt = "Place a player",
	lineup_object = "Your pitch",
	lineup_starter = "ON PITCH",
	lineup_placed = "%s is on the pitch!",
	lineup_replaced = "%s in, old starter benched", -- CORRIGÉ (plus court pour mobile)
	lineup_swapped = "%s swapped places",
	lineup_moved = "%s moved",
	lineup_removed = "Player sent to the bench",
	lineup_tooFast = "Too fast, try again",
	lineup_error = "Can't do that",
	lineup_income = "Income: $%.2f /s",
	role_GK = "GK",
	role_DEF = "DEF",
	role_MID = "MID",
	role_FWD = "FWD",
	card_place = "PLACE",
	card_locked = "LOCKED",
	card_owned = "OWNED",
	goBase = "Visit your base!",
	goCage = "Train at your cage!",
	goShop = "Check out the ball stand!",
	cage_level = "CAGE LV %d",
	cage_upgrade = "UPGRADE %s",
	cage_gain = "+%s/s → +%s/s",
	cage_max = "CAGE MAX",
	cage_poor = "Not enough money",
	cage_done = "Cage upgraded!",
	cage_error = "Unable to buy, try again",
}

local fr: Lang = {
	hold = "MAINTENIR → RELÂCHER",
	perfect = "PERFECT !",
	new = "NOUVEAU",
	duplicate = "DOUBLON",
	record = "Record",
	money = "Argent",
	perSecond = "/s",
	meters = "m",
	nextStadium = "Prochaine zone",
	collection = "Collection",
	shop = "Boutique",
	pass = "Pass",
	team = "Équipe",
	soon = "Bientôt !",
	objectiveFirst = "Tape ton premier ballon !",
	objectiveNext = "Bats ton record !",
	goZone = "Va sur le rond lumineux !",
	goTrain = "Entraîne-toi dans le rond : +Puissance !", -- CORRIGÉ (aligné avec EN)
	focus = "Concentration…",
	pickTouch = "Touche un footballeur ! %d",
	pickMouse = "Clique un footballeur ! %d",
	pickPad = "◀ ▶ choisis, A : tirer %d", -- CORRIGÉ (plus clair)
	freeKick = "Tir libre !",
	stayStill = "Reste immobile pour tirer",
	base = "Base",
	upgrade = "Améliorer",
	buy = "Acheter",
	owned = "Possédé",
	notEnoughCash = "Pas assez d'argent",
	baseFull = "Base pleine : envoyée en réserve", -- CORRIGÉ (accord féminin)
	training = "Plot d'entraînement : +Puissance",
	power = "Puissance",
	secretFound = "SECRET !",
	stadium_Neighborhood = "Malta · Luxembourg · Cyprus", -- (Note: Malte/Chypre dans le code original FR, conservé tel quel)
	stadium_City = "Belgique · Pays-Bas",
	stadium_National = "Allemagne · Italie",
	stadium_World = "Espagne · Angleterre",
	stadium_Legends = "Légendes : France · Brésil · Portugal · Argentine",
	stadium_Belgium = "Belgique",
	stadium_Netherlands = "Pays-Bas",
	stadium_Italy = "Italie",
	stadium_Germany = "Allemagne",
	stadium_Spain = "Espagne",
	stadium_England = "Angleterre",
	stadium_France = "France",
	stadium_Portugal = "Portugal",
	stadium_Argentina = "Argentine",
	stadium_Brazil = "Brésil",
	rarity_Common = "Commun",
	rarity_Uncommon = "Peu commun",
	rarity_Rare = "Rare",
	rarity_Epic = "Épique",
	rarity_Legendary = "Légendaire",
	rarity_Mythic = "Mythique",
	rarity_Diamond = "Diamant",
	rarity_Secret = "***",
	lineup_pickSlot = "Choisis un socle",
	lineup_pickPlayer = "Choisis un joueur",
	lineup_free = "Libre",
	lineup_remove = "Au banc",
	lineup_none = "Aucun joueur : tire dans un ballon !",
	lineup_prompt = "Placer un joueur",
	lineup_object = "Ton terrain",
	lineup_starter = "TITULAIRE",
	lineup_placed = "%s est sur le terrain !",
	lineup_replaced = "%s entre, titulaire au banc", -- CORRIGÉ (plus court pour mobile)
	lineup_swapped = "%s a changé de place",
	lineup_moved = "%s a changé de socle",
	lineup_removed = "Joueur envoyé au banc",
	lineup_tooFast = "Trop rapide, réessaie",
	lineup_error = "Impossible",
	lineup_income = "Revenu : %.2f $/s",
	role_GK = "GB",
	role_DEF = "DEF",
	role_MID = "MIL",
	role_FWD = "ATT",
	card_place = "PLACER",
	card_locked = "VERROUILLÉ",
	card_owned = "POSSÉDÉ",
	goBase = "Va voir ta base !",
	goCage = "Entraîne-toi dans ta cage !",
	goShop = "Va voir le stand de ballons !",
	cage_level = "CAGE NIV. %d",
	cage_upgrade = "AMÉLIORER %s",
	cage_gain = "+%s/s → +%s/s",
	cage_max = "CAGE MAX",
	cage_poor = "Pas assez d'argent",
	cage_done = "Cage améliorée !",
	cage_error = "Achat impossible, réessaie",
}
```
