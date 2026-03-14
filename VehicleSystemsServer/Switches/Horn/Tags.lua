local Tags = {}

Tags.Name = "Horn"
Tags.Action = "SetHorn"

Tags.Required = {}
Tags.Optional = {
	ButtonInteraction = "PS1_Click_Horn",
}

Tags.Instructions = {
	"This plugin currently has no required part tags. Horn behavior is state and audio driven, so it can run without tagging any vehicle parts.",
	"The horn sound itself is declared in this plugin's Config file and is bridged into the generic client audio system.",
	"Optional: tag a horn button part with PS1_Click_Horn if you want a one-shot horn press from a steering-wheel or dash button.",
	"Use PS1_Click_Horn on the actual button mesh or part players should interact with. Each click triggers a short horn pulse using this plugin's Config.ButtonPulseDuration.",
}

return Tags
