class_name Enemy
extends CharacterBody3D

signal player_touched(enemy: Enemy)
signal attack_landed(damage: int)

const FLIP_SPEED_DEGREES_PER_SECOND := 900.0
const TURN_DELAY := 1.0
const IN_BATTLE_STATE := &"InBattle"
const WAITING_STATE := &"Waiting"
const CHASING_STATE := &"Chasing"
const MOVING_STATE := &"Moving"
const RECOVERING_STATE := &"Recovering"
const NOTICING_STATES: Array[StringName] = [MOVING_STATE, WAITING_STATE]

@export var direction := Vector3.RIGHT
@export var patrol_distance := 2.25
@export var attack_damage := 2
@export var battle_standoff := 0.75

var _heading := Vector3.RIGHT
var _is_facing_right := true

@onready var health: Health = $Health
@onready var _sprite: SpriteBase3D = $Sprite
@onready var _touch_area: Area3D = $TouchArea
@onready var _sight_area: Area3D = $SightArea
@onready var _state_machine: StateMachine = $StateMachine
@onready var _moving_state: MovingState = $StateMachine/Moving
@onready var _chasing_state: ChasingState = $StateMachine/Chasing


func _ready() -> void:
	add_to_group("enemies")
	_moving_state.configure(direction, patrol_distance)
	_heading = direction
	_is_facing_right = direction.x >= 0.0
	_sprite.rotation_degrees.y = 0.0 if _is_facing_right else 180.0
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


func enter_battle() -> void:
	_state_machine.transition_to(IN_BATTLE_STATE)
	_heading = Vector3.LEFT


func exit_battle() -> void:
	_state_machine.transition_to(RECOVERING_STATE)


func take_turn(_player: Player, _stage: BattleStage) -> void:
	await get_tree().create_timer(TURN_DELAY).timeout
	attack_landed.emit(attack_damage)


func receive_attack(damage: int) -> void:
	health.take_damage(damage)
	HurtFlash.play(_sprite)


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


func _on_touch_area_body_entered(body: Node3D) -> void:
	if _state_machine.current_state.name != IN_BATTLE_STATE and body is Player:
		player_touched.emit(self)


func _on_sight_area_body_entered(body: Node3D) -> void:
	if body is Player and _state_machine.current_state.name in NOTICING_STATES:
		_chasing_state.target = body
		_state_machine.transition_to(CHASING_STATE)


func _on_sight_area_body_exited(body: Node3D) -> void:
	if body is Player and _state_machine.current_state.name == CHASING_STATE:
		_state_machine.transition_to(WAITING_STATE)
