local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Layers = require(Config:WaitForChild("Layers"))
local Items = require(Config:WaitForChild("Items"))
local Rarities = require(Config:WaitForChild("Rarities"))
local Upgrades = require(Config:WaitForChild("Upgrades"))
local Economy = require(Shared:WaitForChild("Economy"))
local Flight = require(Shared:WaitForChild("Flight"))
local Boosts = require(Shared:WaitForChild("Boosts"))

local fx = require(script.Parent.Effects)
local journal = require(script.Parent:WaitForChild("Journal"))
local text = require(Config.Text)
local Gear = require(Config.Gear)
local BookTiers = require(Config.Rewards).book
local Ui = require(script.Parent.Ui)
local Hud = {}
local ink, slate, blue, mint, gold = Ui.ink, Ui.slate, Ui.blue, Ui.mint, Ui.gold
local white = Color3.new(1, 1, 1)
local offset, scale = UDim2.fromOffset, UDim2.fromScale
local box, center, flash = Ui.box, Ui.center, Ui.flash
-- Chaque panneau prend la couleur de son bouton rond.
local tints = { collection = Ui.orange, upgrades = Ui.green, book = Ui.purple, rewards = blue }
local icons = { power = "⚡", magnet = "🧲", luck = "🍀", slots = "🏛️" }

function Hud.start(remotes)
	fx.start(remotes)
	local api = {}
	local charging
	local player = Players.LocalPlayer
	local input = game:GetService("UserInputService")
	local keyF = if input.TouchEnabled and not input.KeyboardEnabled then "" else "  [F]"
	local screen = Instance.new("ScreenGui")
	screen.Name = "LanceMoi"
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ResetOnSpawn = false
	screen.Parent = player:WaitForChild("PlayerGui")
	fx.sound("music")
	-- Messages passagers (toasts, nouvelles du serveur) empilés sous l'objectif : jamais l'un sur l'autre.
	local messages = Instance.new("Frame")
	messages.Name = "Messages"
	messages.AnchorPoint = Vector2.new(0.5, 0)
	messages.BackgroundTransparency = 1
	messages.Position = UDim2.new(0.5, 0, 0, 188)
	messages.Size = UDim2.new(0.62, 0, 0, 84)
	messages.ZIndex = 9
	local stack = Instance.new("UIListLayout")
	stack.Padding = UDim.new(0, 6)
	stack.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stack.SortOrder = Enum.SortOrder.LayoutOrder
	stack.Parent = messages
	messages.Parent = screen
	require(script.Parent:WaitForChild("Reveal"))(screen, remotes, messages)
	local state, held, menu
	local flying = false
	-- Compteurs en haut au centre (loin de la liste des joueurs en haut à droite), infos accrochées dessous.
	local cash = Ui.counter(screen, UDim2.new(0.5, -92, 0, 30), "💰", gold)
	local altitude = Ui.counter(screen, UDim2.new(0.5, 92, 0, 30), "⚡", mint)
	local income = Ui.chip(cash.Parent, UDim2.new(0.5, 14, 1, 12), offset(128, 28), gold)
	local nextLayer = Ui.chip(altitude.Parent, UDim2.new(0.5, 14, 1, 12), offset(190, 28), mint)
	-- En vol : compteur de chance 🍀 en haut au centre (« 2,40X »), qui pop et grossit à chaque trèfle.
	local luck = Ui.counter(screen, UDim2.new(0.5, 0, 0, 42), "🍀", Ui.green)
	local luckScale = Instance.new("UIScale")
	luckScale.Parent = luck.Parent
	luck.Parent.Visible = false
	local function cashMult()
		return state and Boosts.mult(state, "cash", workspace:GetServerTimeNow()) or 1
	end
	-- Sous les compteurs : boosts actifs (gagnés en jouant) de part et d'autre de la jauge de groupe.
	local strip = Instance.new("Frame")
	strip.AnchorPoint = Vector2.new(0.5, 0.5)
	strip.BackgroundTransparency = 1
	strip.Position = UDim2.new(0.5, 0, 0, 102)
	strip.Size = offset(540, 32)
	local stripLayout = Instance.new("UIListLayout")
	stripLayout.FillDirection = Enum.FillDirection.Horizontal
	stripLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	stripLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
	stripLayout.Padding = UDim.new(0, 10)
	stripLayout.Parent = strip
	strip.Parent = screen
	local group, groupFill, groupText = Ui.bar(strip, UDim2.new(), offset(196, 28), blue)
	group.AnchorPoint = Vector2.zero
	group.LayoutOrder = 2
	local badges = {}
	for kind in Boosts.kinds do
		local badge = Ui.chip(strip, UDim2.new(), offset(132, 32), white)
		badge.AnchorPoint = Vector2.zero
		badge.BackgroundColor3 = kind == "luck" and Ui.green or Ui.orange
		badge.LayoutOrder = kind == "luck" and 1 or 3
		badge.Visible = false
		badges[kind] = badge
	end
	local function refreshBoosts()
		for kind, badge in badges do
			local spec = Boosts.kinds[kind]
			local left = state and math.ceil(Boosts.left(state, kind, workspace:GetServerTimeNow())) or 0
			badge.Visible = left > 0
			badge.Text = string.format("%s x%d • %d:%02d", spec.icon, spec.mult, left // 60, left % 60)
		end
	end
	task.spawn(function()
		while screen.Parent do
			refreshBoosts()
			local left = math.ceil((workspace:GetAttribute("RainUntil") or 0) - workspace:GetServerTimeNow())
			if left > 0 then
				local x = math.random(6, 94) / 100
				local capsule = box(screen, "Frame", scale(x, -0.05), offset(13, 22), mint)
				capsule.Rotation = 20
				box(capsule, "Frame", scale(0, 0.42), scale(1, 0.16), gold)
				fx.tween(
					capsule,
					1.5,
					{ Position = scale(x - 0.05, 1.05), Rotation = 140 },
					Enum.EasingStyle.Linear
				)
				game:GetService("Debris"):AddItem(capsule, 1.6)
			end
			local gauge = workspace:GetAttribute("GroupGauge") or 0
			groupText.Text = if left > 0
				then "🌧️ Pluie ! " .. left .. " s"
				else "👥 Groupe " .. gauge .. "/100"
			groupFill.BackgroundColor3 = if left > 0 then gold else blue
			groupFill.Size = scale(math.clamp(if left > 0 then left / 60 else gauge / 100, 0, 1), 1)
			task.wait(0.5)
		end
	end)
	-- Gros boutons ronds à gauche (la Boutique s'y ajoute depuis ShopUi).
	local column = Ui.column(screen)
	local collection = Ui.menuButton(column, 1, Ui.orange, "🎒", "Collection")
	local upgrades = Ui.menuButton(column, 2, Ui.green, "⬆️", "Améliorer")
	local book = Ui.menuButton(column, 3, Ui.purple, "📖", "Carnet")
	local rewards = Ui.menuButton(column, 4, blue, "🎁", "Objectifs")
	-- Bouton Objectifs : rose « Cadeau ! » et pastille dès qu'un cadeau (série ou présence) attend.
	local giftReady = false
	local function refreshGift()
		if not state then
			return
		end
		local left = math.ceil(state.giftAt - workspace:GetServerTimeNow())
		local presence = state.giftDay < state.questDay
		local ready = state.day < state.questDay or (presence and left <= 0)
		rewards.Caption.Text = if ready
			then "Cadeau !"
			elseif presence then string.format("%d:%02d", left // 60, left % 60)
			else "Objectifs"
		rewards.BackgroundColor3 = if ready then Ui.pink else blue
		Ui.alert(rewards, ready)
		if ready and not giftReady then
			Ui.popup(rewards, "🎁", Ui.pink)
		end
		giftReady = ready
	end
	task.spawn(function()
		while screen.Parent do
			refreshGift()
			task.wait(1)
		end
	end)
	-- Échelle des couches, visible seulement en vol (à gauche, la colonne de boutons est alors cachée).
	local rail = box(screen, "Frame", offset(18, 76), UDim2.new(0, 14, 1, -120), ink)
	rail.Visible = false
	local railMax = Instance.new("UISizeConstraint")
	railMax.MaxSize = Vector2.new(14, 440)
	railMax.Parent = rail
	local function fraction(y)
		local i = require(Shared.Course).layer(y)
		local start = Layers[i].startY
		local span = Layers[i + 1] and Layers[i + 1].startY - start or 5000
		return (i - 1 + math.clamp((y - start) / span, 0, 1)) / #Layers
	end
	local marker = center(box(rail, "Frame", scale(0.5, 1), offset(26, 14), gold))
	marker.UICorner.CornerRadius = UDim.new(0.5, 0)
	marker.ZIndex = 2
	for i, layer in ipairs(Layers) do
		box(rail, "Frame", scale(0, 1 - i / #Layers), scale(1, 1 / #Layers), layer.accent).UIStroke.Enabled =
			false
		local tick = center(
			box(
				rail,
				"TextLabel",
				UDim2.new(0, 78, 1 - (i - 0.5) / #Layers, 0),
				UDim2.new(0, 124, 1 / #Layers, -4),
				ink,
				layer.name
			)
		)
		tick.BackgroundTransparency = 0.16
		tick.TextColor3 = layer.accent
		tick.TextWrapped = true
	end
	-- En vol : compteur ⚡ en haut à gauche (couleur de la planète), nom de la couche + barre sous la chance.
	local bigScale = Instance.new("UIScale")
	bigScale.Parent = altitude.Parent
	local zoneBar, zoneFill, zoneName = Ui.bar(screen, UDim2.new(0.5, 0, 0, 104), offset(280, 32), mint)
	zoneName.UITextSizeConstraint.MaxTextSize = 24
	zoneBar.Visible = false
	local zoneIndex
	-- Au sol, le compteur ⚡ montre la puissance du prochain lancer ; en vol, la puissance atteinte.
	local groundPower = 0
	function api.forecast(value)
		value = math.floor(value * 10)
		if value > groundPower and groundPower > 0 and not flying then
			Ui.popup(altitude, "+" .. Ui.short(value - groundPower) .. " ⚡", mint)
		end
		groundPower = value
		if not flying then
			Ui.roll(altitude, value)
		end
	end
	function api.altitude(y)
		Ui.roll(altitude, if flying or y > 0 then y * 10 else groundPower, "", true)
		local i = 1
		while Layers[i + 1] and Layers[i + 1].startY <= y do
			i += 1
		end
		local following = Layers[i + 1]
		nextLayer.Text = if following
			then "🎯 " .. following.name .. " " .. Ui.short(math.ceil((following.startY - y) * 10)) .. " ⚡"
			else "🏆 " .. Layers[i].name
		marker.Position = scale(0.5, 1 - fraction(y))
		if flying then
			local layer = Layers[i]
			local span = following and following.startY - layer.startY or 5000
			zoneFill.Size = scale(math.clamp((y - layer.startY) / span, 0.04, 1), 1)
			if i ~= zoneIndex then
				zoneIndex = i
				zoneName.Text = layer.name
				zoneFill.BackgroundColor3 = layer.accent
				altitude.TextColor3 = layer.accent
				if i > 1 then
					Ui.popup(zoneBar, "🚀 " .. layer.name, layer.accent)
				end
			end
		end
	end
	api.altitude(0)

	-- Commandes en bas au centre (loin du saut tactile en bas à droite), réduites sur les écrans bas.
	local controls = box(screen, "Frame", UDim2.new(0.5, 0, 1, -10), UDim2.new(0.62, 0, 0, 152), ink)
	controls.AnchorPoint = Vector2.new(0.5, 1)
	controls.BackgroundTransparency = 1
	local cap = Instance.new("UISizeConstraint")
	cap.MaxSize = Vector2.new(360, 152)
	cap.Parent = controls
	Ui.fit(controls, 430)
	local hint = box(controls, "TextLabel", offset(0, 34), UDim2.new(1, 0, 0, 30), ink, "Chargement…")
	hint.UICorner.CornerRadius = UDim.new(0.5, 0)
	local gauge = center(box(controls, "Frame", UDim2.new(0.5, 0, 0, 78), UDim2.new(0.9, 0, 0, 16), slate))
	gauge.UICorner.CornerRadius = UDim.new(0.5, 0)
	local zone = box(gauge, "Frame", scale(0.85, 0), scale(0.15, 1), gold)
	zone.UICorner.CornerRadius = UDim.new(0.5, 0)
	local glow = zone.UIStroke
	glow.Color = gold
	local needle = center(box(gauge, "Frame", scale(0, 0.5), offset(8, 28), white))
	needle.UICorner.CornerRadius = UDim.new(0.5, 0)
	local launch = box(
		controls,
		"TextButton",
		offset(0, 94),
		UDim2.new(0.49, 0, 0, 58),
		mint,
		"🚀 " .. text.btn_launch[1] .. keyF
	)
	launch.UICorner.CornerRadius = UDim.new(0, 18)
	launch.UITextSizeConstraint.MaxTextSize = 26
	local training = require(script.Parent:WaitForChild("Training"))(screen, controls, remotes, api)
	local guide
	local panel, title, close = Ui.window(screen, scale(0.5, 0.54), scale(0.94, 0.84), "", blue)
	panel.ZIndex = 4
	local bounds = Instance.new("UISizeConstraint")
	bounds.MaxSize = Vector2.new(500, 520)
	bounds.Parent = panel
	local list = box(panel, "ScrollingFrame", offset(10, 34), UDim2.new(1, -20, 1, -44), ink)
	list.BackgroundTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = scale(0, 0)
	list.ScrollBarThickness = 6
	list.ScrollBarImageColor3 = gold
	-- Marge intérieure : les contours épais des lignes ne sont pas rognés par le défilement.
	local inner = Instance.new("UIPadding")
	inner.PaddingLeft = UDim.new(0, 4)
	inner.PaddingRight = UDim.new(0, 10)
	inner.PaddingTop = UDim.new(0, 6)
	inner.PaddingBottom = UDim.new(0, 6)
	inner.Parent = list
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local toast = box(messages, "TextLabel", UDim2.new(), UDim2.new(1, 0, 0, 38), ink, "")
	toast.LayoutOrder = 1
	toast.UICorner.CornerRadius = UDim.new(0.5, 0)
	toast.UITextSizeConstraint.MaxTextSize = 26
	local narrow = Instance.new("UISizeConstraint")
	narrow.MaxSize = Vector2.new(520, 38)
	narrow.Parent = toast
	toast.Visible = false
	-- Bannière (PARFAIT !, rang, couche) : à la place de l'objectif du tutoriel, qu'elle recouvre un instant.
	local banner = center(box(screen, "TextLabel", UDim2.new(0.5, 0, 0, 152), offset(380, 56), ink, ""))
	banner.UICorner.CornerRadius = UDim.new(0.5, 0)
	banner.UIStroke.Thickness = 4
	banner.UITextSizeConstraint.MaxTextSize = 36
	banner.ZIndex = 8
	banner.Visible = false
	local function shout(message, color, time)
		flash(banner, message, color, time)
		banner.UIStroke.Color = color
	end
	function api.toast(message, color)
		flash(toast, message, color, 2.4)
	end
	function api.perfect()
		fx.sound("perfect")
		local wash = box(screen, "Frame", scale(0, 0), scale(1, 1), gold)
		wash.BackgroundTransparency = 0.5
		fx.tween(wash, 0.32, { BackgroundTransparency = 1 })
		game:GetService("Debris"):AddItem(wash, 0.35)
		shout(text.txt_perfect[1], gold, 1.35)
		Ui.pop(banner, 0.45)
	end
	function api.banner(message)
		shout(message, mint, 1.35)
	end
	remotes.Toast.OnClientEvent:Connect(api.toast)

	local lastKey
	local names = {
		power = text.panel_upgrade_power[1],
		magnet = text.panel_upgrade_magnet[1],
		luck = text.panel_upgrade_luck[1],
		slots = text.panel_upgrade_pedestals[1],
	}
	local powerButton, gearButton
	-- Boutons d'achat et leur prix : verts si on peut payer, gris sinon (recolorés à chaque profil reçu).
	local prices = {}
	local function previews()
		if menu ~= "upgrades" then
			return
		end
		for button, price in prices do
			button.BackgroundColor3 = if state.cash >= price then Ui.green else slate
		end
		local power, force = state.power, state.force
		if powerButton then
			powerButton.Text = string.format(
				"%s $ • +%.0f ⚡",
				Ui.short(Upgrades.power.cost(power)),
				10 * (Flight.apogee(power + 1, 1, force) - Flight.apogee(power, 1, force))
			)
		end
		if gearButton and Gear[state.gear + 1] then
			local current, better = Gear[state.gear], Gear[state.gear + 1]
			local function afterTen(gear)
				return 10 * Flight.apogee(power, 1, force + 10 * gear.gain * Economy.tap(state))
			end
			gearButton.Text = string.format(
				"%s ×%d • %s $\n+%.1f m en 10 flexions au sol",
				better.name,
				better.gain,
				Ui.short(better.cost),
				afterTen(better) - afterTen(current)
			)
		end
	end
	local function draw()
		if not menu or not state then
			return
		end
		local ids = {}
		for id, count in pairs(state.inv) do
			if count > 0 then
				table.insert(ids, id)
			end
		end
		table.sort(ids)
		local occupied, placed = 0, {}
		for _, id in pairs(state.placed) do
			occupied += 1
			placed[id] = true
		end
		title.Text = menu == "collection"
				and ("🎒 Collection • " .. occupied .. "/" .. state.slots .. " socles")
			or ("⬆️ Améliorer • " .. Ui.short(state.cash) .. " $")
		-- Ne pas remplacer un bouton sous le doigt à chaque tick de revenu.
		if menu == "book" then
			title.Text = "📖 " .. text.panel_collection_title[1]
		elseif menu == "rewards" then
			title.Text = "🎁 Objectifs • Codes"
		end
		local key = menu
			.. state.questDay
			.. "/"
			.. state.day
			.. "/"
			.. table.concat(state.quests, ",")
			.. state.giftDay
			.. tostring(state.moon)
			.. state.gear
			.. "/"
			.. state.jumps
			.. "/"
			.. state.power
			.. "/"
			.. state.magnet
			.. "/"
			.. state.luck
			.. "/"
			.. state.slots
			.. "/"
			.. occupied
		for _, id in ipairs(ids) do
			key ..= "/" .. id .. state.inv[id] .. tostring(placed[id])
		end
		for id, kind in state.pets do
			key ..= id .. kind
		end
		for layer, n in state.dust do
			key ..= "/" .. layer .. ":" .. n
		end
		for slot, id in state.placed do
			key ..= slot .. id
		end
		key ..= "/" .. Economy.percent(state)
		for at in state.book do
			key ..= "b" .. at
		end
		if key == lastKey then
			return
		end
		lastKey = key
		powerButton, gearButton = nil, nil
		table.clear(prices)
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local function row()
			return box(list, "Frame", offset(0, 0), UDim2.new(1, 0, 0, 58), slate)
		end
		if menu == "book" or menu == "rewards" then
			journal(menu, state, row, box, remotes)
		elseif menu == "collection" then
			local count = 0
			local bonuses = { force = "+10 % Force/tap", income = "+10 % revenu", magnet = "+2 rayon" }
			for id, kind in state.pets do
				count += 1
				local remove = box(
					row(),
					"TextButton",
					scale(0, 0),
					scale(1, 1),
					Ui.purple,
					"🪐 " .. Items.ById[id].name .. " • " .. bonuses[kind] .. " • Retirer"
				)
				remove.Activated:Connect(function()
					remotes.Pet:FireServer("off:" .. id)
				end)
			end
			local room = count < Economy.capacity(state)
			box(
				row(),
				"TextLabel",
				scale(0, 0),
				scale(1, 1),
				ink,
				"🪐 Orbite "
					.. count
					.. "/"
					.. Economy.capacity(state)
					.. " • 2e compagnon à 50 % du Carnet"
			)
			if #ids == 0 then
				box(row(), "TextLabel", scale(0, 0), scale(1, 1), slate, text.panel_collection_empty[1])
			end
			for _, id in ipairs(ids) do
				local item = Items.ById[id]
				local line = row()
				-- Liseré de la couleur de la rareté, comme les pets des jeux du top.
				line.UIStroke.Color = Rarities[item.rarity].color
				local name = box(
					line,
					"TextLabel",
					scale(0, 0),
					scale(0.53, 1),
					ink,
					item.name
						.. " ×"
						.. state.inv[id]
						.. "\n"
						.. item.rarity
						.. " • "
						.. string.format("%.1f $/s", Economy.rate(id, state))
				)
				name.BackgroundTransparency = 1
				name.TextColor3 = Rarities[item.rarity].color
				local place = box(line, "TextButton", scale(0.54, 0.1), scale(0.21, 0.8), Ui.green, "Poser")
				place.Name = "Poser"
				local slot, rate = Economy.weakest(state)
				local delta = Economy.rate(id, state) - rate
				if slot then
					place.Text = delta > 0 and string.format("Remplacer #%d\n+%.1f $/s", slot, delta)
						or "Plein"
					place.BackgroundColor3 = if delta > 0 then Ui.green else slate
				end
				place.Activated:Connect(function()
					if slot and delta <= 0 then
						return
					end
					remotes[slot and "Replace" or "Place"]:FireServer(id)
				end)
				if room and not state.pets[id] then
					local choices = row()
					choices.BackgroundTransparency = 1
					for i, kind in { "force", "magnet", "income" } do
						local button = box(
							choices,
							"TextButton",
							scale((i - 1) * 0.34, 0),
							scale(0.32, 1),
							Ui.purple,
							"🪐 Orbite\n" .. bonuses[kind]
						)
						button.Activated:Connect(function()
							remotes.Pet:FireServer(kind .. ":" .. id)
						end)
					end
				end
				if state.inv[id] > 1 or placed[id] then
					local sell = box(
						line,
						"TextButton",
						scale(0.76, 0.1),
						scale(0.23, 0.8),
						Ui.orange,
						"Vendre\n" .. Ui.short(Economy.sellValue(id)) .. " $"
					)
					sell.Activated:Connect(function()
						remotes.Sell:FireServer(id)
					end)
				end
			end
		else
			local equipment = Gear[state.gear]
			local nextGear = Gear[state.gear + 1]
			local lineGear = row()
			box(
				lineGear,
				"TextLabel",
				scale(0, 0),
				scale(0.44, 1),
				ink,
				"👟 " .. equipment.name .. " ×" .. equipment.gain
			).BackgroundTransparency =
				1
			if nextGear then
				local buyGear = box(lineGear, "TextButton", scale(0.45, 0.1), scale(0.54, 0.8), slate, "")
				gearButton = buyGear
				prices[buyGear] = nextGear.cost
				buyGear.Activated:Connect(function()
					remotes.Gear:FireServer()
				end)
			end
			if state.jumps > 0 then
				local auto = box(
					row(),
					"TextButton",
					scale(0, 0),
					scale(1, 1),
					api.auto and Ui.green or blue,
					api.auto and "🤖 Auto activé • Arrêter" or "🤖 Entraînement auto"
				)
				auto.Activated:Connect(function()
					api.auto = not api.auto
					auto.Text = api.auto and "🤖 Auto activé • Arrêter"
						or "🤖 Auto désactivé • Activer"
					auto.BackgroundColor3 = api.auto and Ui.green or blue
					remotes.Auto:FireServer(api.auto)
				end)
			end
			for _, kind in ipairs({ "power", "magnet", "luck", "slots" }) do
				local line = row()
				local level = state[kind]
				local data = Upgrades[kind]
				box(
					line,
					"TextLabel",
					scale(0, 0),
					scale(0.56, 1),
					ink,
					icons[kind] .. " " .. (names[kind]:gsub("{n}", tostring(level)))
				).BackgroundTransparency =
					1
				local full = level >= data.max
				local buy = box(
					line,
					"TextButton",
					scale(0.57, 0.1),
					scale(0.42, 0.8),
					full and ink or slate,
					full and text.panel_upgrade_max[1] or Ui.short(data.cost(level)) .. " $"
				)
				if kind == "power" and not full then
					powerButton = buy
				end
				if not full then
					prices[buy] = data.cost(level)
					buy.Activated:Connect(function()
						remotes.Upgrade:FireServer(kind)
					end)
				end
			end
		end
		previews()
	end
	local function open(which)
		if held or flying then
			return
		end
		lastKey = nil
		menu = which
		panel.Visible = menu ~= nil
		controls.Visible = not menu
		if menu then
			title.BackgroundColor3 = tints[menu]
		end
		list.CanvasPosition = Vector2.zero
		draw()
	end
	book.Activated:Connect(function()
		open("book")
	end)
	rewards.Activated:Connect(function()
		open("rewards")
	end)
	collection.Activated:Connect(function()
		open("collection")
	end)
	upgrades.Activated:Connect(function()
		open("upgrades")
	end)
	close.Activated:Connect(function()
		open(nil)
	end)
	-- Combo à droite, au milieu : loin de la liste des joueurs (haut) et du saut tactile (bas).
	local combo = Ui.text(screen, UDim2.new(1, -16, 0.42, 0), offset(210, 60), "", gold, 46)
	combo.AnchorPoint = Vector2.new(1, 0.5)
	combo.TextXAlignment = Enum.TextXAlignment.Right
	combo.Rotation = -6
	local buffs = Ui.chip(screen, UDim2.new(1, -16, 0.42, 36), offset(180, 36), white)
	buffs.AnchorPoint = Vector2.new(1, 0)
	buffs.UITextSizeConstraint.MaxTextSize = 24
	-- Bilan du vol : carte au centre, gros chiffres d'abord.
	local recap = center(box(screen, "Frame", scale(0.5, 0.48), UDim2.new(0.8, 0, 0, 196), ink))
	recap.Name = "BilanVol"
	recap.ZIndex = 35
	recap.UICorner.CornerRadius = UDim.new(0, 18)
	recap.UIStroke.Thickness = 4
	recap.UIStroke.Color = gold
	local recapWidth = Instance.new("UISizeConstraint")
	recapWidth.MaxSize = Vector2.new(560, 196)
	recapWidth.Parent = recap
	Ui.fit(recap, 520)
	local recapTitle = Ui.text(recap, offset(0, 6), UDim2.new(1, 0, 0, 54), "", gold, 46)
	local recapStats = Ui.text(recap, offset(0, 62), UDim2.new(1, 0, 0, 54), "", white, 40)
	local recapMore = Ui.text(recap, offset(0, 122), UDim2.new(1, 0, 0, 66), "", mint, 22)
	recapMore.TextWrapped = true
	recap.Visible = false
	-- Arrivée sur une planète : son nom en grand 2,6 s, écran dégagé (le décor et la créature font le spectacle).
	local arrival = center(Ui.text(screen, scale(0.5, 0.25), UDim2.new(0.92, 0, 0, 88), "", white, 80))
	arrival.ZIndex = 12
	arrival.Visible = false
	center(Ui.text(arrival, UDim2.new(0.5, 0, 0, -6), offset(340, 34), "🚀 ATTERRISSAGE", white, 28)).Name =
		"Kicker"
	combo.Visible = false
	buffs.Visible = false
	local coins, lastCombo = 0, 1
	function api.race(run, t)
		if run.coins > coins then
			-- Le son monte d'un cran à chaque pièce du combo (plafonné pour rester agréable).
			fx.sound("coin", nil, math.min(2.2, 1 + 0.12 * (run.combo - 1)))
			Ui.popup(buffs, "+" .. run.combo, gold)
		end
		coins = run.coins
		-- Combo affiché seulement quand on enchaîne (×2 et plus), avec un pop qui grossit avec le combo.
		if run.combo > lastCombo and run.combo >= 2 then
			flash(combo, "COMBO ×" .. run.combo, gold:Lerp(Ui.pink, math.min(1, (run.combo - 2) / 8)), 1.2)
			Ui.pop(combo, math.min(1.3 + 0.05 * run.combo, 1.8))
		end
		lastCombo = run.combo
		local active = {}
		if run.magnet > t then
			table.insert(active, "🧲 " .. math.ceil(run.magnet - t) .. "s")
		end
		if run.double > t then
			table.insert(active, "×2 " .. math.ceil(run.double - t) .. "s")
		end
		if run.shield then
			table.insert(active, "🛡️")
		end
		buffs.Text = #active > 0 and table.concat(active, "  ")
			or ("+" .. Ui.short(run.paid * cashMult()) .. " $")
	end
	function api.recap(s)
		recapTitle.Text = if s.newRecord then "🏆 NOUVEAU RECORD !" else "🏁 " .. s.place
		recapStats.Text = string.format(
			"⚡ %s     💰 +%s     🔥 ×%d",
			Ui.short(s.height * 10),
			Ui.short(s.paid * cashMult()),
			s.best
		)
		local more = string.format(
			"Record %s ⚡ • %d pièces • %d trouvailles • %d 🍀",
			Ui.short(s.record * 10),
			s.coins,
			s.drops,
			s.clovers
		)
		if #s.bonuses > 0 then
			more ..= "\n" .. table.concat(s.bonuses, " • ")
		end
		recapMore.Text = more
		recap.Visible = true
		combo.Visible = false
		buffs.Visible = false
		if s.newRecord then
			Ui.celebrate(recapTitle, gold)
		end
	end
	function api.arrival(layer)
		for _, gui in { rail, zoneBar, luck.Parent, combo, buffs, banner } do
			gui.Visible = false
		end
		fx.sound("layer")
		flash(arrival, layer.name, layer.accent, 2.6)
		arrival.Outline.Color = layer.accent:Lerp(Color3.new(0, 0, 0), 0.72)
		arrival.Rotation = -6
		Ui.pop(arrival, 0.25)
		Ui.tween(arrival, 0.8, { Rotation = 0 }, Enum.EasingStyle.Elastic)
	end
	-- Chance affichée = bonus de rareté (niveau de chance) × boost trèfle (x2 dès le premier trèfle du vol).
	local luckBoosted = false
	function api.clover(count)
		if count == 0 then
			luckBoosted = state ~= nil and Boosts.mult(state, "luck", workspace:GetServerTimeNow()) > 1
		end
		local boosted = luckBoosted or count > 0
		local value = (1 + 0.12 * (state and Economy.luck(state) or 0))
			* (boosted and Boosts.kinds.luck.mult or 1)
		luck.Text = (string.format("%.2fX", value):gsub("%.", ","))
		local size = math.min(1.35 + 0.07 * count, 1.6)
		if count == 0 then
			luckScale.Scale = size
			return
		end
		fx.sound("coin", nil, 1.5)
		Ui.popup(luck, "+🍀", Ui.green)
		luckScale.Scale = size + 0.35
		Ui.tween(luckScale, 0.4, { Scale = size }, Enum.EasingStyle.Back)
	end
	function api.flight(active)
		local shop = player.PlayerGui:FindFirstChild("Boutique")
		if shop then
			shop.Enabled = not active
		end
		coins, lastCombo = 0, 1
		held = nil
		menu = nil
		panel.Visible = false
		flying = active
		combo.Visible = false
		buffs.Visible = active
		luck.Parent.Visible = active
		if active then
			api.clover(0)
		end
		recap.Visible = false
		arrival.Visible = false
		controls.Visible = not active
		column.Visible = not active
		rail.Visible = active
		zoneBar.Visible = active
		strip.Visible = not active
		cash.Parent.Visible = not active
		nextLayer.Visible = not active
		local pill = altitude.Parent
		Ui.tween(bigScale, 0.35, { Scale = active and 1.15 or 1 }, Enum.EasingStyle.Back)
		Ui.tween(pill, 0.35, { Position = active and offset(110, 32) or UDim2.new(0.5, 92, 0, 30) })
		zoneIndex = nil
		if not active then
			altitude.TextColor3 = mint
			api.altitude(0)
		end
	end
	local record, forecast
	local function createGauge(origin)
		local base = origin + Vector3.new(-origin.Z, 0, origin.X).Unit * 13 - Vector3.yAxis * 4
		local function band(name, height, width, y, color)
			local p = Instance.new("Part")
			p.Name = name
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Material = Enum.Material.Neon
			p.Color = color
			p.Size = Vector3.new(width, height, width)
			p.Position = base + Vector3.yAxis * y
			p.Parent = workspace
			return p
		end
		for i, l in Layers do
			band(l.name, 2.9, 1.3, i * 3 - 1.5, l.accent)
		end
		local function pointer(name, side, color)
			local p = band(name, 0.34, 2, 0, color)
			local tag = Instance.new("BillboardGui")
			tag.AlwaysOnTop = true
			tag.MaxDistance = 58
			tag.Size = offset(128, 34)
			tag.SizeOffset = Vector2.new(side * 0.62, 0)
			tag.Parent = p
			local label = box(tag, "TextLabel", scale(0, 0), scale(1, 1), ink, name)
			label.TextColor3 = color
			return function(y)
				p.Position = base + Vector3.yAxis * (0.2 + 24 * fraction(y))
				label.Text = name .. "\n" .. math.floor(y * 10) .. " ⚡"
			end
		end
		record = pointer("Record", -1, white)
		forecast = pointer("Prochain lancer", 1, gold)
	end
	-- Panneau ouvert : le doigt passe du bouton rond au bouton à toucher dedans.
	guide = require(script.Parent:WaitForChild("Tutorial"))(screen, {
		launch = launch,
		train = controls:FindFirstChild("Entrainer"),
		upgrades = function()
			return menu == "upgrades" and powerButton or upgrades
		end,
	}, function()
		return flying, held and Flight.chargeQuality(os.clock() - held)
	end, { column, controls }, remotes)
	local home
	local pickup =
		center(box(screen, "TextButton", UDim2.new(0.5, 0, 1, -64), offset(280, 56), gold, "Ramasser"))
	pickup.UICorner.CornerRadius = UDim.new(0.5, 0)
	pickup.UITextSizeConstraint.MaxTextSize = 28
	pickup.Visible = false
	api.pickup = pickup
	function api.training(force, reps)
		if not state then
			return
		end
		state.force, state.reps = force, reps
		if forecast then
			forecast(Flight.apogee(state.power, 1, force))
		end
		previews()
		guide(state, home)
		if state.launches == 0 then
			hint.Text = text.tutorial_tap_hold[1]
		elseif not next(state.placed) and next(state.inv) then
			hint.Text = text.tutorial_place_on_pedestal[1]
		elseif reps < 3 then
			hint.Text = "Maintiens • Flexions " .. reps .. "/3 → +25 Force"
		else
			local target
			for _, layer in Layers do
				if layer.startY > state.best then
					target = layer
					break
				end
			end
			if not target then
				hint.Text = "Bats ton record • " .. math.floor(state.best * 10) .. " ⚡"
			elseif Flight.apogee(state.power, 1, force) >= target.startY then
				hint.Text = "Vise l’or • " .. target.name .. " dès " .. target.startY * 10 .. " ⚡"
			elseif state.power < Upgrades.power.max then
				local cost = Upgrades.power.cost(state.power)
				hint.Text = if state.cash >= cost
					then "Achète Puissance " .. (state.power + 1)
					else "Encore "
						.. math.ceil(cost - state.cash)
						.. " $ pour Puissance "
						.. (state.power + 1)
			else
				hint.Text = "Entraîne-toi pour " .. target.name
			end
		end
	end
	remotes.State.OnClientEvent:Connect(function(profile, origin)
		training(profile, origin)
		home = origin or home
		if origin and not record then
			createGauge(origin)
		end
		if record then
			record(profile.best)
		end
		if not state and profile.offline and profile.offline > 0 then
			-- Gains hors ligne des socles (plafonnés à 2 h, déjà crédités par le serveur).
			local away, _, shut =
				Ui.window(screen, scale(0.5, 0.47), offset(360, 236), "💤 Pendant ton absence", Ui.purple)
			away.ZIndex = 10
			local amount = Ui.text(away, offset(10, 40), UDim2.new(1, -20, 0, 72), "", gold, 56)
			Ui.roll(amount, 0, " $", true)
			Ui.text(
				away,
				offset(10, 114),
				UDim2.new(1, -20, 0, 28),
				"Tes socles ont travaillé (2 h max)",
				white,
				22
			)
			local take = center(
				box(
					away,
					"TextButton",
					UDim2.new(0.5, 0, 1, -40),
					offset(220, 56),
					Ui.green,
					"💰 Récupérer"
				)
			)
			take.UICorner.CornerRadius = UDim.new(0.5, 0)
			take.UITextSizeConstraint.MaxTextSize = 30
			away.Visible = true
			Ui.roll(amount, profile.offline, " $")
			local function collect()
				Ui.popup(cash, "+" .. Ui.short(profile.offline) .. " $", gold)
				Ui.fly(cash, "💰", 8)
				away:Destroy()
			end
			take.Activated:Connect(collect)
			shut.Activated:Connect(collect)
		end
		local gained = state and math.floor(profile.cash) - math.floor(state.cash) or 0
		if gained > 0 then
			Ui.popup(cash, "+" .. Ui.short(gained) .. " $", gold)
			Ui.fly(cash, "💰", math.clamp(#tostring(gained), 2, 7))
		end
		for kind, badge in badges do
			local before = state and state.boosts and state.boosts[kind] or 0
			local after = profile.boosts and profile.boosts[kind] or 0
			if state and after > math.max(before, workspace:GetServerTimeNow()) + 1 then
				badge.Visible = true
				Ui.popup(
					badge,
					"+" .. math.floor(after - math.max(before, workspace:GetServerTimeNow())) .. " s",
					Ui.mint
				)
				fx.sound("purchase")
			end
		end
		state = profile
		refreshBoosts()
		refreshGift()
		local tier = false
		for _, t in BookTiers do
			tier = tier or (not state.book[tostring(t.at)] and Economy.percent(state) >= t.at)
		end
		book.Caption.Text = if tier then "Cadeau !" else "Carnet"
		book.BackgroundColor3 = if tier then Ui.pink else Ui.purple
		Ui.alert(book, tier)
		-- Pastilles « ! » : Puissance achetable, créature qui attend un socle libre.
		Ui.alert(
			upgrades,
			state.power < Upgrades.power.max and state.cash >= Upgrades.power.cost(state.power)
		)
		local occupied, shown = 0, {}
		for _, id in state.placed do
			occupied += 1
			shown[id] = true
		end
		local waiting = false
		for id, count in state.inv do
			waiting = waiting or (count > 0 and not shown[id])
		end
		Ui.alert(collection, waiting and occupied < state.slots)
		local rate = 0
		for _, id in state.placed do
			rate += Economy.rate(id, state)
		end
		Ui.roll(cash, state.cash, " $")
		income.Text =
			string.format("+%s $/s", if rate < 100 then string.format("%.1f", rate) else Ui.short(rate))
		api.training(state.force, state.reps)
		draw()
	end)
	remotes.Reward.OnClientEvent:Connect(function(kind)
		if kind ~= "jump" then
			return
		end
		open(nil)
		local portal = center(
			box(screen, "TextLabel", scale(0.5, 0.5), scale(0.05, 0.05), blue, "SAUT QUANTIQUE\n+25 %")
		)
		portal.ZIndex = 12
		fx.tween(portal, 0.65, { Size = scale(1, 1), Rotation = 360 }, Enum.EasingStyle.Back)
		task.delay(1, function()
			fx.tween(portal, 0.5, { BackgroundTransparency = 1, TextTransparency = 1 })
		end)
		game:GetService("Debris"):AddItem(portal, 1.6)
	end)
	local context = Instance.new("InputContext")
	context.Enabled = true
	local action = Instance.new("InputAction")
	action.Type = Enum.InputActionType.Bool
	action.Parent = context
	local keyboard = Instance.new("InputBinding")
	keyboard.KeyCode = Enum.KeyCode.F
	keyboard.Parent = action
	local button = Instance.new("InputBinding")
	button.UIButton = launch
	button.Parent = action
	action.Pressed:Connect(function()
		if
			game:GetService("UserInputService"):GetFocusedTextBox()
			or flying
			or menu
			or held
			or not state
			or screen:FindFirstChild("Reveal")
		then
			return
		end
		held = os.clock()
		charging = fx.sound("charge")
		launch.Text = "✨ " .. text.tutorial_release_gold[1]
		remotes.ChargeStart:FireServer()
	end)
	action.Released:Connect(function()
		if not held then
			return
		end
		held = nil
		if charging then
			charging:Stop()
		end
		launch.Text = "🚀 " .. text.btn_launch[1] .. keyF
		remotes.Release:FireServer()
	end)
	context.Parent = screen
	RunService:BindToRenderStep("Charge", Enum.RenderPriority.Camera.Value + 2, function()
		if held then
			local elapsed = os.clock() - held
			local quality = Flight.chargeQuality(elapsed)
			local pulse = 0.5 + 0.5 * math.sin(elapsed * 24)
			glow.Thickness = 3 + pulse * 4
			gauge.Size = UDim2.new(0.9, 0, 0, 16 + 6 * pulse)
			workspace.CurrentCamera.CFrame *= CFrame.Angles(
				math.sin(elapsed * 80) * quality * 0.009,
				math.cos(elapsed * 65) * quality * 0.009,
				0
			)
			needle.Position = scale(1 - math.abs(elapsed % 1.6 / 0.8 - 1), 0.5)
			launch.BackgroundColor3 = quality == 1 and gold or mint
		elseif needle.Position.X.Scale ~= 0 then
			glow.Thickness = 3
			gauge.Size = UDim2.new(0.9, 0, 0, 16)
			needle.Position = scale(0, 0.5)
			launch.BackgroundColor3 = mint
		end
	end)
	return api
end
return Hud
