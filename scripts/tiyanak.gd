extends CharacterBody2D

enum State { INACTIVE, CRYING, HOSTILE }

@export var cry_range := 220.0
@export var chase_speed := 70.0
@export var flee_speed := 80.0
@export var light_repel_range := 120.0
@export var attack_range := 30.0
@export var attack_damage := 25.0
@export var attack_cooldown := 1.2

const BABY_COLOR := Color(1.0, 0.75, 0.85)
const HOSTILE_COLOR := Color(0.9, 0.1, 0.1)

var state := State.INACTIVE
var player: Node2D
var attack_timer := 0.0
var cry_announced := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var lure: Area2D = $Lure

func _ready():
	player = get_tree().get_first_node_in_group("player")
	var cycle = get_tree().get_first_node_in_group("day_night")
	cycle.night_started.connect(_on_night_started)
	cycle.day_started.connect(_on_day_started)
	if cycle.is_night:
		_become_crying()
	else:
		_become_inactive()

func _on_night_started():
	_become_crying()

func _on_day_started():
	_become_inactive()

func _become_inactive():
	state = State.INACTIVE
	visible = false
	cry_announced = false
	collision.set_deferred("disabled", true)
	lure.set_deferred("monitorable", false)

func _become_crying():
	state = State.CRYING
	visible = true
	cry_announced = false
	sprite.modulate = BABY_COLOR
	collision.set_deferred("disabled", false)
	lure.set_deferred("monitorable", true)

# Called by the Lure when the player presses E on it
func on_helped(_player):
	if state != State.CRYING:
		return
	state = State.HOSTILE
	sprite.modulate = HOSTILE_COLOR
	lure.set_deferred("monitorable", false)
	attack_timer = 0.0
	Crafting.craft_result.emit("It wasn't a baby at all!")

func _physics_process(delta):
	if state == State.INACTIVE:
		return

	var to_player: Vector2 = player.global_position - global_position
	var distance := to_player.length()

	if state == State.CRYING:
		if distance < cry_range and not cry_announced:
			cry_announced = true
			Crafting.craft_result.emit("You hear a baby crying nearby...")
		return

	# HOSTILE
	attack_timer = maxf(attack_timer - delta, 0.0)
	var player_safe: bool = player.is_safe()
	var torch_lit: bool = player.torch_on

	var direction := Vector2.ZERO
	var speed := 0.0
	if player_safe:
		speed = 0.0
	elif torch_lit and distance < light_repel_range:
		direction = -to_player.normalized()
		speed = flee_speed
	else:
		direction = to_player.normalized()
		speed = chase_speed

	velocity = Vector2(direction.x, direction.y * 0.5) * speed
	move_and_slide()

	if not player_safe and distance < attack_range and attack_timer <= 0.0:
		attack_timer = attack_cooldown
		player.get_node("SurvivalStats").take_damage(attack_damage, "tiyanak")
