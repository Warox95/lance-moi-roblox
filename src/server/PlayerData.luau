local Players = game:GetService("Players")
local studio = game:GetService("RunService"):IsStudio()
local Data = {}
local config = game:GetService("ReplicatedStorage").Shared.Config
local items = require(config.Items).ById
local upgrades = require(config.Upgrades)
local values = require(config.Parent.Economy)
local Orbit = require(script.Parent.Orbit)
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
		v = 3,
		reps = 0,
		dust = {},
		pets = {},
		day = 0,
		streak = 0,
		lastSeen = 0,
		codes = {},
		book = {},
		boosts = {},
		steps = {},
		questDay = 0,
		quests = { 0, 0, 0 },
		giftDay = 0,
		moon = false,
		force = 0,
		gear = 1,
		jumps = 0,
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
local function validNumber(n)
	return type(n) == "number" and n >= 0 and n < math.huge
end

local function validProfile(p)
	if
		type(p) ~= "table"
		or (p.v ~= 1 and p.v ~= 2 and p.v ~= 3)
		or type(p.inv) ~= "table"
		or type(p.seen) ~= "table"
		or type(p.placed) ~= "table"
	then
		return false
	end
	if
		not validNumber(p.cash)
		or not validNumber(p.best)
		or not validNumber(p.launches)
		or p.launches % 1 ~= 0
	then
		return false
	end
	if p.revision ~= nil and (not validNumber(p.revision) or p.revision % 1 ~= 0 or p.revision >= 2 ^ 53) then
		return false
	end
	if p.v >= 2 then
		for _, k in { "force", "gear", "jumps", "day", "streak", "lastSeen", "questDay" } do
			if not validNumber(p[k]) or (k ~= "force" and p[k] % 1 ~= 0) then
				return false
			end
		end
		if
			not require(config.Gear)[p.gear]
			or p.streak > 7
			or type(p.moon) ~= "boolean"
			or type(p.codes) ~= "table"
			or type(p.steps) ~= "table"
			or type(p.quests) ~= "table"
		then
			return false
		end
		for i = 1, 3 do
			if not validNumber(p.quests[i]) then
				return false
			end
		end
	end
	if p.v == 3 then
		if
			not validNumber(p.reps)
			or p.reps % 1 ~= 0
			or p.reps > 3
			or type(p.dust) ~= "table"
			or type(p.pets) ~= "table"
		then
			return false
		end
		for key, n in p.dust do
			if not require(config.Layers)[tonumber(key)] or not validNumber(n) or n % 1 ~= 0 then
				return false
			end
		end
		local count = 0
		for id, kind in p.pets do
			if not items[id] or not p.seen[id] or not values.bonuses[kind] then
				return false
			end
			count += 1
		end
		local tier = p.orbitTier
		if tier ~= nil and (not validNumber(tier) or tier % 1 ~= 0 or tier < count) then
			return false
		end
		if (tier or count) > values.capacity(p) then
			return false
		end
	end
	if p.giftDay ~= nil and (not validNumber(p.giftDay) or p.giftDay % 1 ~= 0) then
		return false
	end
	if p.book ~= nil then
		if type(p.book) ~= "table" then
			return false
		end
		for key, claimed in p.book do
			if claimed ~= true or not ({ ["25"] = 1, ["50"] = 1, ["75"] = 1, ["100"] = 1 })[key] then
				return false
			end
		end
	end
	if p.boosts ~= nil then
		if type(p.boosts) ~= "table" then
			return false
		end
		for kind, ends in p.boosts do
			if not require(config.Parent.Boosts).kinds[kind] or not validNumber(ends) then
				return false
			end
		end
	end
	local defaults = fresh()
	for kind, spec in upgrades do
		local n = p[kind]
		if not validNumber(n) or n % 1 ~= 0 or n < defaults[kind] or n > spec.max then
			return false
		end
	end
	for id, count in p.inv do
		if not items[id] or not validNumber(count) or count % 1 ~= 0 or count < 1 or count >= 2 ^ 53 then
			return false
		end
	end
	local occupied = {}
	for key, id in p.placed do
		local slot = tonumber(key)
		if not slot or slot % 1 ~= 0 or slot < 1 or slot > p.slots or occupied[slot] or not items[id] then
			return false
		end
		occupied[slot] = true
	end
	return true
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
	if (raw ~= nil and not validProfile(raw)) or (not ok and not studio) then
		player:Kick("Profil indisponible. Réessaie dans quelques instants.")
		return nil
	end
	local profile = if ok and raw then raw else fresh()
	if profile.v < 3 then
		for k, v in fresh() do
			if profile[k] == nil then
				profile[k] = v
			end
		end
		if profile.v == 1 then
			profile.moon = profile.best >= require(config.Layers)[5].startY
		end
		profile.reps = profile.launches > 1 and 3 or 0
		profile.v = 3
	end
	profile.book = profile.book or {} -- profils v3 sauvegardés avant le Carnet à paliers
	profile.giftDay = profile.giftDay or 0 -- profils sauvegardés avant le cadeau de présence
	profile.boosts = profile.boosts or {} -- profils sauvegardés avant les boosts
	local revision = profile.revision or 0
	profile.revision = nil
	local placed = {}
	for slot, id in profile.placed do
		placed[tonumber(slot)] = id
	end
	profile.placed = placed
	Orbit.load(profile)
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
	snapshot.lastSeen = os.time()
	for _, k in { "quests", "steps", "codes", "dust", "pets", "book", "boosts" } do
		snapshot[k] = table.clone(snapshot[k])
	end
	snapshot.inv = table.clone(snapshot.inv)
	snapshot.seen = table.clone(snapshot.seen)
	snapshot.placed = {}
	for slot, id in s.profile.placed do
		snapshot.placed[tostring(slot)] = id
	end
	snapshot.revision = s.revision + 1
	local conflict = false
	local ok = retry(function()
		return store:UpdateAsync(s.key, function(previous)
			-- UpdateAsync peut rappeler la fonction après une écriture concurrente.
			conflict = if previous == nil
				then s.revision ~= 0
				else type(previous) ~= "table" or (previous.revision or 0) ~= s.revision
			if conflict then
				return nil
			end
			return snapshot
		end)
	end)
	if ok then
		if not conflict then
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
