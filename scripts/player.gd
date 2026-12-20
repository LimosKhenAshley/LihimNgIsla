extends CharacterBody2D

const SHELTER_SCENE := preload("res://scenes/world/shelter.tscn")

@export var speed := 80.0
@export var disorient_rate := 1.0       # radians per second the controls rotate
@export var clothes_duration := 45.0    # seconds the "inside out" protection lasts

@onready var interaction_area: Area2D = $InteractionArea
@onready var torch_light: PointLight2D = $TorchLight

var torch_on := false
var safe_zones := 0
var disorient_sources := {}   # which Tikbalang are affecting the player
var control_angle := 0.0
var clothes_timer := 0.0
var was_disoriented := false

func _physics_process(delta):
	clothes_timer = maxf(clothes_timer - delta, 0.0)
	if clothes_timer > 0.0 and clothes_timer - delta < 0.0:
		pass

	var now_disoriented := _is_disoriented()
	if now_disoriented and not was_disoriented:
		Crafting.craft_result.emit("Everything feels wrong... press T to turn your clothes inside out!")
	elif was_disoriented and not now_disoriented:
		Crafting.craft_result.emit("Your head clears.")
	was_disoriented = now_disoriented

	if now_disoriented:
		control_angle += disorient_rate * delta
	else:
		control_angle = move_toward(control_angle, 0.0, delta * 3.0)

	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	input = input.rotated(control_angle)
	velocity = Vector2(input.x, input.y * 0.5) * speed
	move_and_slide()

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("craft"):
		Crafting.craft("torch")
	elif event.is_action_pressed("craft_shelter"):
		Crafting.craft("shelter")
	elif event.is_action_pressed("place_shelter"):
		_place_shelter()
	elif event.is_action_pressed("toggle_torch"):
		_toggle_torch()
	elif event.is_action_pressed("turn_clothes"):
		_turn_clothes()

# --- Disorientation (Tikbalang) ---

func set_disoriented(source_id: int, value: bool):
	if value:
		disorient_sources[source_id] = true
	else:
		disorient_sources.erase(source_id)

func _is_disoriented() -> bool:
	return not disorient_sources.is_empty() and clothes_timer <= 0.0 and not is_safe()

func _turn_clothes():
	if clothes_timer > 0.0:
		Crafting.craft_result.emit("Your clothes are already inside out.")
		return
	clothes_timer = clothes_duration
	Crafting.craft_result.emit("You turn your clothes inside out. The Tikbalang's trick fails.")

# --- Shelter ---

func is_safe() -> bool:
	return safe_zones > 0

func enter_safe_zone():
	safe_zones += 1
	if safe_zones == 1:
		Crafting.craft_result.emit("You are safe inside the shelter.")

func exit_safe_zone():
	safe_zones = maxi(safe_zones - 1, 0)
	if safe_zones == 0:
		Crafting.craft_result.emit("You left the shelter.")

func _place_shelter():
	if not Inventory.remove_item("shelter"):
		Crafting.craft_result.emit("You have no shelter. Press V to craft one.")
		return
	var shelter := SHELTER_SCENE.instantiate()
	get_parent().add_child(shelter)
	get_parent().move_child(shelter, get_index())
	shelter.global_position = global_position

# --- Torch and interaction ---

func _toggle_torch():
	if torch_on:
		torch_on = false
	elif Inventory.has_item("torch"):
		torch_on = true
	else:
		Crafting.craft_result.emit("You have no torch. Press C to craft one.")
	torch_light.enabled = torch_on

func _try_interact():
	var closest = null
	var closest_distance := INF
	for area in interaction_area.get_overlapping_areas():
		if area.has_method("interact"):
			var d := global_position.distance_to(area.global_position)
			if d < closest_distance:
				closest = area
				closest_distance = d
	if closest:
		closest.interact(self)
