--// Services
local Players = game:GetService("Players")

--// Modules
local connectFourModule = require(script.Connect4)
local connectFlipModule = require(script.ConnectFlip)
local playerModule = require(script.PlayerModule)

--// Events
Players.PlayerAdded:Connect(playerModule.playerJoin)
Players.PlayerRemoving:Connect(playerModule.playerLeave)

--// Calls
connectFourModule.new()
connectFlipModule.new()
