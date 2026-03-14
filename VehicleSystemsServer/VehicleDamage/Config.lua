local Config = {}

-- Enables or disables impact-based damage accumulation.
Config.Enabled = false

-- Tire wear simulation owned by this plugin.
Config.TireWear = {
	Enabled = true,
	StartingValue = 100,
	BaseRate = 0.03,
	UpdateRate = 1,
}

-- Starting vehicle damage percentage. The plugin owns the VehicleDamage state value and initializes it here.
Config.StartingDamage = 0

-- Minimum sudden speed drop, in mph, before this plugin treats the event as impact damage.
Config.MphDropThreshold = 18

-- Damage applied for each mph above the threshold.
Config.DamagePerMph = 0.15

-- How often, in seconds, the plugin evaluates sudden speed drops.
Config.UpdateRate = 1

-- If true, impact damage also reduces engine wear.
Config.ApplyToEngineWear = true

-- If true, impact damage also reduces tire wear.
Config.ApplyToTireWear = true

-- Conversion rates used when damage also affects other durability systems.
Config.EngineWearPerDamage = 0.12
Config.TireWearPerDamage = 0.06

return Config
