-- Construit une trouvaille en petit modèle chibi (pièces simples), à partir de Config.Looks.
local Looks = require(script.Parent.Config.Looks)

local Creatures = {}
local Ball, Block, Cyl = Enum.PartType.Ball, Enum.PartType.Block, Enum.PartType.Cylinder
local ink, white, blush = Color3.fromHex("#22223A"), Color3.new(1, 1, 1), Color3.fromHex("#FF9EB5")

local function part(model, shape, size, cframe, color, material)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.CFrame = model.PrimaryPart.CFrame * cframe
	p.Parent = model
	return p
end

local function face(m, y, z, s)
	for side = -1, 1, 2 do
		part(m, Ball, Vector3.one * 0.42 * s, CFrame.new(0.34 * s * side, y, z), ink)
		part(
			m,
			Ball,
			Vector3.one * 0.14 * s,
			CFrame.new((0.34 * side + 0.08) * s, y + 0.1 * s, z - 0.17 * s),
			white
		)
		part(
			m,
			Ball,
			Vector3.new(0.3, 0.16, 0.1) * s,
			CFrame.new(0.62 * s * side, y - 0.28 * s, z + 0.08 * s),
			blush
		)
	end
end

local function chibi(m, c)
	part(m, Ball, Vector3.new(1.5, 1.3, 1.3), CFrame.new(0, -0.55, 0), c)
	part(m, Ball, Vector3.one * 2, CFrame.new(0, 0.7, 0), c)
	face(m, 0.7, -0.88, 1)
end

local shapes = {}
function shapes.lapin(m, c, a)
	chibi(m, c)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.45, 1.6, 0.35),
			CFrame.new(0.42 * side, 2.1, 0) * CFrame.Angles(0, 0, -0.18 * side),
			c
		)
		part(
			m,
			Ball,
			Vector3.new(0.25, 1.1, 0.2),
			CFrame.new(0.44 * side, 2.1, -0.1) * CFrame.Angles(0, 0, -0.18 * side),
			a
		)
	end
end
function shapes.chat(m, c, a)
	chibi(m, c)
	for side = -1, 1, 2 do
		local ear = Instance.new("WedgePart")
		ear.Size, ear.Color = Vector3.new(0.2, 0.7, 0.6), a
		ear.Anchored, ear.CanCollide, ear.CanQuery = true, false, false
		ear.CFrame = m.PrimaryPart.CFrame
			* CFrame.new(0.55 * side, 1.75, 0)
			* CFrame.Angles(0, math.pi / 2, 0.25 * side)
		ear.Parent = m
	end
	part(
		m,
		Cyl,
		Vector3.new(1.4, 0.25, 0.25),
		CFrame.new(0, -0.6, 0.8) * CFrame.Angles(0, math.pi / 2, 0.6),
		a
	)
end
function shapes.oiseau(m, c, a)
	chibi(m, c)
	part(m, Ball, Vector3.new(0.35, 0.3, 0.5), CFrame.new(0, 0.35, -1), a)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.3, 0.9, 1.1),
			CFrame.new(0.85 * side, -0.4, 0.1) * CFrame.Angles(0, 0, 0.5 * side),
			a
		)
	end
end
function shapes.poulpe(m, c, a)
	part(m, Ball, Vector3.new(2.1, 2.3, 2.1), CFrame.new(0, 0.6, 0), c)
	face(m, 0.4, -0.95, 1)
	for i = 0, 5 do
		local angle = i * math.pi / 3
		part(
			m,
			Ball,
			Vector3.new(0.4, 1.3, 0.4),
			CFrame.new(math.cos(angle) * 0.7, -0.75, math.sin(angle) * 0.7)
				* CFrame.Angles(math.sin(angle) * 0.4, 0, -math.cos(angle) * 0.4),
			i % 2 == 0 and c or a
		)
	end
end
function shapes.poisson(m, c, a)
	part(m, Ball, Vector3.new(1.8, 1.6, 2.4), CFrame.new(0, 0.3, 0), c)
	face(m, 0.45, -1.05, 0.8)
	part(m, Ball, Vector3.new(0.2, 1.3, 0.9), CFrame.new(0, 0.3, 1.4), a)
	part(m, Ball, Vector3.new(0.15, 0.8, 0.8), CFrame.new(0, 1.2, 0.2), a)
end
function shapes.insecte(m, c, a)
	chibi(m, c)
	for _, spot in { Vector3.new(0.5, 0.3, -0.7), Vector3.new(-0.6, 1.1, -0.6), Vector3.new(0.2, 1.5, -0.5) } do
		part(m, Ball, Vector3.one * 0.35, CFrame.new(spot), a)
	end
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.12, 0.9, 0.12),
			CFrame.new(0.35 * side, 2, -0.2) * CFrame.Angles(0, 0, -0.35 * side),
			ink
		)
		part(m, Ball, Vector3.one * 0.25, CFrame.new(0.52 * side, 2.45, -0.2), a)
	end
end
function shapes.dragon(m, c, a)
	chibi(m, c)
	part(m, Ball, Vector3.new(0.9, 0.6, 0.6), CFrame.new(0, 0.45, -1), c)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.2, 0.7, 0.2),
			CFrame.new(0.5 * side, 1.85, 0.1) * CFrame.Angles(0.3, 0, -0.3 * side),
			a
		)
		part(
			m,
			Ball,
			Vector3.new(0.15, 1, 1.4),
			CFrame.new(0.9 * side, 0.1, 0.6) * CFrame.Angles(0, 0.5 * side, 0.6 * side),
			a,
			Enum.Material.Neon
		)
	end
	part(m, Ball, Vector3.new(0.4, 0.4, 1.5), CFrame.new(0, -0.8, 1.1) * CFrame.Angles(0.5, 0, 0), c)
end
function shapes.esprit(m, c, a)
	local body = part(m, Ball, Vector3.new(2, 2.3, 2), CFrame.new(0, 0.5, 0), c, Enum.Material.Neon)
	body.Transparency = 0.35
	part(m, Ball, Vector3.new(1, 0.9, 1), CFrame.new(0, -0.9, 0.3), a, Enum.Material.Neon).Transparency = 0.5
	face(m, 0.6, -0.95, 1)
end
function shapes.robot(m, c, a)
	part(m, Block, Vector3.new(1.4, 1.1, 1.1), CFrame.new(0, -0.5, 0), c, Enum.Material.Metal)
	part(m, Block, Vector3.new(1.9, 1.5, 1.5), CFrame.new(0, 0.9, 0), c, Enum.Material.Metal)
	part(m, Block, Vector3.new(1.5, 0.5, 0.1), CFrame.new(0, 0.95, -0.76), a, Enum.Material.Neon)
	part(m, Cyl, Vector3.new(0.6, 0.1, 0.1), CFrame.new(0, 1.95, 0) * CFrame.Angles(0, 0, math.pi / 2), ink)
	part(m, Ball, Vector3.one * 0.3, CFrame.new(0, 2.3, 0), a, Enum.Material.Neon)
end
function shapes.golem(m, c, a)
	part(
		m,
		Block,
		Vector3.new(1.8, 1.4, 1.4),
		CFrame.new(0, -0.3, 0) * CFrame.Angles(0, 0.2, 0.05),
		c,
		Enum.Material.Slate
	)
	part(
		m,
		Block,
		Vector3.new(1.3, 1.1, 1.1),
		CFrame.new(0, 1, 0) * CFrame.Angles(0.1, -0.2, 0),
		c,
		Enum.Material.Slate
	)
	for side = -1, 1, 2 do
		part(m, Ball, Vector3.one * 0.3, CFrame.new(0.28 * side, 1.05, -0.56), a, Enum.Material.Neon)
		part(m, Block, Vector3.new(0.6, 1.2, 0.6), CFrame.new(1.2 * side, -0.4, 0), c, Enum.Material.Slate)
	end
end
function shapes.cristal(m, c, a)
	part(
		m,
		Block,
		Vector3.new(1.3, 1.3, 1.3),
		CFrame.new(0, 0.6, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4),
		c,
		Enum.Material.Glass
	).Transparency =
		0.15
	part(
		m,
		Block,
		Vector3.new(0.6, 0.6, 0.6),
		CFrame.new(0, 0.6, 0) * CFrame.Angles(math.pi / 4, 0, math.pi / 4),
		a,
		Enum.Material.Neon
	)
end
function shapes.plante(m, c, a)
	part(m, Cyl, Vector3.new(1, 1.4, 1.4), CFrame.new(0, -0.8, 0) * CFrame.Angles(0, 0, math.pi / 2), a)
	part(m, Ball, Vector3.one * 1.4, CFrame.new(0, 0.3, 0), c)
	face(m, 0.3, -0.62, 0.7)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.25, 1.2, 0.6),
			CFrame.new(0.5 * side, 1.3, 0) * CFrame.Angles(0, 0, -0.5 * side),
			c
		)
	end
end
function shapes.objet(m, c, a)
	part(m, Cyl, Vector3.new(0.3, 1.4, 1.4), CFrame.new(0, -0.9, 0) * CFrame.Angles(0, 0, math.pi / 2), ink)
	part(m, Ball, Vector3.one * 1.5, CFrame.new(0, 0.4, 0), c, Enum.Material.Neon)
	part(
		m,
		Block,
		Vector3.new(0.25, 2.2, 0.25),
		CFrame.new(0, 0.4, 0) * CFrame.Angles(0, 0, 0.6),
		a,
		Enum.Material.Neon
	)
end

local extras = {}
function extras.cornes(m, _, a)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.25, 0.8, 0.25),
			CFrame.new(0.55 * side, 1.9, 0) * CFrame.Angles(0, 0, -0.4 * side),
			a
		)
	end
end
function extras.couronne(m)
	local gold = Color3.fromHex("#FFD24A")
	part(
		m,
		Cyl,
		Vector3.new(0.35, 0.9, 0.9),
		CFrame.new(0, 1.85, 0) * CFrame.Angles(0, 0, math.pi / 2),
		gold,
		Enum.Material.Neon
	)
	for i = 0, 4 do
		local angle = i * math.pi * 2 / 5
		part(
			m,
			Ball,
			Vector3.one * 0.22,
			CFrame.new(math.cos(angle) * 0.42, 2.12, math.sin(angle) * 0.42),
			gold,
			Enum.Material.Neon
		)
	end
end
function extras.ailes(m, _, a)
	for side = -1, 1, 2 do
		part(
			m,
			Ball,
			Vector3.new(0.12, 1.2, 1.6),
			CFrame.new(1.05 * side, 0.6, 0.5) * CFrame.Angles(0, 0.6 * side, 0.4 * side),
			a,
			Enum.Material.Neon
		).Transparency =
			0.3
	end
end
function extras.antenne(m, _, a)
	part(m, Ball, Vector3.new(0.1, 0.8, 0.1), CFrame.new(0, 2, 0), ink)
	part(m, Ball, Vector3.one * 0.3, CFrame.new(0, 2.45, 0), a, Enum.Material.Neon)
end
function extras.halo(m)
	local ring = part(
		m,
		Cyl,
		Vector3.new(0.08, 1.5, 1.5),
		CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0, math.pi / 2),
		Color3.fromHex("#FFF3A6"),
		Enum.Material.Neon
	)
	ring.Transparency = 0.25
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
	root.Anchored, root.CanCollide, root.CanQuery = true, false, false
	root.CFrame = cframe
	root.Parent = model
	model.PrimaryPart = root
	local accent = look.accent or item.color:Lerp(Color3.new(1, 1, 1), 0.5)
	local shape = shapes[look.kind or guess(item)] or shapes.esprit
	shape(model, item.color, accent)
	local extra = extras[look.extra or ""]
	if extra then
		extra(model, item.color, accent)
	end
	return model
end

Creatures.kinds = shapes
return Creatures
