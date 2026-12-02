class_name BattleStage
extends Node3D

signal command_selected(command: CommandBlock.Command)

@onready var _player_spot: Marker3D = $PlayerSpot
@onready var _enemy_spot: Marker3D = $EnemySpot
@onready var _battle_camera: Camera3D = $BattleCamera
@onready var _command_menu: CommandMenu = $CommandMenu
@onready var _camera: BattleCamera = $BattleCamera


func _ready() -> void:
	_command_menu.close()
	_command_menu.command_selected.connect(command_selected.emit)


func get_player_position() -> Vector3:
	return _player_spot.global_position


func get_enemy_position() -> Vector3:
	return _enemy_spot.global_position


func activate_camera() -> void:
	_battle_camera.make_current()


func open_command_menu() -> void:
	_command_menu.open()
	
	
func close_command_menu() -> void:
	_command_menu.close()
	
	
func follow(target: Node3D) -> void:
	_camera.follow(target)


func stop_following() -> void:
	_camera.stop_following()
