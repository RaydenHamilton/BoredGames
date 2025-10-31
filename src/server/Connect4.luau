local module = {}
local playerModule = require(script.Parent.PlayerModule)
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local function CheckTable(gameTable)
	local gridy = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 0 }, { 0, -1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
	-- check
	for row = 1, 6 do
		for slot = 1, 7 do
			local color = gameTable[row][slot]
			if color then
				for around = 1, 8 do
					local count = 1
					local winners = {}
					table.insert(winners, { row, slot })
					while true do
						if
							row + gridy[around][1] * count > 6
							or row + gridy[around][1] * count < 1
							or slot + gridy[around][2] * count > 7
							or slot + gridy[around][2] * count < 1
						then
							break
						end
						if gameTable[row + gridy[around][1] * count][slot + gridy[around][2] * count] == color then
							table.insert(winners, { row + gridy[around][1] * count, slot + gridy[around][2] * count })
							count += 1
						else
							break
						end
						if count >= 4 then
							return winners
						end
					end
				end
			end
		end
	end
end
local function MoveClick(currentFolder, currentPart, clickEvent)
	if currentFolder.Parent:FindFirstChild(tonumber(currentFolder.Name) + 1) then
		clickEvent.Parent = currentFolder.Parent[tonumber(currentFolder.Name) + 1][currentPart.Name]
	else
		clickEvent:Destroy()
	end
end
local function GetPlayerIcon(player)
	local ImageSize = Enum.ThumbnailSize.Size420x420 -- Thumbnail Size
	local ImageType = Enum.ThumbnailType.HeadShot -- Thumbnail Type

	return game.Players:GetUserThumbnailAsync(player.UserId, ImageType, ImageSize)
end
function module.new()
	--move the game to work space
	local board = ServerStorage.ConnectFour:Clone()
	local resetting = false
	board.ResetButton.Button.ClickDetector.MouseClick:Connect(function()
		if not resetting then
			board:Destroy()
			task.wait()
			module.new()
		end
	end)
	board.Parent = Workspace
	local gameTable = {}
	local color = true

	local highlight = Instance.new("Highlight")
	highlight.FillTransparency = 1
	highlight.OutlineColor = Color3.new()
	local player1
	local player2
	local eventTable = {}
	for _, folder in board:GetChildren() do
		if folder:IsA("Folder") then
			gameTable[tonumber(folder.Name)] = {}
			for _, part in folder:GetChildren() do
				gameTable[tonumber(folder.Name)][tonumber(part.Name)] = false
				if folder.Name == "1" then
					local clickEvent = Instance.new("ClickDetector")
					clickEvent.Parent = part
					local function press(player)
						if not player1 then
							player1 = player
							board.PlayerOne.BrickColor = BrickColor.Red()
							for _, decal in board.PlayerOne:GetChildren() do
								decal.Texture = GetPlayerIcon(player)
							end
						elseif not player2 then
							-- remove to be able to play agains your self
							player2 = player
							board.PlayerTwo.BrickColor = BrickColor.Blue()
							for _, decal in board.PlayerTwo:GetChildren() do
								decal.Texture = GetPlayerIcon(player)
							end
						elseif color and player ~= player1 then
							return
						elseif not color and player2 ~= player then
							return
						end
						local currentFolder = clickEvent.Parent.Parent.Parent[clickEvent.Parent.Parent.Name]
						local currentPart = currentFolder[clickEvent.Parent.Name]
						board.Turn.BrickColor = not color and BrickColor.Red() or BrickColor.Blue()
						currentPart.BrickColor = color and BrickColor.Red() or BrickColor.Blue()
						gameTable[tonumber(currentFolder.Name)][tonumber(part.Name)] = color and "Red" or "Blue"
						color = not color
						MoveClick(currentFolder, currentPart, clickEvent)
						local winners = CheckTable(gameTable)
						if winners then
							for index in winners do
								board[winners[index][1]][winners[index][2]].BrickColor = BrickColor.Yellow()
							end
							resetting = true
							board.Turn.BrickColor = BrickColor.Yellow()
							for i in eventTable do
								eventTable[i]:Disconnect()
							end
							if player1 ~= player2 then
								playerModule.giveWin(player)
							end
							task.wait(5)
							board:Destroy()
							module.new()
						end
						highlight.Parent = ServerStorage
					end
					local function hover(player: Player)
						if color and player ~= player1 then
							return
						elseif not color and player2 ~= player then
							return
						end
						highlight.Parent = clickEvent.Parent
					end

					local function leave(player)
						if color and player ~= player1 then
							return
						elseif not color and player2 ~= player then
							return
						end
						highlight.Parent = ServerStorage
					end
					table.insert(eventTable, clickEvent.MouseHoverLeave:Connect(leave))
					table.insert(eventTable, clickEvent.MouseClick:Connect(press))
					table.insert(eventTable, clickEvent.MouseHoverEnter:Connect(hover))
				end
			end
		end
	end
end

return module
