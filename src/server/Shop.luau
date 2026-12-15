-- Pass de jeu : propriété vérifiée côté serveur, jamais crue du client.
local MarketplaceService = game:GetService("MarketplaceService")
local Passes = require(game:GetService("ReplicatedStorage").Shared.Config.Shop)

local Shop = {}
local owned = {}
local byId = {}
for _, pass in Passes do
	if pass.id > 0 then
		byId[pass.id] = pass
	end
end

function Shop.has(player, key)
	return owned[player] ~= nil and owned[player][key] == true
end

local function grant(player, pass)
	owned[player] = owned[player] or {}
	owned[player][pass.key] = true
end

function Shop.join(player)
	owned[player] = {}
	for id, pass in byId do
		local ok, has = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, id)
		if ok and has then
			grant(player, pass)
		end
	end
end

function Shop.leave(player)
	owned[player] = nil
end

function Shop.start(listen)
	listen("BuyPass", "string", function(player, key)
		for _, pass in Passes do
			if pass.key == key and pass.id > 0 and not Shop.has(player, key) then
				MarketplaceService:PromptGamePassPurchase(player, pass.id)
			end
		end
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
		if purchased and byId[id] and owned[player] then
			grant(player, byId[id])
		end
	end)
end

return Shop
