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
-- Astre de fond par couche : corps, halo, anneau, lune (false = aucun, ciel de jour).
local astres = {
	false,
	false,
	{ "2B3F8C", "49FFBE", nil, "E8F4FF" },
	{ "3A7BFF", "9BE9FF", nil, "C8CCD8" },
	{ "FFC4E8", "FFFFFF", nil, "C9F4FF" },
	{ "FF5A1F", "FFB347", nil, nil },
	{ "7FE8FF", "DFFFFF", "FFFFFF", "B5C7FF" },
	{ "FF7FD0", "FFD1F0", "FFE36B", "7FFFD8" },
}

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
	-- Palier franchi : arpège qui monte d'un cran à chaque couche.
	fx.chime("palier", 0.8 + 0.1 * i)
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
	-- Rendu saturé et lumineux façon simulateurs du top.
	local tint = Instance.new("ColorCorrectionEffect")
	tint.Saturation = 0.28
	tint.Contrast = 0.1
	tint.Brightness = 0.03
	tint.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Parent = Lighting
	bloom.Size = 28
	bloom.Threshold = 1.05
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.08
	rays.Spread = 0.7
	rays.Parent = Lighting
	Lighting.Brightness = 3
	Lighting.ColorShift_Top = Color3.fromRGB(255, 236, 200)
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
	label.Font = Enum.Font.FredokaOne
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
	-- Astre lointain propre à chaque couche (suit le joueur : paraît à l'infini).
	local astre = part(folder, "Astre", Vector3.one * 150)
	astre.Shape = Enum.PartType.Ball
	astre.Material = Enum.Material.SmoothPlastic
	local halo = part(folder, "Halo", Vector3.one * 168)
	halo.Shape = Enum.PartType.Ball
	local band = part(folder, "Anneau", vec(1.5, 330, 330))
	band.Shape = Enum.PartType.Cylinder
	local moon = part(folder, "Lune", Vector3.one * 34)
	moon.Shape = Enum.PartType.Ball
	moon.Material = Enum.Material.SmoothPlastic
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
			-- Ambiance de la couche : fondu enchaîné avec la précédente.
			fx.fade(ambient, 0.8)
			ambient = fx.sound("ambient", i)
			if ambient then
				local volume = ambient.Volume
				ambient.Volume = 0
				fx.tween(ambient, 0.8, { Volume = volume })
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
			-- Objets reconnaissables de la couche : ballons, nuages, voiles d'aurore, débris,
			-- guimauves, météores, éclats de glace, nuages bonbon.
			for k = 1, 24 do
				local cloud = i == 2 or i == 8
				local p = part(
					scenery,
					layer.name,
					cloud and vec(65, 23, 42)
						or i == 3 and vec(40, 84, 1)
						or i == 1 and Vector3.one * 7
						or i == 5 and vec(6, 7, 7)
						or i == 6 and Vector3.one * (4 + k % 4)
						or i == 7 and vec(3, 11, 3)
						or vec(4, 6, 5)
				)
				if cloud or i == 1 or i == 6 then
					p.Shape = Enum.PartType.Ball
				elseif i == 5 then
					p.Shape = Enum.PartType.Cylinder
				end
				p.Color = layer.accent:Lerp(i == 3 and violet or white, k % 6 / 6)
				p.Transparency = cloud and 0.45 or i == 3 and 0.48 or i == 7 and 0.25 or i == 4 and 0.1 or 0
				if i == 1 then
					p.Color = Color3.fromHSV(k % 8 / 8, 0.62, 1)
					p.Material = Enum.Material.SmoothPlastic
				elseif i == 4 then
					p.Material = Enum.Material.Slate
				elseif i == 5 then
					p.Color = k % 2 == 0 and white or Color3.fromHex("FFC2E2")
					p.Material = Enum.Material.SmoothPlastic
				elseif i == 6 then
					p.Color = k % 3 == 0 and Color3.fromHex("FFD34A") or layer.accent
				elseif i == 7 then
					p.Material = Enum.Material.Ice
				end
			end
			local look = astres[i]
			for _, p in { astre, halo, band, moon } do
				p.Transparency = 1
			end
			if look then
				astre.Color = Color3.fromHex(look[1])
				astre.Material = i == 6 and Enum.Material.Neon or Enum.Material.SmoothPlastic
				astre.Transparency = 0
				halo.Color = Color3.fromHex(look[2])
				halo.Transparency = 0.78
				if look[3] then
					band.Color = Color3.fromHex(look[3])
					band.Transparency = 0.45
				end
				if look[4] then
					moon.Color = Color3.fromHex(look[4])
					moon.Transparency = 0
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
			local h = i == 3 and math.sin(a * 3 + now) * 18
				or i == 1 and 25 + (k * 73 - y + now * 6) % 200 -- les ballons montent
				or i == 6 and (k * 73 - y - now * 45) % 240 - 120 -- les météores tombent vite
				or (k * 73 - y - now * 9) % 240 - 120
			local spin = (i == 4 or i == 5 or i == 7) and a * (1 + k % 3) or 0
			p.CFrame = CFrame.new(pos)
				* CFrame.Angles(0, a, 0)
				* CFrame.new(0, h, i == 1 and 170 or 140)
				* CFrame.Angles(spin * 0.7, 0, i == 3 and 0.32 or spin)
		end
		if astres[i] then
			local far = CFrame.new(pos + vec(330, 120, -220))
			astre.CFrame = far
			halo.CFrame = far
			band.CFrame = far * CFrame.Angles(0.35, 0, math.pi / 2 - 0.3)
			moon.CFrame = far * CFrame.new(-170, 85, 60)
		end
		age += dt
		return origin and 0.105 * math.sin(math.pi * math.min(age / 0.8, 1)) or 0
	end
end
