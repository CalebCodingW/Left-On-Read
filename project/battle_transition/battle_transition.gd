class_name BattleTransition
extends CanvasLayer

const COVER_TIME := 0.7
const REVEAL_TIME := 0.7
const PROGRESS_PARAMETER := &"progress"
const INVERT_PARAMETER := &"invert"

@onready var _overlay: ColorRect = $Overlay
@onready var _material: ShaderMaterial = _overlay.material as ShaderMaterial


func cover() -> void:
	_material.set_shader_parameter(INVERT_PARAMETER, false)
	await _animate_progress(COVER_TIME)


func reveal() -> void:
	_material.set_shader_parameter(INVERT_PARAMETER, true)
	await _animate_progress(REVEAL_TIME)
	_material.set_shader_parameter(INVERT_PARAMETER, false)
	_material.set_shader_parameter(PROGRESS_PARAMETER, 0.0)


func _animate_progress(duration: float) -> void:
	_set_progress(0.0)
	var progress_tween := create_tween()
	progress_tween.tween_method(_set_progress, 0.0, 1.0, duration)
	await progress_tween.finished


func _set_progress(value: float) -> void:
	_material.set_shader_parameter(PROGRESS_PARAMETER, value)
