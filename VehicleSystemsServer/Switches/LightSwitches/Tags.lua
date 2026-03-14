local Tags = {}

Tags.Name = "LightSwitches"

Tags.Actions = {
	CycleHeadlights = "Rotate the main light switch through Off, Parking, Low, and High",
	FlashHighBeams = "Momentarily force the high beams on while the key is held",
	ToggleFog = "Enable or disable the fog lights",
	ToggleEmergency = "Enable or disable the emergency flashers",
}

Tags.HeadlightSwitch = {
	Root = "PS1_LightSwitch_Root",
	Part = "PS1_LightSwitch_Part",
}

Tags.FogControl = {
	Root = "PS1_FogControl_Root",
	Part = "PS1_FogControl_Part",
}

Tags.EmergencyControl = {
	Root = "PS1_EmergencyControl_Root",
	Part = "PS1_EmergencyControl_Part",
}

Tags.Click = {
	Switch = "PS1_Click_LightSwitch",
	Flash = "PS1_Click_HighBeamFlash",
	Fog = "PS1_Click_FogLights",
	Emergency = "PS1_Click_Emergency",
}

Tags.Optional = {
	PivotAttachment = "PS1_MotorPivot",
	HeadlightOffAngleAttribute = "PS1_OffAngle",
	HeadlightParkingAngleAttribute = "PS1_ParkingAngle",
	HeadlightLowAngleAttribute = "PS1_LowAngle",
	HeadlightHighAngleAttribute = "PS1_HighAngle",
	HeadlightAxisAttribute = "PS1_Axis",
	FogOffAngleAttribute = "PS1_FogOffAngle",
	FogOnAngleAttribute = "PS1_FogOnAngle",
	FogAxisAttribute = "PS1_FogAxis",
	EmergencyOffAngleAttribute = "PS1_EmergencyOffAngle",
	EmergencyOnAngleAttribute = "PS1_EmergencyOnAngle",
	EmergencyAxisAttribute = "PS1_EmergencyAxis",
}

Tags.Instructions = {
	"Tag the main headlight-switch body with PS1_LightSwitch_Root and any extra trim pieces that should move with it as PS1_LightSwitch_Part. All _Part pieces are welded to the root so the whole switch rotates as one assembly.",
	"Tag the fog control body with PS1_FogControl_Root and any extra fog-control pieces with PS1_FogControl_Part. The plugin welds all _Part pieces to the root so the control moves as one assembly.",
	"Tag the emergency control body with PS1_EmergencyControl_Root and any extra emergency-control pieces with PS1_EmergencyControl_Part. The plugin welds all _Part pieces to the root so the control moves as one assembly.",
	"Add an attachment named PS1_MotorPivot to each control root exactly where you want that control to rotate. The plugin uses that attachment to place the Motor6D pivot, so attachment position and orientation determine the final rotation point.",
	"Use each root part as the actual moving control body. If a root's center is not the real pivot, the PS1_MotorPivot attachment is what fixes that and gives you the correct rotation location.",
	"Optional: tag a clickable part with PS1_Click_LightSwitch if you want click interaction to cycle the switch. Keybinds remain the primary interaction path even if click detection is disabled.",
	"Optional: tag a clickable part with PS1_Click_HighBeamFlash if you want a one-shot flash button. This is optional because the primary flash interaction is the keybind hold.",
	"Optional: tag a clickable part with PS1_Click_FogLights if you want click interaction to toggle fog lights. This is optional because the primary interaction is still the keybind.",
	"Optional: tag a clickable part with PS1_Click_Emergency if you want click interaction to toggle the emergency control. This is optional because the primary interaction is still the keybind.",
	"Optional: set PS1_OffAngle, PS1_ParkingAngle, PS1_LowAngle, or PS1_HighAngle on the headlight-switch root to override the config for that specific vehicle.",
	"Optional: set PS1_Axis on the headlight-switch root to X, Y, or Z if the switch needs to rotate on a different axis than the config default.",
	"Optional: set PS1_FogOffAngle, PS1_FogOnAngle, or PS1_FogAxis on the fog-control root to override the default fog-control motion for that specific vehicle.",
	"Optional: set PS1_EmergencyOffAngle, PS1_EmergencyOnAngle, or PS1_EmergencyAxis on the emergency-control root to override the default emergency-control motion for that specific vehicle.",
}

return Tags
