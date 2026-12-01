class_name CameraZone
extends Area3D

@export var camera: Camera3D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		camera.make_current()


func _on_body_exited(body: Node3D) -> void:
	var player := body as Player
	if player and camera.current:
		player.activate_camera()
