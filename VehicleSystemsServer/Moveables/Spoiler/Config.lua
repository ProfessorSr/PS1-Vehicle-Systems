local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Active or user-controlled spoiler deployment.
Config.OpenAngle = 35
Config.OpenSpeed = 2.5
Config.OpenTorque = 18000

Config.Keybinds = {
	ToggleSpoiler = Enum.KeyCode.B,
}

return Config
