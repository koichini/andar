extends Control


func _ready() -> void:
	$Background.color = Constants.COLORS.bg
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/QuitButton.pressed.connect(_on_quit_pressed)
	$VBoxContainer/StartButton.grab_focus()

func _on_start_pressed() -> void:
	GameState.reset()
	SceneManager.change_scene("res://scenes/Game.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
