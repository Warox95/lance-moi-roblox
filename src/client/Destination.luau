local fx = require(script.Parent.Effects)
local v, cf, rot = Vector3.new, CFrame.new, CFrame.Angles
local hex, mat = Color3.fromHex, Enum.Material
local white, ink = hex("FFF9EF"), hex("202342")
local surfaces = { "83D873", "DAF4FF", "42568C", "395075", "E6D6F1", "562739", "9BE9FD", "DA80D8" }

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

local function disc(parent, frame, diameter, depth, color, material)
	return part(
		parent,
		frame * rot(0, 0, math.pi / 2),
		v(depth, diameter, diameter),
		color,
		Enum.PartType.Cylinder,
		material
	)
end

local function ring(parent, frame, radius, width, color)
	for i = 1, 32 do
		part(
			parent,
			frame * rot(0, i * math.pi / 16, 0) * cf(0, 0, radius),
			v(radius * 0.2, width, width),
			color,
			nil,
			mat.Neon
		)
	end
end

local function island(parent, layer, base)
	local i, accent = layer.id, layer.accent
	assert(surfaces[i] and accent, "Palette de destination absente")
	local ground = hex(surfaces[i])
	local ball = Enum.PartType.Ball
	disc(parent, base * cf(0, -2.7, 0), 35, 3.8, ground:Lerp(ink, 0.6))
	disc(parent, base * cf(0, -1.15, 0), 38, 0.45, accent, mat.Neon)
	disc(parent, base * cf(0, -0.5, 0), 39, 1, ground)
	if i == 7 then
		ring(parent, base * rot(-0.2, 0, 0.25), 26, 0.5, white)
		ring(parent, base * rot(-0.2, 0, 0.25), 29, 0.24, accent)
	elseif i == 4 then
		ring(parent, base, 16, 0.18, accent)
		for side = -1, 1, 2 do
			local arm = base * cf(23 * side, 0, -6)
			part(parent, arm, v(14, 1, 1), white)
			for j = -2, 2 do
				part(
					parent,
					arm * cf(5 * side, 0, j * 3) * rot(0, 0, side * 0.4),
					v(9, 0.5, 2.8),
					hex("546CE2"),
					nil,
					mat.Metal
				)
			end
		end
	end
	for j = 1, 16 do
		local axis = base * rot(0, j * math.pi / 8, 0)
		local edge = axis * cf(0, 0, 17)
		local h = 2 + j * 7 % 5
		local color = j % 2 == 0 and accent or white
		if i == 1 or i == 8 then
			part(parent, edge * cf(0, -2, 0), v(9, 7, 9), ground, ball)
			if j >= 4 and j <= 12 then
				part(parent, edge * cf(0, h / 2, 0), v(0.35, h, 0.35), i == 1 and hex("348E72") or white)
				local crown = edge * cf(0, h, 0)
				part(parent, crown, Vector3.one * 3, i == 1 and hex("FFCA46") or color, ball)
				for k = 1, 5 do
					part(
						parent,
						crown * rot(0, 0, k * math.pi * 0.4) * cf(0, 1.7, 0),
						Vector3.one * 1.7,
						i == 1 and white or hex("FF79B9"),
						ball
					)
				end
			end
		elseif i == 2 then
			part(parent, edge * cf(0, -1, 0), v(11, h + 2, 10), j % 2 == 0 and white or ground, ball)
			part(parent, edge * cf(0, -5, 0), v(8, h, 9), hex("ABDAFF"), ball)
		elseif i == 3 or i == 7 then
			local shard = edge * cf(0, h / 3, 0) * rot(-0.3, 0, 0.25)
			part(parent, shard, v(1.7, h, 1.7), color, nil, mat.Ice)
			if i == 3 and j >= 4 and j <= 12 then
				part(
					parent,
					edge * cf(0, h + 2, 1) * rot(0, 0, 0.18),
					v(6, 9, 0.25),
					j % 2 == 0 and accent or hex("A475FF"),
					nil,
					mat.Neon
				).Transparency =
					0.46
			end
		elseif i == 4 then
			part(parent, edge, v(3, 1, 4), white, nil, mat.Metal)
			part(parent, edge * cf(0, 0.55, 0), v(2, 0.16, 0.6), accent, nil, mat.Neon)
		elseif i == 5 then
			local crater = edge * cf(0, 0, -(j % 6))
			disc(parent, crater, h, 0.5, white)
			disc(parent, crater * cf(0, 0.26, 0), h * 0.78, 0.08, hex("AE9CCB"))
			part(parent, edge * cf(0, -2, 0), Vector3.one * (h + 2), ground, ball)
		else
			part(parent, edge * rot(0, 0, 0.3), v(4, h, 4), ink, nil, mat.Basalt)
			part(
				parent,
				edge * cf(0, 0.02, -4) * rot(0, j * 0.15, 0),
				v(0.38, 0.08, 8),
				hex("FF922E"),
				nil,
				mat.Neon
			)
		end
	end
	-- Repère géant reconnaissable, au fond à gauche (visible de la caméra d'atterrissage).
	local at = base * cf(-10, 0, -13)
	if i == 1 then
		disc(parent, at * cf(0, 6, 0), 0.8, 12, hex("348E72"))
		local head = at * cf(0, 13, 0)
		part(parent, head, Vector3.one * 4, hex("FFCA46"), ball)
		for k = 1, 6 do
			part(
				parent,
				head * rot(0, 0, k * math.pi / 3) * cf(0, 2.8, -0.3),
				Vector3.one * 3,
				hex("FF79B9"),
				ball
			)
		end
	elseif i == 2 then
		for k = -1, 1 do
			local h = 10 + (1 - math.abs(k)) * 5
			disc(parent, at * cf(k * 4, h / 2, 0), 4, h, white)
			part(parent, at * cf(k * 4, h + 1, 0), Vector3.one * 4.6, accent, ball)
		end
	elseif i == 3 then
		for side = -1, 1, 2 do
			part(
				parent,
				at * cf(side * 4, 6, 0) * rot(0, 0, -side * 0.2),
				v(1.6, 13, 1.6),
				accent,
				nil,
				mat.Ice
			)
		end
		part(parent, at * cf(0, 14, 0), Vector3.one * 3, hex("A475FF"), ball, mat.Neon)
	elseif i == 4 then
		disc(parent, at * cf(0, 7, 0), 0.6, 14, white, mat.Metal)
		disc(parent, at * cf(0, 14, 0) * rot(0.7, 0, 0), 7, 0.4, white, mat.Metal)
		part(parent, at * cf(0, 15.2, 1), Vector3.one, hex("FF4D6D"), ball, mat.Neon)
	elseif i == 5 then
		for k = 0, 2 do
			disc(parent, at * cf(0, 1.5 + k * 3, 0), 4.2, 3, k % 2 == 0 and white or hex("FFC2E2"))
		end
		disc(parent, at * cf(4, 5, 0), 0.3, 10, white)
		part(parent, at * cf(6, 8.7, 0), v(4, 2.5, 0.2), accent)
	elseif i == 6 then
		for k = 0, 2 do
			disc(parent, at * cf(0, 1.5 + k * 3, 0), 12 - k * 3, 3, ink, mat.Basalt)
		end
		local lava = disc(parent, at * cf(0, 9.1, 0), 5, 0.3, hex("FF922E"), mat.Neon)
		part(parent, at * cf(0, 4.8, 4.5) * rot(1.13, 0, 0), v(1.2, 0.4, 9.4), hex("FF922E"), nil, mat.Neon)
		local glow = Instance.new("PointLight")
		glow.Color, glow.Range, glow.Brightness = hex("FF922E"), 20, 2
		glow.Parent = lava
	elseif i == 7 then
		part(parent, at * cf(0, 8, 0) * rot(0, 0.4, 0.08), v(2.5, 16, 2.5), accent, nil, mat.Ice)
		part(parent, at * cf(-3, 5.5, 1) * rot(0.1, 0, 0.25), v(2, 11, 2), white, nil, mat.Ice)
		part(parent, at * cf(3, 4.5, -1) * rot(-0.1, 0, -0.2), v(1.8, 9, 1.8), accent, nil, mat.Ice)
	else
		disc(parent, at * cf(0, 6, 0), 0.7, 12, white)
		local candy = at * cf(0, 14, 0) * rot(math.pi / 2, 0, 0)
		disc(parent, candy, 8, 1, accent)
		disc(parent, candy * cf(0, 0.15, 0), 5.5, 1, white)
		disc(parent, candy * cf(0, 0.3, 0), 2.5, 1, accent)
	end
	-- Prairie et nuages n'ont pas de planète dessous : socle flottant arrondi.
	if i <= 2 then
		local under = i == 2 and white or ground:Lerp(ink, 0.45)
		part(parent, base * cf(0, -14, 0), Vector3.one * 28, under, ball)
		part(parent, base * cf(0, -26, 0), Vector3.one * 16, under:Lerp(ink, 0.2), ball)
		part(parent, base * cf(0, -34, 0), Vector3.one * 7, under:Lerp(ink, 0.35), ball)
	end
end

return function(parent, layer, origin, item)
	local scene = Instance.new("Model")
	scene.Name = layer.name
	scene.Parent = parent
	local base = cf(origin)
	island(scene, layer, base)
	local impact = base * cf(5, 0, -2)
	local pod = Instance.new("Model")
	pod.Name = "Capsule"
	local ball = Enum.PartType.Ball
	part(pod, cf(), v(3, 3.8, 3), white, ball)
	disc(pod, cf(), 3.18, 0.48, ink)
	part(pod, cf(0, 0, 1.5), Vector3.one * 0.86, layer.accent, ball, mat.Neon)
	pod.WorldPivot = cf()
	local hit, opened, portal = false, false, false
	pod:PivotTo(impact * cf(0, 36, 0))

	local pet
	return function(elapsed, collected, returning)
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
				fx.impact(impact.Position, layer.accent)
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
			pet = Instance.new("Model")
			pet.Name = item.name
			part(pet, cf(), v(3.2, 2.9, 2.8), item.color, ball)
			for side = -1, 1, 2 do
				part(pet, cf(side, 1.25, 0) * rot(0, 0, -side * 0.36), v(0.85, 1.9, 0.72), item.color, ball)
				part(pet, cf(side * 0.62, 0.15, 1.26), v(0.42, 0.64, 0.28), ink, ball)
				part(pet, cf(side * 0.62 + 0.05, 0.28, 1.4), Vector3.one * 0.13, white, ball)
				part(pet, cf(side * 0.85, -0.35, 1.16), v(0.46, 0.2, 0.16), hex("FF98AD"), ball)
				part(pet, cf(side * 0.72, -1.18, 0.4), v(1, 0.64, 1.1), white, ball)
			end
			part(pet, cf(0, -0.23, 1.4), v(0.32, 0.21, 0.16), ink, ball)
			pet.WorldPivot = cf()
			pet.Parent = scene
		end
		if pet then
			local rise = math.clamp((elapsed - 1.25) / 0.55, 0, 1)
			local pos = impact * cf(0, 2 + math.sin(rise * math.pi) * 2 + 0.15 * math.sin(elapsed * 5), 0)
			pet:PivotTo(pos * rot(0, rise * 2 * math.pi, 0))
			if collected or returning then
				pet:Destroy()
				pet = nil
				pod:Destroy()
			end
		end
		if returning and not portal then
			portal = true
			local gate = base * cf(0, 4, -5) * rot(math.pi / 2, 0, 0)
			ring(scene, gate, 5, 0.6, layer.accent)
			ring(scene, gate, 4.4, 0.18, white)
			disc(scene, gate, 8.7, 0.2, layer.accent, mat.Neon).Transparency = 0.35
			fx.sound("whoosh")
		end
		return age >= 0 and math.max(0, 0.42 - age * 1.4) or 0
	end
end
