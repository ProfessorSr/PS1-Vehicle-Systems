local Config = {}

Config.Lights = {
	Low = {Brightness = 3.0, Range = 90, Angle = 115, Shadows = true, Color = Color3.fromRGB(255, 244, 214)},
	High = {Brightness = 4.4, Range = 130, Angle = 125, Shadows = true, Color = Color3.fromRGB(245, 245, 255)},
	Fog = {Brightness = 2.1, Range = 55, Angle = 90, Shadows = false, Color = Color3.fromRGB(255, 237, 181)},
	Brake = {Brightness = 2.2, Range = 22, Angle = 70, Shadows = false, Color = Color3.fromRGB(255, 60, 60)},
	Reverse = {Brightness = 2.2, Range = 22, Angle = 70, Shadows = false, Color = Color3.fromRGB(255, 255, 255)},
	Signal = {Brightness = 3.0, Range = 24, Angle = 80, Shadows = false, Color = Color3.fromRGB(255, 170, 0)},
	EmergencyRed = {Brightness = 3.6, Range = 30, Angle = 95, Shadows = false, Color = Color3.fromRGB(255, 40, 40)},
	EmergencyBlue = {Brightness = 3.6, Range = 30, Angle = 95, Shadows = false, Color = Color3.fromRGB(40, 130, 255)},
	EmergencyWhite = {Brightness = 2.4, Range = 22, Angle = 85, Shadows = false, Color = Color3.fromRGB(255, 255, 255)},
	EmergencyAmber = {Brightness = 3.2, Range = 24, Angle = 90, Shadows = false, Color = Color3.fromRGB(255, 170, 0)},
}

Config.InteriorLights = {
	DomeEnabled = true,
	Dome = {Brightness = 1.2, Range = 10, Color = Color3.fromRGB(255, 240, 210)},
	Door = {Brightness = 1.0, Range = 8, Color = Color3.fromRGB(255, 236, 205)},
}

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

return Config
