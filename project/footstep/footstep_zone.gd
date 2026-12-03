class_name FootstepZone
extends Area3D

signal player_entered(step_sounds: Array[AudioStream])
signal player_exited

@export var step_sounds: Array[AudioStream] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		player_entered.emit(step_sounds)


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		player_exited.emit()
