local Config = {}

Config.FuelSystem = {
	Enabled = true,
	StartingFuel = 100,
	BurnRateIdle = 0.0015,
	BurnRateLoad = 0.015,
}

Config.EngineTemp = {
	Enabled = true,
	Ambient = 80,
	Normal = 195,
	Max = 260,
	WarmupRate = 22,
	CooldownRate = 14,
}

Config.Engine = {
	DefaultOn = false,
	AutoOnWithOccupant = false,
}

Config.SeatSafety = {
	PreventHighSpeedEject = true,
	MinSpeedMph = 25,
}

Config.Wear = {
	Enabled = true,
	StartingTireWear = 100,
	StartingEngineWear = 100,
	TireWearRate = 0.03,
	EngineWearRate = 0.02,
}

Config.Damage = {
	Enabled = false,
	StartingDamage = 0,
	MphDropThreshold = 18,
	DamagePerMph = 0.15,
	ApplyToEngineWear = true,
	ApplyToTireWear = true,
	EngineWearPerDamage = 0.12,
	TireWearPerDamage = 0.06,
}

return Config
