local TweenService = game:GetService("TweenService")

local Doors = {}
Doors.__index = Doors

local DoorConfig = require(script.Parent:WaitForChild("Config"))
local DoorTags = require(script.Parent:WaitForChild("Tags"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local ENTRY_ROLE_ORDER = {"DoorFL", "DoorFR", "DoorRL", "DoorRR", "DoorSL", "DoorSR"}
local ROLE_ORDER = {"DoorFL", "DoorFR", "DoorRL", "DoorRR", "DoorSL", "DoorSR", "GasDoor"}

local function buildStateValues()
	local values = {
		DoorLocked = {ClassName = "BoolValue", Default = false},
	}
	for _, roleName in ipairs(ROLE_ORDER) do
		values[roleName] = {ClassName = "BoolValue", Default = false}
	end
	return values
end

local function buildConfigTags()
	local out = {}
	for roleName, roleTags in pairs(DoorTags.Roles) do
		out[roleName .. "Root"] = roleTags.Root
		out[roleName .. "Part"] = roleTags.Part
		out["Click" .. roleName] = roleTags.Click
		out[roleName] = "PS1_" .. roleName
	end
	return out
end

local function buildClickInteractions()
	local out = {}
	for roleName, roleTags in pairs(DoorTags.Roles) do
		table.insert(out, {
			Role = roleName,
			Tag = roleTags.Click,
			FallbackTag = roleTags.Root,
			Action = "Toggle" .. roleName,
		})
	end
	return out
end

local function buildOpenableTagsByRole()
	local out = {}
	for roleName, roleTags in pairs(DoorTags.Roles) do
		out[roleName] = {
			Root = roleTags.Root,
			Part = roleTags.Part,
		}
	end
	return out
end

local function buildActions()
	local actions = {DoorTags.LockAction}
	for _, roleName in ipairs(ROLE_ORDER) do
		table.insert(actions, "Toggle" .. roleName)
	end
	return actions
end

local function buildActionRoles()
	local out = {}
	for _, roleName in ipairs(ROLE_ORDER) do
		out["Toggle" .. roleName] = roleName
	end
	return out
end

local function buildEntryActionRoles()
	local out = {}
	for _, roleName in ipairs(ENTRY_ROLE_ORDER) do
		out["Toggle" .. roleName] = roleName
	end
	return out
end

function Doors.getPluginInfo()
	return {
		Name = DoorTags.Name,
		Actions = buildActions(),
		StateValues = buildStateValues(),
		OpenableTagsByRole = buildOpenableTagsByRole(),
		Keybinds = DoorConfig.Keybinds,
		Sounds = DoorConfig.Sounds,
		ClientAudio = DoorConfig.ClientAudio,
		ClickInteractions = buildClickInteractions(),
		ConfigTags = buildConfigTags(),
		SeatAccess = DoorConfig.SeatAccess,
		ActionRoles = buildActionRoles(),
		EntryActionRoles = buildEntryActionRoles(),
		OpenStateRoles = ENTRY_ROLE_ORDER,
	}
end

function Doors.create(context)
	local self = setmetatable({
		State = context.State,
		Config = context.Config,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Items = {},
		LastToggleAt = {},
	}, Doors)
	for _, roleName in ipairs(ROLE_ORDER) do
		self.State[roleName] = self.EnsureValue("BoolValue", roleName, false)
	end
	self.State.DoorLocked = self.EnsureValue("BoolValue", "DoorLocked", false)
	return self
end

function Doors:breakExternalJoints(partSet)
	JointUtils.breakExternalJoints(self.VehicleModel, partSet)
end

function Doors:ensureWeldedToRoot(rootPart, parts, weldName)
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

function Doors:collectTaggedParts(tagName, resolveFn)
	local out = {}
	if typeof(tagName) ~= "string" or tagName == "" then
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

function Doors:findHinge(part, roleName)
	local existing = part:FindFirstChild("PS1_AutoHinge_" .. roleName)
	if existing and existing:IsA("HingeConstraint") then
		return existing
	end
	return nil
end

function Doors:ensureHinge(rootPart, roleName)
	local existing = self:findHinge(rootPart, roleName)
	if existing then
		return existing
	end
	local pivot = rootPart:FindFirstChild(DoorTags.Optional.HingePivotAttachment)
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

function Doors:findSlideFrameAttachment(part, roleName)
	local direct = part:FindFirstChild(DoorTags.Optional.SlideFrameAttachment)
	if direct and direct:IsA("Attachment") then
		return direct
	end
	local roleTags = DoorTags.Roles[roleName]
	local best, bestDist = nil, math.huge
	for _, tagName in ipairs({roleTags.Root, roleTags.Part}) do
		for _, inst in ipairs(self.TaggedInstances(tagName)) do
			local p = self.ResolveBasePart(inst)
			if p then
				local axis = p:FindFirstChild(DoorTags.Optional.SlideFrameAttachment)
				if axis and axis:IsA("Attachment") then
					local d = (p.Position - part.Position).Magnitude
					if d < bestDist then
						bestDist = d
						best = axis
					end
				end
			end
		end
	end
	return best
end

function Doors:getSlidingMotor(item, roleName)
	if not (item and item.Part and item.Part.Parent) then
		return nil
	end
	local motor = item.Part:FindFirstChild("PS1_SlidingDoorMotor_" .. roleName)
	if motor and motor:IsA("Motor6D") then
		return motor
	end
	return nil
end

function Doors:ensureSlidingMotor(item, roleName)
	local existing = self:getSlidingMotor(item, roleName)
	if existing then
		return existing
	end
	local axis = self:findSlideFrameAttachment(item.Part, roleName)
	local anchorParent = axis and axis.Parent
	if not (anchorParent and anchorParent:IsA("BasePart")) then
		return nil
	end
	if anchorParent == item.Part then
		return nil
	end
	local motor = Instance.new("Motor6D")
	motor.Name = "PS1_SlidingDoorMotor_" .. roleName
	motor.Part0 = anchorParent
	motor.Part1 = item.Part
	motor.C0 = anchorParent.CFrame:ToObjectSpace(item.Part.CFrame)
	motor.C1 = CFrame.new()
	motor.Parent = item.Part
	item.ClosedC0 = motor.C0
	return motor
end

function Doors:getRoleConfig(roleName)
	return DoorConfig.Roles[roleName] or {}
end

function Doors:setupHingedRole(roleName)
	local roleTags = DoorTags.Roles[roleName]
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
		self:breakExternalJoints(partSet)
		self:ensureWeldedToRoot(rootPart, allParts, "PS1_" .. roleName .. "Weld")
		local hinge = self:ensureHinge(rootPart, roleName)
		local roleConfig = self:getRoleConfig(roleName)
		hinge.AngularSpeed = tonumber(rootPart:GetAttribute(DoorTags.Optional.OpenSpeedAttribute)) or tonumber(roleConfig.OpenSpeed) or 3.0
		hinge.ServoMaxTorque = tonumber(rootPart:GetAttribute(DoorTags.Optional.OpenTorqueAttribute)) or tonumber(roleConfig.OpenTorque) or 20000
		hinge.TargetAngle = 0
		table.insert(self.Items[roleName], {
			Kind = "Hinged",
			Part = rootPart,
			Hinge = hinge,
		})
	end
end

function Doors:setupSlidingRole(roleName)
	local roleTags = DoorTags.Roles[roleName]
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
		local closedCFrame = rootPart.CFrame
		local relativeOffsets = {}
		rootPart.Anchored = true
		for _, p in ipairs(allParts) do
			if p:IsA("BasePart") then
				relativeOffsets[p] = rootPart.CFrame:ToObjectSpace(p.CFrame)
			end
		end
		self:breakExternalJoints(partSet)
		self:ensureWeldedToRoot(rootPart, allParts, "PS1_" .. roleName .. "Weld")
		rootPart.CFrame = closedCFrame
		for _, p in ipairs(allParts) do
			if p ~= rootPart and p:IsA("BasePart") and relativeOffsets[p] then
				p.CFrame = rootPart.CFrame * relativeOffsets[p]
			end
		end
		rootPart.AssemblyLinearVelocity = Vector3.zero
		rootPart.AssemblyAngularVelocity = Vector3.zero
		rootPart.Anchored = false
		table.insert(self.Items[roleName], {
			Kind = "Sliding",
			Part = rootPart,
			LastOpenState = false,
		})
	end
end

function Doors:setup()
	for _, roleName in ipairs(ROLE_ORDER) do
		local roleConfig = self:getRoleConfig(roleName)
		if roleConfig.Type == "Sliding" then
			self:setupSlidingRole(roleName)
		else
			self:setupHingedRole(roleName)
		end
	end
	self:forceClosed()
end

function Doors:getOpenAngle(roleName, part)
	local roleConfig = self:getRoleConfig(roleName)
	return tonumber(part:GetAttribute(DoorTags.Optional.OpenAngleAttribute)) or tonumber(roleConfig.OpenAngle) or 50
end

function Doors:setHingedRoleOpen(roleName, isOpen)
	for _, item in ipairs(self.Items[roleName] or {}) do
		if item.Hinge and item.Hinge.Parent and item.Part and item.Part.Parent then
			item.Hinge.TargetAngle = isOpen and self:getOpenAngle(roleName, item.Part) or 0
		end
	end
end

function Doors:getSlidingMotionConfig(roleName, part)
	local roleConfig = self:getRoleConfig(roleName)
	local out = {
		OpenDistance = tonumber(part:GetAttribute(DoorTags.Optional.SlideDistanceAttribute)),
		OpenAngleDeg = tonumber(part:GetAttribute(DoorTags.Optional.SlideAngleDegAttribute)),
		OpenAngleAxis = part:GetAttribute(DoorTags.Optional.SlideAngleAxisAttribute),
		Speed = tonumber(part:GetAttribute(DoorTags.Optional.OpenSpeedAttribute)),
		TweenTime = tonumber(part:GetAttribute(DoorTags.Optional.SlideTweenTimeAttribute)),
	}
	if out.OpenDistance == nil then out.OpenDistance = tonumber(roleConfig.OpenDistance) or 1.4 end
	if out.OpenAngleDeg == nil then out.OpenAngleDeg = tonumber(roleConfig.OpenAngleDeg) or 0 end
	if out.OpenAngleAxis == nil then out.OpenAngleAxis = roleConfig.OpenAngleAxis or "Y" end
	if out.Speed == nil then out.Speed = tonumber(roleConfig.Speed) or 2.8 end
	if out.TweenTime == nil then out.TweenTime = tonumber(roleConfig.TweenTime) end
	return out
end

function Doors:tweenSlidingRoleItem(item, roleName, isOpen)
	if not (item and item.Part and item.Part.Parent) then
		return
	end
	if item.Tween then
		pcall(function() item.Tween:Cancel() end)
		item.Tween = nil
	end
	local axis = self:findSlideFrameAttachment(item.Part, roleName)
	local framePart = axis and axis.Parent
	if not (framePart and framePart:IsA("BasePart")) then
		return
	end
	local motor = self:ensureSlidingMotor(item, roleName)
	if not (motor and motor.Parent) then
		return
	end
	if item.ClosedC0 == nil then
		item.ClosedC0 = motor.C0
	end
	local motion = self:getSlidingMotionConfig(roleName, item.Part)
	local axisUnit = axis.WorldAxis
	if axisUnit.Magnitude < 1e-4 then
		axisUnit = framePart.CFrame.RightVector
	end
	axisUnit = axisUnit.Unit
	local axisLocal = framePart.CFrame:VectorToObjectSpace(axisUnit)
	local angleRad = math.rad(motion.OpenAngleDeg)
	local rot = CFrame.new()
	local a = string.upper(tostring(motion.OpenAngleAxis or "Y"))
	if a == "X" then
		rot = CFrame.Angles(angleRad, 0, 0)
	elseif a == "Z" then
		rot = CFrame.Angles(0, 0, angleRad)
	else
		rot = CFrame.Angles(0, angleRad, 0)
	end
	local openC0 = item.ClosedC0 * CFrame.new(axisLocal * motion.OpenDistance) * rot
	local targetC0 = isOpen and openC0 or item.ClosedC0
	local duration = motion.TweenTime
	if duration == nil then
		duration = math.max(0.08, math.abs(motion.OpenDistance) / math.max(0.05, motion.Speed))
	end
	local tween = TweenService:Create(motor, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {C0 = targetC0})
	item.Tween = tween
	tween.Completed:Connect(function()
		if item.Tween ~= tween then
			return
		end
		item.Tween = nil
		if motor and motor.Parent then
			motor.C0 = targetC0
		end
	end)
	tween:Play()
end

function Doors:applyVisuals()
	for _, roleName in ipairs(ROLE_ORDER) do
		local isOpen = self.State[roleName] and self.State[roleName].Value or false
		local roleConfig = self:getRoleConfig(roleName)
		if roleConfig.Type == "Sliding" then
			for _, item in ipairs(self.Items[roleName] or {}) do
				if item.LastOpenState ~= isOpen then
					self:tweenSlidingRoleItem(item, roleName, isOpen)
					item.LastOpenState = isOpen
				end
			end
		else
			self:setHingedRoleOpen(roleName, isOpen)
		end
	end
end

function Doors:forceClosed()
	for _, roleName in ipairs(ROLE_ORDER) do
		if self.State[roleName] then
			self.State[roleName].Value = false
		end
	end
	self:applyVisuals()
end

function Doors:toggleRole(roleName)
	local stateValue = self.State[roleName]
	if not stateValue then
		return false
	end
	if self.State.DoorLocked and self.State.DoorLocked.Value then
		return true
	end
	local debounce = math.max(0, tonumber(DoorConfig.ToggleDebounce) or 0.2)
	local now = tick()
	local last = self.LastToggleAt[roleName]
	if last and (now - last) < debounce then
		return true
	end
	self.LastToggleAt[roleName] = now
	stateValue.Value = not stateValue.Value
	return true
end

function Doors:handleAction(action)
	if action == DoorTags.LockAction then
		self.State.DoorLocked.Value = not self.State.DoorLocked.Value
		return true
	end
	local roleName = string.match(action or "", "^Toggle((?:Door%u%u)|GasDoor)$")
	if not roleName then
		return false
	end
	return self:toggleRole(roleName)
end

return Doors
