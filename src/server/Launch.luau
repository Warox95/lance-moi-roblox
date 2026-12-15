local shared = game:GetService("ReplicatedStorage").Shared
local Flight = require(shared.Flight)
local Loot = require(shared.Loot)
local Layers = require(shared.Config.Layers)
local Items = require(shared.Config.Items)
local Rarities = require(shared.Config.Rarities)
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
local function grant(p, id)
	p.inv[id] = (p.inv[id] or 0) + 1
	p.seen[id] = true
end
local function announce(player, id, prefix)
	local item = Items.ById[id]
	local rarity = Rarities[item.rarity]
	local message = prefix .. item.name .. " • " .. item.rarity
	if rarity.index >= 5 then
		events.Toast:FireAllClients(player.DisplayName .. " • " .. message, rarity.color)
	else
		events.Toast:FireClient(player, message, rarity.color)
	end
end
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
	grant(p, plan.topRoll)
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
	task.delay(plan.tUp, function()
		if flights[player] == plan then
			announce(player, plan.topRoll, "Sommet • ")
		end
	end)
	task.delay(plan.total, function()
		if flights[player] == plan then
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
		grant(p, item)
		announce(player, item, "Capsule • ")
	else
		local coins = math.floor(3 * 1.8 ^ (orb.layer - 1))
		p.cash += coins
		events.Toast:FireClient(player, "+" .. coins .. " $", Color3.fromRGB(255, 215, 70))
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
