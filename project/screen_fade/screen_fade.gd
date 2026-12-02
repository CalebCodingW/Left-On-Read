class_name ScreenFade
extends CanvasLayer

const FADE_TIME := 0.2

@onready var _overlay: ColorRect = $Overlay


func _ready() -> void:
	_overlay.modulate.a = 0.0
	
	
func start_black() -> void:
	_overlay.modulate.a = 1.0


func fade_out(duration: float = FADE_TIME) -> void:
	await _fade_to(3.0, duration)


func fade_in(duration: float = FADE_TIME) -> void:
	await _fade_to(0.0, duration)


func _fade_to(target_alpha: float, duration: float) -> void:
	var fade_tween := create_tween()
	fade_tween.tween_property(_overlay, "modulate:a", target_alpha, duration)
	await fade_tween.finished
