
extends Node

@export_group("Movement")
@export var invert_movement: bool = true

@export_group("Mouse")
@export var invert_mouse_x: bool = true
@export var invert_mouse_y: bool = true

var player: CharacterBody3D


func _ready() -> void:
	player = get_parent() as CharacterBody3D

	if player == null:
		push_warning("InvertedControls: Player not found.")


func get_inverted_input() -> Vector2:
	var direction := Vector2.ZERO

	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction.x += 1.0

	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction.x -= 1.0

	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		direction.y += 1.0

	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		direction.y -= 1.0

	return direction.normalized()


func get_mouse_input(relative: Vector2) -> Vector2:
	var result := relative

	if invert_mouse_x:
		result.x *= -1.0

	if invert_mouse_y:
		result.y *= -1.0

	return result
