local shared = game.ReplicatedStorage.Shared
local Course = require(shared.Course)
local Flight = require(shared.Flight)
local Vfx = require(shared.Config.Vfx)
local colors = {
	magnet = "36F9EE",
	double = "FFAC29",
	rain = "B77AFF",
	shield = "579DFF",
	hazard = "FF485C",
	coin = "FFD539",
	capsule = "FF68D5",
	clover = "3DFF6E",
}
local function part(parent, name, size, color)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Size = size
	p.Name = name
	p.Parent = parent
	return p
end
-- Silhouettes lisibles depuis les deux côtés du couloir.
local function obstacle(body, index)
	local function shape(x, z, w, h, angle, hex, round)
		local piece = part(body, "Obstacle", Vector3.new(w, 1.5, h), Color3.fromHex(hex))
		piece.Material = Enum.Material.SmoothPlastic
		if round then
			piece.Shape = Enum.PartType.Ball
		end
		piece:SetAttribute("Relative", CFrame.new(x, 0, z) * CFrame.Angles(0, angle, 0))
	end
	if index == 1 then
		for _, side in { -1, 1 } do
			shape(side * 2, 0, 4.7, 1.8, side * 0.5, "34224D", true)
			shape(side * 3.4, -0.5, 2.1, 1.2, -side * 0.6, "543971", true)
		end
		shape(0, 1.4, 1.2, 2, 0, "FFA128", true)
		shape(0, 0, 2.2, 4, 0, "FEF1D2", true)
	elseif index == 2 then
		for i = -1, 1 do
			shape(2 * i, 1 - math.abs(i), 4, 3.8, 0, "393958", true)
		end
		shape(0, -2, 1.4, 3, -0.5, "FFE448")
	elseif index == 3 then
		shape(0, 0, 2.8, 3.5, 0, "A8BBD3")
		for _, side in { -1, 1 } do
			shape(side * 2.9, 0, 2.6, 4, 0, "202C64")
			shape(side * 2.9, 0, 2.6, 0.35, 0, "52D1FF")
		end
	else
		shape(0, 0, 7.8, 7.2, 0.5, "703939", true)
		for i = 1, 5 do
			shape(2.5 * math.cos(i * 1.3), 2.5 * math.sin(i * 1.3), 2.8, 3.4, i, "AB583A", true)
		end
	end
end

local function spawnObject(folder, o, plan)
	local k = o.kind
	local color = Color3.fromHex(colors[k])
	local ring = Course.names[k]
	local hazard = k == "hazard"
	local body = part(folder, k, Vector3.new(0.7, 3.8, 3.8), color)
	body.Shape = Enum.PartType.Cylinder
	if ring or hazard then
		body.Transparency = 1
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(144, 28)
		tag.StudsOffsetWorldSpace = Vector3.yAxis * 12
		tag.AlwaysOnTop = true
		tag.Parent = body
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = color
		label.TextStrokeTransparency = 0.1
		label.Font = Enum.Font.FredokaOne
		label.TextSize = 16
		local layer = Course.layer(Flight.altitudeAt(plan, o.t))
		local index = math.min(4, layer)
		label.Text = ring or ("⚠ " .. Course.hazards[index])
		label.Parent = tag
		if hazard then
			obstacle(body, index)
		end
		local count = ring and 20 or 12
		local radius = ring and 9 or 5
		for i = 1, count do
			local piece = part(body, "Arc", Vector3.new(0.85, 3, 0.8), color)
			piece:SetAttribute(
				"Relative",
				CFrame.Angles(i * 2 * math.pi / count, 0, 0) * CFrame.new(0, 0, radius)
			)
		end
	elseif k == "capsule" then
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.new(4, 4, 6)
	elseif k == "clover" then
		-- Gros trèfle lisible de loin : boule verte lumineuse + icône 🍀 toujours visible.
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.one * 5
		body.Transparency = 0.3
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(90, 90)
		tag.AlwaysOnTop = true
		tag.Parent = body
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.Text = "🍀"
		label.Parent = tag
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = 18
		light.Brightness = 3
		light.Parent = body
	end
	if k == "coin" or k == "capsule" or k == "clover" then
		-- Objets à ramasser : quelques étincelles autour (très peu par seconde, mobile).
		body:SetAttribute("Base", body.Size)
		local glint = Instance.new("ParticleEmitter")
		glint.Texture = Vfx.sparkle
		glint.Color = ColorSequence.new(Color3.new(1, 1, 1), color)
		glint.LightEmission = 1
		glint.Rate = k == "coin" and 2 or 6
		glint.Speed = NumberRange.new(1, 3)
		glint.SpreadAngle = Vector2.one * 180
		glint.Lifetime = NumberRange.new(0.4, 0.7)
		glint.Size = NumberSequence.new(1, 0)
		glint.Parent = body
	end
	return body
end

-- Les objets sont fixes dans le monde : x = vitesse × temps, y = hauteur dans le couloir.
return function(folder, plan, start)
	local live, lines = {}, {}
	for i = 1, 14 do
		local line = part(folder, "Vitesse", Vector3.new(10, 0.12, 0.12), Color3.new(1, 1, 1))
		line.Transparency = 0.6
		lines[i] = line
	end
	local first = 1
	return function(t, pos, height, state, side)
		for i, line in lines do
			line.Position = pos
				+ Vector3.new((i * 37 - t * 320) % 150 - 60, (i * 23) % 64 - 32, (i * 11) % 30 - 15)
		end
		while plan.pickups[first] and plan.pickups[first].t < t do
			local old = live[first]
			if old then
				old:Destroy()
				live[first] = nil
			end
			first += 1
		end
		for i = first, #plan.pickups do
			local o = plan.pickups[i]
			local left = o.t - t
			if left > 2.5 then
				break
			end
			if o.conditional and not state.rain then
				continue
			end
			local body = live[i] or spawnObject(folder, o, plan)
			live[i] = body
			local attract = (o.kind == "coin" or o.kind == "capsule" or o.kind == "clover")
				and Course.near(o.pos - height, o.side - side, Course.radius(plan, state, o.kind, t))
			local center = start
				+ Vector3.new(Flight.speed * (o.t - Flight.takeoff), Flight.height + o.pos, o.side)
			if attract and left < 0.28 then
				center = pos:Lerp(center, left / 0.28)
			end
			body.CFrame = CFrame.new(center)
			local base = body:GetAttribute("Base")
			if base then
				body.Size = base * (1 + 0.14 * math.sin(9 * t + i))
			end
			if o.kind == "coin" then
				body.CFrame *= CFrame.Angles(0, math.pi / 2 + 0.65 * math.sin(5 * t + i), 0)
			elseif o.kind == "clover" then
				body.CFrame *= CFrame.Angles(0, 3 * t, 0)
			elseif o.kind ~= "capsule" then
				if o.kind == "hazard" then
					body.CFrame *= CFrame.Angles(math.pi / 2, 0, 0)
				end
				for _, piece in body:GetChildren() do
					if piece:IsA("BasePart") then
						piece.CFrame = body.CFrame * piece:GetAttribute("Relative")
					end
				end
			end
		end
	end
end
