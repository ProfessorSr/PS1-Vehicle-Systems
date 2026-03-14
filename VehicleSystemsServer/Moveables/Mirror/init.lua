local Mirror = {}
Mirror.__index = Mirror

local MirrorConfig = require(script.Parent:WaitForChild("Config"))
local MirrorTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local function axisVector(axisName, defaultAxis)
	local axis = string.upper(tostring(axisName or defaultAxis or "Y"))
	if axis == "X" then
		return Vector3.new(1, 0, 0)
	elseif axis == "Z" then
		return Vector3.new(0, 0, 1)
	end
	return Vector3.new(0, 1, 0)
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

function Mirror.getPluginInfo()
	return {
		Name = MirrorTags.Name,
		Actions = {
			MirrorConfig.Actions.SelectMirrorLeft,
			MirrorConfig.Actions.SelectMirrorRight,
			MirrorConfig.Actions.AdjustMirrorUp,
			MirrorConfig.Actions.AdjustMirrorDown,
			MirrorConfig.Actions.AdjustMirrorLeft,
			MirrorConfig.Actions.AdjustMirrorRight,
			MirrorConfig.TowMirrors.Actions.ToggleTowMirrors,
		},
		StateValues = {
			MirrorSide = {ClassName = "StringValue", Default = MirrorConfig.DefaultSide},
			MirrorLeftYaw = {ClassName = "NumberValue", Default = 0},
			MirrorLeftPitch = {ClassName = "NumberValue", Default = 0},
			MirrorRightYaw = {ClassName = "NumberValue", Default = 0},
			MirrorRightPitch = {ClassName = "NumberValue", Default = 0},
			TowMirrorsExtended = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{Tag = MirrorTags.Click.SelectLeft, Role = "MirrorSelectLeft", Action = MirrorConfig.Actions.SelectMirrorLeft},
			{Tag = MirrorTags.Click.SelectRight, Role = "MirrorSelectRight", Action = MirrorConfig.Actions.SelectMirrorRight},
			{Tag = MirrorTags.Click.Up, Role = "MirrorUp", Action = MirrorConfig.Actions.AdjustMirrorUp},
			{Tag = MirrorTags.Click.Down, Role = "MirrorDown", Action = MirrorConfig.Actions.AdjustMirrorDown},
			{Tag = MirrorTags.Click.Left, Role = "MirrorLeft", Action = MirrorConfig.Actions.AdjustMirrorLeft},
			{Tag = MirrorTags.Click.Right, Role = "MirrorRight", Action = MirrorConfig.Actions.AdjustMirrorRight},
			{Tag = MirrorTags.Click.Tow, Role = "TowMirrors", Action = MirrorConfig.TowMirrors.Actions.ToggleTowMirrors},
		},
	}
end

function Mirror.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = MirrorConfig,
		Tags = MirrorTags,
		Assemblies = {},
		TowAssemblies = {},
	}, Mirror)
end

function Mirror:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function Mirror:ensureMotor(rootPart, motorName)
	local existing = rootPart:FindFirstChild(motorName)
	if existing and existing:IsA("Motor6D") then
		return existing
	end

	local pivot = rootPart:FindFirstChild(self.Tags.Optional.MotorPivot)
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

function Mirror:setupRole(roleName, roleTags)
	local roots = self:collectTaggedParts(roleTags.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(roleTags.Part, self.ResolveBasePart)
	local assemblies = {}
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_MirrorWeld_" .. roleName)
		local motor = self:ensureMotor(rootPart, "PS1_MirrorMotor_" .. roleName)
		table.insert(assemblies, {
			Part = rootPart,
			Motor = motor,
		})
	end
	self.Assemblies[roleName] = assemblies
end

function Mirror:setup()
	self:setupRole("Left", self.Tags.Roles.Left)
	self:setupRole("Right", self.Tags.Roles.Right)
	self:setupRole("TowLeft", self.Tags.Roles.TowLeft)
	self:setupRole("TowRight", self.Tags.Roles.TowRight)
	self:applyVisuals()
end

function Mirror:getYawAxis(part)
	return axisVector(part:GetAttribute(self.Tags.Optional.YawAxis), "Y")
end

function Mirror:getPitchAxis(part)
	return axisVector(part:GetAttribute(self.Tags.Optional.PitchAxis), "X")
end

function Mirror:applyRole(roleName)
	local yawState = tonumber(self.State["Mirror" .. roleName .. "Yaw"].Value) or 0
	local pitchState = tonumber(self.State["Mirror" .. roleName .. "Pitch"].Value) or 0
	for _, entry in ipairs(self.Assemblies[roleName] or {}) do
		if entry.Motor and entry.Part and entry.Motor.Parent and entry.Part.Parent then
			local yawAxis = self:getYawAxis(entry.Part)
			local pitchAxis = self:getPitchAxis(entry.Part)
			entry.Motor.Transform =
				CFrame.fromAxisAngle(yawAxis, math.rad(yawState)) *
				CFrame.fromAxisAngle(pitchAxis, math.rad(pitchState))
		end
	end
end

function Mirror:applyVisuals()
	self:applyRole("Left")
	self:applyRole("Right")
	local extended = self.State.TowMirrorsExtended and self.State.TowMirrorsExtended.Value == true
	local angle = extended and (tonumber(self.Config.TowMirrors.Max) or 30) or (tonumber(self.Config.TowMirrors.Min) or 0)
	for _, roleName in ipairs({"TowLeft", "TowRight"}) do
		for _, entry in ipairs(self.Assemblies[roleName] or {}) do
			if entry.Motor and entry.Part and entry.Motor.Parent and entry.Part.Parent then
				local yawAxis = self:getYawAxis(entry.Part)
				entry.Motor.Transform = CFrame.fromAxisAngle(yawAxis, math.rad(angle))
			end
		end
	end
end

function Mirror:clampYaw(value)
	return math.clamp(tonumber(value) or 0, tonumber(self.Config.Yaw.Min) or -20, tonumber(self.Config.Yaw.Max) or 20)
end

function Mirror:clampPitch(value)
	return math.clamp(tonumber(value) or 0, tonumber(self.Config.Pitch.Min) or -15, tonumber(self.Config.Pitch.Max) or 15)
end

function Mirror:getSelectedRole()
	return (self.State.MirrorSide.Value == "R") and "Right" or "Left"
end

function Mirror:adjustSelected(axisName, delta)
	local roleName = self:getSelectedRole()
	if axisName == "Yaw" then
		local stateValue = self.State["Mirror" .. roleName .. "Yaw"]
		stateValue.Value = self:clampYaw((tonumber(stateValue.Value) or 0) + delta)
	else
		local stateValue = self.State["Mirror" .. roleName .. "Pitch"]
		stateValue.Value = self:clampPitch((tonumber(stateValue.Value) or 0) + delta)
	end
	self:applyRole(roleName)
end

function Mirror:handleAction(action)
	if action == self.Config.Actions.SelectMirrorLeft then
		self.State.MirrorSide.Value = "L"
		return true
	elseif action == self.Config.Actions.SelectMirrorRight then
		self.State.MirrorSide.Value = "R"
		return true
	elseif action == self.Config.Actions.AdjustMirrorUp then
		self:adjustSelected("Pitch", self.Config.StepDegrees)
		return true
	elseif action == self.Config.Actions.AdjustMirrorDown then
		self:adjustSelected("Pitch", -self.Config.StepDegrees)
		return true
	elseif action == self.Config.Actions.AdjustMirrorLeft then
		self:adjustSelected("Yaw", -self.Config.StepDegrees)
		return true
	elseif action == self.Config.Actions.AdjustMirrorRight then
		self:adjustSelected("Yaw", self.Config.StepDegrees)
		return true
	elseif action == self.Config.TowMirrors.Actions.ToggleTowMirrors then
		self.State.TowMirrorsExtended.Value = not self.State.TowMirrorsExtended.Value
		self:applyVisuals()
		return true
	end
	return false
end

function Mirror.getConfig()
	return MirrorConfig
end

return Mirror
