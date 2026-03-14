local Config = {}

Config.Enabled = true

Config.Actions = {
	ToggleHVAC = "ToggleHVAC",
	ToggleAC = "ToggleAC",
	ToggleRecirculation = "ToggleRecirculation",
	CycleHVACFanLevel = "CycleHVACFanLevel",
	CycleHVACTemperature = "CycleHVACTemperature",
	CycleHVACVentMode = "CycleHVACVentMode",
}

Config.Keybinds = {
	ToggleHVAC = Enum.KeyCode.Slash,
	ToggleAC = Enum.KeyCode.Semicolon,
	ToggleRecirculation = Enum.KeyCode.Quote,
	CycleHVACFanLevel = Enum.KeyCode.LeftBracket,
	CycleHVACTemperature = Enum.KeyCode.RightBracket,
	CycleHVACVentMode = Enum.KeyCode.BackSlash,
}

Config.StateValues = {
	HVACOn = {ClassName = "BoolValue", Default = false},
	ACOn = {ClassName = "BoolValue", Default = false},
	RecirculationOn = {ClassName = "BoolValue", Default = false},
	HVACFanLevel = {ClassName = "IntValue", Default = 0},
	HVACTemperatureLevel = {ClassName = "IntValue", Default = 2},
	HVACVentMode = {ClassName = "StringValue", Default = "Face"},
}

Config.PowerButton = {
	OffAngle = 0,
	OnAngle = 16,
	Axis = "Z",
}

Config.ACButton = {
	OffAngle = 0,
	OnAngle = 16,
	Axis = "Z",
}

Config.RecirculationButton = {
	OffAngle = 0,
	OnAngle = 16,
	Axis = "Z",
}

Config.FanKnob = {
	MinAngle = 0,
	MaxAngle = 60,
	Axis = "Z",
	MaxLevel = 4,
}

Config.TemperatureKnob = {
	MinAngle = -30,
	MaxAngle = 30,
	Axis = "Z",
	MaxLevel = 4,
}

Config.VentKnob = {
	Modes = {"Face", "Feet", "Defrost"},
	Angles = {
		Face = -24,
		Feet = 0,
		Defrost = 24,
	},
	Axis = "Z",
}

return Config
