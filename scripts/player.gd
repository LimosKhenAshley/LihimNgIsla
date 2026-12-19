extends CharacterBody2D

@export var speed := 80.0

@onready var interaction_area: Area2D = $InteractionArea
@onready var torch_light: PointLight2D = $TorchLight

var torch_on := false

func _physics_process(_delta):
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = Vector2(input.x, input.y * 0.5) * speed
	move_and_slide()

func _unhandled_input(event):
	if event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("craft"):
		Crafting.craft("torch")
	elif event.is_action_pressed("toggle_torch"):
		_toggle_torch()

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
