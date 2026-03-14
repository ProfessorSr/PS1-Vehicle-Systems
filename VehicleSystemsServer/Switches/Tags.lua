local Tags = {}

Tags.Name = "Switches"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This package groups physical vehicle controls that publish shared state for other plugins to consume.",
	"Feature-specific tags and instructions live in the child packages:",
	"- TurnSignals",
	"- LightSwitches",
	"- AmbientLightingSwitches",
	"- HVAC",
	"- TurboControl",
	"- Horn",
}

return Tags
