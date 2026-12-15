local shared = game:GetService("ReplicatedStorage").Shared
local Flight = require(shared.Flight)
local Loot = require(shared.Loot)
local Layers = require(shared.Config.Layers)

local Upgrades = require(shared.Config.Upgrades)
local Data = require(script.Parent.PlayerData)
local Economy = require(script.Parent.Economy)
local Plots = require(script.Parent.Plots)
local rng = Random.new()
local charging, flights = {}, {}
local Launch = {}
local events
local function layerAt(y)
	for i = #Layers, 1, -1 do
		if y >= Layers[i].startY then
			return i
		end
	end
	return 1
end
local function rootOf(player)
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return human and human.Health > 0 and character:FindFirstChild("HumanoidRootPart")
end
local function onPad(player)
	local root = rootOf(player)
	local origin = Plots.origin(player)
	return root and origin and (root.Position - origin).Magnitude <= 11
end
local Progress = require(script.Parent.Progress)
local Drops = require(script.Parent.Drops)
local function release(player)
	local start = charging[player]
	charging[player] = nil
	if not start or flights[player] or not onPad(player) then
		return
	end
	local p = Data.get(player)
	if not p then
		return
	end
	local quality = Flight.chargeQuality(os.clock() - start)
	local height = Flight.apogee(p.power, quality, p.force)
	local plan = {
		first = p.launches == 0,
		quality = quality,
		origin = Plots.origin(player),
		apogee = height,
		tUp = Flight.ascentTime(height),
		pickups = {},
		radius = Upgrades.magnet.radius(p.magnet),
		topRoll = Loot.roll(layerAt(height), p.luck, rng),
	}
	plan.total = Flight.totalTime(plan)
	local phase = rng:NextInteger(1, 4)
	for i = 1, math.floor(plan.tUp / 1.2) do
		local t = i * 1.2
		local y = Flight.altitudeAt(plan, t)
		local angle = rng:NextNumber(0, 2 * math.pi)
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * rng:NextNumber(0, 30)
		plan.pickups[i] = {
			id = i,
			t = t,
			position = plan.origin + offset + Vector3.yAxis * y,
			capsule = (i - phase) % 4 == 0,
			layer = layerAt(y),
		}
	end
	local reached = layerAt(height)
	local previous = p.best
	if height > previous then
		require(script.Parent.Board).submit(player, height, events)
	end
	Progress.step(player, p, 2)
	Progress.advance(events, player, p, 1)
	Progress.advance(events, player, p, 3, reached)
	if reached >= 5 then
		p.moon = true
	end
	p.best = math.max(p.best, height)
	p.launches += 1
	plan.discovery = not p.seen[plan.topRoll]
	local top = Drops.grant(p, plan.topRoll)
	Progress.step(player, p, 3)
	if reached >= 3 then
		Progress.step(player, p, 6)
	end
	plan.group = {}
	events.Effect:FireAllClients("launch", player, plan.origin, plan.total)
	plan.start = workspace:GetServerTimeNow()
	flights[player] = plan
	events.Launched:FireClient(player, plan)
	Economy.push(player)
	for i = 2, layerAt(height) do
		local layer = Layers[i]
		task.delay(plan.tUp * (1 - math.sqrt(1 - layer.startY / height)), function()
			if flights[player] == plan then
				if i >= 5 and previous < layer.startY then
					local destinations = { "la Lune", "la Planète rouge", "les Anneaux", "la Nébuleuse" }
					events.News:FireAllClients(
						player.DisplayName
							.. " a atteint "
							.. destinations[i - 4]
							.. " pour la première fois !",
						Color3.fromHex("77F5EC")
					)
				end
				events.Toast:FireClient(player, layer.name .. " • " .. layer.startY * 10 .. " m")
			end
		end)
	end
	task.delay(plan.tUp + 0.6, function()
		if flights[player] == plan then
			Drops.show(events, player, top, "Sommet")
		end
	end)
	task.delay(plan.total, function()
		if flights[player] == plan then
			events.Effect:FireAllClients("landing", player, plan.origin, plan.discovery)
			if #plan.group > 0 then
				events.Drop:FireClient(player, "Retour", plan.group)
			end
			flights[player] = nil
			Plots.home(player)
		end
	end)
end
local function collect(player, id)
	local plan = flights[player]
	if not plan or id % 1 ~= 0 or id < 1 or id > #plan.pickups then
		return
	end
	local orb = plan.pickups[id]
	local dt = workspace:GetServerTimeNow() - plan.start - orb.t
	if orb.taken or dt < -0.3 or dt > 1.5 then
		return
	end
	local root = rootOf(player)
	if not root then
		return
	end
	local delta = root.Position - orb.position
	if not (Vector3.new(delta.X, 0, delta.Z).Magnitude <= plan.radius + 8) then
		return
	end
	-- Tolère le retard de réplication et le passage entre deux images.
	local minY = math.min(
		Flight.altitudeAt(plan, orb.t - 0.4),
		Flight.altitudeAt(plan, orb.t + math.max(0.4, dt + 0.15))
	)
	local maxY = Flight.altitudeAt(plan, math.min(plan.tUp, orb.t + math.max(0.4, dt + 0.15)))
	local lateral = root.Position - plan.origin
	if not (Vector3.new(lateral.X, 0, lateral.Z).Magnitude <= 37) then
		return
	end
	if
		not (
			root.Position.Y >= plan.origin.Y + minY - plan.radius - 8
			and root.Position.Y <= plan.origin.Y + maxY + plan.radius + 8
		)
	then
		return
	end
	local p = Data.get(player)
	if not p then
		return
	end
	orb.taken = true
	if orb.capsule then
		local item = Loot.roll(orb.layer, p.luck, rng)
		plan.discovery = plan.discovery or not p.seen[item]
		local entry = Drops.grant(p, item)
		Progress.advance(events, player, p, 2)
		table.insert(plan.group, entry)
		Drops.show(events, player, entry, "Vol")
	else
		local coins = math.floor(3 * 1.8 ^ (orb.layer - 1))
		Progress.money(player, p, coins, "Orbs")
		events.Effect:FireClient(player, "coin", coins, orb.position)
	end
	Economy.push(player)
end
local gear = require(shared.Config.Gear)
local lastTap, auto = {}, {}
local function train(player)
	local p = Data.get(player)
	local root = rootOf(player)
	local now = os.clock()
	if not p or not root or flights[player] or now - (lastTap[player] or -1) < 0.125 then
		return
	end
	lastTap[player] = now
	local spring = Plots.onSpring(player, root.Position)
	local gain = gear[p.gear].gain * (spring and 2 or 1) * (1 + p.jumps * 0.25)
	p.force += gain
	events.Train:FireClient(player, p.force, gain, spring)
end
function Launch.start(remotes, listen)
	events = remotes
	listen("Reward", "string", function(player, action)
		if flights[player] then
			return
		end
		if Progress.claim(events, player, Data.get(player), action) then
			Economy.push(player)
		end
	end)
	listen("Train", nil, train)
	listen("Auto", "boolean", function(player, enabled)
		local p = Data.get(player)
		if p and p.jumps > 0 then
			auto[player] = enabled or nil
		end
	end)
	task.spawn(function()
		while true do
			task.wait(0.25)
			for player in auto do
				train(player)
			end
		end
	end)
	listen("Gear", nil, function(player)
		local p = Data.get(player)
		if not p then
			return
		end
		local nextGear = gear[p.gear + 1]
		if not nextGear then
			return
		end
		if p.cash < nextGear.cost then
			events.Toast:FireClient(player, "Pas assez d'argent")
			return
		end
		Progress.money(player, p, -nextGear.cost, "Gear")
		Progress.step(player, p, 5)
		p.gear += 1
		events.Effect:FireClient(player, "purchase")
		Economy.push(player)
	end)
	listen("ChargeStart", nil, function(player)
		if flights[player] then
			return
		end
		if not onPad(player) then
			events.Toast:FireClient(player, "Reviens sur ton lanceur")
			return
		end
		charging[player] = os.clock()
	end)
	listen("Release", nil, release)
	listen("Collect", "number", collect)
end
function Launch.clear(player)
	lastTap[player] = nil
	auto[player] = nil
	charging[player] = nil
	flights[player] = nil
end
return Launch
