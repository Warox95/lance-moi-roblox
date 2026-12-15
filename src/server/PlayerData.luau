local Players = game:GetService("Players")
local studio = game:GetService("RunService"):IsStudio()
local Data = {}
local sessions = {}
local closing = false
local store
local function retry(action)
	local result
	for attempt = 1, 3 do
		local ok, value = pcall(action)
		if ok then
			return true, value
		end
		result = value
		if attempt < 3 then
			task.wait(attempt)
		end
	end
	warn("Lance-moi ! DataStore", result)
	return false, nil
end
local function fresh()
	return {
		v = 1,
		cash = 0,
		power = 1,
		magnet = 0,
		luck = 0,
		slots = 4,
		inv = {},
		placed = {},
		seen = {},
		best = 0,
		launches = 0,
	}
end
function Data.get(player)
	local s = sessions[player]
	return s and not s.leaving and s.profile or nil
end
function Data.load(player)
	local key = "u" .. player.UserId
	local ok, raw = false, nil
	if store then
		ok, raw = retry(function()
			return store:GetAsync(key)
		end)
	end
	if closing or player.Parent ~= Players then
		return nil
	end
	if raw ~= nil and (type(raw) ~= "table" or raw.v ~= 1 or type(raw.placed) ~= "table") then
		ok = false
	end
	local profile = if ok and raw then raw else fresh()
	local revision = profile.revision or 0
	profile.revision = nil
	local placed = {}
	for slot, id in profile.placed do
		placed[tonumber(slot)] = id
	end
	profile.placed = placed
	if not ok then
		warn("Mode mémoire sans sauvegarde pour", player.Name)
	end
	sessions[player] = { key = key, profile = profile, writable = ok, revision = revision }
	return profile
end
local function save(s)
	if not s.writable or s.busy then
		return
	end
	s.busy = true
	local snapshot = table.clone(s.profile)
	snapshot.inv = table.clone(snapshot.inv)
	snapshot.seen = table.clone(snapshot.seen)
	snapshot.placed = {}
	for slot, id in s.profile.placed do
		snapshot.placed[tostring(slot)] = id
	end
	snapshot.revision = s.revision + 1
	local ok, value = retry(function()
		return store:UpdateAsync(s.key, function(previous)
			if previous and (previous.revision or 0) ~= s.revision then
				return nil
			end
			return snapshot
		end)
	end)
	if ok then
		if value then
			s.revision = snapshot.revision
		else
			s.writable = false
			warn("Profil modifié sur un autre serveur, sauvegarde suspendue", s.key)
		end
	end
	s.busy = false
end
function Data.close(player)
	local s = sessions[player]
	if not s or s.leaving then
		return
	end
	s.leaving = true
	while s.busy do
		task.wait()
	end
	save(s)
	sessions[player] = nil
end
function Data.start()
	local ok, value = pcall(function()
		return game:GetService("DataStoreService"):GetDataStore("LanceMoi_v1")
	end)
	if ok then
		store = value
	else
		warn(if studio then "Studio sans API, mode mémoire" else "DataStore inaccessible", value)
	end
	task.spawn(function()
		while not closing do
			task.wait(60)
			for _, s in sessions do
				if not s.leaving then
					task.spawn(save, s)
				end
			end
		end
	end)
	game:BindToClose(function()
		closing = true
		for player in sessions do
			task.defer(Data.close, player)
		end
		while next(sessions) do
			task.wait()
		end
	end)
end
return Data
