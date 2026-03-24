local HoodControl = {}
HoodControl.__index = HoodControl

function HoodControl.new(state, pulseDoorChime, deps)
	return setmetatable({
		State = state,
		PulseDoorChime = pulseDoorChime,
		Utils = deps.Utils,
		Config = deps.Config,
		Items = {},
	}, HoodControl)
end

function HoodControl:setup()
	self.Items = self.Utils:mapRole("Hood", false)
end

function HoodControl:toggle()
	self.State.Hood.Value = not self.State.Hood.Value
	if self.State.Hood.Value then self.PulseDoorChime() end
	return true
end

function HoodControl:applyVisuals()
	self.Utils:setHingeRoleOpen(self.Items, "Hood", self.State.Hood.Value)
end

function HoodControl:forceClosed()
	self.Utils:setHingeRoleOpen(self.Items, "Hood", false)
end

return HoodControl
