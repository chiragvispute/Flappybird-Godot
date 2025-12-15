extends Node

@export var pipe_scene : PackedScene
@export var day_bg : Texture2D
@export var night_bg : Texture2D

var game_running : bool
var game_over : bool
var scroll
var score

const SCROLL_SPEED : int = 4
const BASE_WIDTH  : int = 288
const BASE_HEIGHT : int = 512

var screen_size : Vector2i = Vector2i(BASE_WIDTH, BASE_HEIGHT)
var ground_height : int
var pipes : Array = []

const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 50

func _ready():
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$Score.position = Vector2(BASE_WIDTH / 2, 80)
	$GameOver.position = Vector2(BASE_WIDTH / 2, BASE_HEIGHT / 2 - 20)
	$Ground.position.y = 512 - $Ground.get_node("Sprite2D").texture.get_height()

	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$GameOver.visible = false

	if randi() % 2 == 0:
		$Background.texture = day_bg
	else:
		$Background.texture = night_bg

	$Score.set_score(score)

	for p in pipes:
		p.queue_free()
	pipes.clear()

	generate_pipes()
	$Bird.reset()

func _input(event):
	if not event.is_action_pressed("Flap"):
		return

	if game_over:
		new_game()
		return

	if not game_running:
		start_game()
		return

	if $Bird.flying:
		$Bird.flap()
		$Audio/wing.play()
		check_top()

func start_game():
	game_running = true
	$Bird.flying = true
	$GameOver.visible = false
	$Bird.flap()
	$Audio/wing.play()
	$PipeTimer.start()

func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		if scroll >= BASE_WIDTH:
			scroll = 0

		$Ground.position.x = -scroll

		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED

func _on_pipe_timer_timeout() -> void:
	generate_pipes()

func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = BASE_WIDTH + PIPE_DELAY
	pipe.position.y = (BASE_HEIGHT - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)

	add_child(pipe)
	pipes.append(pipe)
	$Audio/swoosh.play()

func scored():
	score += 1
	$Score.set_score(score)
	$Audio/point.play()

func check_top():
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game():
	$PipeTimer.stop()
	$Bird.flying = false
	game_running = false
	game_over = true
	$GameOver.visible = true
	$Audio/die.play()

func bird_hit():
	$Audio/hit.play()
	$Bird.falling = true
	stop_game()

func _on_ground_hit() -> void:
	$Audio/hit.play()
	$Bird.falling = false
	stop_game()
