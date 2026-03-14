local Tags = {}

Tags.Name = "VehicleDamage"

Tags.Required = {}
Tags.Optional = {}

Tags.Instructions = {
	"This plugin does not use CollectionService tags. It is state-driven and watches sudden speed loss to estimate crash damage.",
	"It creates and owns the VehicleDamage and TireWear state values directly.",
	"If enabled, it can also reduce TireWear and EngineWear when an impact is detected.",
	"All tuning lives in this plugin's Config file so damage behavior can be changed without editing runtime code.",
}

return Tags
