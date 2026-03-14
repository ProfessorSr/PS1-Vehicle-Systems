local Config = {}

-- Enables or disables this plugin once plugin-level load gating is added globally.
Config.Enabled = true

-- Keybinds owned by the light-switch plugin.
Config.Keybinds = {
	-- Cycle the main light switch through Off, Parking, Low, and High.
	CycleHeadlights = Enum.KeyCode.L,
	-- Toggle the fog lights on or off.
	ToggleFog = Enum.KeyCode.F,
	-- Toggle emergency flashers on or off.
	ToggleEmergency = Enum.KeyCode.B,
}

-- Hold-phase input bindings owned by this plugin.
Config.InputBindings = {
	FlashHighBeams = {
		-- Hold this key to momentarily force the high beams on.
		KeyCode = Enum.KeyCode.H,
		Mode = "HoldPhase",
	},
}

-- Shared state values published by the light-switch plugin.
Config.StateValues = {
	HeadlightMode = {ClassName = "IntValue", Default = 0},
	HighBeamFlash = {ClassName = "BoolValue", Default = false},
	Fog = {ClassName = "BoolValue", Default = false},
	EmergencyOn = {ClassName = "BoolValue", Default = false},
}

-- Optional one-shot click pulse length for a flash-to-pass button.
Config.HeadlightSwitch = {
	-- Optional one-shot click pulse length for a flash-to-pass button.
	ButtonFlashDuration = 0.2,

	-- Angle, in degrees, for the Off position.
	OffAngle = 0,
	-- Angle, in degrees, for the Parking position.
	ParkingAngle = 18,
	-- Angle, in degrees, for the Low-beam position.
	LowAngle = 36,
	-- Angle, in degrees, for the High-beam position.
	HighAngle = 54,
	-- Axis used when rotating the light switch via Motor6D.Transform.
	Axis = "Z",
}

Config.FogControl = {
	-- Angle used when the fog switch is off.
	OffAngle = 0,
	-- Angle used when the fog switch is on.
	OnAngle = 16,
	-- Axis used when rotating the fog control.
	Axis = "Z",
}

Config.EmergencyControl = {
	-- Angle used when the emergency control is off.
	OffAngle = 0,
	-- Angle used when the emergency control is on.
	OnAngle = 16,
	-- Axis used when rotating the emergency control.
	Axis = "Z",
	-- If true, the emergency control can only be toggled while the vehicle has power.
	RequirePower = false,
}

return Config
