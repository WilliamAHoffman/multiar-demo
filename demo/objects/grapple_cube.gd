extends RigidBody3D

@export var drag_strength := 120.0
@export var drag_damping := 22.0
@export var max_throw_speed := 8.0

@export var ungrabbed_mat := Material
@export var grabbed_mat := Material
@onready var mesh = $MeshInstance3D

var touched = false

func _ready() -> void:
	mesh.material_overlay = ungrabbed_mat

func touch() -> void:
	mesh.material_overlay = grabbed_mat
	touched = true
