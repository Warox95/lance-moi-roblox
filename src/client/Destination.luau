-- Île d'arrivée de chaque planète (5 à 8 : les seules destinations). Décor en Parts et SpecialMesh, éléments
-- qui s'animent dès le plongeon final, capsule qui tombe puis libère la vraie créature trouvée.
-- Repère : +Z vers la caméra d'arrivée ; décor bas (< 6) au bord, grands repères au fond (-Z), hauts de 13 max.
local Creatures =
	require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Creatures"))
local fx = require(script.Parent.Effects)
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local hex, mat = Color3.fromHex, Enum.Material
local ball, cylinder = Enum.PartType.Ball, Enum.PartType.Cylinder
local white, ink, pink = hex("FFF9EF"), hex("202342"), hex("FFC2E2")
local lava, hot = hex("FF922E"), hex("FFE08A")
local grounds = { [5] = hex("E6D6F1"), [6] = hex("562739"), [7] = hex("9BE9FD"), [8] = hex("DA80D8") }

local function part(parent, frame, size, color, shape, material)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	p.Shape = shape or Enum.PartType.Block
	p.Material = material or mat.SmoothPlastic
	p.Size, p.CFrame, p.Color = size, frame, color
	p.Parent = parent
	return p
end

-- Cylindre debout (axe vertical) : sols, guimauves, mâts, bâtons.
local function disc(parent, frame, diameter, depth, color, material)
	return part(
		parent,
		frame * rot(0, 0, math.pi / 2),
		v(depth, diameter, diameter),
		color,
		cylinder,
		material
	)
end

-- Ovale (Shape Ball force une taille ronde) : boules de gomme, bonbons, barbe à papa.
local function blob(parent, frame, size, color, material)
	local p = part(parent, frame, size, color, nil, material)
	Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
	return p
end

-- Anneau de 24 segments lumineux autour de l'axe Y du repère.
local function ring(parent, frame, radius, width, color)
	local segments = {}
	for i = 1, 24 do
		segments[i] = part(
			parent,
			frame * rot(0, i * math.pi / 12, 0) * cf(0, 0, radius),
			v(radius * 0.275, width, width),
			color,
			nil,
			mat.Neon
		)
	end
	return segments
end

-- Chaque île renvoie sa fonction d'animation (t = secondes depuis l'atterrissage).
local builders = {}

-- Lune Guimauve : guimauves qui rebondissent, tour de guimauves et drapeau, cratère de chocolat chaud.
builders[5] = function(scene, base, accent, ground)
	for j = 1, 12 do
		local size = Vector3.one * (3 + j % 3)
		part(
			scene,
			base * rot(0, j * math.pi / 6, 0) * cf(0, -1.4, 17.5),
			size,
			j % 3 == 0 and white or ground,
			ball
		)
	end
	for _, c in { { -8, 3, 5 }, { 9, 8, 4.5 }, { -3, 10, 4 }, { 12, -3, 3.5 } } do
		disc(scene, base * cf(c[1], 0.1, c[2]), c[3], 0.3, white)
		disc(scene, base * cf(c[1], 0.2, c[2]), c[3] * 0.72, 0.3, ground:Lerp(ink, 0.18))
	end
	local tower = base * cf(-8, 0, -12)
	for k = 0, 2 do
		disc(
			scene,
			tower * cf(0, 1.5 + k * 3, 0) * rot(0, 0, 0.04 * (k - 1)),
			6 - k * 0.7,
			3,
			k == 1 and pink or white
		)
	end
	disc(scene, tower * cf(0, 11, 0), 0.3, 4, white)
	local pole = tower * cf(0, 12.2, 0)
	local flag = part(scene, pole * cf(1.6, 0, 0), v(3, 1.8, 0.15), accent)
	local cocoa = base * cf(8, 0, -11)
	disc(scene, cocoa * cf(0, 0.4, 0), 8, 0.8, white)
	disc(scene, cocoa * cf(0, 0.32, 0), 6.6, 0.8, hex("6B3E26"))
	local floats, hops = {}, {}
	for k = 1, 3 do
		floats[k] = part(scene, cocoa, Vector3.one * 1.3, k == 2 and pink or white)
	end
	for k, at in { { -15, 2 }, { 15, 1 }, { -14, -6 }, { 14, -5 }, { -2, -15 }, { 3, -16 } } do
		local foot = base * cf(at[1], 0, at[2]) * rot(0, k, 0)
		hops[k] = { disc(scene, foot * cf(0, 1.5, 0), 3.4, 3, k % 2 == 0 and pink or white), foot }
	end
	return function(t)
		flag.CFrame = pole * rot(0, 0.35 * math.sin(t * 5), 0) * cf(1.6, 0, 0)
		for k, piece in floats do
			local a = t * 0.7 + k * 2.1
			piece.CFrame = cocoa
				* cf(1.8 * math.cos(a), 0.85 + 0.12 * math.sin(t * 3 + k), 1.8 * math.sin(a))
				* rot(0.3, a * 2, 0.2)
		end
		-- Saut en cloche : écrasée au contact du sol, étirée en l'air.
		for k, hop in hops do
			local p = (t * 1.15 + k * 0.37) % 1
			local air = 4 * p * (1 - p)
			local squash = (1 - air) ^ 6
			local h, d = 3 * (1 - 0.3 * squash + 0.1 * air), 3.4 * (1 + 0.15 * squash)
			hop[1].Size = v(h, d, d)
			hop[1].CFrame = hop[2] * cf(0, h / 2 + 3.2 * air, 0) * rot(0, 0, math.pi / 2)
		end
	end
end

-- Planète Braise : volcan qui crache des bombes de lave, coulée qui descend jusqu'à un lac qui bouillonne.
builders[6] = function(scene, base, accent, ground)
	for j = 1, 12 do
		local edge = base * rot(0, j * math.pi / 6, 0) * cf(0, 0, 17)
		part(scene, edge * rot(0, j, 0.3), v(4, 1.5 + j * 7 % 4, 4), ink, nil, mat.Basalt)
		part(scene, edge * cf(0, 0.05, -4) * rot(0, j * 0.15, 0), v(0.4, 0.1, 7), lava, nil, mat.Neon)
	end
	local volcano = base * cf(-7, 0, -12)
	for k = 0, 5 do
		disc(
			scene,
			volcano * cf(0, 0.75 + k * 1.5, 0),
			13 - k * 1.7,
			1.5,
			k % 2 == 0 and ink or ground,
			mat.Basalt
		)
	end
	local crater = disc(scene, volcano * cf(0, 9.05, 0), 3.6, 0.3, lava, mat.Neon)
	local light = Instance.new("PointLight")
	light.Color, light.Range = accent, 22
	light.Parent = crater
	local lake = base * cf(10, 0, -8)
	disc(scene, lake * cf(0, 0.06, 0), 7.8, 0.25, ink, mat.Basalt)
	disc(scene, lake * cf(0, 0.12, 0), 6.5, 0.3, lava, mat.Neon)
	-- Coulée : du bord du cratère au pied du volcan (posée sur les arêtes des marches), puis jusqu'au lac.
	local flank = volcano * rot(0, 0.3, 0)
	local path = { (flank * cf(0, 9.1, 2.45)).Position, (flank * cf(0, 0.1, 7.55)).Position }
	for _, at in { { -1, -8.5 }, { 4, -9.5 }, { 10, -8 } } do
		table.insert(path, (base * cf(at[1], 0.12, at[2])).Position)
	end
	local flow, ends = {}, { 0 }
	for k = 2, #path do
		local a, b = path[k - 1], path[k]
		ends[k] = ends[k - 1] + (b - a).Magnitude
		flow[k - 1] = part(
			scene,
			CFrame.lookAt((a + b) / 2, b),
			v(1.6, 0.3, (b - a).Magnitude + 0.8),
			lava,
			nil,
			mat.Neon
		)
	end
	-- Point de la coulée à la fraction s (0 = cratère, 1 = lac).
	local function along(s)
		local d = s % 1 * ends[#path]
		for k = 2, #path do
			if d <= ends[k] then
				return path[k]:Lerp(path[k - 1], (ends[k] - d) / (ends[k] - ends[k - 1]))
			end
		end
		return path[#path]
	end
	local drops, bombs, bubbles = {}, {}, {}
	for k = 1, 4 do
		drops[k] = part(scene, base, Vector3.one, hot, ball, mat.Neon)
	end
	for k = 1, 3 do
		bombs[k] = part(scene, base, Vector3.one * (0.7 + 0.2 * k), k == 2 and hot or lava, ball, mat.Neon)
		bubbles[k] = part(
			scene,
			lake * cf(1.8 * math.cos(k * 2.3), 0.2, 1.8 * math.sin(k * 2.3)),
			Vector3.one,
			hot,
			ball
		)
	end
	return function(t)
		-- La lave « coule » : vagues de couleur et gouttes brillantes qui descendent jusqu'au lac.
		for k, segment in flow do
			segment.Color = lava:Lerp(hot, 0.5 + 0.5 * math.sin(t * 6 - k * 1.3))
		end
		for k, drop in drops do
			drop.Position = along(t * 0.22 + k / 4) + Vector3.yAxis * 0.3
		end
		-- Bombes : arc parabolique depuis le cratère, retombent dans le cône (invisibles) puis repartent.
		for k, bomb in bombs do
			local u, a = (t + k * 0.55) % 1.6, k * 2.1
			bomb.Position = crater.Position
				+ v(1.4 * math.cos(a) * u, 14 * u - 10 * u * u, 1.4 * math.sin(a) * u)
		end
		for k, bubble in bubbles do
			bubble.Size = Vector3.one * (0.3 + 1.5 * ((t * 0.9 + k * 0.33) % 1))
		end
		light.Brightness = 2 + math.sin(t * 9)
	end
end

-- Glacia aux Anneaux : anneau planétaire où dérivent des glaçons, cristaux géants qui scintillent, igloo.
builders[7] = function(scene, base, accent, ground)
	local tilt = base * cf(0, 3, 0) * rot(-0.2, 0, 0.25)
	for i, segment in ring(scene, tilt, 27, 0.7, accent) do
		if i % 2 == 0 then
			segment.Color = white
		end
	end
	local chunks, cores, tips = {}, {}, {}
	for k = 1, 8 do
		chunks[k] =
			part(scene, tilt, Vector3.one * (1.2 + k % 3 * 0.5), k % 2 == 0 and white or ground, nil, mat.Ice)
	end
	local cluster = base * cf(-8, 0, -11)
	for k = 0, 4 do
		local h = 12 - k * 1.8
		local frame = cluster
			* rot(0, k * 1.3, 0)
			* cf(0, 0, k > 0 and 2.4 or 0)
			* rot(k > 0 and 0.3 or 0, 0, 0)
			* cf(0, h / 2 - 0.4, 0)
			* rot(0, math.pi / 4, 0)
		part(scene, frame, v(2.6, h, 2.6), k % 2 == 0 and accent or white, nil, mat.Ice).Transparency = 0.25
		part(scene, frame * cf(0, h / 2, 0) * rot(0, 0, math.pi / 4), v(1.84, 1.84, 2.6), white, nil, mat.Ice)
		cores[k + 1] = part(scene, frame, v(1, h * 0.8, 1), accent, nil, mat.Neon)
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range = accent, 18
	light.Parent = cores[1]
	for j = 1, 12 do
		local h = 2 + j * 5 % 3
		local frame = base
			* rot(0, j * math.pi / 6, 0)
			* cf(0, 0, 16.5)
			* rot(0.3, 0, 0)
			* cf(0, h / 2, 0)
			* rot(0, math.pi / 4, 0)
		part(scene, frame, v(1.5, h, 1.5), j % 2 == 0 and accent or white, nil, mat.Ice)
		tips[j] = part(
			scene,
			frame * cf(0, h / 2, 0) * rot(0, 0, math.pi / 4),
			Vector3.one * 0.9,
			white,
			nil,
			mat.Neon
		)
	end
	local igloo = base * cf(9, 0, -10)
	part(scene, igloo, Vector3.one * 8, white, ball, mat.Snow)
	part(scene, igloo * cf(0, 1.4, 4.2) * rot(0, math.pi / 2, 0), v(3, 3, 3), white, cylinder, mat.Snow)
	part(scene, igloo * cf(0, 1.3, 5.75) * rot(0, math.pi / 2, 0), v(0.1, 2.2, 2.2), hex("1E3A66"), cylinder)
	return function(t)
		for k, chunk in chunks do
			chunk.CFrame = tilt
				* rot(0, k * math.pi / 4 + t * 0.3, 0)
				* cf(0, 0.6 * math.sin(t * 2 + k), 27)
				* rot(t * 1.5 + k, t + k, 0)
		end
		-- Cœurs des cristaux : vague de lumière ; pointes du bord : éclat qui fait le tour de l'île.
		for k, core in cores do
			local glow = 0.5 + 0.5 * math.sin(t * 4 - k * 1.2)
			core.Transparency = 0.6 - 0.55 * glow
			core.Color = accent:Lerp(white, glow)
		end
		for j, tip in tips do
			tip.Transparency = 0.85 - 0.85 * math.max(0, math.sin(t * 3 - j * math.pi / 6)) ^ 3
		end
		light.Brightness = 1.5 + math.sin(t * 4)
	end
end

-- Nébuleuse Bonbon : sucettes géantes qui tournent, boules de gomme qui gigotent, bonbons en orbite.
builders[8] = function(scene, base, accent)
	local candy = { hex("FF4D6D"), hex("FFD84D"), hex("7CE3FF"), hex("A0FF8A"), hex("FF9D3D") }
	for j = 1, 14 do
		part(
			scene,
			base * rot(0, j * 2.4, 0) * cf(0, 0.06, 4 + j * 7 % 11) * rot(0, j, 0),
			v(1, 0.18, 0.3),
			candy[j % 5 + 1]
		)
	end
	local spokes, gums, sweets = {}, {}, {}
	for k, s in { { -8, -12, 7, 5, accent }, { 9, -11, 5.5, 3.5, candy[3] } } do
		local stick = base * cf(s[1], 0, s[2])
		disc(scene, stick * cf(0, s[4] / 2, 0), 0.7, s[4], white)
		local head = stick * cf(0, s[4] + s[3] / 2, 0)
		part(scene, head * rot(0, math.pi / 2, 0), v(1, s[3], s[3]), s[5], cylinder)
		-- Rayons blancs sur les deux faces : c'est eux qui montrent que la sucette tourne.
		for side = -1, 1, 2 do
			local face = head * cf(0, 0, side * 0.56)
			part(scene, face * rot(0, math.pi / 2, 0), v(0.12, s[3] * 0.25, s[3] * 0.25), white, cylinder)
			for i = 1, 3 do
				local spoke = part(scene, face, v(s[3] * 0.92, 0.6, 0.12), white)
				table.insert(spokes, { spoke, face, 3 - 2 * k, i * math.pi / 3 })
			end
		end
	end
	for side = -1, 1, 2 do
		local foot = base * cf(side * 13, 0, -4)
		for k = 0, 3 do
			disc(scene, foot * cf(0, 0.65 + k * 1.3, 0), 1.6, 1.3, k % 2 == 0 and candy[1] or white)
		end
		part(scene, foot * cf(0, 5.6, 0), Vector3.one * 1.9, candy[1], ball)
	end
	for j = 1, 12 do
		local foot = base * rot(0, j * math.pi / 6, 0) * cf(0, 0, 16.5)
		gums[j] = { blob(scene, foot * cf(0, 1.1, 0), v(3, 2.6, 3), candy[j % 5 + 1]), foot }
	end
	for k, c in { { -3, 1.6, 5 }, { 0, 2.6, 6 }, { 3.2, 1.8, 4.6 }, { 1, 4.2, 4 } } do
		blob(
			scene,
			base * cf(c[1], c[2], -16),
			v(c[3], c[3] * 0.75, c[3] * 0.8),
			k % 2 == 0 and hex("9FD8FF") or pink
		)
	end
	local orbit = base * cf(0, 0, -5)
	for k = 1, 6 do
		sweets[k] = blob(scene, orbit, v(2.2, 1.1, 1.1), candy[k % 5 + 1], mat.Neon)
	end
	return function(t)
		for _, spoke in spokes do
			spoke[1].CFrame = spoke[2] * rot(0, 0, t * 2 * spoke[3] + spoke[4])
		end
		for j, gum in gums do
			local w = 0.12 * math.sin(t * 8 + j)
			gum[1].Size = v(3 * (1 + w), 2.6 * (1 - w), 3 * (1 + w))
			gum[1].CFrame = gum[2] * cf(0, 1.3 * (1 - w) - 0.2, 0)
		end
		for k, sweet in sweets do
			sweet.CFrame = orbit
				* rot(0, t * 0.5 + k * math.pi / 3, 0)
				* cf(0, 11 + 0.8 * math.sin(t * 2 + k), 8)
				* rot(t * 2, 0, t * 3)
		end
	end
end

return function(parent, layer, origin, item)
	local scene = Instance.new("Model")
	scene.Name = layer.name
	scene.Parent = parent
	local base = cf(origin)
	local accent, ground = layer.accent, grounds[layer.id] or white
	disc(scene, base * cf(0, -2.7, 0), 35, 3.8, ground:Lerp(ink, 0.6))
	disc(scene, base * cf(0, -1.15, 0), 38, 0.45, accent, mat.Neon)
	disc(
		scene,
		base * cf(0, -0.5, 0),
		39,
		1,
		ground,
		layer.id == 6 and mat.Basalt or layer.id == 7 and mat.Ice or nil
	)
	local build = builders[layer.id]
	local animate = build and build(scene, base, accent, ground)
	local impact = base * cf(5, 0, -2)
	local pod = Instance.new("Model")
	pod.Name = "Capsule"
	part(pod, cf(), v(3, 3.8, 3), white, ball)
	disc(pod, cf(), 3.18, 0.48, ink)
	part(pod, cf(0, 0, 1.5), Vector3.one * 0.86, accent, ball, mat.Neon)
	pod.WorldPivot = cf()
	local hit, opened, portal = false, false, false
	pod:PivotTo(impact * cf(0, 36, 0))

	local creature, feet
	return function(elapsed, collected, returning)
		-- Décor animé dès le plongeon final (rien à calculer pendant le reste du vol).
		if elapsed < -1.6 then
			return 0
		end
		if animate then
			animate(elapsed)
		end
		if elapsed < 0 then
			return 0
		end
		local age = elapsed - 0.85
		if not hit then
			if not pod.Parent then
				pod.Parent = scene
			end
			pod:PivotTo(impact * cf(0, 1.9 + 34 * (1 - math.clamp(elapsed / 0.85, 0, 1) ^ 2), 0))
			if age >= 0 then
				hit = true
				fx.sound("landing")
				fx.impact(impact.Position, accent)
				fx.zoom(7, 0.25)
			end
		end
		if elapsed >= 1.25 and not opened and item.color then
			opened = true
			fx.sound("capsule")
			fx.capsule(impact.Position + v(0, 2, 0), item.rarity)
			for _, piece in pod:GetChildren() do
				fx.tween(piece, 0.32, {
					Position = piece.Position + v(0, piece.Shape == ball and 5 or -1.5, 0),
					Transparency = 1,
				})
			end
			-- La vraie créature (celle des socles) ; « feet » = hauteur de son pivot au-dessus de ses pieds.
			creature = Creatures.build(item, impact)
			local box, size = creature:GetBoundingBox()
			feet = impact.Y - (box.Y - size.Y / 2) + 0.3
			creature.Parent = scene
		end
		if creature then
			-- Jaillit en tournant puis flotte, face à la caméra (les créatures regardent vers -Z).
			local rise = math.clamp((elapsed - 1.25) / 0.55, 0, 1)
			local lift = feet + math.sin(rise * math.pi) * 2 + 0.15 * math.sin(elapsed * 5)
			creature:PivotTo(impact * cf(0, lift, 0) * rot(0, math.pi + rise * 2 * math.pi, 0))
			if collected or returning then
				creature:Destroy()
				creature = nil
				pod:Destroy()
			end
		end
		if returning and not portal then
			portal = true
			local gate = base * cf(0, 4, -5) * rot(math.pi / 2, 0, 0)
			ring(scene, gate, 5, 0.6, accent)
			ring(scene, gate, 4.4, 0.18, white)
			disc(scene, gate, 8.7, 0.2, accent, mat.Neon).Transparency = 0.35
			fx.sound("whoosh")
		end
		return age >= 0 and math.max(0, 0.42 - age * 1.4) or 0
	end
end
