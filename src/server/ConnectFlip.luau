local module = {}
local playerModule = require(script.Parent.PlayerModule)
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local function CheckTable(gameTable)
	local gridy = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { -1, 0 }, { 0, -1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }
	-- check
	local rows = 5
	local slots = 8
	for row = 1, rows do
		for slot = 1, slots do
			local color = gameTable[row][slot]
			if color then
				for around = 1, 8 do
					local count = 1
					local winners = {}
					table.insert(winners, { row, slot })
					while true do
						if
							row + gridy[around][1] * count > rows
							or row + gridy[around][1] * count < 1
							or slot + gridy[around][2] * count > slots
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

function module:winner(winners, player)
	if winners then
		for index in winners do
			self.board[winners[index][1]][self.flipTable[winners[index][1]] and (8 + 1) - winners[index][2] or winners[index][2]].BrickColor =
				BrickColor.Yellow()
		end
		self.board.Turn.BrickColor = BrickColor.Yellow()
		for i in self.eventTable do
			self.eventTable[i]:Disconnect()
		end
		if self.player1 ~= self.player2 then
			playerModule.giveWin(player)
		end

		task.wait(5)
		self.board:Destroy()
		module.new()
	end
end

local function GetPlayerIcon(player)
	local ImageSize = Enum.ThumbnailSize.Size420x420 -- Thumbnail Size
	local ImageType = Enum.ThumbnailType.HeadShot -- Thumbnail Type

	return game.Players:GetUserThumbnailAsync(player.UserId, ImageType, ImageSize)
end

function module:endGame()
	self.board:Destroy()
	for i in self.eventTable do
		self.eventTable[i]:Disconnect()
	end
	module.new()
end

local function getPlayerRandomNumber(player: Player)
	local dice = ServerStorage.Dice:Clone()
	dice.Parent = workspace
	dice.Position = player.Character.Head.Position + Vector3.new(0, 4, 0)
	local count = 1
	local touched
	local stop = false
	touched = dice.Touched:connect(function(hit)
		stop = true
		touched:Disconnect()
	end)
	while task.wait(0.01) and not stop do
		count += 1
		if count > 6 then
			count = 1
		end
		for _, gui in dice:GetChildren() do
			if gui:IsA("SurfaceGui") then
				gui.TextLabel.Text = count
			end
		end
	end

	task.wait(1)
	dice:Destroy()
	return count
end
function module:press(player, clickEvent, row, slot)
	if self.pause == true then
		return
	elseif not self.player1 then
		self.player1 = player
		self.board.PlayerOne.BrickColor = BrickColor.Red()
		for _, decal in self.board.PlayerOne:GetChildren() do
			decal.Texture = GetPlayerIcon(player)
		end
	elseif not self.player2 then
		self.player2 = player
		self.board.PlayerTwo.BrickColor = BrickColor.Blue()
		for _, decal in self.board.PlayerTwo:GetChildren() do
			decal.Texture = GetPlayerIcon(player)
		end
	elseif self.color and player ~= self.player1 then
		return
	elseif not self.color and self.player2 ~= player then
		return
	end
	self.board.Turn.BrickColor = not self.color and BrickColor.Red() or BrickColor.Blue()
	self.board[row][slot].BrickColor = self.color and BrickColor.Red() or BrickColor.Blue()

	self.gameTable[row][self.flipTable[row] and (8 + 1) - slot or slot] = self.color and "Red" or "Blue"

	self.color = not self.color

	self.pause = true
	local flipCount = getPlayerRandomNumber(player)
	for angele = 1, 18 * flipCount do
		task.wait()
		clickEvent.Parent.Parent:PivotTo(clickEvent.Parent.Parent:GetPivot() * CFrame.Angles(math.rad(10), 0, 0))
	end
	if flipCount % 2 == 1 then
		self.flipTable[row] = not self.flipTable[row]
		for i = 1, math.floor(#self.gameTable[row] / 2) do
			local j = #self.gameTable[row] - i + 1
			self.gameTable[row][i], self.gameTable[row][j] = self.gameTable[row][j], self.gameTable[row][i]
		end
	end
	clickEvent:Destroy()
	self.pause = false
	local winners = CheckTable(self.gameTable)
	self:winner(winners, player)
end

function module:hover(player: Player, clickEvent)
	if self.color and player ~= self.player1 then
		return
	elseif not self.color and self.player2 ~= player then
		return
	end
	self.highlight.Parent = clickEvent.Parent
end
function module:leave(player)
	if self.color and player ~= self.player1 then
		return
	elseif not self.color and self.player2 ~= player then
		return
	end
	self.highlight.Parent = ServerStorage
end

function module.new()
	local self = setmetatable({
		board = ServerStorage.ConnectSpin:Clone(),
		pause = false,
		gameTable = {},
		color = true,
		highlight = Instance.new("Highlight"),
		eventTable = {},
		flipTable = { false, false, false, false, false, false, false, false },
	}, module)
	--move the game to work space
	module.__index = module

	self.board.Parent = Workspace
	self.highlight.FillTransparency = 1
	self.highlight.OutlineColor = Color3.new()

	for row = 1, 5 do
		self.gameTable[row] = {}
		for slot = 1, 8 do
			self.gameTable[row][slot] = false

			local clickEvent = Instance.new("ClickDetector")
			clickEvent.Parent = self.board[row][slot]

			table.insert(
				self.eventTable,
				self.board.ResetButton.Button.ClickDetector.MouseClick:Connect(function(...)
					self:endGame(...)
				end)
			)
			table.insert(
				self.eventTable,
				clickEvent.MouseHoverLeave:Connect(function(...)
					self:leave(...)
				end)
			)
			table.insert(
				self.eventTable,
				clickEvent.MouseClick:Connect(function(...)
					self:press(..., clickEvent, row, slot)
				end)
			)
			table.insert(
				self.eventTable,
				clickEvent.MouseHoverEnter:Connect(function(...)
					self:hover(..., clickEvent)
				end)
			)
		end
	end
	return self
end

return module
