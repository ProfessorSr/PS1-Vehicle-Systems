local Fuel = {}
Fuel.__index = Fuel

local FuelConfig = require(script.Parent:WaitForChild("Config"))
local FuelTags = require(script.Parent:WaitForChild("Tags"))

function Fuel.getPluginInfo()
	return {
		Name = FuelTags.Name,
		Actions = {
			FuelConfig.Actions.RefillFuel,
			FuelConfig.Actions.SetFuelGallons,
			FuelConfig.Actions.AddFuelGallons,
		},
		StateValues = {
			FuelLevel = {ClassName = "NumberValue", Default = 100},
			FuelGallons = {ClassName = "NumberValue", Default = 0},
			FuelCapacityGallons = {ClassName = "NumberValue", Default = FuelConfig.MaxGallons},
			FuelEmpty = {ClassName = "BoolValue", Default = false},
			FuelLimpMode = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{Tag = FuelTags.Click.PumpRefill, Role = "FuelPumpRefill", Action = FuelConfig.Actions.RefillFuel},
			{Tag = FuelTags.Click.PumpAdd, Role = "FuelPumpAdd", Action = FuelConfig.Actions.AddFuelGallons, Payload = FuelConfig.RefuelGallonsPerUse},
		},
	}
end

function Fuel.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		Config = FuelConfig,
	}, Fuel)
end

function Fuel:getCapacityGallons()
	return math.max(0.01, tonumber(self.Config.MaxGallons) or 18)
end

function Fuel:getStartingGallons()
	local configured = tonumber(self.Config.StartingGallons)
	if configured == nil then
		configured = self:getCapacityGallons()
	end
	return math.clamp(configured, 0, self:getCapacityGallons())
end

function Fuel:syncOutputs()
	local capacity = self:getCapacityGallons()
	local gallons = math.clamp(tonumber(self.State.FuelGallons.Value) or 0, 0, capacity)
	local percent = math.clamp((gallons / capacity) * 100, 0, 100)
	local empty = gallons <= 0.0001

	self.State.FuelCapacityGallons.Value = capacity
	self.State.FuelGallons.Value = gallons
	self.State.FuelLevel.Value = percent
	self.State.FuelEmpty.Value = empty

	if self.VehicleModel then
		self.VehicleModel:SetAttribute("FuelCapacityGallons", capacity)
		self.VehicleModel:SetAttribute("FuelGallons", gallons)
		self.VehicleModel:SetAttribute("FuelLevel", percent)
		self.VehicleModel:SetAttribute("FuelEmpty", empty)
		self.VehicleModel:SetAttribute("FuelLimpMode", self.State.FuelLimpMode.Value == true)
	end
end

function Fuel:setup()
	self.State.FuelGallons.Value = self:getStartingGallons()
	self.State.FuelLimpMode.Value = false
	self:syncOutputs()
end

function Fuel:canRefuel()
	if self.Config.AllowRefuelWhileEngineOn ~= true and self.State.EngineOn and self.State.EngineOn.Value then
		return false
	end
	if self.Config.RequireGasDoorOpen ~= false and self.State.GasDoor and self.State.GasDoor.Value ~= true then
		return false
	end
	if self.Config.RequireFuelCapRemoved ~= false and self.State.FuelCap and self.State.FuelCap.Value ~= true then
		return false
	end
	if self.Config.RequireFuelCapRemoved ~= false and self.State.FuelCap == nil then
		return false
	end
	return true
end

function Fuel:clearEmptyBehavior()
	self.State.FuelLimpMode.Value = false
	if self.VehicleModel then
		self.VehicleModel:SetAttribute("FuelLimpMode", false)
	end
end

function Fuel:applyEmptyBehavior()
	local empty = self.State.FuelEmpty.Value == true
	if not empty then
		self:clearEmptyBehavior()
		return
	end

	local mode = tostring(self.Config.EmptyBehavior or "Shutoff")
	if string.lower(mode) == "limp" then
		self.State.FuelLimpMode.Value = true
		if self.VehicleModel then
			self.VehicleModel:SetAttribute("FuelLimpMode", true)
		end
	else
		self:clearEmptyBehavior()
		if self.State.EngineOn then
			self.State.EngineOn.Value = false
		end
		if self.State.IgnitionStarting then
			self.State.IgnitionStarting.Value = false
		end
		if self.State.AccessoryOn and self.Config.KeepAccessoryOnWhenEmpty ~= true then
			self.State.AccessoryOn.Value = false
		end
	end
end

function Fuel:handleAction(action, payload)
	if action == self.Config.Actions.RefillFuel then
		if not self:canRefuel() then
			return false
		end
		self.State.FuelGallons.Value = self:getCapacityGallons()
	elseif action == self.Config.Actions.SetFuelGallons then
		self.State.FuelGallons.Value = math.clamp(tonumber(payload) or 0, 0, self:getCapacityGallons())
	elseif action == self.Config.Actions.AddFuelGallons then
		if not self:canRefuel() then
			return false
		end
		self.State.FuelGallons.Value = math.clamp((tonumber(self.State.FuelGallons.Value) or 0) + (tonumber(payload) or 0), 0, self:getCapacityGallons())
	else
		return false
	end
	self:syncOutputs()
	self:applyEmptyBehavior()
	return true
end

function Fuel:update(dt)
	if self.Config.Enabled == false or not (self.State and self.State.FuelGallons and self.State.FuelLevel) then
		return
	end
	local capacity = self:getCapacityGallons()
	self.State.FuelCapacityGallons.Value = capacity
	if not (self.State.EngineOn and self.State.EngineOn.Value) then
		self:syncOutputs()
		return
	end
	local throttle = self.Seat and self.Seat.ThrottleFloat or 0
	local speed = tonumber(self.State.Speed and self.State.Speed.Value) or 0
	local throttleNorm = math.clamp(math.abs(tonumber(throttle) or 0), 0, 1)
	local speedNorm = math.clamp(speed / 140, 0, 1)
	local burnRatePercent = (tonumber(self.Config.BurnRateIdlePercent) or 0.0015) + (tonumber(self.Config.BurnRateLoadPercent) or 0.015) * math.max(throttleNorm, speedNorm)
	local burnGallons = capacity * (burnRatePercent / 100) * dt
	self.State.FuelGallons.Value = math.clamp((tonumber(self.State.FuelGallons.Value) or 0) - burnGallons, 0, capacity)
	self:syncOutputs()
	self:applyEmptyBehavior()
end

function Fuel.getConfig()
	return FuelConfig
end

return Fuel
