local HornControl = {}
HornControl.__index = HornControl

function HornControl.new(state)
	return setmetatable({State = state}, HornControl)
end

function HornControl:handle(action, payload)
	if action ~= "SetHorn" then
		return false
	end
	self.State.Horn.Value = (payload == true)
	return true
end

return HornControl
