extends Node3D

var _is_in_battle := false

@onready var _player: Player = $Player
@onready var _stage: BattleStage = $Stage


func _ready() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.player_touched.connect(_start_battle)


func _start_battle(enemy: Enemy) -> void:
	if _is_in_battle:
		return
	_is_in_battle = true

	_player.global_position = _stage.get_player_position()
	_player.enter_battle()

	enemy.global_position = _stage.get_enemy_position()
	enemy.enter_battle()

	_stage.activate_camera()

	_player.global_position = _stage.get_player_position()
	_player.enter_battle()

	enemy.global_position = _stage.get_enemy_position()
	enemy.enter_battle()
