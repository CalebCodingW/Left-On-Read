class_name BossCutscene
extends Node3D

signal triggered(cutscene: BossCutscene)

const DIVE_TIME := 0.3
const LANDING_HOLD_TIME := 0.2
const ROAR_PAUSE := 2.0
const ROAR_LINE := "[shake rate=30.0 level=12]ROAAAARRRR![/shake]"
const PLAYER_SPEAK_LINE := "Come on, I was so close!"
const PLAYER_BATTLE_LINE := "I don't know what's going on...BUT GET OUTTA MY WAY!"

@export var boss: Enemy

@onready var _trigger: Area3D = $Trigger
@onready var _bars: CinematicBars = $CinematicBars
@onready var _camera: Camera3D = $CutsceneCamera
@onready var _dive_start: Marker3D = $DiveStart
@onready var _landing_spot: Marker3D = $LandingSpot
@onready var _minotaur: AnimatedSprite3D = $Minotaur
@onready var _dialogue: DialogueBox = $DialogueBox
@onready var _slam_sound: AudioStreamPlayer = $SlamSound
@onready var _roar_sound: AudioStreamPlayer = $RoarSound


func _ready() -> void:
	_minotaur.hide()
	_trigger.body_entered.connect(_on_trigger_body_entered)


func play(player: Player) -> void:
	_camera.make_current()
	player.face(false)
	await _bars.slide_in()
	await _dive()
	player.start_scared_pose()
	await get_tree().create_timer(LANDING_HOLD_TIME).timeout
	_minotaur.play("idle")
	await get_tree().create_timer(ROAR_PAUSE).timeout
	_minotaur.play("roar")
	_roar_sound.play()
	await _dialogue.say(ROAR_LINE)
	_minotaur.play("idle")
	player.start_speak_pose()
	await _dialogue.say(PLAYER_SPEAK_LINE)
	player.start_battle_pose()
	player.face(false)
	await _dialogue.say(PLAYER_BATTLE_LINE)
	_dialogue.close()
	await _bars.slide_out()
	_hand_over_to_boss()


func _dive() -> void:
	_minotaur.global_position = _dive_start.global_position
	_minotaur.play("dive")
	_minotaur.show()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(_minotaur, "global_position", _landing_spot.global_position, DIVE_TIME)
	await tween.finished
	_slam_sound.play()


func _hand_over_to_boss() -> void:
	boss.global_position = _landing_spot.global_position
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.show()
	_minotaur.hide()


func _on_trigger_body_entered(body: Node3D) -> void:
	if body is Player:
		_trigger.set_deferred("monitoring", false)
		triggered.emit(self)
