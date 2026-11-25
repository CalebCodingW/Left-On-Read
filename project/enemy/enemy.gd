class_name Enemy
extends CharacterBody3D

signal player_touched(enemy: Enemy)

enum State { MOVING, WAITING, IN_BATTLE }

const SPEED := 1.5
const ARRIVAL_DISTANCE := 0.1
const WAIT_TIME := 3.0
const FLIP_SPEED_DEGREES_PER_SECOND := 900.0

@export var direction := Vector3.RIGHT
@export var patrol_distance := 2.25

var _state := State.MOVING
var _wait_timer := 0.0
var _is_facing_right := true
var _is_heading_to_end := true
var _patrol_start := Vector3.ZERO
var _patrol_end := Vector3.ZERO

@onready var health: Health = $Health
@onready var _sprite: Sprite3D = $Sprite3D
@onready var _touch_area: Area3D = $TouchArea


func _ready() -> void:
	add_to_group("enemies")
	_patrol_start = global_position
	_patrol_end = global_position + direction.normalized() * patrol_distance
	_is_facing_right = direction.x >= 0.0
	_sprite.rotation_degrees.y = 0.0 if _is_facing_right else 180.0
	_touch_area.body_entered.connect(_on_touch_area_body_entered)


func _physics_process(delta: float) -> void:
	var walk_velocity := Vector3.ZERO
	match _state:
		State.MOVING:
			walk_velocity = _patrol()
		State.WAITING:
			_wait(delta)

	velocity.x = walk_velocity.x
	velocity.z = walk_velocity.z

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
	_update_facing(delta)


func enter_battle() -> void:
	_state = State.IN_BATTLE
	direction = Vector3.LEFT


func exit_battle() -> void:
	_state = State.WAITING
	_wait_timer = WAIT_TIME


func _patrol() -> Vector3:
	var target := _patrol_end if _is_heading_to_end else _patrol_start
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() <= ARRIVAL_DISTANCE:
		_state = State.WAITING
		_wait_timer = WAIT_TIME
		return Vector3.ZERO

	direction = to_target.normalized()
	return direction * SPEED


func _wait(delta: float) -> void:
	_wait_timer -= delta
	if _wait_timer <= 0.0:
		_is_heading_to_end = not _is_heading_to_end
		_state = State.MOVING


func _update_facing(delta: float) -> void:
	if direction.x > 0.0:
		_is_facing_right = true
	elif direction.x < 0.0:
		_is_facing_right = false

	var target_rotation := 0.0 if _is_facing_right else 180.0
	_sprite.rotation_degrees.y = move_toward(
		_sprite.rotation_degrees.y,
		target_rotation,
		FLIP_SPEED_DEGREES_PER_SECOND * delta
	)


func _on_touch_area_body_entered(body: Node3D) -> void:
	if _state != State.IN_BATTLE and body is Player:
		player_touched.emit(self)
