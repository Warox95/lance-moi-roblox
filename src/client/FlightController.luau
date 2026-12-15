local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Flight = require(shared.Flight)
local Layers = require(shared.Config.Layers)
local player = Players.LocalPlayer
local fx = require(script.Parent.Effects)
local Controller = {}

local function ball(parent, name, size, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Shape = Enum.PartType.Ball
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.Parent = parent
	return part
end

local function skyController()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.StarCount = 5000
	sky.Parent = Lighting
	local function update(y)
		local layer = 1
		while Layers[layer + 1] and Layers[layer + 1].startY <= y do
			layer += 1
		end
		local current, following = Layers[layer], Layers[layer + 1]
		local color = current.skyColor
		if following then
			color = color:Lerp(following.skyColor, (y - current.startY) / (following.startY - current.startY))
		end
		local night = math.clamp(y / Layers[4].startY, 0, 1)
		Lighting.ClockTime = 14 + night * 9
		Lighting.OutdoorAmbient = color:Lerp(Color3.fromRGB(145, 150, 180), 0.65)
		atmosphere.Color = color
		atmosphere.Decay = color
		atmosphere.Density = 0.32 - night * 0.29
		return layer
	end
	update(0)
	return update
end

function Controller.start(remotes, hud)
	local updateSky = skyController()
	local stop
	player.CharacterRemoving:Connect(function()
		if stop then
			stop()
		end
	end)
	remotes.Launched.OnClientEvent:Connect(function(plan)
		if stop then
			stop()
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if not root or not human or human.Health <= 0 then
			return
		end
		local camera = workspace.CurrentCamera
		local oldType, oldFrame = camera.CameraType, camera.CFrame
		local rotation = root.CFrame.Rotation
		local offset = Vector3.zero
		local highest = 1
		local lastTime = 0
		local folder = Instance.new("Folder")
		folder.Name = "VolLocal"
		folder.Parent = workspace
		local orbs = {}
		local gold = Color3.fromRGB(255, 200, 40)
		for _, pickup in ipairs(plan.pickups) do
			local color = pickup.capsule and Layers[pickup.layer].skyColor:Lerp(Color3.new(1, 1, 1), 0.35)
				or gold
			local size = pickup.capsule and Vector3.new(4, 6, 4) or Vector3.one * 3
			local orb = ball(folder, pickup.capsule and "Capsule" or "Pièce", size, color)
			orb.Position = pickup.position
			orbs[pickup] = orb
		end
		local chute
		human.PlatformStand = true
		camera.CameraType = Enum.CameraType.Scriptable
		local oldFov = camera.FieldOfView
		fx.sound("whoosh")
		hud.flight(true)
		if plan.quality == 1 then
			hud.perfect()
		end
		stop = function()
			stop = nil
			RunService:UnbindFromRenderStep("LanceMoiVol")
			folder:Destroy()
			if root.Parent and human.Health > 0 then
				root.CFrame = CFrame.new(plan.origin) * rotation
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				human.PlatformStand = false
			end
			camera.FieldOfView = oldFov
			camera.CFrame = oldFrame
			if root.Parent and human.Health > 0 then
				local initial = human.CameraOffset
				human.CameraOffset = initial - Vector3.yAxis * 0.85
				fx.tween(human, 0.46, { CameraOffset = initial }, Enum.EasingStyle.Back)
			end
			camera.CameraType = oldType
			updateSky(0)
			hud.altitude(0)
			hud.flight(false)
		end
		RunService:BindToRenderStep("LanceMoiVol", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local t = math.max(0, workspace:GetServerTimeNow() - plan.start)
			if t >= plan.total or not root.Parent or human.Health <= 0 then
				stop()
				return
			end
			camera.FieldOfView = 70
				+ 25 * math.clamp(math.min(t / 0.1, (1 - t) / 0.9), 0, 1)
				- 16 * math.clamp(1 - math.abs(t - plan.tUp - 0.45) / 0.55, 0, 1)
			local y = Flight.altitudeAt(plan, t)
			if t < plan.tUp then
				-- With the camera looking up, screen-up points towards positive Z.
				local move = human.MoveDirection
				offset += Vector3.new(move.X, 0, -move.Z) * 45 * dt
				if offset.Magnitude > 35 then
					offset = offset.Unit * 35
				end
			else
				offset *= math.max(0, 1 - dt / (plan.total - t))
			end
			local pos = plan.origin + offset + Vector3.yAxis * y
			root.CFrame = CFrame.new(pos) * rotation
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			local below = CFrame.lookAt(pos + Vector3.new(0, -17, 6), pos + Vector3.yAxis * 10)
			local behind = CFrame.lookAt(pos + Vector3.new(0, 7, 19), pos)
			local blend = math.max(1 - math.clamp(y / 25, 0, 1), math.clamp((t - plan.tUp) / 0.6, 0, 1))
			camera.CFrame = below:Lerp(behind, blend)
			camera.Focus = CFrame.new(pos)
			if t >= plan.total - 2 then
				chute = chute or ball(folder, "Parachute", Vector3.new(12, 3, 12), gold)
				chute.Position = pos + Vector3.yAxis * 6
			end
			local layer = updateSky(y)
			if layer > highest then
				highest = layer
				fx.sound("layer")
				hud.banner(string.upper(Layers[layer].name) .. " !")
			end
			hud.altitude(y)
			for pickup, orb in pairs(orbs) do
				-- Sweep through the crossing even if a single frame spans hundreds of studs.
				local delta = pickup.position - pos
				local crossed = t >= pickup.t and lastTime <= pickup.t
				local near = delta.Magnitude <= plan.radius
					or (crossed and Vector3.new(delta.X, 0, delta.Z).Magnitude <= plan.radius)
				if t >= pickup.t - 0.25 and t <= pickup.t + 1.5 and near then
					remotes.Collect:FireServer(pickup.id)
					orb:Destroy()
					orbs[pickup] = nil
				elseif t > pickup.t + 1.5 then
					orb:Destroy()
					orbs[pickup] = nil
				end
			end
			lastTime = t
		end)
	end)
end

return Controller
