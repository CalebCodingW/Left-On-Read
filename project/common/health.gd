class_name Health
extends Node

signal changed(current: int, maximum: int)
signal depleted

@export var maximum := 4

var current := 0


func _ready() -> void:
	current = maximum


func take_damage(amount: int) -> void:
	current = maxi(current - amount, 0)
	changed.emit(current, maximum)
	if current == 0:
		depleted.emit()
