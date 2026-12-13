extends Node3D

func  _ready() -> void:
	Dialogue.show_dialogue(
		"test started",
		Color.WHITE,
		"DEBUG",
		Color.REBECCA_PURPLE
	)
