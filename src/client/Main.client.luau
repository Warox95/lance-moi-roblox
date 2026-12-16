local storage = game:GetService("ReplicatedStorage")
local events = storage:WaitForChild("Remotes")
for _, name in
	{
		"BuyPass",
		"Train",
		"Gear",
		"Auto",
		"Reward",
		"ChargeStart",
		"Release",
		"Collect",
		"Replace",
		"Pet",
		"Choose",
		"Place",
		"Unplace",
		"Sell",
		"Upgrade",
		"State",
		"Toast",
		"Launched",
		"Effect",
		"Drop",
		"News",
	}
do
	events:WaitForChild(name)
end
local shared = storage:WaitForChild("Shared")
local config = shared:WaitForChild("Config")
for _, name in
	{
		"Layers",
		"Items",
		"Rarities",
		"Upgrades",
		"Sounds",
		"Lore",
		"Gear",
		"Text",
		"Rewards",
		"Shop",
		"Looks",
		"Vfx",
	}
do
	config:WaitForChild(name)
end
shared:WaitForChild("Creatures")
local hud = require(script.Parent:WaitForChild("Hud")).start(events)
require(script.Parent:WaitForChild("FlightController")).start(events, hud)
events.State:FireServer()
require(script.Parent.Exhibits)
