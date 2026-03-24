local GaugeNeedleControl = {}
GaugeNeedleControl.__index = GaugeNeedleControl

function GaugeNeedleControl.new(config, state)
	return setmetatable({Config = config, State = state}, GaugeNeedleControl)
end

function GaugeNeedleControl:getNeedleConfig(roleName, part)
	local cfg = self.Config.GaugeNeedles3D or {}
	local roleCfg = (roleName == "Speed") and (cfg.Speed or {}) or (cfg.RPM or {})
	local calCfg = self.Config.GaugeCalibration or {}
	local explicitMaxValue = tonumber(part:GetAttribute("VS_GaugeMaxValue"))
		or tonumber(part:GetAttribute("GaugeMaxValue"))
		or tonumber(part:GetAttribute("MaxValue"))
	local minAngle = tonumber(part:GetAttribute("VS_GaugeMinAngle")) or tonumber(roleCfg.MinAngle) or -120
	local maxAngle = tonumber(part:GetAttribute("VS_GaugeMaxAngle")) or tonumber(roleCfg.MaxAngle) or 120
	local forcedMax = nil
	if roleName == "Speed" then
		local v = tonumber(calCfg.MaxSpeedMph)
		if v and v > 0 then
			local speedUnit = string.upper(tostring((cfg and cfg.SpeedUnit) or "MPH"))
			forcedMax = (speedUnit == "KPH") and (v * 1.60934) or v
		end
	elseif roleName == "RPM" then
		local v = tonumber(calCfg.MaxRPM)
		if v and v > 0 then
			forcedMax = v
		end
	end
	local maxValue = explicitMaxValue or forcedMax or tonumber(roleCfg.MaxValue) or ((roleName == "Speed") and 180 or 7000)
	local smoothing = tonumber(part:GetAttribute("VS_GaugeSmoothing")) or tonumber(roleCfg.Smoothing) or 0.12
	local useCurrentAsZero = part:GetAttribute("VS_GaugeUseCurrentZero")
	if typeof(useCurrentAsZero) ~= "boolean" then
		useCurrentAsZero = cfg.UseCurrentAsZero == true
	end
	local zeroOffset = tonumber(part:GetAttribute("VS_GaugeZeroOffset")) or 0
	return minAngle, maxAngle, math.max(1, tonumber(maxValue) or 1), math.max(0, tonumber(smoothing) or 0), useCurrentAsZero, zeroOffset
end

function GaugeNeedleControl:drive(gaugeNeedles3D, dt, speedMphInput)
	local cfg = self.Config.GaugeNeedles3D or {}
	if cfg.Enabled == false then
		return
	end
	local speedValue = (type(speedMphInput) == "number") and speedMphInput or (tonumber(self.State.Speed.Value) or 0)
	if string.upper(tostring(cfg.SpeedUnit or "MPH")) == "KPH" then
		speedValue = speedValue * 1.60934
	end
	local rpmValue = tonumber(self.State.EngineRPM.Value) or 0
	local fuelValue = tonumber(self.State.FuelLevel.Value) or 0
	local tempValue = tonumber(self.State.EngineTemp.Value) or 0
	for roleName, list in pairs(gaugeNeedles3D) do
		local inputValue = rpmValue
		if roleName == "Speed" then
			inputValue = speedValue
		elseif roleName == "Fuel" then
			inputValue = fuelValue
		elseif roleName == "Temp" then
			inputValue = tempValue
		end
		for _, item in ipairs(list) do
			if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
				local minAngle, maxAngle, maxValue, smoothing, useCurrentAsZero, zeroOffset = self:getNeedleConfig(roleName, item.Part)
				local alpha = math.clamp((tonumber(inputValue) or 0) / maxValue, 0, 1)
				local localTarget = minAngle + ((maxAngle - minAngle) * alpha) + zeroOffset
				if useCurrentAsZero and item.ZeroAngle == nil then
					item.ZeroAngle = item.Hinge.CurrentAngle
				end
				local target = (useCurrentAsZero and (item.ZeroAngle or 0) or 0) + localTarget
				if smoothing > 0 then
					local step = math.clamp((tonumber(dt) or 0) / smoothing, 0, 1)
					item.CurrentAngle = (item.CurrentAngle == nil) and target or (item.CurrentAngle + (target - item.CurrentAngle) * step)
				else
					item.CurrentAngle = target
				end
				item.Hinge.TargetAngle = item.CurrentAngle
			end
		end
	end
end

return GaugeNeedleControl
