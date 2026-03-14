local Tags = {}

Tags.Name = "TurboControl"

Tags.Required = {
	ModeRoot = "PS1_TurboMode_Root",
	ModePart = "PS1_TurboMode_Part",
	OverboostRoot = "PS1_TurboOverboost_Root",
	OverboostPart = "PS1_TurboOverboost_Part",
}

Tags.Click = {
	Mode = "PS1_Click_TurboMode",
	Overboost = "PS1_Click_TurboOverboost",
}

Tags.Optional = {
	PivotAttachment = "PS1_MotorPivot",
	ModeAxis = "PS1_TurboModeAxis",
	OverboostOffAngle = "PS1_TurboOverboostOffAngle",
	OverboostOnAngle = "PS1_TurboOverboostOnAngle",
	OverboostAxis = "PS1_TurboOverboostAxis",
}

Tags.Instructions = {
	"Tag the turbo mode selector body with PS1_TurboMode_Root and any extra moving trim pieces with PS1_TurboMode_Part. All _Part pieces are welded to the root so the selector moves as one assembly.",
	"Tag the overboost switch body with PS1_TurboOverboost_Root and any extra moving trim pieces with PS1_TurboOverboost_Part.",
	"Add an attachment named PS1_MotorPivot to each control root exactly where you want that control to rotate. The plugin uses that attachment to place the Motor6D pivot.",
	"TurboControl publishes shared state only: TurboMode and TurboOverboost.",
}

return Tags
