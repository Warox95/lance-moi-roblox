-- Construit une trouvaille en petit modèle chibi (pièces simples), à partir de Config.Looks.
-- Ovales = Block + SpecialMesh Sphere (Shape Ball force une taille uniforme). Tout est ancré.
local Looks = require(script.Parent.Config.Looks)

local Creatures = {}
local Block, Cyl = Enum.PartType.Block, Enum.PartType.Cylinder
local SCALE = 0.8 -- formes dessinées ~3.6 studs de haut, réduites à ~3
local ink, white, blush = Color3.fromHex("#22223A"), Color3.new(1, 1, 1), Color3.fromHex("#FF9EB5")

local function make(model, shape, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size * SCALE
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.CFrame = model.PrimaryPart.CFrame * (CFrame.new(cframe.Position * SCALE) * cframe.Rotation)
	p.Parent = model
	return p
end

local function box(model, size, cframe, color, material)
	return make(model, Block, size, cframe, color, material)
end

local function cyl(model, size, cframe, color, material)
	return make(model, Cyl, size, cframe, color, material)
end

-- Ellipsoïde : la taille de la pièce est celle de l'ovale.
local function blob(model, size, cframe, color, material)
	local p = make(model, Block, size, cframe, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.one
	mesh.Parent = p
	return p
end

-- z = centre des yeux (à cheval sur la surface), cheek = décalage des joues vers l'arrière.
local function face(m, y, z, s, cheek)
	for side = -1, 1, 2 do
		blob(m, Vector3.new(0.36, 0.48, 0.3) * s, CFrame.new(0.34 * s * side, y, z), ink)
		blob(
			m,
			Vector3.one * 0.14 * s,
			CFrame.new((0.34 * side + 0.07) * s, y + 0.1 * s, z - 0.12 * s),
			white
		)
		blob(
			m,
			Vector3.new(0.3, 0.16, 0.2) * s,
			CFrame.new(0.62 * s * side, y - 0.28 * s, z + (cheek or 0.14) * s),
			blush
		)
	end
end

local function chibi(m, c, a)
	blob(m, Vector3.new(1.5, 1.3, 1.3), CFrame.new(0, -0.55, 0), c)
	blob(m, Vector3.new(1, 0.8, 0.3), CFrame.new(0, -0.55, -0.6), c:Lerp(white, 0.6))
	for side = -1, 1, 2 do
		blob(m, Vector3.new(0.6, 0.35, 0.8), CFrame.new(0.45 * side, -1.12, -0.1), a)
	end
	blob(m, Vector3.one * 2, CFrame.new(0, 0.7, 0), c)
	face(m, 0.7, -0.88, 1)
end

local shapes = {}
function shapes.lapin(m, c, a)
	chibi(m, c, a)
	blob(m, Vector3.one * 0.5, CFrame.new(0, -0.85, 0.7), white)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.45, 1.4, 0.35),
			CFrame.new(0.42 * side, 1.95, 0.05) * CFrame.Angles(0, 0, -0.18 * side),
			c
		)
		blob(
			m,
			Vector3.new(0.25, 1, 0.2),
			CFrame.new(0.43 * side, 1.95, -0.08) * CFrame.Angles(0, 0, -0.18 * side),
			a
		)
	end
end
function shapes.chat(m, c, a)
	chibi(m, c, a)
	blob(m, Vector3.new(0.16, 0.12, 0.14), CFrame.new(0, 0.5, -0.99), blush)
	for side = -1, 1, 2 do
		local diamond = CFrame.Angles(0, 0, math.pi / 4)
		box(m, Vector3.new(0.5, 0.5, 0.2), CFrame.new(0.6 * side, 1.55, 0) * diamond, c)
		box(m, Vector3.new(0.3, 0.3, 0.1), CFrame.new(0.6 * side, 1.52, -0.1) * diamond, a)
	end
	blob(m, Vector3.new(0.3, 0.3, 0.9), CFrame.new(0.3, -0.7, 0.95), a)
	blob(m, Vector3.new(0.3, 0.8, 0.3), CFrame.new(0.3, -0.35, 1.35), a)
end
function shapes.oiseau(m, c, a)
	chibi(m, c, a)
	blob(m, Vector3.new(0.35, 0.3, 0.5), CFrame.new(0, 0.35, -1.05), a)
	blob(m, Vector3.new(0.3, 0.5, 0.3), CFrame.new(0, 1.75, 0), a)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.3, 0.9, 1.1),
			CFrame.new(0.85 * side, -0.4, 0.1) * CFrame.Angles(0, 0, 0.5 * side),
			a
		)
	end
end
function shapes.poulpe(m, c, a)
	blob(m, Vector3.new(2.1, 2.3, 2.1), CFrame.new(0, 0.6, 0), c)
	face(m, 0.4, -0.95, 1)
	for i = 0, 5 do
		local angle = i * math.pi / 3
		blob(
			m,
			Vector3.new(0.4, 1.3, 0.4),
			CFrame.new(math.cos(angle) * 0.7, -0.75, math.sin(angle) * 0.7)
				* CFrame.Angles(-math.sin(angle) * 0.4, 0, math.cos(angle) * 0.4),
			i % 2 == 0 and c or a
		)
	end
end
function shapes.poisson(m, c, a)
	blob(m, Vector3.new(1.8, 1.6, 2.4), CFrame.new(0, 0.3, 0), c)
	face(m, 0.45, -1.12, 0.8, 0.14)
	blob(m, Vector3.new(0.2, 1.3, 0.9), CFrame.new(0, 0.3, 1.4), a)
	blob(m, Vector3.new(0.15, 0.8, 0.8), CFrame.new(0, 1.2, 0.2), a)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.6, 0.15, 0.5),
			CFrame.new(0.95 * side, 0, -0.2) * CFrame.Angles(0, 0, -0.4 * side),
			a
		)
	end
end
function shapes.insecte(m, c, a)
	chibi(m, c, a)
	for _, spot in { Vector3.new(0.5, 0.3, -0.7), Vector3.new(-0.6, 1.1, -0.6), Vector3.new(0.2, 1.5, -0.5) } do
		blob(m, Vector3.one * 0.35, CFrame.new(spot), a)
	end
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.15, 1.0, 0.7),
			CFrame.new(0.55 * side, -0.4, 0.7) * CFrame.Angles(0, 0, -0.2 * side),
			a
		).Transparency =
			0.4
		blob(
			m,
			Vector3.new(0.12, 0.9, 0.12),
			CFrame.new(0.35 * side, 2, -0.2) * CFrame.Angles(0, 0, -0.35 * side),
			ink
		)
		blob(m, Vector3.one * 0.25, CFrame.new(0.5 * side, 2.4, -0.2), a, Enum.Material.Neon)
	end
end
function shapes.dragon(m, c, a)
	chibi(m, c, a)
	blob(m, Vector3.new(0.9, 0.6, 0.6), CFrame.new(0, 0.45, -1), c)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.2, 0.7, 0.2),
			CFrame.new(0.5 * side, 1.85, 0.1) * CFrame.Angles(0.3, 0, -0.3 * side),
			a
		)
		blob(
			m,
			Vector3.new(1.2, 0.15, 1),
			CFrame.new(1 * side, 0.3, 0.5) * CFrame.Angles(0, 0, 0.5 * side),
			a
		)
	end
	blob(m, Vector3.new(0.4, 0.4, 1.5), CFrame.new(0, -0.8, 1.1) * CFrame.Angles(-0.4, 0, 0), c)
end
function shapes.esprit(m, c, a)
	blob(m, Vector3.new(2, 2.3, 2), CFrame.new(0, 0.5, 0), c).Transparency = 0.3
	blob(m, Vector3.new(0.8, 0.9, 0.8), CFrame.new(0, -0.95, 0.25), a, Enum.Material.Neon).Transparency = 0.4
	blob(m, Vector3.new(0.5, 0.6, 0.5), CFrame.new(0.4, -1.3, 0.5), a, Enum.Material.Neon).Transparency = 0.4
	face(m, 0.6, -0.95, 1)
end
function shapes.robot(m, c, a)
	box(m, Vector3.new(1.4, 1.1, 1.1), CFrame.new(0, -0.5, 0), c, Enum.Material.Metal)
	box(m, Vector3.new(1.9, 1.5, 1.5), CFrame.new(0, 0.9, 0), c, Enum.Material.Metal)
	box(m, Vector3.new(1.5, 0.6, 0.1), CFrame.new(0, 0.95, -0.78), ink)
	for side = -1, 1, 2 do
		blob(m, Vector3.new(0.3, 0.3, 0.1), CFrame.new(0.38 * side, 0.95, -0.84), a, Enum.Material.Neon)
		box(m, Vector3.new(0.3, 0.8, 0.3), CFrame.new(1 * side, -0.45, 0), c, Enum.Material.Metal)
		box(m, Vector3.new(0.5, 0.3, 0.7), CFrame.new(0.35 * side, -1.2, -0.05), ink)
	end
	cyl(m, Vector3.new(0.6, 0.1, 0.1), CFrame.new(0, 1.95, 0) * CFrame.Angles(0, 0, math.pi / 2), ink)
	blob(m, Vector3.one * 0.3, CFrame.new(0, 2.3, 0), a, Enum.Material.Neon)
end
function shapes.golem(m, c, a)
	box(m, Vector3.new(1.8, 1.4, 1.4), CFrame.new(0, -0.3, 0), c, Enum.Material.Slate)
	box(m, Vector3.new(1.3, 1.1, 1.1), CFrame.new(0, 0.9, 0), c, Enum.Material.Slate)
	box(
		m,
		Vector3.new(0.4, 0.4, 0.1),
		CFrame.new(0, -0.2, -0.72) * CFrame.Angles(0, 0, math.pi / 4),
		a,
		Enum.Material.Neon
	)
	for side = -1, 1, 2 do
		blob(m, Vector3.new(0.3, 0.2, 0.2), CFrame.new(0.28 * side, 0.95, -0.56), a, Enum.Material.Neon)
		box(m, Vector3.new(0.6, 1.2, 0.6), CFrame.new(1.15 * side, -0.4, 0), c, Enum.Material.Slate)
		box(m, Vector3.new(0.7, 0.5, 0.8), CFrame.new(0.5 * side, -1.2, 0), c, Enum.Material.Slate)
	end
end
function shapes.cristal(m, c, a)
	local diamond = CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 4)
	box(m, Vector3.new(1.9, 1.9, 1.2), diamond, c, Enum.Material.Glass).Transparency = 0.2
	box(m, Vector3.new(0.8, 0.8, 0.5), diamond, a, Enum.Material.Neon).Transparency = 0.2
	face(m, 0.5, -0.6, 1, -0.04)
	for side = -1, 1, 2 do
		box(
			m,
			Vector3.new(0.4, 0.9, 0.4),
			CFrame.new(0.5 * side, -0.55, 0.15) * CFrame.Angles(0, 0.4, -0.35 * side),
			c,
			Enum.Material.Glass
		).Transparency =
			0.2
	end
end
function shapes.plante(m, c, a)
	cyl(m, Vector3.new(1, 1.4, 1.4), CFrame.new(0, -0.85, 0) * CFrame.Angles(0, 0, math.pi / 2), a)
	blob(m, Vector3.one * 1.6, CFrame.new(0, 0.4, 0), c)
	face(m, 0.4, -0.75, 0.8)
	blob(m, Vector3.new(0.3, 0.8, 0.5), CFrame.new(0, 1.35, 0), c)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.25, 1.2, 0.6),
			CFrame.new(0.5 * side, 1.4, 0) * CFrame.Angles(0, 0, -0.5 * side),
			c
		)
	end
end
function shapes.objet(m, c, a)
	cyl(m, Vector3.new(0.3, 1.4, 1.4), CFrame.new(0, -1, 0) * CFrame.Angles(0, 0, math.pi / 2), ink)
	blob(m, Vector3.one * 1.7, CFrame.new(0, 0.1, 0), c)
	face(m, 0.1, -0.8, 0.85)
	cyl(
		m,
		Vector3.new(0.1, 2.1, 2.1),
		CFrame.new(0, -0.45, 0) * CFrame.Angles(0, 0, math.pi / 2),
		a,
		Enum.Material.Neon
	).Transparency =
		0.2
	box(
		m,
		Vector3.new(0.4, 0.4, 0.3),
		CFrame.new(0, 1.2, 0) * CFrame.Angles(0, 0, math.pi / 4),
		a,
		Enum.Material.Neon
	)
end

-- Extras : `top` = hauteur du point le plus haut (unités de dessin) pour se poser dessus.
local extras = {}
function extras.cornes(m, _, a, top)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.25, 0.8, 0.25),
			CFrame.new(0.55 * side, top - 0.2, 0) * CFrame.Angles(0, 0, -0.4 * side),
			a
		)
	end
end
function extras.couronne(m, _, _, top)
	local gold = Color3.fromHex("#FFD24A")
	cyl(
		m,
		Vector3.new(0.35, 0.9, 0.9),
		CFrame.new(0, top + 0.15, 0) * CFrame.Angles(0, 0, math.pi / 2),
		gold,
		Enum.Material.Neon
	)
	for i = 0, 4 do
		local angle = i * math.pi * 2 / 5
		blob(
			m,
			Vector3.one * 0.22,
			CFrame.new(math.cos(angle) * 0.42, top + 0.42, math.sin(angle) * 0.42),
			gold,
			Enum.Material.Neon
		)
	end
end
function extras.ailes(m, _, a)
	for side = -1, 1, 2 do
		blob(
			m,
			Vector3.new(0.12, 1.2, 1.6),
			CFrame.new(0.95 * side, 0.6, 0.5) * CFrame.Angles(0, 0.6 * side, 0.4 * side),
			a,
			Enum.Material.Neon
		).Transparency =
			0.3
	end
end
function extras.antenne(m, _, a, top)
	blob(m, Vector3.new(0.1, 0.8, 0.1), CFrame.new(0, top + 0.1, 0), ink)
	blob(m, Vector3.one * 0.3, CFrame.new(0, top + 0.55, 0), a, Enum.Material.Neon)
end
function extras.halo(m, _, _, top)
	for i = 0, 11 do
		local angle = i * math.pi / 6
		blob(
			m,
			Vector3.new(0.22, 0.1, 0.22),
			CFrame.new(math.cos(angle) * 0.75, top + 0.5, math.sin(angle) * 0.75),
			Color3.fromHex("#FFF3A6"),
			Enum.Material.Neon
		)
	end
end
function extras.etoiles(m)
	local sparkle = Instance.new("Sparkles")
	sparkle.SparkleColor = Color3.fromHex("#FFF3A6")
	sparkle.Parent = m.PrimaryPart
end
function extras.flammes(m, _, a)
	local fire = Instance.new("Fire")
	fire.Color, fire.SecondaryColor, fire.Size, fire.Heat = a, Color3.fromHex("#FFD24A"), 3, 4
	fire.Parent = m.PrimaryPart
end

-- Repli si une trouvaille n'a pas d'entrée dans Looks.
local function guess(item)
	local name = string.lower(item.name)
	for _, kind in { "lapin", "chat", "oiseau", "poulpe", "dragon", "robot", "golem", "poisson" } do
		if string.find(name, kind, 1, true) then
			return kind
		end
	end
	return "esprit"
end

function Creatures.build(item, cframe)
	local look = Looks[item.id] or {}
	local model = Instance.new("Model")
	model.Name = item.id
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.one
	root.Transparency = 1
	root.Anchored, root.CanCollide, root.CanTouch, root.CanQuery = true, false, false, false
	root.CFrame = cframe
	root.Parent = model
	model.PrimaryPart = root
	local accent = look.accent or item.color:Lerp(Color3.new(1, 1, 1), 0.5)
	local shape = shapes[look.kind or guess(item)] or shapes.esprit
	shape(model, item.color, accent)
	local extra = extras[look.extra or ""]
	if extra then
		local boxCFrame, size = model:GetBoundingBox()
		local top = (root.CFrame:ToObjectSpace(boxCFrame).Y + size.Y / 2) / SCALE
		extra(model, item.color, accent, top)
	end
	return model
end

Creatures.kinds = shapes
return Creatures
