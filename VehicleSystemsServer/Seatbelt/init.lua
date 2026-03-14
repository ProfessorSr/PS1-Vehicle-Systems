local Seatbelt = {}
Seatbelt.__index = Seatbelt

local SeatbeltConfig = require(script.Parent:WaitForChild("Config"))
local SeatbeltTags = require(script.Parent:WaitForChild("Tags"))

function Seatbelt.getPluginInfo()
	return {
		Name = SeatbeltTags.Name,
		Actions = {
			SeatbeltConfig.Actions.ToggleSeatbelt,
		},
		Keybinds = SeatbeltConfig.Keybinds,
		StateValues = {
			DriverSeatbelt = {ClassName = "BoolValue", Default = false},
			FrontPassengerSeatbelt = {ClassName = "BoolValue", Default = false},
			SeatbeltChime = {ClassName = "BoolValue", Default = false},
		},
		Sounds = SeatbeltConfig.Sounds,
		ClientAudio = SeatbeltConfig.ClientAudio,
		SeatScopedActionsBySeatName = SeatbeltConfig.SeatScopedActionsBySeatName,
	}
end

function Seatbelt.create(context)
	return setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		Config = SeatbeltConfig,
		Tags = SeatbeltTags,
		FrontPassengerSeat = nil,
	}, Seatbelt)
end

function Seatbelt:setup()
	self.State.DriverSeatbelt = self.EnsureValue("BoolValue", "DriverSeatbelt", false)
	self.State.FrontPassengerSeatbelt = self.EnsureValue("BoolValue", "FrontPassengerSeatbelt", false)
	self.State.SeatbeltChime = self.EnsureValue("BoolValue", "SeatbeltChime", false)
	self.State.DriverSeatbelt.Value = false
	self.State.FrontPassengerSeatbelt.Value = false
	self.State.SeatbeltChime.Value = false
	self.FrontPassengerSeat = self.VehicleModel:FindFirstChild(self.Config.Seats.FrontPassengerSeatName, true)
end

function Seatbelt:applyVisuals()
end

function Seatbelt:forceClosed()
	self.State.DriverSeatbelt.Value = false
	self.State.FrontPassengerSeatbelt.Value = false
	self.State.SeatbeltChime.Value = false
end

function Seatbelt:update(dt)
	local driverOccupied = self.Seat and self.Seat.Occupant ~= nil
	local frontPassengerOccupied = self.FrontPassengerSeat and (self.FrontPassengerSeat:IsA("Seat") or self.FrontPassengerSeat:IsA("VehicleSeat")) and self.FrontPassengerSeat.Occupant ~= nil

	if not driverOccupied then
		self.State.DriverSeatbelt.Value = false
	end
	if not frontPassengerOccupied then
		self.State.FrontPassengerSeatbelt.Value = false
	end

	self.State.SeatbeltChime.Value =
		(driverOccupied and self.State.DriverSeatbelt.Value ~= true)
		or (frontPassengerOccupied and self.State.FrontPassengerSeatbelt.Value ~= true)
end

function Seatbelt:handleAction(action, payload, player)
	if action ~= self.Config.Actions.ToggleSeatbelt then
		return false
	end

	local character = player and player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local seatPart = humanoid and humanoid.SeatPart
	if seatPart == self.Seat then
		self.State.DriverSeatbelt.Value = not self.State.DriverSeatbelt.Value
		return true
	end
	if seatPart and self.FrontPassengerSeat and seatPart == self.FrontPassengerSeat then
		self.State.FrontPassengerSeatbelt.Value = not self.State.FrontPassengerSeatbelt.Value
		return true
	end
	return false
end

return Seatbelt
