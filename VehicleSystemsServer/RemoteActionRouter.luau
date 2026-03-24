local RemoteActionRouter = {}
RemoteActionRouter.__index = RemoteActionRouter

function RemoteActionRouter.new(deps)
	return setmetatable({
		State = deps.State,
		Config = deps.Config,
		Remote = deps.Remote,
		VehicleModel = deps.VehicleModel,
		IsDriver = deps.IsDriver,
		ToggleOpenableByRole = deps.ToggleOpenableByRole,
		SetWindowByRole = deps.SetWindowByRole,
		LightCommandControl = deps.LightCommandControl,
		HornControl = deps.HornControl,
		IgnitionControl = deps.IgnitionControl,
		PulseDoorLock = deps.PulseDoorLock,
		SetReverseHint = deps.SetReverseHint,
		SetGearHint = deps.SetGearHint,
		SetSpeedHint = deps.SetSpeedHint,
		SetRPMHint = deps.SetRPMHint,
		SetBrakeHint = deps.SetBrakeHint,
		CanUseDoorAction = deps.CanUseDoorAction,
		TryEnterVehicle = deps.TryEnterVehicle,
		TryExitVehicle = deps.TryExitVehicle,
		DebugReverse = deps.DebugReverse == true,
	}, RemoteActionRouter)
end

local function seatSuffixFromName(seatName)
	if type(seatName) ~= "string" then
		return nil
	end
	local u = string.upper(seatName)
	if string.find(u, "FR", 1, true) then
		return "FR"
	elseif string.find(u, "FL", 1, true) then
		return "FL"
	elseif string.find(u, "RR", 1, true) then
		return "RR"
	elseif string.find(u, "RL", 1, true) then
		return "RL"
	end
	return nil
end

local function isPassengerSeatName(seatName)
	return type(seatName) == "string" and string.match(seatName, "PassSeat$") ~= nil
end

local function canPassengerUseAction(seatName, actionName)
	local suffix = seatSuffixFromName(seatName)
	if not suffix then
		return false
	end
	return actionName == ("ToggleDoor" .. suffix)
		or actionName == ("ToggleWindow" .. suffix)
		or actionName == "ToggleDoorLock"
end

local function isDoorAction(actionName)
	return actionName == "ToggleDoorFL"
		or actionName == "ToggleDoorFR"
		or actionName == "ToggleDoorRL"
		or actionName == "ToggleDoorRR"
		or actionName == "ToggleDoorSL"
		or actionName == "ToggleDoorSR"
end

function RemoteActionRouter:authorize(player, action)
	local playerSeat = nil
	do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seatPart = humanoid and humanoid.SeatPart
		if seatPart and seatPart:IsDescendantOf(self.VehicleModel) and (seatPart:IsA("Seat") or seatPart:IsA("VehicleSeat")) then
			playerSeat = seatPart
		end
	end
	if isDoorAction(action) then
		return self.CanUseDoorAction and self.CanUseDoorAction(player, action) or false
	end
	local playerIsDriver = self.IsDriver(player)
	if playerIsDriver then
		return true
	end
	local seatName = playerSeat and playerSeat.Name or nil
	local allowDoorLockFromAnySeatedOccupant = (action == "ToggleDoorLock") and (playerSeat ~= nil)
	if allowDoorLockFromAnySeatedOccupant then
		return true
	end
	if action == "TryEnterVehicle" then
		return true
	end
	if action == "TryExitVehicle" and playerSeat ~= nil then
		return true
	end
	return (seatName and isPassengerSeatName(seatName) and canPassengerUseAction(seatName, action)) and true or false
end

function RemoteActionRouter:handle(player, action, payload)
	if type(action) ~= "string" then
		return
	end
	if not self:authorize(player, action) then
		return
	end

	local state = self.State
	if self.LightCommandControl and self.LightCommandControl:handle(action) then
		return
	elseif action == "ToggleDoorLock" then
		state.DoorLocked.Value = not state.DoorLocked.Value
		self.PulseDoorLock()
		self.Remote:FireAllClients("DoorLockSfx", state.DoorLocked.Value)
	elseif self.HornControl and self.HornControl:handle(action, payload) then
		return
	elseif self.IgnitionControl and self.IgnitionControl:handle(action, payload, self.VehicleModel) then
		return
	elseif action == "SetReverse" then
		if type(payload) == "boolean" then
			self.SetReverseHint(payload)
			state.Reverse.Value = payload
			if self.DebugReverse then
				print(string.format("[VehicleSystemsServer][ReverseTrace] got client SetReverse=%s from %s", tostring(payload), player.Name))
			end
		end
	elseif action == "SetGear" then
		if type(payload) == "number" then
			self.SetGearHint(payload)
			state.Gear.Value = payload
		end
	elseif action == "SetSpeedHint" then
		if type(payload) == "number" then
			self.SetSpeedHint(payload)
		end
	elseif action == "SetRPMHint" then
		if type(payload) == "number" then
			self.SetRPMHint(payload)
		end
	elseif action == "SetBrakeHint" then
		if type(payload) == "boolean" then
			self.SetBrakeHint(payload)
		end
	elseif action == "TryEnterVehicle" then
		if self.TryEnterVehicle then
			self.TryEnterVehicle(player)
		end
	elseif action == "TryExitVehicle" then
		if self.TryExitVehicle then
			self.TryExitVehicle(player)
		end
	elseif action == "ToggleDoorFL" then
		self.ToggleOpenableByRole("DoorFL")
	elseif action == "ToggleDoorFR" then
		self.ToggleOpenableByRole("DoorFR")
	elseif action == "ToggleDoorRL" then
		self.ToggleOpenableByRole("DoorRL")
	elseif action == "ToggleDoorRR" then
		self.ToggleOpenableByRole("DoorRR")
	elseif action == "ToggleDoorSL" then
		self.ToggleOpenableByRole("DoorSL")
	elseif action == "ToggleDoorSR" then
		self.ToggleOpenableByRole("DoorSR")
	elseif action == "ToggleWindowFL" then
		if payload == "Up" then
			self.SetWindowByRole("WindowFL", false)
		elseif payload == "Down" then
			self.SetWindowByRole("WindowFL", true)
		else
			self.ToggleOpenableByRole("WindowFL")
		end
	elseif action == "ToggleWindowFR" then
		if payload == "Up" then
			self.SetWindowByRole("WindowFR", false)
		elseif payload == "Down" then
			self.SetWindowByRole("WindowFR", true)
		else
			self.ToggleOpenableByRole("WindowFR")
		end
	elseif action == "ToggleWindowRL" then
		if payload == "Up" then
			self.SetWindowByRole("WindowRL", false)
		elseif payload == "Down" then
			self.SetWindowByRole("WindowRL", true)
		else
			self.ToggleOpenableByRole("WindowRL")
		end
	elseif action == "ToggleWindowRR" then
		if payload == "Up" then
			self.SetWindowByRole("WindowRR", false)
		elseif payload == "Down" then
			self.SetWindowByRole("WindowRR", true)
		else
			self.ToggleOpenableByRole("WindowRR")
		end
	elseif action == "ToggleWindowsAll" then
		self.ToggleOpenableByRole("WindowsAll")
	elseif action == "ToggleTrunk" then
		self.ToggleOpenableByRole("Trunk")
	elseif action == "ToggleHood" then
		self.ToggleOpenableByRole("Hood")
	elseif action == "TogglePopups" then
		self.ToggleOpenableByRole("Popups")
	elseif action == "ToggleWipers" then
		self.ToggleOpenableByRole("Wipers")
	end
end

return RemoteActionRouter
