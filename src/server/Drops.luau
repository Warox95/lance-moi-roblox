local config = game.ReplicatedStorage.Shared.Config
local items = require(config.Items).ById
local rarities = require(config.Rarities)
local Orbit = require(script.Parent.Orbit)
local Drops = {}
function Drops.grant(p, id)
	local entry = { id = id, new = not p.seen[id] }
	if entry.new then
		p.force += 2
	else
		local key = tostring(items[id].layer)
		p.dust[key] = (p.dust[key] or 0) + 1
	end
	p.inv[id] = (p.inv[id] or 0) + 1
	p.seen[id] = true
	if entry.new then
		Orbit.unlock(p)
	end
	entry.rate = require(config.Parent.Economy).rate(id, p)
	return entry
end
-- Tirage d'une créature de la couche, avec la chance du joueur et son boost trèfle actif.
function Drops.roll(p, layer, rng)
	local shared = config.Parent
	local boost = require(shared.Boosts).mult(p, "luck")
	local entry =
		Drops.grant(p, require(shared.Loot).roll(layer, require(shared.Economy).luck(p), rng, boost))
	entry.luck = boost > 1 and boost or nil
	return entry
end
function Drops.show(events, player, entry, kind)
	local item = items[entry.id]
	local rarity = rarities[item.rarity]
	events.Drop:FireClient(player, kind, { entry })
	if entry.new then -- mission du jour « Nouvelle créature » (require tardif : Progress dépend de Drops)
		local p = require(script.Parent.PlayerData).get(player)
		if p then
			require(script.Parent.Progress).advance(events, player, p, 2)
		end
	end
	if rarity.index >= 5 then
		events.News:FireAllClients(
			player.DisplayName .. " • " .. item.name .. " • " .. item.rarity,
			rarity.color,
			rarity.index == 7
		)
	end
end
return Drops
