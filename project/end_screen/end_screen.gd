class_name EndScreen
extends CanvasLayer

signal menu_requested

const REVEAL_TIME := 1.0

@onready var _label: Label = $Label
@onready var _menu_button: Button = $MenuButton


func _ready() -> void:
	_label.modulate.a = 0.0
	_menu_button.modulate.a = 0.0
	_menu_button.disabled = true
	_menu_button.pressed.connect(_on_menu_button_pressed)


func reveal() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_label, "modulate:a", 1.0, REVEAL_TIME)
	tween.tween_property(_menu_button, "modulate:a", 1.0, REVEAL_TIME)
	await tween.finished
	_menu_button.disabled = false
	_menu_button.grab_focus()


func _on_menu_button_pressed() -> void:
	_menu_button.disabled = true
	menu_requested.emit()
