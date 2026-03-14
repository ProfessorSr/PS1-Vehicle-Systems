local Config = {}

Config.Enabled = true

Config.Actions = {
	ToggleAmbientLighting = "ToggleAmbientLighting",
}

Config.Keybinds = {
	ToggleAmbientLighting = Enum.KeyCode.Period,
}

Config.StateValues = {
	AmbientLightingOn = {ClassName = "BoolValue", Default = true},
}

Config.Switch = {
	OffAngle = 0,
	OnAngle = 16,
	Axis = "Z",
}

return Config
