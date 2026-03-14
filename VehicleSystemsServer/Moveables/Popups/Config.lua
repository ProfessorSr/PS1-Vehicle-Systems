local Config = {}

-- Enables or disables this plugin at load time once plugin-level gating is added.
Config.Enabled = true

-- If true, popup headlights follow headlight state automatically instead of only the popup toggle state.
Config.AutoOnHeadlights = false

-- Plugin-owned keybinds exposed through the generic client bridge.
Config.Keybinds = {
	TogglePopups = Enum.KeyCode.P,
}

-- Per-role hinge settings for the left and right popup assemblies.
Config.Openables = {
	PopupLeft = {
		-- Target open angle, in degrees, for the left popup.
		OpenAngle = 45,
		-- Servo angular speed used for the left popup hinge.
		OpenSpeed = 3.0,
		-- Maximum servo torque applied to the left popup hinge.
		OpenTorque = 20000,
	},
	PopupRight = {
		-- Target open angle, in degrees, for the right popup.
		OpenAngle = -45,
		-- Servo angular speed used for the right popup hinge.
		OpenSpeed = 3.0,
		-- Maximum servo torque applied to the right popup hinge.
		OpenTorque = 20000,
	},
}

-- Actions listed here require vehicle power on the client before they are sent to the server.
Config.PowerActions = {
	TogglePopups = true,
}

return Config
