local TowHitch = {}
TowHitch.__index = TowHitch

local TowHitchConfig = require(script.Parent:WaitForChild("Config"))
local TowHitchTags = require(script.Parent:WaitForChild("Tags"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local function breakExternalJoints(vehicleModel, partSet)
	JointUtils.breakExternalJoints(vehicleModel, partSet)
end

local function ensureWeldedToRoot(rootPart, parts, weldName)
	for _, part in ipairs(parts) do
		if part ~= rootPart then
			local weld = Instance.new("WeldConstraint")
			weld.Name = weldName
			weld.Part0 = rootPart
			weld.Part1 = part
			weld.Parent = part
		end
	end
end

function TowHitch.getPluginInfo()
	return {
		Name = TowHitchTags.Name,
		Actions = {TowHitchConfig.Actions.ToggleTowHitch},
		Keybinds = TowHitchConfig.Keybinds,
		StateValues = {
			TowHitch = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{Role = TowHitchTags.Role, Tag = TowHitchTags.Optional.ClickInteraction, Action = TowHitchConfig.Actions.ToggleTowHitch, FallbackTag = TowHitchTags.Required.Root},
		},
	}
end

function TowHitch.create(context)
	local partAccess = PartAccess.new(context.CollectionService, context.VehicleModel)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = function(tagName)
			return partAccess:taggedInstances(tagName)
		end,
		ResolveBasePart = function(inst)
			return PartAccess.resolveBasePart(inst)
		end,
		ResolveRootPart = function(inst)
			return PartAccess.resolveRootPart(inst)
		end,
		Items = {},
		Config = TowHitchConfig,
		Tags = TowHitchTags,
	}, TowHitch)
end

function TowHitch:setup()
	local roots, parts = {}, {}
	for _, inst in ipairs(self.TaggedInstances(self.Tags.Required.Root)) do
		local part = self.ResolveRootPart(inst)
		if part and part ~= self.Seat then table.insert(roots, part) end
	end
	for _, inst in ipairs(self.TaggedInstances(self.Tags.Required.Part)) do
		local part = self.ResolveBasePart(inst)
		if part and part ~= self.Seat then table.insert(parts, part) end
	end
	for _, rootPart in ipairs(roots) do
		local partSet, allParts = {[rootPart] = true}, {rootPart}
		for _, part in ipairs(parts) do
			if part ~= rootPart then
				partSet[part] = true
				table.insert(allParts, part)
			end
		end
		breakExternalJoints(self.VehicleModel, partSet)
		ensureWeldedToRoot(rootPart, allParts, "PS1_TowHitchWeld")
		local pivot = rootPart:FindFirstChild(self.Tags.Optional.HingePivotAttachment)
		local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
		local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector
		local a0 = Instance.new("Attachment")
		a0.Name = "PS1_HingeAnchor_TowHitch"
		a0.Parent = self.Seat
		a0.WorldPosition = pivotPos
		a0.WorldAxis = pivotAxis
		local a1 = Instance.new("Attachment")
		a1.Name = "PS1_HingeRoot_TowHitch"
		a1.Parent = rootPart
		a1.WorldPosition = pivotPos
		a1.WorldAxis = pivotAxis
		local hinge = Instance.new("HingeConstraint")
		hinge.Name = "PS1_AutoHinge_TowHitch"
		hinge.Attachment0 = a0
		hinge.Attachment1 = a1
		hinge.ActuatorType = Enum.ActuatorType.Servo
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(self.Tags.Optional.OpenSpeedAttribute)) or self.Config.OpenSpeed
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(self.Tags.Optional.OpenTorqueAttribute)) or self.Config.OpenTorque
		hinge.Parent = rootPart
		table.insert(self.Items, {Part = rootPart, Hinge = hinge})
	end
	self:applyVisuals()
end

function TowHitch:applyVisuals()
	local isOpen = self.State.TowHitch.Value == true
	for _, item in ipairs(self.Items) do
		local angle = tonumber(item.Part:GetAttribute(self.Tags.Optional.OpenAngleAttribute)) or self.Config.OpenAngle
		item.Hinge.TargetAngle = isOpen and angle or 0
	end
end

function TowHitch:forceClosed()
	self.State.TowHitch.Value = false
	self:applyVisuals()
end

function TowHitch:handleAction(action)
	if action == self.Config.Actions.ToggleTowHitch then
		self.State.TowHitch.Value = not self.State.TowHitch.Value
		self:applyVisuals()
		return true
	end
	return false
end

return TowHitch
