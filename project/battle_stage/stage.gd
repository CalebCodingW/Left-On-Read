class_name BattleStage
extends Node3D

@onready var _player_spot: Marker3D = $PlayerSpot
@onready var _enemy_spot: Marker3D = $EnemySpot
@onready var _stage_camera: Camera3D = $StageCamera


func get_player_position() -> Vector3:
	return _player_spot.global_position


func get_enemy_position() -> Vector3:
	return _enemy_spot.global_position


func activate_camera() -> void:
	_stage_camera.make_current()
