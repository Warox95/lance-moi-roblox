local TS = game:GetService("TweenService")
local debris = game:GetService("Debris")
local run = game:GetService("RunService")
local config = game.ReplicatedStorage.Shared.Config
local sounds = require(config.Sounds)
local layers = require(config.Layers)
local rarities = require(config.Rarities)
local vfx = require(config.Vfx)
local me = game.Players.LocalPlayer
local white = Color3.new(1, 1, 1)
local fx = {}
local random = Random.new()
-- Garde-fous de Config/Sounds : une ambiance par couche, une variante par rareté.
local rarityCount = 0
for _ in rarities do
	rarityCount += 1
end
assert(#sounds.ambient == #layers, "Sounds : une ambiance par couche")
assert(#sounds.capsule == rarityCount and #sounds.reveal == rarityCount, "Sounds : un son par rareté")
-- Son à plat (dans SoundService : ne tourne pas avec la caméra). index = variante (rareté, couche) ;
-- pitch impose la hauteur (combo, notes), sinon ±5 % au hasard pour ne jamais répéter le même son.
function fx.sound(key, index, pitch)
	local entry = if index then sounds[key][index] else sounds[key]
	if not entry or entry[1] == "" then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = entry[1]
	sound.Volume = entry[2] or 0.5
	sound.Looped = sounds.loops[key] == true
	local jitter = if sound.Looped then 1 else random:NextNumber(0.95, 1.05)
	sound.PlaybackSpeed = (entry[3] or 1) * (pitch or jitter)
	sound.Parent = game:GetService("SoundService")
	sound:Play()
	if not sound.Looped then
		-- Pistes de la bibliothèque parfois longues : fondu à 4 s, puis suppression.
		task.delay(4, fx.tween, sound, 0.5, { Volume = 0 })
		debris:AddItem(sound, 4.6)
	end
	return sound
end
-- Petite mélodie avec un seul son rejoué plus haut à chaque note (arpège majeur par défaut).
function fx.chime(key, pitch, notes)
	for i, step in notes or { 1, 1.26, 1.5, 2 } do
		task.delay((i - 1) * 0.07, fx.sound, key, nil, pitch * step)
	end
end
-- Coupe une boucle en douceur (une coupure nette fait « clic »).
function fx.fade(sound, time)
	if sound then
		fx.tween(sound, time, { Volume = 0 })
		debris:AddItem(sound, time + 0.1)
	end
end
function fx.tween(obj, time, goal, style)
	TS:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
end
-- Caméra « juice » : secousse et zoom ajoutés après toutes les caméras, retirés en début d'image
-- (seulement si personne n'a touché la caméra entre-temps) : rien ne dérive, aucun conflit avec le vol.
local shake, shakeEnd, shakeTime = 0, 0, 1
local zoom, zoomStart, zoomEnd = 0, 0, 0
local appliedFrame, appliedFov, lastFrame, lastFov = CFrame.identity, 0, nil, nil
function fx.shake(power, time)
	local now = os.clock()
	-- Garde la plus forte des deux secousses (pas de cumul qui ferait vomir).
	if power >= shake * math.max(0, (shakeEnd - now) / shakeTime) ^ 2 then
		shake, shakeEnd, shakeTime = power, now + time, time
	end
end
function fx.zoom(amount, time)
	zoom, zoomStart, zoomEnd = amount, os.clock(), os.clock() + time
end
run:BindToRenderStep("JuiceUndo", Enum.RenderPriority.First.Value, function()
	local camera = workspace.CurrentCamera
	if lastFrame and camera.CFrame == lastFrame then
		camera.CFrame *= appliedFrame:Inverse()
	end
	if lastFov and camera.FieldOfView == lastFov then
		camera.FieldOfView += appliedFov
	end
	lastFrame, lastFov = nil, nil
end)
run:BindToRenderStep("Juice", Enum.RenderPriority.Camera.Value + 3, function()
	local camera, now = workspace.CurrentCamera, os.clock()
	local left = (shakeEnd - now) / shakeTime
	if left > 0 then
		local p, t = shake * left * left, now * 30
		appliedFrame = CFrame.new(math.noise(t, 1.3) * p, math.noise(t, 7.1) * p, 0)
			* CFrame.Angles(0, 0, math.noise(t, 4.7) * p * 0.04)
		camera.CFrame *= appliedFrame
		lastFrame = camera.CFrame
	end
	if now < zoomEnd then
		-- Monte vite (0,08 s), tient, puis relâche sur le dernier tiers.
		local k = math.min(1, (now - zoomStart) / 0.08, (zoomEnd - now) / ((zoomEnd - zoomStart) / 3))
		appliedFov = zoom * k * k * (3 - 2 * k)
		camera.FieldOfView -= appliedFov
		lastFov = camera.FieldOfView
	end
end)
-- « Ralenti » des raretés Légendaire et plus : zoom serré de 0,3 s, couleurs saturées teintées, son grave.
local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "Juice"
grade.Parent = game:GetService("Lighting")
function fx.slowmo(color)
	fx.zoom(18, 0.45)
	fx.shake(0.5, 0.3)
	grade.TintColor = white:Lerp(color, 0.35)
	grade.Saturation, grade.Contrast, grade.Brightness = 0.6, 0.25, 0.08
	fx.tween(grade, 0.6, { TintColor = white, Saturation = 0, Contrast = 0, Brightness = 0 })
	fx.sound("whoosh", nil, 0.6)
end
local function anchor(pos)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Transparency = 1
	p.Position = pos
	p.Parent = workspace
	debris:AddItem(p, 2)
	return p
end
-- Point d'attache d'une rafale dans le Terrain (rien à streamer, détruit après la plus longue vie).
local function spot(pos, life)
	local a = Instance.new("Attachment")
	a.Position = pos
	a.Parent = workspace.Terrain
	debris:AddItem(a, life or 2)
	return a
end
-- Rafale ponctuelle (Rate = 0). « kenney » : flipbook uploadé s'il existe, sinon texture intégrée.
local function emit(parent, count, props, kenney)
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0
	e.LightEmission = 1
	e.LightInfluence = 0
	for key, value in props do
		e[key] = value
	end
	local slot = kenney and vfx.kenney[kenney]
	if slot and slot.id ~= "" then
		e.Texture = slot.id
		e.FlipbookLayout = slot.grid
		e.FlipbookMode = Enum.ParticleFlipbookMode.OneShot
	end
	e.Parent = parent
	e:Emit(count)
	return e
end
local function colors(a, b)
	return ColorSequence.new(a, b or a)
end
local fade = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
-- Onde de choc à plat sur le sol + disque néon qui s'élargit.
function fx.shock(pos, color, size)
	emit(spot(pos), 1, {
		Texture = vfx.shockwave,
		Color = colors(color),
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular,
		EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01),
		Lifetime = NumberRange.new(0.5),
		Size = NumberSequence.new(2, size),
		Transparency = fade,
	})
	local wave = anchor(pos + Vector3.yAxis * 0.1)
	wave.Shape = Enum.PartType.Cylinder
	wave.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	wave.Material = Enum.Material.Neon
	wave.Color = color
	wave.Size = Vector3.new(0.15, 3, 3)
	wave.Transparency = 0.2
	fx.tween(wave, 0.5, { Size = Vector3.new(0.15, size, size), Transparency = 1 })
end
-- Poussière qui roule en anneau au ras du sol.
function fx.dust(pos, color, count)
	emit(spot(pos), count, {
		Texture = vfx.smoke,
		LightEmission = 0,
		Color = colors(white, color),
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.new(88, 88),
		Speed = NumberRange.new(12, 22),
		Drag = 4,
		Lifetime = NumberRange.new(0.5, 0.9),
		Size = NumberSequence.new(2.6, 4.5),
		Transparency = NumberSequence.new(0.2, 1),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-90, 90),
	}, "puff")
end
-- Étincelles lumineuses (gerbe vers le haut si « up »).
function fx.sparks(pos, color, count, up)
	emit(spot(pos), count, {
		Texture = vfx.sparkle,
		Color = colors(white, color),
		Brightness = 4,
		EmissionDirection = Enum.NormalId.Top,
		SpreadAngle = Vector2.one * (up and 35 or 180),
		Speed = NumberRange.new(14, 34),
		Drag = 2,
		Acceleration = -Vector3.yAxis * 25,
		Lifetime = NumberRange.new(0.4, 0.9),
		Size = NumberSequence.new(1.2, 0),
	}, "star")
end
-- Flash blanc bref au centre d'un impact.
function fx.flash(pos, color, size)
	emit(spot(pos), 2, {
		Texture = vfx.core,
		Color = colors(white, color),
		Brightness = 3,
		Speed = NumberRange.new(0),
		Lifetime = NumberRange.new(0.25),
		Size = NumberSequence.new(size, size * 1.6),
		Transparency = NumberSequence.new(0, 1),
	}, "explosion")
end
-- Colonne de lumière (Beam) qui monte puis s'amincit : rareté haute.
function fx.pillar(pos, color, height, time)
	local a, b = spot(pos, time + 0.2), spot(pos + Vector3.yAxis * height, time + 0.2)
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Color = colors(color)
	beam.LightEmission = 1
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Width0, beam.Width1 = 5, 1
	beam.Transparency = NumberSequence.new(0.1, 1)
	beam.Parent = a
	fx.tween(beam, time, { Width0 = 0, Width1 = 0 }, Enum.EasingStyle.Quad)
end
-- Atterrissage : impact, poussière, anneau.
function fx.impact(pos, color)
	local n = vfx.budget.landing
	fx.flash(pos + Vector3.yAxis, color, 6)
	fx.shock(pos, color, 26)
	fx.dust(pos, color, math.floor(n * 0.5))
	fx.sparks(pos + Vector3.yAxis, color, math.floor(n * 0.5), false)
end
-- Éclat de capsule : plus la rareté est haute, plus c'est gros (faisceau dès Rare, onde dès Légendaire).
function fx.capsule(pos, rarityName)
	local r = rarities[rarityName] or rarities["Commun"]
	fx.sound("capsule", r.index)
	fx.flash(pos, r.color, 4 + r.index)
	fx.sparks(pos, r.color, math.min(vfx.budget.capsule, 12 + 7 * r.index), r.index < 3)
	if r.index >= 3 then
		fx.pillar(pos - Vector3.yAxis * 2, r.color, 20 + 8 * r.index, 0.6 + 0.2 * r.index)
	end
	if r.index >= 5 then
		fx.shock(pos - Vector3.yAxis * 2, r.color, 20 + 4 * r.index)
		fx.slowmo(r.color)
	end
end
local function money(amount, pos)
	local bubble = Instance.new("BillboardGui")
	bubble.AlwaysOnTop = true
	bubble.Size = UDim2.fromOffset(48, 18)
	bubble.MaxDistance = 85
	bubble.Parent = anchor(pos)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.FredokaOne
	label.TextStrokeTransparency = 0.2
	label.TextColor3 = Color3.fromRGB(255, 225, 83)
	label.Text = "+" .. string.format("%.2f", amount):gsub("0+$", ""):gsub("%.$", "") .. " $"
	label.Size = UDim2.fromScale(1, 1)
	label.Parent = bubble
	fx.tween(bubble, 0.7, { Size = UDim2.fromOffset(108, 34), StudsOffset = Vector3.yAxis * 3 })
	task.delay(0.42, fx.tween, label, 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 })
end
local gold, pink, mint =
	Color3.fromRGB(255, 210, 65), Color3.fromRGB(255, 70, 178), Color3.fromRGB(97, 255, 221)
-- Ancien point d'entrée : « fire » = gerbe de fête, sinon impact au sol.
function fx.burst(pos, fire)
	if fire then
		fx.sparks(pos, gold, 36, true)
		fx.sparks(pos, pink, 20, false)
	else
		fx.impact(pos, Color3.fromRGB(207, 187, 154))
	end
end
local function launch(player, pos, duration)
	local ground = pos - Vector3.yAxis * 2.85
	local n = vfx.budget.launch
	fx.flash(pos, mint, 7)
	fx.shock(ground, mint, 36)
	fx.dust(ground, Color3.fromRGB(207, 187, 154), math.floor(n * 0.4))
	fx.sparks(pos, gold, math.floor(n * 0.6), true)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.xAxis * 1.4
	b.Position = -Vector3.xAxis * 1.4
	a.Parent = root
	b.Parent = root
	debris:AddItem(a, duration)
	debris:AddItem(b, duration)
	-- Traînée néon, couleur de la planète traversée.
	local trail = Instance.new("Trail")
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = 0.5
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Brightness = 2
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Transparency = NumberSequence.new(0, 1)
	local slot = vfx.kenney.trace
	if slot.id ~= "" then
		trail.Texture = slot.id
	end
	trail.Parent = a
	local stars = Instance.new("ParticleEmitter")
	stars.Texture = vfx.sparkle
	stars.LightEmission = 1
	stars.Rate = vfx.budget.trail
	stars.Speed = NumberRange.new(1, 4)
	stars.SpreadAngle = Vector2.one * 180
	stars.Lifetime = NumberRange.new(0.5, 0.9)
	stars.Size = NumberSequence.new(0.9, 0)
	stars.Parent = b
	local lines = Instance.new("ParticleEmitter")
	lines.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	lines.Squash = NumberSequence.new(-0.88)
	lines.EmissionDirection = Enum.NormalId.Bottom
	lines.SpreadAngle = Vector2.one * 22
	lines.Rate = 45
	lines.Speed = NumberRange.new(48, 80)
	lines.Lifetime = NumberRange.new(0.16, 0.34)
	lines.LockedToPart = true
	lines.Parent = a
	local last
	local connection
	connection = run.Heartbeat:Connect(function()
		if not a.Parent then
			connection:Disconnect()
			return
		end
		local i = 1
		while layers[i + 1] and root.Position.Y - pos.Y >= layers[i + 1].startY do
			i += 1
		end
		if i ~= last then
			last = i
			local accent = layers[i].accent
			trail.Color = colors(white:Lerp(accent, 0.4), accent)
			stars.Color = colors(white, accent)
		end
	end)
end
function fx.start(events)
	events.Effect.OnClientEvent:Connect(function(kind, value, pos, extra)
		if kind == "launch" then
			launch(value, pos, extra)
			if value == me then
				fx.sound("launch")
				fx.shake(0.9, 0.45)
				fx.zoom(-10, 0.4)
			end
		elseif kind == "landing" then
			fx.burst(pos - Vector3.yAxis * 3, false)
			if extra then
				fx.burst(pos + Vector3.yAxis * 7, true)
			end
			if value == me then
				fx.sound("landing")
			end
		elseif kind == "income" or kind == "coin" then
			money(
				value,
				if kind == "coin" and me.Character
					then me.Character:GetPivot().Position + Vector3.xAxis * 3
					else pos
			)
		else
			fx.sound(kind)
		end
	end)
end
return fx
