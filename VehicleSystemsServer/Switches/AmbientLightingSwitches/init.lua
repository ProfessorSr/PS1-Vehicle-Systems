local AmbientLightingSwitches = {}
AmbientLightingSwitches.__index = AmbientLightingSwitches

local AmbientLightingSwitchesConfig = require(script.Parent:WaitForChild("Config"))
local AmbientLightingSwitchesTags = require(script.Parent:WaitForChild("Tags"))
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

function AmbientLightingSwitches.getPluginInfo()
	return {
		Name = AmbientLightingSwitchesTags.Name,
		Actions = {
			AmbientLightingSwitchesConfig.Actions.ToggleAmbientLighting,
		},
		Keybinds = AmbientLightingSwitchesConfig.Keybinds,
		StateValues = AmbientLightingSwitchesConfig.StateValues,
		ClickInteractions = {
			{
				Role = AmbientLightingSwitchesTags.Name,
				Tag = AmbientLightingSwitchesTags.Click.Switch,
				Action = AmbientLightingSwitchesConfig.Actions.ToggleAmbientLighting,
			},
		},
	}
end

function AmbientLightingSwitches.create(context)
	return setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = AmbientLightingSwitchesConfig,
		Tags = AmbientLightingSwitchesTags,
		Items = {},
	}, AmbientLightingSwitches)
end

function AmbientLightingSwitches:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function AmbientLightingSwitches:ensureMotor(rootPart)
	local existing = rootPart:FindFirstChild("PS1_AmbientLightingSwitchMotor")
	if existing and existing:IsA("Motor6D") then
		return existing
	end
	local pivot = rootPart:FindFirstChild(self.Tags.Optional.PivotAttachment)
	local pivotCFrame = (pivot and pivot:IsA("Attachment")) and pivot.WorldCFrame or rootPart.CFrame
	local motor = Instance.new("Motor6D")
	motor.Name = "PS1_AmbientLightingSwitchMotor"
	motor.Part0 = self.Seat
	motor.Part1 = rootPart
	motor.C0 = self.Seat.CFrame:ToObjectSpace(pivotCFrame)
	motor.C1 = rootPart.CFrame:ToObjectSpace(pivotCFrame)
	motor.Parent = rootPart
	return motor
end

function AmbientLightingSwitches:setup()
	self.State.AmbientLightingOn = self.EnsureValue("BoolValue", "AmbientLightingOn", self.Config.StateValues.AmbientLightingOn.Default == true)
	local roots = self:collectTaggedParts(self.Tags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(self.Tags.Required.Part, self.ResolveBasePart)
	self.Items = {}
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_AmbientLightingSwitchWeld")
		table.insert(self.Items, {Part = rootPart, Motor = self:ensureMotor(rootPart)})
	end
	self:applyVisuals()
end

function AmbientLightingSwitches:applyVisuals()
	local enabled = self.State.AmbientLightingOn and self.State.AmbientLightingOn.Value == true
	for _, item in ipairs(self.Items) do
		local part = item.Part
		local motor = item.Motor
		if part and part.Parent and motor and motor.Parent then
			local offAngle = tonumber(part:GetAttribute(self.Tags.Optional.OffAngleAttribute))
			local onAngle = tonumber(part:GetAttribute(self.Tags.Optional.OnAngleAttribute))
			local axisName = part:GetAttribute(self.Tags.Optional.AxisAttribute)
			if offAngle == nil then offAngle = tonumber(self.Config.Switch.OffAngle) or 0 end
			if onAngle == nil then onAngle = tonumber(self.Config.Switch.OnAngle) or 16 end
			if type(axisName) ~= "string" or axisName == "" then
				axisName = self.Config.Switch.Axis
			end
			local axis = axisVector(axisName)
			local angle = math.rad(enabled and onAngle or offAngle)
			motor.Transform = CFrame.fromAxisAngle(axis, angle)
		end
	end
end

function AmbientLightingSwitches:forceClosed()
	if self.State.AmbientLightingOn then
		self.State.AmbientLightingOn.Value = false
	end
	self:applyVisuals()
end

function AmbientLightingSwitches:update(dt)
end

function AmbientLightingSwitches:handleAction(action, payload, player)
	if action == self.Config.Actions.ToggleAmbientLighting then
		self.State.AmbientLightingOn.Value = not self.State.AmbientLightingOn.Value
		self:applyVisuals()
		return true
	end
	return false
end

return AmbientLightingSwitches
