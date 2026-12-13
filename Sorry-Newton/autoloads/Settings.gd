extends Node

# =========================================
# CONSTANTS & PATHS
# =========================================

const SETTINGS_PATH: String = "user://settings.cfg"

# =========================================
# DEFAULT VALUES
# =========================================

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 0.8
var fullscreen: bool = false
var vsync: bool = true

# =========================================
# INITIALIZATION
# =========================================

func _ready() -> void:

	load_settings()
	apply_all_settings()

# =========================================
# APPLY SETTINGS TO ENGINE
# =========================================

func apply_all_settings() -> void:

	set_bus_volume(&"Master", master_volume)
	set_bus_volume(&"Music", music_volume)
	set_bus_volume(&"SFX", sfx_volume)
	set_fullscreen(false)
	set_vsync(vsync)


func set_bus_volume(bus_name: StringName, linear_value: float) -> void:

	var bus_index: int = AudioServer.get_bus_index(bus_name)

	if bus_index == -1:
		print("ERROR: No existe el bus -> ", bus_name)
		return

	var db_value: float = linear_to_db(clampf(linear_value, 0.0001, 1.0))
	AudioServer.set_bus_volume_db(bus_index, db_value)
	AudioServer.set_bus_mute(bus_index, linear_value <= 0.001)


func set_fullscreen(enabled: bool) -> void:

	fullscreen = enabled

	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func set_vsync(enabled: bool) -> void:

	vsync = enabled

	if enabled:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

# =========================================
# SAVE & LOAD CONFIGURATION
# =========================================

func save_settings() -> void:

	var config: ConfigFile = ConfigFile.new()

	config.set_value("Audio", "master_volume", master_volume)
	config.set_value("Audio", "music_volume", music_volume)
	config.set_value("Audio", "sfx_volume", sfx_volume)

	config.set_value("Video", "fullscreen", fullscreen)
	config.set_value("Video", "vsync", vsync)

	config.save(SETTINGS_PATH)


func load_settings() -> void:

	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(SETTINGS_PATH)

	# Use default values if no config file exists yet.
	if error != OK:
		return

	master_volume = config.get_value("Audio", "master_volume", master_volume)
	music_volume = config.get_value("Audio", "music_volume", music_volume)
	sfx_volume = config.get_value("Audio", "sfx_volume", sfx_volume)

	fullscreen = config.get_value("Video", "fullscreen", fullscreen)
	vsync = config.get_value("Video", "vsync", vsync)
