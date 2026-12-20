extends CharacterBody2D

@export var wander_speed := 25.0
@export var aura_range := 160.0

var active := false
var player: Node2D
var wander_direction := Vector2.ZERO
var wander_timer := 0.0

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

func _set_active(value: bool):
	active = value
	visible = value
	collision.set_deferred("disabled", not value)
	if not value:
		player.set_disoriented(get_instance_id(), false)

func _physics_process(delta):
	if not active:
		return

	# Slow, random wandering
	wander_timer -= delta
	if wander_timer <= 0.0:
		wander_timer = randf_range(2.0, 4.0)
		if randf() > 0.4:
			wander_direction = Vector2.from_angle(randf() * TAU)
		else:
			wander_direction = Vector2.ZERO
	velocity = Vector2(wander_direction.x, wander_direction.y * 0.5) * wander_speed
	move_and_slide()

	# Tell the player whether they are inside the aura
	var distance := global_position.distance_to(player.global_position)
	player.set_disoriented(get_instance_id(), distance < aura_range)
