class_name State
extends Node3D

signal transition_requested(next_state_name: StringName)


func request_transition(next_state_name: StringName) -> void:
	transition_requested.emit(next_state_name)


func enter() -> void:
	set_physics_process(true)


func exit() -> void:
	set_physics_process(false)
