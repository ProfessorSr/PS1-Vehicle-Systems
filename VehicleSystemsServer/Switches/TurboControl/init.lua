local TurboControl = {}
TurboControl.__index = TurboControl

local TurboControlConfig = require(script.Parent:WaitForChild("Config"))
local TurboControlTags = require(script.Parent:WaitForChild("Tags"))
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

function TurboControl.getPluginInfo()
	return {
		Name = TurboControlTags.Name,
		Actions = {
			TurboControlConfig.Actions.CycleTurboMode,
			TurboControlConfig.Actions.ToggleTurboOverboost,
		},
		Keybinds = TurboControlConfig.Keybinds,
		StateValues = TurboControlConfig.StateValues,
		ClickInteractions = {
			{Role = "TurboMode", Tag = TurboControlTags.Click.Mode, Action = TurboControlConfig.Actions.CycleTurboMode},
			{Role = "TurboOverboost", Tag = TurboControlTags.Click.Overboost, Action = TurboControlConfig.Actions.ToggleTurboOverboost},
		},
	}
end

function TurboControl.create(context)
	return setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = TurboControlConfig,
		Tags = TurboControlTags,
		ModeItems = {},
		OverboostItems = {},
	}, TurboControl)
end

function TurboControl:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function TurboControl:ensureMotor(rootPart, motorName)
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

function TurboControl:setupAssembly(rootTag, partTag, weldName, motorName)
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

function TurboControl:setup()
	self.State.TurboMode = self.EnsureValue("StringValue", "TurboMode", self.Config.StateValues.TurboMode.Default or "Normal")
	self.State.TurboOverboost = self.EnsureValue("BoolValue", "TurboOverboost", self.Config.StateValues.TurboOverboost.Default == true)
	self.ModeItems = self:setupAssembly(self.Tags.Required.ModeRoot, self.Tags.Required.ModePart, "PS1_TurboModeWeld", "PS1_TurboModeMotor")
	self.OverboostItems = self:setupAssembly(self.Tags.Required.OverboostRoot, self.Tags.Required.OverboostPart, "PS1_TurboOverboostWeld", "PS1_TurboOverboostMotor")
	self:applyVisuals()
end

function TurboControl:applyVisuals()
	local modeAngles = self.Config.ModeSwitch.Angles or {}
	local mode = tostring(self.State.TurboMode.Value)
	local modeAngle = tonumber(modeAngles[mode]) or 0
	for _, item in ipairs(self.ModeItems) do
		local axisName = item.Part:GetAttribute(self.Tags.Optional.ModeAxis)
		if type(axisName) ~= "string" or axisName == "" then
			axisName = self.Config.ModeSwitch.Axis
		end
		item.Motor.Transform = CFrame.fromAxisAngle(axisVector(axisName), math.rad(modeAngle))
	end
	local overboostOn = self.State.TurboOverboost.Value == true
	for _, item in ipairs(self.OverboostItems) do
		local offAngle = tonumber(item.Part:GetAttribute(self.Tags.Optional.OverboostOffAngle))
		local onAngle = tonumber(item.Part:GetAttribute(self.Tags.Optional.OverboostOnAngle))
		local axisName = item.Part:GetAttribute(self.Tags.Optional.OverboostAxis)
		if offAngle == nil then offAngle = tonumber(self.Config.OverboostSwitch.OffAngle) or 0 end
		if onAngle == nil then onAngle = tonumber(self.Config.OverboostSwitch.OnAngle) or 16 end
		if type(axisName) ~= "string" or axisName == "" then
			axisName = self.Config.OverboostSwitch.Axis
		end
		item.Motor.Transform = CFrame.fromAxisAngle(axisVector(axisName), math.rad(overboostOn and onAngle or offAngle))
	end
end

function TurboControl:forceClosed()
	self.State.TurboMode.Value = self.Config.StateValues.TurboMode.Default or "Normal"
	self.State.TurboOverboost.Value = false
	self:applyVisuals()
end

function TurboControl:update(dt)
end

function TurboControl:handleAction(action, payload, player)
	if action == self.Config.Actions.CycleTurboMode then
		local modes = self.Config.ModeSwitch.Modes or {"Eco", "Normal", "Sport"}
		local current = tostring(self.State.TurboMode.Value)
		local index = table.find(modes, current) or 1
		index += 1
		if index > #modes then
			index = 1
		end
		self.State.TurboMode.Value = modes[index]
		self:applyVisuals()
		return true
	elseif action == self.Config.Actions.ToggleTurboOverboost then
		self.State.TurboOverboost.Value = not self.State.TurboOverboost.Value
		self:applyVisuals()
		return true
	end
	return false
end

return TurboControl
