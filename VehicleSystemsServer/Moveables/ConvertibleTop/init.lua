local ConvertibleTop = {}
ConvertibleTop.__index = ConvertibleTop

local PluginConfig = require(script.Parent:WaitForChild("Config"))
local PluginTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

function ConvertibleTop.getPluginInfo()
	return {
		Name = PluginTags.Name,
		Actions = {PluginTags.Action},
		StateValues = {
			ConvertibleTop = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{
				Role = PluginTags.Role,
				Tag = PluginTags.Optional.ClickInteraction,
				FallbackTag = PluginTags.Required.Root,
			},
		},
		Keybinds = PluginConfig.Keybinds,
	}
end

function ConvertibleTop.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
	}, ConvertibleTop)
	self.State[PluginTags.Role] = self.EnsureValue("BoolValue", PluginTags.Role, false)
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

function ConvertibleTop:findHinge(part)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. PluginTags.Role)
	if byName and byName:IsA("HingeConstraint") then return byName end
	return nil
end

function ConvertibleTop:ensureHinge(rootPart)
	local existing = self:findHinge(rootPart)
	if existing then return existing end
	local pivot = rootPart:FindFirstChild(PluginTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector
	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. PluginTags.Role
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis
	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. PluginTags.Role
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis
	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. PluginTags.Role
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = rootPart
	return hinge
end

function ConvertibleTop:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then table.insert(out, part) end
	end
	return out
end

function ConvertibleTop:setup()
	local roots = self:collectTaggedParts(PluginTags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(PluginTags.Required.Part, self.ResolveBasePart)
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_" .. PluginTags.Role .. "Weld")
		local hinge = self:ensureHinge(rootPart)
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(PluginTags.Optional.OpenSpeedAttribute)) or tonumber(PluginConfig.OpenSpeed) or 3.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(PluginTags.Optional.OpenTorqueAttribute)) or tonumber(PluginConfig.OpenTorque) or 20000
		hinge.TargetAngle = 0
		rootPart:SetAttribute(PluginTags.Optional.OpenAngleAttribute, tonumber(rootPart:GetAttribute(PluginTags.Optional.OpenAngleAttribute)) or tonumber(PluginConfig.OpenAngle) or 0)
		table.insert(self.Items, {Part = rootPart, Hinge = hinge})
	end
end

function ConvertibleTop:setOpen(isOpen)
	for _, item in ipairs(self.Items) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local openAngle = tonumber(item.Part:GetAttribute(PluginTags.Optional.OpenAngleAttribute)) or tonumber(PluginConfig.OpenAngle) or 0
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function ConvertibleTop:toggle()
	self.State[PluginTags.Role].Value = not self.State[PluginTags.Role].Value
	return true
end

function ConvertibleTop:applyVisuals()
	self:setOpen(self.State[PluginTags.Role].Value)
end

function ConvertibleTop:forceClosed()
	self.State[PluginTags.Role].Value = false
	self:setOpen(false)
end

function ConvertibleTop:handleAction(action)
	if action ~= PluginTags.Action then return false end
	self:toggle()
	return true
end

function ConvertibleTop.getConfig()
	return PluginConfig
end

return ConvertibleTop
