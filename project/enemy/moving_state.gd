class_name MovingState
extends EnemyState

const SPEED := 1.5
const ARRIVAL_DISTANCE := 0.1
const WAITING_STATE := &"Waiting"

var _is_heading_to_end := false
var _patrol_start := Vector3.ZERO
var _patrol_end := Vector3.ZERO


func configure(patrol_direction: Vector3, patrol_distance: float) -> void:
	_patrol_start = global_position
	_patrol_end = global_position + patrol_direction.normalized() * patrol_distance


func enter() -> void:
	super.enter()
	_is_heading_to_end = not _is_heading_to_end


func _physics_process(_delta: float) -> void:
	var target := _patrol_end if _is_heading_to_end else _patrol_start
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() <= ARRIVAL_DISTANCE:
		walk_velocity = Vector3.ZERO
		transition_requested.emit(WAITING_STATE)
		return
	walk_velocity = to_target.normalized() * SPEED
