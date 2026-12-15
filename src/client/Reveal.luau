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
		"%s • %s %s • %s\n%.1f $/s • %s",
		item.name,
		symbol,
		item.rarity,
		entry.new and "NOUVEAU +2 Force" or "Doublon +1 poussière",
		entry.rate,
		require(config.Layers)[item.layer].name
	)
end
return function(screen, events)
	local box, center, flash = Ui.box, Ui.center, Ui.flash
	local invite = center(
		box(
			screen,
			"TextButton",
			UDim2.new(0.5, 0, 1, -175),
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
	local card = center(box(screen, "TextLabel", scale(0.5, 0.86), UDim2.new(0.5, 0, 0, 56), ink, ""))
	card.Visible = false
	local news =
		center(box(screen, "TextLabel", UDim2.new(0.5, 0, 0, 182), UDim2.new(0.6, 0, 0, 34), ink, ""))
	news.ZIndex = 30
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
		fx.sound("capsule")
		if kind == "Vol" then
			flash(card, describe(best), rarity.color, 1.5)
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
		game:GetService("Debris"):AddItem(cover, 1.95)
		local function label(y, w, h, text, color)
			local obj = center(box(cover, "TextLabel", scale(0.5, y), scale(w, h), ink, text))
			obj.BackgroundTransparency = 1
			obj.TextColor3 = color
			obj.TextWrapped = true
			return obj
		end
		label(
			0.14,
			0.85,
			0.09,
			if kind == "Sommet"
				then require(config.Text).summit_loot_title[1]
				elseif kind == "Retour" then "CAPSULES  ×" .. #entries
				elseif kind == "Choix" then "POUSSIÈRE • CHOIX"
				else "JOUR 7",
			white
		)
		label(0.92, 0.7, 0.06, "Toucher pour passer", white)
		local egg = center(box(cover, "Frame", scale(0.5, 0.48), scale(0.45, 0.32), white))
		local aspect = Instance.new("UIAspectRatioConstraint")
		aspect.AspectRatio = 0.74
		aspect.Parent = egg
		egg.UICorner.CornerRadius = UDim.new(0.5, 0)
		box(egg, "Frame", scale(0, 0.42), scale(1, 0.16), rarity.color)
		local start = os.clock()
		while cover.Parent and os.clock() - start < 0.24 + rarity.index * 0.065 do
			egg.Rotation = math.sin((os.clock() - start) * 55) * 17
			task.wait()
		end
		if not cover.Parent then
			return
		end
		egg:Destroy()
		fx.sound("reveal", rarity.index)
		cover.BackgroundColor3 = rarity.color
		fx.tween(cover, 0.42, { BackgroundColor3 = ink })
		for i = 1, 16 do
			local angle = i * math.pi / 8
			local spark = center(box(cover, "Frame", scale(0.5, 0.5), UDim2.fromOffset(10, 10), rarity.color))
			fx.tween(spark, 0.5, {
				Position = scale(0.5 + 0.48 * math.cos(angle), 0.5 + 0.46 * math.sin(angle)),
				BackgroundTransparency = 1,
			})
		end
		for i, entry in entries do
			local obj = items[entry.id]
			local name = label(
				0.24 + (i - 0.5) * 0.4 / #entries,
				0.94,
				0.36 / #entries,
				describe(entry),
				rarities[obj.rarity].color
			)
			name.UITextSizeConstraint.MaxTextSize = 32
			local pulse = Instance.new("UIScale")
			pulse.Scale = 0.5
			pulse.Parent = name
			fx.tween(pulse, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		label(0.75, 0.84, 0.21, lore[best.id], white)
	end)
end
