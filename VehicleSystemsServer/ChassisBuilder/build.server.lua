if not script.Parent:IsA("ModuleScript") then
	return
end

local ChassisBuilder = require(script.Parent)
print("starting chassis builder")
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

local seat = vehicleModel:FindFirstChild("DriveSeat", true)
if not seat then
	seat = vehicleModel:FindFirstChildWhichIsA("VehicleSeat", true)
end
if not seat then
	seat = vehicleModel:FindFirstChildWhichIsA("Seat", true)
end

local builder = ChassisBuilder.create({
	VehicleModel = vehicleModel,
	Seat = seat,
})

builder:setup()
