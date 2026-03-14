local Wipers = {}
Wipers.__index = Wipers

local WiperConfig = require(script.Parent:WaitForChild("Config"))
local WiperTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local ROLE_ORDER = {
	"WiperLeft",
	"WiperRight",
	"RearWiper",
	"HeadlightWiperLeft",
	"HeadlightWiperRight",
}

local ACTION_ORDER = {
	"ToggleWipers",
	"ToggleRearWiper",
	"ToggleHeadlightWipers",
}

function Wipers.getPluginInfo()
	local clickInteractions = {}
	for actionName, actionTags in pairs(WiperTags.Actions) do
		local roles = WiperConfig.Actions[actionName] or {}
		local fallbackRole = roles[1]
		local fallbackTag = fallbackRole and WiperTags.Roles[fallbackRole] and WiperTags.Roles[fallbackRole].Root or nil
		if actionTags.ClickInteraction then
			table.insert(clickInteractions, {
				Role = actionTags.Label or actionName,
				Tag = actionTags.ClickInteraction,
				FallbackTag = fallbackTag,
				Action = actionName,
			})
		end
	end

	local stateValues = {}
	for actionName, stateName in pairs(WiperConfig.StateValues or {}) do
		stateValues[stateName] = false
	end

	return {
		Name = WiperTags.Name,
		Actions = ACTION_ORDER,
		StateValues = stateValues,
		ClickInteractions = clickInteractions,
		Keybinds = WiperConfig.Keybinds,
		PowerActions = WiperConfig.PowerActions,
	}
end

function Wipers.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
		ActionState = {},
	}, Wipers)
	for _, actionName in ipairs(ACTION_ORDER) do
		local stateName = assert(WiperConfig.StateValues[actionName], "Missing state value for " .. actionName)
		self.ActionState[actionName] = {
			StateValue = self.EnsureValue("BoolValue", stateName, false),
			SweepPhase = false,
			Elapsed = 0,
		}
	end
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

function Wipers:findHinge(part, roleName)
	local byName = part:FindFirstChild("PS1_AutoHinge_" .. roleName)
	if byName and byName:IsA("HingeConstraint") then
		return byName
	end
	return nil
end

function Wipers:ensureHinge(rootPart, roleName)
	local existing = self:findHinge(rootPart, roleName)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild(WiperTags.Optional.HingePivotAttachment)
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

function Wipers:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function Wipers:setupRole(roleName)
	local roleTags = WiperTags.Roles[roleName]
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
		local roleConfig = WiperConfig.Openables[roleName] or {}
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(WiperTags.Optional.OpenSpeedAttribute)) or tonumber(roleConfig.OpenSpeed) or 8.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(WiperTags.Optional.OpenTorqueAttribute)) or tonumber(roleConfig.OpenTorque) or 12000
		hinge.TargetAngle = 0
		table.insert(self.Items[roleName], {
			Part = rootPart,
			Hinge = hinge,
		})
	end
end

function Wipers:setup()
	for _, roleName in ipairs(ROLE_ORDER) do
		self:setupRole(roleName)
	end
	self:setAllParked()
end

function Wipers:getAngles(roleName, part)
	local roleConfig = WiperConfig.Openables[roleName] or {}
	local minAngle = tonumber(part:GetAttribute(WiperTags.Optional.MinAngleAttribute))
	local maxAngle = tonumber(part:GetAttribute(WiperTags.Optional.MaxAngleAttribute))
	if minAngle == nil then
		minAngle = tonumber(roleConfig.MinAngle) or -5
	end
	if maxAngle == nil then
		maxAngle = tonumber(roleConfig.MaxAngle) or 55
	end
	return minAngle, maxAngle
end

function Wipers:setTarget(roleName, sweepOut)
	for _, item in ipairs(self.Items[roleName] or {}) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			local minAngle, maxAngle = self:getAngles(roleName, item.Part)
			item.Hinge.TargetAngle = sweepOut and maxAngle or minAngle
		end
	end
end

function Wipers:setActionParked(actionName)
	local actionState = self.ActionState[actionName]
	if not actionState then
		return
	end
	actionState.SweepPhase = false
	actionState.Elapsed = 0
	for _, roleName in ipairs(WiperConfig.Actions[actionName] or {}) do
		self:setTarget(roleName, false)
	end
end

function Wipers:setAllParked()
	for _, actionName in ipairs(ACTION_ORDER) do
		self:setActionParked(actionName)
	end
end

function Wipers:toggleAction(actionName)
	local actionState = self.ActionState[actionName]
	if not actionState then
		return false
	end
	actionState.StateValue.Value = not actionState.StateValue.Value
	if not actionState.StateValue.Value then
		self:setActionParked(actionName)
	end
	return true
end

function Wipers:applyVisuals()
	for _, actionName in ipairs(ACTION_ORDER) do
		local actionState = self.ActionState[actionName]
		if actionState and not actionState.StateValue.Value then
			self:setActionParked(actionName)
		end
	end
end

function Wipers:update(dt)
	local hasPower = (self.State.EngineOn and self.State.EngineOn.Value) or (self.State.AccessoryOn and self.State.AccessoryOn.Value) or false
	local rainDetected = false
	if WiperConfig.RainSensing and WiperConfig.RainSensing.Enabled == true then
		local stateName = tostring(WiperConfig.RainSensing.StateName or "")
		local attrName = tostring(WiperConfig.RainSensing.AttributeName or "")
		local stateValue = stateName ~= "" and self.State[stateName] or nil
		if stateValue and stateValue.Value == true then
			rainDetected = true
		elseif attrName ~= "" and self.VehicleModel:GetAttribute(attrName) == true then
			rainDetected = true
		end
	end
	local stepTime = math.max(0.05, tonumber(WiperConfig.StepTime) or 0.4)
	for _, actionName in ipairs(ACTION_ORDER) do
		local actionState = self.ActionState[actionName]
		if actionState then
			local autoOn = false
			if actionName == (WiperConfig.RainSensing and WiperConfig.RainSensing.AutoAction) then
				autoOn = rainDetected
			end
			local shouldRun = hasPower and (actionState.StateValue.Value or autoOn)
			if not shouldRun then
				self:setActionParked(actionName)
			else
				actionState.Elapsed = actionState.Elapsed + (tonumber(dt) or 0)
				if actionState.Elapsed >= stepTime then
					actionState.Elapsed = 0
					actionState.SweepPhase = not actionState.SweepPhase
					for _, roleName in ipairs(WiperConfig.Actions[actionName] or {}) do
						self:setTarget(roleName, actionState.SweepPhase)
					end
				end
			end
		end
	end
end

function Wipers:forceClosed()
	for _, actionName in ipairs(ACTION_ORDER) do
		local actionState = self.ActionState[actionName]
		if actionState then
			actionState.StateValue.Value = false
		end
	end
	self:setAllParked()
end

function Wipers:handleAction(action)
	for _, actionName in ipairs(ACTION_ORDER) do
		if action == actionName then
			self:toggleAction(actionName)
			return true
		end
	end
	return false
end

return Wipers
