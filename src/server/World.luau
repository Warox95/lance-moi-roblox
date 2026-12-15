local Layers = require(game:GetService("ReplicatedStorage").Shared.Config.Layers)

local World = {}
local vec = Vector3.new
local rgb = Color3.fromRGB
local slate = rgb(64, 77, 102)
local silver = rgb(182, 198, 215)
local gold = rgb(255, 195, 53)

local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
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
	label.TextSize = 16
	label.TextWrapped = true
	label.Font = Enum.Font.GothamBold
	label.Parent = gui
	return label
end

local function base(root, index)
	local model = Instance.new("Model")
	model.Name = "Base" .. index
	model.Parent = root
	local axis = CFrame.Angles(0, math.pi * index / 4, 0)
	local cf = axis * CFrame.new(0, 0, 110)
	part(model, "Bridge", vec(14, 2, 52), axis * CFrame.new(0, -1, 54), slate)
	part(model, "Platform", vec(60, 3, 60), cf * CFrame.new(0, -1.5, 0), silver)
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

local function scenery(root)
	local folder = Instance.new("Folder")
	folder.Name = "Sky"
	folder.Parent = root
	local function decor(layer, offset, size, color, ball, neon)
		local p = part(
			folder,
			Layers[layer].name,
			size,
			CFrame.new(0, Layers[layer].startY, 0) * offset,
			color,
			neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
		)
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		if ball then
			p.Shape = Enum.PartType.Ball
		end
	end
	for i = 1, 12 do
		local axis = CFrame.Angles(0, i * math.pi / 6, 0)
		for j = -1, 1 do
			local size = vec(1, 1, 1) * (42 - 12 * math.abs(j))
			decor(2, axis * CFrame.new(18 * j, 0, 190), size, Color3.new(1, 1, 1), true)
			decor(
				8,
				axis * CFrame.new(30 * j, 12 * j, 200),
				size * 2,
				Color3.fromHSV(0.87 + j * 0.05, 0.6, 1),
				true,
				true
			)
		end
		decor(
			3,
			axis * CFrame.new(0, 0, 180) * CFrame.Angles(0, 0, 0.3),
			vec(68, 95, 2),
			i % 2 == 0 and rgb(113, 255, 190) or rgb(161, 106, 255),
			false,
			true
		)
		if i % 3 == 0 then
			local cf = axis * CFrame.new(0, 0, 175) * CFrame.Angles(0, 0, 0.4)
			decor(4, cf, vec(11, 14, 12), silver)
			for _, side in { -1, 1 } do
				decor(4, cf * CFrame.new(18 * side, 0, 0), vec(23, 9, 2), rgb(61, 94, 188))
			end
		end
	end
	decor(5, CFrame.new(0, 0, 205), vec(132, 132, 132), silver, true)
	for j = -1, 1 do
		decor(5, CFrame.new(j * 32, j * 15, 143 + 10 * math.abs(j)), vec(18, 18, 18), slate, true)
	end
	decor(6, CFrame.new(-210, 0, 0), vec(148, 148, 148), rgb(213, 73, 46), true)
	decor(7, CFrame.new(205, 0, 0), vec(108, 108, 108), rgb(111, 157, 243), true)
	for i = 1, 40 do
		local ring = CFrame.new(205, 0, 0) * CFrame.Angles(0, 0, 0.35) * CFrame.Angles(0, i * math.pi / 20, 0)
		decor(7, ring * CFrame.new(0, 0, 84), vec(14, 3, 21), rgb(183, 244, 255), false, true)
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
		scenery(root)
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
