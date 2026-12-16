local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = Shared:WaitForChild("Config")
local Layers = require(Config:WaitForChild("Layers"))
local drawCollection = require(script.Parent:WaitForChild("Collection"))
local drawShop = require(script.Parent:WaitForChild("ShopUi"))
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
local offset, scale = UDim2.fromOffset, UDim2.fromScale
local box, center, flash = Ui.box, Ui.center, Ui.flash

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
	screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	screen.Parent = player:WaitForChild("PlayerGui")
	fx.sound("music")
	local state, held, menu
	local flying = false
	local header = Instance.new("Frame")
	header.Name = "Compteurs"
	header.BackgroundTransparency = 1
	header.AnchorPoint = Vector2.new(0.5, 0)
	header.Parent = screen
	local leftPill, rightPill = UDim2.new(0.25, 10, 0, 30), UDim2.new(0.75, 10, 0, 30)
	local cash = Ui.counter(header, leftPill, "💰", gold)
	local altitude = Ui.counter(header, rightPill, "⚡", mint)
	local luck = Ui.counter(header, rightPill, "🍀", Ui.green)
	local luckScale = Instance.new("UIScale")
	luckScale.Parent = luck.Parent
	luck.Parent.Visible = false
	local function cashMult()
		return state and Boosts.mult(state, "cash", workspace:GetServerTimeNow()) or 1
	end
	local function chip(x, y)
		local label =
			center(box(header, "TextLabel", UDim2.new(x, 0, 0, y), UDim2.new(0.5, -12, 0, 28), slate, ""))
		label.UICorner.CornerRadius = UDim.new(0.5, 0)
		return label
	end
	local income, nextLayer, gaugeText = chip(0.25, 74), chip(0.75, 74), chip(0.5, 108)
	income.TextColor3 = gold
	-- Boosts actifs (gagnés en jouant) : badge icône + multiplicateur + compte à rebours, sous les compteurs.
	local boostRow = center(Instance.new("Frame"))
	boostRow.BackgroundTransparency = 1
	boostRow.Position = UDim2.new(0.5, 0, 0, 146)
	boostRow.Size = UDim2.new(1, 0, 0, 34)
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 10)
	rowLayout.Parent = boostRow
	boostRow.Parent = header
	local badges = {}
	for kind in Boosts.kinds do
		local badge = box(
			boostRow,
			"TextLabel",
			UDim2.new(),
			UDim2.new(0.5, -8, 1, 0),
			kind == "luck" and Ui.green or Ui.orange,
			""
		)
		badge.UICorner.CornerRadius = UDim.new(0.5, 0)
		badge.LayoutOrder = kind == "luck" and 1 or 2
		badge.Visible = false
		badges[kind] = badge
	end
	local function refreshBoosts()
		local h = screen.AbsoluteSize.Y
		local active = false
		for kind, badge in badges do
			local spec = Boosts.kinds[kind]
			local left = state and math.ceil(Boosts.left(state, kind, workspace:GetServerTimeNow())) or 0
			badge.Visible = left > 0
			active = active or badge.Visible
			local name = if h < 320 or screen.AbsoluteSize.X < 490 then "" else spec.name .. " "
			badge.Text = string.format("%s ×%d %s%d:%02d", spec.icon, spec.mult, name, left // 60, left % 60)
		end
		-- Sur un écran très bas, les boosts remplacent une ligne secondaire du HUD.
		local details = not flying and (h >= 280 or not active)
		income.Visible, nextLayer.Visible = details, details
		gaugeText.Visible = not flying and h >= 280 and (h >= 320 or not active)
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
			gaugeText.Text = left > 0 and "Pluie • " .. left .. " s"
				or "Groupe • " .. (workspace:GetAttribute("GroupGauge") or 0) .. "/100"
			task.wait(0.5)
		end
	end)
	-- Navigation commune à toutes les fenêtres.
	local column = Ui.column(screen)
	local shop = Ui.menuButton(column, 0, Ui.pink, "🛒", "Boutique")
	local collection = Ui.menuButton(column, 1, Ui.orange, "🎒", "Collection")
	local upgrades = Ui.menuButton(column, 2, Ui.green, "⬆", "Améliorer")
	local book = Ui.menuButton(column, 3, Ui.purple, "📖", "Carnet")
	local rewards = Ui.menuButton(column, 4, Ui.blue, "🎁", "Objectifs")
	-- Bouton Objectifs : rose « Cadeau ! » dès qu'un cadeau (série ou présence) attend, sinon compte à rebours.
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
			elseif presence then string.format("🎁 %d:%02d", left // 60, left % 60)
			else "Objectifs"
		rewards.BackgroundColor3 = if ready then Ui.pink else blue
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
	local rail = box(screen, "Frame", offset(14, 90), UDim2.new(0, 12, 1, -220), ink)
	rail.Visible = false
	local function fraction(y)
		local i = require(Shared.Course).layer(y)
		local start = Layers[i].startY
		local span = Layers[i + 1] and Layers[i + 1].startY - start or 5000
		return (i - 1 + math.clamp((y - start) / span, 0, 1)) / #Layers
	end
	local marker = center(box(rail, "Frame", scale(0.5, 1), offset(22, 12), gold))
	marker.ZIndex = 2
	for i, layer in ipairs(Layers) do
		box(rail, "Frame", scale(0, 1 - i / #Layers), scale(1, 1 / #Layers), layer.accent)
		local tick = center(
			box(
				rail,
				"TextLabel",
				UDim2.new(0, 66, 1 - (i - 0.5) / #Layers, 0),
				UDim2.new(0, 98, 0.12, 0),
				ink,
				layer.name
			)
		)
		tick.BackgroundTransparency = 0.16
		tick.TextColor3 = layer.accent
		tick.TextWrapped = true
	end
	local zoneBar = center(box(header, "Frame", UDim2.new(0.5, 0, 0, 82), UDim2.new(0.87, 0, 0, 34), ink))
	zoneBar.UICorner.CornerRadius = UDim.new(0.5, 0)
	zoneBar.Visible = false
	local zoneFill = box(zoneBar, "Frame", UDim2.new(), scale(0, 1), mint)
	zoneFill.UICorner.CornerRadius = UDim.new(0.5, 0)
	local zoneName = box(zoneBar, "TextLabel", UDim2.new(), scale(1, 1), ink, "")
	zoneName.BackgroundTransparency = 1
	zoneName.ZIndex = 2
	local zoneIndex
	-- Au sol, le compteur ⚡ montre la puissance du prochain lancer ; en vol, la puissance atteinte.
	local groundPower = 0
	function api.forecast(value)
		value = math.floor(value * 10)
		if value > groundPower and groundPower > 0 and not flying then
			Ui.popup(altitude, "+" .. value - groundPower .. " ⚡", mint)
		end
		groundPower = value
		if not flying then
			Ui.roll(altitude, value)
			nextLayer.Text = "🏆 Record à battre"
			for _, layer in Layers do
				local remaining = layer.startY * 10 - value
				if remaining > 0 then
					nextLayer.Text = "Encore " .. Ui.short(remaining) .. " ⚡"
					break
				end
			end
		end
	end
	function api.altitude(y)
		Ui.roll(altitude, if flying or y > 0 then y * 10 else groundPower, "", true)
		local i = 1
		while Layers[i + 1] and Layers[i + 1].startY <= y do
			i += 1
		end
		local following = Layers[i + 1]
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

	local controls = center(box(screen, "Frame", UDim2.new(), offset(340, 106), ink))
	controls.BackgroundTransparency = 1
	local hint = box(controls, "TextLabel", scale(0, 0), UDim2.new(1, 0, 0, 30), ink, "Chargement…")
	local gauge = box(controls, "Frame", scale(0.08, 0.34), scale(0.84, 0.13), slate)
	local zone = box(gauge, "Frame", scale(0.85, 0), scale(0.15, 1), gold)
	local glow = zone.UIStroke
	glow.Color = gold
	local needle = center(box(gauge, "Frame", scale(0, 0.5), offset(6, 21), Color3.new(1, 1, 1)))
	local launch =
		box(controls, "TextButton", scale(0, 0.55), scale(0.48, 0.45), mint, text.btn_launch[1] .. keyF)
	launch.TextColor3 = ink
	launch.TextStrokeTransparency = 1
	hint.Name = "Conseil"
	local training = require(script.Parent:WaitForChild("Training"))(screen, controls, remotes, api)
	local guide
	local shade = Instance.new("Frame")
	shade.Size = scale(1, 1)
	shade.BackgroundColor3 = ink
	shade.BackgroundTransparency = 0.38
	shade.BorderSizePixel = 0
	shade.Visible = false
	shade.Active = true
	shade.ZIndex = 3
	shade.Parent = screen
	local panel, title, close = Ui.window(screen, scale(0.5, 0.5), UDim2.new(1, -30, 1, -28), "")
	panel.ZIndex = 4
	local bounds = Instance.new("UISizeConstraint")
	bounds.MaxSize = Vector2.new(510, 570)
	bounds.Parent = panel
	local list = box(panel, "ScrollingFrame", offset(10, 60), UDim2.new(1, -20, 1, -70), ink)
	list.BackgroundTransparency = 1
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = scale(0, 0)
	list.ScrollBarThickness = 4
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	local toast = center(box(screen, "TextLabel", scale(0.5, 0.44), offset(350, 50), ink, ""))
	local banner = center(box(screen, "TextLabel", scale(0.5, 0.3), offset(310, 44), ink, ""))
	banner.UITextSizeConstraint.MaxTextSize = 30
	toast.ZIndex = 6
	banner.ZIndex = 6
	toast.Visible = false
	banner.Visible = false
	require(script.Parent:WaitForChild("Reveal"))(screen, remotes, header, toast)
	function api.toast(message, color)
		toast.UIGradient.Enabled = false
		flash(toast, message, color, 2.4)
	end
	function api.perfect()
		fx.sound("perfect")
		local wash = box(screen, "Frame", scale(0, 0), scale(1, 1), gold)
		wash.BackgroundTransparency = 0.5
		fx.tween(wash, 0.32, { BackgroundTransparency = 1 })
		game:GetService("Debris"):AddItem(wash, 0.35)
		flash(banner, text.txt_perfect[1], gold, 1.35)
	end
	function api.banner(message)
		flash(banner, message, mint, 1.35)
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
	local function previews()
		if menu ~= "upgrades" then
			return
		end
		local power, force = state.power, state.force
		if powerButton then
			powerButton.Text = string.format(
				"%d $ • +%.0f ⚡",
				Upgrades.power.cost(power),
				10 * (Flight.apogee(power + 1, 1, force) - Flight.apogee(power, 1, force))
			)
		end
		if gearButton and Gear[state.gear + 1] then
			local current, better = Gear[state.gear], Gear[state.gear + 1]
			local function afterTen(gear)
				return 10 * Flight.apogee(power, 1, force + 10 * gear.gain * Economy.tap(state))
			end
			gearButton.Text = string.format(
				"%s ×%d • %d $\n+%.1f m en 10 flexions au sol",
				better.name,
				better.gain,
				better.cost,
				afterTen(better) - afterTen(current)
			)
		end
	end
	local function draw()
		if not menu or not state or menu == "away" then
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
				and ("Collection • " .. occupied .. "/" .. state.slots .. " socles")
			or ("Améliorer • " .. math.floor(state.cash) .. " $")
		-- Ne pas remplacer un bouton sous le doigt à chaque tick de revenu.
		if menu == "shop" then
			title.Text = "🛒 Boutique"
		elseif menu == "book" then
			title.Text = "📖 Carnet"
		elseif menu == "rewards" then
			title.Text = "Objectifs • Codes • Saut"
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
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
		local function row(height)
			return box(list, "Frame", offset(0, 0), UDim2.new(1, -8, 0, height or 62), slate)
		end
		if menu == "shop" then
			drawShop(row, remotes)
		elseif menu == "book" or menu == "rewards" then
			journal(menu, state, row, box, remotes)
		elseif menu == "collection" then
			drawCollection(state, ids, placed, row, remotes)
		else
			local equipment = Gear[state.gear]
			local nextGear = Gear[state.gear + 1]
			local lineGear = row(86)
			box(
				lineGear,
				"TextLabel",
				scale(0, 0),
				scale(0.44, 1),
				ink,
				equipment.name .. " ×" .. equipment.gain
			)
			if nextGear then
				local buyGear = box(lineGear, "TextButton", scale(0.45, 0), scale(0.55, 1), blue, "")
				gearButton = buyGear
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
					blue,
					api.auto and "Auto activé • Arrêter" or "Entraînement auto"
				)
				auto.Activated:Connect(function()
					api.auto = not api.auto
					auto.Text = api.auto and "Auto activé • Arrêter" or "Auto désactivé • Activer"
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
					slate,
					(names[kind]:gsub("{n}", tostring(level)))
				)
				local full = level >= data.max
				local buy = box(
					line,
					"TextButton",
					scale(0.57, 0.08),
					scale(0.42, 0.84),
					full and ink or blue,
					full and text.panel_upgrade_max[1] or data.cost(level) .. " $"
				)
				if kind == "power" and not full then
					powerButton = buy
				end
				if not full then
					buy.Activated:Connect(function()
						remotes.Upgrade:FireServer(kind)
					end)
				end
			end
		end
		previews()
	end
	local guiService = game:GetService("GuiService")
	local previousTouch
	local function open(which)
		if held or flying then
			return
		end
		lastKey = nil
		menu = which
		panel.Visible = menu ~= nil and menu ~= "away"
		shade.Visible = menu ~= nil
		controls.Visible, column.Visible, header.Visible = not menu, not menu, not menu
		if menu and previousTouch == nil then
			previousTouch = guiService.TouchControlsEnabled
			guiService.TouchControlsEnabled = false
		elseif not menu and previousTouch ~= nil then
			guiService.TouchControlsEnabled = previousTouch
			previousTouch = nil
		end
		list.CanvasPosition = Vector2.zero
		draw()
	end
	shop.Activated:Connect(function()
		open("shop")
	end)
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
	local combo = center(box(screen, "TextLabel", scale(0.5, 0.6), offset(144, 44), ink, ""))
	combo.TextColor3 = gold
	combo.UITextSizeConstraint.MaxTextSize = 30
	local buffs = center(box(screen, "TextLabel", scale(0.5, 0.6), offset(144, 50), slate, ""))
	local recap = center(box(screen, "TextLabel", scale(0.5, 0.5), UDim2.new(1, -28, 0.55, 0), ink, ""))
	local recapSize = Instance.new("UISizeConstraint")
	recapSize.MaxSize = Vector2.new(550, 265)
	recapSize.Parent = recap
	recap.Name = "BilanVol"
	recap.TextWrapped = true
	recap.ZIndex = 35
	recap.TextColor3 = gold
	recap.Visible = false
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
			Ui.pop(combo, math.min(1.06 + 0.025 * run.combo, 1.2))
		end
		lastCombo = run.combo
		local active = {}
		if run.magnet > t then
			table.insert(active, "Aimant " .. math.ceil(run.magnet - t) .. "s")
		end
		if run.double > t then
			table.insert(active, "×2 " .. math.ceil(run.double - t) .. "s")
		end
		if run.shield then
			table.insert(active, "Bouclier")
		end
		buffs.Text = #active > 0 and table.concat(active, "  ")
			or ("+" .. Ui.short(run.paid * cashMult()) .. " $")
	end
	function api.recap(s)
		recap.Text = string.format(
			"%s  •  %s\n⚡ %s    🏆 %s\n%d pièces   +%s $   •   Combo ×%d\n%d trouvailles   •   %d bonus   •   %d 🍀\n%s",
			s.newRecord and "NOUVEAU RECORD" or "ATTERRISSAGE",
			s.place,
			Ui.short(s.height * 10),
			Ui.short(s.record * 10),
			s.coins,
			Ui.short(s.paid * cashMult()),
			s.best,
			s.drops,
			#s.bonuses,
			s.clovers,
			table.concat(s.bonuses, "  •  ")
		)
		recap.Visible = true
		combo.Visible = false
		buffs.Visible = false
		if s.newRecord then
			Ui.celebrate(recap, gold)
		end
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
		local size = math.min(1 + 0.02 * count, 1.08)
		if count == 0 then
			luckScale.Scale = size
			return
		end
		fx.sound("coin", nil, 1.5)
		Ui.popup(luck, "+🍀", Ui.green)
		luckScale.Scale = size + 0.1
		Ui.tween(luckScale, 0.4, { Scale = size }, Enum.EasingStyle.Back)
	end
	local function resize()
		local w, h = screen.AbsoluteSize.X, screen.AbsoluteSize.Y
		if w == 0 or h == 0 then
			return
		end
		local narrow = w < 490
		local short = h < 510 and not narrow
		local width = math.min(390, w - (if short then 184 else 12))
		local x = if short then math.max(w / 2, 172 + width / 2) else w / 2
		-- Espace réservé à la liste Roblox en haut à droite sur ordinateur et tablette.
		if w >= 760 then
			width = math.min(width, w - 286 - (if short then 172 else 108))
			x = math.max((if short then 172 else 108) + width / 2, math.min(x, w - 286 - width / 2))
			local panelWidth = math.min(510, w - 300)
			panel.Position = offset(math.min(w / 2, w - 286 - panelWidth / 2), h / 2)
			bounds.MaxSize = Vector2.new(panelWidth, 570)
		else
			panel.Position = scale(0.5, 0.5)
			bounds.MaxSize = Vector2.new(510, 570)
		end
		header.Size = offset(width, 164)
		header.Position = offset(x, 0)
		rail.Visible = flying and h >= 510 and w >= 700
		local boostY = if h < 280 then 74 elseif h < 320 then 108 else 146
		boostRow.Position = UDim2.new(0.5, if narrow then 42 else 0, 0, boostY)
		boostRow.Size = UDim2.new(1, if narrow then -86 else 0, 0, if h < 320 then 28 else 32)
		refreshBoosts()
		local touch = input.TouchEnabled
		local portrait = touch and narrow
		controls.Size = offset(if narrow then w - 105 else math.min(340, w - 244), 106)
		controls.Position = UDim2.new(0.5, if narrow then 42 else 0, 1, if portrait then -175 else -60)
		local messageWidth = math.min(420, if short then width else w - 32)
		toast.Size = offset(messageWidth, 54)
		banner.Size = offset(math.min(310, messageWidth), 42)
		toast.Position = offset(x, if flying then (if narrow then 251 else 185) elseif short then 92 else 218)
		banner.Position =
			offset(x, if flying then (if narrow then 193 else 127) elseif short then 90 else 168)
		if short then
			combo.Position, buffs.Position = offset(82, 42), offset(82, 100)
		elseif narrow then
			combo.Position, buffs.Position = offset(w / 2 - 76, 136), offset(w / 2 + 76, 136)
		else
			local side = math.min(w / 2 + 320, w - 140)
			combo.Position, buffs.Position = offset(side, h * 0.56), offset(side, h * 0.56 + 54)
		end
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	function api.flight(active)
		if menu then
			open(nil)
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
		controls.Visible = not active
		column.Visible = not active
		boostRow.Visible = not active
		resize()
		zoneBar.Visible = active
		cash.Parent.Visible = not active
		altitude.Parent.Position = if active then leftPill else rightPill
		zoneIndex = nil
		if not active then
			altitude.TextColor3 = mint
			api.forecast(groundPower / 10)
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
		record = pointer("Record", -1, Color3.new(1, 1, 1))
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
		return flying, held and Flight.chargeQuality(os.clock() - held), menu
	end, { column, controls }, remotes)
	local home
	local pickup = center(box(screen, "TextButton", scale(0.5, 0.76), offset(232, 50), gold, "Ramasser"))
	local function positionPickup()
		pickup.Position = if screen.AbsoluteSize.X < 490 then UDim2.new(0.5, 0, 1, -186) else scale(0.5, 0.76)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionPickup)
	positionPickup()
	pickup.TextStrokeTransparency = 1
	pickup.TextColor3 = ink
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
		elseif not next(state.placed) and Economy.placeable(state) then
			hint.Text = text.tutorial_place_on_pedestal[1]
		elseif reps < 3 then
			hint.Text = "Maintiens 💪 • " .. reps .. "/3 → +25 XP"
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
				Ui.window(screen, scale(0.5, 0.45), UDim2.new(1, -32, 0, 230), "💤 Pendant ton absence")
			local maxSize = Instance.new("UISizeConstraint")
			maxSize.MaxSize = Vector2.new(360, 230)
			maxSize.Parent = away
			away.ZIndex = 10
			local amount = box(away, "TextLabel", offset(10, 58), UDim2.new(1, -20, 0, 70), Ui.slate, "")
			amount.TextColor3 = gold
			amount.UITextSizeConstraint.MaxTextSize = 54
			Ui.roll(amount, 0, " $", true)
			local note = box(
				away,
				"TextLabel",
				offset(10, 132),
				UDim2.new(1, -20, 0, 26),
				ink,
				"Tes socles ont travaillé (2 h max)"
			)
			note.BackgroundTransparency = 1
			local take = center(
				box(away, "TextButton", UDim2.new(0.5, 0, 1, -38), offset(200, 54), Ui.green, "Récupérer")
			)
			take.UITextSizeConstraint.MaxTextSize = 30
			open("away")
			away.Visible = true
			Ui.roll(amount, profile.offline, " $")
			local function collect()
				open(nil)
				Ui.popup(cash, "+" .. Ui.short(profile.offline) .. " $", gold)
				Ui.fly(cash, "💰", 8)
				away:Destroy()
			end
			take.Activated:Connect(collect)
			shut.Activated:Connect(collect)
		end
		if state and profile.orbitTier > state.orbitTier then
			api.toast("🐾 Carnet " .. Economy.secondPetAt .. " % • 2e compagnon gagné !", mint)
			Ui.confetti(screen)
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
		local rate = 0
		for _, id in state.placed do
			rate += Economy.rate(id, state)
		end
		Ui.roll(cash, state.cash, " $")
		income.Text = string.format("+%.1f $/s", rate)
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
		launch.Text = "Lâche dans l’or !"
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
		launch.Text = text.btn_launch[1] .. keyF
		remotes.Release:FireServer()
	end)
	context.Parent = screen
	RunService:BindToRenderStep("Charge", Enum.RenderPriority.Camera.Value + 2, function()
		if held then
			local elapsed = os.clock() - held
			local quality = Flight.chargeQuality(elapsed)
			local pulse = 0.5 + 0.5 * math.sin(elapsed * 24)
			glow.Thickness = 3 + pulse * 4
			gauge.Size = scale(0.84, 0.13 + 0.035 * pulse)
			workspace.CurrentCamera.CFrame *= CFrame.Angles(
				math.sin(elapsed * 80) * quality * 0.009,
				math.cos(elapsed * 65) * quality * 0.009,
				0
			)
			needle.Position = scale(1 - math.abs(elapsed % 1.6 / 0.8 - 1), 0.5)
			launch.BackgroundColor3 = quality == 1 and gold or mint
		elseif needle.Position.X.Scale ~= 0 then
			glow.Thickness = 3
			gauge.Size = scale(0.84, 0.13)
			needle.Position = scale(0, 0.5)
			launch.BackgroundColor3 = mint
		end
	end)
	return api
end
return Hud
