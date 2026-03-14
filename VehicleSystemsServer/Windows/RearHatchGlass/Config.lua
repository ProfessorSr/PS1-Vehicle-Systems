local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Rear hatch glass opens separately from the main hatch.
Config.OpenAngle = 55
Config.OpenSpeed = 2.5
Config.OpenTorque = 12000

Config.Keybinds = {
	ToggleRearHatchGlass = Enum.KeyCode.G,
}

return Config
