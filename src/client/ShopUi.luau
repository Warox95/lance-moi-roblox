-- Bouton « Boutique » et panneau des pass (achats uniques, prix affiché par Roblox).
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local Passes = require(storage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Shop"))
local buy = storage:WaitForChild("Remotes"):WaitForChild("BuyPass")

local gui = Instance.new("ScreenGui")
gui.Name = "Boutique"
gui.ResetOnSpawn = false
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local function box(parent, size, position, color)
	local frame = Instance.new("TextButton")
	frame.AutoButtonColor = true
	frame.Size, frame.Position = size, position
	frame.BackgroundColor3 = color
	frame.TextColor3 = Color3.new(1, 1, 1)
	frame.Font = Enum.Font.FredokaOne
	frame.TextScaled = true
	frame.Text = ""
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	frame.Parent = parent
	return frame
end

local open = box(gui, UDim2.fromOffset(130, 44), UDim2.new(0, 12, 0.5, -22), Color3.fromHex("#FF7AB8"))
open.Text = "Boutique"
local panel = box(
	gui,
	UDim2.fromOffset(320, 60 + #Passes * 96),
	UDim2.new(0.5, -160, 0.5, -120),
	Color3.fromHex("#2B2D52")
)
panel.AutoButtonColor = false
panel.Visible = false
open.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)
local close = box(panel, UDim2.fromOffset(40, 40), UDim2.new(1, -48, 0, 8), Color3.fromHex("#FF5A6A"))
close.Text = "X"
close.Activated:Connect(function()
	panel.Visible = false
end)
for i, pass in Passes do
	local y = 56 + (i - 1) * 96
	local label = box(panel, UDim2.new(1, -150, 0, 84), UDim2.fromOffset(10, y), Color3.fromHex("#3B3E70"))
	label.AutoButtonColor = false
	label.TextScaled, label.TextSize, label.TextWrapped = false, 16, true
	label.Text = pass.name .. "\n" .. pass.desc
	local action = box(panel, UDim2.fromOffset(120, 84), UDim2.new(1, -130, 0, y), Color3.fromHex("#4CD07D"))
	action.Text = pass.id > 0 and "Acheter" or "Bientôt"
	action.Activated:Connect(function()
		if pass.id > 0 then
			buy:FireServer(pass.key)
		end
	end)
end

return {}
