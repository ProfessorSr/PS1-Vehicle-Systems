local Popups = {}
Popups.__index = Popups

local PopupConfig = require(script.Parent:WaitForChild("Config"))
local PopupTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local ROLE_ORDER = {"PopupLeft", "PopupRight"}

function Popups.getPluginInfo()
	return {
		Name = PopupTags.Name,
		Actions = {PopupTags.Action},
		StateValues = {
			Popups = {ClassName = "BoolValue", Default = false},
		},
		ClickInteractions = {
			{
				Role = PopupTags.Name,
				Tag = PopupTags.Optional.ClickInteraction,
				FallbackTag = PopupTags.Roles.PopupLeft.Root,
			},
		},
		Keybinds = PopupConfig.Keybinds,
		PowerActions = PopupConfig.PowerActions,
	}
end

function Popups.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
	}, Popups)
	self.State.Popups = self.EnsureValue("BoolValue", PopupTags.Name, false)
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

function Popups:findHinge(part, roleName)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. roleName)
	if byName and byName:IsA("HingeConstraint") then
		return byName
	end
	return nil
end

function Popups:ensureHinge(rootPart, roleName)
	local existing = self:findHinge(rootPart, roleName)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild(PopupTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or rootPart.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or rootPart.CFrame.UpVector

	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. roleName
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis

	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. roleName
	a1.Parent = rootPart
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. roleName
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = rootPart
	return hinge
end

function Popups:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function Popups:setupRole(roleName)
	local roleTags = PopupTags.Roles[roleName]
	local roots = self:collectTaggedParts(roleTags.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(roleTags.Part, self.ResolveBasePart)
	self.Items[roleName] = {}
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_" .. roleName .. "Weld")
		local hinge = self:ensureHinge(rootPart, roleName)
		local roleConfig = PopupConfig.Openables[roleName] or {}
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(PopupTags.Optional.OpenSpeedAttribute)) or tonumber(roleConfig.OpenSpeed) or 3.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(PopupTags.Optional.OpenTorqueAttribute)) or tonumber(roleConfig.OpenTorque) or 20000
		hinge.TargetAngle = 0
		rootPart:SetAttribute(PopupTags.Optional.OpenAngleAttribute, tonumber(rootPart:GetAttribute(PopupTags.Optional.OpenAngleAttribute)) or tonumber(roleConfig.OpenAngle) or 0)
		table.insert(self.Items[roleName], {
			Part = rootPart,
			Hinge = hinge,
		})
	end
end

function Popups:setup()
	for _, roleName in ipairs(ROLE_ORDER) do
		self:setupRole(roleName)
	end
end

function Popups:setRoleOpen(roleName, isOpen)
	local roleConfig = PopupConfig.Openables[roleName] or {}
	for _, item in ipairs(self.Items[roleName] or {}) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local openAngle = tonumber(item.Part:GetAttribute(PopupTags.Optional.OpenAngleAttribute)) or tonumber(roleConfig.OpenAngle) or 0
			item.Hinge.TargetAngle = isOpen and openAngle or 0
		end
	end
end

function Popups:getTargetState()
	if PopupConfig.AutoOnHeadlights == true then
		local mode = tonumber(self.State.HeadlightMode and self.State.HeadlightMode.Value) or 0
		return mode > 0
	end
	return self.State.Popups.Value
end

function Popups:toggle()
	self.State.Popups.Value = not self.State.Popups.Value
	return true
end

function Popups:applyVisuals()
	local target = self:getTargetState()
	for _, roleName in ipairs(ROLE_ORDER) do
		self:setRoleOpen(roleName, target)
	end
end

function Popups:forceClosed()
	self.State.Popups.Value = false
	for _, roleName in ipairs(ROLE_ORDER) do
		self:setRoleOpen(roleName, false)
	end
end

function Popups:handleAction(action)
	if action ~= PopupTags.Action then
		return false
	end
	self:toggle()
	return true
end

return Popups
