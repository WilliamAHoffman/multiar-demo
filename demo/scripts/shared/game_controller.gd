extends Node
class_name DemoGameController
## Shared gameplay actions used by both the mobile AR and desktop simulator demos.

@export var object_to_place: PackedScene
@export var alternate_object_to_place: PackedScene
@export var object_normal_offset: float

var backend: ARBackend
var placements: PlacementManager

var held_object: RigidBody3D
var held_object_depth := 0.0
var held_object_offset := Vector3.ZERO
var pointer_is_down := false
var pointer_position := Vector2.ZERO
var desktop_pointer := false
var alternate_object_selected := false


func _input(event: InputEvent) -> void:
	# ARView emits the initial mobile press from its unhandled-input signal. This
	# node handles the matching drag/release events so the gesture stays active
	# even after ARView consumes the press.
	if event is InputEventScreenDrag and pointer_is_down:
		pointer_position = _backend_screen_position(event.position)
		drag_held_object(pointer_position)
	elif event is InputEventScreenTouch and not event.pressed:
		pointer_released()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		pointer_released()


func _process(_delta: float) -> void:
	# The desktop simulator captures the mouse, so its ray stays at the screen
	# center while mouse motion turns the camera.
	if pointer_is_down and desktop_pointer:
		drag_held_object(pointer_position)


func configure(ar_backend: ARBackend, placement_manager: PlacementManager) -> void:
	backend = ar_backend
	placements = placement_manager


func toggle_placeable_object() -> String:
	if object_to_place == null or alternate_object_to_place == null:
		return get_selected_object_name()
	alternate_object_selected = not alternate_object_selected
	return get_selected_object_name()


func get_selected_object_name() -> String:
	var selected_scene := alternate_object_to_place if alternate_object_selected else object_to_place
	if selected_scene == null:
		return "Cube"
	var object_name := selected_scene.resource_path.get_file().get_basename()
	return object_name.replace("grapple_", "").capitalize()


func pointer_pressed(screen_position: Vector2, is_desktop: bool = false) -> ARHit:
	if pointer_is_down:
		return null
	pointer_is_down = true
	desktop_pointer = is_desktop
	pointer_position = screen_position
	return clicked_at(screen_position)


func pointer_released() -> void:
	if not pointer_is_down:
		return
	pointer_is_down = false
	desktop_pointer = false
	drop_held_object()


func _backend_screen_position(screen_position: Vector2) -> Vector2:
	if backend is MobileARBackend and (backend as MobileARBackend).ar_view != null:
		return (backend as MobileARBackend).ar_view.view_point(screen_position)
	return screen_position


func clicked_at(screen_position: Vector2) -> ARHit:
	# A new press while holding is ignored; dragging continues until release.
	if is_instance_valid(held_object):
		return null

	if backend == null or placements == null:
		return null

	var hit := backend.raycast_from_screen(screen_position)
	if hit == null:
		return null

	if hit.collider != null:
		var body := hit.collider as RigidBody3D

		if body != null:
			_touch_object(hit.collider)
			pick_up_object(body, screen_position)
			return hit

		# Keep support for touchable non-physics objects.
		if hit.collider.has_method("touch"):
			_touch_object(hit.collider)
			return hit

	var selected_scene := alternate_object_to_place if alternate_object_selected else object_to_place
	if selected_scene == null:
		placements.place_cube(hit.get_pose(0.05))
		return hit

	var placed_object := selected_scene.instantiate() as Node3D
	if placed_object == null:
		push_error("GameController.object_to_place must have a Node3D root.")
		return hit

	placements.add_child(placed_object)
	placed_object.global_transform = hit.get_pose(0.05)
	placed_object.position += hit.normal * object_normal_offset
	return hit


func _touch_object(object: Object) -> void:
	if not object.has_method("touch"):
		return

	var has_touched_property := false
	for property_info in object.get_property_list():
		if property_info.name == "touched":
			has_touched_property = true
			break

	if not has_touched_property or not object.get("touched"):
		object.touch()


func pick_up_object(body: RigidBody3D, screen_position: Vector2) -> void:
	if body == null or not is_instance_valid(body):
		return

	if is_instance_valid(held_object):
		return

	var ray := backend.ray_from_screen(screen_position)
	if ray.is_empty():
		return
	var ray_origin: Vector3 = ray["origin"]
	var ray_direction: Vector3 = ray["direction"].normalized()
	var camera_basis: Basis = ray["basis"]
	held_object_depth = maxf((body.global_position - ray_origin).dot(ray_direction), 0.1)
	var point_on_ray := ray_origin + ray_direction * held_object_depth
	held_object_offset = camera_basis.inverse() * (body.global_position - point_on_ray)
	held_object = body

	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO
	body.freeze = true


func drag_held_object(screen_position: Vector2) -> void:
	if not is_instance_valid(held_object) or backend == null:
		return

	var ray := backend.ray_from_screen(screen_position)
	if ray.is_empty():
		return

	# Keep the original grab offset while moving freely along the pointer ray.
	var ray_origin: Vector3 = ray["origin"]
	var ray_direction: Vector3 = ray["direction"].normalized()
	var camera_basis: Basis = ray["basis"]
	held_object.global_position = ray_origin + ray_direction * held_object_depth + camera_basis * held_object_offset


func drop_held_object() -> void:
	if not is_instance_valid(held_object):
		held_object = null
		return
	
	held_object.untouch()
	var body := held_object
	body.freeze = false
	body.linear_velocity = Vector3.ZERO
	body.angular_velocity = Vector3.ZERO

	held_object = null
	held_object_depth = 0.0
	held_object_offset = Vector3.ZERO
