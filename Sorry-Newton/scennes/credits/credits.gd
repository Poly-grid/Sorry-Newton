extends Control

@onready var cancel: AudioStreamPlayer = $Cancel
@onready var hover: AudioStreamPlayer = $Hover


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"starting":
		get_tree().change_scene_to_file("res://scennes/menu/menu.tscn")
	

func _on_button_pressed() -> void:
	cancel.play()
	await get_tree().create_timer(0.5).timeout
	get_tree().change_scene_to_file("res://scennes/menu/menu.tscn")

func _on_button_mouse_entered() -> void:
	hover.play()
