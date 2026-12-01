class_name ChasingState
extends EnemyState

const SPEED := 2.75
const PATH_REFRESH_TIME := 0.25

var target: Node3D

var _refresh_time_left := 0.0
var _next_point := Vector3.ZERO
var _has_next_point := false


func enter() -> void:
	super.enter()
	_refresh_time_left = 0.0
	_has_next_point = false


func _physics_process(delta: float) -> void:
	_refresh_time_left -= delta
	if _refresh_time_left <= 0.0:
		_refresh_time_left = PATH_REFRESH_TIME
		_refresh_next_point()

	if not _has_next_point:
		walk_velocity = Vector3.ZERO
		return

	var to_point := _next_point - global_position
	to_point.y = 0.0
	walk_velocity = to_point.normalized() * SPEED


func _refresh_next_point() -> void:
	var path := NavigationServer3D.map_get_path(
		get_world_3d().navigation_map,
		global_position,
		target.global_position,
		true
	)
	_has_next_point = path.size() > 1
	if _has_next_point:
		_next_point = path[1]
