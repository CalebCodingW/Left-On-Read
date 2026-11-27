class_name Level
extends Node3D

signal exit_reached(next_level_path: String)

@onready var _player_spawn: Marker3D = $PlayerSpawn


func _ready() -> void:
	for node in find_children("*", "Area3D", true, false):
		var level_exit := node as LevelExit
		if level_exit:
			level_exit.player_entered.connect(exit_reached.emit)


func get_spawn_position() -> Vector3:
	return _player_spawn.global_position
