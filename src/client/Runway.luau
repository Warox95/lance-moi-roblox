local shared = game.ReplicatedStorage.Shared
local Course = require(shared.Course)
local Flight = require(shared.Flight)
local colors = {
	magnet = "36F9EE",
	double = "FFAC29",
	rain = "B77AFF",
	jump = "88FF42",
	shield = "579DFF",
	hazard = "FF485C",
	coin = "FFD539",
	capsule = "FF68D5",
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
		tag.StudsOffsetWorldSpace = Vector3.zAxis * (o.t < plan.tUp and 12 or -12)
		tag.AlwaysOnTop = true
		tag.Parent = body
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = color
		label.TextStrokeTransparency = 0.1
		label.Font = Enum.Font.GothamBlack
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
			local piece = part(body, "Arc", Vector3.new(3, 0.8, 0.85), color)
			piece:SetAttribute(
				"Relative",
				CFrame.Angles(0, i * 2 * math.pi / count, 0) * CFrame.new(0, 0, radius)
			)
		end
	elseif k == "capsule" then
		body.Shape = Enum.PartType.Ball
		body.Size = Vector3.new(4, 4, 6)
	end
	return body
end

return function(folder, plan)
	local live, lines = {}, {}
	for i = 1, 18 do
		local line = part(folder, "Vitesse", Vector3.new(0.12, 8, 0.12), Color3.new(1, 1, 1))
		line.Transparency = 0.6
		lines[i] = line
	end
	local wing
	local first = 1
	return function(t, pos, offset, state, bank)
		local down = t >= plan.tUp
		local sign = down and -1 or 1
		for i, line in lines do
			local a = i * 2.4
			line.Size = Vector3.new(0.12, t < state.turbo and 22 or 7, 0.12)
			line.Position = pos
				+ Vector3.new(math.cos(a) * 39, sign * ((i * 17 - t * 95) % 95 - 18), math.sin(a) * 39)
		end
		if down then
			if not wing then
				wing = part(folder, "Planeur", Vector3.new(15, 1, 4), Color3.fromHex("37DFEA"))
				wing.Shape = Enum.PartType.Ball
				wing.Transparency = 0.32
			end
			wing.CFrame = CFrame.new(pos + Vector3.new(0, 3, 2)) * CFrame.Angles(0, 0, bank)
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
			if left > 2.25 then
				break
			end
			if o.conditional and not state.rain then
				continue
			end
			local body = live[i] or spawnObject(folder, o, plan)
			live[i] = body
			local delta = o.pos - offset
			local attract = (o.kind == "coin" or o.kind == "capsule")
				and delta.Magnitude <= Course.radius(plan, state, o.kind, t)
			local depth = left * 52
			if down then
				depth = math.min(depth, math.max(0, pos.Y - 3))
			end
			local center = pos
				+ delta * (attract and math.min(1, left / 0.28) or 1)
				+ Vector3.yAxis * depth * sign
			body.CFrame = CFrame.new(center)
			if o.kind == "coin" then
				body.CFrame *= CFrame.Angles(0, 0, math.pi / 2 + 0.65 * math.sin(5 * t + i))
			elseif o.kind ~= "capsule" then
				for _, piece in body:GetChildren() do
					if piece:IsA("BasePart") then
						piece.CFrame = body.CFrame * piece:GetAttribute("Relative")
					end
				end
			end
		end
	end
end
