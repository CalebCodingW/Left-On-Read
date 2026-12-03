extends Node3D

const GAME_START_FADE_TIME := 2.0
const EXIT_WALK_TIME := 1.0
const STARTING_SPAWN_NAME := &"PlayerSpawn"
const BATTLE_EXIT_FADE_TIME := 2.0
const DEFEAT_HOLD_TIME := 1.0
const RESPAWN_FADE_TIME := 0.5
const DEFEAT_FADE_TIME := 2.0
const ENDING_FADE_TIME := 1.0
const ENDING_HOLD_TIME := 2.0

@export var starting_level: PackedScene
@export_file("*.tscn") var title_scene_path: String
@export_file("*.tscn") var game_over_scene_path: String

var _is_in_battle := false
var _is_changing_level := false
var _is_in_cutscene := false
var _current_level: Level
var _current_enemy: Enemy
var _player_return_position := Vector3.ZERO
var _enemy_return_position := Vector3.ZERO

@onready var _player: Player = $Player
@onready var _stage: BattleStage = $Stage
@onready var _battle_hud: BattleHud = $BattleHud
@onready var _battle: Battle = $Battle
@onready var _battle_transition: BattleTransition = $BattleTransition
@onready var _level_holder: Node3D = $LevelHolder
@onready var _screen_fade: ScreenFade = $ScreenFade
@onready var _ending_fade: ScreenFade = $EndingFade
@onready var _end_screen: EndScreen = $EndScreen


func _ready() -> void:
	_screen_fade.start_black()
	_player.health.changed.connect(_battle_hud.show_player_health)
	_stage.command_selected.connect(_battle.choose_command)
	_battle.enemy_defeated.connect(_end_battle)
	_battle.player_defeated.connect(_lose_battle)
	_battle.fled.connect(_flee_battle)
	_end_screen.menu_requested.connect(_return_to_title)
	_load_level(starting_level, STARTING_SPAWN_NAME)
	_player.lock_movement()
	var intro := _current_level.intro_cutscene
	if intro:
		intro.prepare(_player)
	await _screen_fade.fade_in(GAME_START_FADE_TIME)
	if intro:
		await intro.play(_player)
	_player.unlock_movement()


func _load_level(level_scene: PackedScene, spawn_name: StringName) -> void:
	if _current_level:
		_level_holder.remove_child(_current_level)
		_current_level.queue_free()

	_current_level = level_scene.instantiate() as Level
	_level_holder.add_child(_current_level)
	_current_level.exit_reached.connect(_change_level)
	_current_level.goal_reached.connect(_end_game)
	_current_level.player_fell.connect(_respawn_player)
	_current_level.step_sounds_changed.connect(_player.set_step_sounds)
	_player.set_step_sounds(_current_level.default_step_sounds)
	var boss_cutscene := _current_level.boss_cutscene
	if boss_cutscene:
		boss_cutscene.triggered.connect(_play_boss_cutscene)
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.player_touched.connect(_start_battle)
		enemy.health.changed.connect(_battle_hud.show_enemy_health)

	_player.global_position = _current_level.get_spawn_position(spawn_name)


func _respawn_player(spawn_name: StringName) -> void:
	_player.lock_movement()
	await _screen_fade.fade_out(RESPAWN_FADE_TIME)
	_player.velocity = Vector3.ZERO
	_player.global_position = _current_level.get_spawn_position(spawn_name)
	await _screen_fade.fade_in(RESPAWN_FADE_TIME)
	_player.unlock_movement()


func _play_boss_cutscene(cutscene: BossCutscene) -> void:
	if _is_in_battle or _is_changing_level or _is_in_cutscene:
		return
	_is_in_cutscene = true
	_player.lock_movement()
	await cutscene.play(_player)
	_is_in_cutscene = false
	_start_battle(cutscene.boss)


func _end_game() -> void:
	if _is_in_battle or _is_changing_level:
		return
	_is_changing_level = true
	_player.start_auto_walk()
	await _ending_fade.fade_out(ENDING_FADE_TIME)
	await get_tree().create_timer(ENDING_HOLD_TIME).timeout
	await _end_screen.reveal()


func _return_to_title() -> void:
	get_tree().change_scene_to_file(title_scene_path)


func _change_level(next_level_path: String, spawn_name: StringName) -> void:
	if _is_changing_level or _is_in_battle:
		return
	_is_changing_level = true
	_player.start_auto_walk()
	await _screen_fade.fade_out(EXIT_WALK_TIME)
	_player.lock_movement()
	_load_level(load(next_level_path) as PackedScene, spawn_name)
	await _screen_fade.fade_in()
	_player.unlock_movement()
	_is_changing_level = false


func _start_battle(enemy: Enemy) -> void:
	if _is_in_battle or _is_changing_level or _is_in_cutscene or _player.is_invincible:
		return
	_is_in_battle = true
	_current_enemy = enemy
	_player_return_position = _player.global_position
	_enemy_return_position = enemy.global_position

	_current_level.set_audio_paused(true)
	_player.enter_battle()
	enemy.enter_battle()
	await _battle_transition.cover()

	_player.global_position = _stage.get_player_position()
	_player.start_battle_pose()
	enemy.global_position = _stage.get_enemy_position()
	_stage.activate_camera()
	_battle_hud.show_player_health(_player.health.current, _player.health.maximum)
	_battle_hud.show_enemy_health(enemy.health.current, enemy.health.maximum)
	_battle_hud.open()
	await _battle_transition.reveal()

	_battle.start(_player, enemy, _stage)


func _end_battle() -> void:
	await _screen_fade.fade_out(BATTLE_EXIT_FADE_TIME)
	_current_enemy.queue_free()
	_return_to_overworld()
	await _screen_fade.fade_in()


func _lose_battle() -> void:
	await get_tree().create_timer(DEFEAT_HOLD_TIME).timeout
	await _screen_fade.fade_out(DEFEAT_FADE_TIME)
	get_tree().change_scene_to_file(game_over_scene_path)


func _flee_battle() -> void:
	await _screen_fade.fade_out(BATTLE_EXIT_FADE_TIME)
	_current_enemy.global_position = _enemy_return_position
	_current_enemy.exit_battle()
	_return_to_overworld()
	_player.start_invincibility()
	await _screen_fade.fade_in()


func _return_to_overworld() -> void:
	_battle_hud.close()
	_player.global_position = _player_return_position
	_player.exit_battle()
	_current_level.set_audio_paused(false)
	_is_in_battle = false
