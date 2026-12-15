local Flight = require(script.Parent.Flight)
local Layers = require(script.Parent.Config.Layers)
local Course = {}
Course.names = {
	magnet = "Aimant géant",
	double = "Pièces ×2",
	rain = "Pluie de capsules",
	shield = "Bouclier",
}
Course.hazards = { "Oiseau", "Orage", "Débris", "Astéroïde" }

function Course.layer(y)
	local i = 1
	while Layers[i + 1] and Layers[i + 1].startY <= y do
		i += 1
	end
	return i
end

-- Objets placés dans le temps (axe X) et en hauteur (pos, de -lane à lane).
function Course.build(plan, rng)
	local list = plan.pickups
	local lane = Flight.lane
	local function add(kind, t, h, conditional)
		table.insert(
			list,
			{ kind = kind, t = t, pos = math.clamp(h, -lane, lane), conditional = conditional }
		)
	end
	local first, last = Flight.takeoff + 0.6, plan.landAt - 1.4
	local phase = rng:NextNumber(0, math.pi * 2)
	local function path(t)
		return 24 * math.sin(0.9 * t + phase)
	end
	local rings = { "magnet", "double", "rain", "shield" }
	for i, kind in rings do
		local t = first + (i - 0.5) * (last - first) / #rings
		add(kind, t, path(t))
		if kind == "rain" then
			for j = 1, 3 do
				add("capsule", t + j * 0.44, path(t + j * 0.44), true)
			end
		end
	end
	for i = 1, math.floor((last - first) / 0.6) do
		local t = first + (i - 1) * 0.6
		local shape = i % 4
		for j = 0, 5 do
			local u = j / 6
			local at = t + u * 0.6
			local h = shape == 1 and 8 * math.sin(math.pi * u)
				or shape == 2 and (u - 0.5) * 16
				or shape == 3 and -8 * math.sin(math.pi * u)
				or 0
			add("coin", at, path(at) + h)
		end
		if i % 5 == 1 then
			add("capsule", t, path(t) + 14)
		end
		if i % 5 == 4 then
			add("hazard", t, path(t) + (i % 10 == 4 and 11 or -5))
		end
	end
	table.sort(list, function(a, b)
		return a.t < b.t
	end)
end

function Course.new()
	return {
		index = 1,
		time = 0,
		pos = 0,
		coins = 0,
		paid = 0,
		score = 0,
		combo = 1,
		best = 1,
		last = -2,
		magnet = 0,
		double = 0,
		spin = 0,
		bonuses = {},
		hits = 0,
		blocks = 0,
	}
end

function Course.radius(plan, s, k, t)
	if k == "hazard" then
		return 6
	end
	if Course.names[k] then
		return 10
	end
	return t < s.magnet and 20 or plan.radius
end

-- Le serveur balaie tous les objets entre deux échantillons, même sans déclaration du client.
function Course.advance(plan, s, t, target, grant)
	local dt = t - s.time
	if dt <= 0 then
		return
	end
	local reach = Flight.climb * dt
	local lane = Flight.lane
	local dest = s.pos + math.clamp(math.clamp(target, -lane, lane) - s.pos, -reach, reach)
	while true do
		local o = plan.pickups[s.index]
		if not o or o.t > t then
			break
		end
		s.index += 1
		local k, at = o.kind, o.t
		local pos = s.pos + (dest - s.pos) * (at - s.time) / dt
		if (not o.conditional or s.rain) and math.abs(pos - o.pos) <= Course.radius(plan, s, k, at) then
			local level = Course.layer(Flight.altitudeAt(plan, at))
			if k == "coin" then
				s.combo = at - s.last < 1 and math.min(5, s.combo + 1) or 1
				s.last = at
				s.coins += 1
				s.best = math.max(s.best, s.combo)
				s.score += s.combo * (1 + 0.15 * (level - 1)) * (at < s.double and 2 or 1)
			elseif k == "hazard" then
				if s.shield then
					s.shield = false
					s.blocks += 1
				else
					s.last = -2
					s.combo = 1
					s.spin = at + 0.5
					s.hits += 1
				end
			elseif k == "capsule" then
				grant(level)
			else
				table.insert(s.bonuses, Course.names[k])
				if k == "magnet" then
					s.magnet = at + 5
				elseif k == "double" then
					s.double = at + 8
				elseif k == "rain" then
					s.rain = true
				elseif k == "shield" then
					s.shield = true
				end
			end
		end
	end
	if t - s.last >= 1 then
		s.combo = 1
	end
	s.time = t
	s.pos = dest
end
return Course
