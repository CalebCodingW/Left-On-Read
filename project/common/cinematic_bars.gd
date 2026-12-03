class_name CinematicBars
extends CanvasLayer

const BAR_HEIGHT_RATIO := 0.12
const SLIDE_TIME := 0.5

@onready var _top_bar: ColorRect = $TopBar
@onready var _bottom_bar: ColorRect = $BottomBar


func slide_in() -> void:
	await _slide(_get_bar_height())


func slide_out() -> void:
	await _slide(0.0)


func _slide(height: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_top_bar, "offset_bottom", height, SLIDE_TIME)
	tween.tween_property(_bottom_bar, "offset_top", -height, SLIDE_TIME)
	await tween.finished


func _get_bar_height() -> float:
	return get_viewport().get_visible_rect().size.y * BAR_HEIGHT_RATIO
