local Config = {}

Config.Enabled = true

Config.Actions = {
	ToggleAlarmArm = "ToggleAlarmArm",
	ToggleValetMode = "ToggleValetMode",
	ToggleRemoteStart = "ToggleRemoteStart",
}

Config.Keybinds = {
	ToggleAlarmArm = Enum.KeyCode.F7,
	ToggleValetMode = Enum.KeyCode.F6,
	ToggleRemoteStart = Enum.KeyCode.F5,
}

Config.ValetMode = {
	Enabled = true,
}

Config.RemoteStart = {
	Enabled = true,
	RequireAlarmDisarmed = false,
}

Config.TriggerOnDoorOpenWhileArmed = true

return Config
