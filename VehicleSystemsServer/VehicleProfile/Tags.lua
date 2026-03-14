local Tags = {}

Tags.Name = "VehicleProfile"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This feature is attribute-driven and does not require CollectionService tags.",
	"Populate vehicle attributes like VIN, Make, Model, Trim, and Year on the vehicle model.",
	"The plugin mirrors those attributes into shared state for UI, saves, and downstream systems.",
}

return Tags
