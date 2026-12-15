local Flight = require(script.Parent.Flight)
local Layers = require(script.Parent.Config.Layers)
local Course = {}
Course.names = {
	magnet = "Aimant géant",
	double = "Pièces ×2",
	rain = "Pluie de capsules",
	jump = "Super-saut",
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

function Course.limit(v)
	return v.Magnitude > 80 and v.Unit * 80 or v
end

function Course.build(plan, rng)
	local list = plan.pickups
	local function add(kind, t, pos, conditional)
		table.insert(list, { kind = kind, t = t, pos = Course.limit(pos), conditional = conditional })
	end
	-- Une piste continue avec des branches à risque de chaque côté.
	local phase = rng:NextNumber(0, math.pi * 2)
	local function path(t)
		local r = 64 * math.sin(0.52 * t)
		local a = phase + t * 0.48
		return Vector3.new(math.cos(a), 0, math.sin(a)) * r
	end
	local rings = { "magnet", "double", "jump", "rain", "shield" }
	for i, kind in rings do
		local t = 1.5 + (i - 1) * 2.1
		add(kind, t, path(t))
		if kind == "rain" then
			for j = 1, 3 do
				add("capsule", t + j * 0.44, path(t + j * 0.44), true)
			end
		end
	end
	for i = 1, math.floor((plan.landAt - 0.8) / 0.6) do
		local t = i * 0.6
		local shape = i % 4
		for j = 0, 7 do
			local u = j / 8
			local a = u * math.pi * 2
			local x, z = 0, 0
			if shape == 0 then
				x = (u - 0.5) * 12
			elseif shape == 1 then
				x = 8 * math.sin(math.pi * u)
				z = 8 * u - 4
			elseif shape == 2 then
				x = math.cos(a) * u * 10
				z = math.sin(a) * u * 10
			else
				x = 8 * (math.abs(4 * u - 2) - 1)
				z = 8 * (math.abs((4 * u + 1) % 4 - 2) - 1)
			end
			local at = t + u * 0.6
			add("coin", at, path(at) + Vector3.new(x, 0, z))
		end
		if i % 5 == 1 then
			add("capsule", t, path(t) + Vector3.xAxis * 12)
		end
		if i % 5 == 4 then
			add("hazard", t, path(t) + Vector3.xAxis * (i % 10 == 4 and 11 or -5))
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
		pos = Vector3.zero,
		coins = 0,
		paid = 0,
		score = 0,
		combo = 1,
		best = 1,
		last = -2,
		magnet = 0,
		double = 0,
		spin = 0,
		turbo = 0,
		used = {},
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
	return t < s.magnet and 40 or plan.radius
end

-- Le serveur balaie tous les objets entre deux échantillons, même sans déclaration du client.
function Course.advance(plan, s, t, target, turbo, grant)
	local dt = t - s.time
	if dt <= 0 then
		return
	end
	local reach = 60 * (dt + math.clamp(s.turbo - s.time, 0, dt))
	local layer = Course.layer(Flight.altitudeAt(plan, t))
	if turbo and not s.used[tostring(layer)] and t >= s.turbo then
		s.used[tostring(layer)] = true
		s.turbo = t + 0.65
	end
	local delta = Course.limit(target) - s.pos
	local dest = s.pos + (delta.Magnitude > reach and delta.Unit * reach or delta)
	while true do
		local o = plan.pickups[s.index]
		if not o or o.t > t then
			break
		end
		s.index += 1
		local k, at = o.kind, o.t
		local pos = s.pos:Lerp(dest, (at - s.time) / dt)
		if (not o.conditional or s.rain) and (pos - o.pos).Magnitude <= Course.radius(plan, s, k, at) then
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
				elseif k == "jump" then
					plan.jumpAt = at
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
