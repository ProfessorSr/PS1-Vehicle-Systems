local Config = {}

-- Enables or disables this plugin at load time once plugin-level gating is added.
Config.Enabled = true

-- Target open angle, in degrees, when the hood is fully opened.
Config.OpenAngle = 55

-- Servo angular speed used when moving the hood hinge.
Config.OpenSpeed = 3.0

-- Maximum servo torque applied to the hood hinge.
Config.OpenTorque = 20000

-- Plugin-owned keybinds exposed through the generic client bridge.
Config.Keybinds = {
	ToggleHood = Enum.KeyCode.T,
}

-- Plugin-owned sounds exposed through the generic sound bridge.
Config.Sounds = {
	HoodClose = {
		-- One-shot sound played when the hood transitions from open to closed.
		SoundId = "132523351027438",
		Volume = 0.5,
	},
}

-- Client audio rules consumed by the generic client audio observer.
Config.ClientAudio = {
	{
		-- Play the configured sound when the Hood state changes from true to false.
		Type = "TransitionFalse",
		State = "Hood",
		Sound = "HoodClose",
	},
}

return Config
