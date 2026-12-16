-- Style unique de l'interface : police FredokaOne, textes à gros contour noir, boutons ronds « bombés »,
-- coins arrondis, rebond au survol et au clic, popups « +X », pastilles « ! ».
local TweenService = game:GetService("TweenService")
local fx = require(script.Parent.Effects)
local Ui = {}
local rgb = Color3.fromRGB
Ui.ink, Ui.slate, Ui.blue, Ui.mint, Ui.gold =
	rgb(22, 28, 60), rgb(44, 58, 98), rgb(58, 110, 255), rgb(82, 246, 193), rgb(255, 208, 78)
Ui.pink, Ui.green, Ui.orange, Ui.purple, Ui.red =
	rgb(255, 105, 180), rgb(76, 208, 125), rgb(255, 150, 50), rgb(160, 95, 255), rgb(255, 80, 95)
Ui.font = Enum.Font.FredokaOne
local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

function Ui.tween(obj, time, goal, style)
	TweenService
		:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
		:Play()
end

-- Un seul UIScale par élément : Roblox n'en applique qu'un, deux se gêneraient (rebond + pop).
local function scaler(gui)
	local size = gui:FindFirstChildOfClass("UIScale")
	if not size then
		size = Instance.new("UIScale")
		size.Parent = gui
	end
	return size
end

-- Vraiment à l'écran : l'élément et tous ses parents visibles, et rattaché à un écran.
function Ui.shown(gui)
	while gui and gui:IsA("GuiObject") do
		if not gui.Visible then
			return false
		end
		gui = gui.Parent
	end
	return gui ~= nil
end

-- Contour noir épais autour du texte (code des simulateurs), qui s'efface avec le texte.
local function outline(label, thickness)
	label.TextStrokeTransparency = 1
	local stroke = Instance.new("UIStroke")
	stroke.Name = "Contour"
	stroke.Thickness = thickness or 2
	stroke.Color = black
	stroke.Parent = label
	label:GetPropertyChangedSignal("TextTransparency"):Connect(function()
		stroke.Transparency = label.TextTransparency
	end)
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
	local size = scaler(button)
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
		-- Texte long : sur deux lignes plutôt qu'en tout petit (téléphone).
		gui.TextWrapped = true
		outline(gui)
		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = 22
		limit.Parent = gui
		local padding = Instance.new("UIPadding")
		padding.PaddingLeft = UDim.new(0, 6)
		padding.PaddingRight = UDim.new(0, 6)
		padding.PaddingTop = UDim.new(0, 2)
		padding.PaddingBottom = UDim.new(0, 2)
		padding.Parent = gui
	end
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Thickness = 3
	stroke.Color = color:Lerp(black, 0.6)
	stroke.Parent = gui
	-- Le contour suit la transparence du fond (fondus, étiquettes sans fond).
	gui:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		stroke.Transparency = gui.BackgroundTransparency
	end)
	if gui:IsA("GuiButton") then
		gui.AutoButtonColor = false
		-- Bouton « bombé » : bas assombri (le dégradé teinte aussi le texte, donc seulement sous le milieu) ;
		-- on distingue d'un coup d'œil ce qui se touche.
		local shine = Instance.new("UIGradient")
		shine.Rotation = 90
		shine.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, white),
			ColorSequenceKeypoint.new(0.55, white),
			ColorSequenceKeypoint.new(1, rgb(180, 180, 180)),
		})
		shine.Parent = gui
		Ui.bounce(gui)
	end
	gui.Parent = parent
	return gui
end

function Ui.center(gui)
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	return gui
end

-- Petit « pop » : l'élément gonfle (ou rapetisse) puis revient en rebond ; renvoie son UIScale.
function Ui.pop(gui, size, time)
	local pop = scaler(gui)
	pop.Scale = size
	Ui.tween(pop, time or 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	return pop
end

-- Message temporaire qui apparaît avec un petit rebond.
function Ui.flash(gui, caption, color, duration)
	gui.Text = caption
	gui.TextColor3 = color or Ui.gold
	gui.Visible = true
	Ui.pop(gui, 0.6, 0.3)
	local serial = (gui:GetAttribute("Serial") or 0) + 1
	gui:SetAttribute("Serial", serial)
	task.delay(duration, function()
		if gui:GetAttribute("Serial") == serial then
			gui.Visible = false
		end
	end)
end

-- « +X » qui monte et s'efface au-dessus d'un élément de l'écran.
function Ui.popup(anchor, caption, color)
	local screen = anchor:FindFirstAncestorOfClass("ScreenGui")
	if not screen or not Ui.shown(anchor) then
		return
	end
	local at, size = anchor.AbsolutePosition, anchor.AbsoluteSize
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromOffset(170, 40)
	label.Position = UDim2.fromOffset(at.X + size.X * (0.3 + 0.4 * math.random()), at.Y + size.Y)
	label.Font = Ui.font
	label.TextScaled = true
	label.Text = caption
	label.TextColor3 = color or Ui.gold
	label.ZIndex = 40
	outline(label, 2.5)
	label.Parent = screen
	Ui.pop(label, 0.4, 0.25)
	Ui.tween(label, 0.9, { Position = label.Position - UDim2.fromOffset(0, 70) })
	task.delay(0.5, Ui.tween, label, 0.4, { TextTransparency = 1 })
	game:GetService("Debris"):AddItem(label, 1)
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
		game:GetService("Debris"):AddItem(bit, 1.7)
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

-- Gains qui volent du centre de l'écran vers le compteur, qui pop à chaque arrivée.
function Ui.fly(target, icon, count)
	local screen = target:FindFirstAncestorOfClass("ScreenGui")
	if not screen or not Ui.shown(target) then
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
	game:GetService("Debris"):AddItem(wash, 0.55)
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
	column.Position = UDim2.new(0, 16, 0.5, 10)
	column.Size = UDim2.fromOffset(64, 360)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 14)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Parent = column
	local fit = scaler(column)
	-- Téléphone (~300 px de haut) : la colonne occupe presque toute la hauteur, légendes encore lisibles.
	local function resize()
		fit.Scale = math.clamp((screen.AbsoluteSize.Y - 50) / 370, 0.6, 1)
	end
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	column.Parent = screen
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

-- Compteur du haut : pastille sombre + rond coloré avec icône ; renvoie l'étiquette du nombre.
function Ui.counter(parent, pos, icon, color)
	local pill = Ui.center(Ui.box(parent, "Frame", pos, UDim2.fromOffset(150, 44), Ui.ink))
	pill.UICorner.CornerRadius = UDim.new(0.5, 0)
	local badge =
		Ui.center(Ui.box(pill, "TextLabel", UDim2.new(0, 4, 0.5, 0), UDim2.fromOffset(52, 52), color, icon))
	badge.UICorner.CornerRadius = UDim.new(0.5, 0)
	badge.UITextSizeConstraint.MaxTextSize = 30
	badge.ZIndex = 2
	local value = Ui.box(pill, "TextLabel", UDim2.fromOffset(32, 0), UDim2.new(1, -38, 1, 0), Ui.ink, "…")
	value.BackgroundTransparency = 1
	value.TextColor3 = color
	value.TextWrapped = false
	value.UITextSizeConstraint.MaxTextSize = 30
	return value
end

-- Fenêtre centrée (panneaux, boutique) : titre doré + bouton rouge pour fermer.
function Ui.window(parent, pos, size, caption)
	local frame = Ui.center(Ui.box(parent, "Frame", pos, size, Ui.ink))
	frame.Visible = false
	frame.UICorner.CornerRadius = UDim.new(0, 18)
	frame.UIStroke.Thickness = 4
	local title =
		Ui.box(frame, "TextLabel", UDim2.fromOffset(10, 6), UDim2.new(1, -66, 0, 42), Ui.slate, caption)
	title.TextColor3 = Ui.gold
	title.UITextSizeConstraint.MaxTextSize = 28
	local close = Ui.box(frame, "TextButton", UDim2.new(1, -50, 0, 6), UDim2.fromOffset(42, 42), Ui.red, "X")
	close.UICorner.CornerRadius = UDim.new(0.5, 0)
	close.UITextSizeConstraint.MaxTextSize = 28
	-- Apparition en rebond à chaque ouverture.
	frame:GetPropertyChangedSignal("Visible"):Connect(function()
		if frame.Visible then
			Ui.pop(frame, 0.7, 0.3)
		end
	end)
	return frame, title, close
end

function Ui.menuButton(column, order, color, icon, caption)
	local button = Ui.box(column, "TextButton", UDim2.new(), UDim2.fromOffset(60, 60), color, icon)
	button.LayoutOrder = order
	button.UICorner.CornerRadius = UDim.new(0.5, 0)
	button.UITextSizeConstraint.MaxTextSize = 34
	button.UIPadding.PaddingTop = UDim.new(0, 8)
	button.UIPadding.PaddingBottom = UDim.new(0, 16)
	local label = Instance.new("TextLabel")
	label.Name = "Caption"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.new(0.5, 0, 1, -4)
	label.Size = UDim2.fromOffset(90, 24)
	label.BackgroundTransparency = 1
	label.Font = Ui.font
	label.TextScaled = true
	label.Text = caption
	label.TextColor3 = white
	outline(label, 2)
	label.Parent = button
	return button
end

-- Pastille rouge « ! » qui pulse sur un bouton rond : un cadeau, un palier ou un achat attend le joueur.
function Ui.alert(button, on)
	local dot = button:FindFirstChild("Alerte")
	if not dot and on then
		dot = Ui.center(
			Ui.box(button, "TextLabel", UDim2.new(1, -6, 0, 6), UDim2.fromOffset(26, 26), Ui.red, "!")
		)
		dot.Name = "Alerte"
		dot.UICorner.CornerRadius = UDim.new(0.5, 0)
		dot.UIStroke.Color = white
		dot.UIPadding:Destroy()
		TweenService:Create(
			scaler(dot),
			TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Scale = 1.25 }
		):Play()
	end
	if dot then
		dot.Visible = on
	end
end

return Ui
