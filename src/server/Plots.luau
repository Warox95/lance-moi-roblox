local config = game:GetService("ReplicatedStorage").Shared.Config
local Items = require(config.Items)
local Rarities = require(config.Rarities)
local World = require(script.Parent.World)

local Plots = {}
local bases, remove
local assigned = {}

function Plots.init(plots, unplaceCallback)
	bases = plots
	remove = unplaceCallback
end

function Plots.position(player, slot)
	return assigned[player].slots[slot].Position + Vector3.yAxis * 4
end
function Plots.origin(player)
	local plot = assigned[player]
	return plot and plot.pad.Position + Vector3.new(0, plot.pad.Size.X / 2 + 3, 0)
end

local function positionCharacter(player, character, offset)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local plot = assigned[player]
	if not plot or not root or player.Character ~= character then
		return
	end
	local pos = Plots.origin(player)
	local forward = plot.frame.LookVector
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	character:PivotTo(CFrame.lookAt(pos - forward * offset, pos + forward))
end

function Plots.onSpring(player, position)
	local d = assigned[player].frame:PointToObjectSpace(position) - Vector3.new(18, 2.5, -10)
	return d.X ^ 2 + d.Z ^ 2 <= 6.5 ^ 2 and d.Y >= 0 and d.Y <= 8
end
function Plots.home(player)
	if player.Character then
		positionCharacter(player, player.Character, 0)
	end
end

function Plots.assign(player)
	if assigned[player] then
		return true
	end
	for _, plot in bases do
		if not plot.owner then
			assigned[player] = plot
			plot.owner = player
			plot.ownerLabel.Text = "Base de " .. player.DisplayName
			local function spawnHere(character)
				-- CharacterAdded précède parfois le placement du moteur sur le SpawnLocation.
				while player.Character == character and not character:IsDescendantOf(workspace) do
					task.wait()
				end
				game:GetService("RunService").Heartbeat:Wait()
				positionCharacter(player, character, 5)
			end
			plot.connection = player.CharacterAdded:Connect(spawnHere)
			if player.Character then
				task.spawn(spawnHere, player.Character)
			end
			return true
		end
	end
	return false
end

local Creatures = require(game:GetService("ReplicatedStorage").Shared.Creatures)

local function exhibit(slot, item, plot, index)
	local rarity = Rarities[item.rarity]
	local figure = Creatures.build(item, slot.CFrame * CFrame.new(0, 3, 0))
	figure.Name = "Exhibit"
	figure:SetAttribute("ItemId", item.id)
	figure:AddTag("Exhibit")
	local root = figure.PrimaryPart
	if slot:GetAttribute("BaseColor") == nil then
		slot:SetAttribute("BaseColor", slot.Color)
		slot:SetAttribute("BaseMaterial", slot.Material.Name)
	end
	slot.Color = rarity.color
	slot.Material = Enum.Material.Neon
	if rarity.index >= 3 then
		local light = Instance.new("PointLight")
		light.Color, light.Range, light.Brightness =
			rarity.color, 6 + rarity.index * 2, 1 + rarity.index * 0.3
		light.Parent = root
	end
	World.label(root, item.name .. "\n" .. item.rarity, rarity.color, 3, 23)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Retirer"
	prompt.ObjectText = item.name
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player)
		local body = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if
			player == plot.owner
			and body
			and figure.Parent == slot
			and (body.Position - figure:GetPivot().Position).Magnitude <= 8
		then
			remove(player, index)
		end
	end)
	prompt.KeyboardKeyCode = Enum.KeyCode.R
	prompt.Parent = root
	figure.Parent = slot
end

function Plots.refresh(player, profile)
	local plot = assigned[player]
	if not plot then
		return
	end
	for index, slot in plot.slots do
		local enabled = index <= profile.slots
		slot.Transparency = enabled and 0 or 1
		slot.CanCollide = enabled
		local id = enabled and (profile.placed[index] or profile.placed[tostring(index)])
		local figure = slot:FindFirstChild("Exhibit")
		if figure and figure:GetAttribute("ItemId") ~= id then
			figure:Destroy()
			figure = nil
		end
		if id and not figure and Items.ById[id] then
			exhibit(slot, Items.ById[id], plot, index)
		end
		if not slot:FindFirstChild("Exhibit") and slot:GetAttribute("BaseColor") then
			slot.Color = slot:GetAttribute("BaseColor")
			slot.Material = Enum.Material[slot:GetAttribute("BaseMaterial")]
		end
	end
end

function Plots.release(player)
	local plot = assigned[player]
	if not plot then
		return
	end
	plot.connection:Disconnect()
	Plots.refresh(player, { slots = 0, placed = {} })
	plot.ownerLabel.Text = "Base libre"
	plot.owner = nil
	plot.connection = nil
	assigned[player] = nil
end

return Plots
