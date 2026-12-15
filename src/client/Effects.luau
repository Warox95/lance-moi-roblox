local TS = game:GetService("TweenService")
local debris = game:GetService("Debris")
local run = game:GetService("RunService")
local config = game.ReplicatedStorage.Shared.Config
local sounds = require(config.Sounds)
local layers = require(config.Layers)
local me = game.Players.LocalPlayer
local fx = {}
function fx.sound(key, index, speed)
	local entry = if index then sounds[key][index] else sounds[key]
	local id, volume = entry, 0.5
	if type(entry) == "table" then
		id, volume = entry[1], entry[2]
	end
	if not id or id == "" then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = id
	sound.Volume = volume
	sound.PlaybackSpeed = speed or 1
	-- Musique et ambiances bouclent ; le reste est coupé à 6 s (pistes de la bibliothèque parfois longues).
	sound.Looped = key == "music" or key == "ambient"
	sound.Parent = game:GetService("SoundService")
	sound:Play()
	if not sound.Looped then
		debris:AddItem(sound, 6)
	end
	return sound
end
function fx.tween(obj, time, goal, style)
	TS:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal):Play()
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
local function burst(pos, fire)
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = fire and "rbxasset://textures/particles/sparkles_main.dds"
		or "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = if fire
		then ColorSequence.new(Color3.fromRGB(255, 210, 65), Color3.fromRGB(255, 70, 178))
		else ColorSequence.new(Color3.fromRGB(207, 187, 154))
	emitter.Lifetime = NumberRange.new(0.4, 1)
	emitter.Speed = NumberRange.new(7, fire and 27 or 12)
	emitter.SpreadAngle = Vector2.one * (fire and 180 or 85)
	emitter.Acceleration = -Vector3.yAxis * 14
	emitter.Size = NumberSequence.new(fire and 1 or 3, 0)
	emitter.Rate = 0
	emitter.Parent = anchor(pos)
	emitter:Emit(fire and 64 or 18)
end
fx.burst = burst
local function launch(player, pos, duration)
	local wave = anchor(pos - Vector3.yAxis * 2.85)
	wave.Shape = Enum.PartType.Cylinder
	wave.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
	wave.Material = Enum.Material.Neon
	wave.Color = Color3.fromRGB(97, 255, 221)
	wave.Size = Vector3.new(0.15, 3, 3)
	wave.Transparency = 0.18
	fx.tween(wave, 0.52, { Size = Vector3.new(0.15, 33, 33), Transparency = 1 })
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position = Vector3.xAxis
	b.Position = -Vector3.xAxis
	a.Parent = root
	b.Parent = root
	debris:AddItem(a, duration)
	debris:AddItem(b, duration)
	local trail = Instance.new("Trail")
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = 0.32
	trail.LightEmission = 1
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.Parent = a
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
			trail.Color = ColorSequence.new(layers[i].skyColor:Lerp(Color3.new(1, 1, 1), 0.38))
		end
	end)
end
function fx.start(events)
	events.Effect.OnClientEvent:Connect(function(kind, value, pos, extra)
		if kind == "launch" then
			launch(value, pos, extra)
			if value == me then
				fx.sound("launch")
			end
		elseif kind == "landing" then
			burst(pos - Vector3.yAxis * 3, false)
			if extra then
				burst(pos + Vector3.yAxis * 7, true)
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
