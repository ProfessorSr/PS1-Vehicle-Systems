local Tags = {}

Tags.Name = "VehicleAlarm"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This feature is state-driven and does not require CollectionService tags.",
	"It owns alarm arm state, valet mode, and remote-start state.",
	"Door-open shared state is observed to trigger the alarm when armed.",
}

return Tags
