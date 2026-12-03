class_name Player
extends CharacterBody3D

signal attack_hit

const RUN_SPEED := 4.0
const ATTACK_HIT_FRAME := 1
const SPEED := 4.0
const JUMP_VELOCITY := 3.5
const FLIP_SPEED_DEGREES_PER_SECOND := 900.0
const WALK_SPEED_THRESHOLD := 0.1
const FLEE_FAIL_TIME := 1.0
const INVINCIBILITY_TIME := 3.0
const BLINK_INTERVAL := 0.1
const FLINCH_TIME := 0.4
const WALK_ANIMATION := &"walk"
const RUN_ANIMATION := &"run"

var _step_sounds: Array[AudioStream] = []
var _battle_step_sounds: Array[AudioStream] = []
var _next_step_index := 0

var _is_holding_pose := false
var _is_in_battle := false

var is_invincible := false

var _can_move := true
var _is_facing_right := true

var _auto_walk_input := Vector2.ZERO

@onready var _step_player: AudioStreamPlayer = $StepPlayer
@onready var health: Health = $Health
@onready var _sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var _camera: Camera3D = $Camera3D


func _ready() -> void:
	_sprite.frame_changed.connect(_on_sprite_frame_changed)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var input_direction := _auto_walk_input
	if _can_move:
		input_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

	var direction := (transform.basis * Vector3(input_direction.x, 0.0, input_direction.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	_update_facing(delta)
	move_and_slide()
	_update_animation()


func activate_camera() -> void:
	$Camera3D.make_current()


func enter_battle() -> void:
	_is_in_battle = true
	lock_movement()
	_is_facing_right = true


func exit_battle() -> void:
	_is_in_battle = false
	_is_holding_pose = false
	unlock_movement()
	_camera.make_current()


func lock_movement() -> void:
	_can_move = false
	_auto_walk_input = Vector2.ZERO
	velocity = Vector3.ZERO


func unlock_movement() -> void:
	_can_move = true


func start_auto_walk() -> void:
	_can_move = false
	_auto_walk_input = Vector2(velocity.x, velocity.z).normalized()


func start_battle_pose() -> void:
	_is_holding_pose = true
	_is_facing_right = true
	_sprite.play("battle")


func start_block_pose() -> void:
	_sprite.play("block")


func start_defeat_pose() -> void:
	_is_holding_pose = true
	_sprite.play("defeat")


func start_speak_pose() -> void:
	_is_holding_pose = true
	_sprite.play("speak")


func start_scared_pose() -> void:
	_is_holding_pose = true
	_sprite.play("scared")


func release_pose() -> void:
	_is_holding_pose = false


func jump_in_place() -> void:
	velocity.y = JUMP_VELOCITY


func face(is_right: bool) -> void:
	_is_facing_right = is_right


func run_to(target_position: Vector3) -> void:
	_is_facing_right = target_position.x > global_position.x
	_sprite.play(RUN_ANIMATION)
	var duration := global_position.distance_to(target_position) / RUN_SPEED
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, "global_position", target_position, duration)
	await tween.finished


func attack() -> void:
	_sprite.play("attack")
	while _sprite.frame < ATTACK_HIT_FRAME:
		await _sprite.frame_changed
	attack_hit.emit()
	await _sprite.animation_finished


func flinch() -> void:
	_is_holding_pose = true
	_sprite.play("hit")
	await get_tree().create_timer(FLINCH_TIME).timeout
	if _sprite.animation == &"hit":
		start_battle_pose()
		
func fail_to_escape() -> void:
	face(false)
	start_defeat_pose()
	await get_tree().create_timer(FLEE_FAIL_TIME).timeout
	start_battle_pose()


func flash_hurt() -> void:
	HurtFlash.play(_sprite)


func set_step_sounds(step_sounds: Array[AudioStream]) -> void:
	_step_sounds = step_sounds
	_next_step_index = 0


func set_battle_step_sounds(step_sounds: Array[AudioStream]) -> void:
	_battle_step_sounds = step_sounds


func start_invincibility() -> void:
	is_invincible = true
	_blink()
	await get_tree().create_timer(INVINCIBILITY_TIME).timeout
	is_invincible = false


func _blink() -> void:
	var blink_count := roundi(INVINCIBILITY_TIME / (BLINK_INTERVAL * 2.0))
	var blink_tween := create_tween().set_loops(blink_count)
	blink_tween.tween_callback(_sprite.hide)
	blink_tween.tween_interval(BLINK_INTERVAL)
	blink_tween.tween_callback(_sprite.show)
	blink_tween.tween_interval(BLINK_INTERVAL)


func _update_facing(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var screen_speed := velocity.dot(camera.global_basis.x)
	if screen_speed > WALK_SPEED_THRESHOLD:
		_is_facing_right = true
	elif screen_speed < -WALK_SPEED_THRESHOLD:
		_is_facing_right = false

	var target_rotation := camera.global_rotation.y
	if not _is_facing_right:
		target_rotation += PI
	_sprite.rotation.y = rotate_toward(
		_sprite.rotation.y,
		target_rotation,
		deg_to_rad(FLIP_SPEED_DEGREES_PER_SECOND) * delta
	)


func _update_animation() -> void:
	if _is_holding_pose:
		return
	if not is_on_floor():
		_sprite.play("jump" if velocity.y > 0.0 else "fall")
		return
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var is_walking := is_on_floor() and horizontal_speed > WALK_SPEED_THRESHOLD
	var animation_name := WALK_ANIMATION if is_walking else &"idle"
	if _sprite.animation != animation_name:
		_sprite.play(animation_name)


func _on_sprite_frame_changed() -> void:
	var step_sounds := _battle_step_sounds if _is_in_battle else _step_sounds
	var step_animation := RUN_ANIMATION if _is_in_battle else WALK_ANIMATION
	if _sprite.animation != step_animation or step_sounds.is_empty():
		return
	_step_player.stream = step_sounds[_next_step_index % step_sounds.size()]
	_step_player.play()
	_next_step_index += 1
