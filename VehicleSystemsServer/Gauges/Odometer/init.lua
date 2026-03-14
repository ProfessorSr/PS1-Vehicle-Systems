local Odometer = {}
Odometer.__index = Odometer

local OdometerConfig = require(script.Parent:WaitForChild("Config"))
local OdometerTags = require(script.Parent:WaitForChild("Tags"))

function Odometer.getPluginInfo()
	return {
		Name = OdometerTags.Name,
		Actions = {OdometerConfig.ResetTripAction},
		Keybinds = OdometerConfig.Keybinds,
		StateValues = {
			OdometerMiles = {ClassName = "NumberValue", Default = 0},
			TripMiles = {ClassName = "NumberValue", Default = 0},
		},
	}
end

function Odometer.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Config = OdometerConfig,
		Tags = OdometerTags,
	}, Odometer)
end

function Odometer:setup()
	if self.Config.AutoSaveToAttributes then
		self.VehicleModel:SetAttribute("OdometerMiles", self.State.OdometerMiles.Value)
		self.VehicleModel:SetAttribute("TripMiles", self.State.TripMiles.Value)
	end
end

function Odometer:update(dt)
	local speedStuds = self.State.Speed and tonumber(self.State.Speed.Value) or 0
	local milesDelta = math.max(0, speedStuds) * math.max(0, tonumber(dt) or 0) * (tonumber(self.Config.MilesPerStud) or 0)
	if milesDelta <= 0 then
		return
	end
	self.State.OdometerMiles.Value = self.State.OdometerMiles.Value + milesDelta
	self.State.TripMiles.Value = self.State.TripMiles.Value + milesDelta
	if self.Config.AutoSaveToAttributes then
		self.VehicleModel:SetAttribute("OdometerMiles", self.State.OdometerMiles.Value)
		self.VehicleModel:SetAttribute("TripMiles", self.State.TripMiles.Value)
	end
end

function Odometer:handleAction(action)
	if action == self.Config.ResetTripAction then
		self.State.TripMiles.Value = 0
		if self.Config.AutoSaveToAttributes then
			self.VehicleModel:SetAttribute("TripMiles", 0)
		end
		return true
	end
	return false
end

return Odometer
