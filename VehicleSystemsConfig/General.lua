local Config = {}

Config.SeatName = "DriveSeat"
Config.RemoteName = "VS_Event"
Config.StateFolderName = "VS_State"
Config.ClientGuiName = "VS_Client"

Config.IndicatorFlashRate = 0.32
Config.AutoPopupsOnHeadlights = false
Config.AutoRunningLightsOnOccupant = false
Config.LowBeamsFollowRunning = false
Config.PostAChassisDelay = 0.35
Config.PostAChassisFrames = 2
Config.DoorKeyMaxDistance = 3

Config.ClickDetectors = {
	Enabled = false,
	DisableDoorInteractions = true,
	InteractionMode = 0,
	RoleInteractionMode = {},
	RolePromptKey = {
		DoorFL = Enum.KeyCode.One,
		DoorFR = Enum.KeyCode.Two,
		DoorRL = Enum.KeyCode.Three,
		DoorRR = Enum.KeyCode.Four,
	},
	MaxActivationDistance = 24,
	ForceCanQuery = true,
	UseDoorRootAsFallback = true,
	PromptActivationDistance = 20,
	PromptHoldDuration = 0,
	PromptKey = Enum.KeyCode.R,
	PromptRequiresLineOfSight = true,
	UseProxyHitbox = true,
	UsePartDimensions = true,
	ProxySizeMultiplier = Vector3.new(1.05, 1.05, 1.05),
	ProxySize = Vector3.new(1.5, 1.5, 1.5),
}

Config.Keybinds = {
	CycleHeadlights = Enum.KeyCode.L,
	ToggleFog = Enum.KeyCode.F,
	ToggleLeftSignal = Enum.KeyCode.Z,
	ToggleRightSignal = Enum.KeyCode.C,
	ToggleHazards = Enum.KeyCode.X,
	Horn = Enum.KeyCode.H,
	ToggleEngine = Enum.KeyCode.I,

	ToggleDoorFL = Enum.KeyCode.One,
	ToggleDoorFR = Enum.KeyCode.Two,
	ToggleDoorRL = Enum.KeyCode.Three,
	ToggleDoorRR = Enum.KeyCode.Four,
	ToggleDoorSL = Enum.KeyCode.Nine,
	ToggleDoorSR = Enum.KeyCode.Zero,
	ToggleWindowFL = Enum.KeyCode.Five,
	ToggleWindowFR = Enum.KeyCode.Six,
	ToggleWindowRL = Enum.KeyCode.Seven,
	ToggleWindowRR = Enum.KeyCode.Eight,
	ToggleWindowsAll = Enum.KeyCode.K,
	ToggleTrunk = Enum.KeyCode.G,
	ToggleHood = Enum.KeyCode.T,
	TogglePopups = Enum.KeyCode.P,
	ToggleWipers = Enum.KeyCode.J,
	ToggleEmergency = Enum.KeyCode.B,
	EnterVehicle = Enum.KeyCode.R,
	ExitVehicle = Enum.KeyCode.Y,
}

Config.SeatAccess = {
	DriverDoorRole = "DoorFL",
	AuthorizationWindowSeconds = 1.0,
	MaxEnterDistance = 10,
	DisableSeatTouch = true,
	SeatEnterPromptEnabled = true,
	SeatEnterPromptDistance = 8,
	SeatEnterPromptHoldDuration = 0,
	SeatEnterPromptKey = Enum.KeyCode.R,
	SeatEnterPromptRequiresLineOfSight = false,
	SeatClickEnabled = true,
	SeatClickDistance = 14,
	SeatByDoorRole = {
		DoorFR = "FRPassSeat",
		DoorRL = "RLPassSeat",
		DoorRR = "RRPassSeat",
	},
	DoorBySeatName = {
		DriveSeat = "DoorFL",
		FRPassSeat = "DoorFR",
		RLPassSeat = "DoorRL",
		RRPassSeat = "DoorRR",
	},
}

return Config
