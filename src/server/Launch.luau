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
	local height = Flight.apogee(p.power, quality)
	local plan = {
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
	p.best = math.max(p.best, height)
	p.launches += 1
	plan.discovery = not p.seen[plan.topRoll]
	local top = Drops.grant(p, plan.topRoll)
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
	local minY = math.min(Flight.altitudeAt(plan, orb.t - 0.4), Flight.altitudeAt(plan, orb.t + 0.4))
	if
		not (
			root.Position.Y >= plan.origin.Y + minY - plan.radius - 8
			and root.Position.Y <= plan.origin.Y + plan.apogee + 8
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
		table.insert(plan.group, entry)
		Drops.show(events, player, entry, "Vol")
	else
		local coins = math.floor(3 * 1.8 ^ (orb.layer - 1))
		p.cash += coins
		events.Effect:FireClient(player, "coin", coins, orb.position)
	end
	Economy.push(player)
end
function Launch.start(remotes, listen)
	events = remotes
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
	charging[player] = nil
	flights[player] = nil
end
return Launch
