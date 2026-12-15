local Players = game:GetService("Players")
local Board = {}
local store, localLabel, globalLabel
local pending, names = {}, {}
local record = 0
local function panel()
	local part = Instance.new("Part")
	part.Name = "Classements"
	part.Anchored = true
	part.Size = Vector3.new(32, 16, 1)
	part.Position = Vector3.new(0, 10, -15)
	part.Color = Color3.fromHex("101933")
	part.Parent = workspace.LanceMoi
	local labels = {}
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.CanvasSize = Vector2.new(1200, 600)
		gui.Parent = part
		for i = 1, 2 do
			local label = Instance.new("TextLabel")
			label.BackgroundTransparency = 1
			label.Size = UDim2.fromScale(0.47, 0.94)
			label.Position = UDim2.fromScale((i - 1) * 0.5 + 0.015, 0.03)
			label.TextColor3 = Color3.fromHex(i == 1 and "52F6C1" or "FFCF48")
			label.TextScaled = true
			label.Font = Enum.Font.GothamBold
			label.Text = ""
			label.Parent = gui
			labels[i] = labels[i] or {}
			table.insert(labels[i], label)
		end
	end
	return labels[1], labels[2]
end
local function display(labels, title, entries)
	local lines = { title }
	for i, entry in entries do
		table.insert(lines, i .. ". " .. entry.name .. " • " .. entry.score .. " ⚡")
	end
	for _, label in labels do
		label.Text = table.concat(lines, "\n")
	end
end
local function refresh()
	local entries = {}
	for _, player in Players:GetPlayers() do
		local stats = player:FindFirstChild("leaderstats")
		if stats then
			table.insert(entries, { name = player.DisplayName, score = stats.Record.Value })
		end
	end
	table.sort(entries, function(a, b)
		return a.score > b.score
	end)
	display(localLabel, "SERVEUR", entries)
end
local function flush()
	if not store then
		return
	end
	for key, score in pending do
		local ok = pcall(function()
			store:UpdateAsync(key, function(old)
				return math.max(old or 0, score)
			end)
		end)
		if ok and pending[key] == score then
			pending[key] = nil
		end
	end
end
local function global()
	local entries = {}
	for _, entry in store:GetSortedAsync(false, 8):GetCurrentPage() do
		local key = entry.key
		if not names[key] then
			pcall(function()
				names[key] = Players:GetNameFromUserIdAsync(tonumber(key))
			end)
		end
		table.insert(entries, { name = names[key] or key, score = entry.value })
	end
	display(globalLabel, "MONDE", entries)
end
function Board.start()
	localLabel, globalLabel = panel()
	display(globalLabel, "MONDE • hors ligne", {})
	pcall(function()
		store = game:GetService("DataStoreService"):GetOrderedDataStore("LanceMoiAltitude_v1")
	end)
	task.spawn(function()
		while true do
			refresh()
			task.wait(3)
		end
	end)
	task.spawn(function()
		while store do
			flush()
			pcall(global)
			task.wait(60)
		end
	end)
	game:BindToClose(flush)
end
function Board.submit(player, best, events)
	local score = math.floor(best * 10)
	if score > record then
		record = score
		if events then
			events.News:FireAllClients(
				"Record du serveur battu • " .. player.DisplayName .. " • " .. score .. " ⚡",
				Color3.fromHex("FFCF48")
			)
		end
	end
	if score > 0 and player.UserId > 0 then
		local key = tostring(player.UserId)
		pending[key] = math.max(score, pending[key] or 0)
		names[key] = player.Name
	end
end
return Board
