extends CharacterBody3D

const SPEED := 1.5
const MOVE_TIME := 1.5
const WAIT_TIME := 3.0
const FLIP_SPEED := 900.0 

@export var direction := Vector3(1, 0, 0)


@onready var sprite: Sprite3D = $Sprite3D


enum State { MOVING, WAITING }
var state := State.MOVING
var timer := MOVE_TIME
var face_right := true


func _ready() -> void:
	face_right = direction.x >= 0.0
	sprite.rotation_degrees.y = 0.0 if face_right else 180.0


func _physics_process(delta: float) -> void:
	timer -= delta
	if timer <= 0.0:
		_next_state()


	if state == State.MOVING:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta


	move_and_slide()
	_update_facing(delta)


func _next_state() -> void:
	if state == State.MOVING:
		state = State.WAITING
		timer = WAIT_TIME
	else:
		direction = -direction  # turn around
		state = State.MOVING
		timer = MOVE_TIME


func _update_facing(delta: float) -> void:
	if direction.x > 0.0:
		face_right = true
	elif direction.x < 0.0:
		face_right = false


	var target := 0.0 if face_right else 180.0
	sprite.rotation_degrees.y = move_toward(sprite.rotation_degrees.y, target, FLIP_SPEED * delta)
