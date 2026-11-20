class_name Player
extends CharacterBody3D

const SPEED := 4.0
const JUMP_VELOCITY := 3.5
const FLIP_SPEED_DEGREES_PER_SECOND := 1200.0

var _can_move := true
var _is_facing_right := true

@onready var _sprite: Node3D = $Sprite


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_direction := Vector2.ZERO
	if _can_move:
		input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if Input.is_action_just_pressed("ui_accept") and is_on_floor():
			velocity.y = JUMP_VELOCITY

	var direction := (transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	_update_facing(input_direction.x, delta)
	move_and_slide()


func enter_battle() -> void:
	_can_move = false
	velocity = Vector3.ZERO
	_is_facing_right = true


func _update_facing(horizontal_input: float, delta: float) -> void:
	if horizontal_input > 0.0:
		_is_facing_right = true
	elif horizontal_input < 0.0:
		_is_facing_right = false

	var target_rotation := 0.0 if _is_facing_right else 180.0
	_sprite.rotation_degrees.y = move_toward(
		_sprite.rotation_degrees.y,
		target_rotation,
		FLIP_SPEED_DEGREES_PER_SECOND * delta
	)
