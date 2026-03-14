local HVAC = {}
HVAC.__index = HVAC

local HVACConfig = require(script.Parent:WaitForChild("Config"))
local HVACTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local function axisVector(axisName)
	local axis = string.upper(tostring(axisName or "Z"))
	if axis == "X" then
		return Vector3.new(1, 0, 0)
	elseif axis == "Y" then
		return Vector3.new(0, 1, 0)
	end
	return Vector3.new(0, 0, 1)
end

local function breakExternalJoints(vehicleModel, partSet)
	JointUtils.breakExternalJoints(vehicleModel, partSet)
end

local function ensureWeldedToRoot(rootPart, parts, weldName)
	for _, part in ipairs(parts) do
		if part ~= rootPart then
			local already = false
			for _, child in ipairs(part:GetChildren()) do
				if child:IsA("WeldConstraint") and (child.Part0 == rootPart or child.Part1 == rootPart) then
					already = true
					break
				end
			end
			if not already then
				local weld = Instance.new("WeldConstraint")
				weld.Name = weldName
				weld.Part0 = rootPart
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

function HVAC.getPluginInfo()
	return {
		Name = HVACTags.Name,
		Actions = {
			HVACConfig.Actions.ToggleHVAC,
			HVACConfig.Actions.ToggleAC,
			HVACConfig.Actions.ToggleRecirculation,
			HVACConfig.Actions.CycleHVACFanLevel,
			HVACConfig.Actions.CycleHVACTemperature,
			HVACConfig.Actions.CycleHVACVentMode,
		},
		Keybinds = HVACConfig.Keybinds,
		StateValues = HVACConfig.StateValues,
		ClickInteractions = {
			{Role = "HVACPower", Tag = HVACTags.Click.Power, Action = HVACConfig.Actions.ToggleHVAC},
			{Role = "HVACAC", Tag = HVACTags.Click.AC, Action = HVACConfig.Actions.ToggleAC},
			{Role = "HVACRecirculation", Tag = HVACTags.Click.Recirculation, Action = HVACConfig.Actions.ToggleRecirculation},
			{Role = "HVACFan", Tag = HVACTags.Click.Fan, Action = HVACConfig.Actions.CycleHVACFanLevel},
			{Role = "HVACTemperature", Tag = HVACTags.Click.Temperature, Action = HVACConfig.Actions.CycleHVACTemperature},
			{Role = "HVACVent", Tag = HVACTags.Click.Vent, Action = HVACConfig.Actions.CycleHVACVentMode},
		},
	}
end

function HVAC.create(context)
	return setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = HVACConfig,
		Tags = HVACTags,
		PowerItems = {},
		ACItems = {},
		RecirculationItems = {},
		FanItems = {},
		TemperatureItems = {},
		VentItems = {},
	}, HVAC)
end

function HVAC:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function HVAC:ensureMotor(rootPart, motorName)
	local existing = rootPart:FindFirstChild(motorName)
	if existing and existing:IsA("Motor6D") then
		return existing
	end
	local pivot = rootPart:FindFirstChild(self.Tags.Optional.PivotAttachment)
	local pivotCFrame = (pivot and pivot:IsA("Attachment")) and pivot.WorldCFrame or rootPart.CFrame
	local motor = Instance.new("Motor6D")
	motor.Name = motorName
	motor.Part0 = self.Seat
	motor.Part1 = rootPart
	motor.C0 = self.Seat.CFrame:ToObjectSpace(pivotCFrame)
	motor.C1 = rootPart.CFrame:ToObjectSpace(pivotCFrame)
	motor.Parent = rootPart
	return motor
end

function HVAC:setupAssembly(rootTag, partTag, weldName, motorName)
	local roots = self:collectTaggedParts(rootTag, self.ResolveRootPart)
	local parts = self:collectTaggedParts(partTag, self.ResolveBasePart)
	local items = {}
	for _, rootPart in ipairs(roots) do
		local partSet = {[rootPart] = true}
		local allParts = {rootPart}
		for _, part in ipairs(parts) do
			if part ~= rootPart then
				partSet[part] = true
				table.insert(allParts, part)
			end
		end
		breakExternalJoints(self.VehicleModel, partSet)
		ensureWeldedToRoot(rootPart, allParts, weldName)
		table.insert(items, {Part = rootPart, Motor = self:ensureMotor(rootPart, motorName)})
	end
	return items
end

function HVAC:resolveNumber(part, attrName, defaultValue)
	local value = tonumber(part:GetAttribute(attrName))
	if value == nil then
		value = tonumber(defaultValue) or 0
	end
	return value
end

function HVAC:resolveAxis(part, attrName, defaultValue)
	local axisName = part:GetAttribute(attrName)
	if type(axisName) ~= "string" or axisName == "" then
		axisName = defaultValue or "Z"
	end
	return axisVector(axisName)
end

function HVAC:applyBinary(items, value, offAttr, onAttr, axisAttr, cfg, defaultAxis)
	for _, item in ipairs(items) do
		local angle = value and self:resolveNumber(item.Part, onAttr, cfg.OnAngle) or self:resolveNumber(item.Part, offAttr, cfg.OffAngle)
		local axis = self:resolveAxis(item.Part, axisAttr, cfg.Axis or defaultAxis)
		item.Motor.Transform = CFrame.fromAxisAngle(axis, math.rad(angle))
	end
end

function HVAC:applyRange(items, value, maxValue, minAngle, maxAngle, axisAttr, cfg)
	local alpha = maxValue <= 0 and 0 or math.clamp(value / maxValue, 0, 1)
	local angle = minAngle + (maxAngle - minAngle) * alpha
	for _, item in ipairs(items) do
		local axis = self:resolveAxis(item.Part, axisAttr, cfg.Axis)
		item.Motor.Transform = CFrame.fromAxisAngle(axis, math.rad(angle))
	end
end

function HVAC:setup()
	self.State.HVACOn = self.EnsureValue("BoolValue", "HVACOn", self.Config.StateValues.HVACOn.Default == true)
	self.State.ACOn = self.EnsureValue("BoolValue", "ACOn", self.Config.StateValues.ACOn.Default == true)
	self.State.RecirculationOn = self.EnsureValue("BoolValue", "RecirculationOn", self.Config.StateValues.RecirculationOn.Default == true)
	self.State.HVACFanLevel = self.EnsureValue("IntValue", "HVACFanLevel", self.Config.StateValues.HVACFanLevel.Default or 0)
	self.State.HVACTemperatureLevel = self.EnsureValue("IntValue", "HVACTemperatureLevel", self.Config.StateValues.HVACTemperatureLevel.Default or 2)
	self.State.HVACVentMode = self.EnsureValue("StringValue", "HVACVentMode", self.Config.StateValues.HVACVentMode.Default or "Face")
	self.PowerItems = self:setupAssembly(self.Tags.Required.PowerRoot, self.Tags.Required.PowerPart, "PS1_HVACPowerWeld", "PS1_HVACPowerMotor")
	self.ACItems = self:setupAssembly(self.Tags.Required.ACRoot, self.Tags.Required.ACPart, "PS1_HVACACWeld", "PS1_HVACACMotor")
	self.RecirculationItems = self:setupAssembly(self.Tags.Required.RecirculationRoot, self.Tags.Required.RecirculationPart, "PS1_HVACRecircWeld", "PS1_HVACRecircMotor")
	self.FanItems = self:setupAssembly(self.Tags.Required.FanRoot, self.Tags.Required.FanPart, "PS1_HVACFanWeld", "PS1_HVACFanMotor")
	self.TemperatureItems = self:setupAssembly(self.Tags.Required.TemperatureRoot, self.Tags.Required.TemperaturePart, "PS1_HVACTempWeld", "PS1_HVACTempMotor")
	self.VentItems = self:setupAssembly(self.Tags.Required.VentRoot, self.Tags.Required.VentPart, "PS1_HVACVentWeld", "PS1_HVACVentMotor")
	self:applyVisuals()
end

function HVAC:applyVisuals()
	self:applyBinary(self.PowerItems, self.State.HVACOn.Value, self.Tags.Optional.PowerOffAngle, self.Tags.Optional.PowerOnAngle, self.Tags.Optional.PowerAxis, self.Config.PowerButton)
	self:applyBinary(self.ACItems, self.State.ACOn.Value, self.Tags.Optional.ACOffAngle, self.Tags.Optional.ACOnAngle, self.Tags.Optional.ACAxis, self.Config.ACButton)
	self:applyBinary(self.RecirculationItems, self.State.RecirculationOn.Value, self.Tags.Optional.RecircOffAngle, self.Tags.Optional.RecircOnAngle, self.Tags.Optional.RecircAxis, self.Config.RecirculationButton)
	self:applyRange(self.FanItems, self.State.HVACFanLevel.Value, self.Config.FanKnob.MaxLevel, self.Config.FanKnob.MinAngle, self.Config.FanKnob.MaxAngle, self.Tags.Optional.FanAxis, self.Config.FanKnob)
	self:applyRange(self.TemperatureItems, self.State.HVACTemperatureLevel.Value, self.Config.TemperatureKnob.MaxLevel, self.Config.TemperatureKnob.MinAngle, self.Config.TemperatureKnob.MaxAngle, self.Tags.Optional.TemperatureAxis, self.Config.TemperatureKnob)
	local ventAngle = tonumber((self.Config.VentKnob.Angles or {})[self.State.HVACVentMode.Value]) or 0
	for _, item in ipairs(self.VentItems) do
		local axis = self:resolveAxis(item.Part, self.Tags.Optional.VentAxis, self.Config.VentKnob.Axis)
		item.Motor.Transform = CFrame.fromAxisAngle(axis, math.rad(ventAngle))
	end
end

function HVAC:forceClosed()
	self.State.HVACOn.Value = false
	self.State.ACOn.Value = false
	self.State.RecirculationOn.Value = false
	self.State.HVACFanLevel.Value = 0
	self.State.HVACTemperatureLevel.Value = self.Config.StateValues.HVACTemperatureLevel.Default or 2
	self.State.HVACVentMode.Value = self.Config.StateValues.HVACVentMode.Default or "Face"
	self:applyVisuals()
end

function HVAC:update(dt)
end

function HVAC:handleAction(action, payload, player)
	local handled = true
	if action == self.Config.Actions.ToggleHVAC then
		self.State.HVACOn.Value = not self.State.HVACOn.Value
	elseif action == self.Config.Actions.ToggleAC then
		self.State.ACOn.Value = not self.State.ACOn.Value
	elseif action == self.Config.Actions.ToggleRecirculation then
		self.State.RecirculationOn.Value = not self.State.RecirculationOn.Value
	elseif action == self.Config.Actions.CycleHVACFanLevel then
		local maxLevel = tonumber(self.Config.FanKnob.MaxLevel) or 4
		self.State.HVACFanLevel.Value = (self.State.HVACFanLevel.Value + 1) % (maxLevel + 1)
	elseif action == self.Config.Actions.CycleHVACTemperature then
		local maxLevel = tonumber(self.Config.TemperatureKnob.MaxLevel) or 4
		self.State.HVACTemperatureLevel.Value = (self.State.HVACTemperatureLevel.Value + 1) % (maxLevel + 1)
	elseif action == self.Config.Actions.CycleHVACVentMode then
		local modes = self.Config.VentKnob.Modes or {"Face", "Feet", "Defrost"}
		local current = self.State.HVACVentMode.Value
		local index = table.find(modes, current) or 1
		index += 1
		if index > #modes then
			index = 1
		end
		self.State.HVACVentMode.Value = modes[index]
	else
		handled = false
	end
	if handled then
		self:applyVisuals()
		return true
	end
	return false
end

return HVAC
