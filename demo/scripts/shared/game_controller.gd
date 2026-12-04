extends Node
class_name DemoGameController
## Shared gameplay actions used by both the mobile AR and desktop simulator demos.

@export var object_to_place: PackedScene
@export var object_normal_offset: float

var backend: ARBackend
var placements: PlacementManager

func configure(ar_backend: ARBackend, placement_manager: PlacementManager) -> void:
	backend = ar_backend
	placements = placement_manager

func clicked_at(screen_position: Vector2) -> ARHit:
	if backend == null or placements == null:
		return null
	
	var hit := backend.raycast_from_screen(screen_position)
	if hit == null:
		return null
	
	if object_to_place == null:
		placements.place_cube(hit.get_pose(0.05))
		return hit
		
	if hit.collider != null and hit.collider.has_method("touch"):
		if not hit.collider.touched:
			hit.collider.touch()
			return hit
	
	var placed_object := object_to_place.instantiate() as Node3D
	if placed_object == null:
		push_error("GameController.object_to_place must have a Node3D root.")
		return hit

	placements.add_child(placed_object)
	placed_object.global_transform = hit.get_pose(0.05)
	placed_object.position += hit.normal * object_normal_offset
	return hit
