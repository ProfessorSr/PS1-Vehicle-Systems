local IgnitionControl = {}
IgnitionControl.__index = IgnitionControl

function IgnitionControl.new(state, config, pulseEngineStart)
	return setmetatable({
		State = state,
		Config = config,
		PulseEngineStart = pulseEngineStart,
	}, IgnitionControl)
end

function IgnitionControl:handle(action, payload, vehicleModel)
	local state = self.State
	if action == "IgnitionInput" then
		local holdTime = (self.Config.Ignition and tonumber(self.Config.Ignition.StartHoldTime)) or 0.35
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
				if not vehicleModel.Parent then
					return
				end
				if state.IgnitionStarting.Value and not state.EngineOn.Value and state.AccessoryOn.Value and (tick() - startTick) >= holdTime then
					state.EngineOn.Value = true
					state.AccessoryOn.Value = true
					state.IgnitionStarting.Value = false
					self.PulseEngineStart()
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
			self.PulseEngineStart()
			state.AccessoryOn.Value = true
		else
			state.AccessoryOn.Value = false
			state.IgnitionStarting.Value = false
		end
		return true
	elseif action == "SetAccessory" then
		if type(payload) == "boolean" then
			state.AccessoryOn.Value = payload
		end
		return true
	end
	return false
end

return IgnitionControl
