local DoorControl = {}
DoorControl.__index = DoorControl

local ROLES = {"DoorFL", "DoorFR", "DoorRL", "DoorRR"}

function DoorControl.new(state, pulseDoorChime, deps)
	return setmetatable({
		State = state,
		PulseDoorChime = pulseDoorChime,
		Utils = deps.Utils,
		Config = deps.Config,
		Items = {},
		LastToggleAt = {},
	}, DoorControl)
end

function DoorControl:setup()
	for _, roleName in ipairs(ROLES) do
		self.Items[roleName] = self.Utils:mapRole(roleName, false)
	end
end

function DoorControl:toggle(roleName)
	if not roleName or string.sub(roleName, 1, 4) ~= "Door" then return false end
	if self.State.DoorLocked.Value then return true end
	local debounce = tonumber((((self.Config or {}).Doors or {}).ToggleDebounce)) or 0.2
	debounce = math.max(0, debounce)
	local now = tick()
	local last = self.LastToggleAt[roleName]
	if last and (now - last) < debounce then
		return true
	end
	self.LastToggleAt[roleName] = now
	local v = self.State[roleName]
	if not v then return false end
	v.Value = not v.Value
	if v.Value then self.PulseDoorChime() end
	return true
end

function DoorControl:applyVisuals()
	for _, roleName in ipairs(ROLES) do
		self.Utils:setHingeRoleOpen(self.Items[roleName], roleName, self.State[roleName].Value)
	end
end

function DoorControl:forceClosed()
	for _, roleName in ipairs(ROLES) do
		self.Utils:setHingeRoleOpen(self.Items[roleName], roleName, false)
	end
end

return DoorControl
