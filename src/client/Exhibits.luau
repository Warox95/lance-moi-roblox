-- Fait flotter et tourner doucement les trouvailles posées sur les socles (côté client, purement visuel).
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local bases = {}
local function track(model)
	bases[model] = model:GetPivot()
end
for _, model in CollectionService:GetTagged("Exhibit") do
	track(model)
end
CollectionService:GetInstanceAddedSignal("Exhibit"):Connect(track)
CollectionService:GetInstanceRemovedSignal("Exhibit"):Connect(function(model)
	bases[model] = nil
end)

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for model, base in bases do
		if model.Parent then
			model:PivotTo(
				base * CFrame.new(0, math.sin(t * 2 + base.X) * 0.25, 0) * CFrame.Angles(0, t * 0.8, 0)
			)
		end
	end
end)

return {}
