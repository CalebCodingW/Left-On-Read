class_name DialogueBox
extends CanvasLayer

const SECONDS_PER_CHARACTER := 0.06
const LINE_HOLD_TIME := 1.2

@onready var _panel: PanelContainer = $Panel
@onready var _text: RichTextLabel = $Panel/Text


func _ready() -> void:
	_panel.hide()


func say(line: String) -> void:
	_text.text = line
	_text.visible_ratio = 0.0
	_panel.show()
	var duration := _text.get_total_character_count() * SECONDS_PER_CHARACTER
	var tween := create_tween()
	tween.tween_property(_text, "visible_ratio", 1.0, duration)
	await tween.finished
	await get_tree().create_timer(LINE_HOLD_TIME).timeout


func close() -> void:
	_panel.hide()
