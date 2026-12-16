-- Bouton « Boutique » (colonne de gauche du HUD) et panneau des pass (achats uniques, prix affiché par Roblox).
local storage = game:GetService("ReplicatedStorage")
local Passes = require(storage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Shop"))
local Ui = require(script.Parent.Ui)

return function(row, events)
	for _, pass in Passes do
		local line = row(102)
		local label = Ui.box(
			line,
			"TextLabel",
			UDim2.new(),
			UDim2.new(1, -110, 1, 0),
			Ui.slate,
			pass.name .. "\n" .. pass.desc
		)
		label.BackgroundTransparency = 1
		local action = Ui.box(
			line,
			pass.id > 0 and "TextButton" or "TextLabel",
			UDim2.new(1, -106, 0.5, -28),
			UDim2.fromOffset(100, 56),
			pass.id > 0 and Ui.green or Ui.slate,
			pass.id > 0 and "Acheter" or "Bientôt"
		)
		if pass.id > 0 then
			action.Activated:Connect(function()
				events.BuyPass:FireServer(pass.key)
			end)
		end
	end
end
