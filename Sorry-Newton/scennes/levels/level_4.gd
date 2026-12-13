extends Node3D

@onready var color_rect: ColorRect = $CanvasLayer/ColorRect

func _ready() -> void:
	await get_tree().process_frame
	
	var label_stats: RichTextLabel = get_tree().root.find_child("stats", true, false)
	var label_dialogue: RichTextLabel = get_tree().root.find_child("dialogue", true, false)
	
	# 1. STATS (Fast typing, low pitch)
	label_dialogue.set_process(false)
	_set_signal_connection(Dialogue.request_text, label_dialogue.write_text, false)
	
	label_stats.speed_per_character = 0.015
	label_stats.min_pitch = 0.3
	label_stats.max_pitch = 0.4
	
	var level_stats_text := "\n".join([
		"LEVEL 4 [INTENSITY DIAL: 8/11]",
		"Gravity: Extreme (3.0x) | Player Speed: Fast",
		"Box Friction: Normal    | Jump Force: Limited",
		"Bounciness: 0%          | Time Scale: 1.0x"
	])
	
	Dialogue.show_dialogue(level_stats_text, Color.YELLOW, "SYSTEM", Color.GREEN)
	await Dialogue.dialogue_finished
	
	color_rect.hide()
	
	# 2. DIALOGUE
	_set_signal_connection(Dialogue.request_text, label_stats.write_text, false)
	_set_signal_connection(Dialogue.request_text, label_dialogue.write_text, true)
	
	label_dialogue.set_process(true)
	label_dialogue.speed_per_character = 0.05
	label_dialogue.min_pitch = 0.3
	label_dialogue.max_pitch = 0.4
	
	Dialogue.show_dialogue(
		"Gravity is crushing down here. Watch your step and fight your way to the top.",
		Color.WHITE,
		"???",
		Color.FIREBRICK
	)
	await Dialogue.dialogue_finished

	
	# 3. Restore stats connection
	_set_signal_connection(Dialogue.request_text, label_stats.write_text, true)


func _set_signal_connection(sig: Signal, callable: Callable, should_connect: bool) -> void:
	if should_connect and not sig.is_connected(callable):
		sig.connect(callable)
	elif not should_connect and sig.is_connected(callable):
		sig.disconnect(callable)
