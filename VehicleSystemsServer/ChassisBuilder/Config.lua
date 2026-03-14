local Config = {}

Config.Enabled = true
Config.SuspensionFolderName = "PS1_Suspension"
Config.BuilderMode = "Standard"

Config.Instructions = {
	"Enabled: set false to skip chassis/suspension build for this vehicle.",
	"SuspensionFolderName: folder created under the vehicle model for generated parts.",
	"BuilderMode: Standard uses SuspensionBuilder; Advanced uses SuspensionBuilderAdvanced.",
}

Config.SpringDefaults = {
	Stiffness = 5000,
	Damping = 200,
}

return Config
