extends Node3D
## Attach this script to the root of low_poly_godot_racetrack.glb.
## Generates static concave collision for every imported MeshInstance3D.

@export var generate_on_ready := true

func _ready() -> void:
	if generate_on_ready:
		generate_track_collisions()

func generate_track_collisions() -> void:
	_add_collisions_recursive(self)

func _add_collisions_recursive(node: Node) -> void:
	# Duplicate the child list because create_trimesh_collision() adds children.
	var original_children := node.get_children()
	for child in original_children:
		if child is MeshInstance3D and child.mesh != null:
			# Avoid adding a second collision if this script is run again.
			var already_has_collision := false
			for existing in child.get_children():
				if existing is StaticBody3D:
					already_has_collision = true
					break

			if not already_has_collision:
				child.create_trimesh_collision()

		_add_collisions_recursive(child)
