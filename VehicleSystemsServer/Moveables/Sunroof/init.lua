local Sunroof = {}
Sunroof.__index = Sunroof

local SunroofConfig = require(script.Parent:WaitForChild("Config"))
local SunroofTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

function Sunroof.getPluginInfo()
	return {
		Name = SunroofTags.Name,
		Actions = {SunroofTags.Action},
		StateValues = {
			Sunroof = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{
				Role = SunroofTags.Role,
				Tag = SunroofTags.Optional.ClickInteraction,
				FallbackTag = SunroofTags.Required.Root,
			},
		},
		Keybinds = SunroofConfig.Keybinds,
	}
end

function Sunroof.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = SunroofConfig,
		Tags = SunroofTags,
		Items = {},
	}, Sunroof)
	self.State[SunroofTags.Role] = self.EnsureValue("BoolValue", SunroofTags.Role, false)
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

function Sunroof:findHinge(part)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. SunroofTags.Role)
	if byName and byName:IsA("HingeConstraint") then return byName end
	return nil
end

function Sunroof:ensureHinge(rootPart)
	local existing = self:findHinge(rootPart)
	if existing then return existing end
	local pivot = rootPart:FindFirstChild(SunroofTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector
	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. SunroofTags.Role
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis
	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. SunroofTags.Role
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis
	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. SunroofTags.Role
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = rootPart
	return hinge
end

function Sunroof:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then table.insert(out, part) end
	end
	return out
end

function Sunroof:setup()
	local roots = self:collectTaggedParts(SunroofTags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(SunroofTags.Required.Part, self.ResolveBasePart)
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_" .. SunroofTags.Role .. "Weld")
		local hinge = self:ensureHinge(rootPart)
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(SunroofTags.Optional.OpenSpeedAttribute)) or tonumber(SunroofConfig.OpenSpeed) or 2.8
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(SunroofTags.Optional.OpenTorqueAttribute)) or tonumber(SunroofConfig.OpenTorque) or 15000
		hinge.TargetAngle = 0
		rootPart:SetAttribute(SunroofTags.Optional.OpenAngleAttribute, tonumber(rootPart:GetAttribute(SunroofTags.Optional.OpenAngleAttribute)) or tonumber(SunroofConfig.OpenAngle) or -35)
		table.insert(self.Items, {Part = rootPart, Hinge = hinge})
	end
end

function Sunroof:setOpen(isOpen)
	for _, item in ipairs(self.Items) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local openAngle = tonumber(item.Part:GetAttribute(SunroofTags.Optional.OpenAngleAttribute)) or tonumber(SunroofConfig.OpenAngle) or -35
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function Sunroof:toggle()
	self.State[SunroofTags.Role].Value = not self.State[SunroofTags.Role].Value
	return true
end

function Sunroof:applyVisuals()
	self:setOpen(self.State[SunroofTags.Role].Value)
end

function Sunroof:forceClosed()
	self.State[SunroofTags.Role].Value = false
	self:setOpen(false)
end

function Sunroof:update(dt)
end

function Sunroof:handleAction(action, payload)
	if action ~= SunroofTags.Action then return false end
	self:toggle()
	return true
end

function Sunroof.getConfig()
	return SunroofConfig
end

return Sunroof
