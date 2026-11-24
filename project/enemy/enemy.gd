class_name Enemy
extends CharacterBody3D

signal player_touched(enemy: Enemy)

enum State { MOVING, WAITING, IN_BATTLE }

const SPEED := 1.5
const MOVE_TIME := 1.5
const WAIT_TIME := 3.0
const FLIP_SPEED_DEGREES_PER_SECOND := 1200.0

@export var direction := Vector3.RIGHT

var _state := State.MOVING
var _timer := MOVE_TIME
var _is_facing_right := true

@onready var _sprite: Sprite3D = $Sprite3D
@onready var _touch_area: Area3D = $TouchArea
@onready var health: Health = $Health

func _ready() -> void:
	add_to_group("enemies")
	_is_facing_right = direction.x >= 0.0
	_sprite.rotation_degrees.y = 0.0 if _is_facing_right else 180.0
	_touch_area.body_entered.connect(_on_touch_area_body_entered)


func _physics_process(delta: float) -> void:
	if _state != State.IN_BATTLE:
		_timer -= delta
		if _timer <= 0.0:
			_advance_state()

	var walk_speed := SPEED if _state == State.MOVING else 0.0
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed

	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()
	_update_facing(delta)


func enter_battle() -> void:
	_state = State.IN_BATTLE
	direction = Vector3.LEFT
	
func exit_battle() -> void:
	_state = State.WAITING
	_timer = WAIT_TIME


func _advance_state() -> void:
	if _state == State.MOVING:
		_state = State.WAITING
		_timer = WAIT_TIME
	else:
		direction = -direction
		_state = State.MOVING
		_timer = MOVE_TIME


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
