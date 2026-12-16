local shared = game.ReplicatedStorage.Shared
local config = shared.Config
local items = require(config.Items)
local rarity = require(config.Rarities)
local layers = require(config.Layers)
local rewards = require(config.Rewards)
local values = require(shared.Economy)
local TweenService = game:GetService("TweenService")
local scale = UDim2.fromScale
local Ui = require(script.Parent.Ui)
local ink, blue, mint = Ui.ink, Ui.green, Ui.mint
local page = 1 -- page du Carnet, gardée d'une ouverture à l'autre

return function(menu, p, row, box, events)
	local function label(text, height)
		return box(row(height), "TextLabel", scale(0, 0), scale(1, 1), ink, text)
	end
	if menu == "book" then
		-- Total : barre violette qui se remplit.
		local percent = values.percent(p)
		local top = row(44)
		local fill = box(top, "Frame", scale(0, 0), scale(percent / 100, 1), Ui.purple)
		fill.Visible = percent > 0
		local total = box(
			top,
			"TextLabel",
			scale(0, 0),
			scale(1, 1),
			ink,
			"📖 Total " .. percent .. " % • Chance +" .. (values.luck(p) - p.luck)
		)
		total.BackgroundTransparency = 1
		total.ZIndex = 2
		-- Paliers : vert qui pulse = à réclamer, gris = réclamé, sombre = pas encore atteint.
		local unlocked = values.capacity(p) == 2
		local reward = label(
			if unlocked
				then "✓ 2e compagnon gagné !"
				else "🐾 2e compagnon à " .. values.secondPetAt .. " %",
			40
		)
		reward.TextColor3 = if unlocked then mint else Ui.gold
		local tiers = row()
		tiers.BackgroundTransparency = 1
		for i, tier in rewards.book do
			local claimed = p.book[tostring(tier.at)]
			local ready = not claimed and percent >= tier.at
			local button = box(
				tiers,
				ready and "TextButton" or "TextLabel",
				scale((i - 1) / 4, 0),
				scale(0.24, 1),
				claimed and Ui.slate or ready and Ui.green or ink,
				tier.at .. " %\n" .. (claimed and "✓" or Ui.short(tier.cash) .. " $")
			)
			button.TextColor3 = claimed and mint or ready and Color3.new(1, 1, 1) or Ui.gold
			if ready then
				TweenService:Create(
					button.UIStroke,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut, -1, true),
					{ Thickness = 7, Color = Ui.gold }
				):Play()
				button.Activated:Connect(function()
					events.Reward:FireServer("book:" .. i)
				end)
			end
		end
		-- Une page par planète, flèches pour tourner.
		local nav = row(52)
		nav.BackgroundTransparency = 1
		local back = box(nav, "TextButton", scale(0, 0), scale(0.18, 1), Ui.blue, "◀")
		local name = box(nav, "TextLabel", scale(0.2, 0), scale(0.6, 1), ink, "")
		local forward = box(nav, "TextButton", scale(0.82, 0), scale(0.18, 1), Ui.blue, "▶")
		local grid = row(292)
		local padding = Instance.new("UIPadding")
		for _, side in { "Left", "Right", "Top", "Bottom" } do
			padding["Padding" .. side] = UDim.new(0, 8)
		end
		padding.Parent = grid
		local layout = Instance.new("UIGridLayout")
		local function resize()
			local cols = if grid.AbsoluteSize.X < 385 then 3 else 4
			grid.Size = UDim2.new(1, -8, 0, if cols == 3 then 412 else 290)
			layout.CellSize = UDim2.new(1 / cols, -8, 0, 124)
			layout.CellPadding = UDim2.fromOffset(8, 8)
		end
		grid:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		resize()
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = grid
		local footer = label("", 74)
		local function show()
			for _, child in grid:GetChildren() do
				if child:IsA("GuiObject") then
					child:Destroy()
				end
			end
			local pool, dust = items.ByLayer[page], p.dust[tostring(page)] or 0
			local found = 0
			for _, item in pool do
				found += p.seen[item.id] and 1 or 0
			end
			name.Text = layers[page].name
				.. "\n"
				.. math.floor(100 * found / #pool)
				.. " % • "
				.. found
				.. "/"
				.. #pool
			name.TextColor3 = layers[page].accent
			for j, item in pool do
				local spec, seen = rarity[item.rarity], p.seen[item.id]
				local choice = not seen and dust >= 10
				local cell = box(
					grid,
					choice and "TextButton" or "Frame",
					scale(0, 0),
					scale(0, 0),
					seen and ink or Ui.slate:Lerp(Color3.new(1, 1, 1), 0.25),
					choice and ""
				)
				cell.LayoutOrder = j
				cell.UIStroke.Color = seen and spec.color or Ui.slate
				Ui.portrait(cell, item, seen).Size = scale(1, 0.62)
				local caption = box(
					cell,
					"TextLabel",
					scale(0, 0.62),
					scale(1, 0.38),
					ink,
					seen and item.name or choice and "Choisir" or "???"
				)
				caption.BackgroundTransparency = 1
				caption.TextColor3 = seen and spec.color or choice and Ui.gold or Color3.fromHex("D2E0FF")
				if choice then
					cell.Activated:Connect(function()
						events.Choose:FireServer(item.id)
					end)
				end
			end
			footer.Text = (
				values.complete(page, p.seen) and "✓ Planète complète • +10 % revenus"
				or "Planète complète = +10 % revenus"
			)
				.. "\nPoussière "
				.. dust
				.. "/10 → choisis une créature"
		end
		back.Activated:Connect(function()
			page = (page - 2) % #layers + 1
			show()
		end)
		forward.Activated:Connect(function()
			page = page % #layers + 1
			show()
		end)
		show()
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
	-- Cadeau de présence : compte à rebours, puis gros bouton rose.
	local gift = box(row(), "TextButton", scale(0, 0), scale(1, 1), ink, "")
	task.spawn(function()
		while gift.Parent do
			local left = math.ceil(p.giftAt - workspace:GetServerTimeNow())
			gift.BackgroundColor3 = if p.giftDay < p.questDay and left <= 0 then Ui.pink else ink
			gift.Text = if p.giftDay >= p.questDay
				then "🎁 Cadeau du jour ✓ • Reviens demain"
				elseif left > 0 then string.format("🎁 Cadeau dans %d:%02d", left // 60, left % 60)
				else "🎁 Cadeau de présence • Ouvrir !"
			task.wait(0.5)
		end
	end)
	gift.Activated:Connect(function()
		events.Reward:FireServer("gift")
	end)
	label("Missions du jour • Minuit UTC", 44).TextColor3 = mint
	for i, q in rewards.quests do
		local goal = p.goals[i]
		local done = p.quests[i] >= goal
		local line = label(
			q.icon
				.. " "
				.. q.name
				.. " "
				.. math.min(p.quests[i], goal)
				.. "/"
				.. goal
				.. " • +"
				.. q.cash
				.. " $"
		)
		if done then
			line.Text ..= " ✓"
			line.BackgroundColor3 = Ui.green
		end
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
		string.format(
			"Saut %d → %d • Jambes et socles\n+%d %% → +%d %%",
			p.jumps,
			p.jumps + 1,
			25 * p.jumps,
			25 * (p.jumps + 1)
		)
	)
	label(
		string.format(
			"Argent → 0 $ • Puissance %d → 1\nAimant %d → 0 • Chance %d → 0",
			p.power,
			p.magnet,
			p.luck
		)
	)
	label(
		"Tu gardes tes jambes, ton équipement, le Carnet, la poussière, tes compagnons, ton sac et tes socles",
		86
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
