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
				label.Font = Enum.Font.FredokaOne
				label.TextScaled = true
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
	-- Planètes sous le couloir : plus loin (z < 0) elles défilent moins vite, d'où la parallaxe.
	local function planet(parent, layer, at, radius, label)
		local id = layer.id
		local body = ball(parent, layer.name, Vector3.one * radius * 2, layer.accent)
		body.Material = id == 7 and Enum.Material.Ice
			or id == 6 and Enum.Material.Basalt
			or id == 5 and Enum.Material.Sand
			or Enum.Material.SmoothPlastic
		body.Position = at
		-- Atmosphère lumineuse autour de chaque planète.
		local glow =
			ball(parent, "Halo", Vector3.one * radius * 2.1, layer.accent:Lerp(Color3.new(1, 1, 1), 0.4))
		glow.Position = at
		glow.Transparency = 0.8
		local function disc(size, cf, color, transparency)
			local ring = ball(parent, "Anneau", Vector3.new(0.8, size, size), color)
			ring.Shape = Enum.PartType.Cylinder
			ring.Transparency = transparency
			ring.CFrame = CFrame.new(at) * cf * CFrame.Angles(0, 0, math.pi / 2)
			return ring
		end
		local tilt = CFrame.Angles(0.3, 0, -0.25)
		if id == 7 or id == 8 then -- anneaux
			disc(radius * 3.2, tilt, Color3.new(1, 1, 1), 0.45)
			disc(radius * 2.7, tilt * CFrame.new(0, 0.5, 0), layer.accent, 0.3)
		elseif id == 4 then -- station : anneau métallique et modules
			disc(radius * 2.5, tilt, Color3.fromHex("C8D2E8"), 0.1).Material = Enum.Material.Metal
			for k = 0, 3 do
				ball(parent, "Module", Vector3.one * radius * 0.3, Color3.fromHex("FFE36B")).Position = at
					+ (tilt * CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 0, radius * 1.25)).Position
			end
		end
		-- Relief : cratères (lunes), coulées de lave (braise), bandes (aurore, bonbon).
		for k = 1, 6 do
			local dir = CFrame.Angles(k * 1.1, k * 2.3, 0)
			if id == 5 or id == 3 then
				local spot = ball(
					parent,
					"Cratère",
					Vector3.one * radius * 0.45,
					layer.accent:Lerp(Color3.new(1, 1, 1), 0.5)
				)
				spot.Material = Enum.Material.SmoothPlastic
				spot.Position = at + (dir * CFrame.new(0, 0, radius * 0.86)).Position
			elseif id == 6 then
				disc(radius * 2.03, dir, Color3.fromHex("FFB020"), 0)
			elseif id == 8 and k <= 3 then
				disc(radius * 2.02, CFrame.Angles(0, 0, (k - 2) * 0.5), Color3.new(1, 1, 1), 0)
			end
		end
		local tag = Instance.new("BillboardGui")
		tag.Size = UDim2.fromOffset(220, 30)
		tag.StudsOffsetWorldSpace = Vector3.yAxis * (radius + 8)
		tag.Parent = body
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.FredokaOne
		text.TextSize = 20
		text.TextColor3 = layer.accent
		text.TextStrokeTransparency = 0.2
		text.Text = label
		text.Parent = tag
	end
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
		local height, speed, side, sideSpeed = 0, 0, 0, 0
		local highest = 1
		local lastSent = -1
		local state = Course.new()
		local folder = Instance.new("Folder")
		folder.Name = "VolLocal"
		folder.Parent = workspace
		local track = Instance.new("Folder")
		track.Parent = folder
		local origin = plan.origin
		local draw = runway(track, plan, origin)
		local cruise = plan.landAt - Flight.takeoff
		local level = plan.level
		-- Île d'arrivée posée sur la planète de destination, au bout du couloir.
		local center = origin + Vector3.new(Flight.speed * cruise + 30, Flight.height - 90, 0)
		local island = Instance.new("Folder")
		island.Name = Layers[level].name
		island.Parent = folder
		local item = {}
		local scene = destination(island, Layers[level], center - Vector3.yAxis * 3, item)
		if level > 2 then
			planet(folder, Layers[level], center - Vector3.yAxis * 110, 100, Layers[level].name)
		end
		-- Grosses planètes juste sous le couloir : celles qu'on survole, puis celles hors d'atteinte au loin.
		local ahead = 0
		for i, layer in Layers do
			if layer.land and i ~= level and i > 2 then
				local at
				if i < level then
					local u = (layer.startY - Flight.height) / (plan.apogee - Flight.height)
					at = origin
						+ Vector3.new(
							Flight.speed * cruise * math.clamp(u, 0.25, 0.8),
							Flight.height - 230,
							0
						)
				else
					ahead += 1
					at = origin
						+ Vector3.new(Flight.speed * cruise + 260 + ahead * 320, Flight.height - 230, 0)
				end
				planet(
					folder,
					layer,
					at,
					90,
					i < level and layer.name or layer.name .. " • " .. layer.startY * 10
				)
			end
		end
		-- Couche de nuages épaisse au-dessus du pad : on la traverse au décollage, puis on vole au-dessus.
		local random = Random.new(7)
		for _ = 1, 70 do
			local puff = Instance.new("Part")
			puff.Name = "Nuage"
			puff.Anchored, puff.CanCollide, puff.CanQuery, puff.CanTouch = true, false, false, false
			puff.CastShadow = false
			puff.Material = Enum.Material.SmoothPlastic
			puff.Color = Color3.new(1, 1, 1)
			puff.Transparency = 0.08
			local w = random:NextNumber(50, 110)
			puff.Size = Vector3.new(w, random:NextNumber(14, 26), w * random:NextNumber(0.6, 1))
			puff.Position = origin
				+ Vector3.new(
					random:NextNumber(-260, 420),
					Flight.height * 0.55 + random:NextNumber(-8, 8),
					random:NextNumber(-260, 200)
				)
			Instance.new("SpecialMesh", puff).MeshType = Enum.MeshType.Sphere
			puff.Parent = folder
		end
		local walk = Vector3.zero
		local collected = false
		local landed = false
		local function take()
			if hud.pickup.Visible then
				collected = true
				hud.pickup.Visible = false
				fx.sound("capsule")
			end
		end
		local pickupConnection = hud.pickup.Activated:Connect(take)
		local finishAt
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
			if nextState.clovers > state.clovers then
				hud.toast("🍀 Chance x2 • +60 s !")
				hud.clover(nextState.clovers)
			end
			if nextState.hits > state.hits then
				hud.toast("Impact • combo perdu", Color3.fromRGB(255, 80, 95))
				fx.shake(0.6, 0.25)
			end
			state = nextState
			if state.summit then
				-- Fiche complète (id, couche, rareté…) : l'île construit la vraie créature avec Creatures.build.
				for key, value in items[state.summit] do
					item[key] = value
				end
			end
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
		hud.toast("Puissance " .. math.floor(plan.apogee * 10) .. " → " .. Layers[level].name)
		if plan.first then
			hud.toast(require(shared.Config.Text).tutorial_move_side[1])
		end
		if plan.bonus > 0 then
			hud.toast("LANCER GROUPÉ ! +" .. plan.bonus .. "%")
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
				root.CFrame = CFrame.new(origin) * rotation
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
			updateSky(0, origin, nil, 0)
			hud.altitude(0)
			hud.flight(false)
			if plan.first then
				hud.banner(require(shared.Config.Text).tutorial_landed[1])
			end
		end
		local focus = center + Vector3.new(2, 0, -2)
		local landingView = CFrame.lookAt(focus + Vector3.new(0, 6, 18), focus)
		-- Arrivée : un tour de caméra de 2,8 s autour du joueur, qui monte à mi-tour (au-dessus du décor) et se
		-- repose sur landingView. Départ vers la droite : la capsule s'ouvre (1,25 s) loin du grand repère du fond.
		local function orbit(elapsed)
			local u = math.clamp(elapsed / 2.8, 0, 1)
			local lift = math.sin(math.pi * u)
			local turn = CFrame.Angles(0, 2 * math.pi * u * u * (3 - 2 * u), 0)
			return CFrame.lookAt(focus + turn * Vector3.new(0, 6 + 12 * lift, 18 + 8 * lift), focus)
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
				updateSky(0, origin, nil, dt)
				root.CFrame = CFrame.new(origin) * rotation
				root.AssemblyLinearVelocity = Vector3.zero
				camera.CFrame = oldFrame
				camera.FieldOfView = oldFov
				return
			end
			local y = Flight.altitudeAt(plan, t)
			local function key(a, b, c)
				return (
					input:IsKeyDown(Enum.KeyCode[a])
					or input:IsKeyDown(Enum.KeyCode[b])
					or input:IsKeyDown(Enum.KeyCode[c])
				)
						and 1
					or 0
			end
			local move = controls:GetMoveVector()
			local x = key("D", "Right", "D") - key("Q", "Left", "A")
			local z = key("S", "Down", "S") - key("Z", "Up", "W")
			if x ~= 0 or z ~= 0 then
				move = Vector3.new(x, 0, z)
			end
			if move.Magnitude > 1 then
				move = move.Unit
			end
			local elapsed = t - plan.landAt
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
					hud.pickup.Text = "🐾 Ramasser " .. item.name
					if (walk - Vector3.new(5, 0, -2)).Magnitude < 3 then
						take()
					end
				end
				-- Atterrissage : écrasement puis rebond amorti, poussière et courte secousse.
				if not landed then
					landed = true
					fx.burst(center - Vector3.yAxis * 2, false)
					hud.arrival(Layers[level])
				end
				local impact = math.max(0, 1 - elapsed / 0.6)
				local squash = math.sin(elapsed * 16) * impact
				local shake = scene(elapsed, collected, back > 0) + 0.5 * impact * impact
				local pos = center + walk:Lerp(Vector3.new(0, 1, -5), math.min(1, back * 1.6))
				local fade = math.clamp((back - 0.65) / 0.35, 0, 1)
				pos = pos:Lerp(origin, fade * fade)
				root.CFrame = CFrame.new(pos - Vector3.yAxis * 0.9 * squash)
					* CFrame.Angles(0, back * math.pi * 4, 0)
					* CFrame.Angles(-0.35 * math.max(0, squash), 0, 0)
				root.AssemblyLinearVelocity = Vector3.zero
				root.AssemblyAngularVelocity = Vector3.zero
				camera.CFrame = (orbit(elapsed) * CFrame.new(0, shake * math.sin(elapsed * 94), -back * 12)):Lerp(
					oldFrame,
					fade
				)
				camera.FieldOfView = 70 + back * 24
				camera.Focus = CFrame.new(pos)
				local ground = Layers[level].startY
				updateSky(fade == 1 and 0 or ground, pos, origin, dt)
				hud.altitude(ground * (1 - fade))
				return
			end
			scene(elapsed, false, false)
			local pos, look
			local takeoff = t < Flight.takeoff
			if takeoff then
				-- Décollage non jouable : saut du pad, traversée des nuages, la caméra suit par en dessous.
				-- Anticipation accroupie sur le pad, puis vrille pendant la montée (la traînée vient d'Effects).
				local crouch = math.max(0, 1 - t / 0.18)
				local twirl = math.min(1, t / Flight.takeoff)
				pos = origin + Vector3.yAxis * (y - 1.2 * crouch)
				look = CFrame.Angles(0, 2 * math.pi * twirl * twirl * (3 - 2 * twirl), 0)
					* CFrame.lookAt(Vector3.zero, Vector3.yAxis, Vector3.xAxis)
					* CFrame.Angles(-math.pi / 2 - 0.4 * crouch, 0, 0)
			else
				-- Deux axes : haut/bas (hauteur) et gauche/droite (profondeur), vitesses lissées envoyées au serveur.
				local ease = math.min(1, dt * 8)
				speed += (-move.Z * Flight.climb * 0.84 - speed) * ease
				sideSpeed += (move.X * Flight.climb * 0.84 - sideSpeed) * ease
				height = math.clamp(height + speed * dt, -Flight.lane, Flight.lane)
				side = math.clamp(side + sideSpeed * dt, -Flight.lane, Flight.lane)
				if t - lastSent >= 0.125 and t < plan.landAt then
					remotes.Collect:FireServer({ id = plan.flightId, t = t, pos = height, side = side })
					lastSent = t
				end
				pos = origin + Vector3.new(Flight.speed * (t - Flight.takeoff), Flight.height + height, side)
				local spin = math.clamp((state.spin - t) * 2, 0, 1) * 2 * math.pi
				look = CFrame.lookAt(pos, pos + Vector3.xAxis)
					* CFrame.Angles(
						-math.pi / 2 + speed / Flight.climb * 0.4 + 0.04 * math.sin(t * 3.3),
						sideSpeed / Flight.climb * 0.45 + 0.08 * math.sin(t * 2.4),
						spin
					)
				draw(t, pos, height, state, side)
			end
			-- Plongeon final vers l'île d'arrivée.
			local approach = math.clamp(1 + elapsed / 1.35, 0, 1)
			pos = pos:Lerp(center + Vector3.yAxis, approach * approach)
			root.CFrame = CFrame.new(pos) * look.Rotation
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
			local chase = CFrame.lookAt(
				pos + Vector3.new(-48, 22 - height * 0.4, 6),
				pos + Vector3.new(50, -30 - height * 0.4, 0)
			)
			local below = CFrame.lookAt(pos + Vector3.new(0, -26, 30), pos)
			local blend = math.clamp((t - Flight.takeoff + 0.7) / 0.7, 0, 1)
			camera.CFrame = below:Lerp(chase, blend * blend * (3 - 2 * blend)):Lerp(landingView, approach)
			camera.FieldOfView = takeoff and 80 or 72
			camera.Focus = CFrame.new(pos)
			local layer = Course.layer(y)
			local roll = updateSky(y, pos, origin, dt)
			camera.CFrame *= CFrame.Angles(0, 0, roll)
			hud.race(state, t)
			if layer > highest then
				highest = layer
				hud.banner(Layers[layer].name .. " !")
			end
			hud.altitude(y)
		end)
	end)
end

return Controller
