local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Duration, in seconds, for one-shot horn presses triggered by tagged horn buttons.
Config.ButtonPulseDuration = 0.18

-- Input bindings owned by this plugin. HoldBool sends true on key-down and false on key-up.
Config.InputBindings = {
	SetHorn = {
		KeyCode = Enum.KeyCode.H,
		Mode = "HoldBool",
	},
}

-- Plugin-owned sound definitions merged into the generic client sound table.
Config.Sounds = {
	Horn = {
		SoundId = "105097103100514",
		Volume = 0.5,
		Looped = true,
	},
}

-- Client audio rules consumed by the generic audio observer.
Config.ClientAudio = {
	{
		Type = "StateLoop",
		State = "Horn",
		Sound = "Horn",
	},
}

return Config
