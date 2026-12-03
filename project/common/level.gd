class_name Level
extends Node3D

signal exit_reached(next_level_path: String, spawn_name: StringName)
signal goal_reached
signal player_fell(spawn_name: StringName)
signal step_sounds_changed(step_sounds: Array[AudioStream])

@export var intro_cutscene: IntroCutscene
@export var boss_cutscene: BossCutscene
@export var default_step_sounds: Array[AudioStream] = []


func _ready() -> void:
	for area in find_children("*", "Area3D", true, false):
		var level_exit := area as LevelExit
		if level_exit:
			level_exit.player_entered.connect(exit_reached.emit)
		var goal := area as LevelGoal
		if goal:
			goal.player_entered.connect(goal_reached.emit)
		var kill_box := area as KillBox
		if kill_box:
			kill_box.player_entered.connect(player_fell.emit)
		var footstep_zone := area as FootstepZone
		if footstep_zone:
			footstep_zone.player_entered.connect(step_sounds_changed.emit)
			footstep_zone.player_exited.connect(_restore_default_step_sounds)


func get_spawn_position(spawn_name: StringName) -> Vector3:
	var spawn_point := get_node(NodePath(spawn_name)) as Marker3D
	return spawn_point.global_position


func set_audio_paused(is_paused: bool) -> void:
	for audio_player: AudioStreamPlayer in find_children("*", "AudioStreamPlayer", true, false):
		audio_player.stream_paused = is_paused
	for audio_player: AudioStreamPlayer3D in find_children("*", "AudioStreamPlayer3D", true, false):
		audio_player.stream_paused = is_paused


func _restore_default_step_sounds() -> void:
	step_sounds_changed.emit(default_step_sounds)
