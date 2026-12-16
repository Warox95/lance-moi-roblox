local config = game.ReplicatedStorage.Shared.Config
local items = require(config.Items).ById
local rarities = require(config.Rarities)
local lore = require(config.Lore)
local fx = require(script.Parent.Effects)
local Ui = require(script.Parent.Ui)
local scale = UDim2.fromScale
local ink = Ui.ink
local white = Color3.new(1, 1, 1)
local function describe(entry)
	local item = items[entry.id]
	local symbol = ({ "●", "◆", "★", "✦", "♛", "☀", "☄" })[rarities[item.rarity].index]
	return string.format(
		"%s%s • %s %s • %s\n%.1f $/s • %s",
		entry.luck and "🍀 Chance x" .. entry.luck .. " ! " or "",
		item.name,
		symbol,
		item.rarity,
		entry.new and "NOUVEAU +2 Force" or "Doublon +1 poussière",
		entry.rate,
		require(config.Layers)[item.layer].name
	)
end
-- messages : pile des messages passagers du HUD (les nouvelles s'y rangent sous le toast).
return function(screen, events, messages)
	local box, center, flash = Ui.box, Ui.center, Ui.flash
	-- À droite au milieu : loin de la liste des joueurs (haut) et du saut tactile (bas).
	local invite = box(
		screen,
		"TextButton",
		UDim2.new(1, -16, 0.56, 0),
		UDim2.fromOffset(220, 50),
		Ui.pink,
		"👋 Inviter des amis"
	)
	invite.AnchorPoint = Vector2.new(1, 0.5)
	invite.UICorner.CornerRadius = UDim.new(0.5, 0)
	invite.UITextSizeConstraint.MaxTextSize = 26
	invite.Visible = false
	invite.Activated:Connect(function()
		invite.Visible = false
		pcall(function()
			local social = game:GetService("SocialService")
			local player = game.Players.LocalPlayer
			if social:CanSendGameInviteAsync(player) then
				social:PromptGameInvite(player)
			end
		end)
	end)
	-- Trouvaille du sommet : carte en bas, au-dessus du bouton Ramasser, liseré de la couleur de la rareté.
	local card =
		center(box(screen, "TextLabel", UDim2.new(0.5, 0, 1, -134), UDim2.new(0.6, 0, 0, 60), ink, ""))
	card.UICorner.CornerRadius = UDim.new(0, 18)
	card.UIStroke.Thickness = 4
	card.UITextSizeConstraint.MaxTextSize = 26
	local cardWidth = Instance.new("UISizeConstraint")
	cardWidth.MaxSize = Vector2.new(560, 60)
	cardWidth.Parent = card
	card.Visible = false
	local news = box(messages, "TextLabel", UDim2.new(), UDim2.new(1, 0, 0, 36), ink, "")
	news.LayoutOrder = 2
	news.UICorner.CornerRadius = UDim.new(0.5, 0)
	news.UITextSizeConstraint.MaxTextSize = 24
	local newsWidth = Instance.new("UISizeConstraint")
	newsWidth.MaxSize = Vector2.new(600, 36)
	newsWidth.Parent = news
	news.Visible = false
	local rainbow = Instance.new("UIGradient")
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 0.64, 1)))
	end
	rainbow.Color = ColorSequence.new(keys)
	rainbow.Parent = news
	events.News.OnClientEvent:Connect(function(message, color, cosmic)
		rainbow.Enabled = cosmic == true
		flash(news, message, cosmic and white or color, 3)
		pcall(function()
			game:GetService("TextChatService").TextChannels.RBXGeneral:DisplaySystemMessage(message)
		end)
	end)
	events.Drop.OnClientEvent:Connect(function(kind, entries)
		local best = entries[1]
		for _, entry in entries do
			if rarities[items[entry.id].rarity].index > rarities[items[best.id].rarity].index then
				best = entry
			end
		end
		local item = items[best.id]
		local rarity = rarities[item.rarity]
		if rarity.index >= 4 then
			flash(invite, "👋 Inviter des amis", white, 14)
		end
		if kind == "Vol" then
			fx.sound("capsule")
			if rarity.index >= 5 then
				fx.slowmo(rarity.color)
			end
			flash(card, describe(best), rarity.color, 1.5)
			card.UIStroke.Color = rarity.color
			return
		end
		local previous = screen:FindFirstChild("Reveal")
		if previous then
			previous:Destroy()
		end
		local cover = box(screen, "TextButton", scale(0, 0), scale(1, 1), ink, "")
		cover.Name = "Reveal"
		cover.ZIndex = 15
		cover.AutoButtonColor = false
		cover.BackgroundTransparency = 0.08
		cover.Activated:Connect(function()
			cover:Destroy()
		end)
		-- Tout le moment dure moins de 3 s ; un clic le passe.
		game:GetService("Debris"):AddItem(cover, 2.9)
		local function label(y, w, h, text, color, max)
			local obj = center(Ui.text(cover, scale(0.5, y), scale(w, h), text, color, max))
			obj.TextWrapped = true
			return obj
		end
		local function pop(gui, size, time)
			local s = Instance.new("UIScale")
			s.Scale = size
			s.Parent = gui
			fx.tween(s, time or 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			return s
		end
		label(
			0.1,
			0.85,
			0.08,
			if kind == "Sommet"
				then require(config.Text).summit_loot_title[1]
				elseif kind == "Retour" then "CAPSULES  ×" .. #entries
				elseif kind == "Choix" then "POUSSIÈRE • CHOIX"
				elseif kind == "Cadeau" then "CADEAU DE PRÉSENCE"
				else "JOUR 7",
			Ui.gold,
			44
		)
		label(0.94, 0.7, 0.05, "👆 Toucher pour passer", white)
		-- 1. Suspense : halo de la couleur de la rareté, capsule qui tremble de plus en plus fort et monte.
		local glow = center(box(cover, "Frame", scale(0.5, 0.5), scale(0.5, 0.5), rarity.color))
		glow.UICorner.CornerRadius = UDim.new(0.5, 0)
		glow.BackgroundTransparency = 0.75
		Instance.new("UIAspectRatioConstraint").Parent = glow
		pop(glow, 0.3, 1)
		local egg = center(box(cover, "Frame", scale(0.5, 0.56), scale(0.4, 0.3), white))
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 0.74
		aspect.Parent = egg
		egg.UICorner.CornerRadius = UDim.new(0.5, 0)
		egg.UIStroke.Thickness = 5
		box(egg, "Frame", scale(0, 0.42), scale(1, 0.16), rarity.color)
		local eggScale = pop(egg, 0.4)
		local suspense = 0.6 + rarity.index * 0.08
		local start, ticks = os.clock(), 0
		while cover.Parent and os.clock() - start < suspense do
			local t = (os.clock() - start) / suspense
			egg.Rotation = math.sin(t * suspense * 50) * (6 + 18 * t)
			egg.Position = scale(0.5 + math.sin(t * 90) * 0.006 * t, 0.56 - 0.08 * t)
			if t * 5 > ticks then
				ticks += 1
				fx.sound("click", nil, 0.8 + ticks * 0.25)
			end
			task.wait()
		end
		-- Légendaire et plus : le temps s'arrête 0,3 s, la capsule enfle avant d'exploser.
		if cover.Parent and rarity.index >= 5 then
			egg.Rotation = 0
			fx.slowmo(rarity.color)
			fx.tween(eggScale, 0.3, { Scale = 1.4 })
			task.wait(0.3)
		end
		if not cover.Parent then
			return
		end
		if rarity.index >= 5 then
			Ui.confetti(screen)
		end
		-- 2. Éclat : flash de la couleur, rayons qui tournent, étincelles (plus nombreuses si rare).
		egg:Destroy()
		fx.sound("capsule")
		fx.sound("reveal", rarity.index, 0.9 + rarity.index * 0.05)
		cover.BackgroundColor3 = white
		fx.tween(cover, 0.5, { BackgroundColor3 = rarity.color:Lerp(ink, 0.75) })
		fx.tween(
			glow,
			0.4,
			{ Position = scale(0.5, 0.42), Size = scale(0.9, 0.9), BackgroundTransparency = 0.85 }
		)
		local rays = center(Instance.new("Frame"))
		rays.BackgroundTransparency = 1
		rays.Position = scale(0.5, 0.42)
		rays.Size = UDim2.fromOffset(0, 0)
		rays.Parent = cover
		for i = 1, 6 + rarity.index do
			local ray = center(box(rays, "Frame", UDim2.new(), UDim2.fromOffset(28, 900), rarity.color))
			ray.BackgroundTransparency = 0.55
			ray.Rotation = i * 180 / (6 + rarity.index)
		end
		fx.tween(rays, 2.4, { Rotation = 90 + rarity.index * 15 }, Enum.EasingStyle.Linear)
		for i = 1, 8 + rarity.index * 4 do
			local angle = math.random() * math.pi * 2
			local far = 0.25 + math.random() * 0.3
			local spark = center(
				box(
					cover,
					"Frame",
					scale(0.5, 0.42),
					UDim2.fromOffset(8 + i % 3 * 4, 8 + i % 3 * 4),
					rarity.color
				)
			)
			spark.UICorner.CornerRadius = UDim.new(0.5, 0)
			spark.Rotation = 45
			fx.tween(spark, 0.5 + math.random() * 0.4, {
				Position = scale(0.5 + far * math.cos(angle), 0.42 + far * math.sin(angle)),
				BackgroundTransparency = 1,
			})
		end
		-- 3. Gain en gros : rareté, nom, « NOUVEAU ! », revenu.
		pop(label(0.3, 0.6, 0.07, item.rarity, rarity.color, 40), 0.3)
		pop(label(0.42, 0.9, 0.14, item.name, white, 64), 0.2, 0.4)
		pop(label(0.56, 0.8, 0.09, string.format("+%.1f $/s", best.rate), Ui.gold, 48), 0.3, 0.45)
		if best.luck then
			local lucky = center(
				box(
					cover,
					"TextLabel",
					scale(0.5, 0.645),
					UDim2.fromOffset(240, 44),
					Ui.green,
					"🍀 Chance x" .. best.luck .. " !"
				)
			)
			lucky.UICorner.CornerRadius = UDim.new(0.5, 0)
			lucky.UITextSizeConstraint.MaxTextSize = 32
			lucky.Rotation = 4
			task.delay(0.25, pop, lucky, 1.6, 0.35)
		end
		local anyNew = false
		for _, entry in entries do
			anyNew = anyNew or entry.new == true
		end
		if anyNew then
			local banner = center(
				box(
					cover,
					"TextLabel",
					scale(0.5, 0.21),
					UDim2.fromOffset(260, 50),
					Ui.red,
					"✨ NOUVEAU ! ✨"
				)
			)
			banner.UICorner.CornerRadius = UDim.new(0.5, 0)
			banner.UIStroke.Thickness = 4
			banner.UITextSizeConstraint.MaxTextSize = 36
			banner.Rotation = -6
			banner.ZIndex = 20
			task.delay(0.15, pop, banner, 1.8, 0.35)
		end
		if #entries > 1 then
			local lines = {}
			for _, entry in entries do
				table.insert(lines, describe(entry):match("^[^\n]*"))
			end
			label(0.72, 0.9, 0.16, table.concat(lines, "\n"), white, 24)
		else
			label(
				0.72,
				0.84,
				0.14,
				(best.new and "+2 Force • " or "Doublon +1 poussière • ") .. lore[best.id],
				white
			)
		end
	end)
end
