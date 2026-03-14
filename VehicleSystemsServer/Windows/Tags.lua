local Tags = {}

Tags.Name = "Windows"

Tags.Roles = {
	WindowFL = {
		Root = "PS1_WindowFL_Root",
		Part = "PS1_WindowFL_Part",
		Click = "PS1_Click_WindowFL",
	},
	WindowFR = {
		Root = "PS1_WindowFR_Root",
		Part = "PS1_WindowFR_Part",
		Click = "PS1_Click_WindowFR",
	},
	WindowRL = {
		Root = "PS1_WindowRL_Root",
		Part = "PS1_WindowRL_Part",
		Click = "PS1_Click_WindowRL",
	},
	WindowRR = {
		Root = "PS1_WindowRR_Root",
		Part = "PS1_WindowRR_Part",
		Click = "PS1_Click_WindowRR",
	},
	RearWindowLeft = {
		Root = "PS1_RearWindowLeft_Root",
		Part = "PS1_RearWindowLeft_Part",
		Click = "PS1_Click_RearWindowLeft",
	},
	RearWindowRight = {
		Root = "PS1_RearWindowRight_Root",
		Part = "PS1_RearWindowRight_Part",
		Click = "PS1_Click_RearWindowRight",
	},
}

Tags.AllAction = "ToggleWindowsAll"
Tags.AllClick = "PS1_Click_WindowsAll"

Tags.Optional = {
	SlideFrameAttachment = "PS1_SlideFrame",
	HingePivotAttachment = "PS1_HingePivot",
	ModeAttribute = "PS1_WindowMode",
	OpenDistanceAttribute = "PS1_OpenDistance",
	OpenAngleDegAttribute = "PS1_OpenAngleDeg",
	OpenAngleAxisAttribute = "PS1_OpenAngleAxis",
	OpenAngleAttribute = "PS1_OpenAngle",
	OpenSpeedAttribute = "PS1_OpenSpeed",
	OpenTorqueAttribute = "PS1_OpenTorque",
	TweenTimeAttribute = "PS1_TweenTime",
}

Tags.Instructions = {
	"Tag the main glass part with the matching PS1_Window*_Root or PS1_RearWindow*_Root tag. The root is the part the plugin moves directly.",
	"Tag any extra glass or trim pieces with the matching PS1_Window*_Part or PS1_RearWindow*_Part tag. These extra pieces are welded to the root so the full window assembly moves together.",
	"For Sliding windows, add an attachment named PS1_SlideFrame to the door frame or supporting body part. The attachment axis defines the slide direction and the frame part becomes the Motor6D anchor.",
	"For Hinged windows, add an attachment named PS1_HingePivot to the window root exactly where you want the pop-out hinge to be. That attachment position and axis define where and how the glass rotates.",
	"Place PS1_SlideFrame or PS1_HingePivot exactly where you want the motion reference to live. Bad placement or axis direction will make the window move in the wrong direction.",
	"Optional: tag a clickable part with the matching PS1_Click_Window* or PS1_Click_RearWindow* tag if you want mouse/proximity interaction for that specific window.",
	"Optional: tag a shared clickable part with PS1_Click_WindowsAll if you want one interaction to toggle all windows together.",
	"Optional: set PS1_WindowMode to Sliding or Hinged on a window root to override the plugin config for that one window.",
	"Optional: set PS1_OpenDistance, PS1_OpenAngleDeg, PS1_OpenAngleAxis, PS1_OpenSpeed, or PS1_TweenTime on a sliding window root to override the plugin config for that one window.",
	"Optional: set PS1_OpenAngle, PS1_OpenSpeed, or PS1_OpenTorque on a hinged window root to override the plugin config for that one window.",
}

return Tags
