local Tags = {}

Tags.Name = "AmbientLighting"

Tags.Required = {
	Ambient = "PS1_Interior_Ambient",
}

Tags.Optional = {
	InteriorLightAttachment = "PS1_InteriorLightAttachment",
	PointLightName = "PS1_InteriorPointLight",
	BrightnessAttribute = "PS1_Brightness",
	RangeAttribute = "PS1_Range",
	ColorR = "PS1_ColorR",
	ColorG = "PS1_ColorG",
	ColorB = "PS1_ColorB",
	GlowEnabled = "PS1_GlowEnabled",
}

Tags.Instructions = {
	"Tag each ambient-light part with PS1_Interior_Ambient.",
	"The plugin adds a PointLight to that part and handles glow/material changes like the other light roles.",
	"Use PS1_Brightness or PS1_Range on a tagged part to override the default ambient-light profile for that specific part.",
	"Use PS1_ColorR, PS1_ColorG, and PS1_ColorB on a tagged part to override its ambient-light color.",
	"Use PS1_GlowEnabled = false on a tagged part if you want the PointLight without changing the part material to Neon.",
}

return Tags
