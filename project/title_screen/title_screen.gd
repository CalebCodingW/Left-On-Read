class_name TitleScreen
extends Node3D

const FADE_OUT_TIME := 2.0

@export var world_scene: PackedScene

@onready var _play_button: Button = $Menu/PlayButton
@onready var _screen_fade: ScreenFade = $ScreenFade


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.grab_focus()


func _on_play_button_pressed() -> void:
	_play_button.disabled = true
	await _screen_fade.fade_out(FADE_OUT_TIME)
	get_tree().change_scene_to_packed(world_scene)
