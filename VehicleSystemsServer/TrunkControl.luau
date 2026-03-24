local TrunkControl = {}
TrunkControl.__index = TrunkControl

function TrunkControl.new(state, pulseDoorChime, deps)
	return setmetatable({
		State = state,
		PulseDoorChime = pulseDoorChime,
		Utils = deps.Utils,
		Config = deps.Config,
		Items = {},
	}, TrunkControl)
end

function TrunkControl:setup()
	self.Items = self.Utils:mapRole("Trunk", false)
end

function TrunkControl:toggle()
	self.State.Trunk.Value = not self.State.Trunk.Value
	if self.State.Trunk.Value then self.PulseDoorChime() end
	return true
end

function TrunkControl:applyVisuals()
	self.Utils:setHingeRoleOpen(self.Items, "Trunk", self.State.Trunk.Value)
end

function TrunkControl:forceClosed()
	self.Utils:setHingeRoleOpen(self.Items, "Trunk", false)
end

return TrunkControl
