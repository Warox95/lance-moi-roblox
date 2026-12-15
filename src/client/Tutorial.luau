-- Guide de la première minute : un objectif épinglé en haut, une flèche vers le bon bouton,
-- un faisceau vers le lanceur si on s'en éloigne. Jamais bloquant ; absent pour les joueurs qui reviennent.
local Config = game:GetService("ReplicatedStorage").Shared.Config
local Upgrades = require(Config.Upgrades)
local Layers = require(Config.Layers)
local Flight = require(Config.Parent.Flight)
local Ui = require(script.Parent.Ui)
-- Promesse du tutoriel : même un lancer raté au niveau 1, sans Force, atteint les Nuages.
assert(Flight.apogee(1, 0, 0) >= Layers[2].startY, "Premier lancer sous les Nuages")

local function shown(gui)
	while gui and gui:IsA("GuiObject") do
		if not gui.Visible then
			return false
		end
		gui = gui.Parent
	end
	return gui ~= nil
end

local function bought(p)
	return p.power > 1 or p.magnet > 0 or p.luck > 0 or p.slots > 4 or p.gear > 1
end

-- Étape d'après le profil envoyé par le serveur (aucune décision ici, seulement l'affichage).
-- Ordre : lancer → poser la créature → s'entraîner → premier achat.
local function step(p)
	if p.launches == 0 then
		return "launch"
	elseif next(p.inv) and not next(p.placed) then
		return "collection"
	elseif p.reps < 3 then
		return "train"
	elseif not bought(p) then
		return "upgrades"
	end
	return nil
end
local new =
	{ launches = 0, reps = 0, inv = {}, placed = {}, power = 1, magnet = 0, luck = 0, slots = 4, gear = 1 }
assert(step(new) == "launch", "Étape 1")
assert(
	step({
		launches = 1,
		reps = 0,
		inv = { a = 1 },
		placed = {},
		power = 1,
		magnet = 0,
		luck = 0,
		slots = 4,
		gear = 1,
	}) == "collection",
	"Étape socle"
)
assert(
	step({
		launches = 2,
		reps = 3,
		inv = {},
		placed = {},
		power = 2,
		magnet = 0,
		luck = 0,
		slots = 4,
		gear = 1,
	}) == nil,
	"Fin du guide"
)

local function objective(name, p)
	if name == "launch" then
		return "🎯 Maintiens LANCER, lâche dans l’or !"
	elseif name == "collection" then
		return "🎯 Pose ta créature sur un socle"
	elseif name == "train" then
		return "🎯 Entraîne-toi • " .. p.reps .. "/3"
	end
	local cost = Upgrades.power.cost(p.power)
	return if p.cash >= cost
		then "🎯 Premier achat : Puissance 2 !"
		else "🎯 Premier achat • " .. math.floor(p.cash) .. "/" .. cost .. " $"
end

-- targets : bouton ou fonction qui renvoie le bouton à montrer ; isFlying : vrai pendant un vol.
return function(screen, targets, isFlying)
	local arrow = Instance.new("TextLabel")
	arrow.Name = "Guide"
	arrow.BackgroundTransparency = 1
	arrow.Font = Ui.font
	arrow.TextScaled = true
	arrow.TextColor3 = Ui.gold
	arrow.TextStrokeTransparency = 0
	arrow.Size = UDim2.fromOffset(46, 46)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.ZIndex = 8
	arrow.Visible = false
	arrow.Parent = screen
	-- Objectif épinglé sous les compteurs, au centre (loin de la liste des joueurs et des contrôles tactiles).
	local banner = Ui.center(
		Ui.box(screen, "TextLabel", UDim2.new(0.5, 0, 0, 142), UDim2.fromOffset(330, 42), Ui.ink, "")
	)
	banner.Name = "Objectif"
	banner.TextColor3 = Ui.gold
	banner.UIStroke.Color = Ui.gold
	banner.UICorner.CornerRadius = UDim.new(0.5, 0)
	banner.Visible = false
	local pop = Instance.new("UIScale")
	pop.Parent = banner
	-- Faisceau du joueur vers son lanceur.
	local pad = Instance.new("Attachment")
	pad.Parent = workspace.Terrain
	local beam = Instance.new("Beam")
	beam.Attachment1 = pad
	beam.Color = ColorSequence.new(Ui.gold)
	beam.LightEmission = 1
	beam.FaceCamera = true
	beam.Width0, beam.Width1 = 1.4, 0.6
	beam.Enabled = false
	beam.Parent = workspace.Terrain
	local from
	local current, home, active, started

	game:GetService("RunService").RenderStepped:Connect(function()
		local flying = isFlying()
		banner.Visible = current ~= nil and not flying
		local target = targets[current]
		if type(target) == "function" then
			target = target()
		end
		arrow.Visible = target ~= nil and not flying and shown(target)
		local character = game.Players.LocalPlayer.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		beam.Enabled = current ~= nil
			and not flying
			and home ~= nil
			and root ~= nil
			and (root.Position - home).Magnitude > 11
		if beam.Enabled then
			if not from or from.Parent ~= root then
				from = Instance.new("Attachment")
				from.Parent = root
				beam.Attachment0 = from
			end
			pad.WorldPosition = home
			beam.Transparency = NumberSequence.new(0.35 + 0.25 * math.sin(os.clock() * 6))
		end
		if not arrow.Visible then
			return
		end
		local bob = 6 * math.sin(os.clock() * 7)
		local at, size = target.AbsolutePosition, target.AbsoluteSize
		-- Boutons de la colonne de gauche : flèche à droite ; les autres : flèche au-dessus.
		if at.X + size.X < screen.AbsoluteSize.X / 3 then
			arrow.Text = "◀"
			arrow.Position = UDim2.fromOffset(at.X + size.X + 22 + bob, at.Y + size.Y / 2)
		else
			arrow.Text = "▼"
			arrow.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y - 22 + bob)
		end
	end)

	return function(profile, origin)
		home = origin or home
		if not started then
			-- Un joueur qui a déjà lancé au moins une fois ne revoit pas le guide.
			started = true
			active = profile.launches == 0
		end
		if not active then
			current = nil
			return
		end
		local name = step(profile)
		if not name then
			active, current = false, nil
			banner.Visible = false
			local done = Ui.center(
				Ui.box(
					screen,
					"TextLabel",
					UDim2.new(0.5, 0, 0, 142),
					UDim2.fromOffset(330, 42),
					Ui.green,
					""
				)
			)
			done.UICorner.CornerRadius = UDim.new(0.5, 0)
			Ui.flash(done, "✅ Bravo ! À toi de grimper !", Color3.new(1, 1, 1), 3)
			game:GetService("Debris"):AddItem(done, 3.5)
			return
		end
		local caption = objective(name, profile)
		if name ~= current then
			-- Nouvel objectif : rebond pour attirer l'œil.
			pop.Scale = 0.6
			Ui.tween(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
		end
		banner.Text = caption
		current = name
	end
end
