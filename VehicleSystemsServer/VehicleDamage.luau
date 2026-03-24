local VehicleDamage = {}
VehicleDamage.__index = VehicleDamage

function VehicleDamage.new(config)
	local damageCfg = (config and config.Damage) or {}
	return setmetatable({
		Enabled = damageCfg.Enabled == true,
		MphDropThreshold = tonumber(damageCfg.MphDropThreshold) or 18,
		DamagePerMph = tonumber(damageCfg.DamagePerMph) or 0.15,
		ApplyToEngineWear = damageCfg.ApplyToEngineWear ~= false,
		ApplyToTireWear = damageCfg.ApplyToTireWear ~= false,
		EngineWearPerDamage = tonumber(damageCfg.EngineWearPerDamage) or 0.12,
		TireWearPerDamage = tonumber(damageCfg.TireWearPerDamage) or 0.06,
		LastSpeedMph = 0,
	}, VehicleDamage)
end

function VehicleDamage:update(state)
	if not self.Enabled then
		return
	end
	local speedMph = math.max(0, tonumber(state.Speed.Value) or 0)
	local delta = self.LastSpeedMph - speedMph
	self.LastSpeedMph = speedMph
	if delta <= self.MphDropThreshold then
		return
	end
	local damage = (delta - self.MphDropThreshold) * self.DamagePerMph
	if damage <= 0 then
		return
	end
	state.VehicleDamage.Value = math.clamp((tonumber(state.VehicleDamage.Value) or 0) + damage, 0, 100)
	if self.ApplyToEngineWear then
		state.EngineWear.Value = math.max(0, (tonumber(state.EngineWear.Value) or 0) - damage * self.EngineWearPerDamage)
	end
	if self.ApplyToTireWear then
		state.TireWear.Value = math.max(0, (tonumber(state.TireWear.Value) or 0) - damage * self.TireWearPerDamage)
	end
end

return VehicleDamage
