class_name CommandBlock
extends Node3D

enum Command { ATTACK, FLEE, BLOCK }

const SELECTED_SCALE := 1.25
const SCALE_TIME := 0.1

@export var command := Command.ATTACK
@export var label_text := "ATTACK"
@export var block_color := Color.ORANGE


var _scale_tween: Tween

@onready var _mesh: MeshInstance3D = $Mesh
@onready var _label: Label3D = $Label


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = block_color
	_mesh.material_override = material
	_label.text = label_text


func set_selected(is_selected: bool) -> void:
	if _scale_tween:
		_scale_tween.kill()
	var target_scale := Vector3.ONE * (SELECTED_SCALE if is_selected else 1.0)
	_scale_tween = create_tween()
	_scale_tween.tween_property(self, "scale", target_scale, SCALE_TIME)
