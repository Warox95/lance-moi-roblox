local World = {}
local vec = Vector3.new
local rgb = Color3.fromRGB
local slate = rgb(64, 77, 102)
local silver = rgb(182, 198, 215)
local gold = rgb(255, 195, 53)
local Layers = require(game:GetService("ReplicatedStorage").Shared.Config.Layers)

local warned = false
local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	-- Garde-fou : une couleur oubliée ne doit jamais empêcher tout le monde de se construire.
	if not color and not warned then
		warned = true
		warn("World.part : couleur nil pour « " .. name .. " », gris par défaut.\n" .. debug.traceback())
	end
	p.Color = color or silver
	p.Material = material or Enum.Material.SmoothPlastic
	p.Parent = parent
	return p
end

function World.label(parent, text, color, height, distance)
	local gui = Instance.new("BillboardGui")
	gui.Name = "Sign"
	gui.Size = UDim2.fromOffset(168, 44)
	gui.StudsOffsetWorldSpace = vec(0, height, 0)
	gui.MaxDistance = distance
	gui.Parent = parent
	local label = Instance.new("TextLabel")
	label.Name = "Caption"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color
	label.TextStrokeTransparency = 0.15
	label.TextSize = 18
	label.TextWrapped = true
	label.Font = Enum.Font.FredokaOne
	label.Parent = gui
	return label
end

-- Décor pur : léger (pas de collision, d'ombre ni de requêtes).
local function deco(parent, size, cf, color, material, shape)
	local p = part(parent, "Deco", size, cf, color, material)
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	if shape then
		p.Shape = shape
	end
	return p
end

local up = CFrame.Angles(0, 0, math.pi / 2) -- cylindre debout
local ball, cyl = Enum.PartType.Ball, Enum.PartType.Cylinder
local neon, grass = Enum.Material.Neon, rgb(105, 205, 92)
local rock = rgb(150, 136, 178)

local function tree(parent, cf, crown, s)
	deco(parent, vec(4 * s, 1.4 * s, 1.4 * s), cf * CFrame.new(0, 2 * s, 0) * up, rgb(140, 92, 60), nil, cyl)
	deco(parent, Vector3.one * 5.5 * s, cf * CFrame.new(0, 5 * s, 0), crown, nil, ball)
	deco(
		parent,
		Vector3.one * 4 * s,
		cf * CFrame.new(1.8 * s, 4.2 * s, 0.6 * s),
		crown:Lerp(grass, 0.4),
		nil,
		ball
	)
	deco(
		parent,
		Vector3.one * 3.6 * s,
		cf * CFrame.new(-1.5 * s, 4.6 * s, -1 * s),
		crown:Lerp(Color3.new(1, 1, 1), 0.2),
		nil,
		ball
	)
end

local function bush(parent, cf, flower)
	deco(parent, vec(3.4, 3.4, 3.4), cf * CFrame.new(0, 0.9, 0), grass, nil, ball)
	if flower then
		for k = 0, 2 do
			deco(
				parent,
				Vector3.one * 0.9,
				cf * CFrame.Angles(0, k * 2.1, 0) * CFrame.new(1.1, 2.1, 0),
				flower,
				nil,
				ball
			)
		end
	end
end

local function stone(parent, cf, s, random)
	deco(
		parent,
		vec(3, 2.2, 2.6) * s,
		cf
			* CFrame.new(0, 0.6 * s, 0)
			* CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 6), 0.3),
		rock,
		Enum.Material.Slate
	)
end

local function lamp(parent, cf, color, light)
	deco(parent, vec(7, 0.6, 0.6), cf * CFrame.new(0, 3.5, 0) * up, slate, nil, cyl)
	local head = deco(parent, Vector3.one * 1.6, cf * CFrame.new(0, 7.4, 0), color, neon, ball)
	if light then
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness = color, 18, 1.6
		glow.Parent = head
	end
end

-- Île flottante sous une plateforme : socle de roche arrondi.
local function underside(parent, cf, width)
	deco(parent, Vector3.one * width, cf * CFrame.new(0, -width / 2 - 2, 0), rgb(122, 96, 140), nil, ball)
	deco(parent, Vector3.one * width * 0.6, cf * CFrame.new(0, -width * 0.95, 0), rock, nil, ball)
	deco(
		parent,
		Vector3.one * width * 0.28,
		cf * CFrame.new(0, -width * 1.25, 0),
		rgb(98, 84, 130),
		nil,
		ball
	)
end

local function base(root, index)
	local model = Instance.new("Model")
	model.Name = "Base" .. index
	model.Parent = root
	local theme = Layers[index].accent
	local random = Random.new(index)
	local axis = CFrame.Angles(0, math.pi * index / 4, 0)
	local cf = axis * CFrame.new(0, 0, 110)
	part(model, "Bridge", vec(14, 2, 52), axis * CFrame.new(0, -1, 54), slate)
	part(model, "Platform", vec(60, 3, 60), cf * CFrame.new(0, -1.5, 0), silver)
	-- Ambiance de zone : bord coloré lumineux, île flottante, haies et arbres.
	deco(model, vec(64, 1.4, 64), cf * CFrame.new(0, -1.2, 0), theme:Lerp(slate, 0.35))
	deco(model, vec(64.6, 0.3, 64.6), cf * CFrame.new(0, -0.3, 0), theme, neon)
	underside(model, cf, 52)
	for side = -1, 1, 2 do
		deco(model, vec(0.9, 1, 52), axis * CFrame.new(6.6 * side, 0.5, 54), theme)
		lamp(model, axis * CFrame.new(6.6 * side, 0, 32), theme)
		for z = -20, 20, 10 do
			bush(
				model,
				cf * CFrame.new(28 * side, 0, z),
				z % 20 == 0 and theme:Lerp(Color3.new(1, 1, 1), 0.3) or nil
			)
		end
		lamp(model, cf * CFrame.new(28 * side, 0, -5), theme)
		lamp(model, cf * CFrame.new(28 * side, 0, 15), theme)
		-- Coins : arbre, rocher, fleurs.
		for _, z in { -25, 26 } do
			local corner = cf * CFrame.new(25 * side, 0, z)
			tree(model, corner, theme:Lerp(grass, 0.55), z < 0 and 1.1 or 0.9)
			stone(model, corner * CFrame.new(z < 0 and -3.5 * side or 0, 0, z < 0 and 3 or -4.5), 1, random)
		end
		-- Arche d'entrée aux couleurs de la zone.
		deco(
			model,
			vec(13, 1.3, 1.3),
			cf * CFrame.new(8.5 * side, 6.5, -31) * up,
			theme:Lerp(slate, 0.3),
			nil,
			cyl
		)
		deco(model, Vector3.one * 2.2, cf * CFrame.new(8.5 * side, 13.4, -31), gold, neon, ball)
	end
	deco(model, vec(19, 1.6, 1.6), cf * CFrame.new(0, 12.6, -31), theme)
	deco(model, vec(19.4, 0.4, 1.7), cf * CFrame.new(0, 11.8, -31), Color3.new(1, 1, 1), neon)
	for x = -20, 20, 8 do
		bush(model, cf * CFrame.new(x, 0, 28.5), x % 16 == 4 and gold or nil)
	end
	-- Flèches lumineuses sur le pont, vers le pad.
	for z = 40, 68, 14 do
		for side = -1, 1, 2 do
			deco(
				model,
				vec(0.6, 0.2, 5),
				axis * CFrame.new(1.7 * side, 0.05, z) * CFrame.Angles(0, -0.7 * side, 0),
				gold,
				neon
			)
		end
	end
	-- Pad spectaculaire : socle, anneau lumineux, balises et pylônes, étincelles.
	local padAt = cf * CFrame.new(0, 0, -10)
	deco(model, vec(0.4, 22, 22), padAt * CFrame.new(0, 0.2, 0) * up, gold, neon, cyl)
	deco(model, vec(0.6, 20.6, 20.6), padAt * CFrame.new(0, 0.35, 0) * up, theme:Lerp(slate, 0.5), nil, cyl)
	for k = 1, 8 do
		local at = padAt * CFrame.Angles(0, k * math.pi / 4, 0) * CFrame.new(0, 0, 12.3)
		deco(
			model,
			vec(1.8, 0.8, 0.8),
			at * CFrame.new(0, 0.9, 0) * up,
			k % 2 == 0 and gold or theme,
			neon,
			cyl
		)
	end
	for k = 0, 3 do
		local at = padAt * CFrame.Angles(0, math.pi / 4 + k * math.pi / 2, 0) * CFrame.new(0, 0, 13.5)
		deco(model, vec(11, 1.2, 1.2), at * CFrame.new(0, 5.5, 0) * up, slate, nil, cyl)
		deco(model, vec(0.6, 1.3, 1.3), at * CFrame.new(0, 7, 0) * up, theme, neon, cyl)
		deco(model, Vector3.one * 2, at * CFrame.new(0, 11.6, 0), gold, neon, ball)
	end
	local sparkle = deco(model, vec(14, 1, 14), padAt * CFrame.new(0, 1.5, 0), gold)
	sparkle.Transparency = 1
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Color = ColorSequence.new(gold, theme)
	emitter.LightEmission = 1
	emitter.Size = NumberSequence.new(0.9, 0)
	emitter.Lifetime = NumberRange.new(1.2, 2)
	emitter.Speed = NumberRange.new(4, 9)
	emitter.Rate = 7
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Parent = sparkle
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = gold, 22, 2
	light.Parent = sparkle
	local sign = part(model, "Owner", vec(12, 3, 1), cf * CFrame.new(0, 3, -27), slate)
	World.label(sign, "Base libre", Color3.new(1, 1, 1), 0, 100)
	local pad = part(
		model,
		"Pad",
		vec(1, 16, 16),
		cf * CFrame.new(0, 0.5, -10) * CFrame.Angles(0, 0, math.pi / 2),
		gold,
		Enum.Material.Neon
	)
	local spring = part(
		model,
		"Trampoline",
		vec(1, 13, 13),
		cf * CFrame.new(18, 0.5, -10) * CFrame.Angles(0, 0, math.pi / 2),
		rgb(35, 230, 187),
		Enum.Material.Neon
	)
	spring.Shape = Enum.PartType.Cylinder
	World.label(spring, "TRAMPOLINE ×2", spring.Color, 5, 50)
	pad.Shape = Enum.PartType.Cylinder
	World.label(pad, "LANCE-MOI !\n▼", gold, 6, 40)
	for i = 1, 16 do
		local x = ((i - 1) % 4 - 1.5) * 12
		local z = math.floor((i - 1) / 4) * 7 + 4
		local slot = part(model, "Slot" .. i, vec(5, 1.5, 5), cf * CFrame.new(x, 0.75, z), slate)
		slot.Transparency = 1
		slot.CanCollide = false
	end
end

-- Place centrale : esplanade, chemins vers les 8 bases, jardins, lampadaires, mer de nuages.
local function hubDecor(root)
	local model = Instance.new("Model")
	model.Name = "Décor"
	model.Parent = root
	local random = Random.new(42)
	local stoneColor = rgb(238, 228, 206)
	deco(model, vec(0.14, 35.4, 35.4), CFrame.new(0, 0.07, 0) * up, gold, neon, cyl)
	part(model, "Esplanade", vec(0.2, 34, 34), CFrame.new(0, 0.1, 0) * up, stoneColor).Shape = cyl
	deco(model, vec(74, 5, 74), CFrame.new(0, -4, 0), rgb(150, 105, 75))
	underside(model, CFrame.new(0, -4, 0), 70)
	for i = 1, 8 do
		local axis = CFrame.Angles(0, math.pi * i / 4, 0)
		local color = Layers[i].accent
		part(model, "Chemin", vec(10, 0.24, 14), axis * CFrame.new(0, 0.12, 23), stoneColor:Lerp(color, 0.15))
		deco(model, vec(10.6, 0.12, 14), axis * CFrame.new(0, 0.06, 23), color, neon)
		local wedge = CFrame.Angles(0, math.pi * i / 4 + math.pi / 8, 0)
		if i ~= 3 and i ~= 4 then -- derrière le panneau des classements
			lamp(model, wedge * CFrame.new(0, 0, 17.6), color, i % 2 == 0)
		end
		local garden = wedge * CFrame.new(0, 0, 28)
		tree(model, garden, color:Lerp(grass, 0.5), 1.2)
		bush(model, garden * CFrame.new(-4, 0, -5), color:Lerp(Color3.new(1, 1, 1), 0.3))
		bush(model, garden * CFrame.new(4, 0, -4), gold)
		stone(model, garden * CFrame.new(3.5, 0, 3), 1.2, random)
	end
	for side = -1, 1, 2 do
		part(model, "Pied", vec(1.2, 2, 1.2), CFrame.new(6 * side, 1, -15), slate)
	end
	for _ = 1, 26 do
		local a, r = random:NextNumber(0, 2 * math.pi), random:NextNumber(70, 280)
		local puff = deco(
			model,
			Vector3.one * random:NextNumber(40, 90),
			CFrame.new(math.cos(a) * r, random:NextNumber(-85, -60), math.sin(a) * r),
			Color3.new(1, 1, 1):Lerp(Layers[random:NextInteger(1, 8)].accent, 0.12),
			nil,
			ball
		)
		puff.Transparency = 0.12
	end
end

function World.build()
	local root = workspace:FindFirstChild("LanceMoi")
	if not root then
		root = Instance.new("Folder")
		root.Name = "LanceMoi"
		local hub = Instance.new("SpawnLocation")
		hub.Name = "Hub"
		hub.Anchored = true
		hub.Size = vec(72, 2, 72)
		hub.Position = vec(0, -1, 0)
		hub.Color = rgb(119, 176, 127)
		hub.Duration = 0
		hub.Parent = root
		for i = 1, 8 do
			base(root, i)
		end
		hubDecor(root)
		root.Parent = workspace
	end
	local plots = {}
	for i = 1, 8 do
		local model = root["Base" .. i]
		local slots = {}
		for j = 1, 16 do
			slots[j] = model["Slot" .. j]
		end
		plots[i] = {
			slots = slots,
			pad = model.Pad,
			ownerLabel = model.Owner.Sign.Caption,
			frame = model.Platform.CFrame,
		}
	end
	return plots
end

return World
