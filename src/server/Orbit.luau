local shared = game:GetService("ReplicatedStorage").Shared
local items = require(shared.Config.Items)
local values = require(shared.Economy)
local Orbit = {}

local function onStand(p, id)
	for _, placed in p.placed do
		if placed == id then
			return true
		end
	end
	return false
end

local function remove(p, id)
	p.pets[id] = nil
	p.inv[id] = (p.inv[id] or 0) + 1
end

function Orbit.set(p, id, kind)
	if not items.ById[id] then
		return false
	end
	if kind == "off" and p.pets[id] then
		remove(p, id)
		return true
	end
	if not values.bonuses[kind] or p.pets[id] == kind or onStand(p, id) then
		return false
	end
	if not p.pets[id] then
		if not p.inv[id] or not p.seen[id] or values.count(p) >= values.capacity(p) then
			return false
		end
		p.inv[id] = p.inv[id] > 1 and p.inv[id] - 1 or nil
	end
	p.pets[id] = kind
	return true
end

-- Le palier reste acquis même après un retrait volontaire et une reconnexion.
function Orbit.unlock(p)
	while p.orbitTier < values.capacity(p) do
		p.orbitTier += 1
		local id = if p.orbitTier == 1 then "lapin_mousse" else "coccinelle_soleil"
		-- Si le cadeau est déjà utilisé, privilégier une autre créature commune de la Prairie.
		if p.pets[id] or onStand(p, id) then
			for _, item in items.ByLayer[1] do
				if item.rarity == "Commun" and not p.pets[item.id] and not onStand(p, item.id) then
					id = item.id
					break
				end
			end
		end
		p.seen[id] = true
		if p.pets[id] or onStand(p, id) then
			p.inv[id] = (p.inv[id] or 0) + 1
		else
			p.pets[id] = if p.orbitTier == 1 then "force" else "magnet"
		end
	end
end

function Orbit.load(p)
	p.orbitTier = p.orbitTier or values.count(p)
	-- Les anciens profils pouvaient poser un doublon de l'espèce en orbite.
	for id in p.pets do
		if onStand(p, id) then
			remove(p, id)
		end
	end
	Orbit.unlock(p)
end

do
	local p = { pets = {}, inv = {}, seen = {}, placed = {}, jumps = 0 }
	Orbit.load(p)
	local first, second = "lapin_mousse", "coccinelle_soleil"
	assert(values.tap(p) == 1.1 and values.count(p, "income") == 0, "Un seul bonus au départ")
	assert(
		p.pets[first] == "force" and Orbit.set(p, first, "income") and not p.inv[first],
		"Bonus de départ"
	)
	assert(Orbit.set(p, first, "off") and not Orbit.set(p, first, "off"), "Double retrait")
	Orbit.load(p)
	assert(not next(p.pets) and p.inv[first] == 1, "Retrait perdu à la reconnexion")
	p.placed[3] = first
	assert(not Orbit.set(p, first, "magnet"), "Espèce déjà posée")
	p.placed[3] = nil
	assert(Orbit.set(p, first, "force") and not Orbit.set(p, first, "cash"), "Bonus inconnu")
	p.inv[second], p.seen[second] = 1, true
	assert(not Orbit.set(p, second, "income"), "Deuxième compagnon trop tôt")
	for i = 1, math.ceil(#items.All / 2) do
		p.seen[items.All[i].id] = true
	end
	Orbit.unlock(p)
	Orbit.load(p)
	assert(p.pets[second] == "magnet" and values.count(p) == 2 and p.inv[second] == 1, "Palier du Carnet")
	assert(
		Orbit.set(p, second, "force") and values.tap(p) == 1.2 and values.count(p, "magnet") == 0,
		"Cumul des bonus"
	)
	local old =
		{ pets = { [first] = "income" }, inv = {}, seen = { [first] = true }, placed = { [3] = first } }
	Orbit.load(old)
	assert(not old.pets[first] and old.inv[first] == 1 and old.placed[3] == first, "Migration du doublon")
end

return Orbit
