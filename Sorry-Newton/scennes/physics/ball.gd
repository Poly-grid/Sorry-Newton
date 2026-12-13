extends RigidBody3D

@export var min_velocity: float = 2.0
@export var max_velocity: float = 15.0

@onready var audio_player: AudioStreamPlayer3D = $BoxSound

var _previous_velocity: Vector3 = Vector3.ZERO

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)

func _physics_process(_delta: float) -> void:
	_previous_velocity = linear_velocity

func _on_body_entered(_body: Node) -> void:
	var impact_speed: float = _previous_velocity.length()
	if impact_speed <= min_velocity:
		return
	
	var volume_ratio: float = clampf((impact_speed - min_velocity) / (max_velocity - min_velocity), 0.1, 1.0)
	audio_player.volume_db = linear_to_db(volume_ratio)
	audio_player.pitch_scale = randf_range(0.85, 1.15)
	audio_player.play()
