local Antenna = {}
Antenna.__index = Antenna

local AntennaConfig = require(script.Parent:WaitForChild("Config"))
local AntennaTags = require(script.Parent:WaitForChild("Tags"))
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

function Antenna.getPluginInfo()
	return {
		Name = AntennaTags.Name,
	}
end

function Antenna.create(context)
	return setmetatable({
		State = context.State,
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		TaggedInstances = context.TaggedInstances,
		ResolveBasePart = context.ResolveBasePart,
		ResolveRootPart = context.ResolveRootPart,
		Config = AntennaConfig,
		Tags = AntennaTags,
		Items = {},
	}, Antenna)
end

function Antenna:collectTaggedParts(tagName, resolveFn)
	local out = {}
	for _, inst in ipairs(self.TaggedInstances(tagName)) do
		local part = resolveFn(inst)
		if part and part ~= self.Seat then
			table.insert(out, part)
		end
	end
	return out
end

function Antenna:ensureMotor(rootPart)
	local motorName = "PS1_" .. self.Tags.Name .. "Motor"
	local existing = rootPart:FindFirstChild(motorName)
	if existing and existing:IsA("Motor6D") then
		return existing
	end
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

function Antenna:setup()
	local roots = self:collectTaggedParts(self.Tags.Required.Root, self.ResolveRootPart)
	local parts = self:collectTaggedParts(self.Tags.Optional.Part, self.ResolveBasePart)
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
		ensureWeldedToRoot(rootPart, allParts, "PS1_" .. self.Tags.Name .. "Weld")
		local motor = self:ensureMotor(rootPart)
		local tweenValue = Instance.new("NumberValue")
		tweenValue.Name = "PS1_" .. self.Tags.Name .. "Tween"
		tweenValue.Value = 0
		tweenValue.Parent = rootPart
		tweenValue.Changed:Connect(function(value)
			local distance = tonumber(rootPart:GetAttribute(self.Tags.Optional.DeployDistance)) or tonumber(self.Config.DeployDistance) or 0
			local angle = tonumber(rootPart:GetAttribute(self.Tags.Optional.DeployAngle)) or tonumber(self.Config.DeployAngle) or 0
			local axis = axisVector(rootPart:GetAttribute(self.Tags.Optional.DeployAxis) or self.Config.DeployAxis or "Y")
			local alpha = tonumber(value) or 0
			motor.Transform = CFrame.new(axis * distance * alpha) * CFrame.fromAxisAngle(axis, math.rad(angle) * alpha)
		end)
		table.insert(self.Items, {
			Part = rootPart,
			Motor = motor,
			TweenValue = tweenValue,
		})
	end
	self:applyVisuals()
end

function Antenna:isPowered()
	local accessoryOn = self.State.AccessoryOn and self.State.AccessoryOn.Value == true
	local engineOn = self.State.EngineOn and self.State.EngineOn.Value == true
	local raiseOnAccessory = self.Config.RaiseOnAccessory ~= false
	local raiseOnEngine = self.Config.RaiseOnEngine ~= false
	return (raiseOnAccessory and accessoryOn) or (raiseOnEngine and engineOn)
end

function Antenna:applyVisuals()
	local deployed = self:isPowered()
	for _, item in ipairs(self.Items) do
		local tweenValue = item.TweenValue
		if tweenValue and tweenValue.Parent then
			local tween = TweenService:Create(
				tweenValue,
				TweenInfo.new(tonumber(self.Config.TweenTime) or 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{Value = deployed and 1 or 0}
			)
			tween:Play()
		end
	end
end

function Antenna.getConfig()
	return AntennaConfig
end

return Antenna
