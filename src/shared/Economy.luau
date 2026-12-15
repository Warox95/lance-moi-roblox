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
function Economy.percent(p: any)
	local total, found = 0, 0
	for id in items.ById do
		total += 1
		if p.seen[id] then
			found += 1
		end
	end
	return math.floor(100 * found / total)
end
function Economy.capacity(p: any)
	return Economy.percent(p) >= 50 and 2 or 1
end
function Economy.count(p: any, kind: string)
	local n = 0
	for _, bonus in p.pets do
		if bonus == kind then
			n += 1
		end
	end
	return math.min(2, n)
end
function Economy.tap(p: any)
	return 1 + 0.25 * p.jumps + 0.1 * Economy.count(p, "force")
end
function Economy.luck(p: any)
	return p.luck + math.floor(Economy.percent(p) / 25)
end
function Economy.rate(id: string, p: any)
	return Economy.incomeOf(id)
		* (1 + 0.25 * p.jumps + 0.1 * Economy.count(p, "income"))
		* (Economy.complete(items.ById[id].layer, p.seen) and 1.1 or 1)
end
function Economy.weakest(p: any)
	local slot, minimum = nil, math.huge
	for i = 1, p.slots do
		local id = p.placed[i] or p.placed[tostring(i)]
		if not id then
			return nil, 0
		end
		local rate = Economy.rate(id, p)
		if rate < minimum then
			slot, minimum = i, rate
		end
	end
	return slot, minimum
end
function Economy.sellValue(id: string)
	return 20 * Economy.incomeOf(id)
end
return Economy
