local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Adjustment step, in degrees, applied for each directional action.
Config.StepDegrees = 2.5

-- Side-to-side mirror swing limits.
Config.Yaw = {
	Min = -20,
	Max = 20,
}

-- Up/down mirror tilt limits.
Config.Pitch = {
	Min = -15,
	Max = 15,
}

-- Default selected side when the vehicle boots.
Config.DefaultSide = "L"

-- Input actions are driven by HUD buttons for now. Keybinds can be added later without
-- changing the core plugin structure.
Config.Actions = {
	SelectMirrorLeft = "SelectMirrorLeft",
	SelectMirrorRight = "SelectMirrorRight",
	AdjustMirrorUp = "AdjustMirrorUp",
	AdjustMirrorDown = "AdjustMirrorDown",
	AdjustMirrorLeft = "AdjustMirrorLeft",
	AdjustMirrorRight = "AdjustMirrorRight",
}

-- Tow-mirror fold/extend support belongs to the mirror domain.
-- This is documented here so extension/folding does not live in a separate plugin.
Config.TowMirrors = {
	Enabled = true,
	StepDegrees = 5,
	Min = 0,
	Max = 30,
	Actions = {
		ToggleTowMirrors = "ToggleTowMirrors",
	},
}

return Config
