class_name BattleStage
extends Node3D

signal command_selected(command: CommandBlock.Command)

const MUSIC_FADE_TIME := 1.0
const SILENT_DECIBELS := -60.0
const VICTORY_POP_TIME := 0.4

@export var step_sounds: Array[AudioStream] = []

@onready var _player_spot: Marker3D = $PlayerSpot
@onready var _enemy_spot: Marker3D = $EnemySpot
@onready var _camera: BattleCamera = $BattleCamera
@onready var _command_menu: CommandMenu = $CommandMenu
@onready var _music: AudioStreamPlayer = $Music
@onready var _select_sound: AudioStreamPlayer = $SelectSound
@onready var _hit_sound: AudioStreamPlayer = $HitSound
@onready var _victory_label: Label = $VictoryLayer/VictoryLabel
@onready var _victory_fanfare: AudioStreamPlayer = $VictoryFanfare
@onready var _music_volume: float = _music.volume_db


func _ready() -> void:
	_command_menu.close()
	_command_menu.command_selected.connect(_on_command_selected)


func get_player_position() -> Vector3:
	return _player_spot.global_position


func get_enemy_position() -> Vector3:
	return _enemy_spot.global_position


func activate_camera() -> void:
	_camera.make_current()


func open_command_menu() -> void:
	_command_menu.open()


func close_command_menu() -> void:
	_command_menu.close()


func follow(target: Node3D) -> void:
	_camera.follow(target)


func stop_following() -> void:
	_camera.stop_following()


func play_hit_sound() -> void:
	_hit_sound.play()


func show_victory() -> void:
	_victory_label.pivot_offset = _victory_label.size / 2.0
	_victory_label.scale = Vector2.ZERO
	_victory_label.show()
	_victory_fanfare.play()
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_victory_label, "scale", Vector2.ONE, VICTORY_POP_TIME)


func hide_victory() -> void:
	_victory_label.hide()
	

func wait_for_victory_fanfare() -> void:
	if _victory_fanfare.playing:
		await _victory_fanfare.finished


func start_music() -> void:
	_music.volume_db = _music_volume
	_music.play()


func stop_music() -> void:
	var tween := create_tween()
	tween.tween_property(_music, "volume_db", SILENT_DECIBELS, MUSIC_FADE_TIME)
	tween.tween_callback(_music.stop)


func _on_command_selected(command: CommandBlock.Command) -> void:
	_select_sound.play()
	command_selected.emit(command)
