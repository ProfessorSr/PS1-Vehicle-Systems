local Tags = {}

Tags.Name = "Antenna"

-- Required tags:
-- Tag the moving antenna base/root part with this.
-- This is the part the plugin animates directly.
Tags.Required = {
	Root = "PS1_Antenna_Root",
}

-- Optional tags/attributes:
-- `PS1_Antenna_Part` can be added to extra parts that should be welded to the root.
-- Use this when the visible antenna assembly is made of multiple pieces.
--
-- `PS1_MotorPivot` should be an Attachment placed exactly where the antenna should pivot/move from.
-- If omitted, the root part's current position is used.
--
-- Attributes let a developer override config per vehicle/part.
Tags.Optional = {
	Part = "PS1_Antenna_Part",
	MotorPivot = "PS1_MotorPivot",
	DeployDistance = "PS1_DeployDistance",
	DeployAngle = "PS1_DeployAngleDeg",
	DeployAxis = "PS1_DeployAxis",
}

-- Setup notes:
-- The plugin creates a Motor6D from the seat anchor to the tagged antenna root.
-- Any parts tagged as `PS1_Antenna_Part` are welded to the root so the full antenna assembly moves together.
-- Keep the pivot attachment exactly where you want the extension/tilt to originate.
--
-- This shared system only documents the antenna tags.
-- Click/interaction tags for other features remain documented in those individual plugins.

return Tags
