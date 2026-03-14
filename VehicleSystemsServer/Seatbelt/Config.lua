local Config = {}

Config.Enabled = true

Config.Seats = {
	DriverSeatName = "DriveSeat",
	FrontPassengerSeatName = "FRPassSeat",
}

Config.Actions = {
	ToggleSeatbelt = "ToggleSeatbelt",
}

Config.Keybinds = {
	ToggleSeatbelt = Enum.KeyCode.U,
}

Config.SeatScopedActionsBySeatName = {
	DriveSeat = {
		ToggleSeatbelt = true,
	},
	FRPassSeat = {
		ToggleSeatbelt = true,
	},
}

Config.Sounds = {
	SeatbeltChime = {
		SoundId = "rbxassetid://87411133131204",
		Volume = 0.2,
		Looped = true,
	},
}

Config.ClientAudio = {
	{
		Type = "StateLoop",
		State = "SeatbeltChime",
		Sound = "SeatbeltChime",
	},
}

return Config
