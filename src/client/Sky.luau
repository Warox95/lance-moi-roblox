local Lighting = game:GetService("Lighting")
local shared = game.ReplicatedStorage.Shared
local Layers = require(shared.Config.Layers)
local Course = require(shared.Course)
local fx = require(script.Parent.Effects)
local vec = Vector3.new
local white = Color3.new(1, 1, 1)
local violet = Color3.fromHex("B276FF")
local smoke = "rbxasset://textures/particles/smoke_main.dds"
local spark = "rbxasset://textures/particles/sparkles_main.dds"
-- Heure, densité, brume, teinte des particules, taille, texture.
local weather = {
	{ 14, 0.29, 1, "FFDF62", 0.6, spark },
	{ 11, 0.16, 0.6, "F8FFFF", 3, smoke },
	{ 20, 0.22, 1, "53FFB7", 1, spark },
	{ 0, 0.04, 0.1, "DBEFFF", 0.75, spark },
	{ 4, 0.18, 0.8, "C4BED1", 2, smoke },
	{ 17.6, 0.39, 3, "FF6333", 5, smoke },
	{ 6.4, 0.25, 1.4, "90FFFF", 1.5, spark },
	{ 21, 0.29, 2, "FF77DF", 1.4, spark },
}
assert(#weather == #Layers, "Ambiance manquante")

local function part(parent, name, size)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = size
	p.Material = Enum.Material.Neon
	p.Parent = parent
	return p
end

local function crossing(gui, i, color)
	fx.sound("whoosh")
	fx.sound("layer")
	local flash = Instance.new("Frame")
	flash.Name = "Passage"
	flash.BorderSizePixel = 0
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = color:Lerp(white, 0.65)
	flash.BackgroundTransparency = 0.24
	flash.Parent = gui
	fx.tween(flash, 0.53, { BackgroundTransparency = 1 })
	game:GetService("Debris"):AddItem(flash, 0.85)
	for n = 1, 32 do
		local a = n * math.pi / 16
		local ray = Instance.new("Frame")
		ray.BorderSizePixel = 0
		ray.AnchorPoint = Vector2.one * 0.5
		ray.BackgroundColor3 = n % 2 == 0 and white or color
		ray.BackgroundTransparency = 0.18
		local x, z = math.cos(a), math.sin(a)
		local target = UDim2.fromScale(0.5 + x * 0.86, 0.5 + z * 0.86)
		ray.Position = UDim2.fromScale(0.5 + x * 0.09, 0.5 + z * 0.09)
		ray.Rotation = math.deg(a)
		ray.Size = UDim2.fromOffset(15, 4)
		local size = UDim2.fromOffset(64, 5)
		local rotation = ray.Rotation
		if i == 2 or i == 5 then
			local cloud = Instance.new("ImageLabel")
			cloud.BackgroundTransparency = 1
			cloud.Size = UDim2.fromScale(1, 1)
			cloud.Image = smoke
			cloud.ImageColor3 = ray.BackgroundColor3
			cloud.Parent = ray
			ray.BackgroundTransparency = 1
			ray.Size = UDim2.fromScale(0.55, 0.65)
			size = UDim2.fromScale(0.9, 0.95)
			fx.tween(cloud, 0.65, { ImageTransparency = 1 })
		elseif i == 3 then
			ray.BackgroundColor3 = n % 2 == 0 and violet or color
			ray.Position = UDim2.fromScale(n / 32, 0.5)
			ray.Size = UDim2.fromScale(0.04, 1.8)
			ray.BackgroundTransparency = 0.48
			rotation = 0
			ray.Rotation = 12
			target = UDim2.fromScale(n / 32, n % 2 == 0 and -1 or 2)
			size = ray.Size
		elseif i == 4 then
			size = UDim2.fromOffset(580, 3)
		elseif i == 6 then
			ray.Position = UDim2.fromScale(0, n / 32)
			target = UDim2.fromScale(1.3, n / 32 - 0.35)
			ray.Rotation = -12
			rotation = -12
			size = UDim2.fromOffset(300, 8)
		elseif i == 7 then
			ray.Rotation = 45
			size = UDim2.fromOffset(22, 56)
		elseif i == 8 then
			local swirl = Instance.new("Frame")
			swirl.Size = UDim2.fromScale(1, 1)
			swirl.BackgroundTransparency = 1
			swirl.Parent = flash
			fx.tween(swirl, 0.8, { Rotation = 165 })
			ray.Parent = swirl
			rotation += 100
			size = UDim2.fromOffset(220, 16)
		end
		ray.Parent = ray.Parent or flash
		fx.tween(
			ray,
			0.54 + n % 4 * 0.07,
			{ Position = target, Size = size, Rotation = rotation, BackgroundTransparency = 1 }
		)
	end
end

return function()
	local gui = Instance.new("ScreenGui")
	gui.Name = "Traversée"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -1
	gui.Parent = game.Players.LocalPlayer.PlayerGui
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.Parent = Lighting
	local tint = Instance.new("ColorCorrectionEffect")
	tint.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Parent = Lighting
	bloom.Size = 32
	bloom.Threshold = 1.15
	local folder = Instance.new("Folder")
	folder.Parent = workspace
	folder.Name = "Atmosphères"
	local ceiling = part(folder, "Frontière", vec(1024, 0.25, 1024))
	ceiling.Transparency = 0.81
	local sign = Instance.new("BillboardGui")
	sign.Parent = ceiling
	sign.Size = UDim2.fromOffset(250, 35)
	sign.StudsOffsetWorldSpace = vec(0, -2, -48)
	local label = Instance.new("TextLabel")
	label.Parent = sign
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextSize = 21
	label.Font = Enum.Font.GothamBold
	label.TextStrokeTransparency = 0.22
	local rim = {}
	for k = 1, 36 do
		rim[k] = part(folder, "Halo", vec(20, 0.6, k % 3 == 0 and 5 or 1.8))
	end
	local source = part(folder, "Météo", vec(62, 55, 62))
	source.Transparency = 1
	local mist = Instance.new("ParticleEmitter")
	mist.Parent = source
	mist.LockedToPart = true
	mist.SpreadAngle = Vector2.one * 180
	mist.Lifetime = NumberRange.new(1.4, 2.4)
	mist.RotSpeed = NumberRange.new(-45, 45)
	mist.Rate = 52
	local burst = mist:Clone()
	burst.Rate = 0
	burst.Texture = spark
	burst.Size = NumberSequence.new(3, 0)
	burst.Speed = NumberRange.new(30, 65)
	burst.LightEmission = 1
	burst.Lifetime = NumberRange.new(0.35, 0.8)
	burst.Parent = source
	local scenery = Instance.new("Folder")
	scenery.Parent = folder
	local last, ambient
	local age = 1
	return function(y, pos, origin, dt)
		local i = Course.layer(y)
		local layer, nextLayer = Layers[i], Layers[i + 1]
		local w = weather[i]
		source.Position = pos
		if last ~= i then
			if last and i > last and origin then
				age = 0
				crossing(gui, i, layer.accent)
				burst.Color = ColorSequence.new(layer.accent, white)
				burst:Emit(145)
			end
			last = i
			if ambient then
				ambient:Destroy()
			end
			ambient = fx.sound("ambient", i)
			if ambient then
				ambient.Looped = true
			end
			sky.StarCount = i >= 3 and 5000 or 0
			Lighting.ClockTime = w[1]
			atmosphere.Density = w[2]
			atmosphere.Haze = w[3]
			atmosphere.Glare = i == 2 and 1.2 or 0.25
			bloom.Intensity = (i == 3 or i == 8) and 0.65 or 0.32
			mist:Clear()
			mist.Texture = w[6]
			mist.Color = ColorSequence.new(Color3.fromHex(w[4]), white)
			mist.Size = NumberSequence.new(w[5], 0)
			mist.LightEmission = w[6] == spark and 0.9 or 0.2
			mist.Transparency = NumberSequence.new(w[6] == smoke and 0.65 or 0.12, 1)
			mist.Speed = NumberRange.new(2, 7)
			mist.Acceleration = i == 6 and vec(48, -6, 0) or vec(0, i == 7 and -12 or 1, 0)
			mist:Emit(55)
			ceiling.Transparency = nextLayer and 0.81 or 1
			sign.Enabled = nextLayer ~= nil
			for _, p in rim do
				p.Transparency = nextLayer and 0.25 or 1
			end
			if nextLayer then
				label.Text = nextLayer.name
				label.TextColor3 = nextLayer.accent
				ceiling.Color = nextLayer.accent
				for _, p in rim do
					p.Color = nextLayer.accent
				end
			end
			scenery:ClearAllChildren()
			if i == 2 or i == 3 or i == 4 or i == 8 then
				for k = 1, 24 do
					local cloud = i == 2 or i == 8
					local p = part(
						scenery,
						layer.name,
						cloud and vec(65, 23, 42) or i == 3 and vec(40, 84, 1) or vec(4, 6, 5)
					)
					if cloud then
						p.Shape = Enum.PartType.Ball
					end
					p.Color = layer.accent:Lerp(i == 3 and violet or white, k % 6 / 6)
					p.Transparency = cloud and 0.45 or i == 3 and 0.48 or 0.1
					if i == 4 then
						p.Material = Enum.Material.Slate
					end
				end
			end
		end
		local progress =
			math.clamp((y - layer.startY) / (nextLayer and nextLayer.startY - layer.startY or 7000), 0, 1)
		local color = layer.skyColor:Lerp(layer.accent, 0.1 + 0.26 * progress)
		atmosphere.Color = color
		atmosphere.Decay = layer.skyColor
		Lighting.Ambient = color:Lerp(white, 0.47)
		Lighting.OutdoorAmbient = color:Lerp(white, 0.58)
		tint.TintColor = white:Lerp(color, 0.17)
		if nextLayer then
			local center = origin or vec(0, 4, 0)
			local target = center + Vector3.yAxis * nextLayer.startY
			if ceiling.Position ~= target then
				ceiling.Position = target
				for k, p in rim do
					p.CFrame = CFrame.new(target)
						* CFrame.Angles(0, k * math.pi / 18, 0)
						* CFrame.new(0, -0.5, 132)
				end
			end
		end
		local now = os.clock()
		for k, p in scenery:GetChildren() do
			local a = k * math.pi / 12 + now * 0.04
			local h = i == 3 and math.sin(a * 3 + now) * 18 or (k * 73 - y - now * 9) % 240 - 120
			p.CFrame = CFrame.new(pos)
				* CFrame.Angles(0, a, 0)
				* CFrame.new(0, h, 140)
				* CFrame.Angles(0, 0, i == 3 and 0.32 or i == 4 and a or 0)
		end
		age += dt
		return origin and 0.105 * math.sin(math.pi * math.min(age / 0.8, 1)) or 0
	end
end
