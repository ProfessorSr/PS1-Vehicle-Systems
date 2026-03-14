local Config = {}

-- Shared vehicle bootstrap/container names.
Config.SeatName = "DriveSeat"
Config.RemoteName = "PS1_Event"
Config.StateFolderName = "PS1_State"
Config.ClientGuiName = "PS1_Client"

-- Shared runtime behavior that is not owned by a specific feature plugin.
Config.AutoRunningLightsOnOccupant = false
Config.PostAChassisDelay = 0.35
Config.PostAChassisFrames = 2
Config.DoorKeyMaxDistance = 3

-- Shared interaction keys that are not plugin-owned.
Config.Keybinds = {
	EnterVehicle = Enum.KeyCode.R,
	ExitVehicle = Enum.KeyCode.Y,
}

-- Driver/passenger seat access policy consumed by the shared seat binder/runtime layer.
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

-- Shared safety policy consumed by SeatClientBinder.
Config.SeatSafety = {
	PreventHighSpeedEject = true,
	MinSpeedMph = 25,
}

-- Global sound master switch. Individual sound definitions now live inside plugins.
Config.Sounds = {
	Enabled = true,
}

-- Shared low-level debug flags for the runtime/router.
Config.Debug = {
	ReverseTrace = false,
}

return Config
