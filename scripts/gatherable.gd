extends Area2D

enum Kind { FOOD, WATER, MATERIAL }

@export var kind: Kind = Kind.FOOD
@export var amount := 25.0
@export var uses := 3   # use -1 for unlimited
@export var item_id := "wood"   # only used when Kind is MATERIAL

func interact(player):
	if uses == 0:
		return
	var stats = player.get_node("SurvivalStats")
	match kind:
		Kind.FOOD:
			stats.eat(amount)
		Kind.WATER:
			stats.drink(amount)
		Kind.MATERIAL:
			Inventory.add_item(item_id, int(amount))
	if uses > 0:
		uses -= 1
		if uses == 0:
			modulate = Color(0.4, 0.4, 0.4)
