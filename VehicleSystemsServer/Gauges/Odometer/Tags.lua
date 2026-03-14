local Tags = {}

Tags.Name = "Odometer"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This feature is state-driven and does not require CollectionService tags.",
	"It tracks total odometer mileage and a resettable trip meter from shared vehicle speed state.",
	"Consumers should read OdometerMiles and TripMiles from shared state or vehicle attributes.",
}

return Tags
