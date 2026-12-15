--!strict
-- Textures des effets visuels. Les « rbxasset:// » sont livrées avec le client Roblox (aucun upload).
-- Emplacements Kenney (CC0) : ids vides tant qu'ils ne sont pas uploadés (liste : docs/jeux/lance-moi/vfx_a_uploader.md).
-- Un id vide = on garde la texture intégrée ; un id rempli = flipbook animé (grille indiquée par « grid »).
local builtin = "rbxasset://textures/particles/"
return {
	sparkle = builtin .. "sparkles_main.dds",
	smoke = builtin .. "smoke_main.dds",
	fire = builtin .. "fire_main.dds",
	shockwave = builtin .. "explosion01_shockwave_main.dds",
	core = builtin .. "explosion01_core_main.dds",
	glow = builtin .. "forcefield_glow_main.dds",
	-- À uploader (Kenney Smoke Particles / Particle Pack), puis mettre « rbxassetid://… » ici.
	kenney = {
		explosion = { id = "", grid = Enum.ParticleFlipbookLayout.Grid4x4 },
		puff = { id = "", grid = Enum.ParticleFlipbookLayout.Grid4x4 },
		star = { id = "", grid = Enum.ParticleFlipbookLayout.None },
		trace = { id = "", grid = Enum.ParticleFlipbookLayout.None },
	},
	-- Nombre max de particules par effet ponctuel (mobile : rester bas).
	budget = { launch = 40, landing = 36, capsule = 60, trail = 18 },
}
