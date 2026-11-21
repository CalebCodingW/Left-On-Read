class_name Battle
extends Node

signal enemy_defeated

const ATTACK_DAMAGE := 2
const ENEMY_DAMAGE := 2
const ENEMY_TURN_DELAY := 1.0

var _player: Player
var _enemy: Enemy
var _stage: BattleStage
var _is_player_turn := false


func start(player: Player, enemy: Enemy, stage: BattleStage) -> void:
	_player = player
	_enemy = enemy
	_stage = stage
	_begin_player_turn()


func choose_command(command: CommandBlock.Command) -> void:
	if not _is_player_turn:
		return
	if command == CommandBlock.Command.ATTACK:
		_attack()


func _begin_player_turn() -> void:
	_is_player_turn = true
	_stage.open_command_menu()


func _attack() -> void:
	_is_player_turn = false
	_stage.close_command_menu()
	_enemy.health.take_damage(ATTACK_DAMAGE)
	if _enemy.health.current == 0:
		enemy_defeated.emit()
		return

	await get_tree().create_timer(ENEMY_TURN_DELAY).timeout
	_player.health.take_damage(ENEMY_DAMAGE)
	if _player.health.current == 0:
		return

	_begin_player_turn()
