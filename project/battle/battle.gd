class_name Battle
extends Node

signal player_defeated
signal enemy_defeated
signal fled

const ATTACK_DAMAGE := 3
const BLOCK_DAMAGE_MULTIPLIER := 0.5

var _player: Player
var _enemy: Enemy
var _stage: BattleStage
var _is_player_turn := false
var _is_blocking := false

@onready var _flee_prompt: Flee = $Flee


func _ready() -> void:
	_flee_prompt.succeeded.connect(_on_flee_succeeded)
	_flee_prompt.failed.connect(_run_enemy_turn)


func start(player: Player, enemy: Enemy, stage: BattleStage) -> void:
	_player = player
	_enemy = enemy
	_stage = stage
	_enemy.set_step_sounds(_stage.step_sounds)
	_player.set_battle_step_sounds(_stage.step_sounds)
	if not _enemy.attack_landed.is_connected(_hurt_player):
		_enemy.attack_landed.connect(_hurt_player)
	_stage.start_music()
	_begin_player_turn()


func choose_command(command: CommandBlock.Command) -> void:
	if not _is_player_turn:
		return
	match command:
		CommandBlock.Command.ATTACK:
			_attack()
		CommandBlock.Command.FLEE:
			_start_flee()
		CommandBlock.Command.BLOCK:
			_block()


func _begin_player_turn() -> void:
	_is_player_turn = true
	_stage.open_command_menu()


func _attack() -> void:
	_is_player_turn = false
	_stage.close_command_menu()
	var start_position := _player.global_position
	_stage.follow(_player)
	await _player.run_to(_get_attack_position())
	_player.attack_hit.connect(_hit_enemy, CONNECT_ONE_SHOT)
	await _player.attack()
	var is_enemy_defeated := _enemy.health.current == 0
	if is_enemy_defeated:
		_stage.stop_music()
		await _enemy.defeat()
	await _player.run_to(start_position)
	_stage.stop_following()
	_player.start_battle_pose()
	if is_enemy_defeated:
		await _celebrate_victory()
		return
	_run_enemy_turn()


func _celebrate_victory() -> void:
	_stage.show_victory()
	await _stage.wait_for_victory_fanfare()
	_stage.hide_victory()
	enemy_defeated.emit()


func _get_attack_position() -> Vector3:
	return _enemy.global_position + Vector3.LEFT * _enemy.battle_standoff


func _hit_enemy() -> void:
	_stage.play_hit_sound()
	_enemy.receive_attack(ATTACK_DAMAGE)


func _block() -> void:
	_is_player_turn = false
	_is_blocking = true
	_stage.close_command_menu()
	_player.start_block_pose()
	_run_enemy_turn()


func _start_flee() -> void:
	_is_player_turn = false
	_stage.close_command_menu()
	_flee_prompt.start()


func _on_flee_succeeded() -> void:
	if not _enemy.is_escapable:
		await _player.fail_to_escape()
		_run_enemy_turn()
		return
	_stage.stop_music()
	fled.emit()


func _run_enemy_turn() -> void:
	await _enemy.take_turn(_player, _stage)
	if _player.health.current == 0:
		_player.start_defeat_pose()
		_stage.stop_music()
		player_defeated.emit()
		return
	if _is_blocking:
		_is_blocking = false
		_player.start_battle_pose()
	_begin_player_turn()


func _hurt_player(damage: int) -> void:
	_player.health.take_damage(_get_incoming_damage(damage))
	_player.flash_hurt()
	if not _is_blocking:
		_player.flinch()


func _get_incoming_damage(damage: int) -> int:
	if _is_blocking:
		return ceili(damage * BLOCK_DAMAGE_MULTIPLIER)
	return damage
