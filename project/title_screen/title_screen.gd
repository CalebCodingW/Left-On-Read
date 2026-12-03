class_name TitleScreen
extends Node3D

const BOB_HEIGHT := 0.05
const BOB_TIME := 4
const MUSIC_FADE_TIME := 1.5
const SILENT_DECIBELS := -60.0

@export var world_scene: PackedScene

@onready var _music: AudioStreamPlayer = $Music
@onready var _book: Node3D = $Book
@onready var _logo: Node3D = $Logo
@onready var _play_button: Button = $Menu/PlayButton
@onready var _instructions_button: Button = $Menu/InstructionsButton
@onready var _instructions_layer: CanvasLayer = $InstructionsLayer
@onready var _close_button: Button = $InstructionsLayer/CloseButton
@onready var _screen_fade: ScreenFade = $ScreenFade


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_instructions_button.pressed.connect(_open_instructions)
	_close_button.pressed.connect(_close_instructions)
	_play_button.grab_focus()
	_start_bobbing(_book, 1.0)
	_start_bobbing(_logo, -1.0)


func _unhandled_input(event: InputEvent) -> void:
	if _instructions_layer.visible and event.is_action_pressed("ui_cancel"):
		_close_instructions()
		get_viewport().set_input_as_handled()


func _start_bobbing(target: Node3D, first_direction: float) -> void:
	var rest_height := target.position.y
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(target, "position:y", rest_height + BOB_HEIGHT * first_direction, BOB_TIME)
	tween.tween_property(target, "position:y", rest_height - BOB_HEIGHT * first_direction, BOB_TIME)


func _open_instructions() -> void:
	_set_menu_disabled(true)
	_instructions_layer.show()
	_close_button.grab_focus()


func _close_instructions() -> void:
	_instructions_layer.hide()
	_set_menu_disabled(false)
	_instructions_button.grab_focus()


func _set_menu_disabled(is_disabled: bool) -> void:
	_play_button.disabled = is_disabled
	_instructions_button.disabled = is_disabled


func _fade_out_music() -> void:
	create_tween().tween_property(_music, "volume_db", SILENT_DECIBELS, MUSIC_FADE_TIME)


func _on_play_button_pressed() -> void:
	_set_menu_disabled(true)
	_fade_out_music()
	await _screen_fade.fade_out()
	get_tree().change_scene_to_packed(world_scene)
