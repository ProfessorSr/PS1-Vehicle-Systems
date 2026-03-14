--[[
	PR1-Chassis Suspension Builder Module
	Procedurally creates suspension parts based on tire locations.
]]

local SuspensionBuilder = {}

function SuspensionBuilder.CreatePart(name, size, cframe, material, color, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Material = material or Enum.Material.Metal
	part.Color = color or Color3.fromRGB(100, 100, 100)
	part.Anchored = true
	part.Massless = false
	part.Transparency = 0
	part.CastShadow = true
	part.Parent = parent
	return part
end

function SuspensionBuilder.CreateHingeConstraint(name, part0, part1, c0, c1, parent)
	local attachment0CFrame = c0 or CFrame.new(0, 0, 0)
	local attachment1CFrame = c1 or CFrame.new(0, 0, 0)

	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.CFrame = attachment0CFrame
	attachment0.Visible = true

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.CFrame = attachment1CFrame
	attachment1.Visible = true

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = name
	hinge.Attachment0 = attachment0
	hinge.Attachment1 = attachment1
	hinge.ActuatorType = Enum.ActuatorType.Motor
	hinge.AngularVelocity = 0
	hinge.MotorMaxTorque = 50000
	hinge.LimitsEnabled = true
	hinge.LowerAngle = -45
	hinge.UpperAngle = 45
	hinge.Visible = true
	hinge.Parent = parent

	return hinge
end

local function createWheelHinge(name, part0, part1, worldPivot, parent, corner)
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.WorldCFrame = worldPivot

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.WorldCFrame = worldPivot

	local hinge = Instance.new("HingeConstraint")
	hinge.Name = name
	hinge.Attachment0 = attachment0
	hinge.Attachment1 = attachment1
	hinge.ActuatorType = Enum.ActuatorType.Motor
	hinge.AngularVelocity = 0
	hinge.MotorMaxTorque = 0
	hinge.LimitsEnabled = false
	if corner then
		hinge:SetAttribute("Corner", corner)
	end
	hinge.Parent = parent

	return hinge
end

function SuspensionBuilder.CreateBallSocketConstraint(name, part0, part1, c0, c1, parent)
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.CFrame = c0 or CFrame.new(0, 0, 0)
	attachment0.Visible = true

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.CFrame = c1 or CFrame.new(0, 0, 0)
	attachment1.Visible = true

	local ballSocket = Instance.new("BallSocketConstraint")
	ballSocket.Name = name
	ballSocket.Attachment0 = attachment0
	ballSocket.Attachment1 = attachment1
	ballSocket.Visible = true
	ballSocket.Parent = parent

	return ballSocket
end

local function createBallSocketAtWorld(name, part0, part1, worldPosition, parent)
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.WorldPosition = worldPosition
	attachment0.Visible = true

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.WorldPosition = worldPosition
	attachment1.Visible = true

	local ballSocket = Instance.new("BallSocketConstraint")
	ballSocket.Name = name
	ballSocket.Attachment0 = attachment0
	ballSocket.Attachment1 = attachment1
	ballSocket.Visible = true
	ballSocket.Parent = parent

	return ballSocket
end

local function createSpringAtWorld(name, part0, part1, worldPosition, stiffness, damping, freeLength, parent)
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.WorldPosition = worldPosition
	attachment0.Visible = true

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.WorldPosition = worldPosition
	attachment1.Visible = true

	local spring = Instance.new("SpringConstraint")
	spring.Name = name
	spring.Attachment0 = attachment0
	spring.Attachment1 = attachment1
	spring.Stiffness = stiffness or 5000
	spring.Damping = damping or 200
	if freeLength ~= nil then
		spring.FreeLength = freeLength
	end
	spring.Visible = true
	spring.Parent = parent

	return spring
end

local function breakJointsBetween(model, part0, part1)
	if not (model and part0 and part1) then
		return
	end
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("WeldConstraint") or inst:IsA("Weld") or inst:IsA("Motor6D") or inst:IsA("Motor") then
			local p0 = inst.Part0
			local p1 = inst.Part1
			if (p0 == part0 and p1 == part1) or (p0 == part1 and p1 == part0) then
				inst:Destroy()
			end
		end
	end
end

local function breakJointsToSeat(model, seat, parts)
	if not (model and seat and seat:IsA("BasePart")) then
		return
	end
	for _, part in ipairs(parts) do
		if part and part:IsA("BasePart") then
			breakJointsBetween(model, seat, part)
		end
	end
end

function SuspensionBuilder.CreateWeldConstraint(name, part0, part1, parent)
	local weld = Instance.new("WeldConstraint")
	weld.Name = name
	weld.Part0 = part0
	weld.Part1 = part1
	weld.Parent = parent
	return weld
end

function SuspensionBuilder.CreateSuspensionForWheel(corner, wheelData, chassis, driveSeat, config, parentFolder)
	local suspensionParent = parentFolder or chassis.Parent
	local suspensionFolder = Instance.new("Folder")
	suspensionFolder.Name = corner .. "_Suspension"
	suspensionFolder.Parent = suspensionParent

	local vehicleModel = chassis.Parent

	local tire = wheelData.Tire
	local wheel = wheelData.Wheel
	local hub = wheelData.Hub
	local knuckle = wheelData.Knuckle
	local upperArm = wheelData.UpperArm
	local lowerArm = wheelData.LowerArm
	local springs = wheelData.Springs or {}
	local bushingUpper = wheelData.BushingUpper
	local bushingLower = wheelData.BushingLower
	local ballJointUpper = wheelData.BallJointUpper
	local ballJointLower = wheelData.BallJointLower
	local tieRod = wheelData.TieRod
	local ballJointTieRod = wheelData.BallJointTieRod

	local tirePos = tire.Position
	local tireSize = tire.Size
	local tireRadius = tireSize.Y / 2

	local isFront = string.find(corner, "F") ~= nil
	local isLeft = string.find(corner, "L") ~= nil
	local sideSign = isLeft and 1 or -1

	local knuckleSize = Vector3.new(tireSize.X * 0.3, tireSize.Y * 0.4, tireSize.Z * 0.3)
	local upperArmLength = tireSize.X * 0.8
	local lowerArmLength = tireSize.X * 0.9
	local armThickness = tireSize.Y * 0.15

	local wheelCenterPos = tirePos
	local outwardOffset = (isLeft and 1 or -1) * 0.8
	wheelCenterPos = wheelCenterPos + (chassis.CFrame.RightVector * outwardOffset)

	local knuckleCFrame = CFrame.new(wheelCenterPos)
	if not (knuckle and knuckle:IsA("BasePart")) then
		knuckle = SuspensionBuilder.CreatePart(
			corner .. "_Knuckle",
			knuckleSize,
			knuckleCFrame,
			Enum.Material.Metal,
			Color3.fromRGB(80, 80, 80),
			suspensionFolder
		)
	end

	local upperArmOffset = Vector3.new(
		sideSign * (upperArmLength / 2),
		tireRadius * 0.6,
		0
	)
	local upperArmPos = wheelCenterPos + upperArmOffset
	if not (upperArm and upperArm:IsA("BasePart")) then
		upperArm = SuspensionBuilder.CreatePart(
			corner .. "_UpperArm",
			Vector3.new(upperArmLength, armThickness, armThickness),
			CFrame.new(upperArmPos),
			Enum.Material.Metal,
			Color3.fromRGB(60, 60, 60),
			suspensionFolder
		)
	end

	local lowerArmOffset = Vector3.new(
		sideSign * (lowerArmLength / 2),
		-tireRadius * 0.4,
		0
	)
	local lowerArmPos = wheelCenterPos + lowerArmOffset
	if not (lowerArm and lowerArm:IsA("BasePart")) then
		lowerArm = SuspensionBuilder.CreatePart(
			corner .. "_LowerArm",
			Vector3.new(lowerArmLength, armThickness, armThickness),
			CFrame.new(lowerArmPos),
			Enum.Material.Metal,
			Color3.fromRGB(60, 60, 60),
			suspensionFolder
		)
	end

	local springParts = springs
	if #springParts == 0 then
		local springOffset = Vector3.new(
			sideSign * (upperArmLength * 0.3),
			tireRadius * 0.8,
			0
		)
		local springPos = wheelCenterPos + springOffset
		local spring = SuspensionBuilder.CreatePart(
			corner .. "_Spring",
			Vector3.new(armThickness * 0.8, tireRadius * 0.6, armThickness * 0.8),
			CFrame.new(springPos),
			Enum.Material.Neon,
			Color3.fromRGB(40, 40, 40),
			suspensionFolder
		)
		springParts = {spring}
	end

	local shockOffset = Vector3.new(
		sideSign * (upperArmLength * 0.5),
		tireRadius * 0.7,
		0
	)
	local shockPos = wheelCenterPos + shockOffset
	local shock = SuspensionBuilder.CreatePart(
		corner .. "_Shock",
		Vector3.new(armThickness * 0.6, tireRadius * 0.5, armThickness * 0.6),
		CFrame.new(shockPos),
		Enum.Material.Metal,
		Color3.fromRGB(30, 30, 30),
		suspensionFolder
	)

	local hubToKnuckle
	local hubHingePart = hub or wheel or tire
	local hubHingeWorldPivot = CFrame.fromMatrix(
		hubHingePart.Position,
		chassis.CFrame.RightVector,
		chassis.CFrame.UpVector,
		-chassis.CFrame.LookVector
	)
	hubToKnuckle = SuspensionBuilder.CreateHingeConstraint(
		corner .. "_HubToKnuckle",
		hubHingePart,
		knuckle,
		hubHingePart.CFrame:ToObjectSpace(hubHingeWorldPivot),
		knuckle.CFrame:ToObjectSpace(hubHingeWorldPivot),
		suspensionFolder
	)
	hubToKnuckle.LimitsEnabled = false
	hubToKnuckle.AngularVelocity = 0
	hubToKnuckle.ActuatorType = Enum.ActuatorType.None
	hubToKnuckle.MotorMaxTorque = 0

	local av = createWheelHinge("#AV", hubHingePart, knuckle, hubHingeWorldPivot, hubHingePart, corner)
	local bv = createWheelHinge("#BV", hubHingePart, knuckle, hubHingeWorldPivot, hubHingePart, corner)

	local steeringHinge
	if isFront then
		local steeringWorldPivot = CFrame.fromMatrix(
			knuckle.Position,
			chassis.CFrame.UpVector,
			chassis.CFrame.RightVector,
			-chassis.CFrame.LookVector
		)

		local steeringAttachment0 = Instance.new("Attachment")
		steeringAttachment0.Name = corner .. "_Steering_Attachment0"
		steeringAttachment0.Parent = knuckle
		steeringAttachment0.CFrame = knuckle.CFrame:ToObjectSpace(steeringWorldPivot)
		steeringAttachment0.Visible = true

		local steeringAttachment1 = Instance.new("Attachment")
		steeringAttachment1.Name = corner .. "_Steering_Attachment1"
		steeringAttachment1.Parent = chassis
		steeringAttachment1.CFrame = chassis.CFrame:ToObjectSpace(steeringWorldPivot)
		steeringAttachment1.Visible = true

		steeringHinge = Instance.new("HingeConstraint")
		steeringHinge.Name = corner .. "_SteeringHinge"
		steeringHinge.Attachment0 = steeringAttachment0
		steeringHinge.Attachment1 = steeringAttachment1
		steeringHinge.ActuatorType = Enum.ActuatorType.None
		steeringHinge.ServoMaxTorque = 0
		steeringHinge.AngularSpeed = 0
		steeringHinge.TargetAngle = 0
		steeringHinge.LimitsEnabled = true
		steeringHinge.LowerAngle = 0
		steeringHinge.UpperAngle = 0
		steeringHinge.Visible = true
		steeringHinge.Parent = suspensionFolder
	else
		local rearAttachment0 = Instance.new("Attachment")
		rearAttachment0.Name = corner .. "_RearLocator_Attachment0"
		rearAttachment0.Parent = knuckle
		rearAttachment0.CFrame = CFrame.new(0, 0, 0)
		rearAttachment0.Visible = true

		local rearAttachment1 = Instance.new("Attachment")
		rearAttachment1.Name = corner .. "_RearLocator_Attachment1"
		rearAttachment1.Parent = chassis
		rearAttachment1.WorldCFrame = CFrame.new(knuckle.Position)
		rearAttachment1.Visible = true

		steeringHinge = Instance.new("HingeConstraint")
		steeringHinge.Name = corner .. "_RearLocatorHinge"
		steeringHinge.Attachment0 = rearAttachment0
		steeringHinge.Attachment1 = rearAttachment1
		steeringHinge.ActuatorType = Enum.ActuatorType.None
		steeringHinge.ServoMaxTorque = 0
		steeringHinge.AngularSpeed = 0
		steeringHinge.TargetAngle = 0
		steeringHinge.LimitsEnabled = true
		steeringHinge.LowerAngle = 0
		steeringHinge.UpperAngle = 0
		steeringHinge.Visible = true
		steeringHinge.Parent = suspensionFolder
	end

	breakJointsToSeat(vehicleModel, driveSeat, {
		tire,
		wheel,
		hub,
		knuckle,
		upperArm,
		lowerArm,
		shock,
		tieRod,
	})
	for _, springPart in ipairs(springParts) do
		breakJointsToSeat(vehicleModel, driveSeat, {springPart})
	end

	breakJointsBetween(vehicleModel, hubHingePart, knuckle)

	local knuckleToUpperArm
	if ballJointUpper and ballJointUpper:IsA("BasePart") then
		breakJointsBetween(vehicleModel, knuckle, upperArm)
		knuckleToUpperArm = createBallSocketAtWorld(
			corner .. "_KnuckleToUpperArm",
			knuckle,
			upperArm,
			ballJointUpper.Position,
			suspensionFolder
		)
	else
		local upperArmAttachmentCFrame = CFrame.new(
			-sideSign * (upperArmLength / 2),
			0,
			0
		)
		knuckleToUpperArm = SuspensionBuilder.CreateBallSocketConstraint(
			corner .. "_KnuckleToUpperArm",
			knuckle,
			upperArm,
			CFrame.new(
				sideSign * (knuckleSize.X / 2),
				knuckleSize.Y / 2 - armThickness / 2,
				0
			) * upperArmAttachmentCFrame.Rotation,
			upperArmAttachmentCFrame,
			suspensionFolder
		)
	end

	local knuckleToLowerArm
	if ballJointLower and ballJointLower:IsA("BasePart") then
		breakJointsBetween(vehicleModel, knuckle, lowerArm)
		knuckleToLowerArm = createBallSocketAtWorld(
			corner .. "_KnuckleToLowerArm",
			knuckle,
			lowerArm,
			ballJointLower.Position,
			suspensionFolder
		)
	else
		local lowerArmAttachmentCFrame = CFrame.new(
			-sideSign * (lowerArmLength / 2),
			0,
			0
		)
		knuckleToLowerArm = SuspensionBuilder.CreateBallSocketConstraint(
			corner .. "_KnuckleToLowerArm",
			knuckle,
			lowerArm,
			CFrame.new(
				sideSign * (knuckleSize.X / 2),
				-knuckleSize.Y / 2 + armThickness / 2,
				0
			) * lowerArmAttachmentCFrame.Rotation,
			lowerArmAttachmentCFrame,
			suspensionFolder
		)
	end

	if bushingUpper and bushingUpper:IsA("BasePart") then
		breakJointsBetween(vehicleModel, upperArm, chassis)
		createBallSocketAtWorld(
			corner .. "_UpperArmToChassis",
			upperArm,
			chassis,
			bushingUpper.Position,
			suspensionFolder
		)
	else
		SuspensionBuilder.CreateWeldConstraint(
			corner .. "_UpperArmToChassis",
			upperArm,
			chassis,
			chassis
		)
	end

	if bushingLower and bushingLower:IsA("BasePart") then
		breakJointsBetween(vehicleModel, lowerArm, chassis)
		createBallSocketAtWorld(
			corner .. "_LowerArmToChassis",
			lowerArm,
			chassis,
			bushingLower.Position,
			suspensionFolder
		)
	else
		SuspensionBuilder.CreateWeldConstraint(
			corner .. "_LowerArmToChassis",
			lowerArm,
			chassis,
			chassis
		)
	end

	for index, springPart in ipairs(springParts) do
		if springPart and springPart:IsA("BasePart") then
			breakJointsBetween(vehicleModel, springPart, chassis)
			breakJointsBetween(vehicleModel, springPart, lowerArm)
			springPart.Anchored = false
			local stiffness = springPart:GetAttribute("PS1_SpringStiffness") or (config.SpringDefaults and config.SpringDefaults.Stiffness) or 5000
			local damping = springPart:GetAttribute("PS1_SpringDamping") or (config.SpringDefaults and config.SpringDefaults.Damping) or 200
			local freeLength = springPart:GetAttribute("PS1_SpringFreeLength")
			if freeLength == nil then
				freeLength = springPart.Size.Y
			end
			createSpringAtWorld(
				corner .. "_SpringConstraint_" .. tostring(index),
				chassis,
				lowerArm,
				springPart.Position,
				stiffness,
				damping,
				freeLength,
				suspensionFolder
			)
			SuspensionBuilder.CreateWeldConstraint(
				corner .. "_SpringToLowerArm_" .. tostring(index),
				springPart,
				lowerArm,
				lowerArm
			)
		end
	end

	SuspensionBuilder.CreateWeldConstraint(
		corner .. "_ShockToChassis",
		shock,
		chassis,
		chassis
	)

	if tieRod and tieRod:IsA("BasePart") and ballJointTieRod and ballJointTieRod:IsA("BasePart") then
		breakJointsBetween(vehicleModel, tieRod, knuckle)
		createBallSocketAtWorld(
			corner .. "_TieRodToKnuckle",
			tieRod,
			knuckle,
			ballJointTieRod.Position,
			suspensionFolder
		)
	end

	knuckle.Anchored = false
	upperArm.Anchored = false
	lowerArm.Anchored = false
	shock.Anchored = false

	return {
		Knuckle = knuckle,
		UpperArm = upperArm,
		LowerArm = lowerArm,
		Spring = spring,
		Shock = shock,
		HubToKnuckle = hubToKnuckle,
		KnuckleToUpperArm = knuckleToUpperArm,
		KnuckleToLowerArm = knuckleToLowerArm,
		SteeringHinge = steeringHinge,
	}
end

function SuspensionBuilder.CreateAllSuspension(wheels, chassis, driveSeat, config, parentFolder)
	local allSuspension = {}

	for corner, wheelData in pairs(wheels) do
		if wheelData and wheelData.Tire then
			local suspension = SuspensionBuilder.CreateSuspensionForWheel(
				corner,
				wheelData,
				chassis,
				driveSeat,
				config,
				parentFolder
			)
			allSuspension[corner] = suspension
		end
	end

	return allSuspension
end

return SuspensionBuilder
