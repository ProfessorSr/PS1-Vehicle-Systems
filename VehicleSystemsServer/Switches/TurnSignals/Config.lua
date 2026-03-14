local Config = {}

-- Enables or disables this plugin once plugin-level load gating is added globally.
Config.Enabled = true

-- Plugin-owned keybinds for signal state changes.
Config.Keybinds = {
	-- Toggle the stalk down into the left-turn position. Press again to return to neutral.
	ToggleLeftSignal = Enum.KeyCode.Z,
	-- Toggle the stalk up into the right-turn position. Press again to return to neutral.
	ToggleRightSignal = Enum.KeyCode.C,
	-- Toggle hazards. Hazards keep the stalk in neutral and let lighting handle the blink output.
	ToggleHazards = Enum.KeyCode.X,
}

-- These actions require vehicle power before they can be sent from the client.
Config.PowerActions = {
	ToggleLeftSignal = true,
	ToggleRightSignal = true,
	ToggleHazards = true,
}

-- Static state values published by this plugin. Lighting and other systems read these values.
Config.StateValues = {
	TurnSignalState = {ClassName = "StringValue", Default = "Neutral"},
	SignalLeft = {ClassName = "BoolValue", Default = false},
	SignalRight = {ClassName = "BoolValue", Default = false},
	Hazard = {ClassName = "BoolValue", Default = false},
	IndicatorPulse = {ClassName = "BoolValue", Default = false},
}

-- Interior stalk motion config.
Config.Handle = {
	-- Angle, in degrees, for the neutral/center stalk position.
	NeutralAngle = 0,
	-- Angle, in degrees, for the left signal position. Negative values usually rotate the stalk down.
	LeftAngle = -18,
	-- Angle, in degrees, for the right signal position. Positive values usually rotate the stalk up.
	RightAngle = 18,
	-- Axis used when rotating the stalk via Motor6D.Transform.
	Axis = "Z",
}

return Config
