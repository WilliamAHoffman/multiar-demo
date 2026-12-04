extends Node3D
class_name ARPlaneColliderManager
## Creates thin static physics proxies for planes reported by an ARBackend.

const AR_SURFACE_COLLISION_LAYER := 1

@export_range(0.005, 0.1, 0.005) var thickness := 0.02

var _colliders: Dictionary = {}

func configure(backend: ARBackend) -> void:
	backend.plane_added.connect(_upsert_collider)
	backend.plane_updated.connect(_upsert_collider)
	backend.plane_removed.connect(_remove_collider)
	for plane: PlaneData in backend.get_detected_planes():
		_upsert_collider(plane)

func _upsert_collider(plane: PlaneData) -> void:
	var body := _colliders.get(plane.id) as StaticBody3D
	if body == null:
		body = StaticBody3D.new()
		body.name = "ARPlane_%s" % plane.id
		body.collision_layer = AR_SURFACE_COLLISION_LAYER
		body.collision_mask = 0
		var collision := CollisionShape3D.new()
		collision.name = "CollisionShape3D"
		collision.shape = BoxShape3D.new()
		body.add_child(collision)
		add_child(body)
		_colliders[plane.id] = body

	var collision := body.get_node("CollisionShape3D") as CollisionShape3D
	var box := collision.shape as BoxShape3D
	box.size = Vector3(maxf(plane.extent.x, 0.05), thickness, maxf(plane.extent.y, 0.05))
	body.global_transform = plane.transform

func _remove_collider(plane_id: String) -> void:
	var body := _colliders.get(plane_id) as StaticBody3D
	if body != null:
		body.queue_free()
	_colliders.erase(plane_id)
