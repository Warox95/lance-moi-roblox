return {
	daily = { 50, 100, 200, 350, 550, 850, 1200 },
	-- Trois missions courtes, remises à zéro chaque jour (minuit UTC).
	quests = {
		{ name = "Vols", icon = "🚀", goal = 3, cash = 150 },
		{ name = "Nouvelle créature", icon = "🥚", goal = 1, cash = 300 },
		{ name = "Flexions", icon = "💪", goal = 20, cash = 200 },
	},
	-- Cadeau de présence : une capsule par jour après quelques minutes de jeu.
	giftSeconds = 300,
	-- Paliers du Carnet (% de créatures trouvées), réclamés une seule fois par bouton.
	book = {
		{ at = 25, cash = 1000 },
		{ at = 50, cash = 3000 },
		{ at = 75, cash = 8000 },
		{ at = 100, cash = 25000 },
	},
}
