local Tags = {}

Tags.Name = "SavedSettings"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This feature stores selected shared state values back onto the vehicle model as attributes.",
	"It does not require CollectionService tags.",
	"It is intended for per-vehicle persistence hooks and builder defaults.",
}

return Tags
