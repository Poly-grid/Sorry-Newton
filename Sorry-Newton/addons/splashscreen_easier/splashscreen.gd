extends Control

signal splashscreen_finished

const DEFAULT_NEXT_SCENE := "res://scennes/menu/menu.tscn"
const BACKGROUND_COLOR := Color("000000ff")
const NEXT_SCENE_SETTING := "addons/splashscreen_cumulet/next_scene"
const SKIP_SETTING := "addons/splashscreen_cumulet/skip_splash"

@export var fade_duration: float = 2.0
@export var end_delay: float = 0.6
@export var audio_delay: float = 1.5

@onready var background_rect: ColorRect = $BackgroundColor
@onready var logo_texture: TextureRect = $content/CumuletLogo
@onready var text_texture: TextureRect = $content/CumuletText
@onready var audio_player: AudioStreamPlayer = $SplashScreenAudio


func _ready() -> void:
	splashscreen_finished.connect(_on_splashscreen_finished)
	
	var should_skip: bool = bool(ProjectSettings.get_setting(SKIP_SETTING, false))
	var next_scene_path: String = _get_next_scene_path()
	
	if should_skip:
		call_deferred("_change_scene", next_scene_path)
		return
		
	_setup_initial_state()
	_play_splash_sequence()


func _setup_initial_state() -> void:
	background_rect.color = BACKGROUND_COLOR
	text_texture.modulate.a = 0.0


func _play_splash_sequence() -> void:
	get_tree().create_timer(audio_delay).timeout.connect(audio_player.play)
	
	var tween := create_tween()
	tween.tween_property(text_texture, "modulate:a", 1.0, fade_duration).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(logo_texture, "rotation_degrees", 720.0, fade_duration).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(end_delay)
	tween.finished.connect(splashscreen_finished.emit)


func _get_next_scene_path() -> String:
	var path: String = str(ProjectSettings.get_setting(NEXT_SCENE_SETTING, DEFAULT_NEXT_SCENE))
	return DEFAULT_NEXT_SCENE if path.is_empty() else path


func _on_splashscreen_finished() -> void:
	_change_scene(_get_next_scene_path())


func _change_scene(path: String) -> void:
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		push_error("Failed to load scene at '%s'. Error code: %d" % [path, error])
