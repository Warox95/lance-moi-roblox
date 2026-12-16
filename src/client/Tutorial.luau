-- Première minute zéro friction : marche et caméra vers le pad, une seule action à la fois (le reste atténué),
-- un doigt animé qui montre le geste, un gros bouton pour poser la créature, confettis à chaque étape.
-- Absent pour les joueurs qui reviennent. Aucune décision ici : le serveur valide tout.
local RunService = game:GetService("RunService")
local Config = game:GetService("ReplicatedStorage").Shared.Config
local Upgrades = require(Config.Upgrades)
local Layers = require(Config.Layers)
local Flight = require(Config.Parent.Flight)
local Ui = require(script.Parent.Ui)
local fx = require(script.Parent.Effects)
-- Promesse du tutoriel : même un lancer raté au niveau 1, sans Force, atteint les Nuages (et chaque vol rapporte une créature).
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
-- Pas encore de créature (vol en cours) : on reste sur « lancer », pour ne fêter qu'à l'atterrissage.
local function step(p)
	if p.launches == 0 or (p.reps < 3 and not next(p.inv) and not next(p.placed)) then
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

-- Texte court (icône + 5 mots max) ; walking : en route vers le pad ; charge : qualité du lancer en cours.
local function objective(name, p, walking, charge)
	if name == "launch" then
		return if walking
			then "🚀 Va au lanceur !"
			elseif charge then "✨ Lâche dans l’or !"
			else "👆 Maintiens LANCER"
	elseif name == "collection" then
		return "🐾 Pose ta créature !"
	elseif name == "train" then
		return "💪 Muscle-toi • " .. p.reps .. "/3"
	end
	local cost = Upgrades.power.cost(p.power)
	return if p.cash >= cost
		then "⬆ Achète Puissance 2 !"
		else "💰 Encore " .. math.ceil(cost - p.cash) .. " $"
end

local new = {
	launches = 0,
	reps = 0,
	inv = {},
	placed = {},
	power = 1,
	magnet = 0,
	luck = 0,
	slots = 4,
	gear = 1,
	cash = 0,
}
assert(step(new) == "launch", "Étape 1")
assert(step({
	launches = 1,
	reps = 0,
	inv = { a = 1 },
	placed = {},
	power = 1,
	magnet = 0,
	luck = 0,
	slots = 4,
	gear = 1,
}) == "collection", "Étape socle")
assert(step({
	launches = 2,
	reps = 3,
	inv = {},
	placed = {},
	power = 2,
	magnet = 0,
	luck = 0,
	slots = 4,
	gear = 1,
}) == nil, "Fin du guide")
assert(step({
	launches = 1,
	reps = 0,
	inv = {},
	placed = {},
	power = 1,
	magnet = 0,
	luck = 0,
	slots = 4,
	gear = 1,
}) == "launch", "En vol, pas encore de créature")
-- Textes de 3 à 5 mots (plus l'icône), quelle que soit l'étape.
for _, args in
	{
		{ "launch", true },
		{ "launch", false, 1 },
		{ "launch" },
		{ "collection" },
		{ "train" },
		{ "upgrades" },
	}
do
	local _, words = objective(args[1], new, args[2], args[3]):gsub("%S+", "")
	assert(words >= 3 and words <= 6, "Texte trop long : " .. args[1])
end

-- targets : bouton (ou fonction qui le renvoie) par étape ; status() → en vol, qualité de charge (nil si rien) ;
-- dimmed : conteneurs dont les boutons sont atténués hors de l'action attendue.
return function(screen, targets, status, dimmed, remotes)
	local player = game.Players.LocalPlayer
	-- Doigt animé : tape (toucher) ou reste appuyé (maintenir) sur le bouton à utiliser.
	local finger = Instance.new("TextLabel")
	finger.Name = "Guide"
	finger.BackgroundTransparency = 1
	finger.Font = Ui.font
	finger.TextScaled = true
	finger.Text = "👆"
	finger.Size = UDim2.fromOffset(64, 64)
	finger.AnchorPoint = Vector2.new(0.3, 0)
	finger.ZIndex = 20
	finger.Visible = false
	finger.Parent = screen
	local press = Instance.new("UIScale")
	press.Parent = finger
	local gesture =
		Ui.box(finger, "TextLabel", UDim2.new(0.3, 0, 1, 2), UDim2.fromOffset(150, 34), Ui.ink, "")
	gesture.AnchorPoint = Vector2.new(0.5, 0)
	gesture.UICorner.CornerRadius = UDim.new(0.5, 0)
	gesture.UITextSizeConstraint.MaxTextSize = 28
	gesture.ZIndex = 20
	-- Objectif épinglé sous les compteurs, au centre (loin de la liste des joueurs et des contrôles tactiles).
	local banner = Ui.center(
		Ui.box(screen, "TextLabel", UDim2.new(0.5, 0, 0, 152), UDim2.fromOffset(380, 56), Ui.ink, "")
	)
	banner.Name = "Objectif"
	banner.TextColor3 = Ui.gold
	banner.UIStroke.Color = Ui.gold
	banner.UIStroke.Thickness = 4
	banner.UICorner.CornerRadius = UDim.new(0.5, 0)
	banner.UITextSizeConstraint.MaxTextSize = 36
	banner.ZIndex = 7
	banner.Visible = false
	local pop = Instance.new("UIScale")
	pop.Parent = banner
	-- Créature trouvée : un seul tap pour la poser sur le premier socle libre. Le bouton prend la place
	-- du conseil et de la jauge, juste au-dessus des gros boutons (sous le pouce, rien ne chevauche).
	local place = Ui.box(
		targets.launch.Parent,
		"TextButton",
		UDim2.fromOffset(0, 32),
		UDim2.new(1, 0, 0, 58),
		Ui.gold,
		"🐾 Pose-la !"
	)
	place.UITextSizeConstraint.MaxTextSize = 36
	place.UICorner.CornerRadius = UDim.new(0.5, 0)
	place.ZIndex = 7
	place.Visible = false
	local pulse = Instance.new("UIScale")
	pulse.Parent = place
	local done = Ui.center(
		Ui.box(screen, "TextLabel", UDim2.new(0.5, 0, 0, 152), UDim2.fromOffset(380, 56), Ui.green, "")
	)
	done.UICorner.CornerRadius = UDim.new(0.5, 0)
	done.UITextSizeConstraint.MaxTextSize = 36
	done.ZIndex = 8
	done.Visible = false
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
	local from, current, home, active, started, profile, latest, cheer
	local walkUntil, nextWalk, dimFor, nextDim = 0, 0, false, 0

	-- Atténue et bloque tous les boutons sauf la cible (rien n'est atténué hors du tutoriel).
	local function dim(target)
		for _, container in dimmed do
			for _, button in container:GetDescendants() do
				-- Le bouton « Pose-la ! » gère seul son verrou (anti double-tap de 2 s).
				if button:IsA("GuiButton") and button ~= place then
					local off = current ~= nil
						and button ~= target
						and not (target and target:IsDescendantOf(button))
					local shade = button:FindFirstChild("Dim")
					if off and not shade then
						shade = Instance.new("Frame")
						shade.Name = "Dim"
						shade.Size = UDim2.fromScale(1, 1)
						shade.BackgroundColor3 = Color3.new(0, 0, 0)
						shade.BackgroundTransparency = 0.45
						shade.ZIndex = 9
						local corner = button:FindFirstChildOfClass("UICorner")
						if corner then
							corner:Clone().Parent = shade
						end
						shade.Parent = button
					elseif shade and not off then
						shade:Destroy()
					end
					button.Interactable = not off
				end
			end
		end
	end

	local function celebrate(caption)
		Ui.confetti(screen)
		fx.sound("perfect")
		Ui.flash(done, caption, Color3.new(1, 1, 1), 1.6)
	end

	local function apply(p)
		local name = step(p)
		if current and name ~= current then
			cheer = if name then "✅ Bravo !" else "🎉 Bravo ! À toi de jouer !"
		end
		if name ~= current then
			-- Nouvel objectif : rebond pour attirer l'œil.
			pop.Scale = 0.6
			Ui.tween(pop, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			place.Interactable = true
		end
		profile, current = p, name
		if not name then
			active = false
			banner.Visible, place.Visible, finger.Visible, beam.Enabled = false, false, false, false
			dim(nil)
		end
	end

	place.Activated:Connect(function()
		local id = profile and next(profile.inv)
		if id and place.Interactable then
			place.Interactable = false
			fx.sound("click")
			remotes.Place:FireServer(id)
			-- Si le serveur refuse, le bouton redevient utilisable.
			task.delay(2, function()
				place.Interactable = true
			end)
		end
	end)

	RunService:BindToRenderStep("Tutoriel", Enum.RenderPriority.Camera.Value + 1, function()
		local flying, charge = status()
		if not flying and latest then
			-- Profils reçus en vol : appliqués à l'atterrissage, pour fêter une seule fois.
			apply(latest)
			latest = nil
		end
		local busy = flying or screen:FindFirstChild("Reveal") ~= nil
		if cheer and not busy then
			celebrate(cheer)
			cheer = nil
		end
		if started and not active and not cheer then
			-- Guide terminé ou joueur qui revient : plus rien à faire chaque image.
			RunService:UnbindFromRenderStep("Tutoriel")
			return
		elseif not active or not profile then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local human = character and character:FindFirstChildOfClass("Humanoid")
		local far = current == "launch"
			and home ~= nil
			and root ~= nil
			and (root.Position - home).Magnitude > 9
		-- Loin du pad : le personnage y marche seul et la caméra se tourne vers lui.
		if
			far
			and not busy
			and human
			and root.AssemblyLinearVelocity.Magnitude < 1
			and os.clock() > nextWalk
		then
			human:MoveTo(home)
			walkUntil, nextWalk = os.clock() + 3, os.clock() + 1
		end
		local camera = workspace.CurrentCamera
		if far and os.clock() < walkUntil and camera.CameraType == Enum.CameraType.Custom then
			camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position, home), 0.06)
		end
		banner.Visible = not busy
		banner.Text = objective(current, profile, far, charge)
		place.Visible = current == "collection" and not busy
		pulse.Scale = 1 + 0.06 * math.sin(os.clock() * 8)
		local target = if current == "collection" then place else targets[current]
		if type(target) == "function" then
			target = target()
		end
		if target ~= dimFor or os.clock() > nextDim then
			dimFor, nextDim = target, os.clock() + 1
			dim(target)
		end
		beam.Enabled = far and not busy
		if beam.Enabled then
			if not from or from.Parent ~= root then
				from = Instance.new("Attachment")
				from.Parent = root
				beam.Attachment0 = from
			end
			pad.WorldPosition = home
			beam.Transparency = NumberSequence.new(0.35 + 0.25 * math.sin(os.clock() * 6))
		end
		finger.Visible = target ~= nil and not busy and not far and shown(target)
		if not finger.Visible then
			return
		end
		-- Maintenir : doigt appuyé, « LÂCHE ! » quand la jauge est dans l'or ; toucher : petites tapes.
		local hold = current == "launch" or current == "train"
		local tap = (os.clock() * 1.4) % 1 < 0.25
		local down = if hold then charge == nil or charge < 1 else tap
		press.Scale = if down then 0.85 else 1
		gesture.Text = if not hold
			then "TOUCHE"
			elseif charge == 1 then "LÂCHE !"
			elseif charge then "Attends l’or…"
			else "MAINTIENS"
		gesture.TextColor3 = if charge == 1 then Ui.gold else Color3.new(1, 1, 1)
		local at, size = target.AbsolutePosition, target.AbsoluteSize
		finger.Position = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y / 2 + (if down then 0 else 14))
	end)

	return function(p, origin)
		home = origin or home
		if not started then
			-- Un joueur qui a déjà lancé au moins une fois ne revoit pas le guide.
			started = true
			active = p.launches == 0
		end
		if not active then
			return
		end
		if status() then
			latest = p
		else
			apply(p)
		end
	end
end
