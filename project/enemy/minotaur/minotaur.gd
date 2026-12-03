class_name Minotaur
extends Enemy

const CHARGE_DAMAGE := 2
const SLAM_DAMAGE := 6
const JUMP_CHANCE := 0.5
const STRIKE_STANDOFF := 1.25
const JUMP_HEIGHT := 5.0
const JUMP_TIME := 0.5
const SLAM_STANDOFF := 0.9
const SLAM_TIME := 0.25
const SLAM_RECOVERY_TIME := 0.6

var _is_airborne := false
var _rest_height := 0.0

@onready var _slam_sound: AudioStreamPlayer = $SlamSound
@onready var _strike_sound: AudioStreamPlayer = $StrikeSound


func _ready() -> void:
	super()
	_rest_height = _sprite.position.y


func exit_battle() -> void:
	super()
	_is_airborne = false
	_sprite.position.y = _rest_height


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


func _charge(player: Player, stage: BattleStage) -> void:
	var home := global_position
	stage.follow(self)
	await _run_to(_get_position_beside(player, STRIKE_STANDOFF))
	await _strike(CHARGE_DAMAGE)
	await _return_home(home, stage)


func _jump() -> void:
	_sprite.play("jump")
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_sprite, "position:y", _rest_height + JUMP_HEIGHT, JUMP_TIME)
	await tween.finished
	_is_airborne = true


func _slam(player: Player, stage: BattleStage) -> void:
	var home := global_position
	_sprite.play("dive")
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "global_position", _get_position_beside(player, SLAM_STANDOFF), SLAM_TIME)
	tween.tween_property(_sprite, "position:y", _rest_height, SLAM_TIME)
	await tween.finished
	_is_airborne = false
	_slam_sound.play()
	attack_landed.emit(SLAM_DAMAGE)
	await get_tree().create_timer(SLAM_RECOVERY_TIME).timeout
	stage.follow(self)
	await _return_home(home, stage)


func _strike(damage: int) -> void:
	_sprite.play("attack")
	await _sprite.frame_changed
	_strike_sound.play()
	attack_landed.emit(damage)
	await _sprite.animation_finished
