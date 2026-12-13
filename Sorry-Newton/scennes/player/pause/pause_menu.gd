class_name PauseMenu extends Control

# =========================================
# SIGNALS
# =========================================
signal paused_state_changed(is_paused: bool)

# =========================================
# SCENE SETTINGS
# =========================================
@export_group("Scene Paths")
@export_file("*.tscn") var main_menu_scene_path: String = "res://scenes/ui/main_menu.tscn"

# =========================================
# ANIMATION & INPUT SETTINGS
# =========================================
@export_group("Animation Settings")
@export var fade_duration: float = 0.2
@export var manage_mouse_mode: bool = true

# =========================================
# NODE REFERENCES
# =========================================
@onready var pause_ui: Control = $pause_ui
@onready var resume_button: Button = $pause_ui/VBoxContainer/resume
@onready var settings_button: Button = $pause_ui/VBoxContainer/settings
@onready var main_menu_button: Button = $pause_ui/VBoxContainer/main_menu # Opcional: borra esta línea si no tienes este botón
@onready var settings_menu: SettingsMenu = $settings_menu
@onready var hover: AudioStreamPlayer = $hover
@onready var confirm: AudioStreamPlayer = $Confirm
@onready var click: AudioStreamPlayer = $Click
@onready var cancel: AudioStreamPlayer = $Cancel

# =========================================
# INTERNAL VARIABLES
# =========================================
var current_tween: Tween
var previous_mouse_mode: Input.MouseMode = Input.MOUSE_MODE_CAPTURED

# =========================================
# INITIALIZATION
# =========================================
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	modulate.a = 0.0
	hide()
	settings_menu.hide()
	
	# Conexión de botones
	resume_button.pressed.connect(_on_resume_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_pressed)
	
	# Sonidos de hover
	resume_button.mouse_entered.connect(hover.play)
	settings_button.mouse_entered.connect(hover.play)
	if main_menu_button:
		main_menu_button.mouse_entered.connect(hover.play)
	
	settings_menu.back_pressed.connect(_on_settings_closed)

# =========================================
# INPUT HANDLING
# =========================================
func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		
		if settings_menu.visible:
			cancel.play()
			settings_menu._on_back_button_pressed()
		elif visible:
			cancel.play()
			resume_game()
		else:
			pause_game()

	# Re-capture mouse on click if the browser released Pointer Lock while unpaused
	if OS.has_feature("web") and not visible and manage_mouse_mode:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

# =========================================
# PAUSE / RESUME LOGIC
# =========================================
func pause_game() -> void:
	if manage_mouse_mode:
		previous_mouse_mode = Input.mouse_mode
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	get_tree().paused = true
	pause_ui.show()
	settings_menu.hide()
	show()
	paused_state_changed.emit(true)
	_animate_fade(1.0)

func resume_game() -> void:
	if manage_mouse_mode:
		if OS.has_feature("web"):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = previous_mouse_mode
			
	get_tree().paused = false
	paused_state_changed.emit(false)
	_animate_fade(0.0, true)

func _animate_fade(target_alpha: float, hide_on_finish: bool = false) -> void:
	if current_tween:
		current_tween.kill()
	current_tween = create_tween()
	current_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	current_tween.tween_property(self, "modulate:a", target_alpha, fade_duration)
	if hide_on_finish:
		current_tween.tween_callback(hide)

# =========================================
# BUTTON CALLBACKS
# =========================================
func _on_resume_pressed() -> void:
	confirm.play()
	resume_game()

func _on_settings_pressed() -> void:
	click.play()
	pause_ui.hide()
	settings_menu.show()

func _on_settings_closed() -> void:
	cancel.play()
	settings_menu.hide()
	pause_ui.show()

func _on_main_menu_pressed() -> void:
	confirm.play()
	get_tree().paused = false
	get_tree().change_scene_to_file(main_menu_scene_path)
