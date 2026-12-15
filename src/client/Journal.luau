local shared = game.ReplicatedStorage.Shared
local config = shared.Config
local items = require(config.Items)
local rarity = require(config.Rarities)
local layers = require(config.Layers)
local rewards = require(config.Rewards)
local values = require(shared.Economy)
local loot = require(shared.Loot)
local scale = UDim2.fromScale
local ink = Color3.fromHex("101933")
local blue = Color3.fromHex("3655C6")
local mint = Color3.fromHex("52F6C1")
return function(menu, p, row, box, events)
	local function label(text)
		return box(row(), "TextLabel", scale(0, 0), scale(1, 1), ink, text)
	end
	if menu == "book" then
		for index, pool in items.ByLayer do
			local complete = values.complete(index, p.seen)
			local header =
				label(layers[index].name .. (complete and " • +10 % actif" or " • Complète pour +10 %"))
			header.TextColor3 = mint
			local total = 0
			for _, item in pool do
				total += loot.weight(rarity[item.rarity], p.luck)
			end
			local line
			for j, item in pool do
				local column = (j - 1) % 3
				if column == 0 then
					line = row()
				end
				local spec = rarity[item.rarity]
				local chance = 100 * loot.weight(spec, p.luck) / total
				local found = p.seen[item.id]
				local cell = box(
					line,
					"TextLabel",
					scale(column / 3, 0),
					scale(0.325, 1),
					ink,
					(found and item.name or "♟  ???") .. string.format("\n%.2f %%", chance)
				)
				cell.TextColor3 = found and spec.color or Color3.fromHex("8596B0")
			end
		end
		return
	end
	local claimed = p.day == p.questDay
	local day = if claimed then p.streak else p.streak % 7 + 1
	local daily = box(
		row(),
		"TextButton",
		scale(0, 0),
		scale(1, 1),
		claimed and ink or blue,
		"Jour "
			.. day
			.. "/7 • "
			.. rewards.daily[day]
			.. " $"
			.. (day == 7 and " + capsule" or "")
			.. (claimed and " ✓" or " • Récupérer")
	)
	daily.Activated:Connect(function()
		if not claimed then
			events.Reward:FireServer("daily")
		end
	end)
	label("Quêtes • Minuit UTC • Récompenses automatiques").TextColor3 = mint
	for i, q in rewards.quests do
		local goal = p.goals[i]
		local text = if i == 3
			then q.name .. " " .. layers[goal].name
			else q.name .. " " .. p.quests[i] .. "/" .. goal
		label(text .. " • +" .. q.cash .. " $" .. (p.quests[i] >= goal and " ✓" or ""))
	end
	local line = row()
	local input = box(line, "TextBox", scale(0, 0), scale(0.64, 1), ink, "")
	input.PlaceholderText = "Code de lancement"
	local apply = box(line, "TextButton", scale(0.66, 0), scale(0.34, 1), blue, "Valider")
	apply.Activated:Connect(function()
		events.Reward:FireServer("code:" .. input.Text)
		input.Text = ""
	end)
	label(
		"Sauts quantiques • "
			.. p.jumps
			.. " • +"
			.. 25 * p.jumps
			.. "% de revenus et de force par tap\nRetour à zéro pour argent, Puissance, Aimant et Chance"
	)
	local jump = box(
		row(),
		"TextButton",
		scale(0, 0),
		scale(1, 1),
		p.moon and blue or ink,
		p.moon and "Saut quantique • +25 %" or "Atteins la Lune pour sauter"
	)
	local confirm = false
	jump.Activated:Connect(function()
		if not p.moon then
			return
		end
		if confirm then
			events.Reward:FireServer("jump")
		else
			confirm = true
			jump.Text = "Confirmer la remise à zéro"
		end
	end)
end
