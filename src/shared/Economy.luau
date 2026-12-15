--!strict
local items = require(script.Parent.Config.Items)
local rarities = require(script.Parent.Config.Rarities)
local Economy = {}
function Economy.incomeOf(id: string)
	local item = items.ById[id]
	return rarities[item.rarity].base * 1.8 ^ (item.layer - 1)
end
function Economy.sellValue(id: string)
	return 20 * Economy.incomeOf(id)
end
return Economy
