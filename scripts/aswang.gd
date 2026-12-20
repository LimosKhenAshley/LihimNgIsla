extends CharacterBody2D

enum State { INACTIVE, WANDER, CHASE, FLEE }

@export var wander_speed := 30.0
@export var chase_speed := 55.0
@export var flee_speed := 75.0
@export var detect_range := 200.0
@export var light_repel_range := 140.0
@export var attack_range := 40.0
@export var attack_damage := 10.0
@export var attack_cooldown := 1.5

var state := State.INACTIVE
var player: Node2D
var wander_direction := Vector2.ZERO
var wander_timer := 0.0
var attack_timer := 0.0

@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready():
	player = get_tree().get_first_node_in_group("player")
	var cycle = get_tree().get_first_node_in_group("day_night")
	cycle.night_started.connect(_on_night_started)
	cycle.day_started.connect(_on_day_started)
	_set_active(cycle.is_night)

func _on_night_started():
	_set_active(true)

func _on_day_started():
	_set_active(false)

func _set_active(active: bool):
	state = State.WANDER if active else State.INACTIVE
	visible = active
	collision.set_deferred("disabled", not active)

func _physics_process(delta):
	if state == State.INACTIVE:
		return

	attack_timer = maxf(attack_timer - delta, 0.0)
	var to_player: Vector2 = player.global_position - global_position
	var distance := to_player.length()
	var torch_lit: bool = player.torch_on
	var player_safe: bool = player.is_safe()

	# Decide what to do
	if player_safe:
		state = State.WANDER
	elif torch_lit and distance < light_repel_range:
		state = State.FLEE
	elif distance < detect_range:
		state = State.CHASE
	else:
		state = State.WANDER

	# Decide where to move
	var direction := Vector2.ZERO
	var speed := 0.0
	match state:
		State.FLEE:
			direction = -to_player.normalized()
			speed = flee_speed
		State.CHASE:
			direction = to_player.normalized()
			speed = chase_speed
		State.WANDER:
			wander_timer -= delta
			if wander_timer <= 0.0:
				wander_timer = randf_range(1.5, 3.5)
				if randf() > 0.3:
					wander_direction = Vector2.from_angle(randf() * TAU)
				else:
					wander_direction = Vector2.ZERO
			direction = wander_direction
			speed = wander_speed

	velocity = Vector2(direction.x, direction.y * 0.5) * speed
	move_and_slide()

	# Attack (never while the player is safe)
	if state == State.CHASE and not player_safe and distance < attack_range and attack_timer <= 0.0:
		attack_timer = attack_cooldown
		player.get_node("SurvivalStats").take_damage(attack_damage)
