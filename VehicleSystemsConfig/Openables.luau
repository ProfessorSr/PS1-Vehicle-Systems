local Config = {}

Config.OpenableDefaults = {
	DoorFL = -65,
	DoorFR = -65,
	DoorRL = 65,
	DoorRR = 65,
	DoorSL = 0,
	DoorSR = 0,
	WindowFL = -35,
	WindowFR = 35,
	WindowRL = -35,
	WindowRR = 35,
	Hood = 55,
	Trunk = -60,
	PopupLeft = 45,
	PopupRight = -45,
	WiperLeft = -5,
	WiperRight = 5,
}

Config.OpenableSpeed = 3.0
Config.OpenableTorque = 20000

Config.WindowSlide = {
	OpenDistance = 1.8,
	Speed = 2.8,
	MaxForce = 20000,
	OpenAngleDeg = 30,
	OpenAngleAxis = "Z",
	TweenTime = nil,
	PerWindow = {
		WindowFL = {OpenDistance = 1.8, OpenAngleDeg = 25, OpenAngleAxis = "Z", Speed = 2.8},
		WindowFR = {OpenDistance = 1.8, OpenAngleDeg = -25, OpenAngleAxis = "Z", Speed = 2.8},
		WindowRL = {OpenDistance = 1.8, OpenAngleDeg = 25, OpenAngleAxis = "Z", Speed = 2.8},
		WindowRR = {OpenDistance = 1.8, OpenAngleDeg = -25, OpenAngleAxis = "Z", Speed = 2.8},
	},
}

Config.SlidingDoors = {
	OpenDistance = 1.4,
	OpenAngleDeg = 0,
	OpenAngleAxis = "Y",
	Speed = 2.8,
	TweenTime = nil,
	PerDoor = {
		DoorSL = {OpenDistance = -1.4, OpenAngleDeg = 0, OpenAngleAxis = "Y", Speed = 2.8},
		DoorSR = {OpenDistance = 1.4, OpenAngleDeg = 0, OpenAngleAxis = "Y", Speed = 2.8},
	},
}

Config.Wipers = {
	SweepSpeed = 8.0,
	SweepTorque = 12000,
	StepTime = 0.4,
	Left = {MinAngle = 5, MaxAngle = -75},
	Right = {MinAngle = 5, MaxAngle = -75},
}

return Config
