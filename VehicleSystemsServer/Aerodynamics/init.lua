local Aerodynamics = {}
Aerodynamics.__index = Aerodynamics

local AerodynamicsConfig = require(script.Parent:WaitForChild("Config"))
local AerodynamicsTags = require(script.Parent:WaitForChild("Tags"))
local Units = require(script.Parent:WaitForChild("Units"))

local function normalizeSoundId(soundId)
	if type(soundId) ~= "string" or soundId == "" then
		return nil
	end
	if string.find(soundId, "rbxassetid://", 1, true) then
		return soundId
	end
	if tonumber(soundId) then
		return "rbxassetid://" .. soundId
	end
	return nil
end

local function resolveRollOffMode(name)
	if name == "Linear" then
		return Enum.RollOffMode.Linear
	elseif name == "LinearSquare" then
		return Enum.RollOffMode.LinearSquare
	end
	return Enum.RollOffMode.InverseTapered
end

function Aerodynamics.getPluginInfo()
	return {
		Name = AerodynamicsTags.Name,
	}
end

function Aerodynamics.create(context)
	return setmetatable({
		VehicleModel = context.VehicleModel,
		Seat = context.Seat,
		Enabled = false,
		UseWeight = false,
		UseSlipstream = false,
		Drag = 0.38,
		DragMult = 1.5,
		Slipstream = 70,
		SlipstreamTime = 0.7,
		DownforceF = 73,
		DownforceR = 106,
		WindVolume = 0.6,
		BodyVolume = 0.1,
		SimulationRate = 1 / 30,
		Accumulator = 0,
		ToKMH = 1,
		FromKGF = 9.81,
		Weight = nil,
		DragForce = nil,
		DownforceFForce = nil,
		DownforceRForce = nil,
		WindSound = nil,
		BodySound = nil,
		AeroParams = nil,
		AeroParamsFrom = nil,
	}, Aerodynamics)
end

function Aerodynamics:setup()
	self.Enabled = AerodynamicsConfig.Enabled ~= false
	if not self.Enabled then
		return
	end

	self.UseWeight = AerodynamicsConfig.UseWeight == true
	self.UseSlipstream = AerodynamicsConfig.UseSlipstream == true
	self.Drag = tonumber(AerodynamicsConfig.Drag) or self.Drag
	self.DragMult = tonumber(AerodynamicsConfig.DragMult) or self.DragMult
	self.Slipstream = tonumber(AerodynamicsConfig.Slipstream) or self.Slipstream
	self.SlipstreamTime = tonumber(AerodynamicsConfig.SlipstreamTime) or self.SlipstreamTime
	self.DownforceF = tonumber(AerodynamicsConfig.DownforceF) or self.DownforceF
	self.DownforceR = tonumber(AerodynamicsConfig.DownforceR) or self.DownforceR
	self.WindVolume = tonumber(AerodynamicsConfig.WindVolume) or self.WindVolume
	self.BodyVolume = tonumber(AerodynamicsConfig.BodyVolume) or self.BodyVolume
	self.SimulationRate = math.max(1 / 120, tonumber(AerodynamicsConfig.SimulationRate) or self.SimulationRate)

	local body = self.VehicleModel:FindFirstChild("Body")
	if not body then
		self.Enabled = false
		return
	end
	local weight = body:FindFirstChild("#Weight")
	if not (weight and weight:IsA("BasePart")) then
		self.Enabled = false
		return
	end
	self.Weight = weight

	local directory = body:FindFirstChild("Aerodynamics")
	local dragPart = (self.UseWeight and weight) or (directory and directory:FindFirstChild("Drag")) or weight
	local dfPart = (self.UseWeight and weight) or (directory and directory:FindFirstChild("DownforceF")) or weight
	local drPart = (self.UseWeight and weight) or (directory and directory:FindFirstChild("DownforceR")) or weight
	if not dragPart:IsA("BasePart") then dragPart = weight end
	if not dfPart:IsA("BasePart") then dfPart = weight end
	if not drPart:IsA("BasePart") then drPart = weight end

	self.ToKMH = (Units.Length_mm / 1000) * 3.6
	self.FromKGF = 9.81 * Units.Force_N

	local dragAttach = dragPart:FindFirstChild("PS1_DragAttachment")
	if not (dragAttach and dragAttach:IsA("Attachment")) then
		dragAttach = Instance.new("Attachment")
		dragAttach.Name = "PS1_DragAttachment"
		dragAttach.Parent = dragPart
	end
	local dfAttach = dfPart:FindFirstChild("PS1_DownforceFAttachment")
	if not (dfAttach and dfAttach:IsA("Attachment")) then
		dfAttach = Instance.new("Attachment")
		dfAttach.Name = "PS1_DownforceFAttachment"
		dfAttach.Parent = dfPart
	end
	local drAttach = drPart:FindFirstChild("PS1_DownforceRAttachment")
	if not (drAttach and drAttach:IsA("Attachment")) then
		drAttach = Instance.new("Attachment")
		drAttach.Name = "PS1_DownforceRAttachment"
		drAttach.Parent = drPart
	end
	if self.UseWeight then
		dfAttach.Position = Vector3.new(0, 0, -(weight.Size.Z / 2))
		drAttach.Position = Vector3.new(0, 0, weight.Size.Z / 2)
	end

	local dragForce = dragPart:FindFirstChild("PS1_DragForce")
	if not (dragForce and dragForce:IsA("VectorForce")) then
		dragForce = Instance.new("VectorForce")
		dragForce.Name = "PS1_DragForce"
		dragForce.Parent = dragPart
	end
	dragForce.Attachment0 = dragAttach
	dragForce.RelativeTo = Enum.ActuatorRelativeTo.World
	self.DragForce = dragForce

	local dfForce = dfPart:FindFirstChild("PS1_DownforceFForce")
	if not (dfForce and dfForce:IsA("VectorForce")) then
		dfForce = Instance.new("VectorForce")
		dfForce.Name = "PS1_DownforceFForce"
		dfForce.Parent = dfPart
	end
	dfForce.Attachment0 = dfAttach
	dfForce.RelativeTo = Enum.ActuatorRelativeTo.World
	self.DownforceFForce = dfForce

	local drForce = drPart:FindFirstChild("PS1_DownforceRForce")
	if not (drForce and drForce:IsA("VectorForce")) then
		drForce = Instance.new("VectorForce")
		drForce.Name = "PS1_DownforceRForce"
		drForce.Parent = drPart
	end
	drForce.Attachment0 = drAttach
	drForce.RelativeTo = Enum.ActuatorRelativeTo.World
	self.DownforceRForce = drForce

	local windSpec = AerodynamicsConfig.Sounds.Wind or {}
	local bodySpec = AerodynamicsConfig.Sounds.Body or {}
	local wind = weight:FindFirstChild("PS1_WindSound")
	if not (wind and wind:IsA("Sound")) then
		wind = Instance.new("Sound")
		wind.Name = "PS1_WindSound"
		wind.Parent = weight
	end
	wind.RollOffMaxDistance = tonumber(windSpec.RollOffMaxDistance) or 100
	wind.RollOffMinDistance = tonumber(windSpec.RollOffMinDistance) or 10
	wind.RollOffMode = resolveRollOffMode(windSpec.RollOffMode)
	wind.Looped = (windSpec.Looped ~= false)
	wind.SoundId = normalizeSoundId(windSpec.SoundId) or wind.SoundId
	self.WindVolume = tonumber(windSpec.Volume) or self.WindVolume
	wind.Volume = 0
	local eq = wind:FindFirstChild("EQ")
	if not (eq and eq:IsA("EqualizerSoundEffect")) then
		eq = Instance.new("EqualizerSoundEffect")
		eq.Name = "EQ"
		eq.Parent = wind
	end
	eq.HighGain = 0
	eq.MidGain = 0
	eq.LowGain = 0
	self.WindSound = wind

	local bodySound = weight:FindFirstChild("PS1_BodySound")
	if not (bodySound and bodySound:IsA("Sound")) then
		bodySound = Instance.new("Sound")
		bodySound.Name = "PS1_BodySound"
		bodySound.Parent = weight
	end
	bodySound.RollOffMaxDistance = tonumber(bodySpec.RollOffMaxDistance) or 100
	bodySound.RollOffMinDistance = tonumber(bodySpec.RollOffMinDistance) or 10
	bodySound.RollOffMode = resolveRollOffMode(bodySpec.RollOffMode)
	bodySound.Looped = (bodySpec.Looped ~= false)
	bodySound.SoundId = normalizeSoundId(bodySpec.SoundId) or bodySound.SoundId
	self.BodyVolume = tonumber(bodySpec.Volume) or self.BodyVolume
	bodySound.Volume = 0
	self.BodySound = bodySound

	if not wind.IsPlaying then wind:Play() end
	if not bodySound.IsPlaying then bodySound:Play() end

	if AerodynamicsConfig.DisableFluidForces ~= false then
		for _, v in ipairs(self.VehicleModel:GetDescendants()) do
			if v:IsA("BasePart") then
				v.EnableFluidForces = false
			end
		end
	end

	self.AeroParams = RaycastParams.new()
	self.AeroParams.FilterDescendantsInstances = {self.VehicleModel}
	self.AeroParams.FilterType = Enum.RaycastFilterType.Exclude

	self.AeroParamsFrom = RaycastParams.new()
	self.AeroParamsFrom.FilterDescendantsInstances = {}
	self.AeroParamsFrom.FilterType = Enum.RaycastFilterType.Exclude
end

function Aerodynamics:update(dt)
	if not self.Enabled or not self.Weight then
		return
	end
	self.Accumulator += tonumber(dt) or 0
	if self.Accumulator < self.SimulationRate then
		return
	end
	self.Accumulator = 0

	local globalWind = workspace.GlobalWind
	local velocityStuds = self.Seat.AssemblyLinearVelocity
	if (velocityStuds - globalWind).Magnitude < 1 then
		self.DragForce.Force = Vector3.zero
		self.DownforceFForce.Force = Vector3.zero
		self.DownforceRForce.Force = Vector3.zero
		if self.WindSound then self.WindSound.Volume = 0 end
		if self.BodySound then self.BodySound.Volume = 0 end
		return
	end

	local globalTemperature = (workspace:GetAttribute("GlobalTemperature") or 22)
	local airDensity = tonumber(workspace.AirDensity) or 0.001
	local altitudeM = self.Weight.Position.Y * (self.ToKMH / 3.6)
	local airPressurePercent = math.exp((-9.80665 * 0.0289644 * altitudeM) / (8.3142 * (globalTemperature + 273.15))) * (airDensity / 0.001)

	local dragFactor = 1
	if self.UseSlipstream then
		local toRay = workspace:Raycast(self.Weight.Position, self.Weight.CFrame.LookVector * 1000, self.AeroParams)
		if toRay and toRay.Instance then
			self.AeroParamsFrom.FilterDescendantsInstances = toRay.Instance:GetConnectedParts()
			local fromRay = workspace:Raycast(toRay.Position, -toRay.Instance.AssemblyLinearVelocity * self.SlipstreamTime, self.AeroParamsFrom)
			if fromRay and fromRay.Instance and fromRay.Instance:IsDescendantOf(self.VehicleModel) then
				local denom = (toRay.Instance.AssemblyLinearVelocity * self.SlipstreamTime).Magnitude
				if denom > 0.001 then
					dragFactor = (1 - (self.Slipstream / 100)) + (fromRay.Distance / denom * (self.Slipstream / 100))
				end
			end
		end
	end

	local carVel = self.Seat.AssemblyLinearVelocity * self.ToKMH
	local windVel = globalWind * self.ToKMH
	local diff = (carVel - windVel) * self.ToKMH
	local objectVel = self.Weight.CFrame:VectorToObjectSpace(carVel - windVel)

	local df = math.sign(objectVel.Z) * (objectVel.Z ^ 2 / (200 ^ 2)) * self.DownforceF * dragFactor
	local dr = math.sign(objectVel.Z) * (objectVel.Z ^ 2 / (200 ^ 2)) * self.DownforceR * dragFactor
	local combinedForce = Vector3.zero
	if diff.Magnitude > 1e-3 then
		combinedForce = -diff.Unit * (diff.Magnitude ^ 2) * ((self.Drag * self.DragMult) / 100) * airPressurePercent
	end

	self.DownforceFForce.Force = self.Weight.CFrame.UpVector * df * self.FromKGF
	self.DownforceRForce.Force = self.Weight.CFrame.UpVector * dr * self.FromKGF
	self.DragForce.Force = combinedForce * self.FromKGF

	local speedMag = diff.Magnitude
	if self.WindSound then
		self.WindSound.Volume = math.clamp((speedMag ^ 2) * self.WindVolume / (200 ^ 2), 0, 10)
	end
	if self.BodySound then
		self.BodySound.Volume = math.clamp((speedMag ^ 2) * self.BodyVolume / (200 ^ 2), 0, 10)
	end
end

return Aerodynamics
