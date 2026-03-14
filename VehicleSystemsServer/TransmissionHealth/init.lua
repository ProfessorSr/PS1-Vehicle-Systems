local TransmissionHealth = {}
TransmissionHealth.__index = TransmissionHealth

local TransmissionHealthConfig = require(script.Parent:WaitForChild("Config"))
local TransmissionHealthTags = require(script.Parent:WaitForChild("Tags"))

function TransmissionHealth.getPluginInfo()
	return {
		Name = TransmissionHealthTags.Name,
		StateValues = {
			TransmissionWear = {ClassName = "NumberValue", Default = TransmissionHealthConfig.StartingWear},
			TransmissionTemp = {ClassName = "NumberValue", Default = TransmissionHealthConfig.StartingTempF},
			TransmissionWarning = {ClassName = "BoolValue", Default = false},
		},
	}
end

function TransmissionHealth.create(context)
	return setmetatable({
		State = context.State,
		Config = TransmissionHealthConfig,
		Tags = TransmissionHealthTags,
	}, TransmissionHealth)
end

function TransmissionHealth:update(dt)
	local gear = tonumber(self.State.Gear and self.State.Gear.Value) or 0
	local speed = tonumber(self.State.Speed and self.State.Speed.Value) or 0
	local brake = self.State.Brake and self.State.Brake.Value == true or false
	local engineOn = self.State.EngineOn and self.State.EngineOn.Value == true or false
	local heatLoad = math.abs(gear) > 0 and (speed / 100) or 0
	if brake then
		heatLoad = heatLoad + 0.1
	end
	local temp = self.State.TransmissionTemp.Value
	if engineOn then
		temp = math.min(self.Config.MaxTempF, temp + (heatLoad * self.Config.HeatRate * (tonumber(dt) or 0)))
	else
		temp = math.max(self.Config.StartingTempF, temp - (self.Config.CoolRate * (tonumber(dt) or 0) * 10))
	end
	self.State.TransmissionTemp.Value = temp
	self.State.TransmissionWarning.Value = temp >= self.Config.WarningTempF
	local wearDelta = heatLoad * self.Config.WearRate * (tonumber(dt) or 0)
	self.State.TransmissionWear.Value = math.max(0, self.State.TransmissionWear.Value - wearDelta)
end

return TransmissionHealth
