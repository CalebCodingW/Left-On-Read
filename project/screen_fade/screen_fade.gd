class_name ScreenFade
extends CanvasLayer

const FADE_TIME := 0.5

@onready var _overlay: ColorRect = $Overlay


func _ready() -> void:
	_overlay.modulate.a = 0.0


func fade_out() -> void:
	await _fade_to(1.0)


func fade_in() -> void:
	await _fade_to(0.0)


func _fade_to(target_alpha: float) -> void:
	var fade_tween := create_tween()
	fade_tween.tween_property(_overlay, "modulate:a", target_alpha, FADE_TIME)
	await fade_tween.finished
