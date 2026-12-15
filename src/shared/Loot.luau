--!strict
local items = require(script.Parent.Config.Items)
local rarities = require(script.Parent.Config.Rarities)
-- boost : multiplicateur de chance temporaire (trèfles), appliqué à toutes les raretés au-dessus de la plus basse.
local function weight(r: any, luckLevel: number, boost: number?)
	return r.weight * (1 + 0.12 * luckLevel) ^ (r.index - 1) * (if r.index > 1 then boost or 1 else 1)
end
local function roll(layerIndex: number, luckLevel: number, rng: Random, boost: number?)
	local pool = items.ByLayer[layerIndex]
	local total = 0
	local weights = {}
	for i, item in pool do
		local r = rarities[item.rarity]
		total += weight(r, luckLevel, boost)
		weights[i] = total
	end
	local draw = rng:NextNumber() * total
	for i, limit in weights do
		if draw < limit then
			return pool[i].id
		end
	end
	return pool[#pool].id
end
return { roll = roll, weight = weight }
