extends RigidBody3D

@export var drag_strength := 120.0
@export var drag_damping := 22.0
@export var max_throw_speed := 8.0
@export var ungrabbed_mat := Material
@export var grabbed_mat := Material

var _dragging := false
var _touch_index := -1
var _camera: Camera3D
var _drag_plane: Plane
var _grab_offset := Vector3.ZERO
var _target_position := Vector3.ZERO
var _throw_velocity := Vector3.ZERO

func _start_grab(
	camera: Camera3D,
	screen_position: Vector2,
	hit_position: Vector3,
	touch_index: int
) -> void:
	if _dragging:
		return

	_dragging = true
	_touch_index = touch_index
	_camera = camera

	var normal := camera.global_basis.z.normalized()
	_drag_plane = Plane(normal, normal.dot(hit_position))
	_grab_offset = global_position - hit_position
	_target_position = global_position
	_throw_velocity = Vector3.ZERO

	_update_target(screen_position)


func _update_target(screen_position: Vector2) -> void:
	if _camera == null:
		return

	var ray_origin := _camera.project_ray_origin(screen_position)
	var ray_direction := _camera.project_ray_normal(screen_position)
	var intersection = _drag_plane.intersects_ray(ray_origin, ray_direction)

	if intersection == null:
		return

	var new_target: Vector3 = intersection + _grab_offset
	var elapsed := get_process_delta_time()

	if elapsed > 0.0:
		_throw_velocity = (new_target - _target_position) / elapsed
		_throw_velocity = _throw_velocity.limit_length(max_throw_speed)

	_target_position = new_target


func _physics_process(_delta: float) -> void:
	if not _dragging:
		return

	var displacement := _target_position - global_position
	var force := displacement * drag_strength - linear_velocity * drag_damping
	apply_central_force(force)


func _release_grab() -> void:
	_dragging = false
	_touch_index = -1
	linear_velocity = _throw_velocity
