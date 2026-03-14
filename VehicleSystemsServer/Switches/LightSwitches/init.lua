local LightSwitches = {}
LightSwitches.__index = LightSwitches

local LightsConfig = require(script.Parent:WaitForChild("Config"))
local LightsTags = require(script.Parent:WaitForChild("Tags"))
local HeadlightSwitch = require(script.Parent:WaitForChild("HeadlightSwitch"))
local FogControl = require(script.Parent:WaitForChild("FogControl"))
local EmergencyControl = require(script.Parent:WaitForChild("EmergencyControl"))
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

local CHILD_CONTROLLERS = {HeadlightSwitch, FogControl, EmergencyControl}

function LightSwitches.getPluginInfo()
	local info = {
		Name = LightsTags.Name,
		Actions = {},
		Keybinds = {},
		InputBindings = {},
		StateValues = {},
		PowerActions = {},
		ClickInteractions = {},
	}
	for _, controller in ipairs(CHILD_CONTROLLERS) do
		local childInfo = controller.getPluginInfo(LightsConfig, LightsTags)
		for _, actionName in ipairs(childInfo.Actions or {}) do
			table.insert(info.Actions, actionName)
		end
		for actionName, keyCode in pairs(childInfo.Keybinds or {}) do
			info.Keybinds[actionName] = keyCode
		end
		for actionName, binding in pairs(childInfo.InputBindings or {}) do
			info.InputBindings[actionName] = binding
		end
		for stateName, spec in pairs(childInfo.StateValues or {}) do
			info.StateValues[stateName] = spec
		end
		for actionName, enabled in pairs(childInfo.PowerActions or {}) do
			info.PowerActions[actionName] = enabled
		end
		for _, interaction in ipairs(childInfo.ClickInteractions or {}) do
			table.insert(info.ClickInteractions, interaction)
		end
	end
	return info
end

function LightSwitches.create(context)
	local self = setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = LightsConfig,
		Tags = LightsTags,
		HeadlightSwitchItems = {},
		FogControlItems = {},
		EmergencyControlItems = {},
		HeadlightFlashPulseUntil = 0,
	}, LightSwitches)
	return self
end

function LightSwitches:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function LightSwitches:ensureMotor(rootPart, motorName, pivotAttachmentName)
	local existing = rootPart:FindFirstChild(motorName)
	if existing and existing:IsA("Motor6D") then
		return existing
	end

	local pivot = rootPart:FindFirstChild(pivotAttachmentName)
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

function LightSwitches:setupControlAssembly(rootTag, partTag, motorName, weldName, pivotAttachmentName)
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
		local motor = self:ensureMotor(rootPart, motorName, pivotAttachmentName)
		table.insert(items, {Part = rootPart, Motor = motor})
	end
	return items
end

function LightSwitches:resolveAxis(rootPart, axisAttribute, defaultAxis)
	local axisName = rootPart:GetAttribute(axisAttribute)
	if type(axisName) ~= "string" or axisName == "" then
		axisName = defaultAxis or "Z"
	end
	return axisVector(axisName)
end

function LightSwitches:resolveNumber(rootPart, attrName, defaultValue)
	local value = tonumber(rootPart:GetAttribute(attrName))
	if value == nil then
		value = tonumber(defaultValue) or 0
	end
	return value
end

function LightSwitches:applyBinaryItems(items, enabled, offDefault, onDefault, offAttr, onAttr, axisAttr, defaultAxis)
	for _, item in ipairs(items) do
		if item.Motor and item.Motor.Parent and item.Part and item.Part.Parent then
			local angleValue = enabled
				and self:resolveNumber(item.Part, onAttr, onDefault)
				or self:resolveNumber(item.Part, offAttr, offDefault)
			local axis = self:resolveAxis(item.Part, axisAttr, defaultAxis)
			item.Motor.Transform = CFrame.fromAxisAngle(axis, math.rad(angleValue))
		end
	end
end

function LightSwitches:applyAngleToItems(items, offDefault, offAttr, parkingAttr, lowAttr, highAttr, axisAttr, defaultAxis, mode)
	for _, item in ipairs(items) do
		if item.Motor and item.Motor.Parent and item.Part and item.Part.Parent then
			local angleValue = offDefault
			if mode == 1 then
				angleValue = self:resolveNumber(item.Part, parkingAttr, self.Config.HeadlightSwitch.ParkingAngle)
			elseif mode == 2 then
				angleValue = self:resolveNumber(item.Part, lowAttr, self.Config.HeadlightSwitch.LowAngle)
			elseif mode == 3 then
				angleValue = self:resolveNumber(item.Part, highAttr, self.Config.HeadlightSwitch.HighAngle)
			else
				angleValue = self:resolveNumber(item.Part, offAttr, self.Config.HeadlightSwitch.OffAngle)
			end
			local axis = self:resolveAxis(item.Part, axisAttr, defaultAxis)
			item.Motor.Transform = CFrame.fromAxisAngle(axis, math.rad(angleValue))
		end
	end
end

function LightSwitches:setup()
	for _, controller in ipairs(CHILD_CONTROLLERS) do
		controller.setup(self)
	end
	self:applyVisuals()
end

function LightSwitches:applyVisuals()
	HeadlightSwitch.apply(self)
	FogControl.apply(self)
	EmergencyControl.apply(self)
end

function LightSwitches:forceClosed()
	for _, controller in ipairs(CHILD_CONTROLLERS) do
		controller.forceClosed(self)
	end
	self:applyVisuals()
end

function LightSwitches:update(dt)
	for _, controller in ipairs(CHILD_CONTROLLERS) do
		if controller.update then
			controller.update(self, dt)
		end
	end
end

function LightSwitches:handleAction(action, payload)
	for _, controller in ipairs(CHILD_CONTROLLERS) do
		if controller.handleAction(self, action, payload) then
			self:applyVisuals()
			return true
		end
	end
	return false
end

return LightSwitches
