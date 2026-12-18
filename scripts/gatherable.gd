extends Area2D

enum Kind { FOOD, WATER }

@export var kind: Kind = Kind.FOOD
@export var amount := 25.0
@export var uses := 3   # use -1 for unlimited

func interact(player):
	if uses == 0:
		return
	var stats = player.get_node("SurvivalStats")
	if kind == Kind.FOOD:
		stats.eat(amount)
	else:
		stats.drink(amount)
	if uses > 0:
		uses -= 1
		if uses == 0:
			modulate = Color(0.4, 0.4, 0.4)  # looks used up
