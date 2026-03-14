local Ignition = {}
Ignition.__index = Ignition

local IgnitionConfig = require(script.Parent:WaitForChild("Config"))
local IgnitionTags = require(script.Parent:WaitForChild("Tags"))

function Ignition.getPluginInfo()
	return {
		Name = IgnitionTags.Name,
		Actions = {"IgnitionInput", "ToggleEngine", "SetAccessory"},
		StateValues = {
			AccessoryOn = {ClassName = "BoolValue", Default = false},
			IgnitionStarting = {ClassName = "BoolValue", Default = false},
			EngineOn = {ClassName = "BoolValue", Default = IgnitionConfig.DefaultEngineOn == true},
			EngineStartPulse = {ClassName = "IntValue", Default = 0},
		},
		InputBindings = IgnitionConfig.InputBindings,
		Sounds = IgnitionConfig.Sounds,
		ClientAudio = IgnitionConfig.ClientAudio,
	}
end

function Ignition.create(context)
	return setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		Config = IgnitionConfig,
		VehicleModel = context.VehicleModel,
	}, Ignition)
end

function Ignition:pulseEngineStart()
	local pulse = self.State.EngineStartPulse or self.EnsureValue("IntValue", "EngineStartPulse", 0)
	pulse.Value = (tonumber(pulse.Value) or 0) + 1
end

function Ignition:setup()
	if self.State.EngineOn and self.State.EngineOn.Value then
		self.State.AccessoryOn.Value = true
	else
		self.State.AccessoryOn.Value = false
	end
	self.State.IgnitionStarting.Value = false
end

function Ignition:applyVisuals()
end

function Ignition:forceClosed()
	self.State.EngineOn.Value = false
	self.State.AccessoryOn.Value = false
	self.State.IgnitionStarting.Value = false
end

function Ignition:handleAction(action, payload)
	local state = self.State
	if action == "IgnitionInput" then
		local holdTime = tonumber(self.Config.StartHoldTime) or 0.35
		if payload == "Begin" then
			if state.EngineOn.Value then
				state.EngineOn.Value = false
				state.AccessoryOn.Value = false
				state.IgnitionStarting.Value = false
				return true
			end
			if not state.AccessoryOn.Value then
				state.AccessoryOn.Value = true
				state.IgnitionStarting.Value = false
				return true
			end
			state.IgnitionStarting.Value = true
			local startTick = tick()
			task.delay(holdTime, function()
				if not self.VehicleModel or not self.VehicleModel.Parent then
					return
				end
				if state.IgnitionStarting.Value and not state.EngineOn.Value and state.AccessoryOn.Value and (tick() - startTick) >= holdTime then
					state.EngineOn.Value = true
					state.AccessoryOn.Value = true
					state.IgnitionStarting.Value = false
					self:pulseEngineStart()
				end
			end)
		elseif payload == "End" then
			if state.IgnitionStarting.Value then
				if not state.EngineOn.Value then
					state.AccessoryOn.Value = false
				end
				state.IgnitionStarting.Value = false
			end
		end
		return true
	elseif action == "ToggleEngine" then
		state.EngineOn.Value = not state.EngineOn.Value
		if state.EngineOn.Value then
			self:pulseEngineStart()
			state.AccessoryOn.Value = true
		else
			state.AccessoryOn.Value = false
			state.IgnitionStarting.Value = false
		end
		return true
	elseif action == "SetAccessory" then
		if type(payload) == "boolean" then
			state.AccessoryOn.Value = payload
			if not payload and not state.EngineOn.Value then
				state.IgnitionStarting.Value = false
			end
		end
		return true
	end
	return false
end

return Ignition
