extends Node

const ICICLES_SCENE = preload("res://Scenes/icicles.tscn")

# Scaled down for your 5x zoomed camera (128 units tall)
const SPACING = 150.0
const SPAWN_AHEAD = 2000.0
const GAP_Y_MIN = 15.0
const GAP_Y_MAX = 45.0

var next_icicle_x = 400.0
var icicle_list = []

var score = 0
var game_over = false
var can_restart = false

@onready var player = $Player
@onready var borders = $Borders
@onready var score_label = get_node_or_null("UI/ScoreLabel")
@onready var message_label = get_node_or_null("UI/MessageLabel")

func _ready() -> void:
	player.died.connect(_on_player_died)

func _process(delta: float) -> void:
	borders.position.x = player.position.x

	# Hide the "press space" message as soon as Santa takes off
	if player.started and not game_over:
		if message_label:
			message_label.hide()

	# Spawn icicles ahead of Santa
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	# Remove old icicles behind Santa (scaled for 5x zoom)
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 150.0:
		icicle_list.pop_front().queue_free()

	# Press jump to restart once crashed
	if can_restart and Input.is_action_just_pressed("Jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = ICICLES_SCENE.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void:
	score += 1
	if score_label:
		score_label.text = str(score)

func _on_player_died() -> void:
	game_over = true
	if message_label:
		message_label.text = "oh no, the reindeer are not impressed :(\npress space to try again"
		message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
