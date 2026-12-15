local Shop = require(script.Parent.Shop)
local shared = game:GetService("ReplicatedStorage").Shared
local values = require(shared.Economy)
local Boosts = require(shared.Boosts)
local upgrades = require(shared.Config.Upgrades)
local items = require(shared.Config.Items)
local Progress = require(script.Parent.Progress)
local offline = setmetatable({}, { __mode = "k" })
local Data = require(script.Parent.PlayerData)
local Plots = require(script.Parent.Plots)
local Economy = {}
local remotes
function Economy.push(player, redraw)
	local p = Data.get(player)
	if not p then
		return
	end
	if redraw then
		Plots.refresh(player, p)
	end
	local pets = {}
	for id in p.pets do
		table.insert(pets, id)
	end
	table.sort(pets)
	player:SetAttribute("Orbit", table.concat(pets, ","))
	local stats = player.leaderstats
	stats.Argent.Value = math.floor(p.cash)
	stats.Record.Value = math.floor(p.best * 10)
	-- Les indices numériques discontinus ne traversent pas toujours les RemoteEvents.
	local state = table.clone(p)
	state.offline = offline[player]
	state.goals = Progress.goals()
	state.giftAt = Progress.giftAt(player)
	state.placed = {}
	for slot, id in p.placed do
		state.placed[tostring(slot)] = id
	end
	remotes.State:FireClient(player, state, Plots.origin(player))
end
function Economy.join(player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Argent", "Record" } do
		local stat = Instance.new("IntValue")
		stat.Name = name
		stat.Parent = stats
	end
	stats.Parent = player
	offline[player] = Progress.join(player, Data.get(player))
	Economy.push(player, true)
end
local function take(p, id)
	p.inv[id] -= 1
	if p.inv[id] == 0 then
		p.inv[id] = nil
	end
end
function Economy.unplace(player, slot)
	local p = Data.get(player)
	if not p or type(slot) ~= "number" or slot % 1 ~= 0 or slot < 1 or slot > p.slots then
		return
	end
	local id = p.placed[slot]
	if not id then
		return
	end
	p.placed[slot] = nil
	p.inv[id] = (p.inv[id] or 0) + 1
	Economy.push(player, true)
end
function Economy.start(events, listen)
	remotes = events
	listen("Unplace", "number", Economy.unplace)
	listen("Choose", "string", function(player, id)
		local p = Data.get(player)
		if not items.ById[id] or p.seen[id] then
			return
		end
		local key = tostring(items.ById[id].layer)
		if (p.dust[key] or 0) < 10 then
			return
		end
		p.dust[key] -= 10
		local drops = require(script.Parent.Drops)
		drops.show(events, player, drops.grant(p, id), "Choix")
		Economy.push(player, true)
	end)
	listen("Pet", "string", function(player, action)
		local p = Data.get(player)
		local kind, id = action:match("^(%a+):(.+)$")
		if not id or not items.ById[id] then
			return
		end
		if kind == "off" and p.pets[id] then
			p.pets[id] = nil
			p.inv[id] = (p.inv[id] or 0) + 1
		elseif (kind == "force" or kind == "magnet" or kind == "income") and p.inv[id] and not p.pets[id] then
			local n = 0
			for _ in p.pets do
				n += 1
			end
			if n >= values.capacity(p) then
				return
			end
			take(p, id)
			p.pets[id] = kind
		else
			return
		end
		Economy.push(player, true)
	end)
	listen("Replace", "string", function(player, id)
		local p = Data.get(player)
		if not p.inv[id] then
			return
		end
		local slot, rate = values.weakest(p)
		if not slot or values.rate(id, p) <= rate then
			return
		end
		local old = p.placed[slot]
		take(p, id)
		p.inv[old] = (p.inv[old] or 0) + 1
		p.placed[slot] = id
		Economy.push(player, true)
	end)
	listen("Place", "string", function(player, id)
		local p = Data.get(player)
		if not p or not items.ById[id] or (p.inv[id] or 0) < 1 then
			return
		end
		for i = 1, p.slots do
			if not p.placed[i] then
				take(p, id)
				p.placed[i] = id
				Progress.step(player, p, 4)
				Economy.push(player, true)
				return
			end
		end
		events.Toast:FireClient(player, "Socles pleins !")
	end)
	listen("Sell", "string", function(player, id)
		local p = Data.get(player)
		if not p or not items.ById[id] or (p.inv[id] or 0) < 1 then
			return
		end
		if p.inv[id] < 2 then
			local duplicate = false
			for _, placed in p.placed do
				if placed == id then
					duplicate = true
					break
				end
			end
			if not duplicate then
				return
			end
		end
		take(p, id)
		Progress.money(player, p, values.sellValue(id), "Sell")
		Economy.push(player)
	end)
	listen("Upgrade", "string", function(player, kind)
		local p = Data.get(player)
		local spec = upgrades[kind]
		if not p or not spec or p[kind] >= spec.max then
			return
		end
		local cost = spec.cost(p[kind])
		if not (cost > 0 and p.cash >= cost and p.cash < math.huge) then
			events.Toast:FireClient(player, "Pas assez d'argent")
			return
		end
		Progress.money(player, p, -cost, kind)
		Progress.step(player, p, 5)
		p[kind] += 1
		events.Effect:FireClient(player, "purchase")
		Economy.push(player, kind == "slots")
	end)
	task.spawn(function()
		while true do
			task.wait(1)
			for _, player in game:GetService("Players"):GetPlayers() do
				local p = Data.get(player)
				local changed = p and Progress.resetDay(p)
				if p and (changed or next(p.placed)) then
					local total = 0
					-- Le « +X » au-dessus du socle montre le gain réel (pass x2 et boost x2 Argent compris).
					local shown = (Shop.has(player, "cash2") and 2 or 1) * Boosts.mult(p, "cash")
					for slot, id in p.placed do
						local amount = values.rate(id, p)
						total += amount
						events.Effect:FireClient(
							player,
							"income",
							amount * shown,
							Plots.position(player, slot)
						)
					end
					if Shop.has(player, "cash2") then
						total *= 2
					end
					Progress.money(player, p, total, "Pedestals")
					Economy.push(player)
				end
			end
		end
	end)
end
return Economy
