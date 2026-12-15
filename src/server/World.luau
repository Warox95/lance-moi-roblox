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
