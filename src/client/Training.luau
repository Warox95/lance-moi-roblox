local shared = game.ReplicatedStorage.Shared
local Flight = require(shared.Flight)
local fx = require(script.Parent.Effects)
local ranks = { "Débutant", "Sauteur", "Kangourou", "Catapulte humaine", "Fusée", "Comète", "Étoile" }
local thresholds = { 0, 25, 150, 1000, 5000, 25000, 100000 }
local scale = UDim2.fromScale
return function(screen, controls, events, box, api)
	local gold = Color3.fromHex("FFCF48")
	local ink = Color3.fromHex("101933")
	local service = game:GetService("UserInputService")
	local touch = service.TouchEnabled and not service.KeyboardEnabled
	local tap = box(
		controls,
		"TextButton",
		scale(0.5, 0.55),
		scale(0.5, 0.45),
		gold,
		touch and "MAINTIENS" or "MAINTIENS [E]"
	)
	tap.Name = "Entrainer"
	tap.TextColor3 = ink
	local meter = box(controls, "TextLabel", UDim2.fromOffset(0, -35), UDim2.new(1, 0, 0, 30), ink, "")
	local fill = box(meter, "Frame", scale(0, 0.9), scale(0, 0.1), gold)
	local forecast = box(screen, "TextLabel", UDim2.new(1, -135, 0, 112), UDim2.fromOffset(129, 43), ink, "")
	forecast.TextColor3 = gold
	local rank, power, target, shown, pad
	local function update(force)
		target = force
		shown = shown or force
		local n = 1
		while thresholds[n + 1] and force >= thresholds[n + 1] do
			n += 1
		end
		if rank and rank < n then
			api.banner(ranks[n] .. " !")
			fx.sound("layer")
		end
		rank = n
		fill.Size = scale(
			if thresholds[n + 1] then (force - thresholds[n]) / (thresholds[n + 1] - thresholds[n]) else 1,
			0.1
		)
		local text = "Puissance du prochain lancer : ~"
			.. math.floor(Flight.apogee(power, 1, force) * 10)
			.. " ⚡"
		forecast.Text = text
		if pad and pad.Parent then
			pad.Text = "LANCE-MOI !\n" .. text
		end
	end
	game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not target then
			return
		end
		shown += (target - shown) * math.min(1, dt * 18)
		meter.Text = ranks[rank] .. " • Force des jambes " .. math.round(shown) .. " 💪"
	end)
	local held
	local function release(input)
		if
			held
			and (
				not input
				or input == held
				or (
					held.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == held.UserInputType
				)
			)
		then
			held = nil
			events.Train:FireServer(false)
		end
	end
	local function press(input)
		if held or not controls.Visible or screen:FindFirstChild("Reveal") then
			return
		end
		held = input
		events.Train:FireServer(true)
	end
	tap.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1
		then
			press(input)
		end
	end)
	service.InputBegan:Connect(function(input, used)
		if not used and input.KeyCode == Enum.KeyCode.E then
			press(input)
		end
	end)
	service.InputEnded:Connect(release)
	service.WindowFocusReleased:Connect(function()
		release()
	end)
	controls:GetPropertyChangedSignal("Visible"):Connect(function()
		if not controls.Visible then
			release()
		end
	end)
	events.Train.OnClientEvent:Connect(function(force, gain, spring, reps)
		if not power then
			return
		end
		update(force)
		api.training(force, reps)
		if spring then
			local character = game.Players.LocalPlayer.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local human = character and character:FindFirstChildOfClass("Humanoid")
			if root and human then
				if human.FloorMaterial ~= Enum.Material.Air then
					human:ChangeState(Enum.HumanoidStateType.Jumping)
				end
				root.AssemblyLinearVelocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
					+ Vector3.yAxis * math.clamp(24 - (root.Position.Y - 4) * 5, 4, 24)
			end
		end
		local bubble = box(
			controls,
			"TextLabel",
			scale(0.64, 0.1),
			UDim2.fromOffset(100, 33),
			ink,
			"+" .. gain .. " 💪"
		)
		bubble.TextColor3 = gold
		fx.tween(
			bubble,
			0.65,
			{ Position = scale(0.68, -1), TextTransparency = 1, BackgroundTransparency = 1 }
		)
		game:GetService("Debris"):AddItem(bubble, 0.7)
	end)
	return function(p, origin)
		power = p.power
		local world = workspace:FindFirstChild("LanceMoi")
		if world and (not pad or not pad:IsDescendantOf(world)) then
			for _, base in world:GetChildren() do
				local part = base:FindFirstChild("Pad")
				if part and (part.Position - origin).Magnitude < 5 and part:FindFirstChild("Sign") then
					pad = part.Sign:FindFirstChild("Caption")
					part.Sign.Size = UDim2.fromOffset(270, 50)
				end
			end
		end
		update(p.force)
	end
end
