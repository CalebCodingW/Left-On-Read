class_name GameOverScreen
extends Node3D

const FADE_IN_TIME := 2.0

@export_file("*.tscn") var title_scene_path: String

@onready var _player: Player = $Player
@onready var _camera: Camera3D = $Camera3D
@onready var _menu_button: Button = $Menu/MenuButton
@onready var _screen_fade: ScreenFade = $ScreenFade


func _ready() -> void:
	_camera.make_current()
	_player.set_physics_process(false)
	_player.start_defeat_pose()
	_screen_fade.start_black()
	_menu_button.disabled = true
	_menu_button.pressed.connect(_on_menu_button_pressed)
	await _screen_fade.fade_in(FADE_IN_TIME)
	_menu_button.disabled = false
	_menu_button.grab_focus()


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(title_scene_path)
