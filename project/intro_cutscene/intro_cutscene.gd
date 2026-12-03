class_name IntroCutscene
extends CanvasLayer

const BAR_HEIGHT_RATIO := 0.12
const BAR_RETRACT_TIME := 1.0
const LYING_TIME := 1.5
const FIRST_LOOK_DELAY := 2.0
const LOOK_PAUSE := 1.0
const SECONDS_PER_CHARACTER := 0.08
const TEXT_HOLD_TIME := 1.5
const DIALOGUE_LINES: Array[String] = [
	"Where am I?",
	"The whole forest has been drained of color....",
	"..So have I.",
	"Well, better find a way out of here first.",
]

@onready var _top_bar: ColorRect = $TopBar
@onready var _bottom_bar: ColorRect = $BottomBar
@onready var _text_box: PanelContainer = $TextBox
@onready var _text: Label = $TextBox/Text


func prepare(player: Player) -> void:
	var bar_height := get_viewport().get_visible_rect().size.y * BAR_HEIGHT_RATIO
	_top_bar.offset_bottom = bar_height
	_bottom_bar.offset_top = -bar_height
	player.start_defeat_pose()


func play(player: Player) -> void:
	await get_tree().create_timer(LYING_TIME).timeout
	player.release_pose()
	player.jump_in_place()
	await get_tree().create_timer(FIRST_LOOK_DELAY).timeout
	player.face(false)
	await get_tree().create_timer(LOOK_PAUSE).timeout
	player.face(true)
	await get_tree().create_timer(LOOK_PAUSE).timeout
	player.start_speak_pose()
	for line: String in DIALOGUE_LINES:
		await _say(line)
	_text_box.hide()
	player.release_pose()
	_retract_bars()


func _say(line: String) -> void:
	_text.text = line
	_text.visible_ratio = 0.0
	_text_box.reset_size()
	_text_box.show()
	var duration := line.length() * SECONDS_PER_CHARACTER
	var tween := create_tween()
	tween.tween_property(_text, "visible_ratio", 1.0, duration)
	await tween.finished
	await get_tree().create_timer(TEXT_HOLD_TIME).timeout


func _retract_bars() -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_top_bar, "offset_bottom", 0.0, BAR_RETRACT_TIME)
	tween.tween_property(_bottom_bar, "offset_top", 0.0, BAR_RETRACT_TIME)
