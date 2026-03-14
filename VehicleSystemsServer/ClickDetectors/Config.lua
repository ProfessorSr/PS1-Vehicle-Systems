local Config = {}

-- Enables or disables shared click/prompt interaction creation.
Config.Enabled = true

-- Global interaction mode:
-- 0 = disabled
-- 1 = click only
-- 2 = prompt only
-- 3 = click + prompt
Config.InteractionMode = 1

-- Optional per-role numeric overrides. This lets individual plugins or roles use a
-- different interaction mode without changing the global default.
Config.RoleInteractionMode = {}

-- If true, all door-tagged interactions are skipped by this controller.
Config.DisableDoorInteractions = false

-- Maximum mouse-click distance for created ClickDetectors.
Config.MaxActivationDistance = 24

-- If true, interaction parts are forced to CanQuery = true so ray hits work reliably.
Config.ForceCanQuery = true

-- If true, and a plugin interaction resolves no explicit click-tagged parts, the
-- controller is allowed to fall back to that role's root part if one is provided.
Config.UseDoorRootAsFallback = true

-- ProximityPrompt defaults for prompt mode.
Config.PromptActivationDistance = 20
Config.PromptHoldDuration = 0
Config.PromptKey = Enum.KeyCode.R
Config.PromptRequiresLineOfSight = true

-- Optional per-role prompt key overrides.
Config.RolePromptKey = {
	DoorFL = Enum.KeyCode.One,
	DoorFR = Enum.KeyCode.Two,
	DoorRL = Enum.KeyCode.Three,
	DoorRR = Enum.KeyCode.Four,
}

-- If true, the controller adds a SelectionBox to each interactive part for debugging.
Config.VisibleDebug = false

-- Retained for compatibility with existing config expectations even though the current
-- interaction path uses the actual tagged parts instead of proxy hitboxes.
Config.UseProxyHitbox = false
Config.UsePartDimensions = true
Config.ProxySizeMultiplier = Vector3.new(1.05, 1.05, 1.05)
Config.ProxySize = Vector3.new(1.5, 1.5, 1.5)

return Config
