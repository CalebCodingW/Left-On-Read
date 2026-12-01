class_name StateMachine
extends Node3D

@export var initial_state: State

var current_state: State

var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		var state := child as State
		if state:
			_states[state.name] = state
			state.transition_requested.connect(transition_to)
			state.set_physics_process(false)
	transition_to(initial_state.name)


func transition_to(state_name: StringName) -> void:
	if current_state:
		current_state.exit()
	current_state = _states[state_name]
	current_state.enter()
