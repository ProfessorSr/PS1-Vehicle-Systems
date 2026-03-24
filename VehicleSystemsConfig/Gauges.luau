local Config = {}

Config.Gauges = {
	SpeedUnit = "MPH",
	StudsPerSecondToMph = 0.681818,
	IdleRPM = 800,
	MaxRPM = 7000,
}

Config.GaugeCalibration = {
	MaxSpeedMph = 0,
	MaxRPM = 0,
}

Config.GaugeNeedles3D = {
	Enabled = true,
	AngularSpeed = 20,
	ServoMaxTorque = 12000,
	SpeedUnit = "MPH",
	UseCurrentAsZero = true,
	Speed = {
		MinAngle = -0,
		MaxAngle = -180,
		MaxValue = 140,
		Smoothing = 0.12,
	},
	RPM = {
		MinAngle = 0,
		MaxAngle = -300,
		MaxValue = 8400,
		Smoothing = 0.12,
	},
	Fuel = {
		MinAngle = -110,
		MaxAngle = 110,
		MaxValue = 100,
		Smoothing = 0.2,
	},
	Temp = {
		MinAngle = -110,
		MaxAngle = 110,
		MaxValue = 260,
		Smoothing = 0.2,
	},
}

return Config
