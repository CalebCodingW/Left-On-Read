class_name Enemy
extends CharacterBody3D

signal player_touched(enemy: Enemy)
signal attack_landed(damage: int)

const FLIP_SPEED_DEGREES_PER_SECOND := 900.0
const TURN_DELAY := 1.0
const RUN_SPEED := 8.0
const RUN_ANIMATION_SPEED := 3.0
const ARRIVAL_DISTANCE := 0.05
const HEADBUTT_IMPACT_TIME := 0.15
const HEADBUTT_HOLD_TIME := 0.4
const IDLE_ANIMATION := &"idle"
const WALK_ANIMATION := &"walk"
const HEADBUTT_ANIMATION := &"headbutt"
const IN_BATTLE_STATE := &"InBattle"
const WAITING_STATE := &"Waiting"
const CHASING_STATE := &"Chasing"
const MOVING_STATE := &"Moving"
const RECOVERING_STATE := &"Recovering"
const DEFEAT_TIME := 0.5
const NOTICING_STATES: Array[StringName] = [MOVING_STATE, WAITING_STATE]

@export var direction := Vector3.RIGHT
@export var patrol_distance := 2.25
@export var attack_damage := 2
@export var battle_standoff := 0.75

var _heading := Vector3.RIGHT
var _is_facing_right := true
var _step_sounds: Array[AudioStream] = []
var _step_index := 0

@onready var health: Health = $Health
@onready var _sprite: AnimatedSprite3D = $Sprite
@onready var _step_player: AudioStreamPlayer3D = $StepPlayer
@onready var _touch_area: Area3D = $TouchArea
@onready var _sight_area: Area3D = $SightArea
@onready var _state_machine: StateMachine = $StateMachine
@onready var _moving_state: MovingState = $StateMachine/Moving
@onready var _chasing_state: ChasingState = $StateMachine/Chasing
@export var is_escapable := true


func _ready() -> void:
	add_to_group("enemies")
	_moving_state.configure(direction, patrol_distance)
	_heading = direction
	_is_facing_right = direction.x >= 0.0
	_sprite.rotation_degrees.y = 0.0 if _is_facing_right else 180.0
	_sprite.frame_changed.connect(_on_sprite_frame_changed)
	_touch_area.body_entered.connect(_on_touch_area_body_entered)
	_sight_area.body_entered.connect(_on_sight_area_body_entered)
	_sight_area.body_exited.connect(_on_sight_area_body_exited)


func _physics_process(delta: float) -> void:
	var walk_velocity := (_state_machine.current_state as EnemyState).walk_velocity
	velocity.x = walk_velocity.x
	velocity.z = walk_velocity.z
	if walk_velocity != Vector3.ZERO:
		_heading = walk_velocity.normalized()

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
	_update_facing(delta)
	_update_animation(walk_velocity)


func enter_battle() -> void:
	_state_machine.transition_to(IN_BATTLE_STATE)
	_heading = Vector3.LEFT
	_sprite.play(IDLE_ANIMATION)


func exit_battle() -> void:
	_state_machine.transition_to(RECOVERING_STATE)


func set_step_sounds(step_sounds: Array[AudioStream]) -> void:
	_step_sounds = step_sounds


func take_turn(player: Player, stage: BattleStage) -> void:
	await get_tree().create_timer(TURN_DELAY).timeout
	var home := global_position
	stage.follow(self)
	await _run_to(_get_position_beside(player, battle_standoff))
	await _headbutt()
	await _return_home(home, stage)


func receive_attack(damage: int) -> void:
	health.take_damage(damage)
	HurtFlash.play(_sprite)
	
	
func defeat() -> void:
	var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_property(_sprite, "scale", Vector3.ZERO, DEFEAT_TIME)
	await tween.finished
	_sprite.hide()


func _headbutt() -> void:
	_sprite.play(HEADBUTT_ANIMATION)
	await get_tree().create_timer(HEADBUTT_IMPACT_TIME).timeout
	attack_landed.emit(attack_damage)
	await get_tree().create_timer(HEADBUTT_HOLD_TIME).timeout


func _run_to(destination: Vector3) -> void:
	var target := Vector3(destination.x, global_position.y, destination.z)
	_heading = global_position.direction_to(target)
	_sprite.speed_scale = RUN_ANIMATION_SPEED
	_sprite.play(WALK_ANIMATION)
	while global_position.distance_to(target) > ARRIVAL_DISTANCE:
		var step := RUN_SPEED * get_physics_process_delta_time()
		global_position = global_position.move_toward(target, step)
		await get_tree().physics_frame
	_sprite.speed_scale = 1.0


func _return_home(home: Vector3, stage: BattleStage) -> void:
	await _run_to(home)
	stage.stop_following()
	_heading = Vector3.LEFT
	_sprite.play(IDLE_ANIMATION)


func _get_position_beside(player: Player, standoff: float) -> Vector3:
	return player.global_position + Vector3.RIGHT * standoff


func _is_in_battle() -> bool:
	return _state_machine.current_state.name == IN_BATTLE_STATE


func _update_animation(walk_velocity: Vector3) -> void:
	if _is_in_battle():
		return
	_sprite.play(WALK_ANIMATION if walk_velocity != Vector3.ZERO else IDLE_ANIMATION)


func _update_facing(delta: float) -> void:
	if _heading.x > 0.0:
		_is_facing_right = true
	elif _heading.x < 0.0:
		_is_facing_right = false

	var target_rotation := 0.0 if _is_facing_right else 180.0
	_sprite.rotation_degrees.y = move_toward(
		_sprite.rotation_degrees.y,
		target_rotation,
		FLIP_SPEED_DEGREES_PER_SECOND * delta
	)


func _on_sprite_frame_changed() -> void:
	if _step_sounds.is_empty() or _sprite.animation != WALK_ANIMATION or not _is_in_battle():
		return
	_step_player.stream = _step_sounds[_step_index]
	_step_player.play()
	_step_index = (_step_index + 1) % _step_sounds.size()


func _on_touch_area_body_entered(body: Node3D) -> void:
	if not _is_in_battle() and body is Player:
		player_touched.emit(self)


func _on_sight_area_body_entered(body: Node3D) -> void:
	if body is Player and _state_machine.current_state.name in NOTICING_STATES:
		_chasing_state.target = body
		_state_machine.transition_to(CHASING_STATE)


func _on_sight_area_body_exited(body: Node3D) -> void:
	if body is Player and _state_machine.current_state.name == CHASING_STATE:
		_state_machine.transition_to(WAITING_STATE)
