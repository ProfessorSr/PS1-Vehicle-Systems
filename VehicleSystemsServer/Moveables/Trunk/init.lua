local Trunk = {}
Trunk.__index = Trunk

local TrunkConfig = require(script.Parent:WaitForChild("Config"))
local TrunkTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

function Trunk.getPluginInfo()
	return {
		Name = TrunkTags.Name,
		Actions = {TrunkTags.Action},
		StateValues = {
			Trunk = {ClassName = "BoolValue", Default = false},
			[TrunkTags.PulseState] = {ClassName = "IntValue", Default = 0},
		},
		ClickInteractions = {
			{
				Role = TrunkTags.Role,
				Tag = TrunkTags.Optional.ClickInteraction,
				FallbackTag = TrunkTags.Required.Root,
			},
		},
		Keybinds = TrunkConfig.Keybinds,
		Sounds = TrunkConfig.Sounds,
		ClientAudio = TrunkConfig.ClientAudio,
	}
end

function Trunk.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
	}, Trunk)
	self.State.Trunk = self.EnsureValue("BoolValue", TrunkTags.Role, false)
	self.State[TrunkTags.PulseState] = self.EnsureValue("IntValue", TrunkTags.PulseState, 0)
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
				weld.Name = "PS1_TrunkWeld"
				weld.Part0 = rootPart
				weld.Part1 = part
				weld.Parent = part
			end
		end
	end
end

function Trunk:findHinge(part)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. TrunkTags.Role)
	if byName and byName:IsA("HingeConstraint") then
		return byName
	end
	return nil
end

function Trunk:ensureHinge(rootPart)
	local existing = self:findHinge(rootPart)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild(TrunkTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector

	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. TrunkTags.Role
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis

	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. TrunkTags.Role
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. TrunkTags.Role
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = rootPart
	return hinge
end

function Trunk:collectTaggedParts(tagName, resolveFn)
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

function Trunk:setup()
	local roots = self:collectTaggedParts(TrunkTags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(TrunkTags.Required.Part, self.ResolveBasePart)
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
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(TrunkTags.Optional.OpenSpeedAttribute)) or tonumber(TrunkConfig.OpenSpeed) or 3.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(TrunkTags.Optional.OpenTorqueAttribute)) or tonumber(TrunkConfig.OpenTorque) or 20000
		hinge.TargetAngle = 0
		rootPart:SetAttribute(TrunkTags.Optional.OpenAngleAttribute, tonumber(rootPart:GetAttribute(TrunkTags.Optional.OpenAngleAttribute)) or tonumber(TrunkConfig.OpenAngle) or -60)
		table.insert(self.Items, {
			Part = rootPart,
			Hinge = hinge,
		})
	end
end

function Trunk:setOpen(isOpen)
	for _, item in ipairs(self.Items) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local openAngle = tonumber(item.Part:GetAttribute(TrunkTags.Optional.OpenAngleAttribute)) or tonumber(TrunkConfig.OpenAngle) or -60
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function Trunk:toggle()
	self.State.Trunk.Value = not self.State.Trunk.Value
	if self.State.Trunk.Value then
		self.State[TrunkTags.PulseState].Value = (self.State[TrunkTags.PulseState].Value + 1) % 1000000
	end
	return true
end

function Trunk:applyVisuals()
	self:setOpen(self.State.Trunk.Value)
end

function Trunk:forceClosed()
	self.State.Trunk.Value = false
	self:setOpen(false)
end

function Trunk:handleAction(action)
	if action ~= TrunkTags.Action then
		return false
	end
	self:toggle()
	return true
end

return Trunk
