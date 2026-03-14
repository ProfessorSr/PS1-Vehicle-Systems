local Config = {}

-- Enables or disables this plugin at load time once plugin-level gating is added.
Config.Enabled = true

-- Target open angle, in degrees, when the trunk is fully opened.
Config.OpenAngle = -60

-- Servo angular speed used when moving the trunk hinge.
Config.OpenSpeed = 3.0

-- Maximum servo torque applied to the trunk hinge.
Config.OpenTorque = 20000

-- Plugin-owned keybinds exposed through the generic client bridge.
Config.Keybinds = {
	ToggleTrunk = Enum.KeyCode.G,
}

-- Plugin-owned sounds exposed through the generic sound bridge.
Config.Sounds = {
	TrunkPop = {
		-- One-shot sound played when the trunk opens.
		SoundId = "8646897783",
		Volume = 0.5,
	},
	TrunkClose = {
		-- One-shot sound played when the trunk transitions from open to closed.
		SoundId = "132523351027438",
		Volume = 0.5,
	},
}

-- Client audio rules consumed by the generic client audio observer.
Config.ClientAudio = {
	{
		-- Play the configured sound whenever the TrunkPulse counter increments.
		Type = "Pulse",
		State = "TrunkPulse",
		Sound = "TrunkPop",
	},
	{
		-- Play the configured sound when the Trunk state changes from true to false.
		Type = "TransitionFalse",
		State = "Trunk",
		Sound = "TrunkClose",
	},
}

return Config
