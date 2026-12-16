local shared = game.ReplicatedStorage.Shared
local Flight = require(shared.Flight)
local fx = require(script.Parent.Effects)
local Ui = require(script.Parent.Ui)
local ranks = { "Débutant", "Sauteur", "Kangourou", "Catapulte humaine", "Fusée", "Comète", "Étoile" }
local thresholds = { 0, 25, 150, 1000, 5000, 25000, 100000 }
local scale = UDim2.fromScale
return function(screen, controls, events, api)
	local box, gold, ink = Ui.box, Ui.gold, Ui.ink
	local service = game:GetService("UserInputService")
	local touch = service.TouchEnabled and not service.KeyboardEnabled
	local tap = box(
		controls,
		"TextButton",
		scale(0.5, 0.55),
		scale(0.5, 0.45),
		gold,
		touch and "💪 JAMBES" or "💪 JAMBES [E]"
	)
	tap.Name = "Entrainer"
	tap.TextColor3 = ink
	tap.TextStrokeTransparency = 1
	local meter = box(controls, "TextLabel", UDim2.fromOffset(0, -35), UDim2.new(1, 0, 0, 30), ink, "")
	meter.Name = "Jambes"
	local fill = box(meter, "Frame", scale(0, 0.82), scale(0, 0.18), gold)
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
			0.18
		)
		local apogee = Flight.apogee(power, 1, force)
		api.forecast(apogee)
		if pad and pad.Parent then
			pad.Text = "LANCE-MOI !\nPuissance du prochain lancer : ~" .. math.floor(apogee * 10) .. " ⚡"
		end
	end
	game:GetService("RunService").RenderStepped:Connect(function(dt)
		if not target then
			return
		end
		shown += (target - shown) * math.min(1, dt * 18)
		meter.Text = ranks[rank] .. "  •  💪 " .. Ui.short(math.round(shown)) .. " XP"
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
		Ui.popup(tap, string.format("+%.2f", gain):gsub("0+$", ""):gsub("%.$", "") .. " XP", gold)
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
