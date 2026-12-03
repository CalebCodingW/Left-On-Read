class_name TitleScreen
extends Node3D

const FADE_OUT_TIME := 2.0
const BOB_HEIGHT := 0.05
const BOB_TIME := 4
const MUSIC_FADE_TIME := 1.5
const SILENT_DECIBELS := -60.0

@onready var _music: AudioStreamPlayer = $Music

@export var world_scene: PackedScene

@onready var _book: Node3D = $Book
@onready var _logo: Node3D = $Logo
@onready var _play_button: Button = $Menu/PlayButton
@onready var _screen_fade: ScreenFade = $ScreenFade


func _ready() -> void:
	_play_button.pressed.connect(_on_play_button_pressed)
	_play_button.grab_focus()
	_start_bobbing(_book, 1.0)
	_start_bobbing(_logo, -1.0)


func _start_bobbing(target: Node3D, first_direction: float) -> void:
	var rest_height := target.position.y
	var tween := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(target, "position:y", rest_height + BOB_HEIGHT * first_direction, BOB_TIME)
	tween.tween_property(target, "position:y", rest_height - BOB_HEIGHT * first_direction, BOB_TIME)


func _on_play_button_pressed() -> void:
	_play_button.disabled = true
	await _screen_fade.fade_out()
	get_tree().change_scene_to_packed(world_scene)
	
func _fade_out_music() -> void:
	create_tween().tween_property(_music, "volume_db", SILENT_DECIBELS, MUSIC_FADE_TIME)
