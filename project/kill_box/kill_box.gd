class_name KillBox
extends Area3D

signal player_entered(spawn_name: StringName)

@export var respawn_spawn_name := &"Level1Spawn"


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_entered.emit(respawn_spawn_name)
