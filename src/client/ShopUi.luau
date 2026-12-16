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
local panel, _, close = Ui.window(
	gui,
	UDim2.fromScale(0.5, 0.52),
	UDim2.fromOffset(360, 48 + #Passes * 100),
	"🛒 Boutique",
	Ui.pink
)
open.Activated:Connect(function()
	panel.Visible = not panel.Visible
end)
close.Activated:Connect(function()
	panel.Visible = false
end)
local icons = { cash2 = "💰", autotrain = "💪" }
for i, pass in Passes do
	local y = 40 + (i - 1) * 100
	local label = Ui.box(
		panel,
		"TextLabel",
		UDim2.fromOffset(12, y),
		UDim2.new(1, -158, 0, 88),
		Ui.slate,
		(icons[pass.key] or "⭐") .. " " .. pass.name .. "\n" .. pass.desc
	)
	label.TextWrapped = true
	local action = Ui.box(
		panel,
		"TextButton",
		UDim2.new(1, -138, 0, y),
		UDim2.fromOffset(126, 88),
		pass.id > 0 and Ui.green or Ui.slate,
		pass.id > 0 and "Acheter" or "Bientôt"
	)
	action.UITextSizeConstraint.MaxTextSize = 28
	action.Activated:Connect(function()
		if pass.id > 0 then
			buy:FireServer(pass.key)
		end
	end)
end

return {}
