local VehicleDamage = {}
VehicleDamage.__index = VehicleDamage

local DamageConfig = require(script.Parent:WaitForChild("Config"))
local DamageTags = require(script.Parent:WaitForChild("Tags"))

function VehicleDamage.getPluginInfo()
	return {
		Name = DamageTags.Name,
		StateValues = {
			VehicleDamage = {
				ClassName = "NumberValue",
				Default = DamageConfig.StartingDamage,
			},
			TireWear = {
				ClassName = "NumberValue",
				Default = tonumber(DamageConfig.TireWear and DamageConfig.TireWear.StartingValue) or 100,
			},
		},
	}
end

function VehicleDamage.create(context)
	local self = setmetatable({
		State = context.State,
		EnsureValue = context.EnsureValue,
		Enabled = DamageConfig.Enabled == true,
		MphDropThreshold = tonumber(DamageConfig.MphDropThreshold) or 18,
		DamagePerMph = tonumber(DamageConfig.DamagePerMph) or 0.15,
		ApplyToEngineWear = DamageConfig.ApplyToEngineWear ~= false,
		ApplyToTireWear = DamageConfig.ApplyToTireWear ~= false,
		EngineWearPerDamage = tonumber(DamageConfig.EngineWearPerDamage) or 0.12,
		TireWearPerDamage = tonumber(DamageConfig.TireWearPerDamage) or 0.06,
		UpdateRate = math.max(0.05, tonumber(DamageConfig.UpdateRate) or 1),
		Accumulator = 0,
		TireWearAccumulator = 0,
		LastSpeedMph = 0,
	}, VehicleDamage)
	self.State.VehicleDamage = self.EnsureValue("NumberValue", "VehicleDamage", tonumber(DamageConfig.StartingDamage) or 0)
	self.State.TireWear = self.EnsureValue("NumberValue", "TireWear", tonumber(DamageConfig.TireWear and DamageConfig.TireWear.StartingValue) or 100)
	return self
end

function VehicleDamage:setup()
	self.State.VehicleDamage.Value = tonumber(DamageConfig.StartingDamage) or 0
	self.State.TireWear.Value = tonumber(DamageConfig.TireWear and DamageConfig.TireWear.StartingValue) or 100
end

function VehicleDamage:update(dt)
	local deltaTime = tonumber(dt) or 0

	local tireWearCfg = DamageConfig.TireWear or {}
	if tireWearCfg.Enabled ~= false and self.State.TireWear then
		self.TireWearAccumulator += deltaTime
		local tireWearUpdateRate = math.max(0.05, tonumber(tireWearCfg.UpdateRate) or 1)
		if self.TireWearAccumulator >= tireWearUpdateRate then
			self.TireWearAccumulator = 0
			local speedNorm = math.clamp((tonumber(self.State.Speed.Value) or 0) / 100, 0, 1)
			local steerNorm = math.clamp(math.abs(tonumber(self.Seat.SteerFloat) or 0), 0, 1)
			local tireRate = (tonumber(tireWearCfg.BaseRate) or 0.03) * (0.25 + speedNorm * 0.65 + steerNorm * 0.35 + (self.State.Brake.Value and 0.25 or 0))
			self.State.TireWear.Value = math.max(0, (tonumber(self.State.TireWear.Value) or 0) - tireRate)
		end
	end

	if self.Enabled then
		self.Accumulator += deltaTime
		if self.Accumulator >= self.UpdateRate then
			self.Accumulator = 0
			local speedMph = math.max(0, tonumber(self.State.Speed.Value) or 0)
			local delta = self.LastSpeedMph - speedMph
			self.LastSpeedMph = speedMph
			if delta > self.MphDropThreshold then
				local damage = (delta - self.MphDropThreshold) * self.DamagePerMph
				if damage > 0 then
					self.State.VehicleDamage.Value = math.clamp((tonumber(self.State.VehicleDamage.Value) or 0) + damage, 0, 100)
					if self.ApplyToEngineWear and self.State.EngineWear then
						self.State.EngineWear.Value = math.max(0, (tonumber(self.State.EngineWear.Value) or 0) - damage * self.EngineWearPerDamage)
					end
					if self.ApplyToTireWear and self.State.TireWear then
						self.State.TireWear.Value = math.max(0, (tonumber(self.State.TireWear.Value) or 0) - damage * self.TireWearPerDamage)
					end
				end
			end
		end
	end
end

return VehicleDamage
