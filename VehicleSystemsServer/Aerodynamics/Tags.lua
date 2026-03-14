local Tags = {}

Tags.Name = "Aerodynamics"

Tags.Required = {
	WeightPart = "Body/#Weight",
}

Tags.Optional = {
	DragPart = "Body/Aerodynamics/Drag",
	DownforceFrontPart = "Body/Aerodynamics/DownforceF",
	DownforceRearPart = "Body/Aerodynamics/DownforceR",
}

Tags.Instructions = {
	"This plugin does not use CollectionService tags. It looks for named parts inside the vehicle model.",
	"Required: Body/#Weight must exist. This is the fallback force anchor and the parent for wind/body sounds.",
	"Optional: add Body/Aerodynamics/Drag, Body/Aerodynamics/DownforceF, and Body/Aerodynamics/DownforceR if you want drag and downforce applied from more specific points on the chassis.",
	"If those optional parts are missing, the plugin falls back to Body/#Weight and still works.",
	"Use Config.UseWeight = true if you want to force all aerodynamic forces to use Body/#Weight even when the optional helper parts exist.",
}

return Tags
