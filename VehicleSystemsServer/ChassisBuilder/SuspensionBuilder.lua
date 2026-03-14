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

function SuspensionBuilder.CreateWeldConstraint(name, part0, part1, parent)
	local weld = Instance.new("WeldConstraint")
	weld.Name = name
	weld.Part0 = part0
	weld.Part1 = part1
	weld.Parent = parent
	return weld
end

local function createGravComp(parent)
	local attach = Instance.new("Attachment")
	attach.Name = "#GRAVCOMP_ATTACH"
	attach.Parent = parent

	local vf = Instance.new("VectorForce")
	vf.Name = "#GRAVCOMP"
	vf.Attachment0 = attach
	vf.Force = Vector3.new(0, 0, 0)
	vf.RelativeTo = Enum.ActuatorRelativeTo.Attachment0
	vf.Parent = parent

	return vf, attach
end

local function createNamedAttachment(name, parent)
	local attachment = Instance.new("Attachment")
	attachment.Name = name
	attachment.Parent = parent
	return attachment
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

local function createSpringConstraint(name, part0, part1, worldPosition, stiffness, damping, freeLength, parent)
	local attachment0 = Instance.new("Attachment")
	attachment0.Name = name .. "_Attachment0"
	attachment0.Parent = part0
	attachment0.WorldPosition = worldPosition

	local attachment1 = Instance.new("Attachment")
	attachment1.Name = name .. "_Attachment1"
	attachment1.Parent = part1
	attachment1.WorldPosition = worldPosition

	local spring = Instance.new("SpringConstraint")
	spring.Name = name
	spring.Attachment0 = attachment0
	spring.Attachment1 = attachment1
	spring.Stiffness = stiffness or 5000
	spring.Damping = damping or 200
	if freeLength ~= nil then
		spring.FreeLength = freeLength
	end
	spring.Parent = parent

	return spring
end

local function breakJointsBetween(model, part0, part1)
	if not (model and part0 and part1) then
		return
	end
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("WeldConstraint") or inst:IsA("Weld") or inst:IsA("Motor6D") or inst:IsA("Motor") then
			local p0, p1 = inst.Part0, inst.Part1
			if (p0 == part0 and p1 == part1) or (p0 == part1 and p1 == part0) then
				inst:Destroy()
			end
		end
	end
end

local function breakJointsToSeat(model, seat, parts)
	if not (model and seat and parts) then
		return
	end
	for _, part in ipairs(parts) do
		if part and part:IsA("BasePart") then
			breakJointsBetween(model, seat, part)
		end
	end
end

function SuspensionBuilder.CreateSuspensionForWheel(corner, tire, wheel, hub, chassis, driveSeat, config, parentFolder)
	local suspensionParent = parentFolder or chassis.Parent
	local suspensionFolder = Instance.new("Folder")
	suspensionFolder.Name = corner .. "_Suspension"
	suspensionFolder.Parent = suspensionParent

	local vehicleModel = chassis.Parent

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

	local knuckle = SuspensionBuilder.CreatePart(
		corner .. "_Knuckle",
		knuckleSize,
		knuckleCFrame,
		Enum.Material.Metal,
		Color3.fromRGB(80, 80, 80),
		suspensionFolder
	)

	local upperArmOffset = Vector3.new(
		sideSign * (upperArmLength / 2),
		tireRadius * 0.6,
		0
	)
	local upperArmPos = wheelCenterPos + upperArmOffset
	local upperArm = SuspensionBuilder.CreatePart(
		corner .. "_UpperArm",
		Vector3.new(upperArmLength, armThickness, armThickness),
		CFrame.new(upperArmPos),
		Enum.Material.Metal,
		Color3.fromRGB(60, 60, 60),
		suspensionFolder
	)

	local lowerArmOffset = Vector3.new(
		sideSign * (lowerArmLength / 2),
		-tireRadius * 0.4,
		0
	)
	local lowerArmPos = wheelCenterPos + lowerArmOffset
	local lowerArm = SuspensionBuilder.CreatePart(
		corner .. "_LowerArm",
		Vector3.new(lowerArmLength, armThickness, armThickness),
		CFrame.new(lowerArmPos),
		Enum.Material.Metal,
		Color3.fromRGB(60, 60, 60),
		suspensionFolder
	)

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
	local hubHingeWorldPivot = hubHingePart.CFrame
	hubToKnuckle = SuspensionBuilder.CreateHingeConstraint(
		corner .. "_HubToKnuckle",
		hubHingePart,
		knuckle,
		hubHingePart.CFrame:ToObjectSpace(hubHingeWorldPivot),
		knuckle.CFrame:ToObjectSpace(hubHingeWorldPivot),
		suspensionFolder
	)
	if hubToKnuckle.Attachment0 and hubToKnuckle.Attachment1 then
		hubToKnuckle.Attachment0.WorldCFrame = hubHingeWorldPivot
		hubToKnuckle.Attachment1.WorldCFrame = hubHingeWorldPivot
	end
	hubToKnuckle.LimitsEnabled = false
	hubToKnuckle.AngularVelocity = 0
	hubToKnuckle.ActuatorType = Enum.ActuatorType.None
	hubToKnuckle.MotorMaxTorque = 0

	local av = createWheelHinge("#AV", hubHingePart, knuckle, hubHingeWorldPivot, hubHingePart, corner)
	local bv = createWheelHinge("#BV", hubHingePart, knuckle, hubHingeWorldPivot, hubHingePart, corner)

	local wheelFixed = Instance.new("Folder")
	wheelFixed.Name = "WheelFixed"
	wheelFixed.Parent = suspensionFolder

	local basePos = wheelCenterPos + (chassis.CFrame.RightVector * (isLeft and -0.5 or 0.5))
	local base = SuspensionBuilder.CreatePart(
		corner .. "_Base",
		Vector3.new(0.6, 0.4, 0.6),
		CFrame.new(basePos),
		Enum.Material.Metal,
		Color3.fromRGB(80, 80, 80),
		wheelFixed
	)
	SuspensionBuilder.CreateWeldConstraint(corner .. "_BaseWeld", base, chassis, chassis)
	createGravComp(base)
	createNamedAttachment("RotationAttachment0", base)

	local axleP = SuspensionBuilder.CreatePart(
		corner .. "_AxleP",
		Vector3.new(0.4, 0.4, 0.4),
		CFrame.new(hubHingeWorldPivot.Position),
		Enum.Material.Metal,
		Color3.fromRGB(80, 80, 80),
		wheelFixed
	)
	SuspensionBuilder.CreateWeldConstraint(corner .. "_AxlePWeld", axleP, base, base)
	createGravComp(axleP)
	createNamedAttachment("AA", axleP)
	createNamedAttachment("BA", axleP)

	local axle = SuspensionBuilder.CreatePart(
		corner .. "_Axle",
		Vector3.new(0.6, 0.3, 0.6),
		CFrame.new(hubHingeWorldPivot.Position),
		Enum.Material.Metal,
		Color3.fromRGB(80, 80, 80),
		wheelFixed
	)
	SuspensionBuilder.CreateWeldConstraint(corner .. "_AxleWeld", axle, axleP, axleP)
	createGravComp(axle)

	local arm = SuspensionBuilder.CreatePart(
		corner .. "_Arm",
		Vector3.new(0.6, 0.3, 0.6),
		CFrame.new(hubHingeWorldPivot.Position),
		Enum.Material.Metal,
		Color3.fromRGB(80, 80, 80),
		wheelFixed
	)
	SuspensionBuilder.CreateWeldConstraint(corner .. "_ArmWeld", arm, axle, axle)
	createGravComp(arm)
	createNamedAttachment("RotationAttachment1", arm)

	local steer = Instance.new("Motor6D")
	steer.Name = "Steer"
	steer.Part0 = arm
	steer.Part1 = axle
	steer.C0 = arm.CFrame:ToObjectSpace(axle.CFrame)
	steer.C1 = CFrame.new()
	steer.Parent = arm

	createNamedAttachment("Attachment", arm)

	local suspensionGeometry = Instance.new("Folder")
	suspensionGeometry.Name = "SuspensionGeometry"
	suspensionGeometry.Parent = suspensionFolder

	local swayBar = Instance.new("SpringConstraint")
	swayBar.Name = "SwayBar"
	swayBar.Parent = suspensionGeometry

	local swayAttachHub = createNamedAttachment("SwayBarAttachment", hubHingePart)
	local swayAttachChassis = createNamedAttachment("SwayBarAttachment", chassis)
	swayBar.Attachment0 = swayAttachHub
	swayBar.Attachment1 = swayAttachChassis

	createNamedAttachment("AB", hubHingePart)
	createNamedAttachment("BB", hubHingePart)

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
		spring,
		shock,
	})

	if tire and wheel and tire:IsA("BasePart") and wheel:IsA("BasePart") then
		breakJointsBetween(vehicleModel, tire, wheel)
		SuspensionBuilder.CreateWeldConstraint(
			corner .. "_TireToWheel",
			tire,
			wheel,
			wheel
		)
	end

	if wheel and hub and wheel:IsA("BasePart") and hub:IsA("BasePart") then
		breakJointsBetween(vehicleModel, wheel, hub)
		SuspensionBuilder.CreateWeldConstraint(
			corner .. "_WheelToHub",
			wheel,
			hub,
			hub
		)
	end

	breakJointsBetween(vehicleModel, hubHingePart, knuckle)

	local upperArmAttachmentCFrame = CFrame.new(
		-sideSign * (upperArmLength / 2),
		0,
		0
	)

	local knuckleToUpperArm = SuspensionBuilder.CreateBallSocketConstraint(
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

	local lowerArmAttachmentCFrame = CFrame.new(
		-sideSign * (lowerArmLength / 2),
		0,
		0
	)

	local knuckleToLowerArm = SuspensionBuilder.CreateBallSocketConstraint(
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

	SuspensionBuilder.CreateWeldConstraint(
		corner .. "_UpperArmToChassis",
		upperArm,
		chassis,
		chassis
	)

	SuspensionBuilder.CreateWeldConstraint(
		corner .. "_LowerArmToChassis",
		lowerArm,
		chassis,
		chassis
	)

	SuspensionBuilder.CreateWeldConstraint(
		corner .. "_SpringToChassis",
		spring,
		chassis,
		chassis
	)

	local springStiffness = config and config.SpringDefaults and config.SpringDefaults.Stiffness or 5000
	local springDamping = config and config.SpringDefaults and config.SpringDefaults.Damping or 200
	createSpringConstraint(
		corner .. "_SpringConstraint",
		chassis,
		lowerArm,
		spring.Position,
		springStiffness,
		springDamping,
		spring.Size.Y,
		suspensionFolder
	)

	SuspensionBuilder.CreateWeldConstraint(
		corner .. "_ShockToChassis",
		shock,
		chassis,
		chassis
	)

	knuckle.Anchored = false
	upperArm.Anchored = false
	lowerArm.Anchored = false
	spring.Anchored = false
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
		local tire = wheelData.Tire
		local wheel = wheelData.Wheel
		local hub = wheelData.Hub

		if tire then
			local suspension = SuspensionBuilder.CreateSuspensionForWheel(
				corner,
				tire,
				wheel,
				hub,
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
