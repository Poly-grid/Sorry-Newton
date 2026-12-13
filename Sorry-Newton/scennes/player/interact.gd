extends Node

# =========================================
# NODE REFERENCES
# =========================================

@onready var interact_ray: RayCast3D = $"../camera_pivot/interact_ray"
@onready var interact_label: Label = $"../ui/interact_label"


# =========================================
# PROCESS UPDATE
# =========================================

func _process(_delta: float) -> void:

	if not interact_ray or not interact_label:
		return

	# Check if the raycast is colliding with an object.
	if interact_ray.is_colliding():

		var detected_object = interact_ray.get_collider()

		# Check whether the detected object supports interaction.
		if detected_object and detected_object.has_method("interact"):

			# Display the interaction text.
			interact_label.text = detected_object.interaction_text
			interact_label.visible = true

			# Trigger interaction when the player presses the interact key.
			if Input.is_action_just_pressed("interact"):
				detected_object.interact()

			return

	# Hide the label when no interactable object is detected.
	interact_label.visible = false
