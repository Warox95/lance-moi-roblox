-- Bouton « Boutique » (colonne de gauche du HUD) et panneau des pass (achats uniques, prix affiché par Roblox).
local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local Passes = require(storage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Shop"))
local buy = storage:WaitForChild("Remotes"):WaitForChild("BuyPass")
local Ui = require(script.Parent.Ui)
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "Boutique"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local column = playerGui:WaitForChild("LanceMoi"):WaitForChild("Menu")
local open = Ui.menuButton(column, 0, Ui.pink, "🛒", "Boutique")
local panel = Ui.center(
	Ui.box(gui, "Frame", UDim2.fromScale(0.5, 0.52), UDim2.fromOffset(340, 64 + #Passes * 96), Ui.ink)
)
panel.Visible = false
local title =
	Ui.box(panel, "TextLabel", UDim2.fromOffset(10, 8), UDim2.new(1, -66, 0, 42), Ui.ink, "🛒 Boutique")
title.TextColor3 = Ui.gold
open.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)
local close = Ui.box(panel, "TextButton", UDim2.new(1, -50, 0, 8), UDim2.fromOffset(42, 42), Ui.red, "X")
close.Activated:Connect(function()
	panel.Visible = false
end)
for i, pass in Passes do
	local y = 60 + (i - 1) * 96
	local label = Ui.box(
		panel,
		"TextLabel",
		UDim2.fromOffset(10, y),
		UDim2.new(1, -150, 0, 84),
		Ui.slate,
		pass.name .. "\n" .. pass.desc
	)
	label.TextWrapped = true
	local action = Ui.box(
		panel,
		"TextButton",
		UDim2.new(1, -130, 0, y),
		UDim2.fromOffset(120, 84),
		pass.id > 0 and Ui.green or Ui.slate,
		pass.id > 0 and "Acheter" or "Bientôt"
	)
	action.Activated:Connect(function()
		if pass.id > 0 then
			buy:FireServer(pass.key)
		end
	end)
end

return {}
