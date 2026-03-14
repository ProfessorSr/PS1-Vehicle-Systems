local Config = {}

-- Enables or disables this plugin at load time once plugin-level gating is added.
Config.Enabled = true

-- Target open angle, in degrees, when the sunroof is fully opened.
Config.OpenAngle = -35

-- Servo angular speed used when moving the sunroof hinge.
Config.OpenSpeed = 2.8

-- Maximum servo torque applied to the sunroof hinge.
Config.OpenTorque = 15000

-- Plugin-owned keybinds exposed through the generic client bridge.
Config.Keybinds = {
	ToggleSunroof = Enum.KeyCode.M,
}

return Config
