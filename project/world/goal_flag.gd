class_name GoalFlag
extends Area3D

signal player_reached


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		set_deferred("monitoring", false)
		player_reached.emit()
