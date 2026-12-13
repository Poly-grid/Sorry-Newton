extends Area3D

@export var interaction_text: String = "[E] Spawn Box"
@export var scenne: PackedScene
@export var spawn_point: Marker3D


func interact() -> void:
	spawn_object()

func spawn_object() -> void:
	if not scenne:
		return
		
	var instance = scenne.instantiate()
	get_tree().current_scene.add_child(instance)
	instance.global_transform = spawn_point.global_transform
