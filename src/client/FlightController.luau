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

local names = { "LA LUNE", "LA PLANÈTE ROUGE", "LES ANNEAUX", "LA NÉBULEUSE" }
local function planets()
	local bodies = {}
	local arrow = Instance.new("TextLabel")
	arrow.Size = UDim2.fromOffset(36, 36)
	arrow.AnchorPoint = Vector2.one / 2
	arrow.Text = "➤"
	arrow.TextScaled = true
	arrow.TextColor3 = Color3.fromHex("FFCF48")
	arrow.BackgroundTransparency = 1
	arrow.Visible = false
	arrow.Parent = player.PlayerGui.LanceMoi
	for i, hex in { "E4ECFA", "FF7149", "EEC273", "BA79FF" } do
		local body = ball(workspace, names[i], Vector3.one, Color3.fromHex(hex))
		body.Material = Enum.Material.SmoothPlastic
		local detail = {}
		for j = 1, (i == 3 and 36 or 6) do
			local dot = ball(
				body,
				"Relief",
				Vector3.one,
				body.Color:Lerp(if i >= 3 then Color3.new(1, 1, 1) else Color3.new(), 0.32)
			)
			detail[j] = dot
		end
		bodies[i] = { body = body, detail = detail }
	end
	local height, summit = 0, 0
	RunService:BindToRenderStep("Planetes", Enum.RenderPriority.Camera.Value + 4, function()
		local cam = workspace.CurrentCamera
		local half = math.tan(math.rad(cam.FieldOfView / 2)) * 350
		local width = half * math.min(1.65, cam.ViewportSize.X / math.max(1, cam.ViewportSize.Y))
		arrow.Visible = false
		for i, obj in bodies do
			local layer = Layers[i + 4]
			local ratio = height / layer.startY
			local following = Layers[i + 5]
			local approach = if ratio < 1
				then ratio ^ 3
				else (following and math.clamp(
					1 - (height - layer.startY) / (following.startY - layer.startY) * 1.6,
					0,
					1
				) or 1)
			if following and summit < following.startY and ratio >= 1 then
				approach = 1
			end
			local size = math.min(width, half) * (0.14 + approach * 0.94)
			local x = (i - 2.5) * 0.34
			local frame = cam.CFrame
				* CFrame.new(
					width * (x + ((i <= 2 and -0.5 or 0.5) - x) * approach),
					half * (0.62 - approach * 0.36),
					-350
				)
			obj.body.CFrame = frame
			if height < layer.startY and (i == 1 or height >= Layers[i + 3].startY) then
				local point, visible = cam:WorldToViewportPoint(frame.Position)
				if not visible then
					local center = cam.ViewportSize / 2
					local d = Vector2.new(point.X, point.Y) - center
					if point.Z < 0 then
						d = -d
					end
					local edge = center
						+ d
							/ math.max(
								math.abs(d.X) / math.max(1, center.X - 26),
								math.abs(d.Y) / math.max(1, center.Y - 40),
								0.001
							)
					arrow.Position = UDim2.fromScale(edge.X / cam.ViewportSize.X, edge.Y / cam.ViewportSize.Y)
					arrow.Rotation = math.deg(math.atan2(d.Y, d.X))
					arrow.Visible = true
				end
			end
			obj.body.Size = Vector3.one * size
			for j, dot in obj.detail do
				local a = j * 2 * math.pi / #obj.detail
				local ring = i == 3
				local radius = ring and 0.71 or (i == 4 and 0.49 or 0.31)
				dot.CFrame = frame
					* CFrame.Angles(0, 0, 0.28)
					* CFrame.new(
						math.cos(a) * radius * size,
						math.sin(a) * size * (ring and 0.16 or 0.24),
						size * (ring and math.sin(a) * 0.6 or 0.39)
					)
				dot.Size = Vector3.one * size * (ring and 0.075 or 0.11 + j % 3 * 0.05)
			end
		end
	end)
	return function(y, peak)
		height, summit = y, peak or 0
	end
end
local function skyController()
	local move = planets()
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	atmosphere.Parent = Lighting
	local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
	sky.StarCount = 5000
	sky.Parent = Lighting
	local function update(y, peak)
		move(y, peak)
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
	local items = require(shared.Config.Items).ById
	local function watch(owner)
		local bodies = {}
		local function refresh()
			for _, body in bodies do
				body:Destroy()
			end
			table.clear(bodies)
			for id in (owner:GetAttribute("Orbit") or ""):gmatch("[^,]+") do
				local item = items[id]
				local body = ball(workspace, item.name, Vector3.one * 1.35, item.color)
				local tag = Instance.new("BillboardGui")
				tag.Size = UDim2.fromOffset(115, 22)
				tag.StudsOffset = Vector3.yAxis * 1.35
				tag.MaxDistance = 50
				tag.Parent = body
				local label = Instance.new("TextLabel")
				label.Size = UDim2.fromScale(1, 1)
				label.BackgroundTransparency = 1
				label.TextColor3 = item.color
				label.TextStrokeTransparency = 0.25
				label.Text = item.name
				label.Parent = tag
				table.insert(bodies, body)
			end
		end
		owner:GetAttributeChangedSignal("Orbit"):Connect(refresh)
		refresh()
		local connection
		connection = RunService.RenderStepped:Connect(function()
			if not owner.Parent then
				connection:Disconnect()
				for _, body in bodies do
					body:Destroy()
				end
				return
			end
			local root = owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
			for i, body in bodies do
				local a = os.clock() * 2 + i * math.pi
				body.Transparency = root and 0 or 1
				body.BillboardGui.Enabled = root ~= nil
				if root then
					body.Position = root.Position
						+ Vector3.new(3 * math.cos(a), 1 + 0.4 * math.sin(2 * a), 3 * math.sin(a))
				end
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, owner in Players:GetPlayers() do
		watch(owner)
	end
	local updateSky = skyController()
	local Course = require(shared.Course)
	local runway = require(script.Parent.Runway)
	local input = game:GetService("UserInputService")
	local controls = require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls()
	local request = false
	hud.turbo:Connect(function()
		request = true
	end)
	local receive
	remotes.Collect.OnClientEvent:Connect(function(id, state)
		if receive then
			receive(id, state)
		end
	end)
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
		local lastSent = -1
		local state = Course.new()
		local folder = Instance.new("Folder")
		folder.Name = "VolLocal"
		folder.Parent = workspace
		local draw = runway(folder, plan)
		local bank = 0
		local finishAt
		local turboUntil = 0
		request = false
		receive = function(id, nextState)
			if id ~= plan.flightId then
				return
			end
			if #nextState.bonuses > #state.bonuses then
				hud.toast(nextState.bonuses[#nextState.bonuses] .. " !")
			end
			if nextState.blocks > state.blocks then
				hud.toast("Bouclier • protégé !")
			end
			if nextState.hits > state.hits then
				hud.toast("Impact • combo perdu")
			end
			state = nextState
			plan.jumpAt = state.jumpAt
			if state.done then
				finishAt = os.clock() + 2.6
				hud.recap(state)
			end
		end
		human.PlatformStand = true
		camera.CameraType = Enum.CameraType.Scriptable
		local oldFov = camera.FieldOfView
		fx.sound("whoosh")
		hud.flight(true)
		if plan.bonus > 0 then
			hud.toast("LANCER GROUPÉ ! +" .. plan.bonus .. "%")
		elseif plan.first then
			hud.toast(require(shared.Config.Text).tutorial_move_side[1])
		end
		if plan.quality == 1 then
			hud.perfect()
		end
		stop = function()
			stop = nil
			receive = nil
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
			if plan.first then
				hud.banner(require(shared.Config.Text).tutorial_landed[1])
			end
		end
		RunService:BindToRenderStep("LanceMoiVol", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local t = math.max(0, workspace:GetServerTimeNow() - plan.start)
			if
				t >= plan.total + 5
				or (finishAt and os.clock() >= finishAt)
				or not root.Parent
				or human.Health <= 0
			then
				stop()
				return
			end
			if t >= plan.total then
				folder:ClearAllChildren()
				root.CFrame = CFrame.new(plan.origin) * rotation
				root.AssemblyLinearVelocity = Vector3.zero
				camera.CFrame = oldFrame
				camera.FieldOfView = oldFov
				return
			end
			local y = Flight.altitudeAt(plan, t)
			local blend = math.clamp((t - plan.tUp) / 0.6, 0, 1)
			local function key(a, b)
				return (input:IsKeyDown(Enum.KeyCode[a]) or input:IsKeyDown(Enum.KeyCode[b])) and 1 or 0
			end
			local move = controls:GetMoveVector()
			local x = key("D", "Right") - key("Q", "Left")
			local z = key("S", "Down") - key("Z", "Up")
			if x ~= 0 or z ~= 0 then
				move = Vector3.new(x, 0, z)
			end
			if move.Magnitude > 1 then
				move = move.Unit
			end
			local dir = Vector3.new(move.X, 0, move.Z * (blend * 2 - 1))
			offset = Course.limit(offset + dir * (t < turboUntil and 120 or 60) * dt)
			if t - lastSent >= 0.125 then
				if request and not state.used[tostring(Course.layer(y))] and t >= turboUntil then
					turboUntil = t + 0.65
				end
				remotes.Collect:FireServer({ id = plan.flightId, t = t, pos = offset, turbo = request })
				request = false
				lastSent = t
			end
			bank += (-move.X * 0.48 - bank) * math.min(1, dt * 10)
			local spin = math.clamp((state.spin - t) * 2, 0, 1) * 2 * math.pi
			local pos = plan.origin + offset * math.clamp((plan.total - t) / 0.38, 0, 1) + Vector3.yAxis * y
			root.CFrame = CFrame.new(pos) * CFrame.Angles(dir.Z * 0.32, spin, bank) * rotation
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			camera.FieldOfView = 74
				+ move.Magnitude * 6
				+ (t < state.turbo and 13 or 0)
				- 14 * math.clamp(1 - math.abs(t - plan.tUp - 0.3) / 0.6, 0, 1)
			local below = CFrame.lookAt(pos + Vector3.new(0, -42, 10), pos)
			local above = CFrame.lookAt(pos + Vector3.new(0, 42, 10), pos)
			local behind = CFrame.lookAt(pos + Vector3.new(0, 7, 28), pos)
			camera.CFrame = below
				:Lerp(behind, math.max(1 - math.clamp(y / 50, 0, 1), math.min(1, blend * 2)))
				:Lerp(above, math.max(0, blend * 2 - 1)) * CFrame.Angles(0, 0, bank * 0.22)
			camera.Focus = CFrame.new(pos)
			draw(t, pos, offset, state, bank)
			local layer = updateSky(y, plan.apogee * (plan.jumpAt and 1.08 or 1))
			hud.race(state, t, layer)
			if layer > highest then
				highest = layer
				fx.sound("layer")
				hud.banner(
					if layer >= 5
						then "TU AS ATTEINT " .. names[layer - 4] .. " !"
						else string.upper(Layers[layer].name) .. " !"
				)
			end
			hud.altitude(y)
		end)
	end)
end

return Controller
