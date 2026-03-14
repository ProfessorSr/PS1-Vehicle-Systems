local TweenService = game:GetService("TweenService")

local Windows = {}
Windows.__index = Windows

local WindowConfig = require(script.Parent:WaitForChild("Config"))
local WindowTags = require(script.Parent:WaitForChild("Tags"))
local RearHatchGlass = require(script.Parent:WaitForChild("RearHatchGlass"):WaitForChild("init"))
local PartAccess = require(script.Parent:WaitForChild("PartAccess"))
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local ROLE_ORDER = {"WindowFL", "WindowFR", "WindowRL", "WindowRR", "RearWindowLeft", "RearWindowRight"}

local function buildStateValues()
	local values = {}
	for _, roleName in ipairs(ROLE_ORDER) do
		values[roleName] = {ClassName = "BoolValue", Default = false}
	end
	return values
end

local function buildActions()
	local actions = {WindowTags.AllAction}
	for _, roleName in ipairs(ROLE_ORDER) do
		table.insert(actions, "Toggle" .. roleName)
	end
	return actions
end

local function buildWindowRoleActions()
	local out = {}
	for _, roleName in ipairs(ROLE_ORDER) do
		out[roleName] = "Toggle" .. roleName
	end
	return out
end

local function buildActionRoles()
	return {}
end

local function buildOpenableTagsByRole()
	local out = {}
	for roleName, roleTags in pairs(WindowTags.Roles) do
		out[roleName] = {
			Root = roleTags.Root,
			Part = roleTags.Part,
		}
	end
	return out
end

local function buildClickInteractions()
	local out = {}
	for roleName, roleTags in pairs(WindowTags.Roles) do
		table.insert(out, {
			Role = roleName,
			Tag = roleTags.Click,
			FallbackTag = roleTags.Root,
			Action = "Toggle" .. roleName,
		})
	end
	table.insert(out, {
		Role = "WindowsAll",
		Tag = WindowTags.AllClick,
		Action = WindowTags.AllAction,
	})
	return out
end

local function buildConfigTags()
	local out = {}
	for roleName, roleTags in pairs(WindowTags.Roles) do
		out[roleName .. "Root"] = roleTags.Root
		out[roleName .. "Part"] = roleTags.Part
		out["Click" .. roleName] = roleTags.Click
		out[roleName] = "PS1_" .. roleName
	end
	out.ClickWindowsAll = WindowTags.AllClick
	return out
end

function Windows.getPluginInfo()
	local info = {
		Name = WindowTags.Name,
		Actions = buildActions(),
		ActionRoles = buildActionRoles(),
		StateValues = buildStateValues(),
		OpenableTagsByRole = buildOpenableTagsByRole(),
		Keybinds = WindowConfig.Keybinds,
		PowerActions = WindowConfig.PowerActions,
		Sounds = WindowConfig.Sounds,
		ClickInteractions = buildClickInteractions(),
		ConfigTags = buildConfigTags(),
		SeatScopedActionsBySeatName = WindowConfig.SeatScopedActionsBySeatName,
		WindowRoleActions = buildWindowRoleActions(),
		WindowAllAction = WindowTags.AllAction,
	}
	local childInfo = RearHatchGlass.getPluginInfo()
	for _, actionName in ipairs(childInfo.Actions or {}) do
		table.insert(info.Actions, actionName)
	end
	for actionName, keyCode in pairs(childInfo.Keybinds or {}) do
		info.Keybinds[actionName] = keyCode
	end
	for stateName, spec in pairs(childInfo.StateValues or {}) do
		info.StateValues[stateName] = spec
	end
	for _, interaction in ipairs(childInfo.ClickInteractions or {}) do
		table.insert(info.ClickInteractions, interaction)
	end
	return info
end

function Windows.create(context)
	local partAccess = PartAccess.new(context.CollectionService, context.VehicleModel)
	local childContext = table.clone(context)
	childContext.TaggedInstances = function(tagName)
		return partAccess:taggedInstances(tagName)
	end
	childContext.ResolveBasePart = function(inst)
		return PartAccess.resolveBasePart(inst)
	end
	childContext.ResolveRootPart = function(inst)
		return PartAccess.resolveRootPart(inst)
	end
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = childContext.TaggedInstances,
		ResolveBasePart = childContext.ResolveBasePart,
		ResolveRootPart = childContext.ResolveRootPart,
		Items = {},
		Children = {},
	}, Windows)
	for _, roleName in ipairs(ROLE_ORDER) do
		self.State[roleName] = self.EnsureValue("BoolValue", roleName, false)
	end
	table.insert(self.Children, RearHatchGlass.create(childContext))
	return self
end

function Windows:breakExternalJoints(partSet)
	JointUtils.breakExternalJoints(self.VehicleModel, partSet)
end

function Windows:ensureWeldedToRoot(rootPart, parts, weldName)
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

function Windows:collectTaggedParts(tagName, resolveFn)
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

function Windows:findSlideFrameAttachment(part, roleName)
	local direct = part:FindFirstChild(WindowTags.Optional.SlideFrameAttachment)
	if direct and direct:IsA("Attachment") then
		return direct
	end
	local best, bestDist = nil, math.huge
	for _, inst in ipairs(self.VehicleModel:GetDescendants()) do
		if inst:IsA("Attachment") and inst.Name == WindowTags.Optional.SlideFrameAttachment then
			local parentPart = inst.Parent
			if parentPart and parentPart:IsA("BasePart") and parentPart ~= part then
				local d = (parentPart.Position - part.Position).Magnitude
				if d < bestDist then
					bestDist = d
					best = inst
				end
			end
		end
	end
	return best
end

function Windows:getRoleConfig(roleName, part)
	local roleConfig = WindowConfig.Roles[roleName] or {}
	local mode = part:GetAttribute(WindowTags.Optional.ModeAttribute) or roleConfig.Mode or "Sliding"
	return {
		Mode = tostring(mode),
		OpenDistance = tonumber(part:GetAttribute(WindowTags.Optional.OpenDistanceAttribute)) or tonumber(roleConfig.OpenDistance) or 1.8,
		OpenAngleDeg = tonumber(part:GetAttribute(WindowTags.Optional.OpenAngleDegAttribute)) or tonumber(roleConfig.OpenAngleDeg) or 0,
		OpenAngleAxis = part:GetAttribute(WindowTags.Optional.OpenAngleAxisAttribute) or roleConfig.OpenAngleAxis or "Z",
		OpenAngle = tonumber(part:GetAttribute(WindowTags.Optional.OpenAngleAttribute)) or tonumber(roleConfig.OpenAngle) or 25,
		Speed = tonumber(part:GetAttribute(WindowTags.Optional.OpenSpeedAttribute)) or tonumber(roleConfig.Speed) or 2.8,
		OpenTorque = tonumber(part:GetAttribute(WindowTags.Optional.OpenTorqueAttribute)) or tonumber(roleConfig.OpenTorque) or 12000,
		TweenTime = tonumber(part:GetAttribute(WindowTags.Optional.TweenTimeAttribute)) or tonumber(roleConfig.TweenTime),
	}
end

function Windows:findHinge(part, roleName)
	if not (part and part.Parent) then
		return nil
	end
	local hinge = part:FindFirstChild("PS1_AutoHinge_" .. roleName)
	if hinge and hinge:IsA("HingeConstraint") then
		return hinge
	end
	return nil
end

function Windows:ensureWindowHinge(item, roleName)
	local existing = self:findHinge(item.Part, roleName)
	if existing then
		return existing
	end
	local pivot = item.Part:FindFirstChild(WindowTags.Optional.HingePivotAttachment)
	local pivotPos = (pivot and pivot:IsA("Attachment")) and pivot.WorldPosition or item.Part.Position
	local pivotAxis = (pivot and pivot:IsA("Attachment")) and pivot.WorldAxis or item.Part.CFrame.UpVector

	local a0 = Instance.new("Attachment")
	a0.Name = "PS1_HingeAnchor_" .. roleName
	a0.Parent = self.Seat
	a0.WorldPosition = pivotPos
	a0.WorldAxis = pivotAxis

	local a1 = Instance.new("Attachment")
	a1.Name = "PS1_HingeRoot_" .. roleName
	a1.Parent = item.Part
	a1.WorldPosition = pivotPos
	a1.WorldAxis = pivotAxis

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = "PS1_AutoHinge_" .. roleName
	hinge.Attachment0 = a0
	hinge.Attachment1 = a1
	hinge.ActuatorType = Enum.ActuatorType.Servo
	hinge.Parent = item.Part
	return hinge
end

function Windows:getWindowMotor(item, roleName)
	if not (item and item.Part and item.Part.Parent) then return nil end
	local motor = item.Part:FindFirstChild("PS1_WindowMotor_" .. roleName)
	if motor and motor:IsA("Motor6D") then return motor end
	return nil
end

function Windows:ensureWindowMotor(item, roleName)
	local existing = self:getWindowMotor(item, roleName)
	if existing then return existing end
	local axis = self:findSlideFrameAttachment(item.Part, roleName)
	local anchorParent = axis and axis.Parent
	if not (anchorParent and anchorParent:IsA("BasePart")) then return nil end
	if anchorParent == item.Part then return nil end
	item.FrameAttachment = axis
	item.FramePart = anchorParent
	local motor = Instance.new("Motor6D")
	motor.Name = "PS1_WindowMotor_" .. roleName
	motor.Part0 = anchorParent
	motor.Part1 = item.Part
	motor.C0 = anchorParent.CFrame:ToObjectSpace(item.Part.CFrame)
	motor.C1 = CFrame.new()
	motor.Parent = item.Part
	item.ClosedC0 = motor.C0
	return motor
end

function Windows:setupRole(roleName)
	local roleTags = WindowTags.Roles[roleName]
	local roots = self:collectTaggedParts(roleTags.Root, self.ResolveBasePart)
	local parts = self:collectTaggedParts(roleTags.Part, self.ResolveBasePart)
	self.Items[roleName] = {}
	if #roots == 0 then
		for _, part in ipairs(parts) do
			if part and part.Parent then
				table.insert(roots, part)
			end
		end
	end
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
		local oldPs1Motor = rootPart:FindFirstChild("PS1_WindowMotor_" .. roleName)
		if oldPs1Motor and oldPs1Motor:IsA("Motor6D") then oldPs1Motor:Destroy() end
		for _, child in ipairs(rootPart:GetChildren()) do
			if child:IsA("HingeConstraint") and string.match(child.Name, "^PS1_AutoHinge_Window") then
				child:Destroy()
			elseif child:IsA("HingeConstraint") and child.Name == ("PS1_AutoHinge_" .. roleName) then
				child:Destroy()
			end
		end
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
			Part = rootPart,
			Members = allParts,
			BaseTransparency = {},
			LastOpenState = false,
		})
		for _, p in ipairs(allParts) do
			if p:IsA("BasePart") then
				relativeOffsets[p] = rootPart.CFrame:ToObjectSpace(p.CFrame)
			end
		end
	end
end

function Windows:setup()
	for _, roleName in ipairs(ROLE_ORDER) do
		self:setupRole(roleName)
	end
	for _, child in ipairs(self.Children) do
		if child.setup then
			child:setup()
		end
	end
	self:forceClosed()
end

function Windows:updateWindowVisibility(item)
	if item.Members and item.BaseTransparency then
		for _, p in ipairs(item.Members) do
			if p and p.Parent and p:IsA("BasePart") then
				local base = item.BaseTransparency[p]
				if type(base) ~= "number" then
					base = p.Transparency
					item.BaseTransparency[p] = base
				end
				p.Transparency = base
			end
		end
	end
end

function Windows:tweenRoleItem(item, roleName, isOpen)
	if not (item and item.Part and item.Part.Parent) then return end
	local motion = self:getRoleConfig(roleName, item.Part)
	if string.upper(motion.Mode) == "HINGED" then
		if item.WindowTween then
			pcall(function() item.WindowTween:Cancel() end)
			item.WindowTween = nil
		end
		local hinge = self:ensureWindowHinge(item, roleName)
		if not hinge then
			return
		end
		hinge.AngularSpeed = motion.Speed
		hinge.ServoMaxTorque = motion.OpenTorque
		hinge.TargetAngle = isOpen and motion.OpenAngle or 0
		return
	end
	if item.WindowTween then
		pcall(function() item.WindowTween:Cancel() end)
		item.WindowTween = nil
	end
	local axis = self:findSlideFrameAttachment(item.Part, roleName)
	local framePart = axis and axis.Parent
	if not (framePart and framePart:IsA("BasePart")) then return end
	local motor = self:ensureWindowMotor(item, roleName)
	if not (motor and motor.Parent) then return end
	if item.ClosedC0 == nil then item.ClosedC0 = motor.C0 end
	local axisUnit = axis.WorldAxis
	if axisUnit.Magnitude < 1e-4 then axisUnit = framePart.CFrame.UpVector end
	axisUnit = axisUnit.Unit
	local axisLocal = framePart.CFrame:VectorToObjectSpace(axisUnit)
	local angleRad = math.rad(motion.OpenAngleDeg)
	local rot = CFrame.new()
	local a = string.upper(tostring(motion.OpenAngleAxis or "Z"))
	if a == "X" then rot = CFrame.Angles(angleRad, 0, 0)
	elseif a == "Y" then rot = CFrame.Angles(0, angleRad, 0)
	else rot = CFrame.Angles(0, 0, angleRad) end
	local openC0 = item.ClosedC0 * CFrame.new(axisLocal * motion.OpenDistance) * rot
	local targetC0 = isOpen and openC0 or item.ClosedC0
	local duration = motion.TweenTime
	if duration == nil then
		duration = math.max(0.08, math.abs(motion.OpenDistance) / math.max(0.05, motion.Speed))
	end
	local tween = TweenService:Create(motor, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {C0 = targetC0})
	item.WindowTween = tween
	tween.Completed:Connect(function()
		if item.WindowTween ~= tween then return end
		item.WindowTween = nil
		if motor and motor.Parent then
			motor.C0 = targetC0
		end
		self:updateWindowVisibility(item)
	end)
	tween:Play()
end

function Windows:applyVisuals()
	for _, roleName in ipairs(ROLE_ORDER) do
		local isOpen = self.State[roleName] and self.State[roleName].Value or false
		for _, item in ipairs(self.Items[roleName] or {}) do
			if item.LastOpenState ~= isOpen then
				self:tweenRoleItem(item, roleName, isOpen)
				item.LastOpenState = isOpen
			end
		end
	end
	for _, child in ipairs(self.Children) do
		if child.applyVisuals then
			child:applyVisuals()
		end
	end
end

function Windows:forceClosed()
	for _, roleName in ipairs(ROLE_ORDER) do
		if self.State[roleName] then
			self.State[roleName].Value = false
		end
	end
	for _, child in ipairs(self.Children) do
		if child.forceClosed then
			child:forceClosed()
		end
	end
	self:applyVisuals()
end

function Windows:update(dt)
	for _, child in ipairs(self.Children) do
		if child.update then
			child:update(dt)
		end
	end
end

function Windows:setByRole(roleName, isOpen)
	local v = self.State[roleName]
	if not v then return false end
	if v.Value == isOpen then return true end
	v.Value = isOpen
	return true
end

function Windows:toggleByRole(roleName)
	local v = self.State[roleName]
	if not v then return false end
	v.Value = not v.Value
	return true
end

function Windows:toggleAll()
	local anyOpen = false
	for _, roleName in ipairs(ROLE_ORDER) do
		if self.State[roleName] and self.State[roleName].Value then
			anyOpen = true
			break
		end
	end
	local nextValue = not anyOpen
	for _, roleName in ipairs(ROLE_ORDER) do
		if self.State[roleName] then
			self.State[roleName].Value = nextValue
		end
	end
	return true
end

function Windows:handleAction(action, payload)
	if action == WindowTags.AllAction then
		return self:toggleAll()
	end
	local roleName = string.match(action or "", "^Toggle(Window%u%u)$")
	if roleName then
		if payload == "Up" then
			return self:setByRole(roleName, false)
		elseif payload == "Down" then
			return self:setByRole(roleName, true)
		end
		return self:toggleByRole(roleName)
	end
	for _, child in ipairs(self.Children) do
		if child.handleAction and child:handleAction(action, payload) then
			return true
		end
	end
	return false
end

return Windows
