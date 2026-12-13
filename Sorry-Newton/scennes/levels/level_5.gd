extends Node3D

@onready var color_rect: ColorRect = $CanvasLayer/ColorRect

func _ready() -> void:
	await get_tree().process_frame
	
	var label_stats: RichTextLabel = get_tree().root.find_child("stats", true, false)
	var label_dialogue: RichTextLabel = get_tree().root.find_child("dialogue", true, false)
	
	# 1. STATS (2x faster typing, wavy pitch)
	label_dialogue.set_process(false)
	_set_signal_connection(Dialogue.request_text, label_dialogue.write_text, false)
	
	label_stats.speed_per_character = 0.0075
	label_stats.min_pitch = 0.6
	label_stats.max_pitch = 1.4
	
	var level_stats_text := "\n".join([
		"LEVEL 11 [INTENSITY DIAL: 11/11]",
		"Gravity: dont know | Player Speed: Wavy",
		"Friction: Melted  | Jump Force: Cosmic",
		"Bounciness: 100%  | Time Scale: 2.0x"
	])
	
	Dialogue.show_dialogue(level_stats_text, Color.MAGENTA, "BRAIN.EXE", Color.CYAN)
	await Dialogue.dialogue_finished
	color_rect.hide()
	
	# 2. DIALOGUE (2x faster typing, erratic pitch)
	_set_signal_connection(Dialogue.request_text, label_stats.write_text, false)
	_set_signal_connection(Dialogue.request_text, label_dialogue.write_text, true)
	label_dialogue.set_process(true)
	
	label_dialogue.speed_per_character = 0.025
	label_dialogue.min_pitch = 0.4
	label_dialogue.max_pitch = 1.2
	
	Dialogue.show_dialogue(
		"Whoa... are the walls breathing? Follow the colors... the button is melting at the top.",
		Color.SPRING_GREEN,
		"YOUR SUBCONSCIOUS",
		Color.HOT_PINK
	)
	await Dialogue.dialogue_finished
	
	# 3. Restore stats connection
	_set_signal_connection(Dialogue.request_text, label_stats.write_text, true)


func _set_signal_connection(sig: Signal, callable: Callable, should_connect: bool) -> void:
	if should_connect and not sig.is_connected(callable):
		sig.connect(callable)
	elif not should_connect and sig.is_connected(callable):
		sig.disconnect(callable)
