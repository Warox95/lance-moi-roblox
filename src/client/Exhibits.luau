-- Trouvailles sur les socles (côté client, purement visuel) : petit saut quand on les pose,
-- respiration, flottement et rotation lente. Seules les proches sont animées (60 FPS sur mobile).
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local bases = {}
local function track(model, born)
	bases[model] = {
		pivot = model:GetPivot(),
		born = born or os.clock(),
		scale = if model:IsA("Model") then model:GetScale() else nil,
	}
end
for _, model in CollectionService:GetTagged("Exhibit") do
	track(model, 0)
end
CollectionService:GetInstanceAddedSignal("Exhibit"):Connect(track)
CollectionService:GetInstanceRemovedSignal("Exhibit"):Connect(function(model)
	bases[model] = nil
end)

local function backOut(x)
	return 1 + 2.7 * (x - 1) ^ 3 + 1.7 * (x - 1) ^ 2
end

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local eye = workspace.CurrentCamera.CFrame.Position
	for model, entry in bases do
		local base = entry.pivot
		local far = (base.Position - eye).Magnitude
		if model.Parent and far < 160 then
			local age = t - entry.born
			local hop = if age < 0.6 then math.sin(age / 0.6 * math.pi) * 2.5 else 0
			if entry.scale and far < 60 then
				local size = if age < 0.5
					then 0.4 + 0.6 * backOut(age / 0.5)
					else 1 + 0.03 * math.sin(t * 2.2 + base.X)
				model:ScaleTo(entry.scale * size)
			end
			model:PivotTo(
				base
					* CFrame.new(0, hop + math.sin(t * 2 + base.X) * 0.25, 0)
					* CFrame.Angles(0, t * 0.6 + base.Z, 0)
			)
		end
	end
end)

return {}
