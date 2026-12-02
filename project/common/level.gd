class_name Level
extends Node3D

signal exit_reached(next_level_path: String, spawn_name: StringName)
signal goal_reached

@export var intro_cutscene: IntroCutscene

func _ready() -> void:
	for area in find_children("*", "Area3D", true, false):
		var level_exit := area as LevelExit
		if level_exit:
			level_exit.player_entered.connect(exit_reached.emit)
		var goal := area as LevelGoal
		if goal:
			goal.player_entered.connect(goal_reached.emit)


func get_spawn_position(spawn_name: StringName) -> Vector3:
	var spawn_point := get_node(NodePath(spawn_name)) as Marker3D
	return spawn_point.global_position
