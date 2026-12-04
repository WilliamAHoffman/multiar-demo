extends Node

func _ready() -> void:
	if OS.get_name() in ["Android", "iOS"]:
		get_tree().call_deferred("change_scene_to_file", "res://demo/scenes/mobile/mobile_ar.tscn")
	else:
		get_tree().call_deferred("change_scene_to_file", "res://demo/scenes/desktop/desktop_simulator.tscn")
