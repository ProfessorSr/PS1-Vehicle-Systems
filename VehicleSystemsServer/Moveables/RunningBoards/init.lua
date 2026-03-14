local RunningBoards = {}
RunningBoards.__index = RunningBoards

local PluginConfig = require(script.Parent:WaitForChild("Config"))
local PluginTags = require(script.Parent:WaitForChild("Tags"))
local TweenService = game:GetService("TweenService")
local JointUtils = require((script:FindFirstAncestor("VehicleSystemsServer") or script.Parent):WaitForChild("Utils"):WaitForChild("JointUtils"))

local function axisVector(axisName)
	local axis = string.upper(tostring(axisName or "Y"))
	if axis == "X" then
		return Vector3.new(1, 0, 0)
	elseif axis == "Z" then
		return Vector3.new(0, 0, 1)
	end
	return Vector3.new(0, 1, 0)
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

function RunningBoards.getPluginInfo()
	return {
		Name = PluginTags.Name,
	}
end

function RunningBoards.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = PluginConfig,
		Tags = PluginTags,
		Sides = {},
		TweenValues = {},
	}, RunningBoards)
end

function RunningBoards:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then table.insert(out, part) end
	end
	return out
end

function RunningBoards:ensureMotor(rootPart, roleName)
	local motorName = "PS1_" .. self.Tags.Name .. "Motor_" .. roleName
	local existing = rootPart:FindFirstChild(motorName)
	if existing and existing:IsA("Motor6D") then return existing end
	local pivot = rootPart:FindFirstChild(self.Tags.Optional.MotorPivot)
	local pivotCFrame = (pivot and pivot:IsA("Attachment")) and pivot.WorldCFrame or rootPart.CFrame
	local motor = Instance.new("Motor6D")
	motor.Name = motorName
	motor.Part0 = self.Seat
	motor.Part1 = rootPart
	motor.C0 = self.Seat.CFrame:ToObjectSpace(pivotCFrame)
	motor.C1 = rootPart.CFrame:ToObjectSpace(pivotCFrame)
	motor.Parent = rootPart
	return motor
end

function RunningBoards:setupSide(roleName, roleTags)
	local roots = self:collectTaggedParts(roleTags.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(roleTags.Part, self.ResolveBasePart)
	self.Sides[roleName] = {}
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_" .. self.Tags.Name .. "Weld_" .. roleName)
		local motor = self:ensureMotor(rootPart, roleName)
		local tweenValue = Instance.new("NumberValue")
		tweenValue.Name = "PS1_" .. self.Tags.Name .. "Tween_" .. roleName
		tweenValue.Value = 0
		tweenValue.Parent = rootPart
		tweenValue.Changed:Connect(function(value)
			local roleCfg = self.Config.Sides[roleName] or {}
			local distance = tonumber(rootPart:GetAttribute(self.Tags.Optional.DeployDistance)) or tonumber(roleCfg.DeployDistance) or 0
			local angle = tonumber(rootPart:GetAttribute(self.Tags.Optional.DeployAngle)) or tonumber(roleCfg.DeployAngle) or 0
			local axis = axisVector(rootPart:GetAttribute(self.Tags.Optional.DeployAxis) or roleCfg.DeployAxis or "Y")
			motor.Transform = CFrame.new(axis * distance * tonumber(value)) * CFrame.fromAxisAngle(axis, math.rad(angle) * tonumber(value))
		end)
		table.insert(self.Sides[roleName], {Part = rootPart, Motor = motor, TweenValue = tweenValue})
		self.TweenValues[roleName] = tweenValue
	end
end

function RunningBoards:setup()
	for roleName, roleTags in pairs(self.Tags.Roles) do
		self:setupSide(roleName, roleTags)
	end
	self:applyVisuals()
end

function RunningBoards:setSideTarget(roleName, deployed)
	local tweenValue = self.TweenValues[roleName]
	if not tweenValue or not tweenValue.Parent then return end
	local roleCfg = self.Config.Sides[roleName] or {}
	local tween = TweenService:Create(tweenValue, TweenInfo.new(tonumber(roleCfg.TweenTime) or 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Value = deployed and 1 or 0})
	tween:Play()
end

function RunningBoards:applyVisuals()
	local leftOpen = (self.State.DoorFL and self.State.DoorFL.Value) or (self.State.DoorRL and self.State.DoorRL.Value)
	local rightOpen = (self.State.DoorFR and self.State.DoorFR.Value) or (self.State.DoorRR and self.State.DoorRR.Value)
	self:setSideTarget("Left", leftOpen == true)
	self:setSideTarget("Right", rightOpen == true)
end

function RunningBoards.getConfig()
	return PluginConfig
end

return RunningBoards
