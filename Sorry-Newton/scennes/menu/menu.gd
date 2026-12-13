extends Control

@onready var hover_sound: AudioStreamPlayer = $hover
@onready var settings: SettingsMenu = $settings
@onready var container: Control = $container
@onready var exit_sound: AudioStreamPlayer = $exit_sound
@onready var credits: Label3D = $credits
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var exit: Button = $container/exit


func _ready() -> void:
	settings.back_pressed.connect(_on_settings_closed)
	

	if OS.has_feature("web"):
		exit.hide() #



func _on_play_pressed() -> void:
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file("res://scennes/levels/level_1.tscn")


func _on_exit_pressed() -> void:
	exit_sound.play()
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()


func _on_credits_pressed() -> void:
	credits.start_credits()
	container.hide()


func hover() -> void:
	hover_sound.play()


func _on_settings_pressed() -> void:
	settings.show()
	container.hide()

func _on_settings_closed() -> void:
	settings.hide()
	container.show()


func _on_exit_credits_pressed() -> void:
	pass # Replace with function body.


func _on_itch_io_pressed() -> void:
	OS.shell_open("https://polygrid-interactive.itch.io/")
