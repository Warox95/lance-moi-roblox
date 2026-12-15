local config = game.ReplicatedStorage.Shared.Config
local items = require(config.Items).ById
local rarities = require(config.Rarities)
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
	entry.rate = require(config.Parent.Economy).rate(id, p)
	return entry
end
function Drops.show(events, player, entry, kind)
	local item = items[entry.id]
	local rarity = rarities[item.rarity]
	events.Drop:FireClient(player, kind, { entry })
	if rarity.index >= 5 then
		events.News:FireAllClients(
			player.DisplayName .. " • " .. item.name .. " • " .. item.rarity,
			rarity.color,
			rarity.index == 7
		)
	end
end
return Drops
