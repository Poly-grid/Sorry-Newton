extends Area3D

@export var interaction_text: String = "[E] Change Scene"
@export_file("*.tscn") var next_scene_path: String

func interact() -> void:
	if next_scene_path.is_empty():
		Dialogue.show_dialogue("No scene selected", Color.WHITE, "DEBUG", Color.REBECCA_PURPLE)
		return
	
	Dialogue.show_dialogue("Successfully interacted", Color.WHITE, "DEBUG", Color.REBECCA_PURPLE)
	get_tree().change_scene_to_file(next_scene_path)
