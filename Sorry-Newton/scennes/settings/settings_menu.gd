class_name SettingsMenu
extends Control

# =========================================
# SIGNALS
# =========================================

signal back_pressed

# =========================================
# NODE REFERENCES
# =========================================

@onready var master_slider: HSlider = $VBoxContainer/MasterSlider
@onready var music_slider: HSlider = $VBoxContainer/MusicSlider
@onready var sfx_slider: HSlider = $VBoxContainer/SFXSlider
@onready var click: AudioStreamPlayer = $Click
@onready var cancel: AudioStreamPlayer = $Cancel
@onready var fullscreen_check: CheckBox = $VBoxContainer/FullscreenCheck
@onready var toggle_on: AudioStreamPlayer = $ToggleOn
@onready var vsync_check: CheckBox = $VBoxContainer/VsyncCheck
@onready var hover: AudioStreamPlayer = $hover
@onready var back_button: Button = $VBoxContainer/Button


# =========================================
# INITIALIZATION
# =========================================

func _ready() -> void:

	_sync_ui_with_settings()
	_connect_signals()


func _sync_ui_with_settings() -> void:

	# Load current values into UI controls without triggering signals.
	master_slider.set_value_no_signal(Settings.master_volume)
	music_slider.set_value_no_signal(Settings.music_volume)
	sfx_slider.set_value_no_signal(Settings.sfx_volume)

	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	vsync_check.set_pressed_no_signal(Settings.vsync)


func _connect_signals() -> void:

	master_slider.value_changed.connect(_on_master_volume_changed)
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)

	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)

	back_button.pressed.connect(_on_back_button_pressed)

# =========================================
# AUDIO CALLBACKS
# =========================================

func _on_master_volume_changed(value: float) -> void:

	Settings.master_volume = value
	Settings.set_bus_volume(&"Master", value)


func _on_music_volume_changed(value: float) -> void:

	Settings.music_volume = value
	Settings.set_bus_volume(&"Music", value)


func _on_sfx_volume_changed(value: float) -> void:

	Settings.sfx_volume = value
	Settings.set_bus_volume(&"SFX", value)

# =========================================
# VIDEO CALLBACKS
# =========================================

func _on_fullscreen_toggled(toggled_on: bool) -> void:

	Settings.set_fullscreen(toggled_on)


func _on_vsync_toggled(toggled_on: bool) -> void:

	Settings.set_vsync(toggled_on)

# =========================================
# NAVIGATION CALLBACKS
# =========================================

func _on_back_button_pressed() -> void:

	# Save changes to disk when closing the settings menu.
	Settings.save_settings()
	back_pressed.emit()
	hide()


func _on_mouse_entered() -> void:
	hover.play()


func _on_toggled(_toggled_on: bool) -> void:
	toggle_on.play()




func _on_button_pressed() -> void:
	cancel.play()


func _on_drag_started() -> void:
	click.play()
