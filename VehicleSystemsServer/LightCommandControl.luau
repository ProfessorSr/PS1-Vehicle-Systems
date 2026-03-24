local LightCommandControl = {}
LightCommandControl.__index = LightCommandControl

function LightCommandControl.new(state, config)
	return setmetatable({State = state, Config = config}, LightCommandControl)
end

function LightCommandControl:handle(action)
	local state = self.State
	if action == "CycleHeadlights" then
		state.HeadlightMode.Value = (state.HeadlightMode.Value + 1) % 3
		return true
	elseif action == "ToggleFog" then
		state.Fog.Value = not state.Fog.Value
		return true
	elseif action == "ToggleLeftSignal" then
		state.Hazard.Value = false
		state.SignalLeft.Value = not state.SignalLeft.Value
		if state.SignalLeft.Value then
			state.SignalRight.Value = false
		end
		return true
	elseif action == "ToggleRightSignal" then
		state.Hazard.Value = false
		state.SignalRight.Value = not state.SignalRight.Value
		if state.SignalRight.Value then
			state.SignalLeft.Value = false
		end
		return true
	elseif action == "ToggleHazards" then
		state.Hazard.Value = not state.Hazard.Value
		if state.Hazard.Value then
			state.SignalLeft.Value = false
			state.SignalRight.Value = false
		end
		return true
	elseif action == "ToggleEmergency" then
		local emergencyCfg = self.Config.Emergency or {}
		if emergencyCfg.Enabled == false then
			return true
		end
		local hasPower = state.EngineOn.Value or state.AccessoryOn.Value
		if emergencyCfg.RequirePower == true and not hasPower then
			return true
		end
		state.EmergencyOn.Value = not state.EmergencyOn.Value
		return true
	end
	return false
end

return LightCommandControl
