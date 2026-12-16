local Shop = require(script.Parent.Shop)
local shared = game:GetService("ReplicatedStorage").Shared
local values = require(shared.Economy)
local Flight = require(shared.Flight)
local Boosts = require(shared.Boosts)
local Layers = require(shared.Config.Layers)

local Upgrades = require(shared.Config.Upgrades)
local Data = require(script.Parent.PlayerData)
local Economy = require(script.Parent.Economy)
local Orbit = require(script.Parent.Orbit)
local Plots = require(script.Parent.Plots)
local rng = Random.new()
local held, lastJump = {}, {}
local charging, flights = {}, {}
local Launch = {}
local events
local Course = require(shared.Course)
local layerAt = Course.layer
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
local serial = 0
local queue, deadline = {}, 0
local function launch(player, quality, bonus)
	local p = Data.get(player)
	local height = Flight.apogee(p.power, quality, p.force) * (1 + bonus / 100)
	serial += 1
	local plan = {
		bonus = bonus,
		flightId = serial,
		fragments = {},
		first = p.launches == 0,
		quality = quality,
		origin = Plots.origin(player),
		apogee = height,
		level = Flight.destination(height),
		pickups = {},
		radius = Upgrades.magnet.radius(p.magnet) + values.bonuses.magnet * values.count(p, "magnet"),
	}
	plan.landAt = Flight.landingTime(plan.level)
	plan.total = plan.landAt + Flight.destinationTime
	Course.build(plan, rng)
	Progress.step(player, p, 2)
	Progress.advance(events, player, p, 1)
	p.launches += 1
	plan.group = {}
	events.Effect:FireAllClients("launch", player, plan.origin, plan.landAt)
	plan.start = workspace:GetServerTimeNow()
	held[player] = nil
	flights[player] = plan
	events.Launched:FireClient(player, plan)
	plan.state = Course.new()
	plan.previous = p.best
	plan.character = player.Character
	local income = 0
	for _, id in p.placed do
		income += values.rate(id, p)
	end
	plan.cap = math.floor(60 * math.max(1, income))
	Economy.push(player)
end

local function fragment(player, p, plan, i)
	local previous = plan.previous
	local layer = Layers[i]
	plan.fragments[i] = true
	local coins = math.round(5 * 1.8 ^ (i - 1))
	Progress.money(player, p, coins, "Fragment")
	if rng:NextNumber() < 0.12 then
		local entry = Drops.roll(p, i, rng)
		plan.discovery = plan.discovery or entry.new
		table.insert(plan.group, entry)
		Drops.show(events, player, entry, "Vol")
	end
	Economy.push(player)
	if i >= 5 and previous < layer.startY then
		events.News:FireAllClients(
			player.DisplayName .. " a atteint " .. layer.name .. " pour la première fois !",
			Color3.fromHex("77F5EC")
		)
	end
	-- Montant réellement crédité (boost x2 Argent compris).
	local gained = coins * Boosts.mult(p, "cash")
	events.Toast:FireClient(player, "Fragment • " .. layer.name .. " +" .. gained .. " $")
end

local function step(player, plan, t, pos, side)
	local p = Data.get(player)
	local state = plan.state
	local before, clovers = state.coins, state.clovers
	local function grant(level)
		local entry = Drops.roll(p, level, rng)
		plan.discovery = plan.discovery or entry.new
		table.insert(plan.group, entry)
		Drops.show(events, player, entry, "Vol")
		Economy.push(player)
	end
	Course.advance(plan, state, t, pos, side, grant)
	if state.clovers > clovers then
		Boosts.add(p, "luck", state.clovers - clovers)
		Economy.push(player)
	end
	local y = Flight.altitudeAt(plan, t)
	local reached = layerAt(y)
	for i = 2, reached do
		if not plan.fragments[i] then
			fragment(player, p, plan, i)
		end
	end
	if t >= plan.landAt and not plan.top then
		plan.top = Drops.roll(p, plan.level, rng)
		plan.discovery = plan.discovery or plan.top.new
		if y > p.best then
			require(script.Parent.Board).submit(player, y, events)
		end
		p.best = math.max(p.best, y)
		Progress.step(player, p, 3)
		if reached >= 3 then
			Progress.step(player, p, 6)
		end
		if plan.level >= 5 then
			p.moon = true
		end
		state.summit = plan.top.id
		Economy.push(player)
	end
	if plan.top and not plan.revealed and t >= plan.landAt + 1.25 then
		plan.revealed = true
		Drops.show(events, player, plan.top, "Vol")
	end
	-- Dix pièces/s à ×5 avec bonus et couches (~×1,3) pendant le vol horizontal donnent le plafond.
	local cruise = plan.landAt - Flight.takeoff
	local amount = math.min(plan.cap, math.floor(plan.cap * state.score / (85 * cruise))) - state.paid
	if amount > 0 then
		state.paid += amount
		Progress.money(player, p, amount, "Orbs")
		Economy.push(player)
	end
	if state.coins > before and amount > 0 then
		events.Effect:FireClient(player, "coin", amount * Boosts.mult(p, "cash"), plan.origin)
	end
	if t >= plan.total then
		state.done = true
		state.height = y
		state.place = Layers[plan.level].name
		state.record = p.best
		state.newRecord = y > plan.previous
		state.drops = #plan.group + 1
		events.Effect:FireAllClients("landing", player, plan.origin, plan.discovery)
		flights[player] = nil
		Plots.home(player)
	end
	events.Collect:FireClient(player, plan.flightId, state)
end
local function finish()
	local group = {}
	for player, quality in queue do
		if Data.get(player) and onPad(player) and not flights[player] then
			table.insert(group, { player, quality })
		end
	end
	queue = {}
	local bonus = math.clamp(#group - 1, 0, 3) * 10
	if bonus > 0 then
		local gauge = (workspace:GetAttribute("GroupGauge") or 0) + 10 * #group
		if gauge >= 100 then
			gauge = 0
			workspace:SetAttribute("RainUntil", workspace:GetServerTimeNow() + 60)
			events.News:FireAllClients("Pluie de capsules • 60 s !", Color3.fromHex("FFCF48"))
		end
		workspace:SetAttribute("GroupGauge", gauge)
	end
	for _, pair in group do
		launch(pair[1], pair[2], bonus)
	end
end
local function release(player)
	local start = charging[player]
	charging[player] = nil
	if not start or flights[player] or queue[player] or not onPad(player) then
		return
	end
	local now = os.clock()
	if next(queue) and now >= deadline then
		finish()
	end
	if not next(queue) then
		deadline = now + 3
		local batch = queue
		task.delay(3, function()
			if queue == batch then
				finish()
			end
		end)
	end
	queue[player] = Flight.chargeQuality(now - start)
	if #game.Players:GetPlayers() == 1 then
		finish()
	else
		events.Toast:FireClient(player, "Regroupement • reste sur le lanceur (3 s)")
	end
end
local function collect(player, batch)
	local plan = flights[player]
	if not plan or batch.id ~= plan.flightId or not rootOf(player) or player.Character ~= plan.character then
		return
	end
	local t, pos, side = batch.t, batch.pos, batch.side
	local now = workspace:GetServerTimeNow() - plan.start
	if
		typeof(t) ~= "number"
		or typeof(pos) ~= "number"
		or typeof(side) ~= "number"
		or not (
			math.abs(pos) <= Flight.lane
			and math.abs(side) <= Flight.lane
			and t > plan.state.time
			and t <= now + 0.03
			and t >= now - 0.45
			and t < plan.landAt
		)
	then
		return
	end
	step(player, plan, t, pos, side)
end
local gear = require(shared.Config.Gear)
local lastTap, auto = {}, {}
local function train(player, jump)
	local p = Data.get(player)
	local root = rootOf(player)
	local now = os.clock()
	if not p or not root or flights[player] or now - (lastTap[player] or -1) < 0.125 then
		return
	end
	lastTap[player] = now
	local spring = Plots.onSpring(player, root.Position)
	local gain = gear[p.gear].gain * (spring and 2 or 1) * values.tap(p)
	if jump then
		gain = 0.25
	else
		Progress.advance(events, player, p, 3)
		if p.launches > 0 and p.reps < 3 then
			p.reps += 1
			if p.reps == 3 then
				gain += 25
			end
		end
	end
	p.force += gain
	events.Train:FireClient(player, p.force, gain, spring and not jump, p.reps)
end
function Launch.start(remotes, listen)
	events = remotes
	task.spawn(function()
		while true do
			task.wait(5)
			if workspace:GetServerTimeNow() < (workspace:GetAttribute("RainUntil") or 0) then
				for _, player in game.Players:GetPlayers() do
					local p = Data.get(player)
					if p then
						local entry = Drops.roll(p, layerAt(p.best), rng)
						Drops.show(events, player, entry, "Vol")
						Economy.push(player)
					end
				end
			end
		end
	end)
	-- Étincelles dorées sur le personnage tant que le boost de chance dure (visibles par tous).
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in game.Players:GetPlayers() do
				local p, root = Data.get(player), rootOf(player)
				local glow = root and root:FindFirstChild("Chance")
				local lucky = p and Boosts.left(p, "luck") > 0
				if root and lucky and not glow then
					glow = Instance.new("Sparkles")
					glow.Name = "Chance"
					glow.SparkleColor = Color3.fromHex("FFD54A")
					glow.Parent = root
				elseif glow and not lucky then
					glow:Destroy()
				end
			end
		end
	end)
	listen("Pet", "string", function(player, action)
		-- Le rayon est fixé au départ : le bonus ne change qu'au sol.
		if flights[player] or queue[player] then
			return
		end
		local kind, id = action:match("^(%a+):(.+)$")
		if id and Orbit.set(Data.get(player), id, kind) then
			Economy.push(player)
		end
	end)
	listen("Reward", "string", function(player, action)
		if flights[player] or queue[player] then
			return
		end
		if Progress.claim(events, player, Data.get(player), action) then
			Economy.push(player)
		end
	end)
	listen("Train", "boolean", function(player, active)
		held[player] = active and not flights[player] or nil
		if held[player] then
			train(player)
		end
	end)
	game:GetService("RunService").Heartbeat:Connect(function()
		for player in held do
			train(player)
		end
	end)
	local function watch(character)
		local human = character:WaitForChild("Humanoid", 10)
		if not human then
			return
		end
		human.Jumping:Connect(function(active)
			local player = game.Players:GetPlayerFromCharacter(character)
			if active and player and not held[player] and os.clock() - (lastJump[player] or -1) > 0.6 then
				lastJump[player] = os.clock()
				train(player, true)
			end
		end)
	end
	local function join(player)
		player.CharacterAdded:Connect(watch)
		if player.Character then
			task.spawn(watch, player.Character)
		end
	end
	game.Players.PlayerAdded:Connect(join)
	for _, player in game.Players:GetPlayers() do
		join(player)
	end
	listen("Auto", "boolean", function(player, enabled)
		local p = Data.get(player)
		if p and (p.jumps > 0 or Shop.has(player, "autotrain")) then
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
		if flights[player] or queue[player] then
			return
		end
		if not onPad(player) then
			events.Toast:FireClient(player, "Reviens sur ton lanceur")
			return
		end
		charging[player] = os.clock()
	end)
	listen("Release", nil, release)
	listen("Collect", "table", collect)
	game:GetService("RunService").Heartbeat:Connect(function()
		local now = workspace:GetServerTimeNow()
		for player, plan in flights do
			local elapsed = now - plan.start
			if not Data.get(player) or not rootOf(player) or player.Character ~= plan.character then
				flights[player] = nil
			elseif elapsed >= plan.total + 0.15 or elapsed - plan.state.time > 0.5 then
				step(player, plan, math.min(plan.total, elapsed - 0.15), plan.state.pos, plan.state.side)
			end
		end
	end)
end
function Launch.clear(player)
	held[player], lastJump[player] = nil, nil
	queue[player] = nil
	lastTap[player] = nil
	auto[player] = nil
	charging[player] = nil
	flights[player] = nil
end
return Launch
