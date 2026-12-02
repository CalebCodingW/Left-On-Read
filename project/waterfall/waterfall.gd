class_name Waterfall
extends MeshInstance3D

const SCROLL_TIME_SECONDS := 1.5

@onready var _material := material_override as StandardMaterial3D


func _ready() -> void:
	var scroll := create_tween().set_loops()
	scroll.tween_property(_material, "uv1_offset:y", -1.0, SCROLL_TIME_SECONDS).from(0.0)
