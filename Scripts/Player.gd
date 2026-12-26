extends CharacterBody2D

signal died

const PipeAsset = preload("res://Pipe.tscn")
var PipeHolder

var Background

var PlayerUI
var score = 0

const SPEED = 250.0
const GRAVITY = 1500.0
const FLAP_STRENGHT = -500.0

var pipeSpawnDelay = 5
var pipeSpawnTimer = 0

var started = false

var alive = true

var Random = RandomNumberGenerator.new()

func _ready() -> void:
	PipeHolder = get_parent().get_node("PipeHolder")
	PlayerUI = get_node("UI")
	
	PlayerUI.get_node("Score").text = "Score: " + str(score)
	
	Background = get_parent().get_node("Background")

func SpawnPipe() -> void:
	var newPipe = PipeAsset.instantiate()
	
	var randomYPos = Random.randi_range(280, 800)
	
	newPipe.global_position = Vector2(global_position.x + 1500, randomYPos)
	
	PipeHolder.add_child(newPipe)
	
func HandlePipes() -> void:
	for pipe in PipeHolder.get_children():
		if pipe.global_position.x < global_position.x:
			if pipe.has_meta("scored"):
				if pipe.get_meta("scored", true) == false:
					pipe.set_meta("scored", true)
					score += 1
					PlayerUI.get_node("Score").text = "Score: " + str(score)
				
		if pipe.global_position.x + 750 < global_position.x:
			pipe.queue_free()
			
var background1Pos = 0
var background2Pos = 1920

func restartGame() -> void:
	alive = true
	started = false
	global_position.y = 560.0
	$Sprite2D.rotation = 0
	for pipe in PipeHolder.get_children():
		pipe.queue_free()
	pipeSpawnTimer = 0
	score = 0
	PlayerUI.get_node("Score").text = "Score: " + str(score)
	
func _physics_process(delta: float) -> void:
	if !alive:
		PlayerUI.get_node("GameOver").visible = true
		if Input.is_action_just_pressed("jump"):
			restartGame()
		return
	else:
		PlayerUI.get_node("GameOver").visible = false
	
	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGHT
		started = true
	
	Background.global_position = Vector2(global_position.x - 1920 / 2 + 300, 0)
	
	Background.get_node("Texture1").position = Vector2(background1Pos, 0)
	Background.get_node("Texture2").position = Vector2(background2Pos, 0)
	
	if background1Pos <= -1920:
		background1Pos = 0
	else:
		background1Pos -= 50 * delta
		
	if background2Pos <= 0:
		background2Pos = 1920
	else:
		background2Pos -= 50 * delta
		
	if !started:
		return
		
	HandlePipes()
		
	if pipeSpawnTimer <= 0:
		pipeSpawnTimer = pipeSpawnDelay
		SpawnPipe()
	else:
		pipeSpawnTimer -= delta
		
	velocity.x = SPEED
	velocity.y += GRAVITY * delta
	
	move_and_slide()
	
	$Sprite2D.rotation = clampf(velocity.y / 1250.0, -0.25, 0.75)
	
	if get_slide_collision_count() > 0:
		die()
		
	if global_position.y > 1080 or global_position.y < 0:
		die()

func die() -> void:
	alive = false
	died.emit()
