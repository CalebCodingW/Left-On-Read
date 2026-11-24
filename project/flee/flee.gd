class_name Flee
extends CanvasLayer

signal succeeded
signal failed

const PRESSES_REQUIRED := 10
const TIME_LIMIT := 3.0

var _press_count := 0
var _time_left := 0.0
var _is_running := false

@onready var _label: Label = $Label


func _ready() -> void:
	hide()


func _process(delta: float) -> void:
	if not _is_running:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_finish(false)
		return
	_update_label()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_running or not event.is_action_pressed("jump"):
		return
	_press_count += 1
	if _press_count >= PRESSES_REQUIRED:
		_finish(true)
	else:
		_update_label()


func start() -> void:
	_press_count = 0
	_time_left = TIME_LIMIT
	_is_running = true
	_update_label()
	show()


func _finish(was_successful: bool) -> void:
	_is_running = false
	hide()
	if was_successful:
		succeeded.emit()
	else:
		failed.emit()


func _update_label() -> void:
	_label.text = "MASH SPACE!\n%d/%d\n%.1fs" % [_press_count, PRESSES_REQUIRED, _time_left]
