local Config = {}

Config.Aerodynamics = {
	Enabled = true,
	UseWeight = false,      -- If true, use Body/#Weight for all forces.
	UseSlipstream = false,  -- Optional and more expensive.

	WindVolume = 0.6,       -- Wind sound volume at 200 km/h.
	BodyVolume = 0.1,       -- Body sound volume at 200 km/h.

	Drag = 0.38,            -- Drag coefficient.
	DragMult = 1.5,         -- Tuning multiplier.
	Slipstream = 70,        -- Drag reduction percent.
	SlipstreamTime = 0.7,   -- Seconds for slipstream trace.
	DownforceF = 73,        -- Front downforce in kgf at 200 km/h.
	DownforceR = 106,       -- Rear downforce in kgf at 200 km/h.

	SimulationRate = 1 / 30,
	DisableFluidForces = true,
}

return Config
