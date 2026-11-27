class_name LevelExit
extends Area3D

signal player_entered(next_level_path: String, spawn_name: StringName)

@export_file("*.tscn") var next_level_path: String
@export var spawn_name: StringName


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_entered.emit(next_level_path, spawn_name)
