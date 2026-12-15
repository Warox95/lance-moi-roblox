local shared = game.ReplicatedStorage.Shared
local values = require(shared.Economy)
local layers = require(shared.Config.Layers)
local rewards = require(shared.Config.Rewards)
local Drops = require(script.Parent.Drops)
local Boosts = require(shared.Boosts)
-- Revenus de jeu doublés par le boost « x2 Argent » (pas les récompenses fixes).
local boosted = { Orbs = true, Fragment = true, Pedestals = true }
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
	if amount > 0 and boosted[reason] then
		amount *= Boosts.mult(p, "cash")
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
function Progress.goals()
	return { rewards.quests[1].goal, rewards.quests[2].goal, rewards.quests[3].goal }
end
function Progress.advance(events, player, p, index)
	Progress.resetDay(p)
	local spec = rewards.quests[index]
	if p.quests[index] >= spec.goal then
		return
	end
	p.quests[index] = math.min(spec.goal, p.quests[index] + 1)
	if p.quests[index] == spec.goal then
		Progress.money(player, p, spec.cash, "Quest")
		Boosts.add(p, "cash", 1)
		events.Toast:FireClient(
			player,
			"Mission réussie • " .. spec.name .. " • +" .. spec.cash .. " $ • 💰 x2 Argent 5 min !"
		)
		events.Effect:FireClient(player, "purchase")
	end
end
-- Heure (serveur) où le cadeau de présence devient réclamable pour cette session.
local joined = setmetatable({}, { __mode = "k" })
function Progress.giftAt(player)
	return (joined[player] or os.time()) + rewards.giftSeconds
end
local function capsule(events, player, p, kind)
	local best = 1
	for i, l in layers do
		if p.best >= l.startY then
			best = i
		end
	end
	Drops.show(events, player, Drops.roll(p, best, Random.new()), kind)
end
function Progress.join(player, p)
	joined[player] = os.time()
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
			capsule(events, player, p, "Daily")
		end
		events.Toast:FireClient(player, "Jour " .. p.streak .. " • +" .. rewards.daily[p.streak] .. " $")
	elseif action == "gift" then
		if p.giftDay >= p.questDay or os.time() < Progress.giftAt(player) then
			return
		end
		p.giftDay = p.questDay
		capsule(events, player, p, "Cadeau")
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
		Boosts.add(p, "cash", 1)
		Boosts.add(p, "luck", 1)
		events.Toast:FireClient(
			player,
			"Carnet " .. tier.at .. " % • +" .. tier.cash .. " $ • 💰 x2 Argent + 🍀 x2 Chance !"
		)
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
