extends Node3D

var _is_in_battle := false

@onready var _player: Player = $Player
@onready var _stage: BattleStage = $Stage
@onready var _goal: GoalFlag = $GoalFlag
@onready var _level_clear_label: Label = $Interface/LevelClearLabel


func _ready() -> void:
	for enemy: Enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.player_touched.connect(_start_battle)
	_goal.player_reached.connect(_clear_level)
	_stage.command_selected.connect(_on_command_selected)


func _start_battle(enemy: Enemy) -> void:
	if _is_in_battle:
		return
	_is_in_battle = true

	_player.global_position = _stage.get_player_position()
	_player.enter_battle()

	enemy.global_position = _stage.get_enemy_position()
	enemy.enter_battle()

	_stage.activate_camera()
	_stage.open_command_menu()

func _on_command_selected(command: CommandBlock.Command) -> void:
	print(CommandBlock.Command.keys()[command])

func _clear_level() -> void:
	_level_clear_label.show()
