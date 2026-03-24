local Config = {}

Config.Sounds = {
	Enabled = true,
	EngineStart = {SoundId = "rbxassetid://169394147", Volume = 0.8},
	EngineIdle = {SoundId = "rbxassetid://5226685480", Volume = 0.35, Looped = true},
	EngineRev = {SoundId = "", Volume = 0.3, Looped = true},
	ExhaustRumble = {SoundId = "rbxassetid://1489232045", Volume = 0.28, Looped = true},
	Reverse = {SoundId = "rbxassetid://404779487", Volume = 0.35, Looped = true},
	Turbo = {SoundId = "rbxassetid://240323039", Volume = 0.35, Looped = true},
	Shift = {SoundId = "", Volume = 0.5},
	Indicator = {SoundId = "", Volume = 0.45},
	DoorChime = {SoundId = "", Volume = 0.45},
	DoorLock = {SoundId = "132523351027438", Volume = 0.45},
	DoorUnlock = {SoundId = "132523351027438", Volume = 0.45},
	Horn = {SoundId = "", Volume = 0.5, Looped = true},
}

return Config
