-- Sons libres uniquement. Une entrée = id, ou { id, volume } ; "" = silence.
-- rbxasset://sounds/* : sons intégrés au client Roblox (liste vérifiée dans content-sounds.zip, 15/12).
-- rbxassetid://* : pistes de la bibliothèque Roblox citées par la doc officielle (github.com/Roblox/creator-docs) :
--   1841461968 « upbeat » (add-2D-audio), 3422389728 « retro jingle » (add-2D-audio),
--   1846248593 « cheerful, celebratory » (add-3D-audio).
local jingle = { "rbxassetid://3422389728", 0.6 }
local party = { "rbxassetid://1846248593", 0.5 }
return {
	music = { "rbxassetid://1841461968", 0.18 },
	ambient = { "", "", "", "", "", "", "", "" },
	charge = { "rbxasset://sounds/volume_slider.ogg", 0.5 },
	launch = { "rbxasset://sounds/impact_explosion_03.mp3", 0.45 },
	perfect = jingle,
	whoosh = { "rbxasset://sounds/action_falling.mp3", 0.5 },
	coin = { "rbxasset://sounds/volume_slider.ogg", 0.7 },
	capsule = { "rbxasset://sounds/impact_explosion_03.mp3", 0.3 },
	layer = { "rbxasset://sounds/impact_water.mp3", 0.45 },
	landing = { "rbxasset://sounds/action_jump_land.mp3", 0.8 },
	purchase = jingle,
	click = { "rbxasset://sounds/volume_slider.ogg", 0.35 },
	-- Par rareté : Commun → Cosmique.
	reveal = { jingle, jingle, jingle, party, party, party, party },
}
