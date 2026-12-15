local shared = game.ReplicatedStorage.Shared
local values = require(shared.Economy)
local layers = require(shared.Config.Layers)
local rewards = require(shared.Config.Rewards)
local Drops = require(script.Parent.Drops)
local Loot = require(shared.Loot)
local analytics = game:GetService("AnalyticsService")
local codes = { DECOLLAGE = 300 }
local Progress = {}
local steps = { "Arrivée", "Lancer", "Capsule", "Pose", "Amélioration", "Aurore" }
function Progress.step(player, p, i)
	local key = tostring(i)
	if p.steps[key] then
		return
	end
	p.steps[key] = true
	pcall(function()
		analytics:LogOnboardingFunnelStepEvent(player, i, steps[i])
	end)
end
function Progress.money(player, p, amount, reason)
	if amount == 0 then
		return
	end
	p.cash += amount
	pcall(function()
		analytics:LogEconomyEvent(
			player,
			if amount > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink,
			"Cash",
			math.abs(amount),
			p.cash,
			Enum.AnalyticsEconomyTransactionType.Gameplay.Name,
			reason
		)
	end)
end
function Progress.resetDay(p)
	local day = math.floor(os.time() / 86400)
	if p.questDay == day then
		return false
	end
	p.questDay = day
	p.quests = { 0, 0, 0 }
	return true
end
local function objective(p, index)
	local spec = rewards.quests[index]
	local shift = (p.questDay + index) % 3
	return spec.goal + (if index == 3 then shift - 1 else shift)
end
function Progress.goals(p)
	return { objective(p, 1), objective(p, 2), objective(p, 3) }
end
function Progress.advance(events, player, p, index, layer)
	Progress.resetDay(p)
	local goal = objective(p, index)
	if p.quests[index] >= goal then
		return
	end
	p.quests[index] = math.min(goal, layer or p.quests[index] + 1)
	if p.quests[index] == goal then
		local amount = rewards.quests[index].cash
		Progress.money(player, p, amount, "Quest")
		events.Toast:FireClient(player, "Quête réussie • +" .. amount .. " $")
	end
end
function Progress.join(player, p)
	Progress.step(player, p, 1)
	Progress.resetDay(p)
	local income = 0
	for _, id in p.placed do
		income += values.rate(id, p)
	end
	local amount = if p.lastSeen > 0
		then math.floor(income * 0.5 * math.clamp(os.time() - p.lastSeen, 0, 7200))
		else 0
	Progress.money(player, p, amount, "Offline")
	return amount
end
function Progress.claim(events, player, p, action)
	Progress.resetDay(p)
	if action == "daily" then
		if p.day >= p.questDay then
			return
		end
		p.day = p.questDay
		p.streak = p.streak % 7 + 1
		Progress.money(player, p, rewards.daily[p.streak], "Daily")
		if p.streak == 7 then
			local best = 1
			for i, l in layers do
				if p.best >= l.startY then
					best = i
				end
			end
			Drops.show(events, player, Drops.grant(p, Loot.roll(best, values.luck(p), Random.new())), "Daily")
		end
		events.Toast:FireClient(player, "Jour " .. p.streak .. " • +" .. rewards.daily[p.streak] .. " $")
	elseif action == "jump" then
		if not p.moon then
			return
		end
		p.moon = false
		p.jumps += 1
		p.power, p.magnet, p.luck = 1, 0, 0
		Progress.money(player, p, -p.cash, "Quantum")
		events.Reward:FireClient(player, "jump")
	elseif action:sub(1, 5) == "book:" then
		local tier = rewards.book[tonumber(action:sub(6))]
		if not tier or p.book[tostring(tier.at)] or values.percent(p) < tier.at then
			return
		end
		p.book[tostring(tier.at)] = true
		Progress.money(player, p, tier.cash, "Book")
		events.Toast:FireClient(player, "Carnet " .. tier.at .. " % • +" .. tier.cash .. " $")
	elseif action:sub(1, 5) == "code:" then
		local code = action:sub(6):upper()
		if not codes[code] or p.codes[code] then
			events.Toast:FireClient(player, "Code inconnu ou déjà utilisé")
			return
		end
		p.codes[code] = true
		Progress.money(player, p, codes[code], "Code")
		events.Toast:FireClient(player, "+" .. codes[code] .. " $")
	else
		return
	end
	return true
end
return Progress
