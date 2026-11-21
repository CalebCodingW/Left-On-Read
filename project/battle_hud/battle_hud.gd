class_name BattleHud
extends CanvasLayer

@onready var _player_health_label: Label = $PlayerHealthLabel
@onready var _enemy_health_label: Label = $EnemyHealthLabel


func _ready() -> void:
	hide()


func open() -> void:
	show()

func close() -> void:
	hide()

func show_player_health(current: int, maximum: int) -> void:
	_player_health_label.text = "HP %d/%d" % [current, maximum]


func show_enemy_health(current: int, maximum: int) -> void:
	_enemy_health_label.text = "ENEMY HP %d/%d" % [current, maximum]
