local Players = game:GetService("Players")
local storage = game:GetService("ReplicatedStorage")
local Data = require(script.Parent.PlayerData)
local World = require(script.Parent.World)
local Plots = require(script.Parent.Plots)
local Economy = require(script.Parent.Economy)
local Launch = require(script.Parent.Launch)
local events = Instance.new("Folder")
events.Name = "Remotes"
for _, name in
	{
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
		"BuyPass",
	}
do
	local event = Instance.new("RemoteEvent")
	event.Name = name
	event.Parent = events
end
local limits = {}
local function listen(name, kind, handler)
	events[name].OnServerEvent:Connect(function(player, ...)
		local times = limits[player]
		if not times or not Data.get(player) then
			return
		end
		local now = os.clock()
		if now < (times[name] or 0) then
			return
		end
		-- Launch.train applique déjà la limite commune aux taps et au mode auto.
		if name ~= "Train" then
			times[name] = now + (if name == "State" then 1 else 0.1)
		end
		if kind == "string" or name == "Unplace" then
			if now < (times.economy or 0) then
				return
			end
			times.economy = now + 0.1
		end
		if select("#", ...) ~= (if kind then 1 else 0) then
			return
		end
		local arg = ...
		if kind and typeof(arg) ~= kind then
			return
		end
		if kind == "string" and #arg > 80 then
			return
		end
		if kind == "number" and not (math.abs(arg) < math.huge) then
			return
		end
		handler(player, arg)
	end)
end
Plots.init(World.build(), Economy.unplace)
local Board = require(script.Parent.Board)
Board.start()
Data.start()
Economy.start(events, listen)
Launch.start(events, listen)
local Shop = require(script.Parent.Shop)
Shop.start(listen)
listen("State", nil, function(player)
	Economy.push(player)
end)
local function join(player)
	if limits[player] then
		return
	end
	limits[player] = {}
	if not Plots.assign(player) then
		player:Kick("Les huit bases sont occupées.")
		return
	end
	task.spawn(Shop.join, player)
	if Data.load(player) then
		Economy.join(player)
		Board.submit(player, Data.get(player).best)
	end
end
Players.PlayerRemoving:Connect(function(player)
	limits[player] = nil
	Shop.leave(player)
	Launch.clear(player)
	Plots.release(player)
	Data.close(player)
end)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do
	task.spawn(join, player)
end
events.Parent = storage
