local PopupControl = {}
PopupControl.__index = PopupControl

local ROLES = {"PopupLeft", "PopupRight"}

function PopupControl.new(state, deps)
	return setmetatable({
		State = state,
		Utils = deps.Utils,
		Config = deps.Config,
		Items = {},
	}, PopupControl)
end

function PopupControl:setup()
	for _, roleName in ipairs(ROLES) do
		self.Items[roleName] = self.Utils:mapRole(roleName, false)
	end
end

function PopupControl:toggle()
	self.State.Popups.Value = not self.State.Popups.Value
	return true
end

function PopupControl:applyVisuals(overrideValue)
	local target = (type(overrideValue) == "boolean") and overrideValue or self.State.Popups.Value
	for _, roleName in ipairs(ROLES) do
		self.Utils:setHingeRoleOpen(self.Items[roleName], roleName, target)
	end
end

function PopupControl:forceClosed()
	for _, roleName in ipairs(ROLES) do
		self.Utils:setHingeRoleOpen(self.Items[roleName], roleName, false)
	end
end

return PopupControl
