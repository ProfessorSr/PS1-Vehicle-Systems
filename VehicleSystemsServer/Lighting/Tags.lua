local Tags = {}

Tags.Name = "Lighting"

Tags.Exterior = {
	LightDRL = "PS1_Light_DRL",
	LightLow = "PS1_Light_Low",
	LightHigh = "PS1_Light_High",
	LightFog = "PS1_Light_Fog",
	LightBrake = "PS1_Light_Brake",
	LightReverse = "PS1_Light_Reverse",
	LightLicensePlate = "PS1_Light_LicensePlate",
	LightPuddleLeft = "PS1_Light_PuddleLeft",
	LightPuddleRight = "PS1_Light_PuddleRight",
	LightRoof = "PS1_Light_Roof",
	LightSideMarkerLeft = "PS1_Light_SideMarkerLeft",
	LightSideMarkerRight = "PS1_Light_SideMarkerRight",
	LightSignalLeft = "PS1_Light_SignalLeft",
	LightSignalRight = "PS1_Light_SignalRight",
	LightSignalLeftFront = "PS1_Light_SignalLeft_Front",
	LightSignalRightFront = "PS1_Light_SignalRight_Front",
	LightSignalLeftRear = "PS1_Light_SignalLeft_Rear",
	LightSignalRightRear = "PS1_Light_SignalRight_Rear",
	LightSignalLeftSide = "PS1_Light_SignalLeft_Side",
	LightSignalRightSide = "PS1_Light_SignalRight_Side",
}

Tags.Emergency = {
	LightEmergencyLeft = "PS1_Light_EmergencyLeft",
	LightEmergencyRight = "PS1_Light_EmergencyRight",
	LightEmergencyRed = "PS1_Light_EmergencyRed",
	LightEmergencyBlue = "PS1_Light_EmergencyBlue",
	LightEmergencyWhite = "PS1_Light_EmergencyWhite",
	LightEmergencyAmber = "PS1_Light_EmergencyAmber",
	LightEmergencyPolice = "PS1_Light_Emergency_Police",
	LightEmergencyAmbulance = "PS1_Light_Emergency_Ambulance",
	LightEmergencyFiretruck = "PS1_Light_Emergency_Firetruck",
	LightEmergencyPoliceFront = "PS1_Light_Emergency_Police_Front",
	LightEmergencyPoliceSide = "PS1_Light_Emergency_Police_Side",
	LightEmergencyPoliceSideLeft = "PS1_Light_Emergency_Police_SideLeft",
	LightEmergencyPoliceSideRight = "PS1_Light_Emergency_Police_SideRight",
	LightEmergencyPoliceRear = "PS1_Light_Emergency_Police_Rear",
	LightEmergencyAmbulanceFront = "PS1_Light_Emergency_Ambulance_Front",
	LightEmergencyAmbulanceSide = "PS1_Light_Emergency_Ambulance_Side",
	LightEmergencyAmbulanceSideLeft = "PS1_Light_Emergency_Ambulance_SideLeft",
	LightEmergencyAmbulanceSideRight = "PS1_Light_Emergency_Ambulance_SideRight",
	LightEmergencyAmbulanceRear = "PS1_Light_Emergency_Ambulance_Rear",
	LightEmergencyFiretruckFront = "PS1_Light_Emergency_Firetruck_Front",
	LightEmergencyFiretruckSide = "PS1_Light_Emergency_Firetruck_Side",
	LightEmergencyFiretruckSideLeft = "PS1_Light_Emergency_Firetruck_SideLeft",
	LightEmergencyFiretruckSideRight = "PS1_Light_Emergency_Firetruck_SideRight",
	LightEmergencyFiretruckRear = "PS1_Light_Emergency_Firetruck_Rear",
}

Tags.Interior = {
	Dome = "PS1_Interior_Dome",
	Welcome = "PS1_Interior_Welcome",
	DoorFL = "PS1_Interior_DoorFL",
	DoorFR = "PS1_Interior_DoorFR",
	DoorRL = "PS1_Interior_DoorRL",
	DoorRR = "PS1_Interior_DoorRR",
}

Tags.Reflectors = {
	Low = "PS1_Reflector_Low",
	High = "PS1_Reflector_High",
	Fog = "PS1_Reflector_Fog",
	Brake = "PS1_Reflector_Brake",
	Reverse = "PS1_Reflector_Reverse",
	SignalLeft = "PS1_Reflector_SignalLeft",
	SignalRight = "PS1_Reflector_SignalRight",
}

Tags.Optional = {
	LightAttachment = "PS1_LightAttachment",
	InteriorLightAttachment = "PS1_InteriorLightAttachment",
	SpotLightName = "PS1_SpotLight",
	PointLightName = "PS1_InteriorPointLight",
	DirectionAttribute = "PS1_Direction",
	BrightnessAttribute = "PS1_Brightness",
	RangeAttribute = "PS1_Range",
	AngleAttribute = "PS1_Angle",
	ShadowsAttribute = "PS1_Shadows",
	ColorR = "PS1_ColorR",
	ColorG = "PS1_ColorG",
	ColorB = "PS1_ColorB",
	GlowEnabled = "PS1_GlowEnabled",
	Reflectance = "PS1_Reflectance",
	EmergencyOffset = "PS1_EmergencyOffset",
}

Tags.Instructions = {
	"Tag each light-emitting part with the matching PS1 light tag for its role. The lighting plugin creates the actual SpotLight or PointLight on that tagged part and manages glow/material changes for you.",
	"Use PS1_Light_DRL for daytime running lights. DRL is an exterior lighting role and turns on whenever accessory or engine power is on, if DRLOnWithPower is enabled in the lighting config.",
	"Use PS1_Light_LicensePlate on plate-light parts. License plate lights are treated as an exterior lighting role and belong to this plugin, not a separate feature package.",
	"Use PS1_Light_PuddleLeft and PS1_Light_PuddleRight for puddle lights. These are exterior courtesy lights and turn on when the corresponding side doors are open.",
	"Use PS1_Light_Roof for roof lights or roof marker lights. These are exterior running-light outputs and turn on with parking, low beam, or high beam states.",
	"Use PS1_Light_SideMarkerLeft and PS1_Light_SideMarkerRight for side marker output. Side markers are also owned by exterior lighting, not a separate plugin.",
	"Use PS1_Direction on a light part if the light should point in a direction other than the plugin default. Valid values are FORWARD, BACKWARD, UP, DOWN, LEFT, and RIGHT.",
	"Use PS1_Brightness, PS1_Range, PS1_Angle, or PS1_Shadows on a part to override the default profile values for that specific light only.",
	"Use PS1_ColorR, PS1_ColorG, and PS1_ColorB on a part if you want to override the profile color for that specific light or reflector.",
	"Interior dome and interior door lights are regular parts with PS1 interior tags. The plugin adds PointLights and glow behavior to those tagged parts automatically.",
	"Use PS1_Interior_Welcome for welcome/interior courtesy lights. These are handled by the interior lighting path and can turn on when any entry point is open.",
	"Reflectors use their own PS1 reflector tags. The lighting plugin changes material, reflectance, and color so they become more visible when active.",
	"Emergency lights support general tags and split tags by zone. Use the front/side/rear variants when you need more accurate directional output.",
}

return Tags
