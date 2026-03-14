local Config = {}

Config.Enabled = true

Config.Actions = {
	CycleTurboMode = "CycleTurboMode",
	ToggleTurboOverboost = "ToggleTurboOverboost",
}

Config.Keybinds = {
	CycleTurboMode = Enum.KeyCode.Equals,
	ToggleTurboOverboost = Enum.KeyCode.Minus,
}

Config.StateValues = {
	TurboMode = {ClassName = "StringValue", Default = "Normal"},
	TurboOverboost = {ClassName = "BoolValue", Default = false},
}

Config.ModeSwitch = {
	Modes = {"Eco", "Normal", "Sport"},
	Angles = {
		Eco = -18,
		Normal = 0,
		Sport = 18,
	},
	Axis = "Z",
}

Config.OverboostSwitch = {
	OffAngle = 0,
	OnAngle = 16,
	Axis = "Z",
}

return Config
