-- Flèche des premières minutes : montre le prochain geste, jusqu'à l'Aurore.
local Config = game:GetService("ReplicatedStorage").Shared.Config
local Upgrades = require(Config.Upgrades)
local Layers = require(Config.Layers)
local Flight = require(Config.Parent.Flight)
-- Promesse du tutoriel : même un lancer raté au niveau 1, sans Force, atteint les Nuages.
assert(Flight.apogee(1, 0, 0) >= Layers[2].startY, "Premier lancer sous les Nuages")

local function shown(gui)
	while gui and gui:IsA("GuiObject") do
		if not gui.Visible then
			return false
		end
		gui = gui.Parent
	end
	return true
end

-- Étape du tutoriel d'après le profil envoyé par le serveur (aucune décision ici, seulement l'affichage).
local function step(p)
	if p.best >= Layers[3].startY then
		return nil
	elseif p.launches == 0 then
		return "launch"
	elseif p.reps < 3 then
		return "train"
	elseif next(p.inv) and not next(p.placed) then
		return "collection"
	elseif p.power == 1 and p.cash >= Upgrades.power.cost(1) then
		return "upgrades"
	end
	return nil
end
assert(
	step({ best = 0, launches = 0, reps = 0, inv = {}, placed = {}, power = 1, cash = 0 }) == "launch",
	"Étape 1"
)
assert(
	step({ best = 300, launches = 1, reps = 3, inv = { a = 1 }, placed = {}, power = 1, cash = 0 })
		== "collection",
	"Étape collection"
)
assert(
	step({ best = 9000, launches = 9, reps = 3, inv = {}, placed = {}, power = 1, cash = 0 }) == nil,
	"Fin du tutoriel"
)

return function(screen, targets)
	local arrow = Instance.new("TextLabel")
	arrow.Name = "Guide"
	arrow.BackgroundTransparency = 1
	local Ui = require(script.Parent.Ui)
	arrow.Font = Ui.font
	arrow.TextScaled = true
	arrow.TextColor3 = Ui.gold
	arrow.TextStrokeTransparency = 0
	arrow.Size = UDim2.fromOffset(46, 46)
	arrow.AnchorPoint = Vector2.new(0.5, 0.5)
	arrow.ZIndex = 8
	arrow.Visible = false
	arrow.Parent = screen
	local target
	game:GetService("RunService").RenderStepped:Connect(function()
		arrow.Visible = target ~= nil and shown(target)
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
	return function(profile)
		target = targets[step(profile)]
	end
end
