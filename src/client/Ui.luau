-- Style unique de l'interface : police FredokaOne, contours épais, coins arrondis, rebond, popups « +X ».
local TweenService = game:GetService("TweenService")
local fx = require(script.Parent.Effects)
local Creatures = require(game:GetService("ReplicatedStorage").Shared.Creatures)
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

-- Un seul UIScale par bouton, y compris si une récompense le fait rebondir.
function Ui.bounce(button)
	local size = Instance.new("UIScale")
	size.Name = "Pop"
	size.Parent = button
	local hover = if button.Size.X.Scale >= 0.5 then 1.025 else 1.07
	local function to(value)
		Ui.tween(size, 0.18, { Scale = value }, Enum.EasingStyle.Back)
	end
	button.MouseEnter:Connect(function()
		to(hover)
	end)
	button.MouseLeave:Connect(function()
		to(1)
	end)
	button.MouseButton1Down:Connect(function()
		fx.sound("click")
		to(0.9)
	end)
	button.MouseButton1Up:Connect(function()
		to(1)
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
		gui.TextStrokeColor3 = Ui.ink:Lerp(black, 0.55)
		gui.TextStrokeTransparency = 0.12
		gui.TextScaled = true
		gui.TextWrapped = true
		local limit = Instance.new("UITextSizeConstraint")
		limit.MinTextSize = 14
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
	stroke.Color = Ui.ink:Lerp(black, 0.42)
	stroke.Parent = gui
	-- Le contour suit la transparence du fond (fondus, étiquettes sans fond).
	gui:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function()
		stroke.Transparency = gui.BackgroundTransparency
	end)
	if gui:IsA("GuiButton") then
		gui.AutoButtonColor = false
		if caption ~= nil then
			Ui.bounce(gui)
		end
	end
	gui.Parent = parent
	return gui
end

-- Même portrait pour le Carnet, les compagnons et l'ouverture des capsules.
function Ui.portrait(parent, item, seen)
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient = rgb(195, 195, 205)
	view.LightDirection = Vector3.new(-0.5, -1, 1)
	view.ImageColor3 = if seen then white else black
	local model = Creatures.build(item, CFrame.identity)
	local center, size = model:GetBoundingBox()
	model.Parent = view
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.CFrame = CFrame.lookAt(
		center.Position + Vector3.new(0, size.Y * 0.15, -size.Magnitude * 1.12),
		center.Position
	)
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = parent
	return view
end

function Ui.center(gui)
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	return gui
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

function Ui.shown(gui)
	while gui and gui:IsA("GuiObject") do
		if not gui.Visible then
			return false
		end
		gui = gui.Parent
	end
	return gui ~= nil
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
	label.Size = UDim2.fromOffset(150, 34)
	local x = math.clamp(
		at.X + size.X * (0.32 + 0.36 * math.random()),
		76,
		math.max(76, screen.AbsoluteSize.X - 76)
	)
	local y = math.max(94, at.Y + size.Y * 0.4)
	label.Position = UDim2.fromOffset(x, y)
	label.Font = Ui.font
	label.TextScaled = true
	label.Text = caption
	label.TextColor3 = color or Ui.gold
	label.TextStrokeTransparency = 0
	label.ZIndex = 2
	local pop = Instance.new("UIScale")
	pop.Scale = 0.4
	pop.Parent = label
	label.Parent = screen
	Ui.tween(pop, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	Ui.tween(label, 0.9, { Position = label.Position - UDim2.fromOffset(0, 70) })
	task.delay(0.5, Ui.tween, label, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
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
		coin.ZIndex = 2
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

-- Sur téléphone paysage, deux colonnes dégagent le joystick sans réduire les cibles.
function Ui.column(screen)
	local column = Instance.new("Frame")
	column.Name = "Menu"
	column.BackgroundTransparency = 1
	local layout = Instance.new("UIGridLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = column
	local function resize()
		local h = screen.AbsoluteSize.Y
		local short = h < 510 and screen.AbsoluteSize.X >= 490
		local d = if short
			then math.clamp(math.floor((h - 154) / 3), 46, 60)
			else math.clamp(math.floor((h - 284) / 5), 46, 72)
		local height = if short then d * 3 + 32 else d * 5 + 64
		column.Position = UDim2.fromOffset(16, if short then 8 else math.max(98, (h - height) / 2 - 14))
		column.Size = UDim2.fromOffset(if short then d * 2 + 28 else d, height)
		layout.CellSize = UDim2.fromOffset(d, d)
		layout.CellPadding = UDim2.fromOffset(28, 16)
		layout.FillDirectionMaxCells = if short then 2 else 1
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
	local pill = Ui.center(Ui.box(parent, "Frame", pos, UDim2.new(0.5, -34, 0, 44), Ui.ink))
	pill.UICorner.CornerRadius = UDim.new(0.5, 0)
	pill.UIStroke.Color = color
	local badge =
		Ui.center(Ui.box(pill, "TextLabel", UDim2.new(0, 4, 0.5, 0), UDim2.fromOffset(48, 48), color, icon))
	badge.UICorner.CornerRadius = UDim.new(0.5, 0)
	badge.UITextSizeConstraint.MaxTextSize = 30
	badge.ZIndex = 2
	local value = Ui.box(pill, "TextLabel", UDim2.fromOffset(26, 0), UDim2.new(1, -28, 1, 0), Ui.ink, "…")
	value.BackgroundTransparency = 1
	value.TextColor3 = color
	value.UITextSizeConstraint.MaxTextSize = 30
	return value
end

-- Fenêtre centrée (panneaux, boutique) : titre doré + bouton rouge pour fermer.
function Ui.window(parent, pos, size, caption)
	local frame = Ui.center(Ui.box(parent, "Frame", pos, size, Ui.ink))
	frame.Visible = false
	frame.Active = true
	frame.SelectionGroup = true
	frame.UICorner.CornerRadius = UDim.new(0, 18)
	frame.UIStroke.Thickness = 5
	frame.UIStroke.Color = Ui.blue
	local title =
		Ui.box(frame, "TextLabel", UDim2.fromOffset(10, 6), UDim2.new(1, -66, 0, 42), Ui.slate, caption)
	title.TextColor3 = Ui.gold
	title.UITextSizeConstraint.MaxTextSize = 28
	local close = Ui.box(frame, "TextButton", UDim2.new(1, -53, 0, 5), UDim2.fromOffset(46, 46), Ui.red, "×")
	close.UICorner.CornerRadius = UDim.new(0.5, 0)
	close.UITextSizeConstraint.MaxTextSize = 28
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

function Ui.menuButton(column, order, color, icon, caption)
	local button = Ui.box(column, "TextButton", UDim2.new(), UDim2.fromOffset(60, 60), color, icon)
	button.LayoutOrder = order
	button.UICorner.CornerRadius = UDim.new(0.5, 0)
	button.UIStroke.Thickness = 4
	button.UITextSizeConstraint.MaxTextSize = 38
	button.UIPadding.PaddingTop = UDim.new(0, 3)
	button.UIPadding.PaddingBottom = UDim.new(0, 9)
	local shine = Instance.new("UIGradient")
	shine.Color = ColorSequence.new(white, rgb(208, 212, 247))
	shine.Rotation = 90
	shine.Parent = button
	local label = Instance.new("TextLabel")
	label.Name = "Caption"
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.new(0.5, 0, 1, 7)
	label.Size = UDim2.fromOffset(76, 20)
	label.BackgroundTransparency = 1
	label.Font = Ui.font
	label.TextScaled = true
	label.Text = caption
	label.TextColor3 = white
	label.TextStrokeTransparency = 0
	local outline = Instance.new("UIStroke")
	outline.Color = Ui.ink
	outline.Thickness = 2
	outline.Parent = label
	label.Parent = button
	return button
end

return Ui
