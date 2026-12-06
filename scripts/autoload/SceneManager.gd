extends CanvasLayer

const FADE_DURATION := 0.3
const TITLE := "res://scenes/Title.tscn"
const GAME := "res://scenes/Game.tscn"
# scenes/levels/ にある最後のステージ番号。ステージを足したら増やす
const LAST_LEVEL := 2

# 0 はタイトル。1 以上が Game で読み込むステージ番号
var level := 0

var _is_transitioning := false

@onready var _color_rect: ColorRect = $ColorRect
@onready var _tween: Tween


func _ready() -> void:
	_color_rect.color = Color.BLACK
	_color_rect.modulate.a = 0.0


func change_scene(path: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	await _fade_out()
	get_tree().change_scene_to_file(path)
	await _fade_in()
	_is_transitioning = false


# 以下の 3 つは level を書き換えるため、遷移中は何もしない
# (遷移先の Game が読む level が、フェードの途中で変わらないようにする)
func next_stage() -> void:
	if _is_transitioning:
		return
	if level >= LAST_LEVEL:
		go_title()
		return
	level += 1
	change_scene(GAME)

func go_title() -> void:
	if _is_transitioning:
		return
	level = 0
	change_scene(TITLE)

func retry() -> void:
	change_scene(GAME)


func _fade_out() -> void:
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 1.0, FADE_DURATION)
	await _tween.finished

func _fade_in() -> void:
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 0.0, FADE_DURATION)
	await _tween.finished
