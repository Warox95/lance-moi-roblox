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
	local reward = if entry.new then "NOUVEAU • +2 XP" else "+1 poussière"
	local luck = if entry.luck then "  🍀 ×" .. entry.luck else ""
	return string.format("%s • %s\n%s • %.1f $/s%s", item.name, item.rarity, reward, entry.rate, luck)
end
return function(screen, events, header, toast)
	local box, center, flash = Ui.box, Ui.center, Ui.flash
	local invite = center(
		box(
			screen,
			"TextButton",
			UDim2.new(0.5, 0, 0, 196),
			UDim2.fromOffset(200, 42),
			Ui.pink,
			"👋 Inviter des amis"
		)
	)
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
	local card =
		center(box(screen, "TextLabel", UDim2.new(0.5, 0, 1, -48), UDim2.fromOffset(390, 78), ink, ""))
	card.Name = "Trouvaille"
	card.ZIndex = 8
	card.Visible = false
	card.UIPadding.PaddingLeft = UDim.new(0, 74)
	local function resize()
		local w, h = screen.AbsoluteSize.X, screen.AbsoluteSize.Y
		card.Size = UDim2.fromOffset(math.min(425, if w < 490 then w - 24 else w - 228), 78)
		card.Position = UDim2.new(0.5, 0, 1, if w < 490 then -164 else -48)
		invite.Position = UDim2.new(0.5, 0, 0, if h < 450 then 120 else 202)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	local rainbow = Instance.new("UIGradient")
	local keys = {}
	for i = 0, 6 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 0.64, 1)))
	end
	rainbow.Color = ColorSequence.new(keys)
	rainbow.Enabled = false
	rainbow.Parent = toast
	events.News.OnClientEvent:Connect(function(message, color, cosmic)
		rainbow.Enabled = cosmic == true
		flash(toast, message, cosmic and white or color, 3)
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
			task.delay(3, function()
				if header.Visible and not screen:FindFirstChild("Reveal") then
					flash(invite, "👋 Inviter des amis", white, 5)
				end
			end)
		end
		if kind == "Vol" then
			fx.sound("capsule")
			if rarity.index >= 5 then
				fx.slowmo(rarity.color)
			end
			local old = card:FindFirstChildOfClass("ViewportFrame")
			if old then
				old:Destroy()
			end
			local view = Ui.portrait(card, item, true)
			view.Position = UDim2.fromOffset(-72, 0)
			view.Size = UDim2.fromOffset(72, 72)
			card.UIStroke.Color = rarity.color
			flash(card, describe(best), rarity.color, 1.5)
			return
		end
		local previous = screen:FindFirstChild("Reveal")
		if previous then
			previous:Destroy()
		end
		local cover = box(screen, "TextButton", scale(0, 0), scale(1, 1), ink)
		cover.Text = ""
		cover.Name = "Reveal"
		cover.ZIndex = 15
		cover.AutoButtonColor = false
		cover.BackgroundTransparency = 0.08
		cover.Activated:Connect(function()
			cover:Destroy()
		end)
		-- Tout le moment dure moins de 3 s ; un clic le passe.
		game:GetService("Debris"):AddItem(cover, 2.9)
		local function label(y, w, h, text, color)
			local obj = center(box(cover, "TextLabel", scale(0.5, y), scale(w, h), ink, text))
			obj.BackgroundTransparency = 1
			obj.TextColor3 = color
			obj.TextWrapped = true
			return obj
		end
		local function pop(gui, size, time)
			if not gui.Parent then
				return
			end
			local s = Instance.new("UIScale")
			s.Scale = size
			s.Parent = gui
			fx.tween(s, time or 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			return s
		end
		label(
			0.06,
			0.85,
			0.10,
			if kind == "Sommet"
				then require(config.Text).summit_loot_title[1]
				elseif kind == "Retour" then "CAPSULES  ×" .. #entries
				elseif kind == "Choix" then "POUSSIÈRE • CHOIX"
				elseif kind == "Cadeau" then "CADEAU DE PRÉSENCE"
				else "JOUR 7",
			white
		)
		label(0.95, 0.7, 0.09, "Toucher pour passer", white)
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
		-- 3. Le portrait, le nom et les gains ont chacun leur place, même en paysage.
		local portrait = center(Ui.portrait(cover, item, true))
		portrait.Size = scale(0.62, 0.35)
		portrait.Position = scale(0.5, 0.29)
		pop(portrait, 0.15, 0.35)
		local tag =
			label(0.51, 0.94, 0.09, (best.new and "✨ NOUVEAU • " or "") .. item.rarity, rarity.color)
		tag.UITextSizeConstraint.MaxTextSize = 34
		pop(tag, 0.3)
		local name = label(0.62, 0.94, 0.13, item.name, white)
		name.UITextSizeConstraint.MaxTextSize = 56
		pop(name, 0.2, 0.4)
		local reward = if best.new then "+2 XP" else "+1 poussière"
		local gain = label(0.745, 0.94, 0.11, string.format("+%.1f $/s  •  %s", best.rate, reward), Ui.gold)
		gain.UITextSizeConstraint.MaxTextSize = 38
		pop(gain, 0.3, 0.45)
		local detail = if screen.AbsoluteSize.Y >= 640 and screen.AbsoluteSize.X >= 720
			then lore[best.id] or item.desc
			else item.desc
		if #entries > 1 then
			local others = {}
			for _, entry in entries do
				if entry ~= best then
					table.insert(others, items[entry.id].name)
				end
			end
			detail = "+ " .. table.concat(others, "  •  ")
		end
		if best.luck then
			detail = "🍀 Chance ×" .. best.luck .. "  •  " .. detail
		end
		label(0.85, 0.94, 0.1, detail, white)
	end)
end
