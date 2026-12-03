class_name Minotaur
extends Enemy

const CHARGE_DAMAGE := 2
const SLAM_DAMAGE := 6
const JUMP_CHANCE := 0.5
const CHARGE_SPEED := 8.0
const ARRIVAL_DISTANCE := 0.05
const STRIKE_STANDOFF := 1.25
const JUMP_HEIGHT := 5.0
const JUMP_TIME := 0.5
const SLAM_STANDOFF := 0.9
const SLAM_TIME := 0.25
const SLAM_RECOVERY_TIME := 0.6
const HURT_FLASH_TIME := 0.3

var _is_airborne := false
var _rest_height := 0.0

@onready var _animations: AnimatedSprite3D = $Sprite


func _ready() -> void:
	super()
	_rest_height = _sprite.position.y


func enter_battle() -> void:
	super()
	_animations.play("idle")


func exit_battle() -> void:
	super()
	_is_airborne = false
	_sprite.position.y = _rest_height
	_animations.play("idle")


func take_turn(player: Player, stage: BattleStage) -> void:
	await get_tree().create_timer(TURN_DELAY).timeout
	if _is_airborne:
		await _slam(player, stage)
	elif randf() < JUMP_CHANCE:
		await _jump()
	else:
		await _charge(player, stage)


func receive_attack(damage: int) -> void:
	if _is_airborne:
		return
	super(damage)
	_sprite.modulate = Color.RED
	create_tween().tween_property(_sprite, "modulate", Color.WHITE, HURT_FLASH_TIME)


func _charge(player: Player, stage: BattleStage) -> void:
	var home := global_position
	stage.follow(self)
	await _run_to(_get_position_beside(player, STRIKE_STANDOFF))
	await _strike(CHARGE_DAMAGE)
	await _return_home(home, stage)


func _jump() -> void:
	_animations.play("jump")
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_sprite, "position:y", _rest_height + JUMP_HEIGHT, JUMP_TIME)
	await tween.finished
	_is_airborne = true


func _slam(player: Player, stage: BattleStage) -> void:
	var home := global_position
	_animations.play("dive")
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "global_position", _get_position_beside(player, SLAM_STANDOFF), SLAM_TIME)
	tween.tween_property(_sprite, "position:y", _rest_height, SLAM_TIME)
	await tween.finished
	_is_airborne = false
	attack_landed.emit(SLAM_DAMAGE)
	await get_tree().create_timer(SLAM_RECOVERY_TIME).timeout
	stage.follow(self)
	await _return_home(home, stage)


func _strike(damage: int) -> void:
	_animations.play("attack")
	await _animations.frame_changed
	attack_landed.emit(damage)
	await _animations.animation_finished


func _run_to(destination: Vector3) -> void:
	var target := Vector3(destination.x, global_position.y, destination.z)
	_heading = global_position.direction_to(target)
	_animations.play("run")
	while global_position.distance_to(target) > ARRIVAL_DISTANCE:
		var step := CHARGE_SPEED * get_physics_process_delta_time()
		global_position = global_position.move_toward(target, step)
		await get_tree().physics_frame


func _return_home(home: Vector3, stage: BattleStage) -> void:
	await _run_to(home)
	stage.stop_following()
	_heading = Vector3.LEFT
	_animations.play("idle")


func _get_position_beside(player: Player, standoff: float) -> Vector3:
	return player.global_position + Vector3.RIGHT * standoff
