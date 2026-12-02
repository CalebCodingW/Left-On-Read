class_name ScreenFade
extends CanvasLayer

const FADE_TIME := 0.2

@export var color := Color.BLACK

@onready var _overlay: ColorRect = $Overlay


func _ready() -> void:
	_overlay.color = color
	_overlay.modulate.a = 0.0


func start_black() -> void:
	_overlay.modulate.a = 1.0


func fade_out(duration: float = FADE_TIME) -> void:
	await _fade_to(3.0, duration)


func fade_in(duration: float = FADE_TIME) -> void:
	await _fade_to(0.0, duration)


func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(_overlay, "modulate:a", alpha, duration)
	await tween.finished
