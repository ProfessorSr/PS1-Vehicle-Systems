local Tags = {}

Tags.Name = "HVAC"

Tags.Required = {
	PowerRoot = "PS1_HVACPower_Root",
	PowerPart = "PS1_HVACPower_Part",
	ACRoot = "PS1_HVACAC_Root",
	ACPart = "PS1_HVACAC_Part",
	RecirculationRoot = "PS1_HVACRecirculation_Root",
	RecirculationPart = "PS1_HVACRecirculation_Part",
	FanRoot = "PS1_HVACFan_Root",
	FanPart = "PS1_HVACFan_Part",
	TemperatureRoot = "PS1_HVACTemperature_Root",
	TemperaturePart = "PS1_HVACTemperature_Part",
	VentRoot = "PS1_HVACVent_Root",
	VentPart = "PS1_HVACVent_Part",
}

Tags.Click = {
	Power = "PS1_Click_HVACPower",
	AC = "PS1_Click_HVACAC",
	Recirculation = "PS1_Click_HVACRecirculation",
	Fan = "PS1_Click_HVACFan",
	Temperature = "PS1_Click_HVACTemperature",
	Vent = "PS1_Click_HVACVent",
}

Tags.Optional = {
	PivotAttachment = "PS1_MotorPivot",
	PowerOffAngle = "PS1_HVACPowerOffAngle",
	PowerOnAngle = "PS1_HVACPowerOnAngle",
	PowerAxis = "PS1_HVACPowerAxis",
	ACOffAngle = "PS1_HVACACOffAngle",
	ACOnAngle = "PS1_HVACACOnAngle",
	ACAxis = "PS1_HVACACAxis",
	RecircOffAngle = "PS1_HVACRecircOffAngle",
	RecircOnAngle = "PS1_HVACRecircOnAngle",
	RecircAxis = "PS1_HVACRecircAxis",
	FanAxis = "PS1_HVACFanAxis",
	TemperatureAxis = "PS1_HVACTemperatureAxis",
	VentAxis = "PS1_HVACVentAxis",
}

Tags.Instructions = {
	"Tag each HVAC control root with its matching *_Root tag and any extra moving trim pieces with the matching *_Part tag. All _Part pieces are welded to the root so the control moves as one assembly.",
	"Add an attachment named PS1_MotorPivot to each control root exactly where you want that control to rotate. The plugin uses that attachment to place the Motor6D pivot.",
	"HVAC publishes shared state only: HVACOn, ACOn, RecirculationOn, HVACFanLevel, HVACTemperatureLevel, and HVACVentMode.",
	"Optional click tags can be added for each control, but keybinds remain the primary interaction path.",
}

return Tags
