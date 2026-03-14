local Config = {}

-- Enables or disables this plugin once plugin-level load gating is applied globally.
Config.Enabled = true

-- Prevents rapid repeat toggles from fighting each other.
Config.ToggleDebounce = 0.2

-- Keybinds owned by the door plugin. These are bridged generically to the client.
Config.Keybinds = {
	ToggleDoorFL = Enum.KeyCode.One,
	ToggleDoorFR = Enum.KeyCode.Two,
	ToggleDoorRL = Enum.KeyCode.Three,
	ToggleDoorRR = Enum.KeyCode.Four,
	ToggleDoorSL = Enum.KeyCode.Nine,
	ToggleDoorSR = Enum.KeyCode.Zero,
	ToggleGasDoor = Enum.KeyCode.O,
}

-- Seat and entry metadata owned by the door plugin.
-- DriverRole determines which door the driver uses by default.
-- AuthorizationWindowSeconds is how long a seat entry/exit authorization stays valid after the plugin grants it.
-- MaxEnterDistance limits how close a character must be to a matching open door before a seat entry request is allowed.
-- SeatByRole maps a door role to the seat that door should authorize.
-- RoleBySeatName maps a seat name back to its matching door role.
-- ExitDirectionByRole controls which side of the seat a character exits on. Negative is left, positive is right.
Config.SeatAccess = {
	DriverRole = "DoorFL",
	AuthorizationWindowSeconds = 1.0,
	MaxEnterDistance = 10,
	SeatByRole = {
		DoorFR = "FRPassSeat",
		DoorRL = "RLPassSeat",
		DoorRR = "RRPassSeat",
	},
	RoleBySeatName = {
		DriveSeat = "DoorFL",
		FRPassSeat = "DoorFR",
		RLPassSeat = "DoorRL",
		RRPassSeat = "DoorRR",
	},
	ExitDirectionByRole = {
		DoorFL = -1,
		DoorFR = 1,
		DoorRL = -1,
		DoorRR = 1,
		DoorSL = -1,
		DoorSR = 1,
	},
}

-- Sound assets owned by this plugin. These are merged into the generic client sound table.
Config.Sounds = {
	DoorChime = {SoundId = "rbxassetid://87411133131204", Volume = 0.25, Looped = true},
	DoorLock = {SoundId = "132523351027438", Volume = 0.45},
	DoorUnlock = {SoundId = "132523351027438", Volume = 0.45},
	DoorClose = {SoundId = "", Volume = 0.45},
}

-- Client audio rules consumed by the generic client observer.
Config.ClientAudio = {
	{
		Type = "TransitionTrue",
		State = "DoorLocked",
		Sound = "DoorLock",
	},
	{
		Type = "TransitionFalse",
		State = "DoorLocked",
		Sound = "DoorUnlock",
	},
	{
		Type = "AnyTrueLoop",
		States = "DoorFL,DoorFR,DoorRL,DoorRR,DoorSL,DoorSR",
		Sound = "DoorChime",
	},
	{
		Type = "AllFalseTransition",
		States = "DoorFL,DoorFR,DoorRL,DoorRR,DoorSL,DoorSR",
		Sound = "DoorClose",
	},
}

-- Per-door motion settings. Hinged doors rotate around a hinge pivot attachment.
-- Sliding doors animate from a frame attachment using a Motor6D.
Config.Roles = {
	DoorFL = {
		Type = "Hinged",
		OpenAngle = -65,
		OpenSpeed = 3.0,
		OpenTorque = 20000,
	},
	DoorFR = {
		Type = "Hinged",
		OpenAngle = -65,
		OpenSpeed = 3.0,
		OpenTorque = 20000,
	},
	DoorRL = {
		Type = "Hinged",
		OpenAngle = 65,
		OpenSpeed = 3.0,
		OpenTorque = 20000,
	},
	DoorRR = {
		Type = "Hinged",
		OpenAngle = 65,
		OpenSpeed = 3.0,
		OpenTorque = 20000,
	},
	DoorSL = {
		Type = "Sliding",
		OpenDistance = -1.4,
		OpenAngleDeg = 0,
		OpenAngleAxis = "Y",
		Speed = 2.8,
		TweenTime = nil,
	},
	DoorSR = {
		Type = "Sliding",
		OpenDistance = 1.4,
		OpenAngleDeg = 0,
		OpenAngleAxis = "Y",
		Speed = 2.8,
		TweenTime = nil,
	},
	GasDoor = {
		Type = "Hinged",
		OpenAngle = 80,
		OpenSpeed = 4.0,
		OpenTorque = 8000,
	},
}

return Config
