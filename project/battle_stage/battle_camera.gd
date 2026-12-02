class_name BattleCamera
extends Camera3D

const SMOOTHING := 5.0
const ZOOMED_FOV_RATIO := 0.8
const FOCUS_HEIGHT := 0.8

var _target: Node3D
var _focus_x := 0.0
var _focus_y := 0.0
var _zoom := 0.0

@onready var _home_position := global_position
@onready var _home_fov := fov


func follow(target: Node3D) -> void:
	_target = target
	_focus_x = target.global_position.x
	_focus_y = target.global_position.y + FOCUS_HEIGHT


func stop_following() -> void:
	_target = null


func _process(delta: float) -> void:
	var blend := 1.0 - exp(-SMOOTHING * delta)
	if _target:
		_focus_x = _target.global_position.x
	_zoom = lerpf(_zoom, 1.0 if _target else 0.0, blend)
	var focus := Vector3(_focus_x, _focus_y, _home_position.z)
	var goal := _home_position.lerp(focus, _zoom)
	global_position = global_position.lerp(goal, blend)
	fov = lerpf(_home_fov, _home_fov * ZOOMED_FOV_RATIO, _zoom)
