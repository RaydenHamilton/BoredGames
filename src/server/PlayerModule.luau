local module = {}
local DataStoreSevice = game:GetService("DataStoreService")
local winData = DataStoreSevice:GetDataStore("wins")
module.playerJoin = function(player: Player)
	local leaderStats = Instance.new("Folder")
	leaderStats.Name = "leaderstats"
	leaderStats.Parent = player

	local wins = Instance.new("IntValue")
	wins.Name = "Wins"
	wins.Parent = leaderStats

	local success, playerWinData, keyInfo = pcall(function()
		return winData:GetAsync(player.UserId)
	end)

	if success then
		wins.Value = playerWinData
	end
end

module.playerLeave = function(player: Player)
	local success, errorMessage = pcall(function()
		winData:SetAsync(player.UserId, player.leaderstats.Wins.Value)
	end)

	if not success then
		print(errorMessage)
	end
end

module.giveWin = function(player)
	player.leaderstats.Wins.Value += 1
end

return module
