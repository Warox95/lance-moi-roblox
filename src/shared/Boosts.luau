-- Boosts temporaires, uniquement gagnés en jouant (jamais vendus).
-- p.boosts[kind] = heure Unix de fin, fixée par le serveur ; cumulable en durée, plafonnée.
local Boosts = {}
Boosts.kinds = {
	luck = { mult = 2, seconds = 60, icon = "🍀", name = "Chance" },
	cash = { mult = 2, seconds = 300, icon = "💰", name = "Argent" },
}
local MAX = 30 * 60

function Boosts.left(p, kind, now)
	return math.max(0, ((p.boosts or {})[kind] or 0) - (now or os.time()))
end

function Boosts.mult(p, kind, now)
	return Boosts.left(p, kind, now) > 0 and Boosts.kinds[kind].mult or 1
end

function Boosts.add(p, kind, count)
	local now = os.time()
	p.boosts[kind] =
		math.min(now + MAX, math.max(now, p.boosts[kind] or 0) + Boosts.kinds[kind].seconds * count)
end

return Boosts
