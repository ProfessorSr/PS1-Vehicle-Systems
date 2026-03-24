local WiperControl = {}
WiperControl.__index = WiperControl

local ROLES = {"WiperLeft", "WiperRight"}

function WiperControl.new(state, config, deps)
	return setmetatable({
		State = state,
		Config = config,
		Utils = deps.Utils,
		Items = {},
	}, WiperControl)
end

function WiperControl:setup()
	for _, roleName in ipairs(ROLES) do
		self.Items[roleName] = self.Utils:mapRole(roleName, false)
	end
end

function WiperControl:toggle()
	self.State.Wipers.Value = not self.State.Wipers.Value
	return true
end

function WiperControl:getAngles(roleName, part)
	local wiperCfg = self.Config.Wipers or {}
	local roleCfg = (roleName == "WiperLeft") and (wiperCfg.Left or {}) or (wiperCfg.Right or {})
	local minAngle = tonumber(part:GetAttribute("VS_WiperMinAngle"))
	local maxAngle = tonumber(part:GetAttribute("VS_WiperMaxAngle"))
	if minAngle == nil then
		minAngle = tonumber(roleCfg.MinAngle) or tonumber((self.Config.OpenableDefaults or {})[roleName]) or -5
	end
	if maxAngle == nil then
		maxAngle = tonumber(roleCfg.MaxAngle) or ((roleName == "WiperLeft") and 55 or -55)
	end
	return minAngle, maxAngle
end

function WiperControl:setTarget(roleName, sweepOut)
	for _, item in ipairs(self.Items[roleName] or {}) do
		if item.Hinge and item.Hinge.Parent then
			local minAngle, maxAngle = self:getAngles(roleName, item.Part)
			item.Hinge.TargetAngle = sweepOut and maxAngle or minAngle
		end
	end
end

function WiperControl:setParked()
	self:setTarget("WiperLeft", false)
	self:setTarget("WiperRight", false)
end

function WiperControl:applyByPower(sweepPhase, hasPower)
	if self.State.Wipers.Value and hasPower then
		self:setTarget("WiperLeft", sweepPhase)
		self:setTarget("WiperRight", sweepPhase)
	else
		self:setParked()
	end
end

function WiperControl:forceClosed()
	self:setParked()
end

return WiperControl
