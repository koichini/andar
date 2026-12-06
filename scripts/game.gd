extends Node2D

@onready var player: Node2D = $Player
@onready var level_root: Node2D = $LevelRoot

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneManager.go_title()

func _ready() -> void:
	# エディタで Game.tscn を直接起動(F6)すると SceneManager.level が 0 のままなので、ステージ1として扱う
	if SceneManager.level == 0:
		SceneManager.level = 1
	var level_node := _load_level(SceneManager.level)
	level_node.get_node("Goal").body_entered.connect(_on_goal_entered)
	level_node.get_node("DeathArea").body_entered.connect(_on_death_entered)
	player.strength_changed.connect(_on_strength_changed)
	player.global_position = level_node.get_node("SpawnPoint").global_position
	_on_strength_changed(player.strength)

func _load_level(n: int) -> Node2D:
	var scene: PackedScene = load("res://scenes/levels/%02d.tscn" % n)
	var level_node: Node2D = scene.instantiate()
	level_root.add_child(level_node)
	return level_node

func _on_goal_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player.set_physics_process(false)
		SceneManager.next_stage()

func _on_death_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		player.set_physics_process(false)
		SceneManager.retry()

func _on_strength_changed(strength: int) -> void:
	$HUD/StrengthLabel.text = "Strength: %d" % strength
