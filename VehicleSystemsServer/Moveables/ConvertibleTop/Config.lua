local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Convertible top open/close system.
Config.OpenAngle = -90
Config.OpenSpeed = 1.8
Config.OpenTorque = 30000

Config.Keybinds = {
	ToggleConvertibleTop = Enum.KeyCode.N,
}

return Config
