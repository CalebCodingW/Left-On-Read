extends EnemyState

const WAIT_TIME := 3.0
const MOVING_STATE := &"Moving"

var _time_left := 0.0


func enter() -> void:
	super.enter()
	_time_left = WAIT_TIME


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		transition_requested.emit(MOVING_STATE)
