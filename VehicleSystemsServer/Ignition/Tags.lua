local Tags = {}

Tags.Name = "Ignition"

Tags.Actions = {
	IgnitionInput = "Two-stage ignition input",
	ToggleEngine = "Immediate engine toggle",
	SetAccessory = "Direct accessory-state setter",
}

Tags.Instructions = {
	"This plugin does not require any tagged parts in the vehicle model. It owns vehicle accessory state, starting state, engine-on state, and engine-start pulse behavior.",
	"Use the input binding defined in Config.lua for normal two-stage ignition behavior: first press enables accessories, then holding starts the engine.",
	"Other systems should read the shared power states this plugin owns: AccessoryOn, IgnitionStarting, EngineOn, and EngineStartPulse.",
}

return Tags
