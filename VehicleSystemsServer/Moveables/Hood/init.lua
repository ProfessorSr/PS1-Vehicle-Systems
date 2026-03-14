local Hood = {}
Hood.__index = Hood

local HoodConfig = require(script.Parent:WaitForChild("Config"))
local HoodTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

function Hood.getPluginInfo()
	return {
		Name = HoodTags.Name,
		Actions = {HoodTags.Action},
		StateValues = {
			Hood = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{
				Role = HoodTags.Role,
				Tag = HoodTags.Optional.ClickInteraction,
				FallbackTag = HoodTags.Required.Root,
			},
		},
		Keybinds = HoodConfig.Keybinds,
		Sounds = HoodConfig.Sounds,
		ClientAudio = HoodConfig.ClientAudio,
	}
end

function Hood.create(context)
	local self = setmetatable({
		State = context.State,
		StateFolder = context.StateFolder,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
	}, Hood)
	self.State.Hood = self.EnsureValue("BoolValue", HoodTags.Role, false)
	return self
end

local function breakExternalJoints(vehicleModel, partSet)
	JointUtils.breakExternalJoints(vehicleModel, partSet)
end

local function ensureWeldedToRoot(rootPart, parts)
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
				weld.Name = "PS1_HoodWeld"
				weld.Part0 = rootPart
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

function Hood:findHinge(part)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. HoodTags.Role)
	if byName and byName:IsA("HingeConstraint") then
		return byName
	end
	return nil
end

function Hood:ensureHinge(rootPart)
	local existing = self:findHinge(rootPart)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild(HoodTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector

	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. HoodTags.Role
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis

	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. HoodTags.Role
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. HoodTags.Role
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = rootPart
	return hinge
end

function Hood:collectTaggedParts(tagName, resolveFn)
	local out = {}
	if type(tagName) ~= "string" or tagName == "" then
		return out
	end
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function Hood:setup()
	local roots = self:collectTaggedParts(HoodTags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(HoodTags.Required.Part, self.ResolveBasePart)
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
		ensureWeldedToRoot(rootPart, allParts)
		local hinge = self:ensureHinge(rootPart)
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(HoodTags.Optional.OpenSpeedAttribute)) or tonumber(HoodConfig.OpenSpeed) or 3.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(HoodTags.Optional.OpenTorqueAttribute)) or tonumber(HoodConfig.OpenTorque) or 20000
		hinge.TargetAngle = 0
		rootPart:SetAttribute(HoodTags.Optional.OpenAngleAttribute, tonumber(rootPart:GetAttribute(HoodTags.Optional.OpenAngleAttribute)) or tonumber(HoodConfig.OpenAngle) or 55)
		table.insert(self.Items, {
			Part = rootPart,
			Hinge = hinge,
		})
	end
end

function Hood:setOpen(isOpen)
	for _, item in ipairs(self.Items) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local openAngle = tonumber(item.Part:GetAttribute(HoodTags.Optional.OpenAngleAttribute)) or tonumber(HoodConfig.OpenAngle) or 55
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function Hood:toggle()
	self.State.Hood.Value = not self.State.Hood.Value
	return true
end

function Hood:applyVisuals()
	self:setOpen(self.State.Hood.Value)
end

function Hood:forceClosed()
	self.State.Hood.Value = false
	self:setOpen(false)
end

function Hood:handleAction(action)
	if action ~= HoodTags.Action then
		return false
	end
	self:toggle()
	return true
end

return Hood
