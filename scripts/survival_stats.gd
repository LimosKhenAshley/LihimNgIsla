extends Node

signal stats_changed
signal died(reason: String)

@export var max_value := 100.0
@export var hunger_drain := 0.5   # points lost per second
@export var thirst_drain := 0.8   # points lost per second

var hunger := 100.0
var thirst := 100.0
var health := 100.0
var is_dead := false

func _process(delta):
	if is_dead:
		return
	hunger = maxf(hunger - hunger_drain * delta, 0.0)
	thirst = maxf(thirst - thirst_drain * delta, 0.0)
	stats_changed.emit()
	if hunger <= 0.0:
		_die("starvation")
	elif thirst <= 0.0:
		_die("dehydration")

func eat(amount):
	hunger = minf(hunger + amount, max_value)
	stats_changed.emit()

func drink(amount):
	thirst = minf(thirst + amount, max_value)
	stats_changed.emit()

func take_damage(amount, reason := "aswang"):
	if is_dead:
		return
	health = maxf(health - amount, 0.0)
	stats_changed.emit()
	if health <= 0.0:
		_die(reason)

func _die(reason):
	is_dead = true
	died.emit(reason)
