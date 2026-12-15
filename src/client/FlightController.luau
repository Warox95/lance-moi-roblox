local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local destination = require(script.Parent.Destination)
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
	local updateSky = require(script.Parent.Sky)()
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
	RunService.RenderStepped:Connect(function(dt)
		if not stop then
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				updateSky(0, root.Position, nil, dt)
			end
		end
	end)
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
		local track = Instance.new("Folder")
		track.Parent = folder
		local draw = runway(track, plan)
		local island, scene, center, islandY
		local item = {}
		local walk = Vector3.zero
		local collected = false
		local function take()
			if hud.pickup.Visible then
				collected = true
				hud.pickup.Visible = false
				fx.sound("capsule")
			end
		end
		local pickupConnection = hud.pickup.Activated:Connect(take)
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
			if state.summit then
				local found = items[state.summit]
				item.name, item.color = found.name, found.color
			end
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
			pickupConnection:Disconnect()
			hud.pickup.Visible = false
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
			updateSky(0, plan.origin, nil, 0)
			hud.altitude(0)
			hud.flight(false)
			if plan.first then
				hud.banner(require(shared.Config.Text).tutorial_landed[1])
			end
		end
		RunService:BindToRenderStep("LanceMoiVol", Enum.RenderPriority.Camera.Value + 1, function(dt)
			local t = math.max(0, workspace:GetServerTimeNow() - plan.start)
			if
				t >= plan.total + 3
				or (finishAt and os.clock() >= finishAt)
				or not root.Parent
				or human.Health <= 0
			then
				stop()
				return
			end
			if t >= plan.total then
				folder:ClearAllChildren()
				updateSky(0, plan.origin, nil, dt)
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
			local elapsed = t - plan.landAt
			local peak = Flight.altitudeAt(plan, plan.tUp)
			local landing, level = Flight.destination(peak)
			-- Le Super-saut peut déplacer l'atterrissage après la création de l'île.
			if y >= Layers[level].startY and y >= landing - 85 and islandY ~= landing then
				if island then
					island:Destroy()
				end
				island = Instance.new("Folder")
				island.Name = Layers[level].name
				island.Parent = folder
				islandY = landing
				center = plan.origin + Vector3.new(28, landing, -20)
				scene = destination(island, Layers[level], center - Vector3.yAxis * 3, item)
			end
			if elapsed >= 0 then
				if track.Parent then
					track:Destroy()
				end
				local back = math.clamp((elapsed - 4) / 2, 0, 1)
				if back == 0 then
					walk += Vector3.new(move.X, 0, move.Z) * dt * 13
					if walk.Magnitude > 10 then
						walk = walk.Unit * 10
					end
				end
				hud.pickup.Visible = elapsed >= 1.25 and item.name ~= nil and not collected and back == 0
				if hud.pickup.Visible then
					hud.pickup.Text = "Ramasser • " .. item.name
					if (walk - Vector3.new(5, 0, -2)).Magnitude < 3 then
						take()
					end
				end
				local shake = scene(elapsed, collected, back > 0)
				local pos = center + walk:Lerp(Vector3.new(0, 1, -5), math.min(1, back * 1.6))
				local fade = math.clamp((back - 0.65) / 0.35, 0, 1)
				pos = pos:Lerp(plan.origin, fade * fade)
				root.CFrame = CFrame.new(pos) * CFrame.Angles(0, back * math.pi * 4, 0)
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				local view = CFrame.lookAt(center + Vector3.new(2, 6, 16), center + Vector3.new(2, 0, -2))
				camera.CFrame = (view * CFrame.new(0, shake * math.sin(elapsed * 94), -back * 12)):Lerp(
					oldFrame,
					fade
				)
				camera.FieldOfView = 70 + back * 24
				camera.Focus = CFrame.new(pos)
				updateSky(fade == 1 and 0 or landing, pos, plan.origin, dt)
				hud.altitude(landing * (1 - fade))
				return
			end
			if scene then
				scene(elapsed, false, false)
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
			local approach = math.clamp(1 + elapsed / 1.35, 0, 1)
			local pos = plan.origin + offset:Lerp(Vector3.new(28, 0, -20), approach) + Vector3.yAxis * y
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
			local layer = Course.layer(y)
			local roll = updateSky(y, pos, plan.origin, dt)
			if center then
				camera.CFrame = camera.CFrame:Lerp(
					CFrame.lookAt(center + Vector3.new(2, 6, 16), center + Vector3.new(2, 0, -2)),
					approach
				)
			end
			camera.CFrame *= CFrame.Angles(0, 0, roll)
			hud.race(state, t, layer)
			if layer > highest then
				highest = layer
				hud.banner(Layers[layer].name .. " !")
			end
			hud.altitude(y)
		end)
	end)
end

return Controller
