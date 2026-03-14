local Tags = {}

Tags.Name = "ClickDetectors"

Tags.Instructions = {
	"This package is the shared interaction builder. It does not own feature action tags like PS1_Click_Hood or PS1_Click_FogLights. Those remain documented in the individual plugin packages that own those actions.",
	"The package reads plugin-declared click and prompt interaction metadata, finds the tagged parts, and creates ClickDetectors and/or ProximityPrompts based on this package's config.",
	"Use Config.InteractionMode for the global default, then use Config.RoleInteractionMode if specific roles need a different interaction mode than the global default.",
	"Use Config.RolePromptKey when a specific role should show a different keyboard prompt than the shared prompt key.",
	"Enable Config.VisibleDebug if you want a SelectionBox drawn on interactive parts while tuning placement and detection.",
}

return Tags
