local Needles3D = {}
Needles3D.__index = Needles3D

local GaugeConfig = require(script.Parent:WaitForChild("Config"))
local GaugeTags = require(script.Parent:WaitForChild("Tags"))

local ROLE_ORDER = {"Speed", "RPM", "Fuel", "Temp"}

function Needles3D.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Mechanics = context.Mechanics,
		Items = {
			Speed = {},
			RPM = {},
			Fuel = {},
			Temp = {},
		},
	}, Needles3D)
end

function Needles3D:getNeedleConfig(roleName, part)
	local cfg = GaugeConfig.GaugeNeedles3D or {}
	local roleCfg = cfg[roleName] or {}
	local calCfg = GaugeConfig.GaugeCalibration or {}
	local explicitMaxValue = tonumber(part:GetAttribute(GaugeTags.Optional.MaxValueAttribute))
		or tonumber(part:GetAttribute("GaugeMaxValue"))
		or tonumber(part:GetAttribute("MaxValue"))
	local minAngle = tonumber(part:GetAttribute(GaugeTags.Optional.MinAngleAttribute))
		or tonumber(roleCfg.MinAngle)
		or -120
	local maxAngle = tonumber(part:GetAttribute(GaugeTags.Optional.MaxAngleAttribute))
		or tonumber(roleCfg.MaxAngle)
		or 120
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
	local smoothing = tonumber(part:GetAttribute(GaugeTags.Optional.SmoothingAttribute))
		or tonumber(roleCfg.Smoothing)
		or 0.12
	local useCurrentAsZero = part:GetAttribute(GaugeTags.Optional.UseCurrentZeroAttribute)
	if typeof(useCurrentAsZero) ~= "boolean" then
		useCurrentAsZero = cfg.UseCurrentAsZero == true
	end
	local zeroOffset = tonumber(part:GetAttribute(GaugeTags.Optional.ZeroOffsetAttribute))
		or 0
	return minAngle, maxAngle, math.max(1, tonumber(maxValue) or 1), math.max(0, tonumber(smoothing) or 0), useCurrentAsZero, zeroOffset
end

function Needles3D:collectTaggedParts(tagName, resolveFn)
	local out = {}
	if typeof(tagName) ~= "string" or tagName == "" then
		return out
	end
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part then
			table.insert(out, part)
		end
	end
	return out
end

function Needles3D:mapRole(roleName)
	local cfg = GaugeConfig.GaugeNeedles3D or {}
	if cfg.Enabled == false then
		self.Items[roleName] = {}
		return
	end
	local roleTags = GaugeTags.Roles[roleName]
	if not roleTags then
		self.Items[roleName] = {}
		return
	end

	local roots = self:collectTaggedParts(roleTags.Root, self.ResolveRootPart)

	local partInstances = self:collectTaggedParts(roleTags.Part, self.ResolveBasePart)

	self.Items[roleName] = {}
	for _, rootPart in ipairs(roots) do
		local closedCFrame = rootPart.CFrame
		local partSet = {[rootPart] = true}
		local allParts = {rootPart}
		rootPart.Anchored = true
		for _, p in ipairs(partInstances) do
			if p ~= rootPart then
				partSet[p] = true
				table.insert(allParts, p)
			end
		end
		local relativeOffsets = {}
		for _, p in ipairs(allParts) do
			if p:IsA("BasePart") then
				relativeOffsets[p] = rootPart.CFrame:ToObjectSpace(p.CFrame)
			end
		end
		self.Mechanics:breakExternalJoints(partSet)
		self.Mechanics:ensureWeldedToRoot(rootPart, allParts, "PS1_GaugeNeedleWeld")
		local hinge = self.Mechanics:ensureOpenableHinge(rootPart, "Gauge3D_" .. roleName)
		if hinge then
			hinge.ActuatorType = Enum.ActuatorType.Servo
			hinge.AngularSpeed = tonumber(rootPart:GetAttribute(GaugeTags.Optional.AngularSpeedAttribute))
				or tonumber(cfg.AngularSpeed)
				or 20
			hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(GaugeTags.Optional.ServoTorqueAttribute))
				or tonumber(cfg.ServoMaxTorque)
				or 12000
			hinge.TargetAngle = 0
			rootPart.CFrame = closedCFrame
			for _, p in ipairs(allParts) do
				if p ~= rootPart and p:IsA("BasePart") and relativeOffsets[p] then
					p.CFrame = rootPart.CFrame * relativeOffsets[p]
				end
			end
			rootPart.AssemblyLinearVelocity = Vector3.zero
			rootPart.AssemblyAngularVelocity = Vector3.zero
			rootPart.Anchored = false
			table.insert(self.Items[roleName], {Part = rootPart, Hinge = hinge, CurrentAngle = nil})
		else
			rootPart.Anchored = false
		end
	end
end

function Needles3D:setup()
	for _, roleName in ipairs(ROLE_ORDER) do
		self:mapRole(roleName)
	end
end

function Needles3D:drive(dt)
	local cfg = GaugeConfig.GaugeNeedles3D or {}
	if cfg.Enabled == false then
		return
	end
	local speedValue = tonumber(self.State.Speed.Value) or 0
	if string.upper(tostring(cfg.SpeedUnit or "MPH")) == "KPH" then
		speedValue = speedValue * 1.60934
	end
	local rpmValue = tonumber(self.State.EngineRPM.Value) or 0
	local fuelValue = tonumber(self.State.FuelLevel.Value) or 0
	local tempValue = tonumber(self.State.EngineTemp.Value) or 0
	for roleName, list in pairs(self.Items) do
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

return Needles3D
