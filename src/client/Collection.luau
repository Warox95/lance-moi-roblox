local shared = game.ReplicatedStorage.Shared
local items = require(shared.Config.Items).ById
local rarity = require(shared.Config.Rarities)
local values = require(shared:WaitForChild("Economy"))
local Ui = require(script.Parent.Ui)
local box, scale = Ui.box, UDim2.fromScale
local bonus = values.bonuses
local choices = {
	{ "force", "💪 Jambes", "+" .. bonus.force * 100 .. " % XP" },
	{ "magnet", "🧲 Aimant", "+" .. bonus.magnet .. " rayon" },
	{ "income", "💰 Socles", "+" .. bonus.income * 100 .. " % $" },
}

local function perks(parent, id, active, events)
	for i, spec in choices do
		local kind, name, gain = table.unpack(spec)
		local selected = active == kind
		local option = box(
			parent,
			selected and "TextLabel" or "TextButton",
			UDim2.new((i - 1) / 3, 4, 1, -60),
			UDim2.new(1 / 3, -8, 0, 56),
			selected and Ui.green or Ui.blue,
			(selected and "✓ " or "") .. name .. "\n" .. gain
		)
		if selected then
			option.UIStroke.Color = Ui.mint
		else
			option.Activated:Connect(function()
				events.Pet:FireServer(kind .. ":" .. id)
			end)
		end
	end
end

return function(p, ids, placed, row, events)
	local count, cap = values.count(p), values.capacity(p)
	local header = "🐾 Orbite " .. count .. "/" .. cap
	if cap == 1 then
		header ..= "  •  2e à " .. values.secondPetAt .. " % du Carnet"
	end
	box(row(40), "TextLabel", scale(0, 0), scale(1, 1), Ui.ink, header).TextColor3 = Ui.gold
	for id, kind in p.pets do
		local item = items[id]
		local line = row(140)
		Ui.portrait(line, item, true).Size = UDim2.fromOffset(70, 72)
		local name =
			box(line, "TextLabel", UDim2.fromOffset(68, 0), UDim2.new(1, -158, 0, 74), Ui.ink, item.name)
		name.BackgroundTransparency = 1
		name.TextColor3 = rarity[item.rarity].color
		local remove =
			box(line, "TextButton", UDim2.new(1, -90, 0, 12), UDim2.fromOffset(84, 48), Ui.red, "Retirer")
		remove.Activated:Connect(function()
			events.Pet:FireServer("off:" .. id)
		end)
		perks(line, id, kind, events)
	end
	local hint = if #ids == 0 then "🎒 Rapporte une créature en vol !" else "🎒 Tes créatures"
	box(row(40), "TextLabel", scale(0, 0), scale(1, 1), Ui.ink, hint).TextColor3 = Ui.mint
	local slot, rate = values.weakest(p)
	for _, id in ids do
		local item = items[id]
		local canEquip = count < cap and not placed[id] and not p.pets[id]
		local line = row(if canEquip then 192 else 102)
		local income = values.rate(id, p)
		local name = box(
			line,
			"TextLabel",
			UDim2.new(),
			UDim2.new(1, 0, 0, 46),
			Ui.ink,
			item.name
				.. " ×"
				.. p.inv[id]
				.. "  •  "
				.. item.rarity
				.. "  •  "
				.. string.format("%.1f $/s", income)
		)
		name.TextColor3 = rarity[item.rarity].color
		local delta = income - rate
		local enabled = not p.pets[id] and (not slot or delta > 0)
		local caption = if p.pets[id]
			then "En orbite"
			elseif not slot then "Poser"
			elseif delta > 0 then string.format("Remplacer #%d\n+%.1f $/s", slot, delta)
			else "Socles pleins"
		local duplicate = p.inv[id] > 1 or placed[id]
		local place = box(
			line,
			enabled and "TextButton" or "TextLabel",
			UDim2.fromOffset(4, 52),
			UDim2.new(duplicate and 0.56 or 1, -8, 0, 46),
			enabled and Ui.green or Ui.slate,
			caption
		)
		place.Name = "Poser"
		if enabled then
			place.Activated:Connect(function()
				events[slot and "Replace" or "Place"]:FireServer(id)
			end)
		end
		if duplicate then
			local sell = box(
				line,
				"TextButton",
				UDim2.new(0.56, 4, 0, 52),
				UDim2.new(0.44, -8, 0, 46),
				Ui.ink,
				"Vendre • " .. Ui.short(values.sellValue(id)) .. " $"
			)
			sell.TextColor3 = Ui.gold
			sell.Activated:Connect(function()
				events.Sell:FireServer(id)
			end)
		end
		if canEquip then
			local equip = box(
				line,
				"TextLabel",
				UDim2.fromOffset(0, 102),
				UDim2.new(1, 0, 0, 28),
				Ui.ink,
				"Équiper • Choisis un bonus"
			)
			equip.BackgroundTransparency = 1
			perks(line, id, nil, events)
		end
	end
end
