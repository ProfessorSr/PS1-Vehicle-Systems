local Config = {}

-- Enables or disables this plugin once plugin-level load gating is added globally.
Config.Enabled = true

-- Shared exterior light profiles used when the plugin creates spotlights on tagged parts.
Config.Lights = {
	DRL = {Brightness = 2.2, Range = 36, Angle = 90, Shadows = false, Color = Color3.fromRGB(255, 245, 230)},
	Low = {Brightness = 3.0, Range = 90, Angle = 115, Shadows = true, Color = Color3.fromRGB(255, 244, 214)},
	High = {Brightness = 4.4, Range = 130, Angle = 125, Shadows = true, Color = Color3.fromRGB(245, 245, 255)},
	Fog = {Brightness = 2.1, Range = 55, Angle = 90, Shadows = false, Color = Color3.fromRGB(255, 237, 181)},
	Brake = {Brightness = 2.2, Range = 22, Angle = 70, Shadows = false, Color = Color3.fromRGB(255, 60, 60)},
	Reverse = {Brightness = 2.2, Range = 22, Angle = 70, Shadows = false, Color = Color3.fromRGB(255, 255, 255)},
	LicensePlate = {Brightness = 1.2, Range = 16, Angle = 80, Shadows = false, Color = Color3.fromRGB(255, 250, 235)},
	Puddle = {Brightness = 1.4, Range = 18, Angle = 95, Shadows = false, Color = Color3.fromRGB(255, 245, 230)},
	Roof = {Brightness = 1.1, Range = 18, Angle = 85, Shadows = false, Color = Color3.fromRGB(255, 180, 90)},
	SideMarker = {Brightness = 0.9, Range = 12, Angle = 70, Shadows = false, Color = Color3.fromRGB(255, 170, 0)},
	Signal = {Brightness = 3.0, Range = 24, Angle = 80, Shadows = false, Color = Color3.fromRGB(255, 170, 0)},
	EmergencyRed = {Brightness = 3.6, Range = 30, Angle = 95, Shadows = false, Color = Color3.fromRGB(255, 40, 40)},
	EmergencyBlue = {Brightness = 3.6, Range = 30, Angle = 95, Shadows = false, Color = Color3.fromRGB(40, 130, 255)},
	EmergencyWhite = {Brightness = 2.4, Range = 22, Angle = 85, Shadows = false, Color = Color3.fromRGB(255, 255, 255)},
	EmergencyAmber = {Brightness = 3.2, Range = 24, Angle = 90, Shadows = false, Color = Color3.fromRGB(255, 170, 0)},
}

-- Interior light profiles for dome and door lights.
Config.InteriorLights = {
	DomeEnabled = true,
	Dome = {Brightness = 1.2, Range = 10, Color = Color3.fromRGB(255, 240, 210)},
	Door = {Brightness = 1.0, Range = 8, Color = Color3.fromRGB(255, 236, 205)},
	WelcomeEnabled = true,
	Welcome = {Brightness = 1.1, Range = 9, Color = Color3.fromRGB(255, 240, 215)},
	EntryOpenStates = {"DoorFL", "DoorFR", "DoorRL", "DoorRR", "DoorSL", "DoorSR"},
	DoorStateTags = {
		DoorFL = "DoorFL",
		DoorFR = "DoorFR",
		DoorRL = "DoorRL",
		DoorRR = "DoorRR",
	},
}

-- Reflector behavior for low/high/fog/brake/reverse/signal roles.
Config.Reflectors = {
	Enabled = true,
	Material = Enum.Material.SmoothPlastic,
	Reflectance = 0.35,
	UseRoleColors = true,
	LowColor = Color3.fromRGB(255, 244, 214),
	HighColor = Color3.fromRGB(245, 245, 255),
	FogColor = Color3.fromRGB(255, 237, 181),
	BrakeColor = Color3.fromRGB(255, 60, 60),
	ReverseColor = Color3.fromRGB(255, 255, 255),
	SignalColor = Color3.fromRGB(255, 170, 0),
}

-- Shared lighting behavior flags.
Config.Shared = {
	IndicatorFlashRate = 0.32,
	AutoRunningLightsOnOccupant = false,
	LowBeamsFollowRunning = false,
	DRLOnWithPower = true,
}

-- Emergency light behavior and flash timing.
Config.Emergency = {
	Enabled = true,
	RequirePower = false,
	FlashRate = 0.12,
	Alternate = true,
	WhiteStrobe = true,
	AmberFlash = true,
}

-- Emergency palettes used by the emergency-light mapper.
Config.EmergencyThemes = {
	Police = {
		Color3.fromRGB(255, 30, 30),
		Color3.fromRGB(40, 130, 255),
		Color3.fromRGB(255, 255, 255),
	},
	Ambulance = {
		Color3.fromRGB(255, 30, 30),
		Color3.fromRGB(255, 255, 255),
	},
	Firetruck = {
		Color3.fromRGB(255, 35, 35),
		Color3.fromRGB(255, 170, 0),
		Color3.fromRGB(255, 255, 255),
	},
}

-- Lighting-owned sound definitions merged into the generic client sound table.
Config.Sounds = {
	Indicator = {SoundId = "115619500829762", Volume = 0.45},
	EmergencySirenType = "Auto", -- Auto | Police | Ambulance | Firetruck
	EmergencySirenPolice = {SoundId = "", Volume = 0.6, Looped = true},
	EmergencySirenAmbulance = {SoundId = "", Volume = 0.6, Looped = true},
	EmergencySirenFiretruck = {SoundId = "", Volume = 0.6, Looped = true},
}

-- Client audio rules consumed by the generic client audio observer.
Config.ClientAudio = {
	{
		Type = "Pulse",
		State = "IndicatorPulse",
		Sound = "Indicator",
	},
}

return Config
