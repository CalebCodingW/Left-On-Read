class_name CommandMenu
extends Node3D

signal command_selected(command: CommandBlock.Command)

var _blocks: Array[CommandBlock] = []
var _selected_index := 0


func _ready() -> void:
	for child in get_children():
		if child is CommandBlock:
			_blocks.append(child)
	_update_selection()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action_pressed("command_left"):
		_move_selection(-1)
	elif event.is_action_pressed("command_right"):
		_move_selection(1)
	elif event.is_action_pressed("jump"):
		command_selected.emit(_blocks[_selected_index].command)
		get_viewport().set_input_as_handled()


func open() -> void:
	_selected_index = 0
	_update_selection()
	show()


func close() -> void:
	hide()


func _move_selection(step: int) -> void:
	_selected_index = wrapi(_selected_index + step, 0, _blocks.size())
	_update_selection()


func _update_selection() -> void:
	for index in _blocks.size():
		_blocks[index].set_selected(index == _selected_index)
