local Tags = {}

Tags.Name = "TurnSignals"

Tags.Actions = {
	ToggleLeftSignal = "Move stalk to the left-turn position",
	ToggleRightSignal = "Move stalk to the right-turn position",
	ToggleHazards = "Enable or disable hazards while keeping the stalk neutral",
}

Tags.Handle = {
	Root = "PS1_TurnSignalHandle_Root",
	Part = "PS1_TurnSignalHandle_Part",
}

Tags.Optional = {
	PivotAttachment = "PS1_MotorPivot",
	NeutralAngleAttribute = "PS1_NeutralAngle",
	LeftAngleAttribute = "PS1_LeftAngle",
	RightAngleAttribute = "PS1_RightAngle",
	AxisAttribute = "PS1_Axis",
}

Tags.Instructions = {
	"Tag the main turn-signal stalk part with PS1_TurnSignalHandle_Root and any extra stalk pieces with PS1_TurnSignalHandle_Part. All _Part pieces are welded to the root so the whole stalk assembly moves as one unit.",
	"Add an attachment named PS1_MotorPivot to the root exactly where you want the stalk to pivot. The plugin uses that attachment to place the Motor6D pivot, so attachment position and orientation determine how the stalk rotates.",
	"Use the root part as the moving stalk body. If the root's center is not the actual pivot, the PS1_MotorPivot attachment is what fixes that and gives you the correct rotation point.",
	"Optional: set PS1_NeutralAngle, PS1_LeftAngle, or PS1_RightAngle on the handle root to override the config for that specific vehicle.",
	"Optional: set PS1_Axis on the handle root to X, Y, or Z if the stalk needs to rotate on a different axis than the config default.",
}

return Tags
