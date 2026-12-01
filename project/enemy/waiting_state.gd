extends EnemyState

const MOVING_STATE := &"Moving"

@export var wait_time := 3.0

var _time_left := 0.0


func enter() -> void:
	super.enter()
	_time_left = wait_time


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		request_transition(MOVING_STATE)
