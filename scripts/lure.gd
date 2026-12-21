extends Area2D

func interact(player):
	get_parent().on_helped(player)
