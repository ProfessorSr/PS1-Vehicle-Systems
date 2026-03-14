local Config = {}

-- Enables or disables the aerodynamics plugin for this vehicle.
Config.Enabled = true

-- If true, all aerodynamic forces are applied through Body/#Weight instead of the optional
-- Body/Aerodynamics helper parts. Use this when you do not want separate force application points.
Config.UseWeight = false

-- Enables slipstream tracing. This is more expensive than simple drag/downforce and is optional.
Config.UseSlipstream = false

-- Wind and body-noise loudness at roughly 200 km/h.
Config.WindVolume = 0.6
Config.BodyVolume = 0.1

-- Base aerodynamic tuning values.
Config.Drag = 0.38
Config.DragMult = 1.5
Config.Slipstream = 70
Config.SlipstreamTime = 0.7
Config.DownforceF = 73
Config.DownforceR = 106

-- How often the plugin recalculates aerodynamic forces.
Config.SimulationRate = 1 / 30

-- If true, all vehicle parts have fluid forces disabled so this plugin owns aerodynamic behavior.
Config.DisableFluidForces = true

-- Sound definitions owned by this plugin. These are server-side sounds attached to Body/#Weight.
Config.Sounds = {
	Wind = {
		SoundId = "rbxassetid://9082987847",
		Volume = 0.6,
		Looped = true,
		RollOffMode = "InverseTapered",
		RollOffMinDistance = 10,
		RollOffMaxDistance = 100,
	},
	Body = {
		SoundId = "rbxassetid://4471836491",
		Volume = 0.1,
		Looped = true,
		RollOffMode = "InverseTapered",
		RollOffMinDistance = 10,
		RollOffMaxDistance = 100,
	},
}

return Config
