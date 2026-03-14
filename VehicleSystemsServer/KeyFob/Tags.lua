local Tags = {}

Tags.Name = "KeyFob"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This plugin is UI-only and does not require CollectionService tags.",
	"It creates a key-fob UI for this specific vehicle and routes button presses through the shared remote.",
	"It is intended to be visible only while the local player is outside this vehicle and in freecam.",
}

return Tags
