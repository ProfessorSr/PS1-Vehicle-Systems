local SeatClientBinder = {}
SeatClientBinder.__index = SeatClientBinder

function SeatClientBinder.new(deps)
	return setmetatable({
		Players = deps.Players,
		VehicleModel = deps.VehicleModel,
		Seat = deps.Seat,
		Config = deps.Config,
		ClientTemplate = deps.ClientTemplate,
		ConfigTemplate = deps.ConfigTemplate,
		ClientGuiName = deps.ClientGuiName,
		Remote = deps.Remote,
		RequestEnterSeat = deps.RequestEnterSeat,
	}, SeatClientBinder)
end

function SeatClientBinder:getOccupantPlayerFromSeat(seatObj)
	if not seatObj then return nil end
	local occ = seatObj.Occupant
	if not occ or not occ.Parent then return nil end
	return self.Players:GetPlayerFromCharacter(occ.Parent)
end

function SeatClientBinder:getDriverPlayer()
	local occ = self.Seat.Occupant
	if not occ or not occ.Parent then return nil end
	return self.Players:GetPlayerFromCharacter(occ.Parent)
end

function SeatClientBinder:isDriver(player)
	return player == self:getDriverPlayer()
end

function SeatClientBinder:attachClient(player, clientSeat)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local existing = playerGui:FindFirstChild(self.ClientGuiName)
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = self.ClientGuiName
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = -1000
	gui.Parent = playerGui

	local cfgClone = self.ConfigTemplate:Clone()
	cfgClone.Parent = gui

	local bridge = Instance.new("Folder")
	bridge.Name = "Bridge"
	bridge.Parent = gui

	local remoteRef = Instance.new("ObjectValue")
	remoteRef.Name = "Remote"
	remoteRef.Value = self.Remote
	remoteRef.Parent = bridge

	local seatRef = Instance.new("ObjectValue")
	seatRef.Name = "Seat"
	seatRef.Value = clientSeat or self.Seat
	seatRef.Parent = bridge

	local seatNameValue = Instance.new("StringValue")
	seatNameValue.Name = "SeatName"
	seatNameValue.Value = (clientSeat and clientSeat.Name) or self.Seat.Name
	seatNameValue.Parent = bridge

	local clientClone = self.ClientTemplate:Clone()
	clientClone.Parent = gui
end

function SeatClientBinder:detachClient(player)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	if not playerGui then return end
	local existing = playerGui:FindFirstChild(self.ClientGuiName)
	if existing then existing:Destroy() end
end

function SeatClientBinder:start()
	local seat = self.Seat
	local config = self.Config
	local seatAccess = config.SeatAccess or {}
	local seatClickEnabled = seatAccess.SeatClickEnabled ~= false
	local seatClickDistance = tonumber(seatAccess.SeatClickDistance) or 14
	local seatPromptEnabled = seatAccess.SeatEnterPromptEnabled ~= false
	local seatPromptDistance = tonumber(seatAccess.SeatEnterPromptDistance) or 8
	local seatPromptHold = tonumber(seatAccess.SeatEnterPromptHoldDuration) or 0
	local seatPromptKey = seatAccess.SeatEnterPromptKey or Enum.KeyCode.R
	local seatPromptLOS = seatAccess.SeatEnterPromptRequiresLineOfSight ~= false
	local attachedClientSeat = {}
	local currentDriver = nil
	local function ensureClientAttached(player)
		if not player then
			return
		end
		if attachedClientSeat[player] ~= seat then
			self:attachClient(player, seat)
			attachedClientSeat[player] = seat
		end
	end
	local function ensureSeatClickDetector(seatObj)
		if seatObj:IsA("BasePart") then
			seatObj.CanQuery = true
		end
		local oldClickPart = seatObj:FindFirstChild("VS_SeatClickPart")
		if oldClickPart then
			oldClickPart:Destroy()
		end
		local requestEnter = function(player)
			if self.RequestEnterSeat then
				self.RequestEnterSeat(player, seatObj)
				return
			end
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				seatObj:Sit(humanoid)
			end
		end
		if seatClickEnabled then
			local detector = seatObj:FindFirstChild("VS_SeatClick")
			if detector and not detector:IsA("ClickDetector") then
				detector:Destroy()
				detector = nil
			end
			if not detector then
				detector = Instance.new("ClickDetector")
				detector.Name = "VS_SeatClick"
				detector.Parent = seatObj
			end
			detector.MaxActivationDistance = seatClickDistance
			detector.MouseClick:Connect(requestEnter)
		end
		if seatPromptEnabled then
			local prompt = seatObj:FindFirstChild("VS_SeatEnterPrompt")
			if prompt and not prompt:IsA("ProximityPrompt") then
				prompt:Destroy()
				prompt = nil
			end
			if not prompt then
				prompt = Instance.new("ProximityPrompt")
				prompt.Name = "VS_SeatEnterPrompt"
				prompt.Parent = seatObj
			end
			prompt.ActionText = "Enter Seat"
			prompt.ObjectText = seatObj.Name
			prompt.KeyboardKeyCode = seatPromptKey
			prompt.HoldDuration = seatPromptHold
			prompt.MaxActivationDistance = seatPromptDistance
			prompt.RequiresLineOfSight = seatPromptLOS
			prompt.Enabled = true
			prompt.Triggered:Connect(requestEnter)
		end
	end
	ensureSeatClickDetector(seat)
	for _, player in ipairs(self.Players:GetPlayers()) do
		ensureClientAttached(player)
	end
	self.Players.PlayerAdded:Connect(function(player)
		ensureClientAttached(player)
	end)

	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local driver = self:getDriverPlayer()
		if not driver and currentDriver and (config.SeatSafety and config.SeatSafety.PreventHighSpeedEject) then
			local minSpeed = tonumber(config.SeatSafety.MinSpeedMph) or 25
			local speedMph = seat.AssemblyLinearVelocity.Magnitude * ((config.Gauges and tonumber(config.Gauges.StudsPerSecondToMph)) or 0.681818)
			if speedMph >= minSpeed then
				local char = currentDriver.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					seat:Sit(hum)
					task.wait()
					driver = self:getDriverPlayer()
				end
			end
		end
		if currentDriver and currentDriver ~= driver then
			ensureClientAttached(currentDriver)
		end
		currentDriver = driver
		if driver then
			self:attachClient(driver, seat)
			attachedClientSeat[driver] = seat
		end
	end)

	local passengerSeats = {}
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if (inst:IsA("Seat") or inst:IsA("VehicleSeat")) and type(inst.Name) == "string" and string.match(inst.Name, "PassSeat$") then
			if inst:IsA("VehicleSeat") then
				inst.Disabled = true
				inst.MaxSpeed = 0
				inst.Torque = 0
				inst.TurnSpeed = 0
			end
			ensureSeatClickDetector(inst)
			table.insert(passengerSeats, inst)
		end
	end

	local passengerSeatOccupants = {}
	for _, pSeat in ipairs(passengerSeats) do
		pSeat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local newPlayer = self:getOccupantPlayerFromSeat(pSeat)
			local oldPlayer = passengerSeatOccupants[pSeat]
			if oldPlayer and oldPlayer ~= newPlayer and attachedClientSeat[oldPlayer] == pSeat then
				ensureClientAttached(oldPlayer)
			end
			passengerSeatOccupants[pSeat] = newPlayer
			if newPlayer then
				self:attachClient(newPlayer, pSeat)
				attachedClientSeat[newPlayer] = pSeat
			end
		end)
	end

	self.Players.PlayerRemoving:Connect(function(player)
		self:detachClient(player)
		attachedClientSeat[player] = nil
	end)
end

return SeatClientBinder
