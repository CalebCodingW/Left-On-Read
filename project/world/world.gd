extends Node3D

var _is_in_battle := false
var _current_enemy: Enemy
var _player_return_position := Vector3.ZERO
var _enemy_return_position := Vector3.ZERO

@onready var _player: Player = $Player
@onready var _stage: BattleStage = $Stage
@onready var _battle_hud: BattleHud = $BattleHud
@onready var _battle: Battle = $Battle


func _ready() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.player_touched.connect(_start_battle)
		enemy.health.changed.connect(_battle_hud.show_enemy_health)
	_player.health.changed.connect(_battle_hud.show_player_health)
	_stage.command_selected.connect(_battle.choose_command)
	_battle.enemy_defeated.connect(_end_battle)
	_battle.fled.connect(_flee_battle)


func _start_battle(enemy: Enemy) -> void:
	if _is_in_battle or _player.is_invincible:
		return
	_is_in_battle = true
	_current_enemy = enemy
	_player_return_position = _player.global_position
	_enemy_return_position = enemy.global_position

	_player.global_position = _stage.get_player_position()
	_player.enter_battle()

	enemy.global_position = _stage.get_enemy_position()
	enemy.enter_battle()

	_stage.activate_camera()

	_battle_hud.show_player_health(_player.health.current, _player.health.maximum)
	_battle_hud.show_enemy_health(enemy.health.current, enemy.health.maximum)
	_battle_hud.open()

	_battle.start(_player, enemy, _stage)


func _end_battle() -> void:
	_current_enemy.queue_free()
	_return_to_overworld()


func _flee_battle() -> void:
	_current_enemy.global_position = _enemy_return_position
	_current_enemy.exit_battle()
	_return_to_overworld()
	_player.start_invincibility()


func _return_to_overworld() -> void:
	_battle_hud.close()
	_player.global_position = _player_return_position
	_player.exit_battle()
	_is_in_battle = false
