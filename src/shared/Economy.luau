--!strict
local items = require(script.Parent.Config.Items)
local rarities = require(script.Parent.Config.Rarities)
local Economy = {}
function Economy.incomeOf(id: string)
	local item = items.ById[id]
	return rarities[item.rarity].base * 1.8 ^ (item.layer - 1)
end
function Economy.complete(layer: number, seen: { [string]: boolean })
	for _, item in items.ByLayer[layer] do
		if not seen[item.id] then
			return false
		end
	end
	return true
end
function Economy.rate(id: string, p: any)
	return Economy.incomeOf(id)
		* (1 + 0.25 * p.jumps)
		* (Economy.complete(items.ById[id].layer, p.seen) and 1.1 or 1)
end
function Economy.sellValue(id: string)
	return 20 * Economy.incomeOf(id)
end
return Economy
