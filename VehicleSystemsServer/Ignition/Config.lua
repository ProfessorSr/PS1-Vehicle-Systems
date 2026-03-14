local Config = {}

-- Enables or disables this plugin once plugin-level load gating is added globally.
Config.Enabled = true

-- Time, in seconds, the ignition input must be held after accessories are on before the
-- engine transitions from starting to running.
Config.StartHoldTime = 0.35

-- If true, the engine starts already on when the vehicle boots.
Config.DefaultEngineOn = false

-- Input bindings owned by this plugin. HoldPhase sends "Begin" on key-down and "End" on key-up.
Config.InputBindings = {
	IgnitionInput = {
		KeyCode = Enum.KeyCode.I,
		AlternateKeyCode = Enum.KeyCode.ButtonB,
		Mode = "HoldPhase",
		-- Stop the startup one-shot as soon as the key/button is released.
		StopSounds = {"EngineStart"},
	},
}

-- Plugin-owned sound definitions merged into the generic client sound table.
Config.Sounds = {
	EngineStart = {
		SoundId = "rbxassetid://169394147",
		Volume = 0.8,
	},
}

-- Client audio rules consumed by the generic audio observer.
Config.ClientAudio = {
	{
		Type = "Pulse",
		State = "EngineStartPulse",
		Sound = "EngineStart",
	},
}

return Config
