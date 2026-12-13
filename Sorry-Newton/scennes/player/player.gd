
extends CharacterBody3D


# ============================================================
# 01. MOVEMENT SETTINGS
# ============================================================

@export_group("Movement")

@export var walk_speed: float = 3.8
@export var sprint_speed: float = 6.5
@export var acceleration: float = 12.0
@export var air_control: float = 0.6
@export var jump_velocity: float = 6
@export var gravity: float = 16.0
@export var push_force: float = 1.5

@export var can_jump: bool = true
@export var can_sprint: bool = true


# ============================================================
# 02. CAMERA SETTINGS
# ============================================================

@export_group("Camera")

@export var mouse_sensitivity: float = 2.5
@export var camera_smoothing: float = 10.0
@export var camera_pitch_limit: float = 1.35


# ============================================================
# 03. CAMERA BOB SETTINGS
# ============================================================

@export_group("Camera Bob")

@export var head_bob_intensity: float = 0.06
@export var sprint_bob_intensity: float = 0.14
@export var head_bob_speed: float = 7.5

@export var lateral_bob_intensity: float = 0.02
@export var sprint_lateral_intensity: float = 0.035

@export var landing_bob: float = 0.14


# ============================================================
# 04. FOOTSTEP SETTINGS
# ============================================================

@export_group("Footsteps")

@export var walk_footsteps: Array[AudioStream] = []
@export var sprint_footsteps: Array[AudioStream] = []

@export var walk_step_interval: float = 0.55
@export var sprint_step_interval: float = 0.36

@export var footstep_volume: float = -4.0
@export var pitch_variation: float = 0.08


# ============================================================
# 05. SURFACE FOOTSTEP SOUNDS
# ============================================================

@export_group("Surface Footsteps")

@export var concrete_sounds: Array[AudioStream] = []
@export var stone_sounds: Array[AudioStream] = []
@export var grass_sounds: Array[AudioStream] = []
@export var dirt_sounds: Array[AudioStream] = []
@export var stairs_sounds: Array[AudioStream] = []
@export var metal_sounds: Array[AudioStream] = []
@export var gravel_sounds: Array[AudioStream] = []
@export var wood_sounds: Array[AudioStream] = []


# ============================================================
# 06. SURFACE JUMP SOUNDS
# ============================================================

@export_group("Surface Jump Sounds")

@export var concrete_jump: Array[AudioStream] = []
@export var stone_jump: Array[AudioStream] = []
@export var grass_jump: Array[AudioStream] = []
@export var dirt_jump: Array[AudioStream] = []
@export var stairs_jump: Array[AudioStream] = []
@export var metal_jump: Array[AudioStream] = []
@export var gravel_jump: Array[AudioStream] = []
@export var wood_jump: Array[AudioStream] = []


# ============================================================
# 07. SURFACE LANDING SOUNDS
# ============================================================

@export_group("Surface Landing Sounds")

@export var concrete_landing: Array[AudioStream] = []
@export var stone_landing: Array[AudioStream] = []
@export var grass_landing: Array[AudioStream] = []
@export var dirt_landing: Array[AudioStream] = []
@export var stairs_landing: Array[AudioStream] = []
@export var metal_landing: Array[AudioStream] = []
@export var gravel_landing: Array[AudioStream] = []
@export var wood_landing: Array[AudioStream] = []


# ============================================================
# 08. LANDING SETTINGS
# ============================================================

@export_group("Landing Settings")

@export var landing_volume_boost: float = 10.0
@export var landing_pitch: float = 0.7
@export var landing_min_fall_speed: float = 2.5


# ============================================================
# 09. OPTIONAL SETTINGS
# ============================================================

@export_group("Optional Settings")

@export_subgroup("Crouch")

@export var can_crouch: bool = true
@export var crouch_speed: float = 1.8
@export var crouch_camera_height: float = -0.5
@export var crouch_transition_speed: float = 8.0
@export var crouch_toggle: bool = true


@export_subgroup("Flashlight")

@export var can_use_flashlight: bool = true
@export var flashlight_start_on: bool = false
@export var flashlight_energy: float = 2.0
@export var flashlight_range: float = 20.0
@export var flashlight_angle: float = 35.0

@export_subgroup("Invert")


@export var inverted_controls_active: bool = false


# ============================================================
# 10. NODE REFERENCES
# ============================================================

@onready var camera_pivot: Node3D = $camera_pivot
@onready var camera: Camera3D = $camera_pivot/Camera3D

@onready var footstep_audio: AudioStreamPlayer3D = $footstep_audio
@onready var landing_audio: AudioStreamPlayer3D = $landing_audio
@onready var jump_audio: AudioStreamPlayer3D = $jump_audio

@onready var floor_ray: RayCast3D = $floor_ray

@onready var standing_collision: CollisionShape3D = $StandingCollision
@onready var crouching_collision: CollisionShape3D = $CrouchingCollision

@onready var inverted_controls: Node = $InvertedControls

@onready var flashlight: SpotLight3D = $camera_pivot/Flashligt
@onready var flashlight_sound: AudioStreamPlayer = $Flashlight_sound


# ============================================================
# 11. INTERNAL STATE
# ============================================================

var can_rotate_camera: bool = true

var pitch: float = 0.0

var is_crouching: bool = false
var crouch_toggle_state: bool = false
var crouch_camera_offset: float = 0.0

var bob_time: float = 0.0
var camera_bob: float = 0.0
var camera_lateral: float = 0.0
var landing_offset: float = 0.0

var footstep_timer: float = 0.0

var last_footstep_indices: Dictionary = {
	"footstep": -1,
	"jump": -1,
	"landing": -1
}

var was_on_floor: bool = false
var fall_speed_before_landing: float = 0.0

var camera_original_position: Vector3
var camera_original_rotation: Vector3

var last_surface: String = ""


# ============================================================
# 12. SURFACE DATA
# ============================================================

const SURFACE_NAMES: Array[String] = [
	"concrete",
	"stone",
	"grass",
	"dirt",
	"stairs",
	"metal",
	"gravel",
	"wood"
]


# ============================================================
# 13. INITIALIZATION
# ============================================================

func _ready() -> void:

	inverted_controls.invert_movement = inverted_controls_active
	inverted_controls.invert_mouse_x = inverted_controls_active
	inverted_controls.invert_mouse_y = inverted_controls_active
	initialize_camera()
	initialize_audio()
	initialize_floor_detection()
	initialize_crouch_collision()
	initialize_flashlight()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

	was_on_floor = is_on_floor()

	randomize()


func initialize_camera() -> void:

	camera_original_position = camera_pivot.position
	camera_original_rotation = camera_pivot.rotation

	pitch = camera_pivot.rotation.x


func initialize_audio() -> void:

	footstep_audio.stop()
	landing_audio.stop()
	jump_audio.stop()


func initialize_floor_detection() -> void:

	floor_ray.enabled = true
	floor_ray.add_exception(self)


func initialize_crouch_collision() -> void:

	is_crouching = false
	crouch_toggle_state = false
	crouch_camera_offset = 0.0

	standing_collision.disabled = false
	crouching_collision.disabled = true


func initialize_flashlight() -> void:

	if flashlight == null:
		return

	flashlight.light_energy = flashlight_energy
	flashlight.spot_range = flashlight_range
	flashlight.spot_angle = flashlight_angle

	flashlight.visible = can_use_flashlight and flashlight_start_on


# ============================================================
# 14. PHYSICS PROCESS
# ============================================================

func _physics_process(delta: float) -> void:

	update_gravity(delta)
	update_fall_tracking()

	floor_ray.force_raycast_update()

	handle_crouch()
	handle_jump()

	var input_direction := get_movement_input()
	var world_direction := get_world_direction(input_direction)

	var is_sprinting := is_sprinting_allowed(input_direction)

	update_movement(world_direction, is_sprinting, delta)

	move_and_slide()

	handle_rigidbody_collisions()

	handle_landing(delta)
	update_footsteps(delta, is_sprinting)

	update_crouch_camera(delta)
	update_camera_bob(delta, is_sprinting)


# ============================================================
# 15. MOVEMENT INPUT
# ============================================================


func get_movement_input() -> Vector2:



	if inverted_controls != null and inverted_controls.invert_movement:
		return inverted_controls.get_inverted_input()

	var input_direction := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		input_direction.x -= 1.0

	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		input_direction.x += 1.0

	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		input_direction.y -= 1.0

	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		input_direction.y += 1.0

	return input_direction.normalized()


func get_world_direction(input_direction: Vector2) -> Vector3:

	var local_direction := Vector3(
		input_direction.x,
		0.0,
		input_direction.y
	)

	var world_direction := global_transform.basis * local_direction

	world_direction.y = 0.0

	return world_direction.normalized()


func is_sprinting_allowed(input_direction: Vector2) -> bool:

	return (
		can_sprint
		and not is_crouching
		and Input.is_action_pressed("sprint")
		and input_direction.y < -0.1
		and is_on_floor()
	)


# ============================================================
# 16. CROUCH SYSTEM
# ============================================================

func handle_crouch() -> void:

	if not can_crouch:
		return

	if crouch_toggle:
		# Toggle: cada pulsación cambia el estado una sola vez.
		if Input.is_action_just_pressed("crouch"):
			if is_crouching:
				if can_stand_up():
					set_crouching(false)
					crouch_toggle_state = false
			else:
				set_crouching(true)
				crouch_toggle_state = true
	else:
		# Mantener pulsado para agacharse.
		if Input.is_action_pressed("crouch"):
			if not is_crouching:
				set_crouching(true)
		else:
			if is_crouching and can_stand_up():
				set_crouching(false)


func set_crouching(enabled: bool) -> void:

	if is_crouching == enabled:
		return

	# Actualizar el estado lógico inmediatamente.
	is_crouching = enabled
	crouch_toggle_state = enabled

	# Cambiar las colisiones de forma diferida para no modificar
	# la física mientras Godot está procesando el mundo.
	standing_collision.set_deferred("disabled", enabled)
	crouching_collision.set_deferred("disabled", not enabled)


func can_stand_up() -> bool:

	if standing_collision.shape == null:
		push_warning("StandingCollision no tiene una Shape asignada.")
		return false

	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = standing_collision.shape
	query.transform = standing_collision.global_transform
	query.collision_mask = collision_mask
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	query.margin = 0.0

	var space_state := get_world_3d().direct_space_state

	# Consultar varias colisiones evita depender del primer resultado.
	var collisions := space_state.intersect_shape(query, 8)

	return collisions.is_empty()


func update_crouch_camera(delta: float) -> void:

	var target_offset := crouch_camera_height if is_crouching else 0.0

	crouch_camera_offset = lerpf(
		crouch_camera_offset,
		target_offset,
		clampf(delta * crouch_transition_speed, 0.0, 1.0)
	)


# ============================================================
# 17. FLASHLIGHT SYSTEM
# ============================================================

func handle_flashlight() -> void:

	if not can_use_flashlight:
		return

	if flashlight == null:
		return

	flashlight.visible = not flashlight.visible
	flashlight_sound.play()


# ============================================================
# 18. GRAVITY AND FALL TRACKING
# ============================================================

func update_gravity(delta: float) -> void:

	if not is_on_floor():
		velocity.y -= gravity * delta


func update_fall_tracking() -> void:

	if not is_on_floor() and velocity.y < 0.0:

		fall_speed_before_landing = maxf(
			fall_speed_before_landing,
			-velocity.y
		)


# ============================================================
# 19. MOVEMENT SYSTEM
# ============================================================

func update_movement(
	direction: Vector3,
	is_sprinting: bool,
	delta: float
) -> void:

	var target_speed := (
		crouch_speed if is_crouching
		else sprint_speed if is_sprinting
		else walk_speed
	)

	var horizontal_velocity := Vector3(
		velocity.x,
		0.0,
		velocity.z
	)

	var target_velocity := direction * target_speed

	if direction.length_squared() > 0.0:

		var control := acceleration if is_on_floor() else air_control

		horizontal_velocity = horizontal_velocity.move_toward(
			target_velocity,
			control * delta
		)

	elif is_on_floor():

		horizontal_velocity = horizontal_velocity.move_toward(
			Vector3.ZERO,
			acceleration * delta
		)

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z


# ============================================================
# 20. JUMP SYSTEM
# ============================================================

func handle_jump() -> void:

	if not can_jump:
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():

		play_surface_audio("jump")

		velocity.y = jump_velocity


# ============================================================
# 21. LANDING SYSTEM
# ============================================================

func handle_landing(delta: float) -> void:

	var on_floor_now := is_on_floor()

	if on_floor_now and not was_on_floor:
		apply_landing_effects()

	was_on_floor = on_floor_now

	landing_offset = lerpf(
		landing_offset,
		0.0,
		clampf(delta * 7.0, 0.0, 1.0)
	)


func apply_landing_effects() -> void:

	var impact_factor := clampf(
		fall_speed_before_landing / 12.0,
		0.4,
		1.5
	)

	landing_offset = -landing_bob * impact_factor

	if fall_speed_before_landing >= landing_min_fall_speed:
		play_surface_audio("landing")

	fall_speed_before_landing = 0.0


# ============================================================
# 22. FOOTSTEP SYSTEM
# ============================================================

func update_footsteps(delta: float, is_sprinting: bool) -> void:

	var horizontal_speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	if is_on_floor() and horizontal_speed > 0.8:

		footstep_timer -= delta

		if footstep_timer <= 0.0:

			play_footstep(is_sprinting)

			footstep_timer = (
				sprint_step_interval
				if is_sprinting
				else walk_step_interval
			)

	else:

		footstep_audio.stop()
		footstep_timer = 0.0


func play_footstep(is_sprinting: bool) -> void:

	var surface := get_current_surface()
	var sounds := get_surface_sounds(surface)

	if sounds.is_empty():

		if is_sprinting and not sprint_footsteps.is_empty():
			sounds = sprint_footsteps
		else:
			sounds = walk_footsteps

	if sounds.is_empty():
		return

	var selected_sound := get_random_sound(sounds, "footstep")

	if selected_sound == null:
		return

	footstep_audio.stop()
	footstep_audio.stream = selected_sound

	footstep_audio.volume_db = footstep_volume

	footstep_audio.pitch_scale = randf_range(
		1.0 - pitch_variation,
		1.0 + pitch_variation
	)

	footstep_audio.play()


# ============================================================
# 23. CAMERA BOB SYSTEM
# ============================================================

func update_camera_bob(delta: float, is_sprinting: bool) -> void:

	var horizontal_speed := Vector2(
		velocity.x,
		velocity.z
	).length()

	var movement_amount := clampf(
		horizontal_speed / maxf(sprint_speed, 0.01),
		0.0,
		1.0
	)

	var smoothing := clampf(
		delta * camera_smoothing,
		0.0,
		1.0
	)

	var current_bob_speed := head_bob_speed

	if is_sprinting:
		current_bob_speed *= 1.35

	update_bob_time(
		delta,
		current_bob_speed,
		movement_amount,
		smoothing,
		horizontal_speed
	)

	var bob_intensity := (
		sprint_bob_intensity
		if is_sprinting
		else head_bob_intensity
	)

	var lateral_intensity := (
		sprint_lateral_intensity
		if is_sprinting
		else lateral_bob_intensity
	)

	var target_bob := (
		sin(bob_time * 2.0)
		* bob_intensity
		* movement_amount
	)

	var target_lateral := (
		cos(bob_time)
		* lateral_intensity
		* movement_amount
	)

	camera_bob = lerpf(camera_bob, target_bob, smoothing)
	camera_lateral = lerpf(camera_lateral, target_lateral, smoothing)

	apply_camera_bob(smoothing)


func update_bob_time(
	delta: float,
	bob_speed: float,
	movement_amount: float,
	smoothing: float,
	horizontal_speed: float
) -> void:

	if is_on_floor() and horizontal_speed > 0.15:

		bob_time += (
			delta
			* bob_speed
			* lerpf(0.6, 1.0, movement_amount)
		)

	else:

		bob_time = lerpf(
			bob_time,
			0.0,
			smoothing
		)


func apply_camera_bob(smoothing: float) -> void:

	var target_position := camera_original_position + Vector3(
		camera_lateral,
		camera_bob + landing_offset + crouch_camera_offset,
		0.0
	)

	camera_pivot.position = camera_pivot.position.lerp(
		target_position,
		smoothing
	)


# ============================================================
# 24. SURFACE DETECTION
# ============================================================

func get_current_surface() -> String:

	if not floor_ray.is_colliding():
		return ""

	var floor_object := floor_ray.get_collider()

	if not floor_object is Node:
		return ""

	for surface in SURFACE_NAMES:

		if floor_object.is_in_group(surface):

			last_surface = surface
			return surface

	return ""


# ============================================================
# 25. SURFACE SOUND DATA
# ============================================================

func get_surface_sounds(surface: String) -> Array[AudioStream]:

	match surface:

		"concrete": return concrete_sounds
		"stone": return stone_sounds
		"grass": return grass_sounds
		"dirt": return dirt_sounds
		"stairs": return stairs_sounds
		"metal": return metal_sounds
		"gravel": return gravel_sounds
		"wood": return wood_sounds

	return []


func get_surface_jump(surface: String) -> Array[AudioStream]:

	match surface:

		"concrete": return concrete_jump
		"stone": return stone_jump
		"grass": return grass_jump
		"dirt": return dirt_jump
		"stairs": return stairs_jump
		"metal": return metal_jump
		"gravel": return gravel_jump
		"wood": return wood_jump

	return []


func get_surface_landing(surface: String) -> Array[AudioStream]:

	match surface:

		"concrete": return concrete_landing
		"stone": return stone_landing
		"grass": return grass_landing
		"dirt": return dirt_landing
		"stairs": return stairs_landing
		"metal": return metal_landing
		"gravel": return gravel_landing
		"wood": return wood_landing

	return []


# ============================================================
# 26. SURFACE AUDIO SYSTEM
# ============================================================

func play_surface_audio(audio_type: String) -> void:

	var surface := get_current_surface()
	var sounds: Array[AudioStream] = []

	match audio_type:

		"jump":
			sounds = get_surface_jump(surface)

		"landing":
			sounds = get_surface_landing(surface)

		_:
			return

	if sounds.is_empty():
		sounds = walk_footsteps

	if sounds.is_empty():
		return

	var audio_player: AudioStreamPlayer3D
	var sound_category: String

	if audio_type == "landing":

		audio_player = landing_audio
		sound_category = "landing"

	else:

		audio_player = jump_audio
		sound_category = "jump"

	var selected_sound := get_random_sound(
		sounds,
		sound_category
	)

	if selected_sound == null:
		return

	audio_player.stop()
	audio_player.stream = selected_sound

	if audio_type == "landing":

		audio_player.volume_db = minf(
			footstep_volume + landing_volume_boost,
			6.0
		)

		audio_player.pitch_scale = landing_pitch

	else:

		audio_player.volume_db = footstep_volume
		audio_player.pitch_scale = randf_range(0.95, 1.05)

	audio_player.play()


# ============================================================
# 27. RANDOM SOUND SELECTION
# ============================================================

func get_random_sound(
	sounds: Array[AudioStream],
	category: String
) -> AudioStream:

	if sounds.is_empty():
		return null

	var index := randi_range(0, sounds.size() - 1)
	var last_index: int = last_footstep_indices.get(category, -1)

	if sounds.size() > 1 and index == last_index:
		index = (index + 1) % sounds.size()

	last_footstep_indices[category] = index

	return sounds[index]


# ============================================================
# 28. CAMERA MOUSE INPUT
# ============================================================

func _input(event: InputEvent) -> void:

	if event is InputEventMouseMotion and can_rotate_camera:

		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

			var mouse_input: Vector2 = event.relative

			

			if inverted_controls != null:
				mouse_input = inverted_controls.get_mouse_input(mouse_input)

			rotate_y(
				-mouse_input.x
				* mouse_sensitivity
				/ 1000.0
			)

			pitch -= (
				mouse_input.y
				* mouse_sensitivity
				/ 1000.0
			)

			pitch = clampf(
				pitch,
				-camera_pitch_limit,
				camera_pitch_limit
			)

			update_camera_rotation()

	# Flashlight input
	if event.is_action_pressed("flashlight") and not event.is_echo():
		handle_flashlight()

	if event.is_action_pressed("pause"):
		toggle_mouse_capture()


func update_camera_rotation() -> void:

	var target_rotation := camera_original_rotation
	target_rotation.x = pitch

	camera_pivot.rotation = camera_pivot.rotation.lerp(
		target_rotation,
		0.5
	)


func toggle_mouse_capture() -> void:

	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:

		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	else:

		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# ============================================================
# 29. RIGIDBODY INTERACTION
# ============================================================

func handle_rigidbody_collisions() -> void:

	for i in get_slide_collision_count():

		var collision := get_slide_collision(i)
		var collider := collision.get_collider()

		if collider is RigidBody3D:

			var push_direction := -collision.get_normal()

			if push_direction.y < -0.5:
				continue

			push_direction.y = 0.0

			if push_direction.length_squared() > 0.0:

				collider.apply_central_impulse(
					push_direction.normalized() * push_force
				)
