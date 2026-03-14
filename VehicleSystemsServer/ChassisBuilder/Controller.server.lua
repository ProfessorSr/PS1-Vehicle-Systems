local RunService = game:GetService("RunService")
print("starting controller")
local function findVehicleModel(start)
	local current = start
	while current do
		if current:IsA("Model") then
			local hasSystems = current:FindFirstChild("VehicleSystems")
			local hasSeat = current:FindFirstChildWhichIsA("VehicleSeat", true)
			if hasSystems or hasSeat then
				return current
			end
		end
		current = current.Parent
	end
	return nil
end

local vehicleModel = findVehicleModel(script.Parent)

if not vehicleModel then
	return
end

local inputRemote = vehicleModel:FindFirstChild("PS1_Input")
if inputRemote and not inputRemote:IsA("RemoteEvent") then
	inputRemote:Destroy()
	inputRemote = nil
end
if not inputRemote then
	inputRemote = Instance.new("RemoteEvent")
	inputRemote.Name = "PS1_Input"
	inputRemote.Parent = vehicleModel
end


local seatName = vehicleModel:GetAttribute("PS1_SeatName")
local seat = nil
if type(seatName) == "string" and seatName ~= "" then
	seat = vehicleModel:FindFirstChild(seatName, true)
end
if not seat then
	seat = vehicleModel:FindFirstChild("DriveSeat", true)
end
if not seat then
	seat = vehicleModel:FindFirstChildWhichIsA("VehicleSeat", true)
end
if not seat then
	warn("[PS1 Controller] No VehicleSeat found; controller idle.")
	return
end
if not seat:IsA("VehicleSeat") then
	warn("[PS1 Controller] Seat is not a VehicleSeat; controls will not respond:", seat:GetFullName())
	return
end

local function findSuspensionFolder()
	local folder = vehicleModel:FindFirstChild("PS1_Suspension")
	if folder and folder:IsA("Folder") then
		return folder
	end
	return nil
end

local function findHinges()
	local suspension = findSuspensionFolder()
	local hubHinges = {}
	local brakeHinges = {}
	local steerHinges = {}
	if suspension then
		for _, inst in ipairs(suspension:GetDescendants()) do
			if inst:IsA("HingeConstraint") then
				if inst.Name == "#AV" then
					table.insert(hubHinges, inst)
				elseif inst.Name == "#BV" then
					table.insert(brakeHinges, inst)
				elseif inst.Name:find("HubToKnuckle") then
					table.insert(hubHinges, inst)
				elseif inst.Name:find("SteeringHinge") then
					table.insert(steerHinges, inst)
				end
			end
		end
	end
	return hubHinges, steerHinges, brakeHinges
end

local hubHinges = {}
local steerHinges = {}
local brakeHinges = {}

local function refreshHinges()
	hubHinges, steerHinges, brakeHinges = findHinges()
end

refreshHinges()

vehicleModel.ChildAdded:Connect(function(child)
	if child.Name == "PS1_Suspension" then
		task.defer(refreshHinges)
	end
end)

local function applySteering(value, enabled)
	for _, hinge in ipairs(steerHinges) do
		if hinge and hinge.Parent then
			hinge.ActuatorType = Enum.ActuatorType.Servo
			hinge.ServoMaxTorque = steerTorque or 1000000
			hinge.AngularSpeed = steerSpeed or 8
			hinge.TargetAngle = enabled and value or 0
		end
	end
end

local function applyDrive(value, enabled)
	for _, hinge in ipairs(hubHinges) do
		if hinge and hinge.Parent then
			hinge.ActuatorType = Enum.ActuatorType.Motor
			hinge.MotorMaxTorque = driveTorque or 50000
			hinge.AngularVelocity = enabled and value or 0
		end
	end
end

local function setBrakeTorque(brakeValue)
	for _, hinge in ipairs(brakeHinges) do
		if hinge and hinge.Parent then
			hinge.ActuatorType = Enum.ActuatorType.Motor
			hinge.MotorMaxTorque = brakeValue
			hinge.AngularVelocity = 0
		end
	end
end

local function cornerFromHinge(hinge)
	return hinge:GetAttribute("Corner") or ""
end

local function isDrivenCorner(corner)
	local config = (_Tune and _Tune.Config) or driveType or "AWD"
	if config == "FWD" then
		return corner == "FL" or corner == "FR"
	elseif config == "RWD" then
		return corner == "RL" or corner == "RR"
	end
	return true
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

local function clamp(val, min, max)
	if val < min then return min end
	if val > max then return max end
	return val
end

local steeringMax = 35
local driveSpeed = 20
local driveTorque = 50000
local steerTorque = 1000000
local steerSpeed = 8
local driveType = "AWD"
local forceSpin = true
local forceSpinVelocity = 12

local function loadTune()
	local tuneModule = script.Parent.Parent:FindFirstChild("Tune", true)
	if tuneModule and tuneModule:IsA("ModuleScript") then
		local ok, tune = pcall(require, tuneModule)
		if ok then
			return tune
		end
	end
	return nil
end

local function loadUnits()
	local unitsModule = script.Parent.Parent:FindFirstChild("Units", true)
	if unitsModule and unitsModule:IsA("ModuleScript") then
		local ok, units = pcall(require, unitsModule)
		if ok then
			return units
		end
	end
	return nil
end

local _Tune = loadTune() or {}
local Units = loadUnits() or {}
local debug = true
local lastPrint = 0
local settleConfig = {
	Enabled = true,
	LinearDamping = 0.7,
	AngularDamping = 0.6,
	LinearThreshold = 1.5,
	AngularThreshold = 0.75,
}

local inputState = {
	Steer = 0,
	Throttle = 0,
}

inputRemote.OnServerEvent:Connect(function(player, steer, throttle)
	if seat and seat.Occupant and player.Character == seat.Occupant.Parent then
		if type(steer) == "number" then
			inputState.Steer = math.clamp(steer, -1, 1)
		end
		if type(throttle) == "number" then
			inputState.Throttle = math.clamp(throttle, -1, 1)
		end
	end
end)


local function configureSeat()
	if not seat then
		return
	end
	seat.Disabled = false
	seat.MaxSpeed = vehicleModel:GetAttribute("PS1_SeatMaxSpeed") or 30
	seat.Torque = vehicleModel:GetAttribute("PS1_SeatTorque") or 3000
	seat.TurnSpeed = vehicleModel:GetAttribute("PS1_SeatTurnSpeed") or steeringMax
end

configureSeat()

local function resolveStateFolder()
	local state = vehicleModel:FindFirstChild("PS1_State")
	if state and state:IsA("Folder") then
		return state
	end
	return nil
end

local function ensureBoolValue(parent, name, defaultValue)
	local v = parent and parent:FindFirstChild(name)
	if v and not v:IsA("BoolValue") then
		v:Destroy()
		v = nil
	end
	if not v and parent then
		v = Instance.new("BoolValue")
		v.Name = name
		v.Parent = parent
		v.Value = defaultValue == true
	end
	return v
end

local stateFolder = resolveStateFolder()
local engineOnValue = stateFolder and ensureBoolValue(stateFolder, "EngineOn", false) or nil

seat:GetPropertyChangedSignal("Occupant"):Connect(function()
	if engineOnValue then
		engineOnValue.Value = seat.Occupant ~= nil
	end
end)

if debug then
	print("[PS1 Controller] Running for:", vehicleModel:GetFullName(), "Seat:", seat:GetFullName())
end

RunService.Heartbeat:Connect(function()
	if (not seat) or (not seat.Parent) or (not seat:IsA("VehicleSeat")) then
		seat = vehicleModel:FindFirstChild("DriveSeat", true)
		if not seat then
			seat = vehicleModel:FindFirstChildWhichIsA("VehicleSeat", true)
		end
	end

	local hasDriver = seat.Occupant ~= nil
	if not hasDriver then
		applySteering(0, false)
		applyDrive(0, false)
		setBrakeTorque(0)
	else
		local steerInput = seat.SteerFloat
		if steerInput == nil then
			steerInput = seat.Steer
		end
		if steerInput == nil then
			steerInput = inputState.Steer
		end
		local throttleInput = seat.ThrottleFloat
		if throttleInput == nil then
			throttleInput = seat.Throttle
		end
		if throttleInput == nil then
			throttleInput = inputState.Throttle
		end

		local targetAngle = (steerInput or 0) * steeringMax
		local throttle = throttleInput or 0
		local brake = 0
		if throttle < 0 then
			brake = -throttle
			throttle = 0
		end
		local targetVelocity = throttle * driveSpeed

		applySteering(targetAngle, true)

		local peakTorque = tonumber(_Tune.PeakTorque or _Tune.E_Torque or 300) or 300
		local torqueNm = peakTorque * 1.356
		local torqueScale = Units.Torque_nm or 1
		local maxTorque = torqueNm * torqueScale
		local appliedTorque = maxTorque * throttle * 0.5
		driveTorque = appliedTorque > 0 and appliedTorque or driveTorque

		for _, hinge in ipairs(hubHinges) do
			local corner = cornerFromHinge(hinge)
			local powered = isDrivenCorner(corner)
			hinge.ActuatorType = Enum.ActuatorType.Motor
			hinge.MotorMaxTorque = powered and (driveTorque or 50000) or 0
			hinge.AngularVelocity = powered and targetVelocity or 0
		end

		local brakeForce = tonumber(_Tune.BrakeForce or 0) or 0
		local brakeTorque = brakeForce * (Units.Force_N or 1) * 9.80665 * 0.5
		setBrakeTorque(brakeTorque * brake)
	end

	if forceSpin then
		for _, hinge in ipairs(hubHinges) do
			if hinge and hinge.Parent then
				hinge.ActuatorType = Enum.ActuatorType.Motor
				hinge.MotorMaxTorque = 50000
				hinge.AngularVelocity = forceSpinVelocity
				local p0 = hinge.Attachment0 and hinge.Attachment0.Parent
				local p1 = hinge.Attachment1 and hinge.Attachment1.Parent
				if p0 and p1 then
					breakJointsBetween(vehicleModel, p0, p1)
				end
			end
		end
	end

	if settleConfig.Enabled and not hasDriver then
		local root = seat.AssemblyRootPart or seat
		if root then
			local lin = root.AssemblyLinearVelocity
			if lin.Magnitude <= settleConfig.LinearThreshold then
				root.AssemblyLinearVelocity = lin * settleConfig.LinearDamping
			end
			local ang = root.AssemblyAngularVelocity
			if ang.Magnitude <= settleConfig.AngularThreshold then
				root.AssemblyAngularVelocity = ang * settleConfig.AngularDamping
			end
		end
	end

	if debug then
		local now = os.clock()
		if now - lastPrint >= 1 then
			lastPrint = now
			print(
				"[PS1 Controller] Seat:",
				seat:GetFullName(),
				"Class:",
				seat.ClassName,
				"Disabled:",
				seat.Disabled,
				"Occ:",
				seat.Occupant,
				"Throttle:",
				throttleInput,
				"Steer:",
				steerInput,
				"RemoteThrottle:",
				inputState.Throttle,
				"RemoteSteer:",
				inputState.Steer
			)
		end
	end
end)
