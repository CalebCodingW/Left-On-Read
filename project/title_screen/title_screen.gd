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
@onready var _credits_button: Button = $Menu/CreditsButton
@onready var _instructions_layer: CanvasLayer = $InstructionsLayer
@onready var _instructions_close_button: Button = $InstructionsLayer/CloseButton
@onready var _credits_layer: CanvasLayer = $CreditsLayer
@onready var _credits_close_button: Button = $CreditsLayer/CloseButton
@onready var _credits_text: RichTextLabel = $CreditsLayer/Panel/Credits
@onready var _screen_fade: ScreenFade = $ScreenFade


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_instructions_button.pressed.connect(_open_overlay.bind(_instructions_layer, _instructions_close_button))
	_instructions_close_button.pressed.connect(_close_overlay.bind(_instructions_layer, _instructions_button))
	_credits_button.pressed.connect(_open_overlay.bind(_credits_layer, _credits_close_button))
	_credits_close_button.pressed.connect(_close_overlay.bind(_credits_layer, _credits_button))
	_play_button.grab_focus()
	_start_bobbing(_book, 1.0)
	_start_bobbing(_logo, -1.0)
	_credits_text.append_text("\n\n[b]Godot Engine License[/b]\n")
	_credits_text.add_text(Engine.get_license_text())
	_credits_text.append_text("\n\n[b]FreeType[/b]\n")
	_credits_text.add_text("Portions of this software are copyright (c) 2026 The FreeType Project (www.freetype.org). All rights reserved.")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _instructions_layer.visible:
		_close_overlay(_instructions_layer, _instructions_button)
	elif _credits_layer.visible:
		_close_overlay(_credits_layer, _credits_button)
	else:
		return
	get_viewport().set_input_as_handled()


func _start_bobbing(target: Node3D, first_direction: float) -> void:
	var rest_height := target.position.y
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(target, "position:y", rest_height + BOB_HEIGHT * first_direction, BOB_TIME)
	tween.tween_property(target, "position:y", rest_height - BOB_HEIGHT * first_direction, BOB_TIME)


func _open_overlay(layer: CanvasLayer, close_button: Button) -> void:
	_set_menu_disabled(true)
	layer.show()
	close_button.grab_focus()


func _close_overlay(layer: CanvasLayer, opening_button: Button) -> void:
	layer.hide()
	_set_menu_disabled(false)
	opening_button.grab_focus()


func _set_menu_disabled(is_disabled: bool) -> void:
	_play_button.disabled = is_disabled
	_instructions_button.disabled = is_disabled
	_credits_button.disabled = is_disabled


func _fade_out_music() -> void:
	create_tween().tween_property(_music, "volume_db", SILENT_DECIBELS, MUSIC_FADE_TIME)


func _on_play_button_pressed() -> void:
	_set_menu_disabled(true)
	_fade_out_music()
	await _screen_fade.fade_out()
	get_tree().change_scene_to_packed(world_scene)
