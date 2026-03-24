local WindowControl = {}
WindowControl.__index = WindowControl

local ROLES = {"WindowFL", "WindowFR", "WindowRL", "WindowRR"}

function WindowControl.new(state, pulseDoorChime, deps)
	return setmetatable({
		State = state,
		PulseDoorChime = pulseDoorChime,
		Utils = deps.Utils,
		Config = deps.Config,
		WindowsSystem = deps.WindowsSystem,
		Items = {},
	}, WindowControl)
end

function WindowControl:setup()
	for _, roleName in ipairs(ROLES) do
		self.Items[roleName] = self.Utils:mapRole(roleName, true)
	end
	self.Utils:cleanupWindowHinges()
end

function WindowControl:setByRole(roleName, isOpen)
	local v = self.State[roleName]
	if not v then return false end
	if v.Value == isOpen then return true end
	v.Value = isOpen
	if isOpen then self.PulseDoorChime() end
	return true
end

function WindowControl:toggleByRole(roleName)
	local v = self.State[roleName]
	if not v then return false end
	v.Value = not v.Value
	if v.Value then self.PulseDoorChime() end
	return true
end

function WindowControl:toggleAll()
	local anyOpen = self.State.WindowFL.Value or self.State.WindowFR.Value or self.State.WindowRL.Value or self.State.WindowRR.Value
	local nextValue = not anyOpen
	self.State.WindowFL.Value = nextValue
	self.State.WindowFR.Value = nextValue
	self.State.WindowRL.Value = nextValue
	self.State.WindowRR.Value = nextValue
end

function WindowControl:setRoleVisual(roleName, isOpen)
	for _, item in ipairs(self.Items[roleName] or {}) do
		if item.Members and item.BaseTransparency then
			if item.LastOpenState == isOpen then
				self.WindowsSystem:ensureWindowFrameMotor(item, roleName)
				continue
			end
			if not self.Utils:isDoorTaggedOrRoot(item.Part) then
				self.WindowsSystem:tweenWindowToState(item, roleName, isOpen)
			end
			item.LastOpenState = isOpen
		end
	end
end

function WindowControl:applyVisuals()
	for _, roleName in ipairs(ROLES) do
		self:setRoleVisual(roleName, self.State[roleName].Value)
	end
end

function WindowControl:forceClosed()
	for _, roleName in ipairs(ROLES) do
		self:setRoleVisual(roleName, false)
	end
end

return WindowControl
