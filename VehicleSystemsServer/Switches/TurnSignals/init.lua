local TurnSignals = {}
TurnSignals.__index = TurnSignals

local TurnSignalConfig = require(script.Parent:WaitForChild("Config"))
local TurnSignalTags = require(script.Parent:WaitForChild("Tags"))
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

function TurnSignals.getPluginInfo()
	return {
		Name = TurnSignalTags.Name,
		Actions = {"ToggleLeftSignal", "ToggleRightSignal", "ToggleHazards"},
		Keybinds = TurnSignalConfig.Keybinds,
		PowerActions = TurnSignalConfig.PowerActions,
		StateValues = TurnSignalConfig.StateValues,
	}
end

function TurnSignals.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		HandleItems = {},
	}, TurnSignals)
	return self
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

function TurnSignals:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function TurnSignals:getAngles(rootPart)
	local handleCfg = TurnSignalConfig.Handle or {}
	local neutralAngle = tonumber(rootPart:GetAttribute(TurnSignalTags.Optional.NeutralAngleAttribute))
	local leftAngle = tonumber(rootPart:GetAttribute(TurnSignalTags.Optional.LeftAngleAttribute))
	local rightAngle = tonumber(rootPart:GetAttribute(TurnSignalTags.Optional.RightAngleAttribute))
	if neutralAngle == nil then
		neutralAngle = tonumber(handleCfg.NeutralAngle) or 0
	end
	if leftAngle == nil then
		leftAngle = tonumber(handleCfg.LeftAngle) or -18
	end
	if rightAngle == nil then
		rightAngle = tonumber(handleCfg.RightAngle) or 18
	end
	return neutralAngle, leftAngle, rightAngle
end

function TurnSignals:getAxis(rootPart)
	local axisName = rootPart:GetAttribute(TurnSignalTags.Optional.AxisAttribute)
	if type(axisName) ~= "string" or axisName == "" then
		axisName = (TurnSignalConfig.Handle and TurnSignalConfig.Handle.Axis) or "Z"
	end
	return axisVector(axisName)
end

function TurnSignals:getTargetAngle(rootPart)
	local neutralAngle, leftAngle, rightAngle = self:getAngles(rootPart)
	local stateText = tostring((self.State.TurnSignalState and self.State.TurnSignalState.Value) or "Neutral")
	if self.State.Hazard and self.State.Hazard.Value then
		return neutralAngle
	end
	if stateText == "Left" then
		return leftAngle
	elseif stateText == "Right" then
		return rightAngle
	end
	return neutralAngle
end

function TurnSignals:ensureMotor(rootPart)
	local existing = rootPart:FindFirstChild("PS1_TurnSignalMotor")
	if existing and existing:IsA("Motor6D") then
		return existing
	end

	local pivot = rootPart:FindFirstChild(TurnSignalTags.Optional.PivotAttachment)
	local pivotCFrame = (pivot and pivot:IsA("Attachment")) and pivot.WorldCFrame or rootPart.CFrame

	local motor = Instance.new("Motor6D")
	motor.Name = "PS1_TurnSignalMotor"
	motor.Part0 = self.Seat
	motor.Part1 = rootPart
	motor.C0 = self.Seat.CFrame:ToObjectSpace(pivotCFrame)
	motor.C1 = rootPart.CFrame:ToObjectSpace(pivotCFrame)
	motor.Parent = rootPart
	return motor
end

function TurnSignals:setupHandle()
	local roots = self:collectTaggedParts(TurnSignalTags.Handle.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(TurnSignalTags.Handle.Part, self.ResolveBasePart)
	self.HandleItems = {}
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_TurnSignalHandleWeld")
		local motor = self:ensureMotor(rootPart)
		table.insert(self.HandleItems, {
			Part = rootPart,
			Motor = motor,
		})
	end
end

function TurnSignals:syncBooleansFromState()
	local stateText = tostring((self.State.TurnSignalState and self.State.TurnSignalState.Value) or "Neutral")
	local hazardOn = (self.State.Hazard and self.State.Hazard.Value) == true
	if self.State.SignalLeft then
		self.State.SignalLeft.Value = (not hazardOn) and (stateText == "Left")
	end
	if self.State.SignalRight then
		self.State.SignalRight.Value = (not hazardOn) and (stateText == "Right")
	end
end

function TurnSignals:setup()
	self.State.TurnSignalState.Value = "Neutral"
	if self.State.Hazard then
		self.State.Hazard.Value = false
	end
	self:syncBooleansFromState()
	self:setupHandle()
	self:applyVisuals()
end

function TurnSignals:applyVisuals()
	for _, item in ipairs(self.HandleItems) do
		if item.Motor and item.Motor.Parent and item.Part and item.Part.Parent then
			local axis = self:getAxis(item.Part)
			local angle = math.rad(self:getTargetAngle(item.Part))
			item.Motor.Transform = CFrame.fromAxisAngle(axis, angle)
		end
	end
end

function TurnSignals:forceClosed()
	self.State.TurnSignalState.Value = "Neutral"
	if self.State.Hazard then
		self.State.Hazard.Value = false
	end
	self:syncBooleansFromState()
	self:applyVisuals()
end

function TurnSignals:toggleLeft()
	local current = tostring(self.State.TurnSignalState.Value)
	self.State.Hazard.Value = false
	if current == "Left" then
		self.State.TurnSignalState.Value = "Neutral"
	else
		self.State.TurnSignalState.Value = "Left"
	end
	self:syncBooleansFromState()
	self:applyVisuals()
end

function TurnSignals:toggleRight()
	local current = tostring(self.State.TurnSignalState.Value)
	self.State.Hazard.Value = false
	if current == "Right" then
		self.State.TurnSignalState.Value = "Neutral"
	else
		self.State.TurnSignalState.Value = "Right"
	end
	self:syncBooleansFromState()
	self:applyVisuals()
end

function TurnSignals:toggleHazards()
	self.State.Hazard.Value = not self.State.Hazard.Value
	self.State.TurnSignalState.Value = "Neutral"
	self:syncBooleansFromState()
	self:applyVisuals()
end

function TurnSignals:handleAction(action)
	if action == "ToggleLeftSignal" then
		self:toggleLeft()
		return true
	elseif action == "ToggleRightSignal" then
		self:toggleRight()
		return true
	elseif action == "ToggleHazards" then
		self:toggleHazards()
		return true
	end
	return false
end

return TurnSignals
