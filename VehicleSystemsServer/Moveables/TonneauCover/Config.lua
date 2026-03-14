local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Bed cover / tonneau cover open and close behavior.
-- This first implementation uses a simple hinge-style open/close flow.

-- Open angle, in degrees, when the cover is fully raised.
Config.OpenAngle = 55

-- Hinge angular speed used by the servo constraint.
Config.OpenSpeed = 2.2

-- Maximum servo torque applied to the tonneau hinge.
Config.OpenTorque = 18000

-- Plugin-owned keybinds.
Config.Keybinds = {
	ToggleTonneauCover = Enum.KeyCode.V,
}

return Config
