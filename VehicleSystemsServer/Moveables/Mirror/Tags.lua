local Tags = {}

Tags.Name = "Mirror"

-- Tag the movable mirror glass/main mirrored piece as Root.
-- Any extra mirrored pieces that should rotate with it should be tagged as Part.
-- Part items are welded to the Root so the plugin only has to rotate one assembly.
Tags.Roles = {
	Left = {
		Root = "PS1_MirrorLeft_Root",
		Part = "PS1_MirrorLeft_Part",
	},
	Right = {
		Root = "PS1_MirrorRight_Root",
		Part = "PS1_MirrorRight_Part",
	},
	TowLeft = {
		Root = "PS1_TowMirrorLeft_Root",
		Part = "PS1_TowMirrorLeft_Part",
	},
	TowRight = {
		Root = "PS1_TowMirrorRight_Root",
		Part = "PS1_TowMirrorRight_Part",
	},
}

-- Put this attachment exactly at the desired mirror pivot point and orientation.
-- The plugin builds its Motor6D from this attachment, so bad placement gives bad motion.
Tags.Optional = {
	MotorPivot = "PS1_MotorPivot",
	YawAxis = "PS1_YawAxis",
	PitchAxis = "PS1_PitchAxis",
}

-- Optional click tags for direct mirror interaction.
-- Shared detector rules live in ClickDetectors/Tags.lua.
Tags.Click = {
	SelectLeft = "PS1_Click_MirrorSelectLeft",
	SelectRight = "PS1_Click_MirrorSelectRight",
	Up = "PS1_Click_MirrorUp",
	Down = "PS1_Click_MirrorDown",
	Left = "PS1_Click_MirrorLeft",
	Right = "PS1_Click_MirrorRight",
	Tow = "PS1_Click_TowMirrors",
}

Tags.Instructions = {
	"Standard mirror glass uses PS1_MirrorLeft_Root / PS1_MirrorRight_Root and matching _Part tags. Extra pieces are welded to the tagged root so the mirror glass moves as one assembly.",
	"Tow mirror extension/folding belongs to this plugin too. Use PS1_TowMirrorLeft_Root and PS1_TowMirrorRight_Root for the extend/fold parts if the vehicle has tow mirrors.",
	"Use PS1_MotorPivot attachments exactly where you want the mirror or tow-mirror movement to pivot from. Bad pivot placement gives bad mirror motion.",
	"Optional click tags like PS1_Click_MirrorSelectLeft and PS1_Click_TowMirrors are only needed if click interaction is enabled for the vehicle.",
}

return Tags
