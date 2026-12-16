-- Style unique de l'interface, façon simulateurs du top : police FredokaOne, texte blanc cerné de noir,
-- contours UIStroke épais, coins arrondis, boutons « bonbon », rebond au survol et au clic, popups « +X ».
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local fx = require(script.Parent.Effects)
local Ui = {}
local rgb = Color3.fromRGB
Ui.ink, Ui.slate, Ui.blue, Ui.mint, Ui.gold =
	rgb(22, 28, 60), rgb(44, 58, 98), rgb(58, 110, 255), rgb(82, 246, 193), rgb(255, 208, 78)
Ui.pink, Ui.green, Ui.orange, Ui.purple, Ui.red =
	rgb(255, 105, 180), rgb(76, 208, 125), rgb(255, 150, 50), rgb(160, 95, 255), rgb(255, 80, 95)
Ui.font = Enum.Font.FredokaOne
local white, black, outline = Color3.new(1, 1, 1), Color3.new(0, 0, 0), rgb(14, 16, 34)

function Ui.tween(obj, time, goal, style)
	TweenService
		:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
		:Play()
end

-- Rebond au survol et au clic (pas sur les éléments pleine largeur : fonds, lignes de liste).
function Ui.bounce(button)
	-- Son dès l'appui : retour en moins de 0,1 s, avant même le relâché.
	button.MouseButton1Down:Connect(function()
		fx.sound("click")
	end)
	if button.Size.X.Scale >= 1 then
		return
	end
	local size = Instance.new("UIScale")
	size.Name = "Bounce"
	size.Parent = button
	local function to(value)
		Ui.tween(size, 0.18, { Scale = value }, Enum.EasingStyle.Back)
	end
	button.MouseEnter:Connect(function()
		to(1.08)
	end)
	button.MouseLeave:Connect(function()
		to(1)
	end)
	button.MouseButton1Down:Connect(function()
		to(0.9)
	end)
	button.MouseButton1Up:Connect(function()
		to(1.08)
	end)
end

-- Brique de base : fond arrondi + contour épais plus sombre que le fond ; avec un texte, texte blanc cerné.
function Ui.box(parent, class, pos, size, color, caption)
	local gui = Instance.new(class)
	gui.BorderSizePixel = 0
	gui.Position = pos
	gui.Size = size
	gui.BackgroundColor3 = color
	if caption then
		gui.Text = caption
		gui.Font = Ui.font
		gui.TextColor3 = white
		gui.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 22
		limit.Parent = gui
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.PaddingTop = UDim.new(0, 3)
		padding.PaddingBottom = UDim.new(0, 3)
		padding.Parent = gui
		-- Contour du texte (UIStroke sur le texte) : lisible sur n'importe quel fond, même le ciel.
		local line = Instance.new("UIStroke")
		line.Name = "Outline"
		line.Color = outline
		line.Thickness = 2
		line.LineJoinMode = Enum.LineJoinMode.Round
		line.Parent = gui
		gui:GetPropertyChangedSignal("TextTransparency"):Connect(function()
			line.Transparency = gui.TextTransparency
		end)
	end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 3
	stroke.Color = color:Lerp(black, 0.6)
	stroke.Parent = gui
	-- Le contour suit le fond : fondus, étiquettes sans fond, bouton qui change de couleur.
	gui:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		stroke.Transparency = gui.BackgroundTransparency
	end)
	gui:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		stroke.Color = gui.BackgroundColor3:Lerp(black, 0.6)
	end)
	if gui:IsA("GuiButton") then
		gui.AutoButtonColor = false
		-- Bouton « bonbon » : haut clair, bas plus sombre.
		local shade = Instance.new("UIGradient")
		shade.Rotation = 90
		shade.Color = ColorSequence.new(white, rgb(196, 196, 212))
		shade.Parent = gui
		Ui.bounce(gui)
	end
	gui.Parent = parent
	return gui
end

function Ui.center(gui)
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	return gui
end

-- Texte sans fond, cerné (titres, chiffres, popups) ; plus le texte est gros, plus le contour est épais.
function Ui.text(parent, pos, size, caption, color, max)
	local label = Ui.box(parent, "TextLabel", pos, size, Ui.ink, caption)
	label.BackgroundTransparency = 1
	label.TextColor3 = color or white
	label.UITextSizeConstraint.MaxTextSize = max or 22
	label.Outline.Thickness = math.clamp((max or 22) / 11, 2, 5)
	return label
end

-- Pastille d'info arrondie (revenu, prochaine couche, boosts, messages).
function Ui.chip(parent, pos, size, color)
	local chip = Ui.center(Ui.box(parent, "TextLabel", pos, size, Ui.slate, ""))
	chip.UICorner.CornerRadius = UDim.new(0.5, 0)
	chip.TextColor3 = color or white
	return chip
end

-- Barre de progression arrondie : fond, remplissage (taille X = progression) et texte par-dessus.
function Ui.bar(parent, pos, size, color)
	local track = Ui.center(Ui.box(parent, "Frame", pos, size, Ui.ink))
	track.UICorner.CornerRadius = UDim.new(0.5, 0)
	local fill = Ui.box(track, "Frame", UDim2.new(), UDim2.fromScale(0, 1), color)
	fill.UICorner.CornerRadius = UDim.new(0.5, 0)
	fill.UIStroke.Enabled = false
	local label = Ui.text(track, UDim2.new(), UDim2.fromScale(1, 1), "")
	label.ZIndex = 2
	return track, fill, label
end

-- Réduit un bloc sur les écrans bas (téléphone à l'horizontale), jamais sous 60 % ;
-- need = hauteur d'écran en dessous de laquelle on commence à réduire.
function Ui.fit(gui, need)
	local screen = gui:FindFirstAncestorOfClass("ScreenGui")
	local fit = Instance.new("UIScale")
	fit.Name = "Fit"
	fit.Parent = gui
	local function resize()
		fit.Scale = math.clamp(screen.AbsoluteSize.Y / need, 0.6, 1)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
end

-- Message temporaire qui apparaît avec un petit rebond.
function Ui.flash(gui, caption, color, duration)
	gui.Text = caption
	gui.TextColor3 = color or Ui.gold
	gui.Visible = true
	local pop = gui:FindFirstChild("Pop") or Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Scale = 0.6
	pop.Parent = gui
	Ui.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	local serial = (gui:GetAttribute("Serial") or 0) + 1
	gui:SetAttribute("Serial", serial)
	task.delay(duration, function()
		if gui:GetAttribute("Serial") == serial then
			gui.Visible = false
		end
	end)
end

-- « +X » qui jaillit, monte et s'efface au-dessus d'un élément de l'écran.
function Ui.popup(anchor, caption, color)
	local screen = anchor:FindFirstAncestorOfClass("ScreenGui")
	if not screen or not anchor.Visible then
		return
	end
	local at, size = anchor.AbsolutePosition, anchor.AbsoluteSize
	local start = UDim2.fromOffset(at.X + size.X * (0.3 + 0.4 * math.random()), at.Y + size.Y)
	local label = Ui.center(Ui.text(screen, start, UDim2.fromOffset(200, 44), caption, color or Ui.gold, 34))
	label.ZIndex = 40
	label.Rotation = math.random(-8, 8)
	local pop = Instance.new("UIScale")
	pop.Scale = 0.4
	pop.Parent = label
	Ui.tween(pop, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	Ui.tween(label, 0.9, { Position = start - UDim2.fromOffset(0, 80) })
	task.delay(0.55, Ui.tween, label, 0.35, { TextTransparency = 1 })
	Debris:AddItem(label, 1)
end

-- Pluie de confettis depuis le haut du centre : fête une étape réussie.
function Ui.confetti(screen)
	local colors = { Ui.gold, Ui.pink, Ui.mint, Ui.blue, Ui.orange, Ui.purple }
	for i = 1, 36 do
		local bit = Instance.new("Frame")
		bit.BorderSizePixel = 0
		bit.AnchorPoint = Vector2.new(0.5, 0.5)
		bit.Size = UDim2.fromOffset(math.random(8, 13), math.random(14, 22))
		bit.BackgroundColor3 = colors[i % #colors + 1]
		bit.Position = UDim2.fromScale(0.5, 0.32)
		bit.Rotation = math.random(0, 360)
		bit.ZIndex = 30
		bit.Parent = screen
		local x = math.random() - 0.5
		Ui.tween(bit, 0.3, { Position = UDim2.fromScale(0.5 + x * 0.5, 0.12 - 0.1 * math.random()) })
		task.delay(
			0.3,
			Ui.tween,
			bit,
			1.3,
			{ Position = UDim2.fromScale(0.5 + x, 1.1), Rotation = bit.Rotation + 540 }
		)
		Debris:AddItem(bit, 1.7)
	end
end

-- Compteur qui roule jusqu'à la nouvelle valeur (instant = sans animation, pour les mises à jour par frame).
local rolling = {}
function Ui.roll(label, value, suffix, instant)
	suffix = suffix or ""
	local number = label:FindFirstChild("Roll")
	if not number then
		number = Instance.new("NumberValue")
		number.Name = "Roll"
		number.Value = value
		number.Parent = label
		number.Changed:Connect(function(current)
			label.Text = Ui.short(current) .. label:GetAttribute("Suffix")
		end)
		label.Destroying:Connect(function()
			rolling[label] = nil
		end)
	end
	label:SetAttribute("Suffix", suffix)
	if rolling[label] then
		rolling[label]:Cancel()
		rolling[label] = nil
	end
	if instant or number.Value == value then
		number.Value = value
		label.Text = Ui.short(value) .. suffix
		return
	end
	if value > number.Value then
		Ui.pop(label, 1.35)
	end
	rolling[label] = TweenService:Create(number, TweenInfo.new(0.6, Enum.EasingStyle.Quad), { Value = value })
	rolling[label]:Play()
end

-- Petit « pop » : l'élément gonfle puis revient en rebond.
function Ui.pop(gui, size)
	local pop = gui:FindFirstChild("Pop") or Instance.new("UIScale")
	pop.Name = "Pop"
	pop.Scale = size
	pop.Parent = gui
	Ui.tween(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
end

-- Gains qui volent du centre de l'écran vers le compteur, qui pop à chaque arrivée.
function Ui.fly(target, icon, count)
	local screen = target:FindFirstAncestorOfClass("ScreenGui")
	if not screen or not target.Parent.Visible then
		return
	end
	local goal = target.AbsolutePosition + target.AbsoluteSize / 2
	local from = screen.AbsoluteSize / 2
	for i = 1, count do
		local coin = Instance.new("TextLabel")
		coin.AnchorPoint = Vector2.new(0.5, 0.5)
		coin.BackgroundTransparency = 1
		coin.Size = UDim2.fromOffset(40, 40)
		coin.Font = Ui.font
		coin.TextScaled = true
		coin.Text = icon
		coin.ZIndex = 41
		local start = from + Vector2.new(math.random(-90, 90), math.random(-50, 60))
		coin.Position = UDim2.fromOffset(start.X, start.Y)
		coin.Parent = screen
		Ui.pop(coin, 0.3)
		task.delay(0.12 + i * 0.05, function()
			TweenService:Create(coin, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromOffset(goal.X, goal.Y),
				Size = UDim2.fromOffset(26, 26),
			}):Play()
			task.delay(0.45, function()
				coin:Destroy()
				Ui.pop(target.Parent, 1.12)
				fx.sound("coin", nil, 1 + i * 0.06)
			end)
		end)
	end
end

-- Moment fort (record) : flash plein écran, texte qui vibre en couleurs, confettis, son.
function Ui.celebrate(label, color)
	local screen = label:FindFirstAncestorOfClass("ScreenGui")
	local wash = Ui.box(screen, "Frame", UDim2.new(), UDim2.fromScale(1, 1), color)
	wash.ZIndex = 29
	wash.BackgroundTransparency = 0.25
	Ui.tween(wash, 0.5, { BackgroundTransparency = 1 })
	Debris:AddItem(wash, 0.55)
	Ui.confetti(screen)
	fx.sound("perfect")
	fx.shake(0.5, 0.3)
	Ui.pop(label, 1.4)
	local base, start = label.TextColor3, os.clock()
	local connection
	connection = game:GetService("RunService").Heartbeat:Connect(function()
		local t = os.clock() - start
		if t > 1.4 or not label.Parent then
			connection:Disconnect()
			label.TextColor3 = base
			label.Rotation = 0
			return
		end
		label.TextColor3 = Color3.fromHSV(t * 2.5 % 1, 0.55, 1)
		label.Rotation = math.sin(t * 40) * 2 * (1 - t / 1.4)
	end)
end

-- Colonne de gros boutons ronds à gauche (icône + texte), réduite si l'écran est bas (mobile).
function Ui.column(screen)
	local column = Instance.new("Frame")
	column.Name = "Menu"
	column.BackgroundTransparency = 1
	column.AnchorPoint = Vector2.new(0, 0.5)
	column.Position = UDim2.new(0, 18, 0.5, 0)
	column.Size = UDim2.fromOffset(68, 400)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 16)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = column
	column.Parent = screen
	Ui.fit(column, 460)
	return column
end

-- Nombres courts façon simulateur : 1 234 → 1.2K, 5 600 000 → 5.6M.
function Ui.short(n)
	n = math.floor(n)
	for _, unit in { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } } do
		if math.abs(n) >= unit[1] then
			return (string.format("%.1f", n / unit[1]):gsub("%.0$", "")) .. unit[2]
		end
	end
	return tostring(n)
end

-- Compteur du haut : pastille sombre, rond coloré avec l'icône à cheval à gauche ; renvoie le nombre.
function Ui.counter(parent, pos, icon, color)
	local pill = Ui.center(Ui.box(parent, "Frame", pos, UDim2.fromOffset(164, 46), Ui.ink))
	pill.UICorner.CornerRadius = UDim.new(0.5, 0)
	local badge =
		Ui.center(Ui.box(pill, "TextLabel", UDim2.new(0, 6, 0.5, 0), UDim2.fromOffset(56, 56), color, icon))
	badge.UICorner.CornerRadius = UDim.new(0.5, 0)
	badge.UITextSizeConstraint.MaxTextSize = 32
	badge.ZIndex = 2
	return Ui.text(pill, UDim2.fromOffset(34, 0), UDim2.new(1, -40, 1, 0), "…", color, 30)
end

-- Fenêtre centrée (panneaux, boutique) : onglet de titre à cheval sur le bord haut, de la couleur du bouton
-- qui l'ouvre, et gros bouton rouge pour fermer dans le coin.
function Ui.window(parent, pos, size, caption, color)
	color = color or Ui.blue
	local frame = Ui.center(Ui.box(parent, "Frame", pos, size, Ui.ink))
	frame.Visible = false
	frame.UICorner.CornerRadius = UDim.new(0, 18)
	frame.UIStroke.Thickness = 4
	local title = Ui.center(
		Ui.box(frame, "TextLabel", UDim2.new(0.5, 0, 0, 2), UDim2.new(0.72, 0, 0, 46), color, caption)
	)
	title.UICorner.CornerRadius = UDim.new(0.5, 0)
	title.UITextSizeConstraint.MaxTextSize = 30
	title.ZIndex = 3
	local close =
		Ui.center(Ui.box(frame, "TextButton", UDim2.new(1, -8, 0, 8), UDim2.fromOffset(50, 50), Ui.red, "X"))
	close.UICorner.CornerRadius = UDim.new(0.5, 0)
	close.UITextSizeConstraint.MaxTextSize = 30
	close.ZIndex = 3
	-- Apparition en rebond à chaque ouverture.
	local pop = Instance.new("UIScale")
	pop.Parent = frame
	frame:GetPropertyChangedSignal("Visible"):Connect(function()
		if frame.Visible then
			pop.Scale = 0.7
			Ui.tween(pop, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	return frame, title, close
end

-- Gros bouton rond de la colonne de gauche : icône dedans, nom en dessous.
function Ui.menuButton(column, order, color, icon, caption)
	local button = Ui.box(column, "TextButton", UDim2.new(), UDim2.fromOffset(64, 64), color, icon)
	button.LayoutOrder = order
	button.UICorner.CornerRadius = UDim.new(0.5, 0)
	button.UIStroke.Thickness = 4
	button.UITextSizeConstraint.MaxTextSize = 36
	button.UIPadding.PaddingTop = UDim.new(0, 6)
	button.UIPadding.PaddingBottom = UDim.new(0, 18)
	local label =
		Ui.center(Ui.text(button, UDim2.new(0.5, 0, 1, -2), UDim2.fromOffset(96, 26), caption, white, 22))
	label.Name = "Caption"
	label.ZIndex = 2
	return button
end

-- Pastille rouge « ! » qui sautille sur un bouton quand quelque chose l'attend (cadeau, achat possible…).
function Ui.alert(button, on)
	local dot = button:FindFirstChild("Alert")
	if not dot then
		dot = Ui.center(
			Ui.box(button, "TextLabel", UDim2.new(1, -6, 0, 6), UDim2.fromOffset(26, 26), Ui.red, "!")
		)
		dot.Name = "Alert"
		dot.UICorner.CornerRadius = UDim.new(0.5, 0)
		dot.UIPadding.PaddingLeft = UDim.new()
		dot.UIPadding.PaddingRight = UDim.new()
		dot.ZIndex = 5
		dot.Visible = false
		local hop = Instance.new("UIScale")
		hop.Parent = dot
		TweenService:Create(
			hop,
			TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = 1.25 }
		):Play()
	end
	dot.Visible = on
end

return Ui
