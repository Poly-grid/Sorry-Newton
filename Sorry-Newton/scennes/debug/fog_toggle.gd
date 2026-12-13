extends Area3D


@export var interaction_text: String = "[E] Toggle Fog"

func interact() -> void:


		Dialogue.show_dialogue(
			"successfully interacted",
			Color.WHITE,
			"DEBUG",
			Color.REBECCA_PURPLE
		)
