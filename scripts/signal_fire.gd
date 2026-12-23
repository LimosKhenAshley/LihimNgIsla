extends Area2D

signal countdown_changed(seconds_left: float)
signal rescue_arrived

const COST := {"wood": 6, "stone": 2, "radio_part": 1}
const UNLIT_COLOR := Color(0.5, 0.4, 0.3)
const LIT_COLOR := Color(1.0, 0.6, 0.1)

@export var rescue_time := 60.0   # seconds you must survive after lighting it

var lit := false
var time_left := 0.0
var rescued := false

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	set_state(false, 0.0)

# Used by interact() and by the save system
func set_state(is_lit: bool, seconds_left: float):
	lit = is_lit
	time_left = seconds_left if is_lit else 0.0
	sprite.modulate = LIT_COLOR if lit else UNLIT_COLOR
	countdown_changed.emit(time_left if lit else -1.0)

func interact(_player):
	if rescued:
		return
	if lit:
		Crafting.craft_result.emit("The signal fire burns. Rescue arrives in %d seconds. Survive!" % ceili(time_left))
		return
	for item_id in COST:
		if not Inventory.has_item(item_id, COST[item_id]):
			var parts := []
			for id in COST:
				parts.append("%d %s" % [COST[id], id.replace("_", " ")])
			Crafting.craft_result.emit("To signal for rescue you need: " + ", ".join(parts))
			return
	for item_id in COST:
		Inventory.remove_item(item_id, COST[item_id])
	set_state(true, rescue_time)
	Crafting.craft_result.emit("The signal fire is lit! Survive until rescue arrives.")

func _process(delta):
	if not lit or rescued:
		return
	time_left -= delta
	countdown_changed.emit(maxf(time_left, 0.0))
	if time_left <= 0.0:
		rescued = true
		rescue_arrived.emit()
