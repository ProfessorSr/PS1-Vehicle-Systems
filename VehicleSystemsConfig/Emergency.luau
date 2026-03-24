local Config = {}

Config.Emergency = {
	Enabled = true,
	RequirePower = false,
	FlashRate = 0.12,
	Alternate = true,
	WhiteStrobe = true,
	AmberFlash = true,
}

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

return Config
