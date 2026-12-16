-- Sons libres, sans upload. Une entrée = { id, volume, hauteur } ; "" = silence voulu.
-- rbxasset://sounds/* : fichiers livrés avec le client Roblox. Liste relevée le 16/12 dans content/sounds de
--   l'installation locale (et RbxCharacterSounds.lua) : action_falling.ogg, action_footsteps_plastic.mp3,
--   action_get_up.mp3, action_jump.mp3, action_jump_land.mp3, action_swim.mp3, impact_explosion_03.mp3,
--   impact_water.mp3, oof.ogg, ouch.ogg, volume_slider.ogg. Pas d'autre fichier : ne rien inventer.
-- rbxassetid://* : pistes de la bibliothèque Roblox citées par la doc officielle (github.com/Roblox/creator-docs,
--   relevé du 15/12, non revérifié le 16/12 faute d'accès web) : 1841461968 « upbeat » (add-2D-audio),
--   3422389728 « retro jingle » (add-2D-audio), 1846248593 « cheerful, celebratory » (add-3D-audio).
-- Mixage : musique basse, ambiances dessous, effets au-dessus, interface discrète ; aucun volume > 1 (saturation).
-- Sans hauteur imposée par le code, chaque son varie de ±5 % (Effects.sound) : jamais deux fois identique.
local blip = "rbxasset://sounds/volume_slider.ogg"
local wind = "rbxasset://sounds/action_falling.ogg"
local boom = "rbxasset://sounds/impact_explosion_03.mp3"
local swish = "rbxasset://sounds/action_jump.mp3"
local thud = "rbxasset://sounds/action_jump_land.mp3"
local jingle = "rbxassetid://3422389728"
local party = "rbxassetid://1846248593"
return {
	-- Boucles : jouent jusqu'à ce qu'on les coupe (fondu), jamais de hauteur au hasard.
	loops = { music = true, ambient = true, wind = true, charge = true },
	music = { "rbxassetid://1841461968", 0.14 },
	-- Ambiance par couche (ordre de Layers) : le vent prend la couleur de la planète.
	ambient = {
		{ "" }, -- Prairie Pétillante : la musique seule (on y passe le plus de temps)
		{ wind, 0.1, 0.8 }, -- Mer de Nuages : souffle doux
		{ wind, 0.12, 0.5 }, -- Voile Aurore : vent grave qui ondule
		{ wind, 0.14, 0.32 }, -- Station Orbitale : grondement de vaisseau
		{ wind, 0.08, 1.15 }, -- Lune Guimauve : air léger
		{ wind, 0.16, 0.4 }, -- Planète Braise : rafales lourdes
		{ wind, 0.1, 1.45 }, -- Glacia aux Anneaux : sifflement glacé
		{ wind, 0.12, 0.65 }, -- Nébuleuse Bonbon : souffle cosmique
	},
	wind = { wind, 0.32 }, -- vent du vol : volume et hauteur suivent la vitesse (FlightController)
	charge = { wind, 0.2 }, -- maintien de LANCER : la hauteur monte et descend avec l'aiguille (Hud)
	gold = { blip, 0.3, 2 }, -- l'aiguille entre dans l'or : « lâche maintenant ! »
	launch = { boom, 0.5, 1.1 },
	whoosh = { swish, 0.55, 0.75 },
	train = { thud, 0.12, 1.4 }, -- chaque flexion (8 par seconde au maximum : très discret)
	coin = { blip, 0.4, 1 }, -- pièces : la hauteur monte avec le combo
	clover = { blip, 0.45, 1.2 }, -- trèfle : deux notes, plus haut à chaque trèfle du vol
	palier = { blip, 0.35, 1 }, -- arpège montant : couche franchie, rang d'entraînement
	pickup = { blip, 0.45, 0.9 }, -- créature ramassée : trois notes
	hit = { "rbxasset://sounds/oof.ogg", 0.45 }, -- obstacle en vol, combo perdu
	landing = { thud, 0.7 },
	slam = { boom, 0.3, 0.55 }, -- impact lourd : la capsule s'écrase sur l'île d'arrivée
	-- Par rareté (Commun → Cosmique) : éclat de capsule plus gros et plus grave, puis fanfare de plus en plus forte.
	capsule = {
		{ boom, 0.22, 1.6 },
		{ boom, 0.25, 1.45 },
		{ boom, 0.28, 1.3 },
		{ boom, 0.32, 1.15 },
		{ boom, 0.36, 1 },
		{ boom, 0.4, 0.88 },
		{ boom, 0.45, 0.75 },
	},
	reveal = {
		{ jingle, 0.3, 1.1 },
		{ jingle, 0.36, 1.15 },
		{ jingle, 0.42, 1.2 },
		{ party, 0.42, 1 },
		{ party, 0.5, 1.03 },
		{ party, 0.56, 1.06 },
		{ party, 0.62, 1.1 },
	},
	perfect = { jingle, 0.5, 1.15 },
	purchase = { jingle, 0.5 },
	click = { blip, 0.3, 1.1 },
}
